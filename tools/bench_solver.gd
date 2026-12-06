extends SceneTree
## Mede o solucionador (Rules.solve) em todas as fases reais e em 3 fases sintéticas
## de pior caso (mapa aberto, 6 invasores, mão caramelo/saci/iara).
## Uso: bash tools/godot.sh bench [<arquivo.md>] [--reps N] [--quatro] [--p10] [--p11] [--p13]
## --quatro inclui sint_d (4 guardiões; informativa, demora).
## --p10 inclui as fases de pior caso do P10 (Boto, Garimpeiro, drone; meta < 5 s cada).
## --p11 inclui as fases de pior caso do P11 (Cobra Grande em rio grande; meta < 5 s cada).
## --p13 inclui as fases de pior caso do P13 (Lobisomem em mão de 4; meta < 5 s cada).
## --p14 / --p15: Mula sem Cabeça / Mãe-de-Ouro em mão de 4 (meta < 5 s cada).
## --p22: ET de Varginha em mão de 4 (até 24 alvos por casa; meta < 5 s cada).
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
## P10 (--p10): mão caramelo/saci/iara/boto (par 4), 6x6 com rio, 5 invasores com Garimpeiro
## e drone (antes do P10 a fase 0 do Garimpeiro forçava a busca direta: 6–13 s cada); e o pior
## caso achado com o Boto penúltimo (curupira/caramelo/boto/saci).
const P10_HAND := ["caramelo", "saci", "iara", "boto"]
const SYNTHETIC_P10 := [
	{"id": "p10_a", "name": "Rio torto, 5 invasores", "hand": P10_HAND,
		"map": ["......", "..~...", "..~...", "..~~..", "......", "......"],
		"enemies": [["grileiro", 0, 0], ["lenhador", 5, 1], ["turista", 4, 4], ["garimpeiro", 1, 3], ["drone", 4, 2]]},
	{"id": "p10_b", "name": "Rio na linha 3, 5 invasores", "hand": P10_HAND,
		"map": ["......", "......", "......", "~~~~~~", "......", "......"],
		"enemies": [["grileiro", 1, 1], ["lenhador", 4, 0], ["turista", 2, 5], ["garimpeiro", 3, 2], ["drone", 0, 5]]},
	{"id": "p10_c", "name": "Rio curto e pedras, 5 invasores", "hand": P10_HAND,
		"map": ["......", ".#....", "...~..", "...~..", "....#.", "......"],
		"enemies": [["grileiro", 0, 2], ["lenhador", 5, 5], ["turista", 2, 0], ["garimpeiro", 4, 3], ["drone", 1, 4]]},
	{"id": "p10_d", "name": "Rio no alto, 5 invasores", "hand": P10_HAND,
		"map": ["...~..", "...~..", "...~..", "......", ".#....", "......"],
		"enemies": [["grileiro", 5, 0], ["lenhador", 0, 4], ["turista", 4, 2], ["garimpeiro", 2, 2], ["drone", 5, 4]]},
	# Piores mapas achados numa varredura de mãos de 4 com Boto (antes da otimização 8: ~26 s e ~8 s).
	{"id": "p10_e", "name": "Boto por último, 3 direcionais", "hand": ["curupira", "caramelo", "caramelo", "boto"],
		"map": [".....~", ".....~", ".....~", ".....~", "....~.", "....#."],
		"enemies": [["grileiro", 4, 0], ["lenhador", 3, 4], ["turista", 4, 1], ["garimpeiro", 0, 2], ["drone", 1, 2]]},
	{"id": "p10_f", "name": "Boto penúltimo, Influencer", "hand": ["curupira", "caramelo", "boto", "saci"],
		"map": ["..~...", "...~..", "...~..", "...~..", "...~..", "....~."],
		"enemies": [["grileiro", 0, 3], ["influencer", 4, 5], ["turista", 1, 3], ["garimpeiro", 4, 3], ["drone", 2, 0]]},
]
## P11 (--p11): Cobra Grande em rio grande, onde R ∪ M cobre quase o mapa. Piores casos de uma
## varredura de mãos de 4 com a Cobra (pior tempo antes do P11-solver, entre Nv1 e Nv2, no nome).
const LAGOA := ["......", ".~~~..", ".~~~..", ".~~~..", "......", "......"]
const SERPENTE := ["~~~~~.", "....~.", ".~~~~.", ".~....", ".~~~~~", "......"]
const P11_SEIS := [["lenhador", 1, 0], ["grileiro", 4, 1], ["turista", 2, 2], ["lenhador", 0, 4], ["trator", 3, 4], ["grileiro", 5, 5]]
const SYNTHETIC_P11 := [
	{"id": "p11_a", "name": "Cobra última, lagoa, drone (antes 47 s)", "hand": ["curupira", "caramelo", "caramelo", "cobra"], "map": LAGOA,
		"enemies": [["grileiro", 0, 2], ["influencer", 5, 5], ["turista", 1, 0], ["garimpeiro", 4, 3], ["drone", 2, 0]]},
	{"id": "p11_b", "name": "Cobra última, serpente, 6 invasores (antes ~4 min)", "hand": ["curupira", "caramelo", "caramelo", "cobra"], "map": SERPENTE,
		"enemies": P11_SEIS},
	{"id": "p11_c", "name": "Cobra penúltima, Saci, serpente (antes 16 s)", "hand": ["caramelo", "caramelo", "cobra", "saci"], "map": SERPENTE,
		"enemies": P11_SEIS},
	{"id": "p11_d", "name": "Cobra antes do Boto, serpente (antes 22 s)", "hand": ["curupira", "caramelo", "cobra", "boto"], "map": SERPENTE,
		"enemies": [["grileiro", 0, 0], ["lenhador", 5, 1], ["turista", 4, 4], ["garimpeiro", 1, 3], ["drone", 4, 2]]},
]
## P13 (--p13): Lobisomem na mão de 4 (meta < 5 s cada). De dia o teto 3P fica frouxo (RULES 4.10, item 10).
const SYNTHETIC_P13 := [
	{"id": "p13_a", "name": "Lobisomem, mapa aberto, dia", "hand": ["curupira", "caramelo", "saci", "lobisomem"],
		"map": ["......", "......", "......", "......", "......", "......"], "period": "dia",
		"enemies": [["lenhador", 1, 0], ["grileiro", 4, 1], ["turista", 2, 2], ["lenhador", 0, 4], ["trator", 3, 4], ["grileiro", 5, 5]]},
	{"id": "p13_b", "name": "Lobisomem, rio e Influencer, dia", "hand": ["caramelo", "caramelo", "iara", "lobisomem"],
		"map": ["......", "..~...", "..~...", "..~~..", "......", "......"], "period": "dia",
		"enemies": [["grileiro", 0, 0], ["influencer", 5, 1], ["turista", 4, 4], ["garimpeiro", 1, 3], ["drone", 4, 2]]},
	{"id": "p13_c", "name": "Lobisomem, Saci e Boto, noite", "hand": ["caramelo", "saci", "boto", "lobisomem"],
		"map": ["......", "......", "......", "~~~~~~", "......", "......"], "period": "noite",
		"enemies": [["grileiro", 1, 1], ["lenhador", 4, 0], ["turista", 2, 5], ["garimpeiro", 3, 2], ["drone", 0, 5]]},
	{"id": "p13_d", "name": "Lobisomem duplo, Batatao, dia", "hand": ["batatao", "caramelo", "lobisomem", "lobisomem"],
		"map": ["......", ".#....", "......", "....#.", "......", "......"], "period": "dia",
		"enemies": [["lenhador", 1, 0], ["grileiro", 4, 1], ["trator", 2, 2], ["lenhador", 0, 4], ["trator", 3, 4], ["grileiro", 5, 5]]},
]
## P14 (--p14): Mula sem Cabeça na mão de 4 (meta < 5 s cada). Ela age primeiro, sem idle_mula
## (RULES 4.12 item 12): todas as direções viram ramos, e o fogo muda os empurrões do Caramelo.
const SYNTHETIC_P14 := [
	{"id": "p14_a", "name": "Mula + 2 Caramelos + Saci, aberto", "hand": ["mula", "caramelo", "caramelo", "saci"],
		"map": ["......", "......", "......", "......", "......", "......"],
		"enemies": [["lenhador", 1, 0], ["grileiro", 4, 1], ["turista", 2, 2], ["lenhador", 0, 4], ["trator", 3, 4], ["grileiro", 5, 5]]},
	{"id": "p14_b", "name": "Mula dupla + Caramelo + Batatao, trilha", "hand": ["mula", "mula", "caramelo", "batatao"],
		"map": ["......", ".====.", "......", "..~~..", "......", "......"],
		"enemies": [["grileiro", 0, 0], ["influencer", 5, 1], ["turista", 4, 4], ["garimpeiro", 2, 3], ["drone", 4, 2]]},
	{"id": "p14_c", "name": "Curupira + Mula + Caramelo + Cobra, serpente", "hand": ["curupira", "mula", "caramelo", "cobra"],
		"map": SERPENTE, "enemies": P11_SEIS},
	{"id": "p14_d", "name": "Mula + Caramelo + Boto + Lobisomem, noite", "hand": ["mula", "caramelo", "boto", "lobisomem"],
		"map": ["......", "......", "......", "~~~~~~", "......", "......"], "period": "noite",
		"enemies": [["grileiro", 1, 1], ["lenhador", 4, 0], ["turista", 2, 5], ["influencer", 3, 2], ["drone", 0, 5]]},
]

## P15 (--p15): Mãe-de-Ouro na mão de 4 (meta < 5 s cada). Área de até 24 casas (anula as podas
## por alcance); o touch_mae_de_ouro só olha quem já está com vida <= P (RULES 4.11 item 11).
const SYNTHETIC_P15 := [
	{"id": "p15_a", "name": "Mae + Lobisomem + Caramelo + Saci, aberto", "hand": ["caramelo", "saci", "lobisomem", "mae_de_ouro"],
		"map": ["......", "......", "......", "......", "......", "......"],
		"enemies": [["lenhador", 1, 0], ["grileiro", 4, 1], ["turista", 2, 2], ["lenhador", 0, 4], ["trator", 3, 4], ["grileiro", 5, 5]]},
	{"id": "p15_b", "name": "Mae dupla + Curupira + Caramelo, Influencer", "hand": ["curupira", "caramelo", "mae_de_ouro", "mae_de_ouro"],
		"map": ["......", "..~...", "..~...", "..~~..", "......", "......"],
		"enemies": [["grileiro", 0, 0], ["influencer", 5, 1], ["turista", 4, 4], ["garimpeiro", 1, 3], ["lenhador", 4, 2]]},
	{"id": "p15_c", "name": "Mula + Caramelo + Boto + Mae, noite", "hand": ["mula", "caramelo", "boto", "mae_de_ouro"],
		"map": ["......", "......", "......", "~~~~~~", "......", "......"], "period": "noite",
		"enemies": [["grileiro", 1, 1], ["lenhador", 4, 0], ["turista", 2, 5], ["influencer", 3, 2], ["trator", 0, 5]]},
	{"id": "p15_d", "name": "Curupira + Caramelo + Cobra + Mae, serpente", "hand": ["curupira", "caramelo", "cobra", "mae_de_ouro"],
		"map": SERPENTE, "enemies": P11_SEIS},
]

## P22 (--p22): ET de Varginha na mão de 4 (meta < 5 s cada). Cada casa testa até 24 alvos
## (RULES 4.13.10); o touch_et_varginha só olha o abduzido. O ET age primeiro (poda dos alvos
## parados) ou depois de quem move (Mula, Caramelo, Cobra), sem a poda.
const SYNTHETIC_P22 := [
	{"id": "p22_a", "name": "ET + Saci + Boto + Iara, rio, drone", "hand": ["et_varginha", "saci", "boto", "iara"],
		"map": ["......", "..~...", "..~...", "..~~..", "......", "......"],
		"enemies": [["grileiro", 0, 0], ["lenhador", 5, 1], ["turista", 4, 4], ["garimpeiro", 1, 3], ["drone", 4, 2]]},
	{"id": "p22_b", "name": "Caramelo + ET + Saci + Iara, aberto", "hand": ["caramelo", "et_varginha", "saci", "iara"],
		"map": ["......", "......", "......", "~~~~~~", "......", "......"],
		"enemies": [["lenhador", 1, 0], ["grileiro", 4, 1], ["turista", 2, 2], ["lenhador", 0, 4], ["trator", 3, 4], ["grileiro", 5, 5]]},
	{"id": "p22_c", "name": "ET + ET + Saci + Boitata, trilha", "hand": ["et_varginha", "et_varginha", "saci", "boitata"],
		"map": ["......", "......", "......", "======", "......", "......"],
		"enemies": [["lenhador", 1, 0], ["grileiro", 4, 1], ["turista", 2, 2], ["lenhador", 0, 4], ["influencer", 3, 4]]},
	{"id": "p22_d", "name": "Curupira + ET + Cobra + Iara, serpente", "hand": ["curupira", "et_varginha", "cobra", "iara"],
		"map": SERPENTE, "enemies": P11_SEIS},
]


func _init() -> void:
	var args := OS.get_cmdline_user_args()
	var out_path := ""
	var reps := 2
	var four := false
	var p10 := false
	var p11 := false
	var p13 := false
	var p14 := false
	var p15 := false
	var p22 := false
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
		if args[i] == "--p10":
			p10 = true
			i += 1
			continue
		if args[i] == "--p11":
			p11 = true
			i += 1
			continue
		if args[i] == "--p13":
			p13 = true
			i += 1
			continue
		if args[i] == "--p14":
			p14 = true
			i += 1
			continue
		if args[i] == "--p15":
			p15 = true
			i += 1
			continue
		if args[i] == "--p22":
			p22 = true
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
	if p10:
		for s in SYNTHETIC_P10:
			levels.append(_synthetic(s))
	if p11:
		for s in SYNTHETIC_P11:
			levels.append(_synthetic(s))
	if p13:
		for s in SYNTHETIC_P13:
			levels.append(_synthetic(s))
	if p14:
		for s in SYNTHETIC_P14:
			levels.append(_synthetic(s))
	if p15:
		for s in SYNTHETIC_P15:
			levels.append(_synthetic(s))
	if p22:
		for s in SYNTHETIC_P22:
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
		"hand": s.get("hand", ["caramelo", "saci", "iara"]), "par": 3, "period": s.get("period", "dia"), "tutorial": false,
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
		if Rules.Guardians.GUARDIANS[p["type"]]["directional"]:
			s += "^>v<"[p["dir"]]
		if p.has("target"):
			s += "->(%d,%d)" % [p["target"].x, p["target"].y]
		out.append(s)
	return " ".join(out) if not out.is_empty() else "-"
