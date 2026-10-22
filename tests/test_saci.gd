extends "res://tests/base_test.gd"
## Saci (RULES 4.2).


func test_saci_acerta_as_quatro_diagonais() -> void:
	var lv := fase(["......", ".G.G..", "......", ".G.G..", "......", "......"], ["saci"])
	var r := resolver(lv, [g("saci", 2, 2)])
	eq(vida(r, 1, 1), 1, "diagonal cima-esquerda")
	eq(vida(r, 3, 1), 1, "diagonal cima-direita")
	eq(vida(r, 1, 3), 1, "diagonal baixo-esquerda")
	eq(vida(r, 3, 3), 1, "diagonal baixo-direita")


func test_saci_alcanca_2_casas() -> void:
	var lv := fase(["......", "......", "......", "......", "....G.", "......"], ["saci"])
	var r := resolver(lv, [g("saci", 2, 2)])
	eq(vida(r, 4, 4), 1, "2 casas na diagonal é atingido")


func test_saci_nao_alcanca_3_casas() -> void:
	var lv := fase(["......", "......", "......", "......", "......", ".....G"], ["saci"])
	var r := resolver(lv, [g("saci", 2, 2)])
	eq(vida(r, 5, 5), 2, "3 casas na diagonal não é atingido")
	sem_evento(r, "hit")


func test_saci_pedra_na_primeira_casa_bloqueia_a_segunda() -> void:
	var lv := fase(["......", "......", "..#...", "...G..", "......", "......"], ["saci"])
	var r := resolver(lv, [g("saci", 1, 1)])
	eq(vida(r, 3, 3), 2, "a pedra em (2,2) protege (3,3)")


func test_saci_guardiao_na_diagonal_nao_bloqueia() -> void:
	var lv := fase(["......", "......", "......", "...G..", "......", "......"], ["caramelo", "saci"])
	var r := resolver(lv, [g("caramelo", 2, 2, CIMA), g("saci", 1, 1)])
	eq(vida(r, 3, 3), 1, "o raio atravessa o guardião")


func test_saci_na_borda_nao_quebra() -> void:
	var lv := fase(["......", "......", "..G...", "......", "......", "......"], ["saci"])
	var r := resolver(lv, [g("saci", 0, 0)])
	eq(vida(r, 2, 2), 1, "canto: só a diagonal para dentro funciona")


func test_saci_poder_2_derruba_grileiro() -> void:
	var lv := fase(["......", "......", "......", "...G..", "......", "......"], ["saci"])
	var r := resolver(lv, [g("saci", 2, 2)], 2)
	eq(r["win"], true, "2 de dano derrota o grileiro")


func test_saci_nao_acerta_ortogonais() -> void:
	var lv := fase(["......", "......", "..G...", "...G..", "......", "......"], ["saci"])
	var r := resolver(lv, [g("saci", 2, 3)])
	eq(vida(r, 2, 2), 2, "acima: não é diagonal")
	eq(vida(r, 3, 3), 2, "ao lado: não é diagonal")


func test_saci_acerta_as_duas_casas_da_mesma_diagonal() -> void:
	var lv := fase(["......", "......", "......", "...G..", "....G.", "......"], ["saci"])
	var r := resolver(lv, [g("saci", 2, 2)])
	eq(vida(r, 3, 3), 1, "primeira casa")
	eq(vida(r, 4, 4), 1, "segunda casa")
