extends SceneTree
## Gerador de fases candidatas: sorteia mapas e invasores, roda o solucionador
## e guarda as fases cuja solução pura usa a mão inteira, tem poucas soluções
## e exige o combo pedido.
## Uso: bash tools/godot.sh generate [<slot>|<id>|<caminho>]...   (ex.: 9, p09, data/levels/cap0_prototipo/p09.json)
## Grava as candidatas em data/levels/_candidatas/ (o carregador e o validador ignoram essa pasta).

const Rules = preload("res://scripts/rules.gd")

const SPECS := [
	{"slot": 5, "hand": ["caramelo", "saci"], "enemies": ["grileiro", "lenhador", "lenhador"],
		"rio": 0, "pedras": [0, 2], "need": ["move_then_hit"]},
	{"slot": 7, "hand": ["caramelo", "iara"], "enemies": ["grileiro", "grileiro", "lenhador"],
		"rio": 2, "pedras": [0, 1], "need": ["splash", "drown"]},
	{"slot": 8, "hand": ["caramelo", "saci", "iara"], "enemies": ["trator", "lenhador", "lenhador"],
		"rio": 1, "pedras": [0, 2], "need": ["trator"]},
	{"slot": 9, "hand": ["caramelo", "saci", "iara"], "enemies": ["turista", "grileiro", "lenhador"],
		"rio": 2, "pedras": [0, 2], "need": ["turista_splash_all"]},
	{"slot": 10, "hand": ["caramelo", "saci", "iara"], "enemies": ["trator", "grileiro", "turista", "lenhador"],
		"rio": 2, "pedras": [1, 2], "need": ["trator", "bump_or_splash"]},
]

const TRIES := 3000
const KEEP := 3
const OUT_DIR := "res://data/levels/_candidatas"


func _init() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 20261016
	var only: Array = []
	for a in OS.get_cmdline_user_args():
		only.append(_slot_of(a))
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT_DIR))
	for spec in SPECS:
		if not only.is_empty() and not only.has(str(spec["slot"])):
			continue
		var kept := []
		for t in TRIES:
			var lv := _random_level(rng, spec)
			if lv.is_empty():
				continue
			# filtro rápido: nenhum subconjunto menor da mão pode vencer
			var hs: int = spec["hand"].size()
			if hs > 1 and Rules.solve(lv, 1, hs - 1)["par"] != -1:
				continue
			var r := Rules.solve(lv, 1)
			if r["par"] != hs:
				continue
			if r["count"] < 1 or r["count"] > 6:
				continue
			var feats := _features(lv, r["example"])
			if spec["need"].has("turista_splash_all"):
				if not _all_turista_splash(lv):
					continue
				feats["turista_splash_all"] = true
			var good := true
			for n in spec["need"]:
				if not feats.has(n):
					good = false
			if not good:
				continue
			# margem de erro comprada: com poder 2 dá para vencer com menos guardiões?
			var easier := false
			if hs > 1:
				easier = Rules.solve(lv, 2, hs - 1)["par"] != -1
			lv["par"] = r["par"]
			var k := {"lv": lv, "count": r["count"], "easier": easier, "feats": feats.keys(), "ex": r["example"]}
			kept.append(k)
			print("Fase %d (tentativa %d) solucoes=%d nv2_vence_com_menos=%s feats=%s" % [spec["slot"], t, k["count"], easier, k["feats"]])
			print("  ex=", _fmt_ex(k["ex"]))
			print("  map=", JSON.stringify(lv["map"]))
			print("  enemies=", JSON.stringify(lv["enemies"]))
			if kept.size() >= KEEP:
				break
		print("=== Fase %d: %d candidatas" % [spec["slot"], kept.size()])
		for ki in kept.size():
			_save(spec, kept[ki], ki + 1)
		for k in kept:
			print("  solucoes=%d mais_facil_nv2=%s feats=%s" % [k["count"], k["easier"], k["feats"]])
			print("  ex=", _fmt_ex(k["ex"]))
			print("  map=", JSON.stringify(k["lv"]["map"]))
			print("  enemies=", JSON.stringify(k["lv"]["enemies"]))
	quit()


## Aceita "9", "p09" ou um caminho .json e devolve o número do slot como texto.
func _slot_of(arg: String) -> String:
	var base := arg.get_file().get_basename()
	var digits := ""
	for ch in base:
		if ch >= "0" and ch <= "9":
			digits += ch
	return str(int(digits)) if digits != "" else arg


func _save(spec: Dictionary, k: Dictionary, n: int) -> void:
	var lv: Dictionary = k["lv"]
	var id := "cand_p%02d_%d" % [spec["slot"], n]
	var data := {
		"id": id, "chapter": 0, "name": "Candidata %d" % spec["slot"], "hint": "",
		"period": "dia", "map": lv["map"], "enemies": lv["enemies"], "hand": lv["hand"],
		"par": lv["par"], "margin_cap": 25,
		"meta": {"solutions_nv1": k["count"], "teaches": ", ".join(spec["need"])},
	}
	var path := OUT_DIR + "/" + id + ".json"
	var f := FileAccess.open(path, FileAccess.WRITE)
	if f == null:
		print("ERRO: não consegui gravar ", path)
		return
	f.store_string(JSON.stringify(data, "  ", false) + "\n")
	f.close()
	print("  gravada: ", path)


func _fmt_ex(ex: Array) -> String:
	var out := []
	for p in ex:
		var s: String = "%s(%d,%d)" % [p["type"], p["cell"].x, p["cell"].y]
		if p["type"] == "caramelo":
			s += "^>v<"[p["dir"]]
		out.append(s)
	return " ".join(out)


func _random_level(rng: RandomNumberGenerator, spec: Dictionary) -> Dictionary:
	var grid := []
	for y in 6:
		grid.append([".", ".", ".", ".", ".", "."])
	# rio: faixas de 1 a 3 casas de água
	var rio_cells := 0
	for b in spec["rio"]:
		var horizontal := rng.randi() % 2 == 0
		var len := rng.randi_range(1, 3)
		var x := rng.randi_range(0, 5)
		var y := rng.randi_range(0, 5)
		for k in len:
			var cx := x + (k if horizontal else 0)
			var cy := y + (0 if horizontal else k)
			if cx < 6 and cy < 6:
				grid[cy][cx] = "~"
				rio_cells += 1
	if spec["hand"].has("iara") and rio_cells == 0:
		var x := rng.randi_range(0, 5)
		var y := rng.randi_range(0, 5)
		grid[y][x] = "~"
	var np := rng.randi_range(spec["pedras"][0], spec["pedras"][1])
	for k in np:
		var x := rng.randi_range(0, 5)
		var y := rng.randi_range(0, 5)
		if grid[y][x] == ".":
			grid[y][x] = "#"
	var enemies := []
	var used := {}
	for etype in spec["enemies"]:
		var tries := 0
		while tries < 50:
			tries += 1
			var x := rng.randi_range(0, 5)
			var y := rng.randi_range(0, 5)
			if used.has(Vector2i(x, y)) or grid[y][x] == "#":
				continue
			# invasores começam em terra, para o empurrão importar
			if grid[y][x] == "~":
				continue
			used[Vector2i(x, y)] = true
			enemies.append({"type": etype, "x": x, "y": y})
			break
	if enemies.size() != spec["enemies"].size():
		return {}
	var rows := []
	for y in 6:
		rows.append("".join(grid[y]))
	return {"name": "?", "map": rows, "enemies": enemies, "hand": spec["hand"]}


## Toda solução de Poder 1 com a mão inteira faz o turista dar splash/drown,
## e Poder 2 não economiza mais de 1 guardião (RULES 10, regra 4).
func _all_turista_splash(lv: Dictionary) -> bool:
	var hand: Array = lv["hand"].duplicate()
	hand.sort_custom(func(a, b): return Rules.order_index(a) < Rules.order_index(b))
	var sols := []
	_all(lv, hand, 0, [], sols)
	if sols.is_empty():
		return false
	var tid := -1
	for e in Rules.new_enemies(lv):
		if e["type"] == "turista":
			tid = e["id"]
	for sol in sols:
		var r := Rules.resolve(lv, sol, 1)
		var ok := false
		for ev in r["events"]:
			if ev["kind"] == "splash" and ev["id"] == tid:
				ok = true
		if not ok:
			return false
	if Rules.solve(lv, 2, hand.size() - 2)["par"] != -1:
		return false
	return Rules.solve(lv, 2)["count"] <= 25 * sols.size()


func _all(lv: Dictionary, hand: Array, idx: int, placed: Array, sols: Array) -> void:
	if idx == hand.size():
		if Rules.resolve(lv, placed, 1)["win"]:
			sols.append(placed.duplicate(true))
		return
	for y in 6:
		for x in 6:
			var c := Vector2i(x, y)
			if Rules.placement_error(lv, placed, hand[idx], c) != "":
				continue
			for d in ([0, 1, 2, 3] if hand[idx] == "caramelo" else [0]):
				placed.append({"type": hand[idx], "cell": c, "dir": d})
				_all(lv, hand, idx + 1, placed, sols)
				placed.pop_back()


func _features(lv: Dictionary, example: Array) -> Dictionary:
	var feats := {}
	if example.is_empty():
		return feats
	var r := Rules.resolve(lv, example, 1)
	var moved := {}
	var types := {}
	for e in Rules.new_enemies(lv):
		types[e["id"]] = e["type"]
	for ev in r["events"]:
		match ev["kind"]:
			"move":
				moved[ev["id"]] = true
			"hit", "drown":
				if moved.has(ev["id"]):
					feats["move_then_hit"] = true
				if ev["kind"] == "drown":
					feats["drown"] = true
			"bump":
				feats["bump"] = true
				feats["bump_or_splash"] = true
			"splash":
				feats["splash"] = true
				feats["bump_or_splash"] = true
				if types[ev["id"]] == "turista":
					feats["turista_splash"] = true
			"defeat":
				if types[ev["id"]] == "trator":
					feats["trator"] = true
	return feats
