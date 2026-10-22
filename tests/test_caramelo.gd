extends "res://tests/base_test.gd"
## Caramelo (RULES 4.1 e 3.4).


func test_late_para_cima() -> void:
	var lv := fase(["......", "......", "......", "..G...", "......", "......"], ["caramelo"])
	var r := resolver(lv, [g("caramelo", 2, 5, CIMA)])
	eq(vida(r, 2, 2), 1, "grileiro leva 1 e sobe 1 casa")


func test_late_para_direita() -> void:
	var lv := fase(["......", "......", "...G..", "......", "......", "......"], ["caramelo"])
	var r := resolver(lv, [g("caramelo", 0, 2, DIREITA)])
	eq(vida(r, 4, 2), 1, "grileiro leva 1 e vai 1 casa para a direita")


func test_late_para_baixo() -> void:
	var lv := fase(["......", "......", "......", "..G...", "......", "......"], ["caramelo"])
	var r := resolver(lv, [g("caramelo", 2, 0, BAIXO)])
	eq(vida(r, 2, 4), 1, "grileiro leva 1 e desce 1 casa")


func test_late_para_esquerda() -> void:
	var lv := fase(["......", "......", "...G..", "......", "......", "......"], ["caramelo"])
	var r := resolver(lv, [g("caramelo", 5, 2, ESQUERDA)])
	eq(vida(r, 2, 2), 1, "grileiro leva 1 e vai 1 casa para a esquerda")


func test_caramelo_para_na_pedra() -> void:
	var lv := fase(["......", "..G...", "..#...", "......", "......", "......"], ["caramelo"])
	var r := resolver(lv, [g("caramelo", 2, 5, CIMA)])
	eq(vida(r, 2, 1), 2, "grileiro atrás da pedra não é atingido")
	sem_evento(r, "hit")


func test_caramelo_para_em_guardiao() -> void:
	var lv := fase(["......", "..G...", "......", "......", "......", "......"], ["caramelo", "saci"])
	var r := resolver(lv, [g("caramelo", 2, 5, CIMA), g("saci", 2, 3)])
	eq(vida(r, 2, 1), 2, "grileiro atrás do guardião não é atingido")
	sem_evento(r, "hit")


func test_invasores_nao_param_a_linha() -> void:
	var lv := fase(["......", "..G...", "......", "..G...", "......", "......"], ["caramelo"])
	var r := resolver(lv, [g("caramelo", 2, 5, CIMA)])
	eq(vida(r, 2, 0), 1, "o de trás leva 1 e sobe")
	eq(vida(r, 2, 2), 1, "o da frente também leva 1 e sobe")


func test_processa_do_mais_distante_para_o_mais_proximo() -> void:
	var lv := fase(["......", "......", "..G...", "..G...", "......", "......"], ["caramelo"])
	var r := resolver(lv, [g("caramelo", 2, 5, CIMA)])
	eq(vida(r, 2, 1), 1, "o de trás andou para (2,1)")
	eq(vida(r, 2, 2), 1, "o da frente andou para (2,2)")
	sem_evento(r, "bump")


func test_empurrao_contra_invasor_vivo_e_bateu() -> void:
	var lv := fase(["......", "......", "..R...", "..G...", "......", "......"], ["caramelo"])
	var r := resolver(lv, [g("caramelo", 2, 5, CIMA)])
	eq(kinds(r).count("bump"), 1, "um Bateu")
	eq(vida(r, 2, 2), 2, "trator leva só o latido")
	eq(vida(r, 2, 3), -1, "grileiro: 1 do latido + 1 do Bateu")


func test_empurrao_contra_guardiao_e_bateu() -> void:
	var lv := fase(["......", "......", "......", "..G...", "......", "......"], ["caramelo", "saci"])
	var r := resolver(lv, [g("caramelo", 2, 5, CIMA), g("saci", 2, 2)])
	eq(kinds(r).count("bump"), 1, "um Bateu")
	eq(r["win"], true, "latido + Bateu derrotam o grileiro")


func test_empurrao_para_o_rio_e_splash() -> void:
	var lv := fase(["......", "......", "..~...", "..G...", "......", "......"], ["caramelo"])
	var r := resolver(lv, [g("caramelo", 2, 5, CIMA)])
	tem_evento(r, "splash")
	eq(vida(r, 2, 2), 1, "grileiro parou no rio com 1 de vida")


func test_lenhador_derrotado_nao_e_empurrado() -> void:
	var lv := fase(["......", "......", "......", "..L...", "......", "......"], ["caramelo"])
	var r := resolver(lv, [g("caramelo", 2, 5, CIMA)])
	eq(r["win"], true, "lenhador cai com o latido")
	sem_evento(r, "move")
	sem_evento(r, "bump")
