extends "res://tests/base_test.gd"
## Testes das regras do protótipo v0.1 (Caramelo, Saci, Iara e 4 invasores).
## A suíte completa é expandida no prompt P01.


func test_posicao_um_por_linha() -> void:
	var lv := fase(["......", "......", "......", "......", "......", "L....."], ["caramelo", "saci"])
	var err := Rules.placement_error(lv, [g("caramelo", 1, 2)], "saci", Vector2i(4, 2))
	eq(err, "Só um guardião por linha.", "dois guardiões na mesma linha")


func test_posicao_um_por_coluna() -> void:
	var lv := fase(["......", "......", "......", "......", "......", "L....."], ["caramelo", "saci"])
	var err := Rules.placement_error(lv, [g("caramelo", 1, 2)], "saci", Vector2i(1, 4))
	eq(err, "Só um guardião por coluna.", "dois guardiões na mesma coluna")


func test_iara_so_no_rio() -> void:
	var lv := fase(["......", "..~...", "......", "......", "......", "L....."], ["iara"])
	ok(Rules.placement_error(lv, [], "iara", Vector2i(0, 0)) != "", "Iara não fica na mata")
	eq(Rules.placement_error(lv, [], "iara", Vector2i(2, 1)), "", "Iara fica no rio")


func test_ninguem_na_pedra() -> void:
	var lv := fase(["......", "..#...", "......", "......", "......", "L....."], ["caramelo"])
	ok(Rules.placement_error(lv, [], "caramelo", Vector2i(2, 1)) != "", "pedra não aceita guardião")


func test_caramelo_acerta_e_empurra() -> void:
	var lv := fase(["......", "......", "..G...", "......", "......", "......"], ["caramelo"])
	var r := resolver(lv, [g("caramelo", 2, 5, CIMA)])
	eq(vida(r, 2, 1), 1, "grileiro leva 1 e anda 1 casa para cima")
	tem_evento(r, "move")


func test_caramelo_para_na_pedra() -> void:
	var lv := fase(["......", "..G...", "......", "..#...", "......", "......"], ["caramelo"])
	var r := resolver(lv, [g("caramelo", 2, 5, CIMA)])
	eq(vida(r, 2, 1), 2, "latido não passa da pedra")


func test_bateu_na_borda() -> void:
	var lv := fase(["..G...", "......", "......", "......", "......", "......"], ["caramelo"])
	var r := resolver(lv, [g("caramelo", 2, 5, CIMA)])
	eq(r["win"], true, "1 do latido + 1 do Bateu derrota o grileiro")
	tem_evento(r, "bump")


func test_turista_desliza_ate_o_rio() -> void:
	var lv := fase(["......", "......", ".T..~.", "......", "......", "......"], ["caramelo"])
	var r := resolver(lv, [g("caramelo", 0, 2, DIREITA)])
	eq(vida(r, 4, 2), 1, "turista desliza até o rio e para")
	tem_evento(r, "splash")


func test_turista_desliza_e_bate_na_pedra() -> void:
	var lv := fase(["......", "......", ".T..#.", "......", "......", "......"], ["caramelo"])
	var r := resolver(lv, [g("caramelo", 0, 2, DIREITA)])
	eq(r["win"], true, "turista desliza, bate na pedra e cai")
	tem_evento(r, "bump")


func test_trator_nao_se_move() -> void:
	var lv := fase(["......", "......", "..R...", "......", "......", "......"], ["caramelo"])
	var r := resolver(lv, [g("caramelo", 2, 5, CIMA)])
	eq(vida(r, 2, 2), 2, "trator leva 1 e fica no lugar")
	tem_evento(r, "firm")
	sem_evento(r, "bump")


func test_saci_diagonais_e_pedra_bloqueia() -> void:
	var lv := fase(["L.....", ".#....", "......", "......", "....L.", "......"], ["saci"])
	var r := resolver(lv, [g("saci", 2, 2)])
	eq(vida(r, 4, 4), -1, "lenhador na diagonal (2 casas) cai")
	eq(vida(r, 0, 0), 1, "pedra bloqueia a diagonal")


func test_iara_afoga_e_acerta_colado() -> void:
	var lv := fase(["......", "..~L..", "..~...", "..~...", "......", ".....L"], ["iara"],
		{"enemies": [{"type": "grileiro", "x": 2, "y": 3}]})
	var r := resolver(lv, [g("iara", 2, 1)])
	eq(vida(r, 2, 3), -1, "grileiro no rio leva 2 e afoga")
	eq(vida(r, 3, 1), -1, "lenhador colado leva 1")
	eq(vida(r, 5, 5), 1, "lenhador longe não é afetado")
	tem_evento(r, "drown")


func test_ordem_global_independe_da_lista() -> void:
	var lv := fase(["......", "..~...", "......", "......", "......", "L....."], ["caramelo", "saci", "iara"])
	var r := resolver(lv, [g("iara", 2, 1), g("saci", 4, 3), g("caramelo", 0, 2, BAIXO)])
	var ordem := []
	for ev in r["events"]:
		if ev["kind"] == "act":
			ordem.append(ev["guardian"])
	eq(ordem, ["caramelo", "saci", "iara"], "ordem de ação é sempre a global")


func test_poder_2_dobra_dano_de_guardiao() -> void:
	var lv := fase(["......", "......", "..G...", "......", "......", "......"], ["caramelo"])
	var r := resolver(lv, [g("caramelo", 2, 5, CIMA)], 2)
	eq(r["win"], true, "grileiro (2) cai com um latido de Poder 2")
	sem_evento(r, "move")


func test_estrelas() -> void:
	eq(Rules.stars(true, 1, 2, 2), 3, "Nv1 com par = 3 estrelas")
	eq(Rules.stars(true, 1, 3, 2), 2, "Nv1 acima do par = 2 estrelas")
	eq(Rules.stars(true, 2, 1, 1), 1, "Poder 2 = 1 estrela")
	eq(Rules.stars(false, 1, 1, 1), 0, "derrota = 0")


func test_determinismo() -> void:
	var lv := fase(["......", ".T..~.", "..G...", "....#.", "...R..", "......"], ["caramelo", "saci"])
	var pos := [g("caramelo", 0, 1, DIREITA), g("saci", 1, 3)]
	var a := str(resolver(lv, pos)["events"])
	var b := str(resolver(lv, pos)["events"])
	eq(a, b, "mesma entrada gera os mesmos eventos")
