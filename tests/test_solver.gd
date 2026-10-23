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
const HAND_TYPES := ["caramelo", "saci", "iara", "boitata", "curupira", "galafuz"]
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
func _rand_level(rng: RandomNumberGenerator, max_hand: int, rocks := Vector2i(3, 9), with_curupira := false, with_batatao := false, fixed_hand := [], with_garimpeiro := false) -> Dictionary:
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
		# pares: com Garimpeiro (busca direta); ímpares: sem, para a busca incremental e as podas rodarem com Galafuz+Iara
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
	var checked := 0
	var touched := 0
	for k in 150:
		var lv := _rand_level(rng, 1, Vector2i(2, 8), false, false, [], k % 2 == 0)
		var gtype: String = acting[k % acting.size()]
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
		var p := {"type": gtype, "cell": spots[rng.randi_range(0, spots.size() - 1)], "dir": rng.randi_range(0, 3)}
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
	var shrunk := 0
	var checked := 0
	for k in 300:
		var lv := _rand_level(rng, 1, Vector2i(1, 6), false, false, [], k % 2 == 0)
		var gtype: String = types[k % types.size()]
		var spots: Array = []
		for y in 6:
			for x in 6:
				if Rules._cell_error(lv, gtype, Vector2i(x, y)) == "":
					spots.append(Vector2i(x, y))
		if spots.is_empty():
			continue
		var p := {"type": gtype, "cell": spots[rng.randi_range(0, spots.size() - 1)], "dir": rng.randi_range(0, 3)}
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
