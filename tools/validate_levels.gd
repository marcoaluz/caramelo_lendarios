extends SceneTree
## Valida todas as fases de todos os capítulos (data/levels/*, exceto pastas "_").
## Aplica as regras 1 a 4 da RULES seção 10 (fases tutorial são isentas das regras 3 e 4).
## Uso: bash tools/godot.sh validate [-- --write-meta]
##   --write-meta grava meta.solutions_nv1, meta.recommended_power e meta.boost_power nos JSON.
## Depois das fases, checa o "jogador sem gastar" nas fases do jogo (RULES 10.6, PROGRESSAO §11).

const Rules = preload("res://scripts/rules.gd")
const Econ = preload("res://scripts/progress/economy.gd")

const MAX_SOLUTIONS := 6          # RULES 10.3
const POWER_GAIN := 5             # boost_power: vitórias >= 5x as do Poder 1

var _solved := {}                 # path -> {"r1", "recommended", "boost"} da varredura


func _init() -> void:
	LevelLoader.launch_override = 0  # o validador confere tudo em qualquer build (PROGRESSAO §18.3)
	var write_meta := OS.get_cmdline_user_args().has("--write-meta")
	var ok := true
	var n := 0
	for lv in LevelLoader.load_all():
		n += 1
		if lv.has("error"):
			print("Fase ??  ", lv["error"], "  [ERRO DE ESQUEMA]")
			ok = false
			continue
		if not _check(lv, write_meta):
			ok = false
	if not _check_free_player():
		ok = false
	var key_error := min_stars_error()
	if key_error != "":
		print("%s: %s" % [LevelLoader.MIN_STARS_PATH.trim_prefix("res://"), key_error])
		ok = false
	print("%d fases." % n)
	print("RESULTADO: ", "TODAS OK" if ok else "HA PROBLEMAS")
	quit(0 if ok else 1)


## PROGRESSAO §17.1: "" se data/capitulos.json está certo; o jogo é leniente, o validador não.
static func min_stars_error(path := LevelLoader.MIN_STARS_PATH) -> String:
	if not FileAccess.file_exists(path):
		return "arquivo não existe"
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	if not parsed is Dictionary:
		return "JSON inválido (esperava um objeto)"
	var data: Dictionary = _ints(parsed)
	if not data.get("format") is int or int(data["format"]) != 1:
		return "'format' precisa ser 1"
	if not data.get("min_stars") is Dictionary:
		return "'min_stars' precisa ser um objeto"
	var tops := {}  # pasta do capítulo que abre -> 3 x nº de fases do anterior
	var list := LevelLoader.GAME_CHAPTERS
	for b in range(1, list.size()):
		var prev := LevelLoader.valid_only(LevelLoader.load_chapter(list[b - 1]["dir"]))
		tops[str(list[b]["dir"]).get_file()] = 3 * prev.size()
	var mins: Dictionary = data["min_stars"]
	for key in mins:
		if not tops.has(key):
			return "chave desconhecida '%s'" % key
		var v: Variant = mins[key]
		if key == "cap1_mata" and v is int and int(v) != 0:  # PROGRESSAO §21.3
			return "cap1_mata não tem efeito (A Mata abre sempre); use 0"
		if not v is int or int(v) < 0 or int(v) > int(tops[key]):
			return "'%s' precisa ser inteiro de 0 a %d (veio %s)" % [key, tops[key], str(v)]
	return ""


func _total(r: Dictionary) -> int:
	var t := 0
	for k in r["by_size"]:
		t += int(r["by_size"][k])
	return t


func _check(lv: Dictionary, write_meta: bool) -> bool:
	var t0 := Time.get_ticks_msec()
	var r1 := Rules.solve(lv, 1)
	var r2 := Rules.solve(lv, 2)
	var wins1 := _total(r1)
	var wins2 := _total(r2)
	var recommended := _recommended(lv, r1, r2)
	var boost := _boost(lv, wins1, wins2)
	_solved[lv["path"]] = {"r1": r1, "recommended": recommended, "boost": boost}
	var tutorial: bool = lv["tutorial"]
	var tags: Array = []
	var declared: int = lv["par"]
	if r1["par"] == -1:  # regra 1
		tags.append("SEM SOLUCAO")
	elif r1["par"] != declared:  # regras 1 e 2
		tags.append("PAR ERRADO (declarado %d, real %d)" % [declared, r1["par"]])
	if not tutorial:
		if r1["par"] != -1 and (r1["count"] < 1 or r1["count"] > MAX_SOLUTIONS):  # regra 3
			tags.append("MUITAS SOLUCOES (%d)" % r1["count"])
		var cap: float = lv["margin_cap"]  # regra 4
		var saves: bool = r1["par"] != -1 and r2["par"] != -1 and r2["par"] < r1["par"] - 1
		if float(wins2) > cap * float(wins1) or saves:
			tags.append("MARGEM (Poder 2: %d vitórias, Poder 1: %d, teto x%s%s)" % [
				wins2, wins1, str(cap), ", Poder 2 economiza %d guardiões" % (r1["par"] - r2["par"]) if saves else ""])
	var ex: Array = []
	for p in r1["example"]:
		var s: String = "%s(%d,%d)" % [p["type"], p["cell"].x, p["cell"].y]
		if Rules.Guardians.GUARDIANS[p["type"]]["directional"]:
			s += "^>v<"[p["dir"]]
		if p.has("target"):
			s += "->(%d,%d)" % [p["target"].x, p["target"].y]
		ex.append(s)
	print("Fase %s %-24s par=%d solucoes=%d nv1=%d nv2=%d ex=%s  %s %dms" % [
		lv["id"], lv["name"], r1["par"], r1["count"], wins1, wins2, " ".join(ex),
		"[OK]" if tags.is_empty() else " ".join(tags.map(func(t): return "[" + t + "]")),
		Time.get_ticks_msec() - t0])
	if write_meta:
		_write_meta(lv, r1, recommended, boost)
	return tags.is_empty()


## RULES 9 / PROGRESSAO §11.1: menor Poder com alguma vitória (0 se nenhum).
func _recommended(lv: Dictionary, r1: Dictionary, r2: Dictionary) -> int:
	if int(r1["par"]) != -1:
		return 1
	if int(r2["par"]) != -1:
		return 2
	if int(Rules.solve(lv, 3)["par"]) != -1:
		return 3
	return 0


## PROGRESSAO §11.2: menor Poder com vitórias >= 5x as do Poder 1; senão 1 (só informa).
func _boost(lv: Dictionary, wins1: int, wins2: int) -> int:
	if wins1 > 0 and wins2 >= POWER_GAIN * wins1:
		return 2
	if wins1 > 0 and _total(Rules.solve(lv, 3)) >= POWER_GAIN * wins1:
		return 3
	return 1


## RULES 10.6 / PROGRESSAO §11.4-5: só as fases do jogo (sandbox fica fora).
func _check_free_player() -> bool:
	var levels := LevelLoader.load_game()
	var entries: Array = []
	var recommended := {}
	var boost := {}
	for i in levels.size():
		var lv: Dictionary = levels[i]
		var info: Dictionary = _solved.get(lv["path"], {})
		var r1: Dictionary = info["r1"] if info.has("r1") else Rules.solve(lv, 1)
		var ex: Array = r1["example"]
		# fase fora da varredura (path diferente): calcula aqui, nunca aprova por padrão
		if info.has("recommended"):
			recommended[lv["id"]] = int(info["recommended"])
			boost[lv["id"]] = int(info["boost"])
		else:
			var r2 := Rules.solve(lv, 2)
			recommended[lv["id"]] = _recommended(lv, r1, r2)
			boost[lv["id"]] = _boost(lv, _total(r1), _total(r2))
		var gold := 0
		if not ex.is_empty():
			gold = Econ.gold_count(Rules.resolve(lv, ex, 1)["events"])
		var last: bool = i == levels.size() - 1 or int(levels[i + 1]["book"]) != int(lv["book"])
		entries.append({
			"id": lv["id"], "book": int(lv["book"]), "last_of_book": last,
			"hand": lv["hand"], "par": int(lv["par"]), "example": ex, "gold": gold,
		})
	var rows: Array = Econ.simulate_free_player(entries)
	var failures: Array = Econ.free_player_failures(rows, recommended)
	for f in failures:  # PROGRESSAO §11.4: depois da última linha de fase
		print("Fase %s  [%s]" % [f["id"], f["tag"]])
	print(_free_player_summary(rows))
	var above: Array = Econ.boost_above_free(rows, boost)  # PROGRESSAO §11.6, só informa
	if above.is_empty():
		print("Poder que facilita acima de quem não gasta: 0 fases.")
	else:
		print("Poder que facilita acima de quem não gasta: %d fases (%s)." % [above.size(), " ".join(above)])
	return failures.is_empty()


func _free_player_summary(rows: Array) -> String:
	var three := 0
	var power2 := "nunca"
	for r in rows:
		var row: Dictionary = r
		if bool(row["three_stars"]):
			three += 1
		var lvls: Dictionary = row["levels"]
		if power2 == "nunca" and Econ.power_for_level(int(lvls["caramelo"])) >= 2:
			power2 = str(row["id"])
	var end_level := 1
	if not rows.is_empty():
		var last: Dictionary = rows[-1]
		var lvls_end: Dictionary = last["levels"]
		end_level = int(lvls_end["caramelo"])
	return "Jogador sem gastar: 3★ em %d/%d fases; Caramelo Nv%d (Poder %d) no fim; Poder 2 a partir de %s." % [
		three, rows.size(), end_level, Econ.power_for_level(end_level), power2]


func _write_meta(lv: Dictionary, r1: Dictionary, recommended: int, boost: int) -> void:
	var path: String = lv["path"]
	var raw: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	if not raw is Dictionary:
		return
	var data: Dictionary = _ints(raw)
	var meta: Dictionary = data.get("meta", {})
	meta["solutions_nv1"] = r1["count"]
	meta["recommended_power"] = recommended
	meta["boost_power"] = boost
	data["meta"] = meta
	var f := FileAccess.open(path, FileAccess.WRITE)
	if f == null:
		print("ERRO: não consegui gravar ", path)
		return
	f.store_string(JSON.stringify(data, "  ", false) + "\n")
	f.close()


## JSON lê todo número como float; devolve inteiros onde o valor é inteiro.
static func _ints(v: Variant) -> Variant:
	if v is Dictionary:
		var d: Dictionary = {}
		for k in v:
			d[k] = _ints(v[k])
		return d
	if v is Array:
		var a: Array = []
		for x in v:
			a.append(_ints(x))
		return a
	if v is float and v == floorf(v):
		return int(v)
	return v
