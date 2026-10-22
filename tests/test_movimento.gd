extends "res://tests/base_test.gd"
## Movimento de invasores (RULES 3.4) e Bateu (3.3).


func test_turista_desliza_varias_casas_ate_o_rio() -> void:
	var lv := fase(["......", "......", ".T...~", "......", "......", "......"], ["caramelo"])
	var r := resolver(lv, [g("caramelo", 0, 2, DIREITA)])
	eq(kinds(r).count("move"), 4, "4 casas de deslize")
	eq(vida(r, 5, 2), 1, "parou no rio com 1 de vida")


func test_turista_para_no_rio() -> void:
	var lv := fase(["......", "......", ".T.~..", "......", "......", "......"], ["caramelo"])
	var r := resolver(lv, [g("caramelo", 0, 2, DIREITA)])
	eq(kinds(r).count("move"), 2, "desliza até o rio e não passa")
	eq(vida(r, 3, 2), 1, "no rio")
	tem_evento(r, "splash")
	sem_evento(r, "bump")


func test_turista_bate_em_pedra() -> void:
	var lv := fase(["......", "......", ".T..#.", "......", "......", "......"], ["caramelo"])
	var r := resolver(lv, [g("caramelo", 0, 2, DIREITA)])
	eq(kinds(r).count("move"), 2, "desliza 2 casas")
	eq(kinds(r).count("bump"), 1, "Bateu na pedra")
	eq(r["win"], true, "1 do latido + 1 do Bateu derrotam o turista")


func test_turista_bate_em_outro_invasor_sem_dano_no_outro() -> void:
	var lv := fase(["......", "......", ".T..R.", "......", "......", "......"], ["caramelo"])
	var r := resolver(lv, [g("caramelo", 0, 2, DIREITA)])
	eq(kinds(r).count("bump"), 1, "só o turista leva Bateu")
	eq(vida(r, 4, 2), 2, "trator leva só o latido")
	eq(r["win"], false, "trator segue vivo")


func test_turista_derrotado_no_bateu_para() -> void:
	var lv := fase(["......", "......", "...T..", "......", "......", "......"], ["caramelo"])
	var r := resolver(lv, [g("caramelo", 0, 2, DIREITA)])
	eq(kinds(r).count("move"), 2, "desliza até a borda")
	eq(kinds(r).slice(-2), ["bump", "defeat"], "termina no Bateu")


func test_turista_colado_na_pedra_nao_anda() -> void:
	var lv := fase(["......", "......", "..#...", "..T...", "......", "......"], ["caramelo"])
	var r := resolver(lv, [g("caramelo", 2, 5, CIMA)])
	sem_evento(r, "move")
	tem_evento(r, "bump")


func test_trator_firm_sem_dano() -> void:
	var lv := fase(["..R...", "......", "......", "......", "......", "......"], ["caramelo"])
	var r := resolver(lv, [g("caramelo", 2, 5, CIMA)])
	tem_evento(r, "firm")
	sem_evento(r, "bump")
	sem_evento(r, "move")
	eq(vida(r, 2, 0), 2, "só o latido")


func test_invasor_derrotado_libera_a_casa() -> void:
	var lv := fase(["......", "......", "..L...", "..G...", "......", "......"], ["caramelo"])
	var r := resolver(lv, [g("caramelo", 2, 5, CIMA)])
	sem_evento(r, "bump")
	eq(vida(r, 2, 2), 1, "grileiro ocupou a casa do lenhador derrotado")


func test_bateu_causa_sempre_1_de_dano() -> void:
	var lv := fase(["..G...", "......", "......", "......", "......", "......"], ["caramelo"])
	var r := resolver(lv, [g("caramelo", 2, 5, CIMA)])
	var achou := false
	for ev in r["events"]:
		if ev["kind"] == "bump":
			achou = true
			eq(ev["dmg"], 1, "dano do Bateu")
	ok(achou, "houve Bateu")
