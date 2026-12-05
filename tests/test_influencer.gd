extends "res://tests/base_test.gd"
## Influencer do Mato (RULES 5.2, 3.1, 3.3, 8). Casos do designer (P09).
## Invasores entram sempre por `enemies` (extras) para o `id` ser a ordem da lista.
## O caso 11 (combo com Cobra Grande) não está aqui: os escudos com a Cobra são testados em
## tests/test_cobra.gd (C13).


func _inim(tipo: String, x: int, y: int) -> Dictionary:
	return {"type": tipo, "x": x, "y": y}


func _lv(invasores: Array, mao: Array, linhas: Array = []) -> Dictionary:
	if linhas.is_empty():
		linhas = ["......", "......", "......", "......", "......", "......"]
	return fase(linhas, mao, {"enemies": invasores})


## Sequência compacta dos eventos relevantes, na ordem em que saíram.
func _seq(r: Dictionary) -> Array:
	var out := []
	for ev in r["events"]:
		var k: String = ev["kind"]
		match k:
			"shield", "shield_lost", "shield_block", "defeat", "firm":
				out.append("%s:%d" % [k, ev["id"]])
			"hit", "bump":
				out.append("%s:%d:hp%d" % [k, ev["id"], ev["hp"]])
			"move":
				var a: Vector2i = ev["from"]
				var b: Vector2i = ev["to"]
				out.append("move:%d:%d,%d>%d,%d" % [ev["id"], a.x, a.y, b.x, b.y])
			"act":
				out.append("act")
	return out


func _evs(r: Dictionary, kind: String) -> Array:
	var out := []
	for ev in r["events"]:
		if ev["kind"] == kind:
			out.append(ev)
	return out


## 1 básico: só ortogonal; diagonal e o próprio Influencer não ganham
func test_influencer_da_escudo_so_ao_vizinho_ortogonal() -> void:
	var lv := _lv([_inim("influencer", 2, 2), _inim("grileiro", 2, 1), _inim("lenhador", 3, 3)],
		[ "caramelo" ])
	var r := resolver(lv, [g("caramelo", 0, 5, BAIXO)])
	var sh := _evs(r, "shield")
	eq(sh.size(), 1, "um shield")
	if sh.is_empty():
		return
	eq(sh[0]["id"], 1, "o grileiro (id 1)")
	eq(sh[0]["pos"], Vector2i(2, 1), "pos do protegido")
	eq(kinds(r)[0], "shield", "primeiro evento")


## 2 dois Influencers no mesmo alvo: menor id dá, escudo some com ele, sem cadeia
func test_dois_influencers_no_mesmo_alvo_o_de_menor_id_da_o_escudo() -> void:
	var lv := _lv([_inim("influencer", 1, 2), _inim("influencer", 3, 2), _inim("grileiro", 2, 2)], ["saci"])
	var r := resolver(lv, [g("saci", 0, 1)])
	eq(_seq(r), ["shield:2", "act", "hit:0:hp0", "defeat:0", "shield_lost:2"],
		"um shield só; IN0 cai e o escudo do grileiro some")
	eq(vida(r, 3, 2), 1, "IN1 segue vivo")
	eq(vida(r, 2, 2), 2, "grileiro intacto")
	eq(r["win"], false, "ainda há invasores")


## 3 Influencers colados: um protege o outro (id menor primeiro)
func test_influencers_colados_protegem_um_ao_outro() -> void:
	var lv := _lv([_inim("influencer", 2, 2), _inim("influencer", 3, 2)], ["caramelo"])
	var r := resolver(lv, [g("caramelo", 0, 5, BAIXO)])
	var ss := []
	for ev in _evs(r, "shield"):
		ss.append(ev["id"])
	eq(ss, [1, 0], "shield no 1 (dado pelo 0) depois no 0 (dado pelo 1)")


## 4 shield_lost vem logo depois do defeat, antes do invasor seguinte da linha
func test_defeat_do_influencer_precede_shield_lost_e_o_proximo_da_linha() -> void:
	var lv := _lv([_inim("influencer", 3, 2), _inim("grileiro", 2, 2)], ["caramelo"])
	var r := resolver(lv, [g("caramelo", 0, 2, DIREITA)])
	eq(_seq(r), ["shield:1", "act", "hit:0:hp0", "defeat:0", "shield_lost:1", "hit:1:hp1", "move:1:2,2>3,2"],
		"IN0 cai primeiro (mais longe), escudo some, grileiro leva e anda")


## 5 escudo já gasto não gera shield_lost
func test_escudo_gasto_nao_gera_shield_lost() -> void:
	var lv := _lv([_inim("influencer", 3, 2), _inim("grileiro", 4, 2)], ["caramelo"])
	var r := resolver(lv, [g("caramelo", 0, 2, DIREITA)])
	eq(_seq(r), ["shield:1", "act", "shield_block:1", "move:1:4,2>5,2", "hit:0:hp0", "defeat:0"],
		"o escudo absorve o latido; ao cair, o Influencer não tira nada")
	sem_evento(r, "shield_lost")
	eq(vida(r, 5, 2), 2, "grileiro intacto")


## 6 borda: Bateu mata o Influencer; o escudo do vizinho some e não há cadeia
func test_bateu_mata_influencer_e_o_escudo_que_ele_deu_some_sem_cadeia() -> void:
	var lv := _lv([_inim("influencer", 4, 2), _inim("influencer", 5, 2)], ["caramelo"])
	var r := resolver(lv, [g("caramelo", 0, 2, DIREITA)])
	eq(_seq(r), ["shield:1", "shield:0", "act", "shield_block:1", "bump:1:hp0", "defeat:1",
		"shield_lost:0", "hit:0:hp0", "defeat:0"],
		"IN1 gasta o escudo, cai no Bateu; IN0 perde o dele (sem cadeia) e cai")
	eq(r["win"], true, "ambos derrotados")


## 7 pedra: o escudo absorve o latido, o Bateu da pedra pega
func test_escudo_absorve_o_latido_mas_nao_o_bateu_na_pedra() -> void:
	var lv := _lv([_inim("influencer", 3, 1), _inim("grileiro", 3, 2)], ["caramelo"],
		["......", "......", "....#.", "......", "......", "......"])
	var r := resolver(lv, [g("caramelo", 0, 2, DIREITA)])
	eq(_seq(r), ["shield:1", "act", "shield_block:1", "bump:1:hp1"], "latido absorvido, Bateu tira 1")
	eq(vida(r, 3, 2), 1, "grileiro 2 - 1")


## 8 rio + Garimpeiro: todos os dirty vêm antes dos shield, mesmo com Influencer de id menor
func test_dirty_vem_antes_do_shield_mesmo_com_influencer_de_id_menor() -> void:
	var lv := _lv([_inim("influencer", 3, 3), _inim("garimpeiro", 3, 2)], ["iara"],
		["......", "......", "..~~..", "......", "......", "......"])
	var r := resolver(lv, [g("iara", 2, 2)])
	var ds := _evs(r, "dirty")
	eq(ds.size(), 1, "um dirty")
	eq(kinds(r).slice(0, 2), ["dirty", "shield"], "dirty primeiro, depois o shield")
	if not ds.is_empty():
		eq(ds[0]["id"], 1, "do garimpeiro (id 1)")
		eq(ds[0]["cells"], [Vector2i(2, 2), Vector2i(3, 2)], "casa dele e a vizinha de rio")
	eq(_seq(r), ["shield:1", "act", "shield_block:1"], "a Iara bate no garimpeiro (rio sujo = terra) e o escudo absorve")
	eq(vida(r, 3, 2), 2, "garimpeiro intacto")


## 9 Poder 2: o escudo tira só 1 do dano
func test_poder_2_escudo_absorve_so_um_ponto() -> void:
	var lv := _lv([_inim("influencer", 1, 2), _inim("grileiro", 2, 2)], ["caramelo"])
	var r := resolver(lv, [g("caramelo", 2, 5, CIMA)], 2)
	eq(_seq(r), ["shield:1", "act", "shield_block:1", "hit:1:hp1", "move:1:2,2>2,1"],
		"2 - 1 absorvido = 1 de dano; grileiro 2 - 1")
	var hits := _evs(r, "hit")
	if not hits.is_empty():
		eq(hits[0]["dmg"], 1, "dmg do hit = 1")


## 10 Tratorzão e drone também ganham escudo
func test_tratorzao_e_drone_ganham_escudo() -> void:
	var lv := _lv([_inim("influencer", 2, 2), _inim("trator", 2, 1), _inim("drone", 3, 2)], ["caramelo"])
	var r := resolver(lv, [g("caramelo", 0, 5, BAIXO)])
	var ss := []
	for ev in _evs(r, "shield"):
		ss.append(ev["id"])
	eq(ss, [1, 2], "trator e drone, na ordem da lista")


func test_escudo_do_tratorzao_absorve_o_latido_e_ele_segue_firme() -> void:
	var lv := _lv([_inim("influencer", 2, 2), _inim("trator", 2, 1)], ["caramelo"])
	var r := resolver(lv, [g("caramelo", 2, 5, CIMA)])
	eq(_seq(r), ["shield:1", "act", "shield_block:1", "firm:1", "hit:0:hp0", "defeat:0"],
		"escudo gasto antes do Influencer cair: sem shield_lost")
	eq(vida(r, 2, 1), 3, "trator intacto")


## ---------------------------------------------------------------- P14 (RULES 5.2 v1.8)

## 18 Influencer tem 1 de vida: um golpe de Poder 1 o derruba
func test_influencer_tem_1_de_vida() -> void:
	var lv := _lv([_inim("influencer", 3, 2)], ["saci"])
	eq(Rules.new_enemies(lv)[0]["hp"], 1, "vida inicial 1")
	var r := resolver(lv, [g("saci", 2, 1)])
	eq(_seq(r), ["act", "hit:0:hp0", "defeat:0"], "Saci tira 1 e ele cai")
	eq(r["win"], true, "derrotado")


## 17 quem chega perto dele depois (empurrado) não ganha escudo
func test_escudo_nao_passa_para_quem_chega_perto_depois() -> void:
	var lv := _lv([_inim("influencer", 4, 2), _inim("grileiro", 3, 3)], ["caramelo", "saci"])
	var r := resolver(lv, [g("caramelo", 0, 3, DIREITA), g("saci", 2, 1)])
	eq(_seq(r), ["act", "hit:1:hp1", "move:1:3,3>4,3", "act", "hit:1:hp0", "defeat:1"],
		"empurrado para o lado do Influencer, o Saci o acerta sem escudo")
	sem_evento(r, "shield")
	sem_evento(r, "shield_block")


## Estado com a fase 0 dos invasores já rodada (escudos dados), para chamar move direto.
func _estado_fase0(lv: Dictionary, poder: int = 1) -> ResolveState:
	var st := ResolveState.new(lv, [], poder)
	st.enemies = Rules.new_enemies(lv)
	Rules._run_phase0_enemies(st)
	return st


func _kinds_st(st: ResolveState) -> Array:
	var out := []
	for ev in st.events:
		out.append(ev["kind"])
	return out


## 14 escudo absorve o Bateu (RULES 5.2.4: só alcançável chamando ResolveState.move)
func test_escudo_absorve_bateu_no_movimento_direto() -> void:
	var st := _estado_fase0(_lv([_inim("influencer", 0, 1), _inim("grileiro", 0, 0)], []))
	var e: Dictionary = st.enemies[1]
	st.move(e, Vector2i(-1, 0))
	eq(_kinds_st(st), ["shield", "shield_block"], "escudo absorve o Bateu da borda, sem bump")
	eq(e["hp"], 2, "grileiro intacto")
	eq(e["pos"], Vector2i(0, 0), "não entrou")


## 15 escudo absorve o Queimou: entra e o movimento continua igual (RULES 3.4.5)
func test_escudo_absorve_queimou_no_movimento_direto() -> void:
	var st := _estado_fase0(_lv([_inim("influencer", 1, 1), _inim("grileiro", 1, 0)], []))
	st.fogo[Vector2i(2, 0)] = true
	var e: Dictionary = st.enemies[1]
	st.move(e, Vector2i(1, 0))
	eq(_kinds_st(st), ["shield", "move", "shield_block"], "entra no fogo, escudo absorve, sem burn")
	eq(e["hp"], 2, "grileiro intacto")
	eq(e["pos"], Vector2i(2, 0), "entrou no fogo")


func test_escudo_absorve_o_primeiro_queimou_do_turista_e_o_segundo_pega() -> void:
	var st := _estado_fase0(_lv([_inim("influencer", 0, 1), _inim("turista", 0, 0)], []))
	st.fogo[Vector2i(1, 0)] = true
	st.fogo[Vector2i(2, 0)] = true
	var e: Dictionary = st.enemies[1]
	st.move(e, Vector2i(1, 0))
	var ks := _kinds_st(st)
	eq(ks.slice(0, 5), ["shield", "move", "shield_block", "move", "burn"], "1o fogo absorvido, 2o queima e segue")
	eq(ks.count("burn"), 1, "um Queimou só")
	eq(e["pos"], Vector2i(5, 0), "continuou deslizando até a borda")


func test_escudo_absorve_tonto_no_movimento_direto() -> void:
	var st := _estado_fase0(_lv([_inim("influencer", 1, 1), _inim("grileiro", 1, 0)], []))
	st.pegadas[Vector2i(2, 0)] = true
	var e: Dictionary = st.enemies[1]
	st.move(e, Vector2i(1, 0))
	eq(_kinds_st(st), ["shield", "shield_block"], "escudo absorve o Tonto, sem tonto")
	eq(e["pos"], Vector2i(1, 0), "não entrou na pegada")


## Influencer derrotado por Queimou: escudos dele somem e o movimento dele para (RULES 4.12.6)
func test_influencer_derrotado_por_queimou_tira_escudos_e_para() -> void:
	var st := _estado_fase0(_lv([_inim("influencer", 1, 0), _inim("grileiro", 1, 1)], []))
	st.fogo[Vector2i(2, 0)] = true
	var e: Dictionary = st.enemies[0]
	st.move(e, Vector2i(1, 0))
	eq(_kinds_st(st), ["shield", "move", "burn", "defeat", "shield_lost"], "queima, cai, grileiro perde o escudo")
	eq(e["alive"], false, "derrotado")


func test_escudo_do_drone_absorve_o_saci() -> void:
	var lv := _lv([_inim("influencer", 2, 2), _inim("drone", 3, 2)], ["saci"])
	var r := resolver(lv, [g("saci", 2, 1)])
	eq(_seq(r), ["shield:1", "act", "shield_block:1"], "Saci acerta o drone, o escudo absorve")
	eq(vida(r, 3, 2), 1, "drone intacto")
