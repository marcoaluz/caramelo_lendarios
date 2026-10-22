extends SceneTree
## Mede o solucionador (Rules.solve) em todas as fases reais e em 3 fases sintéticas
## de pior caso (mapa aberto, 6 invasores, mão caramelo/saci/iara).
## Uso: bash tools/godot.sh bench [<arquivo.md>] [--reps N] [--quatro]
## --quatro inclui sint_d (4 guardiões; informativa, demora).
## Imprime uma tabela Markdown; com <arquivo.md> grava também no arquivo (ex.: reports/bench_depois.md).
## Tempo = melhor de N execuções (padrão 2) de solve(lv, 1) e de solve(lv, 2).
## Fases sintéticas fixas (sem sorteio): o resultado é determinístico.

const Rules = preload("res://scripts/rules.gd")

## Pior caso: mapa sem pedra, 6 invasores, a mão inteira com os 3 guardiões habilitados.
## O rio muda de tamanho entre as três (mais rio = mais casas para a Iara).
const SYNTHETIC := [
	{"id": "sint_a", "name": "Aberto, rio 1 casa",
		"map": ["......", "......", "...~..", "......", "......", "......"],
		"enemies": [["lenhador", 0, 0], ["grileiro", 5, 0], ["turista", 1, 3],
			["trator", 4, 4], ["lenhador", 2, 5], ["grileiro", 5, 2]]},
	{"id": "sint_b", "name": "Aberto, rio 3 casas",
		"map": ["......", "..~...", "..~...", "..~...", "......", "......"],
		"enemies": [["lenhador", 0, 0], ["turista", 4, 1], ["grileiro", 1, 2],
			["lenhador", 4, 3], ["trator", 3, 5], ["turista", 0, 5]]},
	{"id": "sint_c", "name": "Aberto, rio 6 casas",
		"map": ["......", "......", "......", "~~~~~~", "......", "......"],
		"enemies": [["lenhador", 1, 0], ["grileiro", 4, 1], ["turista", 2, 2],
			["lenhador", 0, 4], ["trator", 3, 4], ["grileiro", 5, 5]]},
]
## Informativa (fora da meta do P04): 4 guardiões, 2 direcionais, mapa de sint_c.
const SYNTHETIC_4 := [
	{"id": "sint_d", "name": "Aberto, rio 6, mão de 4",
		"hand": ["caramelo", "caramelo", "saci", "iara"],
		"map": ["......", "......", "......", "~~~~~~", "......", "......"],
		"enemies": [["lenhador", 1, 0], ["grileiro", 4, 1], ["turista", 2, 2],
			["lenhador", 0, 4], ["trator", 3, 4], ["grileiro", 5, 5]]},
]


func _init() -> void:
	var args := OS.get_cmdline_user_args()
	var out_path := ""
	var reps := 2
	var four := false
	var i := 0
	while i < args.size():
		if args[i] == "--reps" and i + 1 < args.size():
			reps = maxi(1, int(args[i + 1]))
			i += 2
			continue
		if args[i] == "--quatro":
			four = true
			i += 1
			continue
		out_path = args[i]
		i += 1
	var levels: Array = []
	for lv in LevelLoader.load_all():
		if not lv.has("error"):
			levels.append(lv)
	for s in SYNTHETIC:
		levels.append(_synthetic(s))
	if four:
		for s in SYNTHETIC_4:
			levels.append(_synthetic(s))
	var lines: Array = []
	lines.append("# Benchmark do solucionador")
	lines.append("")
	lines.append("- Godot: %s" % Engine.get_version_info()["string"])
	lines.append("- Tempo: melhor de %d execuções, em ms (Poder 1 e Poder 2, `max_size` livre)." % reps)
	lines.append("- `vitórias` = soma de `by_size` (todas as soluções de todos os tamanhos).")
	lines.append("")
	lines.append("| Fase | Nome | Guardiões | Invasores | par | soluções (Nv1) | vitórias Nv1 | vitórias Nv2 | ms Nv1 | ms Nv2 | exemplo |")
	lines.append("| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |")
	var total_ms := 0.0
	for lv in levels:
		var b1 := _measure(lv, 1, reps)
		var b2 := _measure(lv, 2, reps)
		var r1: Dictionary = b1["r"]
		var r2: Dictionary = b2["r"]
		total_ms += float(b1["ms"]) + float(b2["ms"])
		var hand: Array = lv["hand"]
		var enemies: Array = lv["enemies"]
		lines.append("| %s | %s | %d | %d | %d | %d | %d | %d | %.1f | %.1f | %s |" % [
			lv["id"], lv["name"], hand.size(), enemies.size(), r1["par"], r1["count"],
			_total(r1), _total(r2), b1["ms"], b2["ms"], _fmt_ex(r1["example"])])
		print(lines[lines.size() - 1])
	lines.append("")
	lines.append("Total: %.1f ms" % total_ms)
	var text := "\n".join(lines) + "\n"
	print("")
	print(text)
	if out_path != "":
		var f := FileAccess.open(out_path, FileAccess.WRITE)
		if f == null:
			print("ERRO: não consegui gravar ", out_path)
			quit(1)
			return
		f.store_string(text)
		f.close()
		print("gravado: ", out_path)
	quit(0)


func _synthetic(s: Dictionary) -> Dictionary:
	var enemies: Array = []
	for e in s["enemies"]:
		enemies.append({"type": e[0], "x": e[1], "y": e[2]})
	return {"id": s["id"], "name": s["name"], "map": s["map"], "enemies": enemies,
		"hand": s.get("hand", ["caramelo", "saci", "iara"]), "par": 3, "period": "dia", "tutorial": false,
		"margin_cap": 25}


func _measure(lv: Dictionary, power: int, reps: int) -> Dictionary:
	var best := INF
	var r: Dictionary = {}
	for k in reps:
		var t0 := Time.get_ticks_usec()
		r = Rules.solve(lv, power)
		var ms := float(Time.get_ticks_usec() - t0) / 1000.0
		best = minf(best, ms)
	return {"ms": best, "r": r}


func _total(r: Dictionary) -> int:
	var t := 0
	for k in r["by_size"]:
		t += int(r["by_size"][k])
	return t


func _fmt_ex(ex: Array) -> String:
	var out: Array = []
	for p in ex:
		var s: String = "%s(%d,%d)" % [p["type"], p["cell"].x, p["cell"].y]
		if p["type"] == "caramelo":
			s += "^>v<"[p["dir"]]
		out.append(s)
	return " ".join(out) if not out.is_empty() else "-"
