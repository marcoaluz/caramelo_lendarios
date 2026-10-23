extends "res://tests/base_test.gd"
## Garimpeiro e rio sujo (RULES 1, 3.1, 3.4.6, 4.6, 5.1, 8). Casos D1-D12 do P09.
## Letra D = garimpeiro sobre Mata; garimpeiro em rio entra por `enemies` (extras).


func _cs(pares: Array) -> Array:
	var out := []
	for p in pares:
		out.append(Vector2i(p[0], p[1]))
	return out


func _evs(r: Dictionary, kind: String) -> Array:
	var out := []
	for ev in r["events"]:
		if ev["kind"] == kind:
			out.append(ev)
	return out


func _inim(tipo: String, x: int, y: int) -> Dictionary:
	return {"type": tipo, "x": x, "y": y}


## Caramelo longe de tudo, só para ter um guardião posicionado.
func _longe() -> Array:
	return [g("caramelo", 0, 5, BAIXO)]


## D1 fase 0 a partir de casa de terra: só rios ortogonais, em ordem de leitura
func test_garimpeiro_fase0_suja_rios_ortogonais_ao_inicio() -> void:
	var lv := fase(["......", ".~~...", ".~D~..", "......", "......", "......"], ["caramelo"])
	var r := resolver(lv, _longe())
	var ds := _evs(r, "dirty")
	eq(ds.size(), 1, "um dirty")
	if ds.is_empty():
		return
	eq(ds[0]["id"], 0, "id do garimpeiro")
	eq(ds[0]["pos"], Vector2i(2, 2), "pos = início do garimpeiro")
	eq(ds[0]["cells"], _cs([[2, 1], [1, 2], [3, 2]]), "só os colados, em ordem de leitura (diagonal (1,1) fora)")
	eq(kinds(r)[0], "dirty", "dirty é o primeiro evento")
	sem_evento(r, "splash")


## D1b início em rio: a própria casa entra na sujeira
func test_garimpeiro_fase0_inclui_a_propria_casa_se_for_rio() -> void:
	var lv := fase(["......", "..~...", "..~...", "......", "......", "......"], ["caramelo"],
		{"enemies": [_inim("garimpeiro", 2, 2)]})
	var r := resolver(lv, _longe())
	var ds := _evs(r, "dirty")
	eq(ds.size(), 1, "um dirty")
	if ds.is_empty():
		return
	eq(ds[0]["pos"], Vector2i(2, 2), "pos")
	eq(ds[0]["cells"], _cs([[2, 1], [2, 2]]), "vizinho e a própria casa, ordem de leitura")


## D2 borda e nada novo
func test_garimpeiro_no_canto_suja_so_o_que_existe() -> void:
	var lv := fase(["~~....", "~#....", "......", "......", "......", "......"], ["caramelo"],
		{"enemies": [_inim("garimpeiro", 0, 0)]})
	var r := resolver(lv, [g("caramelo", 3, 5, BAIXO)])
	var ds := _evs(r, "dirty")
	eq(ds.size(), 1, "um dirty")
	if ds.is_empty():
		return
	eq(ds[0]["cells"], _cs([[0, 0], [1, 0], [0, 1]]), "canto: pedra e borda ignoradas")


func test_garimpeiro_sem_rio_colado_nao_emite_dirty() -> void:
	var lv := fase(["......", "......", "..D...", "....~.", "......", "......"], ["caramelo"])
	var r := resolver(lv, _longe())
	sem_evento(r, "dirty")


## D3 a Iara não afoga em rio sujo
func test_iara_nao_afoga_garimpeiro_em_rio_sujo() -> void:
	var lv := fase(["~....~", "......", "......", "...~..", "...~..", "......"], ["iara"],
		{"enemies": [_inim("garimpeiro", 3, 3), _inim("grileiro", 5, 0)]})
	var r := resolver(lv, [g("iara", 0, 0)])
	eq(vida(r, 3, 3), 2, "garimpeiro em rio sujo não se afoga")
	sem_evento(r, "hit")
	eq(vida(r, 5, 0), -1, "grileiro em rio limpo se afoga (controle)")
	eq(_evs(r, "drown").size(), 1, "só um afogamento")
	eq(r["win"], false, "garimpeiro segue vivo")


func test_iara_alcance_deixa_de_fora_sujeira_inicial() -> void:
	var lv := fase(["~....~", "......", "......", "...~..", "...~..", "......"], ["iara"],
		{"enemies": [_inim("garimpeiro", 3, 3)]})
	var p := g("iara", 0, 0)
	var esperado := _cs([[5, 0], [1, 0], [0, 1]])
	eq(Rules.reach_cells(lv, [p], p), esperado, "rios fora de S0 (menos o dela) + vizinhas")
	var r := resolver(lv, [p])
	eq(_evs(r, "act")[0]["cells"], esperado, "act.cells = reach_cells")


## D4 rio sujo é terra para a Iara: colado leva P
func test_iara_acerta_com_p_invasor_em_rio_sujo_colado() -> void:
	var lv := fase(["......", "......", "..~...", "..~...", "..D...", "......"], ["iara"],
		{"enemies": [_inim("grileiro", 2, 3)]})
	var r := resolver(lv, [g("iara", 2, 2)])
	var hits := _evs(r, "hit")
	eq(hits.size(), 1, "um hit")
	if hits.is_empty():
		return
	eq(hits[0]["source"], "iara", "origem")
	eq(hits[0]["dmg"], 1, "P")
	sem_evento(r, "drown")
	eq(vida(r, 2, 3), 1, "grileiro 2 - 1")
	var acts := _evs(r, "act")
	eq(acts.size(), 1, "um act")
	if acts.is_empty():
		return
	eq(acts[0]["cells"], _cs([[2, 1], [3, 2], [2, 3], [1, 2]]), "sem rio fora de S0: vizinhas cima, direita, baixo, esquerda")


## RULES 4.6 item 5: rios fora de S0 primeiro; vizinhas (inclusive rio sujo de S0) depois, em cima/direita/baixo/esquerda
func test_iara_alcance_rio_sujo_colado_entra_na_ordem_das_vizinhas() -> void:
	# garimpeiro em (3,3), mata: S0 = {(2,3)}. Iara em (2,2).
	var lv := fase(["......", "..~...", "..~...", "..~D..", "......", "......"], ["iara"])
	var p := g("iara", 2, 2)
	var esperado := _cs([[2, 1], [3, 2], [2, 3], [1, 2]])
	eq(Rules.reach_cells(lv, [p], p), esperado, "reach_cells: (2,1) rio limpo, depois vizinhas sem repetir")
	var r := resolver(lv, [p])
	var acts := _evs(r, "act")
	eq(acts.size(), 1, "um act")
	if acts.is_empty():
		return
	eq(acts[0]["cells"], esperado, "act.cells = reach_cells")


func test_iara_afoga_o_mesmo_invasor_se_o_rio_nao_estiver_sujo() -> void:
	var lv := fase(["......", "......", "..~...", "..~...", "......", "......"], ["iara"],
		{"enemies": [_inim("grileiro", 2, 3)]})
	var r := resolver(lv, [g("iara", 2, 2)])
	tem_evento(r, "drown")
	sem_evento(r, "hit")
	eq(r["win"], true, "afogado (2 x P)")


## D5 empurrado para rio sujo: só splash
func test_empurrado_para_rio_ja_sujo_so_faz_splash() -> void:
	var lv := fase(["......", "......", ".D~...", "..G...", "......", "......"], ["caramelo"])
	var r := resolver(lv, [g("caramelo", 2, 5, CIMA)])
	eq(_evs(r, "dirty").size(), 1, "só o dirty da fase 0")
	var ks := kinds(r)
	eq(ks[0], "dirty", "fase 0 primeiro")
	tem_evento(r, "splash")
	eq(vida(r, 2, 2), 1, "grileiro 2 - 1 do latido")


## D5b unidade em ResolveState
func _estado(linhas: Array) -> ResolveState:
	var st := ResolveState.new(fase(linhas, []), [], 1)
	st.enemies = Rules.new_enemies(st.level)
	return st


func test_resolvestate_entrar_em_rio_ja_sujo_nao_emite_dirty() -> void:
	var st := _estado(["D~....", "......", "......", "......", "......", "......"])
	st.sujo[Vector2i(1, 0)] = true
	st.move(st.enemies[0], Vector2i(1, 0))
	var ks := []
	for ev in st.events:
		ks.append(ev["kind"])
	eq(ks, ["move", "splash"], "casa já suja: só move e splash")


func test_resolvestate_entrar_em_rio_limpo_emite_dirty_antes_do_splash() -> void:
	var st := _estado(["D~....", "......", "......", "......", "......", "......"])
	st.move(st.enemies[0], Vector2i(1, 0))
	var ks := []
	for ev in st.events:
		ks.append(ev["kind"])
	eq(ks, ["move", "dirty", "splash"], "casa limpa")
	var d: Dictionary = st.events[1]
	eq(d.get("cells", null), [Vector2i(1, 0)], "cells = destino")
	eq(d.get("pos", null), Vector2i(1, 0), "pos = destino")
	eq(d.get("id", null), 0, "id")
	ok(st.sujo.has(Vector2i(1, 0)), "casa ficou suja")


## D6 Galafuz não é afetado pela sujeira
func test_galafuz_pode_ficar_em_rio_sujo_e_acerta_o_garimpeiro() -> void:
	var lv := fase(["......", "......", "..~...", "......", "....~.", "......"], ["galafuz"],
		{"enemies": [_inim("garimpeiro", 4, 4)]})
	eq(Rules.placement_error(lv, [], "galafuz", Vector2i(4, 4)), "Já tem invasor aí.", "casa do invasor continua recusada")
	var lv2 := fase(["......", "......", "..~...", "..~...", "......", "......"], ["galafuz"],
		{"enemies": [_inim("garimpeiro", 2, 3)]})
	eq(Rules.placement_error(lv2, [], "galafuz", Vector2i(2, 2)), "", "rio sujo (S0) é posicionável")
	var r := resolver(lv, [g("galafuz", 2, 2)])
	eq(vida(r, 4, 4), 1, "Galafuz acerta garimpeiro em rio sujo")


## D7 dois garimpeiros: união, só casas novas
func test_dois_garimpeiros_so_listam_casas_novas() -> void:
	var lv := fase(["......", "......", ".D~D~.", "......", "......", "......"], ["caramelo"])
	var r := resolver(lv, _longe())
	var ds := _evs(r, "dirty")
	eq(ds.size(), 2, "dois dirty")
	if ds.is_empty():
		return
	eq(ds[0]["id"], 0, "primeiro")
	eq(ds[0]["cells"], _cs([[2, 2]]), "primeiro suja o rio do meio")
	eq(ds[1]["id"], 1, "segundo")
	eq(ds[1]["cells"], _cs([[4, 2]]), "segundo só a casa nova")


func test_dois_garimpeiros_sem_casa_nova_nao_emite() -> void:
	var lv := fase(["......", "......", ".D~D..", "......", "......", "......"], ["caramelo"])
	var r := resolver(lv, _longe())
	eq(_evs(r, "dirty").size(), 1, "o segundo não tem nada novo")


## D8 guardião aquático na casa não impede a sujeira
func test_guardiao_aquatico_nao_impede_a_sujeira() -> void:
	var lv := fase(["......", "......", ".D~...", "......", "......", "......"], ["iara"])
	var r := resolver(lv, [g("iara", 2, 2)])
	var ds := _evs(r, "dirty")
	eq(ds.size(), 1, "dirty emitido")
	if ds.is_empty():
		return
	eq(ds[0]["cells"], _cs([[2, 2]]), "casa da Iara suja")


## D9 combo com Curupira: dirty, shield, pegadas (por tipo)
func test_fase0_ordem_dirty_shield_pegadas_mesmo_com_influencer_antes() -> void:
	var lv := fase(["IL....", "......", "...D~.", "......", "......", "......"], ["curupira"])
	var r := resolver(lv, [g("curupira", 0, 5, DIREITA)])
	eq(kinds(r).slice(0, 3), ["dirty", "shield", "pegadas"], "ordem da fase 0")


## D10 Turista desliza para rio sujo: só splash, para
func test_turista_desliza_para_rio_sujo_e_para() -> void:
	var lv := fase(["......", "......", "CT..~.", "....D.", "......", "......"], ["caramelo"])
	var r := resolver(lv, [g("caramelo", 0, 2, DIREITA)])
	eq(_evs(r, "dirty").size(), 1, "só o da fase 0")
	eq(kinds(r)[0], "dirty", "dirty primeiro")
	eq(_evs(r, "move").size(), 3, "desliza 3 casas")
	tem_evento(r, "splash")
	eq(vida(r, 4, 2), 1, "turista no rio com 1 de vida")


## D11 Poder 2
func test_iara_poder_2_acerta_colado_em_rio_sujo_com_2() -> void:
	var lv := fase(["......", "......", "..~...", "..~...", "..D...", "......"], ["iara"],
		{"enemies": [_inim("trator", 2, 3)]})
	var r := resolver(lv, [g("iara", 2, 2)], 2)
	var hits := _evs(r, "hit")
	eq(hits.size(), 1, "um hit")
	if hits.is_empty():
		return
	eq(hits[0]["dmg"], 2, "P = 2")
	eq(vida(r, 2, 3), 1, "trator 3 - 2")
	sem_evento(r, "drown")


func test_iara_poder_2_ainda_nao_afoga_em_rio_sujo_nao_colado() -> void:
	var lv := fase(["~.....", "......", "......", "...~..", "...~..", "......"], ["iara"],
		{"enemies": [_inim("garimpeiro", 3, 3)]})
	var r := resolver(lv, [g("iara", 0, 0)], 2)
	eq(vida(r, 3, 3), 2, "sem afogar")
	sem_evento(r, "drown")


## D12 sem garimpeiro nada muda (goldens são cobertos por test_golden.gd)
func test_sem_garimpeiro_nao_ha_dirty_e_iara_afoga_como_antes() -> void:
	var lv := fase(["......", "..~...", "..~...", "......", "......", "......"], ["iara"],
		{"enemies": [_inim("trator", 2, 2)]})
	var r := resolver(lv, [g("iara", 2, 1)])
	sem_evento(r, "dirty")
	tem_evento(r, "drown")
	eq(vida(r, 2, 2), 1, "trator 3 - 2")
