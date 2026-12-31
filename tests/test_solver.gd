extends "res://tests/base_test.gd"
## Solucionador (Rules.solve).

const Actions = preload("res://scripts/rules/actions.gd")

var _lv: Array = LevelLoader.load_chapter("res://data/levels/cap0_prototipo")

## Linha de base (saída de `godot.sh validate` no estado atual).
# Fase 9 passou de 6 para 3 e depois para 4 soluções nos redesenhos do P03 (ver docs/DECISOES.md).
const BASE_COUNTS := [3, 1, 1, 1, 1, 1, 1, 1, 4, 2]
## Linha de base do P04 (saída de `validate` e `margin` antes da otimização do solucionador):
## exemplo (primeira solução na ordem de busca) e vitórias somando todos os tamanhos.
const BASE_EXAMPLES := [
	"caramelo(3,0)v", "caramelo(0,2)>", "caramelo(2,0)v", "saci(2,2)",
	"caramelo(2,5)^ saci(4,4)", "iara(2,2)", "caramelo(3,0)v iara(4,2)",
	"caramelo(1,2)> saci(4,4) iara(2,3)", "caramelo(1,2)> saci(5,3) iara(4,5)",
	"caramelo(2,0)v saci(3,1) iara(1,2)",
]
const BASE_WINS := {
	1: [3, 1, 1, 1, 1, 1, 1, 1, 4, 2],
	2: [3, 1, 1, 1, 19, 1, 1, 12, 71, 19],
	3: [3, 1, 1, 1, 19, 1, 1, 63, 71, 84],
}
const ENEMY_TYPES := ["lenhador", "grileiro", "turista", "trator"]
const HAND_TYPES := ["caramelo", "saci", "iara", "boitata", "curupira", "galafuz", "boto", "cobra", "lobisomem"]
## O sorteio da mão usa só os 4 primeiros (a seed fixa dá os mesmos mapas de antes do Curupira);
## o Curupira entra por `with_curupira`, sem consumir o gerador.
const DRAWN_HAND_TYPES := 4


func test_solve_encontra_o_par_de_cada_fase() -> void:
	for i in _lv.size():
		var lv: Dictionary = _lv[i]
		eq(Rules.solve(lv, 1)["par"], lv["par"], "par da fase %d" % (i + 1))


func test_solve_contagens_iguais_a_linha_de_base() -> void:
	for i in _lv.size():
		var lv: Dictionary = _lv[i]
		eq(Rules.solve(lv, 1)["count"], BASE_COUNTS[i], "soluções da fase %d" % (i + 1))


func test_solve_max_size_limita_o_tamanho() -> void:
	var lv: Dictionary = _lv[4]
	var r := Rules.solve(lv, 1, 1)
	eq(r["par"], -1, "fase 5 não tem solução com 1 guardião")
	eq(r["count"], 0, "nenhuma contada")
	var r2 := Rules.solve(lv, 1, 2)
	eq(r2["par"], 2, "com max_size 2 acha")


func test_solve_max_size_menor_que_o_par_em_fase_de_3() -> void:
	var lv: Dictionary = _lv[7]
	eq(Rules.solve(lv, 1, 2)["par"], -1, "fase 8 precisa de 3")


func test_solve_poder_2_nunca_tem_menos_vitorias() -> void:
	for i in _lv.size():
		var lv: Dictionary = _lv[i]
		var t1 := 0
		for v in Rules.solve(lv, 1)["by_size"].values():
			t1 += v
		var t2 := 0
		for v in Rules.solve(lv, 2)["by_size"].values():
			t2 += v
		ok(t2 >= t1, "fase %d: Poder 2 tem %d vitórias, Poder 1 tem %d" % [i + 1, t2, t1])


func test_solve_exemplo_realmente_vence() -> void:
	for i in _lv.size():
		var lv: Dictionary = _lv[i]
		var ex: Array = Rules.solve(lv, 1)["example"]
		eq(ex.size(), lv["par"], "tamanho do exemplo da fase %d" % (i + 1))
		eq(resolver(lv, ex)["win"], true, "exemplo da fase %d vence" % (i + 1))


func test_solve_e_deterministico() -> void:
	var lv: Dictionary = _lv[4]
	eq(str(Rules.solve(lv, 1)), str(Rules.solve(lv, 1)), "mesma saída duas vezes")


# ---------------------------------------------------------------- P04

func _fmt(ex: Array) -> String:
	var out := []
	for p in ex:
		var t: String = "%s(%d,%d)" % [p["type"], p["cell"].x, p["cell"].y]
		if p["type"] == "caramelo":
			t += "^>v<"[p["dir"]]
		out.append(t)
	return " ".join(out)


func _total(r: Dictionary) -> int:
	var t := 0
	for k in r["by_size"]:
		t += int(r["by_size"][k])
	return t


func test_solve_exemplo_igual_a_linha_de_base() -> void:
	for i in _lv.size():
		var lv: Dictionary = _lv[i]
		eq(_fmt(Rules.solve(lv, 1)["example"]), BASE_EXAMPLES[i], "exemplo da fase %d" % (i + 1))


func test_solve_vitorias_por_poder_iguais_a_linha_de_base() -> void:
	for pw in BASE_WINS:
		var base: Array = BASE_WINS[pw]
		for i in _lv.size():
			var lv: Dictionary = _lv[i]
			var r := Rules.solve(lv, pw)
			eq(_total(r), base[i], "vitórias da fase %d em Poder %d" % [i + 1, pw])
			eq(r["complete"], true, "busca completa sem limit (fase %d)" % (i + 1))


func test_solve_limit_1_para_cedo_com_exemplo_vencedor() -> void:
	for i in _lv.size():
		var lv: Dictionary = _lv[i]
		var full := Rules.solve(lv, 1)
		var r := Rules.solve(lv, 1, 99, 1)
		eq(r["complete"], false, "limit=1 marca complete=false (fase %d)" % (i + 1))
		eq(r["count"], 1, "limit=1 conta 1 (fase %d)" % (i + 1))
		eq(r["par"], full["par"], "limit=1 acha o mesmo par (fase %d)" % (i + 1))
		eq(str(r["example"]), str(full["example"]), "limit=1 dá o mesmo exemplo (fase %d)" % (i + 1))
		eq(resolver(lv, r["example"])["win"], true, "exemplo com limit=1 vence (fase %d)" % (i + 1))


func test_solve_limit_maior_que_o_total_e_completo() -> void:
	var lv: Dictionary = _lv[8]
	var full := Rules.solve(lv, 2)
	var r := Rules.solve(lv, 2, 99, _total(full) + 1)
	eq(r["complete"], true, "limit acima do total: busca completa")
	eq(str(r["by_size"]), str(full["by_size"]), "mesmas contagens")
	var cut := Rules.solve(lv, 2, 99, _total(full))
	eq(cut["complete"], false, "limit igual ao total para na última")
	eq(_total(cut), _total(full), "e conta todas")


func test_solve_fase_sem_solucao_par_menos_1() -> void:
	# Tratorzão (3 de vida, não sai do lugar) só com o Caramelo: 1 de dano, sem Bateu.
	var lv := fase(["......", "..R...", "......", "......", "......", "......"], ["caramelo"])
	var r := Rules.solve(lv)
	eq(r["par"], -1, "sem solução: par -1")
	eq(r["count"], 0, "nenhuma solução")
	eq(r["example"], [], "sem exemplo")
	eq(r["complete"], true, "busca completa")
	var r2 := Rules.solve(lv, 1, 99, 1)
	eq(r2["par"], -1, "com limit também")
	eq(r2["complete"], true, "limit não atingido: completa")


func test_solve_assinatura_tem_as_5_chaves() -> void:
	var r := Rules.solve(_lv[0])
	for k in ["par", "count", "example", "by_size", "complete"]:
		ok(r.has(k), "solve devolve %s" % k)


## Fase sorteada (seed fixa) para comparar a busca rápida com a direta.
func _rand_level(rng: RandomNumberGenerator, max_hand: int, rocks := Vector2i(3, 9), with_curupira := false, with_batatao := false, fixed_hand := [], with_garimpeiro := false, with_drone := false) -> Dictionary:
	var grid := []
	for y in 6:
		grid.append([".", ".", ".", ".", ".", "."])
	for i in rng.randi_range(1, 5):
		grid[rng.randi_range(0, 5)][rng.randi_range(0, 5)] = "~"
	for i in rng.randi_range(rocks.x, rocks.y):
		grid[rng.randi_range(0, 5)][rng.randi_range(0, 5)] = "#"
	for i in rng.randi_range(0, 4):
		var tx := rng.randi_range(0, 5)
		var ty := rng.randi_range(0, 5)
		if grid[ty][tx] == ".":
			grid[ty][tx] = "="
	var enemies := []
	var used := {}
	var want := rng.randi_range(1, 5)
	for t in 100:
		if enemies.size() >= want:
			break
		var x := rng.randi_range(0, 5)
		var y := rng.randi_range(0, 5)
		if used.has(Vector2i(x, y)) or grid[y][x] == "#" or grid[y][x] == "=":
			continue
		used[Vector2i(x, y)] = true
		enemies.append({"type": ENEMY_TYPES[rng.randi() % ENEMY_TYPES.size()], "x": x, "y": y})
	var hand := []
	for i in rng.randi_range(1, max_hand):
		hand.append(HAND_TYPES[rng.randi() % DRAWN_HAND_TYPES])
	if with_curupira:  # mão fixa com Caramelo para o Curupira ter o que empurrar (não consome o gerador)
		hand = ["caramelo", "curupira"]
		if max_hand > 2:
			hand.append(HAND_TYPES[1])
	if with_batatao:  # Batatão seguido do Boitatá (age depois e pode cair no caminho da bola): exercita o _replay
		hand = ["batatao", "boitata"]
		if max_hand > 2:
			hand.append(HAND_TYPES[1])
	if not fixed_hand.is_empty():  # mão fixa aplicada depois de todo o sorteio (não muda as demais fases)
		hand = fixed_hand.duplicate()
		enemies = enemies.slice(0, 1)  # um só invasor: sem isso quase nenhuma fase é vencível
	if with_garimpeiro:  # P09: o 1o invasor vira Garimpeiro (troca de tipo; não consome o gerador)
		if not enemies.is_empty():
			enemies[0]["type"] = "garimpeiro"
	var rows := []
	for y in 6:
		rows.append("".join(grid[y]))
	return {"name": "sorteada", "map": rows, "enemies": enemies, "hand": hand, "par": 1, "period": "dia"}


## Mãos em que o Batatão vem antes de outros guardiões que agem: a última peça pode cair numa
## casa já consultada e o _dead_end refaz a parte resolvida. Duas fases por mão; a de 4 é pesada.
const DEAD_END_HANDS := [
	["batatao", "boitata", "iara"],
	["batatao", "batatao", "iara"],
	["batatao", "caramelo", "saci", "iara"],
]


func test_solve_maos_com_batatao_antes_de_outros_guardioes_igual_a_busca_direta() -> void:
	var rng := RandomNumberGenerator.new()  # gerador próprio: não mexe nas fases do outro teste
	rng.seed = 5150
	var dead_end_wins := 0
	var four_hand_wins := 0
	for h in DEAD_END_HANDS.size():
		var hand: Array = DEAD_END_HANDS[h]
		for k in (1 if hand.size() > 3 else 2):
			var lv := _rand_level(rng, 3, Vector2i(14, 20) if hand.size() > 3 else Vector2i(3, 9), false, false, hand)
			var direct: Dictionary = Rules._solve(lv, 1, 99, 0, Rules.SEARCH_DIRECT)
			var fast := Rules.solve(lv, 1)
			var where := "mão %s, sorteada %d (mapa %s)" % [str(hand), k, str(lv["map"])]
			eq(str(fast["by_size"]), str(direct["by_size"]), "by_size, " + where)
			eq(fast["par"], direct["par"], "par, " + where)
			eq(str(fast["example"]), str(direct["example"]), "exemplo, " + where)
			if hand.size() > 3:
				four_hand_wins += _total(direct)
			else:
				dead_end_wins += _total(direct)
	ok(dead_end_wins > 0, "há vitórias com Batatão antes de outros guardiões (%d)" % dead_end_wins)
	ok(four_hand_wins > 0, "há vitórias com mão de 4 guardiões (%d)" % four_hand_wins)


func test_solve_rapido_igual_a_busca_direta_em_fases_sorteadas() -> void:
	# Busca direta = SEARCH_DIRECT: resolve completo em cada folha, sem as otimizações
	# 3 e 4. Mãos com repetidos, Poder int e Dictionary, max_size e limit variados.
	var rng := RandomNumberGenerator.new()
	rng.seed = 20261024
	var wins := 0
	var boitata_wins := 0
	var curupira_wins := 0
	var batatao_wins := 0
	for k in 40:
		# 30 com mão de até 2; 10 com mão de até 3 em mapas com mais pedra (tempo do teste).
		var cur := k % 3 == 0
		var bat := k % 4 == 1 and not cur
		var lv := _rand_level(rng, 2, Vector2i(3, 9), cur, bat) if k < 30 else _rand_level(rng, 3, Vector2i(8, 14), cur, bat)
		var power: Variant = rng.randi_range(1, 3)
		if k % 5 == 0:
			power = {"caramelo": 2, "saci": rng.randi_range(1, 3)}
		var max_size := 99 if k % 4 != 0 else rng.randi_range(1, 2)
		var direct: Dictionary = Rules._solve(lv, power, max_size, 0, Rules.SEARCH_DIRECT)
		var fast := Rules.solve(lv, power, max_size)
		wins += _total(direct)
		if "curupira" in lv["hand"]:
			curupira_wins += _total(direct)
		if "batatao" in lv["hand"]:
			batatao_wins += _total(direct)
		var has_trail := false
		for row in lv["map"]:
			if "=" in str(row):
				has_trail = true
		if has_trail and "boitata" in lv["hand"]:
			boitata_wins += _total(direct)
		var where := "sorteada %d (mapa %s, mão %s)" % [k, str(lv["map"]), str(lv["hand"])]
		eq(str(fast["by_size"]), str(direct["by_size"]), "by_size, " + where)
		eq(fast["par"], direct["par"], "par, " + where)
		eq(fast["count"], direct["count"], "count, " + where)
		eq(str(fast["example"]), str(direct["example"]), "exemplo, " + where)
		var tot := _total(direct)
		if tot > 1:
			var lim := rng.randi_range(1, tot - 1)
			var cut := Rules.solve(lv, power, max_size, lim)
			eq(_total(cut), lim, "limit %d conta %d, %s" % [lim, lim, where])
			eq(cut["complete"], false, "limit %d incompleto, %s" % [lim, where])
			eq(str(cut["example"]), str(direct["example"]), "limit %d mesmo exemplo, %s" % [lim, where])
	ok(wins > 50, "as fases sorteadas têm vitórias para comparar (%d)" % wins)
	ok(boitata_wins > 0, "há vitórias com Boitatá e Trilha para comparar (%d)" % boitata_wins)
	ok(curupira_wins > 0, "há vitórias com Curupira na mão para comparar (%d)" % curupira_wins)
	ok(batatao_wins > 0, "há vitórias com Batatão na mão para comparar (%d)" % batatao_wins)


func test_solve_rapido_igual_a_busca_direta_com_galafuz_e_garimpeiro() -> void:
	# P09: Garimpeiro (fase 0 de invasor: busca direta) e Galafuz/Iara (rio sujo). Gerador próprio.
	var rng := RandomNumberGenerator.new()
	rng.seed = 909090
	var wins := 0
	var wins_sem_garimpeiro := 0
	var hands := [["galafuz"], ["iara", "galafuz"], ["caramelo", "galafuz"], ["iara"], ["caramelo", "iara", "galafuz"]]
	for k in 10:
		var hand: Array = hands[k % hands.size()]
		# pares: com Garimpeiro (desde o P10, fase 0 dele em base0 e busca incremental); ímpares: sem
		var lv := _rand_level(rng, 3, Vector2i(2, 6), false, false, hand, k % 2 == 0)
		var direct: Dictionary = Rules._solve(lv, 1, 99, 0, Rules.SEARCH_DIRECT)
		var fast := Rules.solve(lv, 1)
		wins += _total(direct)
		if k % 2 == 1:
			wins_sem_garimpeiro += _total(direct)
		var where := "sorteada %d (mapa %s, mão %s)" % [k, str(lv["map"]), str(hand)]
		eq(str(fast["by_size"]), str(direct["by_size"]), "by_size, " + where)
		eq(str(fast["example"]), str(direct["example"]), "exemplo, " + where)
	ok(wins > 0, "há vitórias com Galafuz/Garimpeiro para comparar (%d)" % wins)
	ok(wins_sem_garimpeiro > 0, "há vitórias sem Garimpeiro (busca incremental com Galafuz+Iara) (%d)" % wins_sem_garimpeiro)


# ---------------------------------------------------------------- P10: fase 0 de invasor em base0

## Fase sorteada do P10: rio vertical torto, pedras, Garimpeiro e drone sempre; Influencer em
## metade das fases; os demais da lista comum. Gerador próprio (não mexe nos outros testes).
func _rand_p10_level(rng: RandomNumberGenerator, hand: Array, rocks: Vector2i, n_enemies: int) -> Dictionary:
	var grid := []
	for y in 6:
		grid.append([".", ".", ".", ".", ".", "."])
	var rx := rng.randi_range(0, 5)
	for y in 6:
		grid[y][clampi(rx + rng.randi_range(-1, 1), 0, 5)] = "~"
	for i in rng.randi_range(rocks.x, rocks.y):
		grid[rng.randi_range(0, 5)][rng.randi_range(0, 5)] = "#"
	var types: Array = ["garimpeiro", "drone", "influencer" if rng.randi() % 2 == 0 else "lenhador", "grileiro", "turista", "lenhador"]
	types = types.slice(0, n_enemies)
	var enemies := []
	var used := {}
	for t in types:
		for k in 100:
			var c := Vector2i(rng.randi_range(0, 5), rng.randi_range(0, 5))
			if used.has(c) or grid[c.y][c.x] == "#":
				continue
			used[c] = true
			enemies.append({"type": t, "x": c.x, "y": c.y})
			break
	var rows := []
	for y in 6:
		rows.append("".join(grid[y]))
	return {"name": "sorteada p10", "map": rows, "enemies": enemies, "hand": hand, "par": 1, "period": "dia"}


func _phase0_enemy_bodies() -> Dictionary:
	var src := FileAccess.get_file_as_string("res://scripts/rules/actions.gd")
	var out := {}
	var at := src.find("static func phase0_enemy_")
	while at != -1:
		var name_end := src.find("(", at)
		var fname := src.substr(at + 12, name_end - at - 12)
		var next := src.find("\nstatic func ", at + 1)
		var sep := src.find("\n# ---", at + 1)
		if next == -1 or (sep != -1 and sep < next):
			next = sep
		out[fname] = src.substr(at, (next if next != -1 else src.length()) - at)
		at = src.find("static func phase0_enemy_", at + 1)
	return out


func test_fase0_de_invasor_nao_depende_dos_guardioes() -> void:
	# Contrato da otimização 7 (Rules._phase0_in_base0): phase0_enemy_<id> não lê placements
	# nem a ocupação. (1) No código: nada de occ, is_free, move, placements. (2) Executando:
	# com guardiões no mapa (OccView) ela não pergunta casa nenhuma e chega ao mesmo estado
	# que sem guardião nenhum.
	var bodies := _phase0_enemy_bodies()
	ok(bodies.size() == Rules._phase0_enemy.size() and bodies.size() >= 2, "fase 0 de invasor no código: %s" % str(bodies.keys()))
	for fname in bodies:
		var body: String = bodies[fname]
		for bad in ["occ", "is_free", "move(", "placements"]:
			ok(not body.contains(bad), "%s usa '%s' (fase 0 de invasor não pode depender dos guardiões)" % [fname, bad])
	var rng := RandomNumberGenerator.new()
	rng.seed = 1010
	var dirty := 0
	var shielded := 0
	for k in 300:
		var lv := _rand_p10_level(rng, ["saci"], Vector2i(0, 6), 2 + k % 5)
		var with_g := ResolveState.new(lv, [], 1)
		with_g.enemies = Rules.new_enemies(lv)
		var view := ResolveState.OccView.new()
		var fake: Array = []
		for i in rng.randi_range(1, 4):
			var c := Vector2i(rng.randi_range(0, 5), rng.randi_range(0, 5))
			view.cells[c] = true
			fake.append({"type": "saci", "cell": c, "dir": 0})
		with_g.occ = view
		with_g.placements = fake
		Rules._run_phase0_enemies(with_g)
		var none := ResolveState.new(lv, [], 1)
		none.enemies = Rules.new_enemies(lv)
		Rules._run_phase0_enemies(none)
		var where := "mapa %s, invasores %s" % [str(lv["map"]), str(lv["enemies"])]
		eq(view.reads.size(), 0, "fase 0 de invasor perguntou a ocupação: %s" % where)
		for f in ["enemies", "sujo", "escudos", "shield_by", "pegadas", "fogo", "period", "combo", "events"]:
			eq(str(with_g.get(f)), str(none.get(f)), "%s depende dos guardiões, %s" % [f, where])
		if not none.sujo.is_empty():
			dirty += 1
		if not none.escudos.is_empty():
			shielded += 1
	ok(dirty > 30 and shielded > 15, "casos com rio sujo (%d) e com escudo (%d)" % [dirty, shielded])


## Mãos do teste abaixo: Boto antes e depois de outros guardiões, com Saci (único que, com o
## Batatão, acerta o drone), Iara e Galafuz (leem o rio sujo da fase 0) e Caramelo (latido
## passa pelo drone). Uma de 4 em mapa com mais pedra (tempo da busca direta).
const P10_HANDS := [
	["boto", "saci"], ["caramelo", "boto", "saci"], ["boto", "saci", "iara"],
	["saci", "galafuz", "boto"], ["caramelo", "saci", "iara"], ["boto", "boto", "saci"],
	["caramelo", "saci", "iara", "boto"],
]


func test_solve_rapido_igual_a_busca_direta_com_boto_garimpeiro_influencer_e_drone() -> void:
	# P10: com a fase 0 dos invasores em base0 (otimização 7), fases com Garimpeiro e
	# Influencer passam a usar a busca incremental e as podas 4 e 6. Compara com a busca direta
	# (by_size, par, count, exemplo e limit), e o mesmo com FORCE_REPLAY.
	var rng := RandomNumberGenerator.new()
	rng.seed = 101025  # escolhida entre 101010..101029: vitórias com Boto, Influencer e mão de 4; busca direta ~5 s
	var wins := 0
	var shield_wins := 0
	var four_wins := 0
	for k in 8:  # cada mão uma vez (a de 4 em k = 6) e a 1a de novo; mais pedra com Caramelo (busca direta lenta)
		var hand: Array = P10_HANDS[k % P10_HANDS.size()]
		var four := hand.size() > 3
		var rocks := Vector2i(11, 15) if four else (Vector2i(7, 11) if "caramelo" in hand else Vector2i(2, 7))
		var lv := _rand_p10_level(rng, hand, rocks, 2 + k % 3)
		var power: Variant = 1 + k % 3
		if k % 4 == 3:
			power = {"saci": 2, "boto": 3}
		eq(Rules._new_ctx(lv, power, 0, Rules.SEARCH_FAST).phase0_leaf, false, "fase 0 de invasor em base0 (sorteada %d)" % k)
		var direct: Dictionary = Rules._solve(lv, power, 99, 0, Rules.SEARCH_DIRECT)
		var fast := Rules.solve(lv, power)
		var where := "sorteada %d (mapa %s, mão %s, invasores %s)" % [k, str(lv["map"]), str(hand), str(lv["enemies"])]
		eq(str(fast["by_size"]), str(direct["by_size"]), "by_size, " + where)
		eq(fast["par"], direct["par"], "par, " + where)
		eq(fast["count"], direct["count"], "count, " + where)
		eq(str(fast["example"]), str(direct["example"]), "exemplo, " + where)
		if not four and not "caramelo" in hand:  # _replay a partir de base0 já com a fase 0 (as mãos baratas)
			var forced: Dictionary = Rules._solve(lv, power, 99, 0, Rules.SEARCH_FORCE_REPLAY)
			eq(str(forced["by_size"]), str(direct["by_size"]), "by_size refazendo, " + where)
			eq(str(forced["example"]), str(direct["example"]), "exemplo refazendo, " + where)
		var tot := _total(direct)
		wins += tot
		if four:
			four_wins += tot
		for e in lv["enemies"]:
			if e["type"] == "influencer":
				shield_wins += tot
				break
		if tot > 1:
			var lim := rng.randi_range(1, tot - 1)
			var cut := Rules.solve(lv, power, 99, lim)
			eq(_total(cut), lim, "limit %d, %s" % [lim, where])
			eq(str(cut["example"]), str(direct["example"]), "limit %d mesmo exemplo, %s" % [lim, where])
	ok(wins > 50, "há vitórias para comparar (%d)" % wins)
	ok(shield_wins > 0, "há vitórias com Influencer para comparar (%d)" % shield_wins)
	ok(four_wins > 0, "há vitórias com mão de 4 para comparar (%d)" % four_wins)
	# Fixa (mapa de sandbox/boto_1): a única vitória com 2 precisa do encantado acertar DOIS
	# vizinhos com o Boto penúltimo (poda (i)+(j)) e o Saci terminar o alvo; Boto sozinho é folha (j).
	var fixed := fase(["######", "###L##", "###LL#", "##.#.#", "##.#.#", "######"], ["caramelo", "boto", "saci"])
	var fd: Dictionary = Rules._solve(fixed, 1, 99, 0, Rules.SEARCH_DIRECT)
	var ff := Rules.solve(fixed, 1)
	eq(fd["par"], 2, "fase fixa do Boto: par 2")
	eq(str(ff), str(fd), "fase fixa do Boto: rápido = direto")
	eq(str(Rules._solve(fixed, 1, 99, 0, Rules.SEARCH_FORCE_REPLAY)), str(fd), "fase fixa do Boto: refazendo = direto")
	# Fixa: o Boto por último só "fecha" fase já ganha (k): o latido derruba o lenhador e o
	# Boto (sem alvo) vence em qualquer casa; a 2a, com um grileiro a mais, compara o caso podado.
	for rows in [["......", "..L...", "......", "......", "......", "......"], ["......", "..L...", "......", "......", "....G.", "......"]]:
		var closing := fase(rows, ["caramelo", "boto"])
		var cd: Dictionary = Rules._solve(closing, 1, 99, 0, Rules.SEARCH_DIRECT)
		eq(str(Rules.solve(closing, 1)), str(cd), "Boto por último, %s: rápido = direto" % str(rows))
		eq(str(Rules._solve(closing, 1, 99, 0, Rules.SEARCH_FORCE_REPLAY)), str(cd), "Boto por último, %s: refazendo = direto" % str(rows))
		if rows[4] == "......":
			ok(int(cd["by_size"].get(2, 0)) > 20, "Boto por último fecha fase já ganha (%s)" % str(cd["by_size"]))


## RULES 4.13.10: o ET entra nos sorteios COM `target` sorteado no alcance dele (sem ele a ação do
## ET só emite `act` e o contrato não seria exercitado). Só consome `rng` para o ET: os sorteios dos
## outros guardiões continuam os mesmos.
func _with_target(rng: RandomNumberGenerator, lv: Dictionary, p: Dictionary) -> Dictionary:
	if Rules.is_targeted(p["type"]):
		var zona: Array = Rules._reach_of(lv, {}, p)
		if not zona.is_empty():
			p["target"] = zona[rng.randi_range(0, zona.size() - 1)]
	return p


func test_touch_cobre_tudo_que_a_acao_altera() -> void:
	# Contrato de touch_<id> usado pela otimização 8 (Rules._search_inc (j)): com o estado do
	# começo da ação, quem está vivo fora de touch sai da ação igual (casa, vida, vivo), com
	# qualquer ocupação; touch não pergunta a ocupação nem escreve no estado. Estados sorteados
	# como em test_acao_so_altera_invasores_no_alcance (feridos, derrotados, fora do início).
	var types: Array = Rules._touch.keys()
	ok(types.has("boto"), "guardiões com touch: %s" % str(types))
	ok(types.has("mae_de_ouro"), "P15: touch_mae_de_ouro existe (RULES 4.11 item 11) (%s)" % str(types))
	# CRLF (Windows) normalizado: o recorte do corpo procura "\n\n\n".
	var bodies := FileAccess.get_file_as_string("res://scripts/rules/actions.gd").replace("\r\n", "\n")
	for gtype in types:
		var at := bodies.find("static func touch_%s(" % gtype)
		var body := bodies.substr(at, bodies.find("\n\n\n", at) - at)
		for bad in ["occ", "placements", "damage(", "move(", "emit("]:
			ok(not body.contains(bad), "touch_%s usa '%s'" % [gtype, bad])
	var rng := RandomNumberGenerator.new()
	rng.seed = 2020
	var checked := 0
	var touched := 0
	var no_target := 0
	for k in 300:
		var lv := _rand_p10_level(rng, ["boto"], Vector2i(0, 7), 2 + k % 5)
		var gtype: String = types[k % types.size()]
		var free: Array = []
		for y in 6:
			for x in 6:
				if lv["map"][y][x] != "#":
					free.append(Vector2i(x, y))
		var st := ResolveState.new(lv, [], rng.randi_range(1, 3))
		st.enemies = Rules.new_enemies(lv)
		Rules._run_phase0_enemies(st)  # sujo e escudos, como na resolução
		var taken := {}
		for e in st.enemies:
			if rng.randi() % 3 == 0:
				var c: Vector2i = free[rng.randi_range(0, free.size() - 1)]
				if not taken.has(c):
					e["pos"] = c
			taken[e["pos"]] = true
			e["hp"] = rng.randi_range(1, 3)
			if rng.randi() % 6 == 0:
				e["alive"] = false
		var spots: Array = []
		for c in free:
			if not taken.has(c) and Rules._cell_error(lv, gtype, c) == "":
				spots.append(c)
		if spots.is_empty():
			continue
		var p := _with_target(rng, lv, {"type": gtype, "cell": spots[rng.randi_range(0, spots.size() - 1)], "dir": rng.randi_range(0, 3)})
		var view := ResolveState.OccView.new()
		view.cells[p["cell"]] = true
		for i in rng.randi_range(0, 3):
			var c: Vector2i = free[rng.randi_range(0, free.size() - 1)]
			if not taken.has(c):
				view.cells[c] = true
		st.placements = [p]
		st.occ = view
		var snapshot := str([st.enemies, st.escudos, st.shield_by, st.sujo, st.combo, st.events])
		var fn: Callable = Rules._touch[gtype]
		var cells: Array = fn.call(st, p)
		var where := "%s em %s, mapa %s, invasores %s" % [gtype, str(p["cell"]), str(lv["map"]), str(st.enemies)]
		eq(view.reads.size(), 0, "touch perguntou a ocupação, " + where)
		eq(str([st.enemies, st.escudos, st.shield_by, st.sujo, st.combo, st.events]), snapshot, "touch escreveu no estado, " + where)
		if cells.is_empty():
			no_target += 1
		var before: Array = st.enemies.duplicate(true)
		Rules._act_with(st, p, Rules._reach_of(lv, view, p))
		for i in before.size():
			var b: Dictionary = before[i]
			var a: Dictionary = st.enemies[i]
			if b["alive"] and cells.has(b["pos"]):
				if str(a) != str(b):
					touched += 1
				continue
			checked += 1
			eq(str(a), str(b), "fora do touch mudou: %s -> %s, %s" % [str(b), str(a), where])
	ok(checked > 300 and touched > 30 and no_target > 10, "casos (%d fora do touch, %d alterados dentro, %d sem alvo)" % [checked, touched, no_target])


func test_never_clears_nunca_derruba_o_ultimo_invasor() -> void:
	# Contrato de never_clears_<id> usado pela otimização 8 (Rules._search_inc (k)): começando
	# com algum invasor vivo, a ação nunca termina com todos derrotados (qualquer casa, ocupação
	# e estado). Estados com poucos vivos e pouca vida, onde "derrubar todos" seria fácil.
	var types: Array = Rules._never_clears.keys()
	ok(types.has("boto"), "guardiões never_clears: %s" % str(types))
	var rng := RandomNumberGenerator.new()
	rng.seed = 3030
	var acted := 0
	var lone := 0
	for k in 400:
		var lv := _rand_p10_level(rng, ["boto"], Vector2i(0, 6), 2 + k % 4)
		var gtype: String = types[k % types.size()]
		var st := ResolveState.new(lv, [], rng.randi_range(1, 3))
		st.enemies = Rules.new_enemies(lv)
		Rules._run_phase0_enemies(st)
		var alive := 0
		var taken := {}
		for e in st.enemies:
			taken[e["pos"]] = true
		for i in range(1, st.enemies.size()):  # agrupa em volta do 1o: o encantado tem vizinhos
			var e: Dictionary = st.enemies[i]
			var e0: Dictionary = st.enemies[0]
			var c: Vector2i = e0["pos"] + Rules.ORTHO[rng.randi_range(0, 3)]
			if Rules.inside(c) and Rules.tile(lv, c) != Rules.PEDRA and not taken.has(c):
				taken.erase(e["pos"])
				e["pos"] = c
				taken[c] = true
		for e in st.enemies:
			e["hp"] = rng.randi_range(1, 2)
			if rng.randi() % 3 == 0:
				e["alive"] = false
			if e["alive"]:
				alive += 1
		if alive == 0:
			continue
		var spots: Array = []
		for y in 6:
			for x in 6:
				var c := Vector2i(x, y)
				if Rules._cell_error(lv, gtype, c) == "":
					spots.append(c)
		if spots.is_empty():
			continue
		var p := {"type": gtype, "cell": spots[rng.randi_range(0, spots.size() - 1)], "dir": rng.randi_range(0, 3)}
		var occ := {p["cell"]: true}
		if rng.randi() % 2 == 0:
			occ[Vector2i(rng.randi_range(0, 5), rng.randi_range(0, 5))] = true
		st.placements = [p]
		st.occ = occ
		var before := str(st.enemies)
		Rules._act_with(st, p, Rules._reach_of(lv, occ, p))
		ok(Rules._any_alive(st), "%s derrubou o último: %s -> %s, p %s, mapa %s" % [gtype, before, str(st.enemies), str(p), str(lv["map"])])
		if str(st.enemies) != before:
			acted += 1
		if alive == 1:
			lone += 1
	ok(acted > 30 and lone > 50, "casos (%d com efeito, %d com um só vivo)" % [acted, lone])


## Fase 0 de invasor de mentira que pergunta a ocupação (só para o teste abaixo): o
## Garimpeiro cai se há guardião colado nele.
static func _spy_phase0(st: ResolveState, e: Dictionary) -> void:
	for d in [Vector2i(0, -1), Vector2i(-1, 0), Vector2i(1, 0), Vector2i(0, 1)]:
		if st.occ.has(e["pos"] + d):
			e["alive"] = false


func test_fase0_de_invasor_que_le_ocupacao_volta_para_a_busca_direta() -> void:
	# Rede de segurança da otimização 7: se uma fase 0 de invasor perguntar a ocupação, o
	# solucionador não a põe em base0 (phase0_leaf continua true) e o resultado é o da busca direta.
	var saved: Callable = Rules._phase0_enemy["garimpeiro"]
	Rules._phase0_enemy["garimpeiro"] = Callable(get_script(), "_spy_phase0")
	var lv := fase(["......", "..D...", "......", "..L...", "......", "......"], ["caramelo", "saci"])
	var ctx = Rules._new_ctx(lv, 1, 0, Rules.SEARCH_FAST)
	var leaf: bool = ctx.phase0_leaf
	var direct: Dictionary = Rules._solve(lv, 1, 99, 0, Rules.SEARCH_DIRECT)
	var fast := Rules.solve(lv, 1)
	Rules._phase0_enemy["garimpeiro"] = saved
	eq(leaf, true, "fase 0 que lê occ fica na folha")
	eq(direct["par"], 1, "a fase 0 de mentira importa: caramelo(2,2)v colado no Garimpeiro vence sozinho")
	eq(str(fast), str(direct), "rápido = direto com fase 0 que lê occ")
	eq(str(Rules.solve(lv, 1)), str(Rules._solve(lv, 1, 99, 0, Rules.SEARCH_DIRECT)), "de volta ao Garimpeiro real")


func test_solve_refazendo_sempre_a_parte_resolvida_da_o_mesmo() -> void:
	# O _replay da busca incremental roda sozinho com o Batatão (ver Rules._search_inc (b));
	# SEARCH_FORCE_REPLAY o roda em toda casa para testá-lo.
	var rng := RandomNumberGenerator.new()
	rng.seed = 77
	var wins := 0
	for k in 12:
		var cur := k % 3 == 0
		var bat := k % 4 == 1 and not cur
		var lv := _rand_level(rng, 2, Vector2i(3, 9), cur, bat) if k < 8 else _rand_level(rng, 3, Vector2i(10, 16), cur, bat)
		var pw := rng.randi_range(1, 2)
		var direct: Dictionary = Rules._solve(lv, pw, 99, 0, Rules.SEARCH_DIRECT)
		var forced: Dictionary = Rules._solve(lv, pw, 99, 0, Rules.SEARCH_FORCE_REPLAY)
		var where := "sorteada %d (mapa %s, mão %s)" % [k, str(lv["map"]), str(lv["hand"])]
		eq(str(forced["by_size"]), str(direct["by_size"]), "by_size, " + where)
		eq(str(forced["example"]), str(direct["example"]), "exemplo, " + where)
		wins += _total(direct)
	ok(wins > 20, "as fases sorteadas têm vitórias para comparar (%d)" % wins)
	var rng2 := RandomNumberGenerator.new()
	rng2.seed = 5151
	var dead_end_wins := 0
	var four_hand_wins := 0
	for hand in DEAD_END_HANDS:
		for k in (1 if hand.size() > 3 else 2):
			var lv := _rand_level(rng2, 3, Vector2i(14, 20) if hand.size() > 3 else Vector2i(3, 9), false, false, hand)
			var direct2: Dictionary = Rules._solve(lv, 1, 99, 0, Rules.SEARCH_DIRECT)
			var forced2: Dictionary = Rules._solve(lv, 1, 99, 0, Rules.SEARCH_FORCE_REPLAY)
			var where2 := "mão %s, sorteada %d (mapa %s)" % [str(hand), k, str(lv["map"])]
			eq(str(forced2["by_size"]), str(direct2["by_size"]), "by_size refazendo, " + where2)
			eq(str(forced2["example"]), str(direct2["example"]), "exemplo refazendo, " + where2)
			if hand.size() > 3:
				four_hand_wins += _total(direct2)
			else:
				dead_end_wins += _total(direct2)
	ok(dead_end_wins > 0, "há vitórias com Batatão antes de outros guardiões, refazendo (%d)" % dead_end_wins)
	ok(four_hand_wins > 0, "há vitórias com mão de 4 guardiões, refazendo (%d)" % four_hand_wins)
	for i in [4, 6]:
		var lv: Dictionary = _lv[i]
		var forced: Dictionary = Rules._solve(lv, 2, 99, 0, Rules.SEARCH_FORCE_REPLAY)
		eq(_total(forced), BASE_WINS[2][i], "fase %d em Poder 2 refazendo sempre" % (i + 1))


func test_estado_reset_e_copy_from_cobrem_todos_os_campos() -> void:
	var st := ResolveState.new(fase(["......"], []), [], 1)
	var known: Array = ResolveState.MUTABLE_FIELDS + ResolveState.FIXED_FIELDS
	for prop in st.get_property_list():
		if prop["usage"] & PROPERTY_USAGE_SCRIPT_VARIABLE:
			ok(known.has(prop["name"]), "campo novo '%s' em ResolveState: trate em reset/copy_from e liste em MUTABLE_FIELDS" % prop["name"])
	var src := FileAccess.get_file_as_string("res://scripts/rules/state.gd")
	var a := src.find("func reset(")
	var b := src.find("func copy_from(")
	var c := src.find("func power_of(")
	var reset_body := src.substr(a, b - a)
	var copy_body := src.substr(b, c - b)
	for f in ResolveState.MUTABLE_FIELDS:
		ok(reset_body.contains(f), "reset trata %s" % f)
		ok(copy_body.contains(f), "copy_from trata %s" % f)


func test_copy_from_copia_e_nao_compartilha() -> void:
	var lv := fase(["L.G...", "......", "......", "......", "......", "......"], [])
	var a := ResolveState.new(lv, [], 1)
	a.enemies = Rules.new_enemies(lv)
	a.escudos = {0: 1}
	a.fogo = {Vector2i(1, 1): true}
	a.combo = 2
	var b := ResolveState.new(lv, [], 1)
	b.copy_from(a)
	eq(str(b.enemies), str(a.enemies), "invasores iguais")
	eq(b.combo, 2, "combo copiado")
	b.damage(b.enemies[1], 1, "hit", "saci")
	b.fogo[Vector2i(2, 2)] = true
	var e1: Dictionary = a.enemies[1]
	eq(e1["hp"], 2, "dano na cópia não mexe no original")
	eq(a.escudos[0], 1, "escudo do original intacto")
	eq(a.fogo.size(), 1, "fogo do original intacto")


func _code_lines(path: String) -> Array:
	var out := []
	for line in FileAccess.get_file_as_string(path).split("\n"):
		var t := line.strip_edges()
		if t.begins_with("#"):
			continue
		out.append(t)
	return out


func test_acoes_so_veem_outros_guardioes_por_occ_has() -> void:
	# Contrato da busca incremental (Rules._search_inc (b)): ações não leem st.placements
	# e só perguntam occ.has(c), que o OccView anota.
	for path in ["res://scripts/rules/actions.gd", "res://scripts/rules/state.gd"]:
		for t in _code_lines(path):
			if path.ends_with("actions.gd"):
				ok(not t.contains("placements"), "%s não lê placements: %s" % [path, t])
			for bad in ["occ[", "in occ", "occ.keys", "occ.size", "occ.erase", "occ.values", "occ.merge"]:
				if t.contains(bad) and t != "occ[p[\"cell\"]] = true":
					ok(false, "%s usa occ fora de has(): %s" % [path, t])
	ok(true, "contrato conferido")


func test_acao_so_altera_invasores_no_alcance() -> void:
	# Contrato de act_<id> usado pela otimização 6 (Rules._search_inc (f)): quem está fora
	# de `cells` quando a ação começa sai dela igual (casa, vida, vivo). Estados sorteados:
	# invasores feridos, derrotados e fora da casa de início; ocupação com outros guardiões.
	var rng := RandomNumberGenerator.new()
	rng.seed = 808
	var acting: Array = Rules._order.duplicate()  # todo guardião habilitado que age
	ok(acting.size() >= 5, "guardiões que agem: %s" % str(acting))
	ok(acting.has("lobisomem"), "P13: Lobisomem age (%s)" % str(acting))
	ok(acting.has("mula"), "P14: Mula age (%s)" % str(acting))
	ok(acting.has("mae_de_ouro"), "P15: Mãe-de-Ouro age (%s)" % str(acting))
	var checked := 0
	var touched := 0
	for k in 400:  # P10: era 150; boto/drone mudaram o sorteio e a estatística ficou no limite
		var lv := _rand_level(rng, 1, Vector2i(2, 8), false, false, [], k % 2 == 0, k % 3 == 0)
		var gtype: String = acting[k % acting.size()]
		@warning_ignore("integer_division")
		lv["period"] = "noite" if (k / acting.size()) % 2 == 1 else "dia"  # P13: dia e noite
		var free: Array = []
		for y in 6:
			for x in 6:
				if lv["map"][y][x] != "#":
					free.append(Vector2i(x, y))
		var st := ResolveState.new(lv, [], rng.randi_range(1, 3))
		st.enemies = Rules.new_enemies(lv)
		for c in Actions.s0(lv):  # a fase 0 já sujou S0 (RULES 5.1): sem isso a Iara afogaria lá
			st.sujo[c] = true
		var taken := {}
		for e in st.enemies:  # embaralha casas e vida, como no meio de uma resolução
			if rng.randi() % 3 == 0:
				var c: Vector2i = free[rng.randi_range(0, free.size() - 1)]
				if not taken.has(c):
					e["pos"] = c
			taken[e["pos"]] = true
			e["hp"] = rng.randi_range(1, 3)
			if rng.randi() % 6 == 0:
				e["alive"] = false
		var spots: Array = []
		for c in free:
			if not taken.has(c) and Rules._cell_error(lv, gtype, c) == "":
				spots.append(c)
		if spots.is_empty():
			continue
		var p := _with_target(rng, lv, {"type": gtype, "cell": spots[rng.randi_range(0, spots.size() - 1)], "dir": rng.randi_range(0, 3)})
		var occ := {p["cell"]: true}
		for i in rng.randi_range(0, 2):
			var c: Vector2i = free[rng.randi_range(0, free.size() - 1)]
			if not taken.has(c):
				occ[c] = true
		st.placements = [p]
		st.occ = occ
		var cells: Array = Rules._reach_of(lv, occ, p)
		var before: Array = st.enemies.duplicate(true)
		Rules._act_with(st, p, cells)
		for i in before.size():
			var b: Dictionary = before[i]
			var a: Dictionary = st.enemies[i]
			if b["alive"] and cells.has(b["pos"]):
				if str(a) != str(b):
					touched += 1
				continue
			checked += 1
			eq(str(a), str(b), "%s fora do alcance mudou: %s -> %s, mapa %s, p %s" % [gtype, str(b), str(a), str(lv["map"]), str(p)])
	ok(checked > 100 and touched > 30, "casos dos dois tipos (%d fora do alcance, %d alterados dentro)" % [checked, touched])


func test_alcance_so_encolhe_com_ocupacao() -> void:
	# Contrato de reach_<id> usado pela otimização 6 (Rules._search_inc (g)):
	# reach(level, occ, p) ⊆ reach(level, {}, p) para toda ocupação.
	var rng := RandomNumberGenerator.new()
	rng.seed = 909
	var types: Array = Rules._reach.keys()  # todo guardião habilitado com reach_<id>
	ok(types.size() >= 6, "guardiões com alcance: %s" % str(types))
	ok(types.has("lobisomem"), "P13: reach_lobisomem existe (%s)" % str(types))
	ok(types.has("mula"), "P14: reach_mula existe (%s)" % str(types))
	ok(types.has("mae_de_ouro"), "P15: reach_mae_de_ouro existe (%s)" % str(types))
	var shrunk := 0
	var checked := 0
	for k in 340:  # P22: era 300; o ET (alcance que não encolhe) entrou no sorteio
		var lv := _rand_level(rng, 1, Vector2i(1, 6), false, false, [], k % 2 == 0, k % 3 == 0)
		var gtype: String = types[k % types.size()]
		var spots: Array = []
		for y in 6:
			for x in 6:
				if Rules._cell_error(lv, gtype, Vector2i(x, y)) == "":
					spots.append(Vector2i(x, y))
		if spots.is_empty():
			continue
		var p := _with_target(rng, lv, {"type": gtype, "cell": spots[rng.randi_range(0, spots.size() - 1)], "dir": rng.randi_range(0, 3)})
		var occ := {p["cell"]: true}
		for i in rng.randi_range(2, 9):
			occ[Vector2i(rng.randi_range(0, 5), rng.randi_range(0, 5))] = true
		var full: Array = Rules._reach_of(lv, {}, p)
		var part: Array = Rules._reach_of(lv, occ, p)
		for c in part:
			ok(full.has(c), "%s: %s no alcance com ocupação e fora do alcance sem ela (mapa %s, occ %s)" % [gtype, str(c), str(lv["map"]), str(occ.keys())])
		checked += 1
		if part.size() < full.size():
			shrunk += 1
	ok(checked > 200 and shrunk > 20, "casos conferidos (%d, %d encurtados)" % [checked, shrunk])


func test_idle_caramelo_garante_acao_nula() -> void:
	# Se idle_caramelo diz que a linha não toca invasor, act_caramelo não muda nada,
	# com qualquer ocupação (prova da otimização 4 do solucionador).
	var actions: Script = load("res://scripts/rules/actions.gd")
	var rng := RandomNumberGenerator.new()
	rng.seed = 4
	var idle_seen := 0
	var busy_seen := 0
	for k in 40:
		var lv := _rand_level(rng, 1)
		var starts := {}
		for e in Rules.new_enemies(lv):
			starts[e["pos"]] = true
		for y in 6:
			for x in 6:
				var cell := Vector2i(x, y)
				if Rules.placement_error(lv, [], "caramelo", cell) != "":
					continue
				for d in 4:
					var p := {"type": "caramelo", "cell": cell, "dir": d}
					var idle: bool = actions.idle_caramelo(lv, starts, p)
					var occ := {cell: true}
					if rng.randi() % 2 == 0:
						occ[Vector2i(rng.randi_range(0, 5), rng.randi_range(0, 5))] = true
					var st := ResolveState.new(lv, [p], 1)
					st.occ = occ
					st.enemies = Rules.new_enemies(lv)
					var before := str(st.enemies)
					var cells: Array = actions.reach_caramelo(lv, occ, p)
					actions.act_caramelo(st, p, cells)
					var nothing: bool = str(st.enemies) == before and st.events.is_empty() and st.combo == 0
					if idle:
						idle_seen += 1
						ok(nothing, "idle_caramelo errou em %s dir %d, mapa %s" % [str(cell), d, str(lv["map"])])
					elif not nothing:
						busy_seen += 1
	ok(idle_seen > 100 and busy_seen > 100, "casos dos dois tipos (%d parados, %d com efeito)" % [idle_seen, busy_seen])


# ---------------------------------------------------------------- P11: Cobra Grande e teto de dano

## Fase sorteada do P11: rio grande (retângulo 2x2 a 3x3 e um braço), pedras, todos os tipos de
## invasor, metade deles colada no rio (margem). Gerador próprio (não mexe nos outros testes).
const P11_ENEMY_TYPES := ["lenhador", "grileiro", "turista", "trator", "garimpeiro", "drone", "influencer"]


func _rand_cobra_level(rng: RandomNumberGenerator, hand: Array, rocks: Vector2i, n_enemies: int) -> Dictionary:
	var grid := []
	for y in 6:
		grid.append([".", ".", ".", ".", ".", "."])
	var w := rng.randi_range(2, 3)
	var h := rng.randi_range(2, 3)
	var x0 := rng.randi_range(0, 6 - w)
	var y0 := rng.randi_range(0, 6 - h)
	for y in h:
		for x in w:
			grid[y0 + y][x0 + x] = "~"
	var c := Vector2i(x0, y0)
	for i in rng.randi_range(0, 4):
		c += Rules.ORTHO[rng.randi() % 4]
		c = Vector2i(clampi(c.x, 0, 5), clampi(c.y, 0, 5))
		grid[c.y][c.x] = "~"
	for i in rng.randi_range(rocks.x, rocks.y):
		grid[rng.randi_range(0, 5)][rng.randi_range(0, 5)] = "#"
	for i in rng.randi_range(0, 2):
		var t := Vector2i(rng.randi_range(0, 5), rng.randi_range(0, 5))
		if grid[t.y][t.x] == ".":
			grid[t.y][t.x] = "="
	var enemies := []
	var used := {}
	for n in n_enemies:
		var etype: String = P11_ENEMY_TYPES[rng.randi() % P11_ENEMY_TYPES.size()]
		for k in 100:
			var e := Vector2i(rng.randi_range(0, 5), rng.randi_range(0, 5))
			if used.has(e) or grid[e.y][e.x] == "#":
				continue
			var near := false
			for d in Rules.ORTHO:
				var nb: Vector2i = e + d
				if Rules.inside(nb) and grid[nb.y][nb.x] == "~":
					near = true
			if n % 2 == 0 and not near and k < 60:  # metade na margem (ou no rio colado nela)
				continue
			used[e] = true
			enemies.append({"type": etype, "x": e.x, "y": e.y})
			break
	var rows := []
	for y in 6:
		rows.append("".join(grid[y]))
	return {"name": "sorteada p11", "map": rows, "enemies": enemies, "hand": hand, "par": 1, "period": "dia"}


func test_max_dmg_e_teto_da_vida_perdida_numa_acao() -> void:
	# Contrato de max_dmg_<id> usado pela otimização 9 (Rules._search_inc (l) e Rules._hopeless):
	# numa ação (num passivo, na fase 0 dele), com qualquer casa, ocupação e estado que as regras
	# produzem, um invasor perde no máximo max_dmg_<id>(Poder, tipo) de vida (-1 = sem teto); quem
	# começa com mais vida que o teto termina vivo. Estados sorteados: rio grande, invasores
	# feridos, derrotados e fora do início, pegadas em Mata/Trilha, ocupação com outros guardiões.
	var types: Array = Rules._max_dmg.keys()
	for g in ["cobra", "saci", "curupira", "caramelo", "iara", "galafuz", "boto", "boitata", "batatao", "lobisomem", "mula", "mae_de_ouro", "et_varginha"]:
		ok(types.has(g), "max_dmg_%s existe (guardiões com teto: %s)" % [g, str(types)])
	var bodies := FileAccess.get_file_as_string("res://scripts/rules/actions.gd").replace("\r\n", "\n")
	for gtype in types:  # o teto só depende de Poder e tipo: não olha estado, ocupação nem casa
		var at := bodies.find("static func max_dmg_%s(" % gtype)
		var body := bodies.substr(at, bodies.find("\n\n\n", at) - at)
		for bad in ["st.", "occ", "placements", "cell"]:
			ok(not body.contains(bad), "max_dmg_%s usa '%s'" % [gtype, bad])
	var rng := RandomNumberGenerator.new()
	rng.seed = 111111
	var checked := 0
	var tight := 0
	var spared := 0
	var phase0_checked := 0
	for k in 900:
		var gtype: String = types[k % types.size()]
		var lv := _rand_cobra_level(rng, [gtype], Vector2i(0, 5), 2 + k % 5)
		@warning_ignore("integer_division")
		lv["period"] = "noite" if (k / types.size()) % 2 == 1 else "dia"  # P13: o teto vale nos dois períodos
		var free: Array = []
		for y in 6:
			for x in 6:
				if lv["map"][y][x] != "#":
					free.append(Vector2i(x, y))
		var pw := rng.randi_range(1, 3)
		var st := ResolveState.new(lv, [], pw)
		st.enemies = Rules.new_enemies(lv)
		Rules._run_phase0_enemies(st)  # sujo e escudos, como na resolução
		var taken := {}
		for e in st.enemies:
			if rng.randi() % 3 == 0:
				var c: Vector2i = free[rng.randi_range(0, free.size() - 1)]
				if not taken.has(c):
					e["pos"] = c
			taken[e["pos"]] = true
			e["hp"] = rng.randi_range(1, 4)
			if rng.randi() % 6 == 0:
				e["alive"] = false
		for i in rng.randi_range(0, 4):  # pegadas só em Mata/Trilha (as que phase0_curupira escreve)
			var c: Vector2i = free[rng.randi_range(0, free.size() - 1)]
			if Rules.tile(lv, c) != Rules.RIO:
				st.pegadas[c] = true
		var spots: Array = []
		for c in free:
			if not taken.has(c) and Rules._cell_error(lv, gtype, c) == "":
				spots.append(c)
		if spots.is_empty():
			continue
		var p := _with_target(rng, lv, {"type": gtype, "cell": spots[rng.randi_range(0, spots.size() - 1)], "dir": rng.randi_range(0, 3)})
		var occ := {p["cell"]: true}
		for i in rng.randi_range(0, 3):
			var c: Vector2i = free[rng.randi_range(0, free.size() - 1)]
			if not taken.has(c):
				occ[c] = true
		st.placements = [p]
		st.occ = occ
		var before: Array = st.enemies.duplicate(true)
		if Rules._phase0.has(gtype):
			var fp: Callable = Rules._phase0[gtype]
			fp.call(st, p)
			# Contrato de phase0_<id> de passivo (Rules._search_inc (d)): não altera invasores. A Caipora
			# só põe a marca (RULES 4.15.12): casa, vida e vivo seguem iguais.
			if gtype == "caipora":
				for e in st.enemies:
					e.erase("mark")
			eq(str(st.enemies), str(before), "phase0_%s alterou invasores, mapa %s" % [gtype, str(lv["map"])])
			phase0_checked += 1
		else:
			Rules._act_with(st, p, Rules._reach_of(lv, occ, p))
		var fn: Callable = Rules._max_dmg[gtype]
		for i in before.size():
			var b: Dictionary = before[i]
			var a: Dictionary = st.enemies[i]
			if not b["alive"]:
				continue
			var cap: int = fn.call(pw, b["type"])
			if cap < 0:
				continue
			checked += 1
			var lost: int = int(b["hp"]) - int(a["hp"])
			var where := "%s em %s, Poder %d, %s -> %s, mapa %s" % [gtype, str(p["cell"]), pw, str(b), str(a), str(lv["map"])]
			ok(lost <= cap, "perdeu %d > teto %d: %s" % [lost, cap, where])
			if b["hp"] > cap:
				ok(a["alive"], "teto %d menor que a vida e mesmo assim caiu: %s" % [cap, where])
			if cap > 0 and lost == cap:
				tight += 1
			if cap == 0:
				spared += 1
	ok(checked > 1500 and tight > 150 and spared > 100, "casos (%d com teto, %d no teto, %d com teto 0)" % [checked, tight, spared])
	ok(phase0_checked > 50, "fases 0 de passivo conferidas (%d)" % phase0_checked)


## Mãos do teste abaixo: a Cobra sozinha, repetida, antes e depois de quem age (Caramelo, que
## empurra para a margem; Boto, never_clears; Saci e Batatão, que acertam o drone; Iara e
## Galafuz, no mesmo rio), com o Curupira (passivo) e três de 3.
const P11_HANDS := [
	["cobra"], ["cobra", "saci"], ["caramelo", "cobra"], ["cobra", "iara"], ["cobra", "galafuz"],
	["cobra", "boto"], ["curupira", "cobra"], ["cobra", "cobra"], ["cobra", "batatao"],
	["caramelo", "cobra", "saci"], ["cobra", "boto", "iara"], ["curupira", "caramelo", "cobra"],
]


func test_solve_rapido_igual_a_busca_direta_com_cobra() -> void:
	# P11: rio grande, onde R + M cobre quase o mapa e as podas por alcance cortam pouco; as
	# podas da Cobra (touch_cobra, otimização 8) e o teto de dano (otimização 9) entram aqui.
	# Compara com a busca direta (by_size, par, count, exemplo, limit) e com FORCE_REPLAY.
	var rng := RandomNumberGenerator.new()
	rng.seed = 20261127
	var wins := 0
	var three_wins := 0
	var hopeless := 0
	var beyond := 0
	for k in 36:
		var hand: Array = P11_HANDS[k % P11_HANDS.size()]
		var three := hand.size() > 2
		var lv := _rand_cobra_level(rng, hand, Vector2i(7, 11) if three else Vector2i(1, 5), 1 + k % 4)
		var power: Variant = 1 + k % 3
		if k % 5 == 4:
			power = {"cobra": 2, "saci": 1, "caramelo": 3}
		var direct: Dictionary = Rules._solve(lv, power, 99, 0, Rules.SEARCH_DIRECT)
		var fast := Rules.solve(lv, power)
		var where := "sorteada %d (mapa %s, mão %s, invasores %s, Poder %s)" % [k, str(lv["map"]), str(hand), str(lv["enemies"]), str(power)]
		eq(str(fast["by_size"]), str(direct["by_size"]), "by_size, " + where)
		eq(fast["par"], direct["par"], "par, " + where)
		eq(fast["count"], direct["count"], "count, " + where)
		eq(str(fast["example"]), str(direct["example"]), "exemplo, " + where)
		var forced: Dictionary = Rules._solve(lv, power, 99, 0, Rules.SEARCH_FORCE_REPLAY)
		eq(str(forced), str(direct), "refazendo = direto, " + where)
		var tot := _total(direct)
		wins += tot
		if three:
			three_wins += tot
		if tot > 1:
			var lim := rng.randi_range(1, tot - 1)
			var cut := Rules.solve(lv, power, 99, lim)
			eq(_total(cut), lim, "limit %d, %s" % [lim, where])
			eq(str(cut["example"]), str(direct["example"]), "limit %d mesmo exemplo, %s" % [lim, where])
		# As podas novas acontecem (mão inteira, na ordem de ação):
		var ctx = Rules._new_ctx(lv, power, 0, Rules.SEARCH_FAST)
		var sorted: Array = hand.duplicate()
		sorted.sort_custom(func(a, b): return Rules.order_index(a) < Rules.order_index(b))
		if Rules._hopeless(ctx, sorted):
			hopeless += 1
		elif Rules._beyond_cap(ctx, ctx.base0, sorted[sorted.size() - 1]):
			beyond += 1
	ok(wins > 100 and three_wins > 0, "há vitórias para comparar (%d; %d com mão de 3)" % [wins, three_wins])
	ok(hopeless > 3 and beyond > 3, "podas do teto exercitadas (%d mãos sem saída, %d com o último sem teto)" % [hopeless, beyond])


func test_act_class_mesma_acao_na_mesma_classe() -> void:
	# Contrato de act_class_<id> usado pela otimização 10 (Rules._search_inc (m)): reach_<id> não
	# pergunta a ocupação; e duas casas da mesma classe, a partir do mesmo estado, com a ocupação
	# só diferente nelas, dão a mesma ação (mesmas perguntas, mesmo estado) se nenhuma das duas foi
	# perguntada. Estados sorteados como no teste de max_dmg (rio grande, pegadas, feridos).
	var types: Array = Rules._act_class.keys()
	ok(types.has("cobra"), "guardiões com act_class: %s" % str(types))
	var rng := RandomNumberGenerator.new()
	rng.seed = 121212
	var same := 0
	var asked := 0
	var changed := 0
	for k in 500:
		var gtype: String = types[k % types.size()]
		var lv := _rand_cobra_level(rng, [gtype], Vector2i(0, 5), 2 + k % 5)
		var free: Array = []
		for y in 6:
			for x in 6:
				if lv["map"][y][x] != "#":
					free.append(Vector2i(x, y))
		var st := ResolveState.new(lv, [], rng.randi_range(1, 3))
		st.enemies = Rules.new_enemies(lv)
		Rules._run_phase0_enemies(st)
		var taken := {}
		for e in st.enemies:
			if rng.randi() % 3 == 0:
				var c: Vector2i = free[rng.randi_range(0, free.size() - 1)]
				if not taken.has(c):
					e["pos"] = c
			taken[e["pos"]] = true
			e["hp"] = rng.randi_range(1, 3)
			if rng.randi() % 6 == 0:
				e["alive"] = false
		var spots: Array = []
		for c in free:
			if not taken.has(c) and Rules._cell_error(lv, gtype, c) == "":
				spots.append(c)
		if spots.size() < 2:
			continue
		var p1 := {"type": gtype, "cell": spots[rng.randi_range(0, spots.size() - 1)], "dir": rng.randi_range(0, 3)}
		var fn: Callable = Rules._act_class[gtype]
		var mates: Array = []
		for c in spots:
			if c != p1["cell"] and fn.call(lv, {"type": gtype, "cell": c, "dir": 0}) == fn.call(lv, p1):
				mates.append(c)
		if mates.is_empty():
			continue
		var p2 := {"type": gtype, "cell": mates[rng.randi_range(0, mates.size() - 1)], "dir": rng.randi_range(0, 3)}
		var others := {}
		for i in rng.randi_range(0, 3):
			var c: Vector2i = free[rng.randi_range(0, free.size() - 1)]
			if not taken.has(c) and c != p1["cell"] and c != p2["cell"]:
				others[c] = true
		var runs: Array = []
		for p in [p1, p2]:
			var s2 := ResolveState.new(lv, [p], st.power)
			s2.copy_from(st)
			s2.placements = [p]
			var view := ResolveState.OccView.new()
			view.cells = others.duplicate()
			view.cells[p["cell"]] = true
			s2.occ = view
			var reach := Rules._reach_of(lv, view, p)
			eq(view.reads.size(), 0, "reach_%s perguntou a ocupação, mapa %s" % [gtype, str(lv["map"])])
			Rules._act_with(s2, p, reach)
			runs.append([view.reads, str([s2.enemies, s2.escudos, s2.shield_by, s2.sujo, s2.pegadas, s2.combo])])
		var q1: Dictionary = runs[0][0]
		if q1.has(p1["cell"]) or q1.has(p2["cell"]):
			asked += 1
			continue
		same += 1
		eq(str(runs[1][0].keys()), str(q1.keys()), "perguntas diferentes na mesma classe: %s e %s, mapa %s" % [str(p1["cell"]), str(p2["cell"]), str(lv["map"])])
		eq(runs[1][1], runs[0][1], "estado diferente na mesma classe: %s e %s, mapa %s" % [str(p1["cell"]), str(p2["cell"]), str(lv["map"])])
		if runs[0][1] != str([st.enemies, st.escudos, st.shield_by, st.sujo, st.pegadas, st.combo]):
			changed += 1
	ok(same > 150 and changed > 50 and asked > 10, "casos (%d comparados, %d com efeito, %d com casa perguntada)" % [same, changed, asked])


# ---------------------------------------------------------------- P13: Lobisomem e período

## Mãos do teste abaixo: o Lobisomem sozinho, repetido e junto de quem age antes dele (Caramelo e
## Cobra movem, Saci e Boto/Iara/Galafuz ferem) e de um passivo.
const P13_HANDS := [
	["lobisomem"], ["lobisomem", "lobisomem"], ["caramelo", "lobisomem"], ["cobra", "lobisomem"],
	["saci", "lobisomem"], ["lobisomem", "iara"], ["boto", "lobisomem"], ["galafuz", "lobisomem"],
	["curupira", "caramelo", "lobisomem"], ["caramelo", "cobra", "lobisomem"],
	["saci", "lobisomem", "iara"], ["lobisomem", "lobisomem", "caramelo"],
]


func test_solve_rapido_igual_a_busca_direta_com_lobisomem_de_dia_e_de_noite() -> void:
	# P13: compara a busca rápida (podas por alcance e teto de dano, que recebe 3 x Poder em qualquer
	# período) com a direta e com FORCE_REPLAY, em fases de dia e de noite com Lobisomem na mão.
	ok(Rules._order.has("lobisomem"), "Lobisomem age (%s)" % str(Rules._order))
	var rng := RandomNumberGenerator.new()
	rng.seed = 20261203
	var wins := 0
	var night_wins := 0
	for k in 48:
		var hand: Array = P13_HANDS[k % P13_HANDS.size()]
		var three := hand.size() > 2
		var lv := _rand_cobra_level(rng, hand, Vector2i(7, 11) if three else Vector2i(1, 5), 1 + k % 4)
		@warning_ignore("integer_division")
		var night := (k / P13_HANDS.size()) % 2 == 1
		lv["period"] = "noite" if night else "dia"
		var power: Variant = 1 + k % 3
		if k % 5 == 4:
			power = {"lobisomem": 2, "saci": 1, "caramelo": 3}
		var direct: Dictionary = Rules._solve(lv, power, 99, 0, Rules.SEARCH_DIRECT)
		var fast := Rules.solve(lv, power)
		var where := "sorteada %d (%s, mapa %s, mão %s, invasores %s, Poder %s)" % [k, lv["period"], str(lv["map"]), str(hand), str(lv["enemies"]), str(power)]
		eq(str(fast["by_size"]), str(direct["by_size"]), "by_size, " + where)
		eq(fast["par"], direct["par"], "par, " + where)
		eq(fast["count"], direct["count"], "count, " + where)
		eq(str(fast["example"]), str(direct["example"]), "exemplo, " + where)
		var forced: Dictionary = Rules._solve(lv, power, 99, 0, Rules.SEARCH_FORCE_REPLAY)
		eq(str(forced), str(direct), "refazendo = direto, " + where)
		var tot := _total(direct)
		wins += tot
		if night:
			night_wins += tot
		if tot > 1:
			var lim := rng.randi_range(1, tot - 1)
			var cut := Rules.solve(lv, power, 99, lim)
			eq(_total(cut), lim, "limit %d, %s" % [lim, where])
			eq(str(cut["example"]), str(direct["example"]), "limit %d mesmo exemplo, %s" % [lim, where])
	# Limiares estimados sem o Lobisomem implementado: o dev-gdscript confere com a regra pronta.
	ok(wins > 30 and night_wins > 0, "há vitórias para comparar (%d; %d de noite)" % [wins, night_wins])


# ---------------------------------------------------------------- P14: Mula sem Cabeça e fogo

## Mãos do teste abaixo: a Mula (ordem 1) com cada guardião, inclusive os que movem invasor para
## o fogo depois dela (Caramelo, Cobra, Batatão; RULES 4.12) e outra Mula; as de 3 uma vez cada,
## em mapa com mais pedra (tempo da busca direta).
const P14_HANDS_2 := [
	["mula", "caramelo"], ["mula", "cobra"], ["mula", "batatao"], ["mula", "saci"],
	["mula", "boitata"], ["curupira", "mula"], ["mula", "mula"],
]
const P14_HANDS_3 := [
	["mula", "caramelo", "cobra"], ["curupira", "mula", "caramelo"],
	["mula", "caramelo", "batatao"], ["mula", "saci", "caramelo"],
]


## Vitórias de `lv` em que alguém leva Queimou (evento `burn`).
func _burn_wins(lv: Dictionary, power: Variant) -> int:
	var n := 0
	for sol in Rules.solutions(lv, power):
		var r: Dictionary = Rules.resolve(lv, sol, power)
		for e in r["events"]:
			if e["kind"] == "burn":
				n += 1
				break
	return n


## Rápido = direto (by_size, par, count, exemplo, limit) e FORCE_REPLAY = direto. Devolve o
## total de vitórias.
func _mula_compare(rng: RandomNumberGenerator, lv: Dictionary, power: Variant, where: String) -> int:
	var direct: Dictionary = Rules._solve(lv, power, 99, 0, Rules.SEARCH_DIRECT)
	var fast := Rules.solve(lv, power)
	eq(str(fast["by_size"]), str(direct["by_size"]), "by_size, " + where)
	eq(fast["par"], direct["par"], "par, " + where)
	eq(fast["count"], direct["count"], "count, " + where)
	eq(str(fast["example"]), str(direct["example"]), "exemplo, " + where)
	var forced: Dictionary = Rules._solve(lv, power, 99, 0, Rules.SEARCH_FORCE_REPLAY)
	eq(str(forced), str(direct), "refazendo = direto, " + where)
	var tot := _total(direct)
	if tot > 1:
		var lim := rng.randi_range(1, tot - 1)
		var cut := Rules.solve(lv, power, 99, lim)
		eq(_total(cut), lim, "limit %d, %s" % [lim, where])
		eq(str(cut["example"]), str(direct["example"]), "limit %d mesmo exemplo, %s" % [lim, where])
	return tot


func test_solve_rapido_igual_a_busca_direta_com_mula() -> void:
	# P14: o fogo da Mula é o primeiro estado escrito por uma ação no meio da busca que muda o
	# resultado de uma ação posterior (Caramelo/Cobra/Batatão movem invasor para o fogo: Queimou).
	# Compara a busca rápida com a direta e com FORCE_REPLAY, Poder int e Dictionary, todos os
	# tipos de invasor, mapas com Mata, Trilha, Rio e Pedra.
	ok(Rules._order.has("mula"), "Mula age (%s)" % str(Rules._order))
	var rng := RandomNumberGenerator.new()
	rng.seed = 1411  # escolhida entre 1405..1415: há vitória com Queimou nas sorteadas; ~25 s
	var hands: Array = []
	for i in 3:
		hands.append_array(P14_HANDS_2)
	hands.append_array(P14_HANDS_3)
	var wins := 0
	var three_wins := 0
	var burn_wins := 0
	for k in hands.size():
		var hand: Array = hands[k]
		var three := hand.size() > 2
		var lv := _rand_cobra_level(rng, hand, Vector2i(11, 15) if three else Vector2i(2, 6), 1 + k % 4)
		var power: Variant = 1 + k % 3
		if k % 5 == 4:
			power = {"mula": 2, "caramelo": 1, "saci": 3}
		var where := "sorteada %d (mapa %s, mão %s, invasores %s, Poder %s)" % [k, str(lv["map"]), str(hand), str(lv["enemies"]), str(power)]
		var tot := _mula_compare(rng, lv, power, where)
		wins += tot
		if three:
			three_wins += tot
		if tot > 0 and tot <= 3000:
			burn_wins += _burn_wins(lv, power)
	ok(wins > 1000 and three_wins > 0, "há vitórias para comparar (%d; %d com mão de 3)" % [wins, three_wins])
	ok(burn_wins > 0, "há vitória com Queimou nas sorteadas (%d)" % burn_wins)
	# Fixas (casos M4 e M5 de test_mula): a Mula acende, o Caramelo empurra para o fogo; na 2a,
	# duas Mulas e o Turista desliza por dois fogos.
	# Pedras fora das linhas e do caminho (tempo da busca direta).
	var m4 := fase(["######", "......", "......", "###.##", "###.##", "###.##"], ["mula", "caramelo"], {"enemies": [{"type": "grileiro", "x": 3, "y": 2}]})
	var m5 := fase(["######", "......", "......", "###.##", "###.##", "###.##"], ["mula", "mula", "caramelo"], {"enemies": [{"type": "turista", "x": 3, "y": 4}]})
	for fixed in [m4, m5]:
		var where := "fixa (mão %s, invasores %s)" % [str(fixed["hand"]), str(fixed["enemies"])]
		ok(_mula_compare(rng, fixed, 1, where) > 0, "há vitórias, " + where)
		ok(_burn_wins(fixed, 1) > 0, "há vitória com Queimou, " + where)


# ---------------------------------------------------------------- P15: Mãe-de-Ouro (solucionador)

## Estado sorteado para os testes de contrato da P15, como no teste de max_dmg: rio grande, fase 0
## dos invasores, invasores fora do início, feridos (vida 1..4) e derrotados. Devolve [estado, casas livres].
func _p15_state(rng: RandomNumberGenerator, gtype: String, k: int) -> Array:
	var lv := _rand_cobra_level(rng, [gtype], Vector2i(0, 5), 2 + k % 5)
	var free: Array = []
	for y in 6:
		for x in 6:
			if lv["map"][y][x] != "#":
				free.append(Vector2i(x, y))
	var st := ResolveState.new(lv, [], rng.randi_range(1, 3))
	st.enemies = Rules.new_enemies(lv)
	Rules._run_phase0_enemies(st)  # sujo e escudos, como na resolução
	var taken := {}
	for e in st.enemies:
		if rng.randi() % 3 == 0:
			var c: Vector2i = free[rng.randi_range(0, free.size() - 1)]
			if not taken.has(c):
				e["pos"] = c
		taken[e["pos"]] = true
		e["hp"] = rng.randi_range(1, 4)
		if rng.randi() % 6 == 0:
			e["alive"] = false
	var spots: Array = []
	for c in free:
		if not taken.has(c) and Rules._cell_error(lv, gtype, c) == "":
			spots.append(c)
	var others := {}
	for i in rng.randi_range(0, 3):
		var c: Vector2i = free[rng.randi_range(0, free.size() - 1)]
		if not taken.has(c):
			others[c] = true
	return [st, spots, others]


func test_max_target_hp_so_altera_quem_tem_vida_ate_o_limite() -> void:
	# Contrato de max_target_hp_<id> usado pela otimização 11 (Rules._floor_after, _search_inc (n)):
	# a ação só altera (casa, vida, vivo) invasores que começam com vida <= max_target_hp_<id>(Poder,
	# tipo); quem começa com mais sai igual. Só depende de Poder e tipo (não olha estado nem casa).
	var types: Array = Rules._max_target.keys()
	ok(types.has("mae_de_ouro"), "max_target_hp_mae_de_ouro existe (%s)" % str(types))
	var bodies := FileAccess.get_file_as_string("res://scripts/rules/actions.gd").replace("\r\n", "\n")
	for gtype in types:
		var at := bodies.find("static func max_target_hp_%s(" % gtype)
		var body := bodies.substr(at, bodies.find("\n\n\n", at) - at)
		for bad in ["st.", "occ", "placements", "cell"]:
			ok(not body.contains(bad), "max_target_hp_%s usa '%s'" % [gtype, bad])
	var rng := RandomNumberGenerator.new()
	rng.seed = 151515
	var spared := 0
	var hit := 0
	for k in 600:
		var gtype: String = types[k % types.size()]
		var drawn := _p15_state(rng, gtype, k)
		var st: ResolveState = drawn[0]
		var spots: Array = drawn[1]
		if spots.is_empty():
			continue
		var p := {"type": gtype, "cell": spots[rng.randi_range(0, spots.size() - 1)], "dir": rng.randi_range(0, 3)}
		var occ: Dictionary = drawn[2]
		occ[p["cell"]] = true
		st.placements = [p]
		st.occ = occ
		var before: Array = st.enemies.duplicate(true)
		Rules._act_with(st, p, Rules._reach_of(st.level, occ, p))
		var fn: Callable = Rules._max_target[gtype]
		for i in before.size():
			var b: Dictionary = before[i]
			var a: Dictionary = st.enemies[i]
			var m: int = fn.call(st.power, b["type"])
			if not b["alive"] or m < 0:
				continue
			if b["hp"] > m:
				spared += 1
				eq(str(a), str(b), "%s em %s, Poder %d, vida %d > %d e mudou, mapa %s" % [gtype, str(p["cell"]), st.power, b["hp"], m, str(st.level["map"])])
			elif str(a) != str(b):
				hit += 1
	ok(spared > 300 and hit > 100, "casos (%d acima do limite, %d alterados dentro)" % [spared, hit])


## Casas de `cells` com invasor vivo em `st` (qualquer tipo), como texto em ordem de leitura.
func _alive_in(st: ResolveState, cells: Array) -> String:
	var at := {}
	for e in st.enemies:
		if e["alive"]:
			at[e["pos"]] = true
	var out: Array = []
	for y in 6:
		for x in 6:
			var c := Vector2i(x, y)
			if at.has(c) and cells.has(c):
				out.append(c)
	return str(out)


func test_targets_only_mesma_acao_com_os_mesmos_alvos() -> void:
	# Contrato de targets_only_<id> usado pela otimização 12 (Rules._search_inc (o)): reach_<id> e
	# act_<id> não perguntam a ocupação, e duas casas com o mesmo conjunto de casas do alcance com
	# invasor vivo, a partir do mesmo estado e com outra ocupação, dão o mesmo estado final.
	var types: Array = Rules._targets_only.keys()
	ok(types.has("mae_de_ouro"), "targets_only_mae_de_ouro existe (%s)" % str(types))
	var rng := RandomNumberGenerator.new()
	rng.seed = 161616
	var same := 0
	var changed := 0
	var all_covered := 0
	for k in 600:
		var gtype: String = types[k % types.size()]
		var drawn := _p15_state(rng, gtype, k)
		var st: ResolveState = drawn[0]
		var spots: Array = drawn[1]
		if spots.size() < 2:
			continue
		var p1 := {"type": gtype, "cell": spots[rng.randi_range(0, spots.size() - 1)], "dir": rng.randi_range(0, 3)}
		var key := _alive_in(st, Rules._reach_of(st.level, {}, p1))
		var mates: Array = []
		for c in spots:
			if c != p1["cell"] and _alive_in(st, Rules._reach_of(st.level, {}, {"type": gtype, "cell": c, "dir": 0})) == key:
				mates.append(c)
		if mates.is_empty():
			continue
		var p2 := {"type": gtype, "cell": mates[rng.randi_range(0, mates.size() - 1)], "dir": rng.randi_range(0, 3)}
		var runs: Array = []
		for p in [p1, p2]:
			var s2 := ResolveState.new(st.level, [p], st.power)
			s2.copy_from(st)
			s2.placements = [p]
			var view := ResolveState.OccView.new()
			view.cells = (drawn[2] as Dictionary).duplicate()
			view.cells[p["cell"]] = true
			if p == p2:  # ocupação diferente na 2a (o solucionador põe outros guardiões em outras casas)
				view.cells[p1["cell"]] = true
			s2.occ = view
			var reach := Rules._reach_of(st.level, view, p)
			Rules._act_with(s2, p, reach)
			eq(view.reads.size(), 0, "%s perguntou a ocupação, mapa %s" % [gtype, str(st.level["map"])])
			runs.append(str([s2.enemies, s2.escudos, s2.shield_by, s2.sujo, s2.pegadas, s2.fogo, s2.combo]))
		same += 1
		eq(runs[1], runs[0], "mesmos alvos %s, estado diferente: %s e %s, mapa %s" % [key, str(p1["cell"]), str(p2["cell"]), str(st.level["map"])])
		if runs[0] != str([st.enemies, st.escudos, st.shield_by, st.sujo, st.pegadas, st.fogo, st.combo]):
			changed += 1
		if key == _alive_in(st, _all_cells()):
			all_covered += 1
	ok(same > 200 and changed > 50 and all_covered > 20, "casos (%d comparados, %d com efeito, %d cobrindo todos os vivos)" % [same, changed, all_covered])


func _all_cells() -> Array:
	var out: Array = []
	for y in 6:
		for x in 6:
			out.append(Vector2i(x, y))
	return out


## Mãos do teste abaixo: a Mãe sozinha, repetida, depois de quem move (Caramelo, Cobra, Mula), de
## quem fere (Saci, Lobisomem), do Boto (never_clears) e do Curupira (passivo); e mãos de 3 com o
## nó do meio que a otimização 11 (n) pula (Caramelo antes de duas Mães).
const P15_HANDS_2 := [
	["mae_de_ouro"], ["mae_de_ouro", "mae_de_ouro"], ["mae_de_ouro", "mae_de_ouro"], ["caramelo", "mae_de_ouro"], ["curupira", "mae_de_ouro"],
	["saci", "mae_de_ouro"], ["cobra", "mae_de_ouro"], ["boto", "mae_de_ouro"], ["lobisomem", "mae_de_ouro"],
	["mula", "mae_de_ouro"],
]
const P15_HANDS_3 := [
	["caramelo", "mae_de_ouro", "mae_de_ouro"], ["curupira", "caramelo", "mae_de_ouro"],
	["caramelo", "cobra", "mae_de_ouro"], ["mula", "caramelo", "mae_de_ouro"], ["caramelo", "saci", "mae_de_ouro"],
	["caramelo", "mae_de_ouro", "mae_de_ouro"],
]


func test_solve_rapido_igual_a_busca_direta_com_mae_de_ouro() -> void:
	# P15: a Área de 24 casas anula as podas por alcance; entram o limite de vida de alvo
	# (max_target_hp, otimização 11: tetos em sequência e nó sem saída (n)) e a ação só pelos alvos
	# (targets_only, otimização 12 (o)). Compara a busca rápida com a direta e com FORCE_REPLAY, com
	# `limit`, Poder int e Dictionary, todos os tipos de invasor (Influencer: escudo; drone).
	var rng := RandomNumberGenerator.new()
	rng.seed = 1505
	var hands: Array = []
	for i in 2:
		hands.append_array(P15_HANDS_2)
	hands.append_array(P15_HANDS_3)
	var wins := 0
	var three_wins := 0
	var by_life := 0  # subconjuntos pulados só por causa do limite de vida (a soma dos tetos não pulava)
	for k in hands.size():
		var hand: Array = hands[k]
		var three := hand.size() > 2
		var lv := _rand_cobra_level(rng, hand, Vector2i(11, 15) if three else Vector2i(2, 6), 2 + k % 4)
		var power: Variant = 1 + k % 3
		if hand.count("mae_de_ouro") > 1:
			power = 1 + k % 2  # em Poder 3 a Mãe acerta qualquer vida inicial (até 3): sem poda por vida
		if k % 5 == 4:
			power = {"mae_de_ouro": 1, "caramelo": 2, "saci": 3}
		var where := "sorteada %d (mapa %s, mão %s, invasores %s, Poder %s)" % [k, str(lv["map"]), str(hand), str(lv["enemies"]), str(power)]
		var tot := _mula_compare(rng, lv, power, where)
		wins += tot
		if three:
			three_wins += tot
		var ctx = Rules._new_ctx(lv, power, 0, Rules.SEARCH_FAST)
		for mask in range(1, 1 << hand.size()):  # cada subconjunto que a busca visita
			var sub: Array = []
			for i in hand.size():
				if mask & (1 << i):
					sub.append(hand[i])
			sub.sort_custom(func(a, b): return Rules.order_index(a) < Rules.order_index(b))
			if Rules._hopeless(ctx, sub) and not _sum_hopeless(ctx, sub):
				by_life += 1
	ok(wins > 300 and three_wins > 0, "há vitórias para comparar (%d; %d com mão de 3)" % [wins, three_wins])
	ok(by_life >= 3, "poda por vida exercitada (%d subconjuntos sem saída só pelo limite de vida)" % by_life)
	# Fixa: Grileiro (vida 2) e Lenhador; Caramelo antes de duas Mães. Em Poder 1 a Mãe não acerta
	# quem tem vida 2: depois de um latido que não pega o Grileiro o nó não tem saída (n); em Poder 2 tem.
	var lv0 := fase(["#..###", "#..###", "......", "......", "###...", "###..."], ["caramelo", "mae_de_ouro", "mae_de_ouro"],
		{"enemies": [{"type": "grileiro", "x": 1, "y": 0}, {"type": "lenhador", "x": 4, "y": 5}]})
	var subset := ["caramelo", "mae_de_ouro", "mae_de_ouro"]
	var c1 = Rules._new_ctx(lv0, 1, 0, Rules.SEARCH_FAST)
	ok(not Rules._hopeless(c1, subset), "Caramelo sem teto: o subconjunto inteiro não é pulado")
	var maes := ["mae_de_ouro", "mae_de_ouro"]
	ok(Rules._hopeless(c1, maes) and not _sum_hopeless(c1, maes), "Poder 1: duas Mães somam 2, mas nenhuma acerta vida 2 (11)")
	ok(Rules._doomed(c1, subset, 1, c1.base0, {}, Rules._suffix_thresholds(c1, subset)), "Poder 1: o Grileiro (vida 2) não cai com duas Mães (n)")
	ok(not Rules._doomed(c1, subset, 1, c1.base0, {Vector2i(2, 2): true}, Rules._suffix_thresholds(c1, subset)), "casa perguntada válida para uma Mãe: sem poda (n)")
	var c2 = Rules._new_ctx(lv0, 2, 0, Rules.SEARCH_FAST)
	ok(not Rules._doomed(c2, subset, 1, c2.base0, {}, Rules._suffix_thresholds(c2, subset)), "Poder 2: a Mãe acerta vida 2 (n)")
	for pw in [1, 2]:
		ok(_mula_compare(rng, lv0, pw, "fixa, Poder %d" % pw) >= 0, "fixa, Poder %d" % pw)
	ok(_total(Rules.solve(lv0, 1)) > 0, "fixa: há vitória em Poder 1 (o latido acerta o Grileiro)")


## A poda antiga da otimização 9: algum vivo com mais vida que a SOMA dos tetos (sem o limite de vida).
func _sum_hopeless(ctx, subset: Array) -> bool:
	for e in ctx.base0.enemies:
		if not e["alive"]:
			continue
		var total := 0
		for g in subset:
			var c: int = ctx.cap[g][e["type"]]
			if c < 0:
				total = -1
				break
			total += c
		if total >= 0 and e["hp"] > total:
			return true
	return false


# ---------------------------------------------------------------- P15, revisão: otimizações 11 (n) e 12 (o)

func test_doomed_olha_todos_os_que_faltam_contra_as_casas_perguntadas() -> void:
	# Otimização 11 (n): o nó só é pulado se NENHUM dos que faltam (subset[from..]) tem casa válida e
	# sem conflito em Q. Mão [caramelo, cobra, mae_de_ouro]: os que faltam depois do Caramelo têm
	# casas DIFERENTES (Cobra só no Rio, Mãe só na Mata). Tratorzão (vida 3), Poder 1: Cobra tira 1,
	# a Mãe não acerta vida 2: ele sobrevive aos tetos, então só Q decide.
	var lv := fase(["......", "......", "..~~..", "..~~..", "......", "......"], ["caramelo", "cobra", "mae_de_ouro"],
		{"enemies": [{"type": "trator", "x": 5, "y": 5}]})
	var subset := ["caramelo", "cobra", "mae_de_ouro"]
	var c = Rules._new_ctx(lv, 1, 0, Rules.SEARCH_FAST)
	var thr: Array = Rules._suffix_thresholds(c, subset)
	var mata := Vector2i(0, 0)  # válida só para a Mãe
	var rio := Vector2i(2, 2)  # válida só para a Cobra
	ok(Rules._doomed(c, subset, 1, c.base0, {}, thr), "Q vazio: Tratorzão sobrevive a Cobra + Mãe, nó sem saída")
	ok(not Rules._doomed(c, subset, 1, c.base0, {mata: true}, thr), "Q = casa de Mata: o TERCEIRO (Mãe) pode cair nela, sem poda")
	ok(not Rules._doomed(c, subset, 1, c.base0, {rio: true}, thr), "Q = casa de Rio: o segundo (Cobra) pode cair nela, sem poda")
	ok(not Rules._doomed(c, subset, 1, c.base0, {Vector2i(5, 5): true, mata: true}, thr), "Q com casa de invasor e casa da Mãe: sem poda")
	ok(Rules._doomed(c, subset, 1, c.base0, {Vector2i(5, 5): true}, thr), "Q só com casa de invasor (ninguém pode ficar): poda")
	ok(Rules._doomed(c, subset, 2, c.base0, {rio: true}, thr), "só a Mãe falta e Q é Rio: poda")
	ok(not Rules._doomed(c, subset, 2, c.base0, {mata: true}, thr), "só a Mãe falta e Q é Mata: sem poda")
	c.placed.append({"type": "caramelo", "cell": Vector2i(0, 4), "dir": 0})  # coluna 0: (0,0) conflita
	ok(Rules._doomed(c, subset, 1, c.base0, {mata: true}, thr), "casa de Q em conflito com os posicionados: poda")
	ok(not Rules._doomed(c, subset, 1, c.base0, {mata: true, Vector2i(1, 0): true}, thr), "outra casa de Mata livre em Q: sem poda")
	c.placed.clear()


## Fase da otimização 11 (n) em que só o TERCEIRO guardião, numa casa de Q, muda o passo do primeiro.
## Mão [cobra, saci, galafuz], Poder 1. Influencer (2,1) na margem protege o Tratorzão (3,1), que
## começa no rio. Destinos do Influencer: cima (2,0) é Mata, direita (3,1) tem o Tratorzão, baixo
## (2,2) livre. Sem ninguém em (2,2) ele é puxado para lá, depois do Tratorzão na leitura: o aperto
## gasta o escudo do Tratorzão (fica com 3) e só então derrota o Influencer. Saci (1) + Galafuz (1)
## não bastam: depois da Cobra o nó não tem saída pelos tetos. Com o Galafuz em (2,2) (casa de Q,
## inválida para o Saci, o segundo) o Influencer vai para a esquerda (1,1), antes do Tratorzão: cai
## primeiro, o escudo some, o Tratorzão leva 1 da Cobra, 1 do Saci (4,0) e 1 do Galafuz: vitória.
const DOOM3_MAP := ["......", ".~.~..", ".~~~..", "...~..", "......", "......"]


func _doom3_level() -> Dictionary:
	return fase(DOOM3_MAP, ["cobra", "saci", "galafuz"],
		{"enemies": [{"type": "trator", "x": 3, "y": 1}, {"type": "influencer", "x": 2, "y": 1}]})


func test_solve_fase_em_que_so_o_terceiro_em_casa_perguntada_salva_o_no() -> void:
	var lv := _doom3_level()
	var win_sol := [g("cobra", 3, 3), g("saci", 4, 0), g("galafuz", 2, 2)]
	var rw := Rules.resolve(lv, win_sol, 1)
	eq(rw["win"], true, "Galafuz em (2,2) desvia o Influencer e vence")
	var rl := Rules.resolve(lv, [g("cobra", 3, 3), g("saci", 4, 0), g("galafuz", 1, 1)], 1)
	eq(rl["win"], false, "Galafuz fora de (2,2): o Tratorzão sobra")
	var c = Rules._new_ctx(lv, 1, 0, Rules.SEARCH_FAST)
	var subset := ["cobra", "saci", "galafuz"]
	ok(not Rules._hopeless(c, subset), "o subconjunto inteiro não é sem saída")
	var rng := RandomNumberGenerator.new()
	rng.seed = 3113
	var tot := _mula_compare(rng, lv, 1, "fixa do terceiro em Q (n)")
	ok(tot >= 1, "há vitória na fase fixa (%d)" % tot)
	var sols: Array = Rules.solutions(lv, 1)
	ok(str(sols).contains(str(win_sol)), "a vitória com o Galafuz em (2,2) é achada pela busca rápida")


## Fase da otimização 12 (o): [batatao, mae_de_ouro], Poder 1. Batatão (5,5) para a esquerda: a bola
## passa (4,5), (3,5), gira na Pedra (2,5) para cima e sobe a coluna 3, derrotando o Influencer
## (3,2): o escudo do Lenhador (2,2) some e a Mãe o finaliza em qualquer casa de onde o alcança
## (folhas com b = base vencem). Com a Mãe em (3,4) ou (3,3), casas do caminho (perguntadas), a bola
## para antes do Influencer: o Lenhador, antes dele na leitura, segura o golpe com o escudo e
## sobrevive. A folha refeita perde; reaproveitar a vitória de `base` nela estaria errado.
func _t_only_level() -> Dictionary:
	return fase(["......", "......", "......", "......", "......", "..#..."], ["batatao", "mae_de_ouro"],
		{"enemies": [{"type": "lenhador", "x": 2, "y": 2}, {"type": "influencer", "x": 3, "y": 2}]})


func test_solve_folha_refeita_da_mae_de_ouro_nao_reaproveita_a_vitoria_de_base() -> void:
	var lv := _t_only_level()
	var bat := g("batatao", 5, 5, ESQUERDA)
	eq(Rules.resolve(lv, [bat, g("mae_de_ouro", 0, 0)], 1)["win"], true, "Mãe fora do caminho: vence")
	for cell in [Vector2i(3, 4), Vector2i(3, 3)]:
		var r := Rules.resolve(lv, [bat, g("mae_de_ouro", cell.x, cell.y)], 1)
		eq(r["win"], false, "Mãe em %s para a bola: o Lenhador com escudo sobrevive" % str(cell))
		eq(vida(r, 2, 2), 1, "Lenhador vivo, Mãe em %s" % str(cell))
	eq(Rules.resolve(lv, [bat, g("mae_de_ouro", 3, 1)], 1)["win"], true, "Mãe em (3,1), depois do Influencer: vence")
	var rng := RandomNumberGenerator.new()
	rng.seed = 1212
	var direct: Dictionary = Rules._solve(lv, 1, 99, 0, Rules.SEARCH_DIRECT)
	var fast := Rules.solve(lv, 1)
	eq(str(fast["by_size"]), str(direct["by_size"]), "by_size, fixa da otimização 12 (o)")
	eq(fast["count"], direct["count"], "count, fixa da otimização 12 (o)")
	eq(str(fast["example"]), str(direct["example"]), "exemplo, fixa da otimização 12 (o)")
	var sols := str(Rules.solutions(lv, 1))
	for cell in [Vector2i(3, 4), Vector2i(3, 3)]:
		ok(not sols.contains(str([bat, g("mae_de_ouro", cell.x, cell.y)])), "solutions não tem a Mãe em %s" % str(cell))
	ok(_mula_compare(rng, lv, 1, "fixa da otimização 12 (o)") > 1, "fixa da otimização 12 (o) tem vitórias")


## P18: Rules.solutions(lv, power, limit) devolve o prefixo de tamanho `limit` da lista completa
## (mesma ordem), e a lista completa quando limit = 0 ou maior que o total. Em todas as fases do jogo.
func test_solutions_com_limit_devolve_o_prefixo_da_lista_completa() -> void:
	var n := 0
	for lv in LevelLoader.load_game():
		var full: Array = Rules.solutions(lv, 1)
		eq(str(Rules.solutions(lv, 1, 0)), str(full), "%s: limit 0 = lista completa" % lv["id"])
		for k in [1, 2, full.size(), full.size() + 1]:
			if k < 1:
				continue
			eq(str(Rules.solutions(lv, 1, k)), str(full.slice(0, mini(k, full.size()))), "%s: limit %d = prefixo" % [lv["id"], k])
		n += 1
	ok(n >= 70, "conferiu as %d fases do jogo" % n)


# ---------------------------------------------------------------- P22: ET de Varginha (alvos)

## Mãos do teste abaixo: o ET sozinho, repetido, antes e depois de quem move (Mula 1, Caramelo 2,
## Cobra 3) e de quem fere (Boto 5, Saci 6, Iara 10), com passivo. As de 3, em mapa com mais pedra.
const P22_HANDS_2 := [
	["et_varginha"], ["et_varginha", "et_varginha"], ["et_varginha", "saci"], ["et_varginha", "iara"],
	["et_varginha", "boto"], ["caramelo", "et_varginha"], ["cobra", "et_varginha"],
	["mula", "et_varginha"], ["curupira", "et_varginha"], ["et_varginha", "boitata"],
]
const P22_HANDS_3 := [
	["et_varginha", "saci", "iara"], ["caramelo", "et_varginha", "saci"],
	["curupira", "et_varginha", "iara"], ["et_varginha", "boto", "iara"],
]


func test_solve_rapido_igual_a_busca_direta_com_et_e_alvos() -> void:
	# P22 (RULES 4.13.10): o ET testa os alvos de cada casa (até 24) e a poda dos alvos que não
	# mudam nada (classes P e H, só com o ET agindo primeiro). Compara a busca rápida, a refazendo
	# sempre a parte resolvida e a lista completa (Rules.solutions) com a busca direta, e confere
	# que o exemplo traz o `target` e vence na resolução direta.
	ok(Rules._order.has("et_varginha"), "ET age (%s)" % str(Rules._order))
	var rng := RandomNumberGenerator.new()
	rng.seed = 22042
	var wins := 0
	var with_target := 0
	for k in 40:
		var three := k % 5 == 4
		var hand: Array = P22_HANDS_3[(k / 5) % P22_HANDS_3.size()] if three else P22_HANDS_2[k % P22_HANDS_2.size()]
		var lv := _rand_cobra_level(rng, hand, Vector2i(11, 15) if three else Vector2i(2, 7), 1 + k % 3)
		var power: Variant = 1 + k % 3
		var direct: Dictionary = Rules._solve(lv, power, 99, 0, Rules.SEARCH_DIRECT)
		var fast := Rules.solve(lv, power)
		var where := "sorteada %d (mapa %s, mão %s, invasores %s, Poder %s)" % [k, str(lv["map"]), str(hand), str(lv["enemies"]), str(power)]
		eq(str(fast["by_size"]), str(direct["by_size"]), "by_size, " + where)
		eq(fast["par"], direct["par"], "par, " + where)
		eq(fast["count"], direct["count"], "count, " + where)
		eq(str(fast["example"]), str(direct["example"]), "exemplo, " + where)
		var forced: Dictionary = Rules._solve(lv, power, 99, 0, Rules.SEARCH_FORCE_REPLAY)
		eq(str(forced), str(direct), "refazendo = direto, " + where)
		var sols: Array = Rules.solutions(lv, power)
		eq(sols.size(), int(direct["by_size"].get(hand.size(), 0)), "solutions lista cada (casa, alvo), " + where)
		for sol in sols:
			var ex: Array = sol
			eq(Rules.resolve(lv, ex, power)["win"], true, "solução listada vence, " + where)
		var tot := _total(direct)
		wins += tot
		var ex0: Array = direct["example"]
		for pl in ex0:
			if pl["type"] == "et_varginha":
				ok(pl.has("target"), "o exemplo traz o target, " + where)
				with_target += 1
		if tot > 1:
			var lim := rng.randi_range(1, tot - 1)
			var cut := Rules.solve(lv, power, 99, lim)
			eq(_total(cut), lim, "limit %d, %s" % [lim, where])
			eq(str(cut["example"]), str(direct["example"]), "limit %d mesmo exemplo, %s" % [lim, where])
	ok(wins > 30 and with_target > 5, "há vitórias com o ET para comparar (%d; %d exemplos com ET)" % [wins, with_target])
