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


# ---- state.move direto, com pegadas/fogo preenchidos à mão (RULES 3.4)

func _estado(linhas: Array, pos_guard: Array = []) -> ResolveState:
	var st := ResolveState.new(fase(linhas, []), pos_guard, 1)
	st.enemies = Rules.new_enemies(st.level)
	return st


func _kinds_st(st: ResolveState) -> Array:
	var out := []
	for ev in st.events:
		out.append(ev["kind"])
	return out


func test_move_pegada_deixa_tonto_sem_entrar() -> void:
	var st := _estado(["L.....", "......", "......", "......", "......", "......"])
	st.pegadas[Vector2i(1, 0)] = true
	var e: Dictionary = st.enemies[0]
	st.move(e, Vector2i(1, 0))
	eq(_kinds_st(st), ["tonto", "defeat"], "tonto e derrotado (vida 1)")
	eq(e["pos"], Vector2i(0, 0), "não entrou")


func test_move_pegada_vem_antes_de_entrar_e_bateu_vem_antes_da_pegada() -> void:
	var st := _estado(["G.....", "......", "......", "......", "......", "......"])
	st.pegadas[Vector2i(1, 0)] = true
	var e: Dictionary = st.enemies[0]
	st.move(e, Vector2i(1, 0))
	eq(e["pos"], Vector2i(0, 0), "ficou na casa de origem")
	eq(e["hp"], 1, "1 de dano")
	eq(_kinds_st(st), ["tonto"], "só tonto")
	# casa com guardião e pegada: Bateu tem prioridade (passo 2 antes do 3)
	var st2 := _estado(["G.....", "......", "......", "......", "......", "......"], [g("saci", 1, 0)])
	st2.pegadas[Vector2i(1, 0)] = true
	st2.move(st2.enemies[0], Vector2i(1, 0))
	eq(_kinds_st(st2), ["bump"], "bump antes de tonto")


func test_move_fogo_queima_e_continua_no_turista() -> void:
	var st := _estado(["T.....", "......", "......", "......", "......", "......"])
	st.fogo[Vector2i(2, 0)] = true
	st.move(st.enemies[0], Vector2i(1, 0))
	var ks := _kinds_st(st)
	eq(ks.count("move"), 5, "desliza até a borda")
	eq(ks.count("burn"), 1, "queimou uma vez")
	eq(ks.count("bump"), 1, "Bateu na borda depois de continuar")
	eq(st.enemies[0]["hp"], 0, "queimou 1 e bateu 1")
	eq(st.enemies[0]["pos"], Vector2i(5, 0), "continuou deslizando")


func test_move_fogo_derrota_e_para() -> void:
	var st := _estado(["L.....", "......", "......", "......", "......", "......"])
	st.fogo[Vector2i(1, 0)] = true
	var e: Dictionary = st.enemies[0]
	st.move(e, Vector2i(1, 0))
	eq(_kinds_st(st), ["move", "burn", "defeat"], "move, burn, defeat e para")
	eq(e["alive"], false, "derrotado")


func test_move_voador_nao_se_move() -> void:
	var st := _estado(["V.....", "......", "......", "......", "......", "......"])
	st.move(st.enemies[0], Vector2i(1, 0))
	eq(st.events.size(), 0, "voador não gera evento")
	eq(st.enemies[0]["pos"], Vector2i(0, 0), "não se moveu")


func test_garimpeiro_suja_rio_ao_entrar() -> void:
	var st := _estado(["D~....", "......", "......", "......", "......", "......"])
	st.move(st.enemies[0], Vector2i(1, 0))
	ok(st.sujo.has(Vector2i(1, 0)), "casa ficou suja")
	eq(_kinds_st(st), ["move", "dirty", "splash"], "evento dirty emitido")
