extends "res://tests/base_test.gd"
## Curupira e pegadas (RULES 3.1, 3.2, 3.4, 4.3 v1.2, 8).
## Legenda dos mapas: L lenhador, G grileiro, T turista, R trator; direções 0 cima, 1 direita,
## 2 baixo, 3 esquerda. Mapas padrão: tudo mata, salvo indicado.
## TODO (fora do P06, tipos ainda desabilitados):
##  - T17 Garimpeiro (D): invasor que dá Tonto na pegada ao ser empurrado/andar; rio sujo vem
##    antes das pegadas na fase 0 (fica para P09/P10/P14).
##  - T18 Drone (V): parado numa pegada bloqueia como invasor vivo (Bateu) (P09/P10/P14).
##  - T19 Influencer (I): escudo absorve o Tonto (shield_block, sem evento tonto) e o invasor
##    também não entra (P09/P10/P14).
##  - Mula sem Cabeça: pegada + fogo na mesma casa, Tonto antes, sem queimar (P09/P10/P14).


func _evs(r: Dictionary, kind: String) -> Array:
	var out: Array = []
	for ev in r["events"]:
		if ev["kind"] == kind:
			out.append(ev)
	return out


func _cs(lista: Array) -> Array:
	var out: Array = []
	for p in lista:
		out.append(Vector2i(p[0], p[1]))
	return out


## Mapa de 6 linhas, todo mata, com a linha `y` substituída.
func _mapa(y: int = -1, linha: String = "", extra: Dictionary = {}) -> Array:
	var m: Array = []
	for i in 6:
		m.append("......")
	if y >= 0:
		m[y] = linha
	for k in extra:
		m[k] = extra[k]
	return m


func _pegadas_cells(r: Dictionary) -> Array:
	var ps := _evs(r, "pegadas")
	if ps.is_empty():
		return [null]
	return ps[0]["cells"]


func _sol_str(p: Dictionary) -> String:
	return "%s(%d,%d)%d" % [p["type"], p["cell"].x, p["cell"].y, p["dir"]]


# ------------------------------------------------------------------ T1

func test_curupira_marca_tres_pegadas_na_direcao_e_so_emite_pegadas() -> void:
	var lv := fase(_mapa(5, ".....L"), ["curupira"])
	var p := g("curupira", 1, 2, DIREITA)
	var r := resolver(lv, [p])
	var esperado := _cs([[2, 2], [3, 2], [4, 2]])
	eq(kinds(r), ["pegadas"], "só o evento pegadas")
	var ps := _evs(r, "pegadas")
	if ps.size() == 1:
		eq(ps[0].get("cell", null), Vector2i(1, 2), "cell = casa do Curupira")
		eq(ps[0].get("cells", null), esperado, "pegadas perto -> longe")
	eq(Rules.reach_cells(lv, [p], p), esperado, "reach_cells = cells do evento")
	eq(vida(r, 5, 5), 1, "lenhador intacto")
	eq(r["win"], false, "sem vitória")


# ------------------------------------------------------------------ T2

func test_pedra_corta_a_linha_de_pegadas() -> void:
	var lv := fase(_mapa(2, "....#.", {5: ".....L"}), ["curupira"])
	var r := resolver(lv, [g("curupira", 1, 2, DIREITA)])
	eq(_pegadas_cells(r), _cs([[2, 2], [3, 2]]), "para antes da pedra em (4,2)")


func test_pedra_colada_da_pegadas_vazio_mas_o_evento_sai() -> void:
	var lv := fase(_mapa(2, "....#.", {5: ".....L"}), ["curupira"])
	var r := resolver(lv, [g("curupira", 5, 2, ESQUERDA)])
	eq(kinds(r), ["pegadas"], "evento sai mesmo vazio")
	eq(_pegadas_cells(r), [], "cells vazio")


# ------------------------------------------------------------------ T3

func test_guardiao_na_linha_corta_as_pegadas_e_nao_marca_a_casa_dele() -> void:
	var lv := fase(_mapa(5, ".....L"), ["curupira", "saci"])
	var r := resolver(lv, [g("curupira", 0, 2, DIREITA), g("saci", 3, 2)])
	eq(_pegadas_cells(r), _cs([[1, 2], [2, 2]]), "para no saci em (3,2)")
	var ks := kinds(r)
	eq(ks.size(), 2, "pegadas + act")
	if ks.size() == 2:
		eq(ks[0], "pegadas", "pegadas primeiro")
		eq(ks[1], "act", "depois act do saci")
	eq(_evs(r, "act")[0]["guardian"] if not _evs(r, "act").is_empty() else "", "saci", "act é do saci")


func test_posicionar_na_linha_do_curupira_e_recusado() -> void:
	var lv := fase(_mapa(5, ".....L"), ["curupira", "saci"])
	eq(Rules.placement_error(lv, [g("curupira", 0, 2, DIREITA)], "saci", Vector2i(3, 2)),
		"Só um guardião por linha.", "mesma linha")


# ------------------------------------------------------------------ T4

func test_borda_do_mapa_corta_as_pegadas() -> void:
	var lv := fase(_mapa(5, ".....L"), ["curupira"])
	var r := resolver(lv, [g("curupira", 4, 2, DIREITA)])
	eq(_pegadas_cells(r), _cs([[5, 2]]), "só (5,2), depois é borda")


func test_curupira_virado_para_a_borda_da_pegadas_vazio() -> void:
	var lv := fase(_mapa(5, ".....L"), ["curupira"])
	var r := resolver(lv, [g("curupira", 2, 0, CIMA)])
	eq(kinds(r), ["pegadas"], "evento sai")
	eq(_pegadas_cells(r), [], "cells vazio")


# ------------------------------------------------------------------ T5

func test_rio_conta_no_limite_mas_nao_recebe_pegada() -> void:
	var lv := fase(_mapa(2, "..~...", {5: ".....L"}), ["curupira"])
	var r := resolver(lv, [g("curupira", 0, 2, DIREITA)])
	eq(_pegadas_cells(r), _cs([[1, 2], [3, 2]]), "(2,2) rio sem pegada; (4,2) além do limite")


func test_trilha_recebe_pegada_e_rios_seguidos_gastam_o_limite() -> void:
	var lv := fase(_mapa(2, ".~~=..", {5: ".....L"}), ["curupira"])
	var r := resolver(lv, [g("curupira", 0, 2, DIREITA)])
	eq(_pegadas_cells(r), _cs([[3, 2]]), "só a trilha em (3,2)")


# ------------------------------------------------------------------ T6

func _lv_t6(mao: Array, tipo: String = "G") -> Dictionary:
	var linha := "..%s..." % tipo
	return fase(_mapa(3, linha), mao)


func test_invasor_empurrado_para_a_pegada_leva_tonto_e_fica() -> void:
	var lv := _lv_t6(["curupira", "caramelo"])
	var r := resolver(lv, [g("curupira", 0, 2, DIREITA), g("caramelo", 2, 5, CIMA)])
	eq(kinds(r), ["pegadas", "act", "hit", "tonto", "defeat"], "sequência")
	var ps := _evs(r, "pegadas")
	if ps.size() == 1:
		eq(ps[0]["cell"], Vector2i(0, 2), "cell")
		eq(ps[0]["cells"], _cs([[1, 2], [2, 2], [3, 2]]), "cells")
	var a := _evs(r, "act")
	if a.size() == 1:
		eq(a[0]["guardian"], "caramelo", "act caramelo")
		eq(a[0]["cell"], Vector2i(2, 5), "act.cell")
		eq(a[0]["cells"], _cs([[2, 4], [2, 3], [2, 2], [2, 1], [2, 0]]), "latido não para na pegada")
	var h := _evs(r, "hit")
	if h.size() == 1:
		eq(h[0]["id"], 0, "hit id")
		eq(h[0]["dmg"], 1, "hit dmg")
		eq(h[0]["hp"], 1, "hit hp")
		eq(h[0]["source"], "caramelo", "hit source")
		eq(h[0]["pos"], Vector2i(2, 3), "hit pos")
	var t := _evs(r, "tonto")
	if t.size() == 1:
		eq(t[0]["id"], 0, "tonto id")
		eq(t[0]["dmg"], 1, "tonto dmg")
		eq(t[0]["hp"], 0, "tonto hp")
		eq(t[0]["pos"], Vector2i(2, 3), "tonto pos: não saiu de (2,3)")
	var d := _evs(r, "defeat")
	if d.size() == 1:
		eq(d[0]["id"], 0, "defeat id")
	sem_evento(r, "move")
	eq(r["win"], true, "vitória")


func test_lenhador_morre_no_latido_e_pegada_nao_entra_em_cena() -> void:
	var lv := _lv_t6(["curupira", "caramelo"], "L")
	var r := resolver(lv, [g("curupira", 0, 2, DIREITA), g("caramelo", 2, 5, CIMA)])
	tem_evento(r, "hit")
	tem_evento(r, "defeat")
	sem_evento(r, "tonto")
	eq(r["win"], true, "vitória")


# ------------------------------------------------------------------ T7

func test_turista_deslizando_para_na_pegada_com_tonto() -> void:
	var lv := fase(_mapa(2, ".T...~"), ["curupira", "caramelo"])
	var r := resolver(lv, [g("curupira", 3, 4, CIMA), g("caramelo", 0, 2, DIREITA)])
	eq(kinds(r), ["pegadas", "act", "hit", "move", "tonto", "defeat"], "sequência")
	var ps := _evs(r, "pegadas")
	if ps.size() == 1:
		eq(ps[0]["cells"], _cs([[3, 3], [3, 2], [3, 1]]), "pegadas na coluna 3")
	var h := _evs(r, "hit")
	if h.size() == 1:
		eq(h[0]["hp"], 1, "hit hp 1")
	var m := _evs(r, "move")
	if m.size() == 1:
		eq(m[0]["from"], Vector2i(1, 2), "move from")
		eq(m[0]["to"], Vector2i(2, 2), "move to")
	var t := _evs(r, "tonto")
	if t.size() == 1:
		eq(t[0]["hp"], 0, "tonto hp")
		eq(t[0]["pos"], Vector2i(2, 2), "tonto pos")
	sem_evento(r, "splash")
	eq(r["win"], true, "vitória")


func test_controle_turista_sem_curupira_desliza_ate_o_rio() -> void:
	var lv := fase(_mapa(2, ".T...~"), ["caramelo"])
	var r := resolver(lv, [g("caramelo", 0, 2, DIREITA)])
	eq(_evs(r, "move").size(), 4, "4 moves até (5,2)")
	tem_evento(r, "splash")
	eq(vida(r, 5, 2), 1, "turista hp 1")


# ------------------------------------------------------------------ T8

func test_trator_nao_leva_tonto_so_firm() -> void:
	var lv := fase(_mapa(3, "..R..."), ["curupira", "caramelo"])
	var ps := [g("curupira", 0, 2, DIREITA), g("caramelo", 2, 5, CIMA)]
	var r := resolver(lv, ps)
	eq(kinds(r), ["pegadas", "act", "hit", "firm"], "Poder 1")
	var h := _evs(r, "hit")
	if h.size() == 1:
		eq(h[0]["hp"], 2, "hp 2")
	sem_evento(r, "tonto")
	eq(r["win"], false, "derrota")
	var r2 := resolver(lv, ps, 2)
	eq(kinds(r2), ["pegadas", "act", "hit", "firm"], "Poder 2")
	var h2 := _evs(r2, "hit")
	if h2.size() == 1:
		eq(h2[0]["dmg"], 2, "dmg 2")
		eq(h2[0]["hp"], 1, "hp 1")
	sem_evento(r2, "tonto")
	eq(r2["win"], false, "derrota no Poder 2")


# ------------------------------------------------------------------ T9

func test_invasor_que_comeca_na_pegada_nao_leva_nada() -> void:
	var lv := fase(_mapa(2, "..G..."), ["curupira"])
	var r := resolver(lv, [g("curupira", 0, 2, DIREITA)])
	eq(kinds(r), ["pegadas"], "só pegadas")
	eq(_pegadas_cells(r), _cs([[1, 2], [2, 2], [3, 2]]), "pegada sob o invasor também existe")
	eq(vida(r, 2, 2), 2, "grileiro hp 2")


func test_invasor_que_comeca_na_pegada_sai_dela_sem_evento_de_tonto() -> void:
	var lv := fase(_mapa(2, "..G..."), ["curupira", "caramelo"])
	var r := resolver(lv, [g("curupira", 0, 2, DIREITA), g("caramelo", 2, 5, CIMA)])
	var h := _evs(r, "hit")
	eq(h.size(), 1, "um hit")
	if h.size() == 1:
		eq(h[0]["hp"], 1, "hp 1")
	var m := _evs(r, "move")
	eq(m.size(), 1, "um move")
	if m.size() == 1:
		eq(m[0]["from"], Vector2i(2, 2), "move from")
		eq(m[0]["to"], Vector2i(2, 1), "move to")
	sem_evento(r, "tonto")


# ------------------------------------------------------------------ T10

func test_pegadas_vem_antes_de_qualquer_act_e_curupira_nao_age() -> void:
	var casos: Array = []
	casos.append([_lv_t6(["curupira", "caramelo"]),
		[g("curupira", 0, 2, DIREITA), g("caramelo", 2, 5, CIMA)]])
	casos.append([fase(_mapa(3, "..G...", {1: "....L."}), ["curupira", "caramelo", "saci"]),
		[g("curupira", 0, 2, DIREITA), g("caramelo", 2, 5, CIMA), g("saci", 5, 0)]])
	for c in casos:
		var r := resolver(c[0], c[1])
		var evs: Array = r["events"]
		ok(not evs.is_empty() and evs[0]["kind"] == "pegadas", "events[0] é pegadas")
		var ult_peg := -1
		var prim_act := -1
		for i in evs.size():
			if evs[i]["kind"] == "pegadas":
				ult_peg = i
			if evs[i]["kind"] == "act" and prim_act == -1:
				prim_act = i
			if evs[i]["kind"] == "act":
				ok(evs[i]["guardian"] != "curupira", "curupira nunca emite act")
		ok(prim_act == -1 or ult_peg < prim_act, "último pegadas antes do primeiro act")


# ------------------------------------------------------------------ T11

func test_poder_do_curupira_nao_muda_o_tonto() -> void:
	var lv := _lv_t6(["curupira", "caramelo"])
	var ps := [g("curupira", 0, 2, DIREITA), g("caramelo", 2, 5, CIMA)]
	var base := resolver(lv, ps)
	var r := Rules.resolve(lv, ps, {"caramelo": 1, "curupira": 3})
	eq(kinds(r), kinds(base), "mesmos eventos do Poder 1")
	eq(kinds(r), ["pegadas", "act", "hit", "tonto", "defeat"], "sequência do T6")
	var t := _evs(r, "tonto")
	if t.size() == 1:
		eq(t[0]["dmg"], 1, "tonto dmg 1 com Poder 3")


func test_tonto_direto_no_estado_com_poder_3_causa_1() -> void:
	var lv := _lv_t6(["curupira"])
	var st = Rules.State.new(lv, [g("curupira", 0, 2, DIREITA)], 3)
	st.enemies = Rules.new_enemies(lv)
	Rules._run_phase0(st)
	var e: Dictionary = st.enemies[0]
	st.move(e, Vector2i(0, -1))
	var t: Array = []
	for ev in st.events:
		if ev["kind"] == "tonto":
			t.append(ev)
	eq(t.size(), 1, "um tonto")
	if t.size() == 1:
		eq(t[0]["dmg"], 1, "dmg 1")
		eq(t[0]["hp"], 1, "hp 1")
	eq(e["pos"], Vector2i(2, 3), "fica em (2,3)")


# ------------------------------------------------------------------ T12

func _lv_t12(mao: Array) -> Dictionary:
	return fase(["......", "..#...", ".~G.#.", "..##..", "......", "......"], mao)


func test_solucionador_usa_a_pegada_para_vencer() -> void:
	var lv := _lv_t12(["curupira", "caramelo"])
	var r := Rules.solve(lv, 1)
	eq(r["par"], 2, "par 2")
	eq(r["count"], 2, "2 soluções")
	var bs: Dictionary = r["by_size"]
	eq(bs.get(1, -1), 0, "by_size[1]")
	eq(bs.get(2, -1), 2, "by_size[2]")
	var ex: Array = r["example"]
	eq(ex.size(), 2, "exemplo com 2")
	if ex.size() == 2:
		eq(_sol_str(ex[0]), "curupira(3,0)2", "exemplo curupira")
		eq(_sol_str(ex[1]), "caramelo(0,2)1", "exemplo caramelo")
	var got: Array = []
	for sol in Rules.solutions(lv, 1):
		var lista = sol["placements"] if sol is Dictionary and sol.has("placements") else sol
		var ss: Array = []
		for p in lista:
			ss.append(_sol_str(p))
		ss.sort()
		got.append(",".join(ss))
	got.sort()
	eq(got, ["caramelo(0,2)1,curupira(3,0)2", "caramelo(0,2)1,curupira(3,1)2"], "as duas soluções")


func test_sem_curupira_a_fase_do_solucionador_nao_tem_solucao() -> void:
	var lv := _lv_t12(["caramelo"])
	eq(Rules.solve(lv, 1)["par"], -1, "só o caramelo não vence")


func test_so_um_guardiao_por_linha_e_coluna_com_curupira() -> void:
	var lv := _lv_t12(["curupira", "caramelo"])
	var cur := [g("curupira", 3, 1, BAIXO)]
	eq(Rules.placement_error(lv, cur, "caramelo", Vector2i(3, 4)), "Só um guardião por coluna.", "coluna")
	eq(Rules.placement_error(lv, cur, "caramelo", Vector2i(0, 1)), "Só um guardião por linha.", "linha")


# ------------------------------------------------------------------ T13

func test_curupira_mostra_p_na_ordem_relativa() -> void:
	var mao := ["curupira", "caramelo", "saci"]
	eq(Rules.relative_order(mao, "curupira"), "P", "curupira P")
	eq(Rules.relative_order(mao, "caramelo"), "1", "caramelo 1")
	eq(Rules.relative_order(mao, "saci"), "2", "saci 2")


# ------------------------------------------------------------------ T14

func test_pegada_com_invasor_vivo_em_cima_da_bateu_nao_tonto() -> void:
	var lv := fase(_mapa(2, "..R...", {3: "..G..."}), ["curupira", "caramelo"])
	var r := resolver(lv, [g("curupira", 0, 2, DIREITA), g("caramelo", 2, 5, CIMA)])
	eq(kinds(r), ["pegadas", "act", "hit", "firm", "hit", "bump", "defeat"], "sequência")
	var h := _evs(r, "hit")
	if h.size() == 2:
		eq(h[0]["id"], 0, "trator primeiro (mais distante)")
		eq(h[0]["hp"], 2, "trator hp 2")
		eq(h[1]["id"], 1, "grileiro depois")
		eq(h[1]["hp"], 1, "grileiro hp 1")
	var b := _evs(r, "bump")
	if b.size() == 1:
		eq(b[0]["id"], 1, "bump no grileiro")
		eq(b[0]["hp"], 0, "bump hp 0")
	var d := _evs(r, "defeat")
	if d.size() == 1:
		eq(d[0]["id"], 1, "defeat do grileiro")
	sem_evento(r, "tonto")
	eq(r["win"], false, "trator de pé")


# ------------------------------------------------------------------ T15

func test_curupira_com_caramelo_e_saci_em_combo() -> void:
	var lv := fase(_mapa(3, "..G...", {1: "....L."}), ["curupira", "caramelo", "saci"])
	var r := resolver(lv, [g("curupira", 0, 2, DIREITA), g("caramelo", 2, 5, CIMA), g("saci", 5, 0)])
	eq(kinds(r), ["pegadas", "act", "hit", "tonto", "defeat", "act", "hit", "defeat"], "sequência")
	var a := _evs(r, "act")
	if a.size() == 2:
		eq(a[0]["guardian"], "caramelo", "1o act")
		eq(a[1]["guardian"], "saci", "2o act")
	var h := _evs(r, "hit")
	if h.size() == 2:
		eq(h[0]["id"], 1, "hit no grileiro (id 1)")
		eq(h[1]["id"], 0, "hit no lenhador (id 0)")
	eq(r["win"], true, "vitória")
	eq(r["combo"], 3, "combo 3")


# ------------------------------------------------------------------ T16

func test_pegada_em_trilha_nao_protege_do_boitata() -> void:
	var lv := fase(_mapa(2, "..===="), ["curupira", "boitata"],
		{"enemies": [{"type": "grileiro", "x": 2, "y": 2}]})
	var r := resolver(lv, [g("curupira", 2, 5, CIMA), g("boitata", 5, 3)])
	eq(kinds(r), ["pegadas", "act", "blaze", "hit", "defeat"], "sequência")
	var ps := _evs(r, "pegadas")
	if ps.size() == 1:
		eq(ps[0]["cells"], _cs([[2, 4], [2, 3], [2, 2]]), "pegadas inclusive na trilha (2,2)")
	var a := _evs(r, "act")
	if a.size() == 1:
		eq(a[0]["guardian"], "boitata", "act boitata")
		eq(a[0]["cells"], _cs([[2, 2], [3, 2], [4, 2], [5, 2]]), "F")
	var h := _evs(r, "hit")
	if h.size() == 1:
		eq(h[0]["dmg"], 2, "dmg 2")
		eq(h[0]["hp"], 0, "hp 0")
		eq(h[0]["source"], "boitata", "source")
	eq(r["win"], true, "vitória")


# ------------------------------------------------------------------ T20

func test_dois_curupiras_um_evento_cada_na_ordem_dos_posicionamentos() -> void:
	var lv := fase(_mapa(5, ".....L"), ["curupira", "curupira"])
	var r := resolver(lv, [g("curupira", 0, 2, DIREITA), g("curupira", 2, 5, CIMA)])
	eq(kinds(r), ["pegadas", "pegadas"], "dois pegadas")
	var ps := _evs(r, "pegadas")
	if ps.size() == 2:
		eq(ps[0]["cell"], Vector2i(0, 2), "A primeiro")
		eq(ps[0]["cells"], _cs([[1, 2], [2, 2], [3, 2]]), "cells A")
		eq(ps[1]["cell"], Vector2i(2, 5), "B depois")
		eq(ps[1]["cells"], _cs([[2, 4], [2, 3], [2, 2]]), "cells B (pegada de A não bloqueia)")
