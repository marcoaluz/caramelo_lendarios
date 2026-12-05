extends "res://tests/base_test.gd"
## Mula sem Cabeça e fogo (RULES 3.3, 3.4 passo 5, 4.12, 5.2, 8). Casos do P14.
## O mapa só tem terreno; os invasores entram por `enemies` (extras) para o `id` ser a ordem
## da lista. Coordenadas (x, y). Linha da Mula = perto -> longe.


func _cs(pares: Array) -> Array:
	var out := []
	for p in pares:
		out.append(Vector2i(p[0], p[1]))
	return out


func _inim(tipo: String, x: int, y: int) -> Dictionary:
	return {"type": tipo, "x": x, "y": y}


## Fase com as linhas dadas em `terreno` (as outras são Mata).
func _lv(terreno: Dictionary, invasores: Array, mao: Array = ["mula"], periodo: String = "dia") -> Dictionary:
	var linhas := []
	for y in 6:
		linhas.append(terreno.get(y, "......"))
	return fase(linhas, mao, {"enemies": invasores, "period": periodo})


## Resolve conferindo antes que o posicionamento é válido (RULES 2).
func _res(lv: Dictionary, posicoes: Array, poder = 1) -> Dictionary:
	for i in posicoes.size():
		var p: Dictionary = posicoes[i]
		eq(Rules.placement_error(lv, posicoes.slice(0, i), p["type"], p["cell"]), "",
			"posicionamento válido de %s em %s" % [p["type"], str(p["cell"])])
	return Rules.resolve(lv, posicoes, poder)


## Compara a lista completa de eventos com `esperado` (só os campos citados são conferidos).
func _seq(r: Dictionary, esperado: Array, rotulo: String = "") -> void:
	var evs: Array = r["events"]
	eq(evs.size(), esperado.size(), "%s quantidade de eventos (vieram %s)" % [rotulo, str(kinds(r))])
	for i in mini(evs.size(), esperado.size()):
		var ex: Dictionary = esperado[i]
		var ev: Dictionary = evs[i]
		for k in ex:
			eq(ev.get(k), ex[k], "%s evento %d (%s) campo %s" % [rotulo, i, str(ex["kind"]), k])


func _act(x: int, y: int, cells: Array, quem: String = "mula") -> Dictionary:
	return {"kind": "act", "guardian": quem, "cell": Vector2i(x, y), "cells": _cs(cells)}


func _hit(id: int, dmg: int, hp: int, fonte: String = "mula") -> Dictionary:
	return {"kind": "hit", "id": id, "dmg": dmg, "hp": hp, "source": fonte}


func _fogo(cells: Array) -> Dictionary:
	return {"kind": "fire_trail", "cells": _cs(cells)}


func _ev(kind: String, id: int) -> Dictionary:
	return {"kind": kind, "id": id}


func _move(id: int, a: Array, b: Array) -> Dictionary:
	return {"kind": "move", "id": id, "from": Vector2i(a[0], a[1]), "to": Vector2i(b[0], b[1])}


func _evs(r: Dictionary, kind: String) -> Array:
	var out := []
	for ev in r["events"]:
		if ev["kind"] == kind:
			out.append(ev)
	return out


## Nenhum evento cita o invasor `id`.
func _sem_eventos_do(r: Dictionary, id: int, rotulo: String = "") -> void:
	for ev in r["events"]:
		ok(ev.get("id", -1) != id, "%s não esperava evento do invasor %d (veio %s)" % [rotulo, id, str(ev["kind"])])


const LINHA_2 := [[1, 2], [2, 2], [3, 2], [4, 2], [5, 2]]


# ---------------------------------------------------------------- M1: investida

## M1 acerta todos os invasores da linha, do mais perto para o mais longe
func test_mula_acerta_todos_na_linha_de_perto_para_longe() -> void:
	var lv := _lv({}, [_inim("grileiro", 4, 2), _inim("lenhador", 2, 2), _inim("grileiro", 5, 2)])
	var r := _res(lv, [g("mula", 0, 2, DIREITA)])
	_seq(r, [
		_act(0, 2, LINHA_2),
		_hit(1, 1, 0), _ev("defeat", 1),
		_hit(0, 1, 1),
		_hit(2, 1, 1),
		_fogo(LINHA_2),
	])
	eq(vida(r, 4, 2), 1, "grileiro 2 - 1, não se moveu")
	eq(vida(r, 5, 2), 1, "grileiro da borda 2 - 1, sem Bateu")
	eq(r["win"], false, "dois grileiros vivos")


func test_mula_em_poder_2_tira_2_de_cada() -> void:
	var lv := _lv({}, [_inim("grileiro", 3, 2), _inim("trator", 1, 2)])
	var r := _res(lv, [g("mula", 0, 2, DIREITA)], 2)
	_seq(r, [_act(0, 2, LINHA_2), _hit(1, 2, 1), _hit(0, 2, 0), _ev("defeat", 0), _fogo(LINHA_2)])


func test_mula_nao_move_ninguem_turista_nao_desliza_e_tratorzao_sem_firm() -> void:
	var lv := _lv({}, [_inim("turista", 2, 2), _inim("trator", 4, 2)])
	var r := _res(lv, [g("mula", 0, 2, DIREITA)])
	_seq(r, [_act(0, 2, LINHA_2), _hit(0, 1, 1), _hit(1, 1, 2), _fogo(LINHA_2)])
	for k in ["move", "firm", "bump", "tonto", "burn", "splash"]:
		sem_evento(r, k)
	eq(vida(r, 2, 2), 1, "turista ficou na casa")
	eq(vida(r, 4, 2), 2, "trator 3 - 1")


func test_mula_para_cima_e_para_esquerda_tambem_perto_para_longe() -> void:
	var lv := _lv({}, [_inim("lenhador", 2, 0), _inim("lenhador", 2, 3)])
	var r := _res(lv, [g("mula", 2, 5, CIMA), g("mula", 5, 1, ESQUERDA)])
	var col := [[2, 4], [2, 3], [2, 2], [2, 1], [2, 0]]
	var lin := [[4, 1], [3, 1], [2, 1], [1, 1], [0, 1]]
	_seq(r, [
		_act(2, 5, col), _hit(1, 1, 0), _ev("defeat", 1), _hit(0, 1, 0), _ev("defeat", 0), _fogo(col),
		_act(5, 1, lin), _fogo(lin),
	])
	eq(r["win"], true, "os dois caíram")


func test_mula_acerta_invasor_no_rio_sem_splash_nem_dirty() -> void:
	var lv := _lv({2: "..~..."}, [_inim("grileiro", 2, 2), _inim("lenhador", 4, 2)])
	var r := _res(lv, [g("mula", 0, 2, DIREITA)])
	_seq(r, [
		_act(0, 2, LINHA_2),
		_hit(0, 1, 1),
		_hit(1, 1, 0), _ev("defeat", 1),
		_fogo([[1, 2], [3, 2], [4, 2], [5, 2]]),
	])
	sem_evento(r, "splash")
	eq(vida(r, 2, 2), 1, "grileiro continua no rio")


func test_mula_acerta_garimpeiro_no_rio_sem_sujar_de_novo() -> void:
	var lv := _lv({2: "...~.."}, [_inim("garimpeiro", 3, 2)])
	var r := _res(lv, [g("mula", 0, 2, DIREITA)])
	eq(kinds(r), ["dirty", "act", "hit", "fire_trail"], "só o dirty da fase 0")
	eq(vida(r, 3, 2), 1, "garimpeiro 2 - 1")


func test_mula_nao_acerta_drone_e_a_linha_continua() -> void:
	var lv := _lv({}, [_inim("drone", 2, 2), _inim("lenhador", 4, 2)])
	var r := _res(lv, [g("mula", 0, 2, DIREITA)])
	_seq(r, [_act(0, 2, LINHA_2), _hit(1, 1, 0), _ev("defeat", 1), _fogo(LINHA_2)])
	_sem_eventos_do(r, 0, "drone")
	eq(vida(r, 2, 2), 1, "drone intacto")


func test_mula_de_dia_e_de_noite_da_os_mesmos_eventos() -> void:
	var inv := [_inim("grileiro", 3, 2), _inim("lenhador", 1, 2)]
	var dia := _res(_lv({}, inv, ["mula"], "dia"), [g("mula", 0, 2, DIREITA)])
	var noite := _res(_lv({}, inv, ["mula"], "noite"), [g("mula", 0, 2, DIREITA)])
	eq(str(noite["events"]), str(dia["events"]), "período não muda a Mula")
	tem_evento(dia, "fire_trail")


# ---------------------------------------------------------------- M2: onde a linha para

func test_mula_para_antes_da_pedra() -> void:
	var lv := _lv({2: "...#.."}, [_inim("lenhador", 2, 2), _inim("lenhador", 4, 2)])
	var r := _res(lv, [g("mula", 0, 2, DIREITA)])
	_seq(r, [_act(0, 2, [[1, 2], [2, 2]]), _hit(0, 1, 0), _ev("defeat", 0), _fogo([[1, 2], [2, 2]])])
	eq(vida(r, 4, 2), 1, "lenhador depois da pedra intacto")


func test_mula_para_na_borda() -> void:
	var lv := _lv({}, [_inim("lenhador", 5, 2)])
	var r := _res(lv, [g("mula", 3, 2, DIREITA)])
	_seq(r, [_act(3, 2, [[4, 2], [5, 2]]), _hit(0, 1, 0), _ev("defeat", 0), _fogo([[4, 2], [5, 2]])])


func test_mula_virada_para_a_borda_tem_linha_vazia_e_sem_fogo() -> void:
	var lv := _lv({}, [_inim("lenhador", 4, 2)])
	var r := _res(lv, [g("mula", 5, 2, DIREITA)])
	_seq(r, [_act(5, 2, [])])
	sem_evento(r, "fire_trail")
	eq(vida(r, 4, 2), 1, "lenhador atrás da Mula intacto")


## Posicionamento inválido de propósito (mesma linha): RULES 4.12 item 1 diz que a parada em
## guardião só aparece chamando a resolução direto.
func test_mula_para_antes_de_guardiao_na_linha_chamada_direta() -> void:
	var lv := _lv({}, [_inim("lenhador", 2, 2), _inim("lenhador", 4, 2)], ["mula", "caramelo"])
	var r := Rules.resolve(lv, [g("mula", 0, 2, DIREITA), g("caramelo", 3, 2, CIMA)], 1)
	_seq(r, [
		_act(0, 2, [[1, 2], [2, 2]]), _hit(0, 1, 0), _ev("defeat", 0), _fogo([[1, 2], [2, 2]]),
		_act(3, 2, [[3, 1], [3, 0]], "caramelo"),
	])
	eq(vida(r, 4, 2), 1, "lenhador depois do guardião intacto")


# ---------------------------------------------------------------- M3: onde nasce o fogo

func test_fogo_so_em_mata_e_trilha_nunca_no_rio() -> void:
	var lv := _lv({2: ".~=~.."}, [])
	var r := _res(lv, [g("mula", 0, 2, DIREITA)])
	_seq(r, [_act(0, 2, LINHA_2), _fogo([[2, 2], [4, 2], [5, 2]])])


func test_linha_so_de_rio_nao_gera_fire_trail() -> void:
	var lv := _lv({2: "....~~"}, [_inim("lenhador", 0, 0)])
	var r := _res(lv, [g("mula", 3, 2, DIREITA)])
	_seq(r, [_act(3, 2, [[4, 2], [5, 2]])])
	sem_evento(r, "fire_trail")


func test_fogo_inclui_casas_com_invasor_derrotado_e_drone() -> void:
	var lv := _lv({}, [_inim("lenhador", 1, 2), _inim("drone", 3, 2)])
	var r := _res(lv, [g("mula", 0, 2, DIREITA)])
	var fs := _evs(r, "fire_trail")
	eq(fs.size(), 1, "um fire_trail")
	if not fs.is_empty():
		eq(fs[0]["cells"], _cs(LINHA_2), "casa do derrotado e do drone também")


## M10 um fire_trail por Mula, depois dos golpes; casa já em fogo entra de novo
func test_fire_trail_um_por_mula_depois_dos_golpes_e_repete_casa_ja_em_fogo() -> void:
	var lv := _lv({}, [_inim("lenhador", 3, 0)], ["mula", "mula"])
	var r := _res(lv, [g("mula", 0, 2, DIREITA), g("mula", 3, 5, CIMA)])
	var col := [[3, 4], [3, 3], [3, 2], [3, 1], [3, 0]]
	_seq(r, [
		_act(0, 2, LINHA_2), _fogo(LINHA_2),
		_act(3, 5, col), _hit(0, 1, 0), _ev("defeat", 0), _fogo(col),
	])
	eq(r["win"], true, "lenhador caiu")


# ---------------------------------------------------------------- M4-M8: Queimou

## M4 a Mula (1) acende, o Caramelo (2) empurra para o fogo: Queimou 1
func test_caramelo_empurra_invasor_para_o_fogo_e_ele_queima() -> void:
	var lv := _lv({}, [_inim("grileiro", 3, 2)], ["mula", "caramelo"])
	var r := _res(lv, [g("mula", 0, 1, DIREITA), g("caramelo", 3, 5, CIMA)])
	var lin := [[1, 1], [2, 1], [3, 1], [4, 1], [5, 1]]
	_seq(r, [
		_act(0, 1, lin), _fogo(lin),
		_act(3, 5, [[3, 4], [3, 3], [3, 2], [3, 1], [3, 0]], "caramelo"),
		_hit(0, 1, 1, "caramelo"),
		_move(0, [3, 2], [3, 1]),
		{"kind": "burn", "id": 0, "dmg": 1, "hp": 0},
		_ev("defeat", 0),
	])
	eq(r["win"], true, "Queimou derrubou o grileiro")


## M5 Turista desliza por 2 casas de fogo (de duas Mulas): 2 Queimou. O escudo do Influencer
## absorve o latido para ele chegar vivo às duas casas.
func test_turista_desliza_por_duas_casas_de_fogo_e_queima_duas_vezes() -> void:
	var lv := _lv({}, [_inim("turista", 3, 4), _inim("influencer", 4, 4)], ["mula", "mula", "caramelo"])
	var r := _res(lv, [g("mula", 0, 1, DIREITA), g("mula", 1, 2, DIREITA), g("caramelo", 3, 5, CIMA)])
	var l1 := [[1, 1], [2, 1], [3, 1], [4, 1], [5, 1]]
	var l2 := [[2, 2], [3, 2], [4, 2], [5, 2]]
	_seq(r, [
		_ev("shield", 0),
		_act(0, 1, l1), _fogo(l1),
		_act(1, 2, l2), _fogo(l2),
		_act(3, 5, [[3, 4], [3, 3], [3, 2], [3, 1], [3, 0]], "caramelo"),
		_ev("shield_block", 0),
		_move(0, [3, 4], [3, 3]),
		_move(0, [3, 3], [3, 2]),
		{"kind": "burn", "id": 0, "dmg": 1, "hp": 1},
		_move(0, [3, 2], [3, 1]),
		{"kind": "burn", "id": 0, "dmg": 1, "hp": 0},
		_ev("defeat", 0),
	])


func test_turista_queima_e_continua_deslizando() -> void:
	var lv := _lv({}, [_inim("turista", 3, 4), _inim("influencer", 4, 4)], ["mula", "caramelo"])
	var r := _res(lv, [g("mula", 1, 2, DIREITA), g("caramelo", 3, 5, CIMA)])
	var l2 := [[2, 2], [3, 2], [4, 2], [5, 2]]
	_seq(r, [
		_ev("shield", 0),
		_act(1, 2, l2), _fogo(l2),
		_act(3, 5, [[3, 4], [3, 3], [3, 2], [3, 1], [3, 0]], "caramelo"),
		_ev("shield_block", 0),
		_move(0, [3, 4], [3, 3]),
		_move(0, [3, 3], [3, 2]),
		{"kind": "burn", "id": 0, "dmg": 1, "hp": 1},
		_move(0, [3, 2], [3, 1]),
		_move(0, [3, 1], [3, 0]),
		{"kind": "bump", "id": 0, "dmg": 1, "hp": 0},
		_ev("defeat", 0),
	])


## M6 quem está parado no fogo não queima (nem quem a Mula acertou na casa)
func test_invasor_parado_no_fogo_nao_queima() -> void:
	var lv := _lv({}, [_inim("grileiro", 3, 2), _inim("lenhador", 0, 0)], ["mula", "saci"])
	var r := _res(lv, [g("mula", 0, 2, DIREITA), g("saci", 2, 4)])
	sem_evento(r, "burn")
	eq(vida(r, 3, 2), 1, "grileiro 2 - 1 da Mula, parado no fogo")


## M7 Queimou é 1 com a Mula em Poder 3 (escudo segura o latido de Poder 1)
func test_queimou_e_sempre_1_com_mula_em_poder_3() -> void:
	var lv := _lv({}, [_inim("grileiro", 3, 2), _inim("influencer", 4, 2)], ["mula", "caramelo"])
	var r := _res(lv, [g("mula", 0, 1, DIREITA), g("caramelo", 3, 5, CIMA)], {"mula": 3, "caramelo": 1})
	var bs := _evs(r, "burn")
	eq(bs.size(), 1, "um Queimou")
	if not bs.is_empty():
		eq(bs[0]["dmg"], 1, "Queimou = 1")
		eq(bs[0]["hp"], 1, "2 - 1")
	eq(vida(r, 3, 1), 1, "grileiro vivo no fogo")


func test_queimou_e_1_em_poder_3_no_movimento_direto() -> void:
	var st := ResolveState.new(fase(["G.....", "......", "......", "......", "......", "......"], []), [], 3)
	st.enemies = Rules.new_enemies(st.level)
	st.fogo[Vector2i(1, 0)] = true
	st.move(st.enemies[0], Vector2i(1, 0))
	eq(st.enemies[0]["hp"], 1, "2 - 1")


## M8 a Cobra puxa da margem em fogo para o rio: o puxão nunca queima
func test_cobra_puxa_da_margem_em_fogo_para_o_rio_sem_queimar() -> void:
	var lv := _lv({2: "..~~.."}, [_inim("grileiro", 2, 3)], ["mula", "cobra"])
	var r := _res(lv, [g("mula", 0, 3, DIREITA), g("cobra", 3, 2)])
	var lin := [[1, 3], [2, 3], [3, 3], [4, 3], [5, 3]]
	_seq(r, [
		_act(0, 3, lin), _hit(0, 1, 1), _fogo(lin),
		{"kind": "act", "guardian": "cobra"},
		{"kind": "pull", "id": 0, "from": Vector2i(2, 3), "to": Vector2i(2, 2)},
		{"kind": "splash", "id": 0, "pos": Vector2i(2, 2)},
		_hit(0, 1, 0, "cobra"), _ev("defeat", 0),
	])
	sem_evento(r, "burn")


## Rio da linha não pega fogo: empurrado para lá, só splash
func test_empurrado_para_rio_da_linha_nao_queima() -> void:
	var lv := _lv({1: "...~.."}, [_inim("grileiro", 3, 2)], ["mula", "caramelo"])
	var r := _res(lv, [g("mula", 0, 1, DIREITA), g("caramelo", 3, 5, CIMA)])
	tem_evento(r, "fire_trail")
	sem_evento(r, "burn")
	tem_evento(r, "splash")
	eq(vida(r, 3, 1), 1, "grileiro 2 - 1 do latido, no rio")


# ---------------------------------------------------------------- escudo (5.2) na investida

func test_escudo_absorve_o_golpe_da_mula_em_poder_1() -> void:
	var lv := _lv({}, [_inim("grileiro", 2, 2), _inim("influencer", 2, 1)])
	var r := _res(lv, [g("mula", 0, 2, DIREITA)])
	_seq(r, [_ev("shield", 0), _act(0, 2, LINHA_2), _ev("shield_block", 0), _fogo(LINHA_2)])
	eq(vida(r, 2, 2), 2, "grileiro intacto")


func test_escudo_tira_1_do_golpe_da_mula_em_poder_2() -> void:
	var lv := _lv({}, [_inim("grileiro", 2, 2), _inim("influencer", 2, 1)])
	var r := _res(lv, [g("mula", 0, 2, DIREITA)], 2)
	_seq(r, [_ev("shield", 0), _act(0, 2, LINHA_2), _ev("shield_block", 0), _hit(0, 1, 1), _fogo(LINHA_2)])


func test_influencer_derrotado_na_investida_tira_escudo_antes_da_casa_seguinte() -> void:
	var lv := _lv({}, [_inim("influencer", 2, 2), _inim("grileiro", 3, 2)])
	var r := _res(lv, [g("mula", 0, 2, DIREITA)])
	_seq(r, [
		_ev("shield", 1),
		_act(0, 2, LINHA_2),
		_hit(0, 1, 0), _ev("defeat", 0), _ev("shield_lost", 1),
		_hit(1, 1, 1),
		_fogo(LINHA_2),
	])


# ---------------------------------------------------------------- alcance e solucionador

func test_reach_cells_da_mula_e_a_linha_e_encolhe_com_guardiao() -> void:
	var lv := _lv({2: "..~..."}, [], ["mula", "caramelo"])
	var p := g("mula", 0, 2, DIREITA)
	eq(Rules.reach_cells(lv, [p], p), _cs(LINHA_2), "linha inteira, passando pelo rio")
	var outro := g("caramelo", 4, 2, CIMA)
	eq(Rules.reach_cells(lv, [p, outro], p), _cs([[1, 2], [2, 2], [3, 2]]), "para antes do guardião")


func test_mula_age_na_ordem_1_antes_do_caramelo() -> void:
	ok(Rules._order.has("mula"), "Mula age (%s)" % str(Rules._order))
	if Rules._order.has("mula") and Rules._order.has("caramelo"):
		ok(Rules._order.find("mula") < Rules._order.find("caramelo"), "Mula antes do Caramelo")


func test_max_dmg_mula_e_poder_no_terrestre_e_zero_no_drone() -> void:
	ok(Rules._max_dmg.has("mula"), "max_dmg_mula existe")
	if not Rules._max_dmg.has("mula"):
		return
	var fn: Callable = Rules._max_dmg["mula"]
	for pw in [1, 2, 3]:
		for t in ["lenhador", "grileiro", "turista", "trator", "garimpeiro", "influencer"]:
			eq(fn.call(pw, t), pw, "max_dmg_mula(%d, %s)" % [pw, t])
		eq(fn.call(pw, "drone"), 0, "max_dmg_mula(%d, drone)" % pw)


func test_mula_sem_idle_porque_sem_invasor_ainda_deixa_fogo() -> void:
	ok(not Rules._idle.has("mula"), "RULES 4.12 item 12: sem idle_mula")
	ok(Rules._act.has("mula"), "act_mula existe")
