extends SceneTree
## Valida todas as fases de todos os capítulos (data/levels/*, exceto pastas "_").
## Aplica as regras 1 a 4 da RULES seção 10 (fases tutorial são isentas das regras 3 e 4).
## Uso: bash tools/godot.sh validate [-- --write-meta]
##   --write-meta grava meta.solutions_nv1 e meta.recommended_power nos JSON.

const Rules = preload("res://scripts/rules.gd")

const MAX_SOLUTIONS := 6          # RULES 10.3
const POWER_GAIN := 5             # recommended_power: vitórias >= 5x as do Poder 1


func _init() -> void:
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
	print("%d fases." % n)
	print("RESULTADO: ", "TODAS OK" if ok else "HA PROBLEMAS")
	quit(0 if ok else 1)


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
		ex.append(s)
	print("Fase %s %-24s par=%d solucoes=%d nv1=%d nv2=%d ex=%s  %s %dms" % [
		lv["id"], lv["name"], r1["par"], r1["count"], wins1, wins2, " ".join(ex),
		"[OK]" if tags.is_empty() else " ".join(tags.map(func(t): return "[" + t + "]")),
		Time.get_ticks_msec() - t0])
	if write_meta:
		_write_meta(lv, r1, wins1, wins2)
	return tags.is_empty()


func _write_meta(lv: Dictionary, r1: Dictionary, wins1: int, wins2: int) -> void:
	var recommended := 1
	if wins1 > 0 and wins2 >= POWER_GAIN * wins1:
		recommended = 2
	elif wins1 > 0:
		var wins3 := _total(Rules.solve(lv, 3))
		if wins3 >= POWER_GAIN * wins1:
			recommended = 3
	var path: String = lv["path"]
	var raw: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	if not raw is Dictionary:
		return
	var data: Dictionary = _ints(raw)
	var meta: Dictionary = data.get("meta", {})
	meta["solutions_nv1"] = r1["count"]
	meta["recommended_power"] = recommended
	data["meta"] = meta
	var f := FileAccess.open(path, FileAccess.WRITE)
	if f == null:
		print("ERRO: não consegui gravar ", path)
		return
	f.store_string(JSON.stringify(data, "  ", false) + "\n")
	f.close()


## JSON lê todo número como float; devolve inteiros onde o valor é inteiro.
func _ints(v: Variant) -> Variant:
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
