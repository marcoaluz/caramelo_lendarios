extends SceneTree
## Gerador das Fases dos Convidados (PROGRESSAO §27): 5 fases por guardião convidado, gravadas em
## data/levels/convidados/<prefixo>-<n>.json. Sorteia mapa, invasores e um posicionamento da mão
## inteira; quando ele vence em Poder 1 com o evento do convidado, a fase passa pelo mesmo
## solucionador e pelas mesmas regras do validador (RULES 10; a 10.9 para a Cuca).
## Determinístico: semente fixa por fase e por tentativa (`--seed` muda a base).
## Uso: godot --headless --path . --script res://tools/generate_guests.gd -- <guardião|fase> [--tries N] [--seconds S] [--seed B]
##   Ex.: ... -- caipora        (as cinco)      ... -- caipora-3 --tries 20000

const Rules = preload("res://scripts/rules.gd")
const Validator = preload("res://tools/validate_levels.gd")
const OUT := "res://data/levels/convidados"
const PLACE_DRAWS := 12
const ENEMY_DRAWS := 10
const MAX_ROUTES := 3
var _why := {}  # motivo da reprovação -> quantas vezes

const DEFAULT_SEED := 20270101

## Mão, invasores, terreno e o evento que toda solução precisa ter. `rock`, `river` e `trail` =
## [mínimo, máximo] de casas. `name`, `hint` e `teaches` são escritos à mão.
const SPECS := {
	"et_varginha-1": {"hand": ["et_varginha", "saci"], "enemies": ["lenhador", "lenhador"], "rock": [2, 5], "need": "drop", "tutorial": true,
		"name": "Primeiro contato", "hint": "Posicione o ET e toque na casa onde ele vai soltar o invasor. O Saci age depois dele.", "teaches": "ET leva o invasor até a diagonal do Saci"},
	"et_varginha-2": {"hand": ["et_varginha", "iara", "caramelo"], "enemies": ["grileiro", "lenhador", "lenhador"], "rock": [2, 5], "river": [3, 6], "need": "drown",
		"name": "Banho surpresa", "hint": "O ET solta onde você marcar, até no rio. A Iara cuida do resto.", "teaches": "ET solta no rio e a Iara afoga"},
	"et_varginha-3": {"hand": ["et_varginha", "boitata", "caramelo"], "enemies": ["trator", "lenhador", "lenhador"], "rock": [1, 4], "trail": [3, 5], "need": "blaze",
		"name": "Trator voador", "hint": "Nem o Tratorzão pesa para o ET. E a trilha do Boitatá dói em dobro.", "teaches": "ET tira o Tratorzão do lugar e leva até a trilha"},
	"et_varginha-4": {"hand": ["et_varginha", "saci", "galafuz"], "enemies": ["grileiro", "lenhador", "lenhador"], "rock": [2, 5], "river": [2, 5], "wade": true, "need": "drop",
		"name": "Luz sobre o rio", "hint": "O Galafuz acerta quem está em qualquer rio. Falta alguém lá dentro.", "teaches": "ET abastece o rio do Galafuz"},
	"et_varginha-5": {"hand": ["et_varginha", "cobra", "saci", "caramelo"], "enemies": ["trator", "drone", "lenhador"], "rock": [2, 5], "river": [3, 6], "wade": true, "need": "abduct",
		"name": "Contato final", "hint": "Um voa, um não sai do lugar e o outro é fraquinho. Comece por quem o ET alcança.", "teaches": "ET com time de quatro"},
	"caipora-1": {"hand": ["caipora", "saci"], "enemies": ["grileiro"], "rock": [2, 5], "need": "mark", "tutorial": true,
		"name": "Folha dourada", "hint": "A Caipora marca o invasor mais forte perto dela. Cada golpe nele tira 1 a mais.", "teaches": "Marca soma 1 ao golpe"},
	"caipora-2": {"hand": ["caipora", "saci", "caramelo"], "enemies": ["trator", "lenhador"], "rock": [2, 6], "need": "mark",
		"name": "O maior do bando", "hint": "O Tratorzão tem 3 de vida. Com a folha da Caipora, dois golpes bastam.", "teaches": "Marca no alvo de maior vida"},
	"caipora-3": {"hand": ["caipora", "iara", "saci"], "enemies": ["garimpeiro", "turista", "lenhador"], "rock": [2, 5], "river": [3, 6], "need": "mark",
		"name": "Rastro molhado", "hint": "Entre dois de mesma vida, ela marca o mais perto. Escolha a casa dela com calma.", "teaches": "Desempate da marca pela distância"},
	"caipora-4": {"hand": ["caipora", "galafuz", "caramelo"], "enemies": ["trator", "grileiro"], "rock": [2, 5], "river": [3, 7], "wade": true, "need": "mark",
		"name": "Marcado para o rio", "hint": "A folha vai junto com o invasor. Empurrado, ele continua marcado.", "teaches": "A marca acompanha o invasor"},
	"caipora-5": {"hand": ["caipora", "cobra", "saci", "caramelo"], "enemies": ["trator", "grileiro", "lenhador"], "rock": [2, 5], "river": [3, 6], "wade": true, "need": "mark",
		"name": "Caçada na mata", "hint": "Três invasores e uma folha só. Veja quem aguenta mais de um golpe.", "teaches": "Marca com time de quatro"},
	"boi_bumba-1": {"hand": ["boi_bumba", "saci"], "enemies": ["grileiro"], "rock": [2, 5], "need": "dance", "tutorial": true,
		"name": "Entra na roda", "hint": "Quem fica na diagonal do Boi entra na roda: cada golpe dele tira 1 a mais.", "teaches": "Roda soma 1 ao golpe do par"},
	"boi_bumba-2": {"hand": ["boi_bumba", "saci", "caramelo"], "enemies": ["trator", "lenhador"], "rock": [2, 6], "need": "dance",
		"name": "Dança a três", "hint": "O Boi pode ter dois pares ao mesmo tempo, um em cada diagonal.", "teaches": "Dois pares na roda"},
	"boi_bumba-3": {"hand": ["boi_bumba", "iara", "caramelo"], "enemies": ["garimpeiro", "trator"], "rock": [2, 5], "river": [3, 6], "need": "dance",
		"name": "Toada do rio", "hint": "A Iara também dança: basta o Boi ficar na diagonal dela, em terra.", "teaches": "Par aquático na roda"},
	"boi_bumba-4": {"hand": ["boi_bumba", "batatao", "saci"], "enemies": ["drone", "grileiro", "lenhador"], "rock": [3, 6], "need": "dance",
		"name": "Fogo na festa", "hint": "Só Saci e Batatão acertam quem voa. Quem merece a roda?", "teaches": "Escolher o par certo"},
	"boi_bumba-5": {"hand": ["boi_bumba", "galafuz", "saci", "caramelo"], "enemies": ["trator", "turista", "grileiro"], "rock": [2, 5], "river": [3, 6], "wade": true, "need": "dance",
		"name": "Boi na avenida", "hint": "Quatro no time e só duas diagonais livres. Veja quem precisa bater mais forte.", "teaches": "Roda com time de quatro"},
	"cuca-1": {"hand": ["caramelo", "saci", "cuca"], "enemies": ["drone", "lenhador"], "rock": [2, 5], "need": "",
		"name": "Primeiro feitiço", "hint": "A Cuca vira sapo o invasor especial mais perto. Drone que vira sapo cai no chão.", "teaches": "Sapo é invasor comum; drone sapo vira terrestre"},
	"cuca-2": {"hand": ["saci", "iara", "cuca"], "enemies": ["drone", "grileiro"], "rock": [2, 5], "river": [3, 6], "wade": true, "need": "",
		"name": "Sapo n'água", "hint": "A Iara não alcança quem voa. Sapo no rio ela alcança.", "teaches": "Drone sapo no rio é afogado"},
	"cuca-3": {"hand": ["caramelo", "saci", "batatao", "cuca"], "enemies": ["drone", "turista", "lenhador"], "rock": [2, 6], "need": "",
		"name": "Coro do brejo", "hint": "Turista desliza, sapo não. Drone voa, sapo não. Qual dos dois vale o feitiço?", "teaches": "Escolher quem vira sapo"},
	"cuca-4": {"hand": ["caramelo", "saci", "galafuz", "cuca"], "enemies": ["trator", "lenhador"], "rock": [2, 5], "river": [3, 6], "wade": true, "need": "",
		"name": "Trator no brejo", "hint": "O Tratorzão não sai do lugar. O sapo sai.", "teaches": "Tratorzão sapo é empurrado"},
	"cuca-5": {"hand": ["caramelo", "saci", "iara", "cuca"], "enemies": ["influencer", "grileiro", "lenhador"], "rock": [2, 5], "river": [3, 6], "need": "",
		"name": "Caldeirão da Cuca", "hint": "Influencer que vira sapo perde a graça, e os escudos dele também.", "teaches": "Sapo tira os escudos do Influencer"},
}
const PREFIX := {"et_varginha": "et", "caipora": "cp", "boi_bumba": "bb", "cuca": "cc"}


func _initialize() -> void:
	var args := Array(OS.get_cmdline_user_args())
	var target: String = args[0] if not args.is_empty() else ""
	var tries := int(_opt(args, "--tries", 200000))
	var seconds := float(_opt(args, "--seconds", 240))
	var base := int(_opt(args, "--seed", DEFAULT_SEED))
	var failed := 0
	for key: String in SPECS:
		if key == target or key.begins_with(target + "-"):
			if not _generate(key, tries, seconds, base):
				failed += 1
	quit(0 if failed == 0 else 1)


func _opt(args: Array, name: String, fallback: Variant) -> Variant:
	var i := args.find(name)
	return args[i + 1] if i >= 0 and i + 1 < args.size() else fallback


func _generate(key: String, tries: int, seconds: float, base: int) -> bool:
	var spec: Dictionary = SPECS[key]
	var guest := key.get_slice("-", 0)
	var id := "%s-%s" % [PREFIX[guest], key.get_slice("-", 1)]
	_why = {}
	var t0 := Time.get_ticks_msec()
	var best := {}
	var best_score := -1
	var tried := 0
	for t in tries:
		if (Time.get_ticks_msec() - t0) / 1000.0 > seconds:
			break
		tried += 1
		var rng := RandomNumberGenerator.new()
		rng.seed = hash("%s:%d:%d" % [id, base, t])
		var lv := _candidate(rng, spec, id)
		if lv.is_empty():
			continue
		var score := _judge(lv, spec, guest)
		if score > best_score:
			best_score = score
			best = lv
			if score >= 100:
				break
	if best.is_empty():
		print("%s: nada em %d tentativas %s" % [id, tried, str(_why)])
		return false
	_save(best, spec, guest)
	print("%s: ok, nota %d em %d tentativas %s" % [id, best_score, tried, str(_why)])
	return true


## Mapa, invasores e um posicionamento da mão que vence; {} se não achou.
func _candidate(rng: RandomNumberGenerator, spec: Dictionary, id: String) -> Dictionary:
	var grid: Array = []
	for y in 6:
		grid.append([".", ".", ".", ".", ".", "."])
	if spec.has("river"):
		_strip(rng, grid, "~", rng.randi_range(spec["river"][0], spec["river"][1]))
	if spec.has("trail"):
		_strip(rng, grid, "=", rng.randi_range(spec["trail"][0], spec["trail"][1]))
	for k in rng.randi_range(spec["rock"][0], spec["rock"][1]):
		var c := Vector2i(rng.randi_range(0, 5), rng.randi_range(0, 5))
		if grid[c.y][c.x] == ".":
			grid[c.y][c.x] = "#"
	var hand: Array = spec["hand"]
	var is_cuca: bool = hand.has("cuca")
	var lv := {
		"id": id, "chapter": 2 if spec.has("river") else 1, "name": spec["name"], "hint": spec["hint"], "period": "dia",
		"map": grid.map(func(r): return "".join(r)), "enemies": [], "hand": hand,
		"par": hand.size() - (1 if is_cuca else 0), "margin_cap": 25.0, "tutorial": bool(spec.get("tutorial", false)), "meta": {},
	}
	# Construtivo: primeiro o time (sem a peça a mais), depois invasores onde ele alcança; fica o
	# primeiro sorteio que vence com o evento pedido e em que ninguém do time sobra.
	var team: Array = hand.slice(0, hand.size() - 1) if is_cuca else hand
	for k in PLACE_DRAWS:
		var pl := _placement(rng, lv, team)
		if pl.is_empty():
			continue
		var reach: Array = []
		var busy := {}
		for p in pl:
			busy[p["cell"]] = true
			reach.append_array(Rules.reach_cells(lv, pl, p))
		var floor_ok: Array = [".", "=", "~"] if spec.get("wade", false) else [".", "="]
		reach = reach.filter(func(c): return grid[c.y][c.x] in floor_ok and not busy.has(c))
		if reach.is_empty():
			continue
		for j in ENEMY_DRAWS:
			lv["enemies"] = _enemies(rng, spec["enemies"], reach, busy)
			if (lv["enemies"] as Array).size() < (spec["enemies"] as Array).size():
				continue
			var r := Rules.resolve(lv, pl, 1)
			if r["win"] and _has_event(r["events"], str(spec["need"])) and _all_needed(lv, pl):
				if is_cuca and not _cuca_route(lv):
					continue
				return _tighten(rng, lv, pl)
	return {}


## Fecha rotas a mais com pedras: enquanto houver mais de MAX_ROUTES soluções, põe uma pedra numa
## casa que só outra solução usa. O posicionamento sorteado continua vencendo.
func _tighten(rng: RandomNumberGenerator, lv: Dictionary, base: Array) -> Dictionary:
	var keep := {}
	for p in base:
		keep[p["cell"]] = true
	for e in lv["enemies"]:
		keep[Vector2i(e["x"], e["y"])] = true
	for step in 14:
		var r := Rules.solve(lv, 1, int(lv["par"]))
		if int(r["par"]) != int(lv["par"]) or int(r["count"]) <= MAX_ROUTES:
			return lv
		var options: Array = []
		for sol in _solutions(lv):
			for p in sol:
				if not keep.has(p["cell"]) and Rules.tile(lv, p["cell"]) == ".":
					options.append(p["cell"])
		if options.is_empty():
			return lv
		var c: Vector2i = options[rng.randi_range(0, options.size() - 1)]
		var row: String = lv["map"][c.y]
		var old: Array = (lv["map"] as Array).duplicate()
		lv["map"][c.y] = row.left(c.x) + "#" + row.substr(c.x + 1)
		keep[c] = true
		if not Rules.resolve(lv, base, 1)["win"]:
			lv["map"] = old
	return lv


func _solutions(lv: Dictionary) -> Array:
	var team := lv.duplicate(true)
	if (lv["hand"] as Array).has("cuca"):
		team["hand"] = (lv["hand"] as Array).slice(0, int(lv["par"]))
	return Rules.solutions(team, 1)


## Antes de gastar busca: algum time com a Cuca no lugar de um dos outros vence?
func _cuca_route(lv: Dictionary) -> bool:
	var others: Array = (lv["hand"] as Array).slice(0, int(lv["par"]))
	for skip in others.size():
		var sub := lv.duplicate(true)
		sub["hand"] = others.duplicate()
		(sub["hand"] as Array).remove_at(skip)
		(sub["hand"] as Array).append("cuca")
		if int(Rules.solve(sub, 1, 99, 1)["par"]) == int(lv["par"]):
			return true
	return false


func _enemies(rng: RandomNumberGenerator, types: Array, reach: Array, busy: Dictionary) -> Array:
	var out: Array = []
	var taken := {}
	for etype in types:
		for tries in 10:
			var c: Vector2i = reach[rng.randi_range(0, reach.size() - 1)]
			if not taken.has(c):
				taken[c] = true
				out.append({"type": etype, "x": c.x, "y": c.y})
				break
	return out


func _all_needed(lv: Dictionary, pl: Array) -> bool:
	for i in pl.size():
		var less := pl.duplicate()
		less.remove_at(i)
		if Rules.resolve(lv, less, 1)["win"]:
			return false
	return true


## Tira de `n` casas ligadas de `sym` (rio ou trilha), andando pela mata.
func _strip(rng: RandomNumberGenerator, grid: Array, sym: String, n: int) -> void:
	var c := Vector2i(rng.randi_range(0, 5), rng.randi_range(0, 5))
	var dir: Vector2i = Rules.DIRS[rng.randi_range(0, 3)]
	for k in n * 4:
		if n <= 0:
			return
		if grid[c.y][c.x] == ".":
			grid[c.y][c.x] = sym
			n -= 1
		if rng.randi() % 3 == 0:
			dir = Rules.DIRS[rng.randi_range(0, 3)]
		var next := c + dir
		if Rules.inside(next):
			c = next
		else:
			dir = Rules.DIRS[rng.randi_range(0, 3)]


func _placement(rng: RandomNumberGenerator, lv: Dictionary, team: Array) -> Array:
	var out: Array = []
	var order: Array = team.filter(func(g): return not Rules.is_targeted(g)) + team.filter(func(g): return Rules.is_targeted(g))
	for gid in order:
		var placed := false
		for tries in 12:
			var p := {"type": gid, "cell": Vector2i(rng.randi_range(0, 5), rng.randi_range(0, 5)), "dir": rng.randi_range(0, 3)}
			if Rules.is_targeted(gid):
				var spots: Array = []
				for q in out:
					spots.append_array(Rules.reach_cells(lv, out, q))
				if spots.is_empty():
					return []
				p["target"] = spots[rng.randi_range(0, spots.size() - 1)]
			if Rules.placement_error(lv, out, gid, p["cell"], -1, p.get("target")) == "":
				out.append(p)
				placed = true
				break
		if not placed:
			return []
	return out


func _has_event(events: Array, need: String) -> bool:
	if need == "":
		return true
	for ev in events:
		if ev["kind"] == need:
			if need == "mark":
				return int(ev["id"]) >= 0
			if need == "dance":
				return not (ev["cells"] as Array).is_empty()
			return true
	return false


## Nota da fase; -1 = reprovada. Poucas soluções e cadeia valem mais.
func _judge(lv: Dictionary, spec: Dictionary, guest: String) -> int:
	if guest == "cuca" and not Validator.cuca_tags(lv).is_empty():
		return _no("cuca sem rota")
	if int(lv["par"]) > 1 and int(Rules.solve(lv, 1, int(lv["par"]) - 1, 1)["par"]) != -1:
		return _no("par menor")
	var r1 := Rules.solve(lv, 1, int(lv["par"]))
	if int(r1["par"]) != int(lv["par"]):
		return _no("sem par")
	var tags: Array = Validator.level_tags(lv)
	if not tags.is_empty():
		return _no(str(tags[0]).get_slice("(", 0))
	var example: Dictionary = Rules.resolve(lv, r1["example"], 1)
	if guest != "cuca" and not _has_event(example["events"], str(spec["need"])):
		return _no("sem o evento")
	var score := 60 - 8 * int(r1["count"])
	var kinds := {}
	for ev in example["events"]:
		kinds[ev["kind"]] = true
	for k in ["bump", "tonto", "burn", "splash", "drown", "shield_block"]:
		if kinds.has(k):
			score += 10
	if lv["tutorial"]:
		score += 20
	return maxi(0, score)


func _no(reason: String) -> int:
	_why[reason] = int(_why.get(reason, 0)) + 1
	return -1


func _save(lv: Dictionary, spec: Dictionary, guest: String) -> void:
	var rows: Array = lv["map"].map(func(r): return "    " + JSON.stringify(r))
	var foes: Array = lv["enemies"].map(func(e): return '    {"type": "%s", "x": %d, "y": %d}' % [e["type"], e["x"], e["y"]])
	var text := "{\n  \"id\": \"%s\",\n  \"guest\": \"%s\",\n  \"chapter\": %d,\n  \"name\": %s,\n  \"hint\": %s,\n  \"period\": \"%s\",\n" % [
		lv["id"], guest, lv["chapter"], JSON.stringify(lv["name"]), JSON.stringify(lv["hint"]), lv["period"]]
	text += "  \"map\": [\n%s\n  ],\n  \"enemies\": [\n%s\n  ],\n  \"hand\": %s,\n  \"par\": %d,\n  \"margin_cap\": 25,\n  \"tutorial\": %s,\n  \"meta\": {\"teaches\": %s}\n}\n" % [
		",\n".join(rows), ",\n".join(foes), JSON.stringify(lv["hand"]), lv["par"], str(lv["tutorial"]), JSON.stringify(spec["teaches"])]
	var f := FileAccess.open(OUT.path_join(str(lv["id"]) + ".json"), FileAccess.WRITE)
	f.store_string(text)
	f.close()
