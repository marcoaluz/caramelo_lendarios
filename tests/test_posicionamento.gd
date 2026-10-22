extends "res://tests/base_test.gd"
## Posicionamento (RULES seção 2): placement_error.

const MAPA := ["......", "......", "......", "......", "......", "L....."]


func test_linha_repetida_e_recusada() -> void:
	var lv := fase(MAPA, ["caramelo", "saci"])
	eq(Rules.placement_error(lv, [g("caramelo", 1, 2)], "saci", Vector2i(4, 2)), "Só um guardião por linha.", "mesma linha")


func test_coluna_repetida_e_recusada() -> void:
	var lv := fase(MAPA, ["caramelo", "saci"])
	eq(Rules.placement_error(lv, [g("caramelo", 1, 2)], "saci", Vector2i(1, 4)), "Só um guardião por coluna.", "mesma coluna")


func test_mesma_casa_e_recusada() -> void:
	var lv := fase(MAPA, ["caramelo", "saci"])
	eq(Rules.placement_error(lv, [g("caramelo", 1, 2)], "saci", Vector2i(1, 2)), "Já tem guardião aí.", "casa ocupada por guardião")


func test_pedra_e_recusada() -> void:
	var lv := fase(["......", "..#...", "......", "......", "......", "L....."], ["caramelo"])
	eq(Rules.placement_error(lv, [], "caramelo", Vector2i(2, 1)), "Pedra não dá para ocupar.", "pedra")


func test_casa_de_inicio_de_invasor_e_recusada() -> void:
	var lv := fase(MAPA, ["caramelo"])
	eq(Rules.placement_error(lv, [], "caramelo", Vector2i(0, 5)), "Já tem invasor aí.", "casa de invasor")


func test_iara_em_mata_e_recusada() -> void:
	var lv := fase(["......", "..~...", "......", "......", "......", "L....."], ["iara"])
	eq(Rules.placement_error(lv, [], "iara", Vector2i(0, 0)), "A Iara só fica no rio.", "Iara na mata")


func test_iara_em_rio_e_aceita() -> void:
	var lv := fase(["......", "..~...", "......", "......", "......", "L....."], ["iara"])
	eq(Rules.placement_error(lv, [], "iara", Vector2i(2, 1)), "", "Iara no rio")


func test_caramelo_em_rio_e_recusado() -> void:
	var lv := fase(["......", "..~...", "......", "......", "......", "L....."], ["caramelo"])
	eq(Rules.placement_error(lv, [], "caramelo", Vector2i(2, 1)), "Só a Iara fica no rio.", "terrestre no rio")


func test_fora_do_grid_e_recusado() -> void:
	var lv := fase(MAPA, ["caramelo"])
	eq(Rules.placement_error(lv, [], "caramelo", Vector2i(6, 0)), "Fora do mapa.", "x = 6")
	eq(Rules.placement_error(lv, [], "caramelo", Vector2i(0, 6)), "Fora do mapa.", "y = 6")
	eq(Rules.placement_error(lv, [], "caramelo", Vector2i(-1, 0)), "Fora do mapa.", "x = -1")
	eq(Rules.placement_error(lv, [], "caramelo", Vector2i(0, -1)), "Fora do mapa.", "y = -1")


func test_reposicionar_ignora_o_proprio_guardiao() -> void:
	var lv := fase(MAPA, ["caramelo"])
	var placed := [g("caramelo", 1, 2)]
	eq(Rules.placement_error(lv, placed, "caramelo", Vector2i(1, 3)), "Só um guardião por coluna.", "sem ignore conflita consigo")
	eq(Rules.placement_error(lv, placed, "caramelo", Vector2i(1, 3), 0), "", "com ignore_index não conflita")


func test_tres_guardioes_em_diagonal_sao_validos() -> void:
	var lv := fase(["......", "......", "..~...", "......", "......", "L....."], ["caramelo", "saci", "iara"])
	var placed := []
	eq(Rules.placement_error(lv, placed, "caramelo", Vector2i(0, 0)), "", "primeiro")
	placed.append(g("caramelo", 0, 0))
	eq(Rules.placement_error(lv, placed, "saci", Vector2i(1, 1)), "", "segundo")
	placed.append(g("saci", 1, 1))
	eq(Rules.placement_error(lv, placed, "iara", Vector2i(2, 2)), "", "terceiro")
