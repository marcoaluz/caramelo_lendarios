extends "res://tests/base_test.gd"
## Mãe-de-Ouro (RULES 4.11, 8: `gold`, `hit.source "mae_de_ouro"`). Casos M1-M11 do P15.
## O mapa só tem terreno; os invasores entram por `enemies` (extras) para o `id` ser a ordem
## da lista. Coordenadas (x, y). Área = quadrado 5x5 sem a casa dela, em ordem de leitura.
## M12 (interface: "+ouro", "Brilha!", mensagem ao posicionar) fica para o playtest.


func _cs(pares: Array) -> Array:
	var out := []
	for p in pares:
		out.append(Vector2i(p[0], p[1]))
	return out


func _inim(tipo: String, x: int, y: int) -> Dictionary:
	return {"type": tipo, "x": x, "y": y}


## Fase com as linhas dadas em `terreno` (as outras são Mata).
func _lv(terreno: Dictionary, invasores: Array, mao: Array = ["mae_de_ouro"], periodo: String = "dia") -> Dictionary:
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
	return Rules.resolve(lv, posicoes, poder)  # o Poder pode ser Dictionary


## Compara a lista completa de eventos com `esperado` (só os campos citados são conferidos).
func _seq(r: Dictionary, esperado: Array, rotulo: String = "") -> void:
	var evs: Array = r["events"]
	eq(evs.size(), esperado.size(), "%s quantidade de eventos (vieram %s)" % [rotulo, str(kinds(r))])
	for i in mini(evs.size(), esperado.size()):
		var ex: Dictionary = esperado[i]
		var ev: Dictionary = evs[i]
		for k in ex:
			eq(ev.get(k), ex[k], "%s evento %d (%s) campo %s" % [rotulo, i, str(ex["kind"]), k])


## Área (RULES 4.11 itens 1 e 10): Chebyshev 1..2, dentro do grid, sem as casas `sem`
## (Pedra), em ordem de leitura.
func _q(x: int, y: int, sem: Array = []) -> Array:
	var out := []
	for yy in range(y - 2, y + 3):
		for xx in range(x - 2, x + 3):
			var c := Vector2i(xx, yy)
			if c == Vector2i(x, y) or not Rules.inside(c):
				continue
			if sem.has([xx, yy]):
				continue
			out.append(c)
	return out


func _act(x: int, y: int, cells: Array) -> Dictionary:
	return {"kind": "act", "guardian": "mae_de_ouro", "cell": Vector2i(x, y), "cells": cells}


func _hit(id: int, dmg: int, hp: int, fonte: String = "mae_de_ouro") -> Dictionary:
	return {"kind": "hit", "id": id, "dmg": dmg, "hp": hp, "source": fonte}


func _ev(kind: String, id: int) -> Dictionary:
	return {"kind": kind, "id": id}


func _gold(id: int, x: int, y: int) -> Dictionary:
	return {"kind": "gold", "id": id, "pos": Vector2i(x, y)}


func _shield(id: int, x: int, y: int) -> Dictionary:
	return {"kind": "shield", "id": id, "pos": Vector2i(x, y)}


## Nenhum evento cita o invasor `id`.
func _sem_eventos_do(r: Dictionary, id: int, rotulo: String = "") -> void:
	for ev in r["events"]:
		ok(ev.get("id", -1) != id, "%s não esperava evento do invasor %d (veio %s)" % [rotulo, id, str(ev["kind"])])


# ---------------------------------------------------------------- M1-M4: área e condição

## M1 finaliza quem está a 2 casas, diagonal conta, e cada derrota dá um gold
func test_mae_de_ouro_finaliza_a_duas_casas_com_diagonal_e_da_ouro() -> void:
	var lv := _lv({}, [_inim("lenhador", 4, 4), _inim("lenhador", 0, 2)])
	var r := _res(lv, [g("mae_de_ouro", 2, 2)])
	var area := _q(2, 2)
	eq(area.size(), 24, "área no meio tem 24 casas")
	_seq(r, [
		_act(2, 2, area),
		_hit(1, 1, 0), _ev("defeat", 1), _gold(1, 0, 2),
		_hit(0, 1, 0), _ev("defeat", 0), _gold(0, 4, 4),
	])
	eq(r["win"], true, "os dois lenhadores caíram")


## M2 vida 2 e 3 em Poder 1: nada, sem evento (Poder int e Dictionary)
func test_mae_de_ouro_nao_acerta_vida_maior_que_o_poder() -> void:
	var lv := _lv({}, [_inim("grileiro", 3, 3), _inim("trator", 0, 0)])
	for poder in [1, {"mae_de_ouro": 1}]:
		var r := _res(lv, [g("mae_de_ouro", 2, 2)], poder)
		_seq(r, [_act(2, 2, _q(2, 2))], "Poder %s" % str(poder))
		eq(r["win"], false, "ninguém caiu, Poder %s" % str(poder))
		eq(vida(r, 3, 3), 2, "grileiro intacto")
		eq(vida(r, 0, 0), 3, "trator intacto")


## M3 Poder 2: finaliza o grileiro (vida 2), o trator (vida 3) fica sem evento nem firm
func test_mae_de_ouro_em_poder_2_finaliza_vida_2_e_ignora_trator() -> void:
	var lv := _lv({}, [_inim("grileiro", 3, 3), _inim("trator", 0, 0)])
	var r := _res(lv, [g("mae_de_ouro", 2, 2)], 2)
	_seq(r, [_act(2, 2, _q(2, 2)), _hit(0, 2, 0), _ev("defeat", 0), _gold(0, 3, 3)])
	_sem_eventos_do(r, 1, "trator")
	sem_evento(r, "firm")
	eq(r["win"], false, "trator vivo")
	eq(vida(r, 0, 0), 3, "trator intacto")


## M3b Poder 3: finaliza o trator também, em ordem de leitura
func test_mae_de_ouro_em_poder_3_finaliza_o_trator() -> void:
	var lv := _lv({}, [_inim("grileiro", 3, 3), _inim("trator", 0, 0)])
	var r := _res(lv, [g("mae_de_ouro", 2, 2)], 3)
	_seq(r, [
		_act(2, 2, _q(2, 2)),
		_hit(1, 3, 0), _ev("defeat", 1), _gold(1, 0, 0),
		_hit(0, 3, 0), _ev("defeat", 0), _gold(0, 3, 3),
	])
	sem_evento(r, "firm")
	eq(r["win"], true, "os dois caíram")


## M4 no canto a área tem 8 casas; a 3 casas (Chebyshev) não acerta
func test_mae_de_ouro_no_canto_tem_8_casas_e_nao_acerta_a_3_casas() -> void:
	var lv := _lv({}, [_inim("lenhador", 2, 2), _inim("lenhador", 3, 0), _inim("lenhador", 3, 3), _inim("lenhador", 0, 3)])
	var r := _res(lv, [g("mae_de_ouro", 0, 0)])
	var area := _cs([[1, 0], [2, 0], [0, 1], [1, 1], [2, 1], [0, 2], [1, 2], [2, 2]])
	eq(_q(0, 0), area, "helper da área no canto")
	_seq(r, [_act(0, 0, area), _hit(0, 1, 0), _ev("defeat", 0), _gold(0, 2, 2)])
	for id in [1, 2, 3]:
		_sem_eventos_do(r, id, "a 3 casas")
	eq(vida(r, 3, 0), 1, "lenhador (3,0) intacto")
	eq(vida(r, 3, 3), 1, "lenhador (3,3) intacto")
	eq(vida(r, 0, 3), 1, "lenhador (0,3) intacto")
	eq(r["win"], false, "três vivos")


# ---------------------------------------------------------------- M5: drone

## M5 drone com vida 1 na área: nada, nem em Poder 3
func test_mae_de_ouro_nao_acerta_drone() -> void:
	var lv := _lv({}, [_inim("drone", 3, 3), _inim("lenhador", 4, 0)])
	for pw in [1, 3]:
		var r := _res(lv, [g("mae_de_ouro", 2, 2)], pw)
		_seq(r, [_act(2, 2, _q(2, 2)), _hit(1, pw, 0), _ev("defeat", 1), _gold(1, 4, 0)], "Poder %d" % pw)
		_sem_eventos_do(r, 0, "drone, Poder %d" % pw)
		eq(vida(r, 3, 3), 1, "drone intacto, Poder %d" % pw)
		eq(r["win"], false, "drone vivo, Poder %d" % pw)


# ---------------------------------------------------------------- M6-M7: escudo e Influencer

## M6 a condição olha a vida, não o escudo; em Poder 1 o escudo segura e não há gold
func test_mae_de_ouro_em_poder_1_escudo_segura_e_sem_ouro() -> void:
	var lv := _lv({}, [_inim("lenhador", 3, 2), _inim("influencer", 4, 2), _inim("grileiro", 2, 3), _inim("influencer", 2, 4)])
	var r := _res(lv, [g("mae_de_ouro", 1, 1)])
	var area := _q(1, 1)
	eq(area.size(), 15, "área de (1,1) tem 15 casas")
	_seq(r, [_shield(0, 3, 2), _shield(2, 2, 3), _act(1, 1, area), _ev("shield_block", 0)])
	sem_evento(r, "hit")
	sem_evento(r, "defeat")
	sem_evento(r, "gold")
	eq(vida(r, 3, 2), 1, "lenhador vivo com 1")
	eq(vida(r, 2, 3), 2, "grileiro (vida 2 > Poder 1) intacto")
	eq(r["win"], false, "ninguém caiu")


## M6b Poder 2: escudo tira 1; lenhador cai (gold), grileiro fica com 1 (sem gold)
func test_mae_de_ouro_em_poder_2_escudo_tira_1_e_so_derrota_da_ouro() -> void:
	var lv := _lv({}, [_inim("lenhador", 3, 2), _inim("influencer", 4, 2), _inim("grileiro", 2, 3), _inim("influencer", 2, 4)])
	var r := _res(lv, [g("mae_de_ouro", 1, 1)], 2)
	_seq(r, [
		_shield(0, 3, 2), _shield(2, 2, 3),
		_act(1, 1, _q(1, 1)),
		_ev("shield_block", 0), _hit(0, 1, 0), _ev("defeat", 0), _gold(0, 3, 2),
		_ev("shield_block", 2), _hit(2, 1, 1),
	])
	eq(vida(r, 2, 3), 1, "grileiro 2 - 1")
	eq(r["win"], false, "grileiro e influencers vivos")


## M7 um gold por derrota; Influencer derrotado por ela tira os escudos antes das casas
## seguintes (shield_lost antes do gold dele)
func test_mae_de_ouro_derrota_influencer_e_escudos_somem_antes_da_proxima_casa() -> void:
	var lv := _lv({}, [_inim("influencer", 1, 1), _inim("lenhador", 1, 2), _inim("grileiro", 0, 1), _inim("lenhador", 4, 4)])
	var r := _res(lv, [g("mae_de_ouro", 2, 2)])
	_seq(r, [
		_shield(1, 1, 2), _shield(2, 0, 1),
		_act(2, 2, _q(2, 2)),
		_hit(0, 1, 0), _ev("defeat", 0), _ev("shield_lost", 1), _ev("shield_lost", 2), _gold(0, 1, 1),
		_hit(1, 1, 0), _ev("defeat", 1), _gold(1, 1, 2),
		_hit(3, 1, 0), _ev("defeat", 3), _gold(3, 4, 4),
	])
	tem_evento(r, "gold", 3)
	eq(kinds(r).count("gold"), 3, "exatamente 3 gold")
	eq(vida(r, 0, 1), 2, "grileiro intacto")
	eq(r["win"], false, "grileiro vivo")


# ---------------------------------------------------------------- M8-M9: ordem 11 e combos

const M8_INV := [{"type": "grileiro", "x": 2, "y": 2}, {"type": "grileiro", "x": 0, "y": 2}]


## M8 age depois do Lobisomem e finaliza quem ele feriu
func test_mae_de_ouro_finaliza_quem_o_lobisomem_feriu() -> void:
	var lv := _lv({}, M8_INV, ["mae_de_ouro", "lobisomem"])
	var r := _res(lv, [g("mae_de_ouro", 2, 4), g("lobisomem", 1, 1)])
	var area := _q(2, 4)
	eq(area.size(), 19, "área de (2,4) tem 19 casas")
	_seq(r, [
		{"kind": "act", "guardian": "lobisomem", "cell": Vector2i(1, 1),
			"cells": _cs([[0, 0], [1, 0], [2, 0], [0, 1], [2, 1], [0, 2], [1, 2], [2, 2]])},
		_hit(1, 1, 1, "lobisomem"), _hit(0, 1, 1, "lobisomem"),
		_act(2, 4, area),
		_hit(1, 1, 0), _ev("defeat", 1), _gold(1, 0, 2),
		_hit(0, 1, 0), _ev("defeat", 0), _gold(0, 2, 2),
	])
	eq(r["win"], true, "os dois caíram")


func test_mae_de_ouro_sozinha_nao_derruba_grileiros_inteiros() -> void:
	var lv := _lv({}, M8_INV)
	var r := _res(lv, [g("mae_de_ouro", 2, 4)])
	_seq(r, [_act(2, 4, _q(2, 4))])
	eq(r["win"], false, "grileiros com vida 2 > Poder 1")


## M9 derrotas de outro guardião na mesma resolução não dão ouro
func test_derrota_do_lobisomem_nao_da_ouro() -> void:
	var lv := _lv({}, M8_INV, ["mae_de_ouro", "lobisomem"], "noite")
	var r := _res(lv, [g("mae_de_ouro", 2, 4), g("lobisomem", 1, 1)])
	_seq(r, [
		{"kind": "act", "guardian": "lobisomem", "cell": Vector2i(1, 1)},
		_hit(1, 3, 0, "lobisomem"), _ev("defeat", 1),
		_hit(0, 3, 0, "lobisomem"), _ev("defeat", 0),
		_act(2, 4, _q(2, 4)),
	])
	sem_evento(r, "gold")
	eq(r["win"], true, "o Lobisomem derrubou os dois")


# ---------------------------------------------------------------- M10-M11: terreno

## M10 Pedra, Rio, Trilha e guardião não bloqueiam; Pedra sai do alcance; invasor na água
## leva sem splash/drown/dirty
func test_mae_de_ouro_atravessa_pedra_e_acerta_na_trilha_e_no_rio() -> void:
	var lv := _lv({0: "..=...", 2: "...#~."}, [_inim("lenhador", 4, 2), _inim("lenhador", 2, 0)], ["mae_de_ouro", "curupira"])
	var r := _res(lv, [g("curupira", 0, 4, ESQUERDA), g("mae_de_ouro", 2, 2)])
	var area := _q(2, 2, [[3, 2]])
	eq(area.size(), 23, "área sem a Pedra tem 23 casas")
	ok(area.has(Vector2i(0, 4)), "casa do Curupira entra no alcance")
	_seq(r, [
		{"kind": "pegadas", "cell": Vector2i(0, 4), "cells": []},
		_act(2, 2, area),
		_hit(1, 1, 0), _ev("defeat", 1), _gold(1, 2, 0),
		_hit(0, 1, 0), _ev("defeat", 0), _gold(0, 4, 2),
	])
	for k in ["splash", "drown", "dirty"]:
		sem_evento(r, k)
	eq(r["win"], true, "os dois caíram")


## M11 Poder 3: garimpeiro no rio e trator; sem firm, sem sujar de novo
func test_mae_de_ouro_em_poder_3_acerta_garimpeiro_no_rio_e_trator() -> void:
	var lv := _lv({1: "....~."}, [_inim("garimpeiro", 4, 1), _inim("trator", 0, 0)])
	var r := _res(lv, [g("mae_de_ouro", 2, 2)], 3)
	_seq(r, [
		{"kind": "dirty", "id": 0, "pos": Vector2i(4, 1), "cells": [Vector2i(4, 1)]},
		_act(2, 2, _q(2, 2)),
		_hit(1, 3, 0), _ev("defeat", 1), _gold(1, 0, 0),
		_hit(0, 3, 0), _ev("defeat", 0), _gold(0, 4, 1),
	])
	sem_evento(r, "firm")
	eq(r["win"], true, "os dois caíram")


## M11b Poder por id {"mae_de_ouro": 2}: só o garimpeiro cai
func test_mae_de_ouro_com_poder_por_id_2_so_finaliza_vida_2() -> void:
	var lv := _lv({1: "....~."}, [_inim("garimpeiro", 4, 1), _inim("trator", 0, 0)])
	var r := _res(lv, [g("mae_de_ouro", 2, 2)], {"mae_de_ouro": 2})
	_seq(r, [
		{"kind": "dirty", "id": 0},
		_act(2, 2, _q(2, 2)),
		_hit(0, 2, 0), _ev("defeat", 0), _gold(0, 4, 1),
	])
	_sem_eventos_do(r, 1, "trator")
	eq(r["win"], false, "trator vivo")


# ---------------------------------------------------------------- alcance e solucionador

func test_reach_cells_da_mae_de_ouro_e_a_area_sem_pedra_e_nao_le_guardioes() -> void:
	var lv := _lv({2: "...#~."}, [_inim("lenhador", 4, 2)], ["mae_de_ouro", "caramelo"])
	var p := g("mae_de_ouro", 2, 2)
	var area := _q(2, 2, [[3, 2]])
	eq(Rules.reach_cells(lv, [p], p), area, "área sem a Pedra, rio incluído")
	var outro := g("caramelo", 1, 1, CIMA)
	eq(Rules.reach_cells(lv, [p, outro], p), area, "guardião na área não muda o alcance")


func test_mae_de_ouro_age_por_ultimo() -> void:
	ok(Rules._order.has("mae_de_ouro"), "Mãe-de-Ouro age (%s)" % str(Rules._order))
	if Rules._order.has("mae_de_ouro"):
		eq(Rules._order.back(), "mae_de_ouro", "ordem 11 é a última (%s)" % str(Rules._order))


func test_max_dmg_mae_de_ouro_e_poder_no_terrestre_e_zero_no_drone() -> void:
	ok(Rules._max_dmg.has("mae_de_ouro"), "max_dmg_mae_de_ouro existe")
	if not Rules._max_dmg.has("mae_de_ouro"):
		return
	var fn: Callable = Rules._max_dmg["mae_de_ouro"]
	for pw in [1, 2, 3]:
		for t in ["lenhador", "grileiro", "turista", "trator", "garimpeiro", "influencer"]:
			eq(fn.call(pw, t), pw, "max_dmg_mae_de_ouro(%d, %s)" % [pw, t])
		eq(fn.call(pw, "drone"), 0, "max_dmg_mae_de_ouro(%d, drone)" % pw)


func test_mae_de_ouro_sem_idle_never_clears_nem_act_class() -> void:
	ok(Rules._act.has("mae_de_ouro"), "act_mae_de_ouro existe")
	ok(not Rules._idle.has("mae_de_ouro"), "RULES 4.11 item 11: sem idle (não é direcional)")
	ok(not Rules._never_clears.has("mae_de_ouro"), "RULES 4.11 item 11: sem never_clears (pode derrubar o último)")
	ok(not Rules._act_class.has("mae_de_ouro"), "RULES 4.11 item 11: sem act_class (depende da casa)")


# ---------------------------------------------------------------- RULES 4.11 itens 3 e 8 (revisão P15)

## Eventos a partir do `act` da Mãe-de-Ouro em `cell` (inclusive).
func _da_mae(r: Dictionary, cell: Vector2i) -> Dictionary:
	var evs: Array = r["events"]
	for i in evs.size():
		var ev: Dictionary = evs[i]
		if ev["kind"] == "act" and ev.get("guardian", "") == "mae_de_ouro" and ev.get("cell") == cell:
			return {"events": evs.slice(i)}
	return {"events": []}


## Item 8: duas Mães agem na ordem dos posicionamentos; a 2a vê o que a 1a deixou (escudo gasto,
## vida 1). Grileiro (2,2) com escudo do Influencer (2,3), Poder 2. A 1a Mãe (1,0) não alcança o
## Influencer (3 casas): shield_block + hit 1 no Grileiro. A 2a (0,1) alcança os dois: hit 2 +
## defeat + gold no Grileiro (sem escudo, vida 1), depois o Influencer.
func test_duas_maes_de_ouro_a_segunda_ve_o_que_a_primeira_deixou() -> void:
	var lv := _lv({}, [_inim("grileiro", 2, 2), _inim("influencer", 2, 3)], ["mae_de_ouro", "mae_de_ouro"])
	var r := _res(lv, [g("mae_de_ouro", 1, 0), g("mae_de_ouro", 0, 1)], 2)
	_seq(r, [
		_shield(0, 2, 2),
		_act(1, 0, _q(1, 0)),
		_ev("shield_block", 0), _hit(0, 1, 1),
		_act(0, 1, _q(0, 1)),
		_hit(0, 2, 0), _ev("defeat", 0), _gold(0, 2, 2),
		_hit(1, 2, 0), _ev("defeat", 1), _gold(1, 2, 3),
	])
	eq(r["win"], true, "os dois caíram")


## Item 8, a mesma fase com as Mães na ordem inversa: a 1a (0,1) derruba o Influencer, mas o
## Grileiro vem antes na leitura e só perde o escudo (shield_block + hit 1); a 2a (1,0) finaliza.
func test_duas_maes_de_ouro_na_ordem_inversa() -> void:
	var lv := _lv({}, [_inim("grileiro", 2, 2), _inim("influencer", 2, 3)], ["mae_de_ouro", "mae_de_ouro"])
	var r := _res(lv, [g("mae_de_ouro", 0, 1), g("mae_de_ouro", 1, 0)], 2)
	_seq(r, [
		_shield(0, 2, 2),
		_act(0, 1, _q(0, 1)),
		_ev("shield_block", 0), _hit(0, 1, 1),
		_hit(1, 2, 0), _ev("defeat", 1), _gold(1, 2, 3),
		_act(1, 0, _q(1, 0)),
		_hit(0, 2, 0), _ev("defeat", 0), _gold(0, 2, 2),
	])
	eq(r["win"], true, "os dois caíram")


## Item 8: duas Mães em Poder 1 contra Grileiro inteiro: a 2a também não acerta (vida 2 > 1),
## nada de somar as duas.
func test_duas_maes_de_ouro_em_poder_1_nao_somam_contra_vida_2() -> void:
	var lv := _lv({}, [_inim("grileiro", 2, 2)], ["mae_de_ouro", "mae_de_ouro"])
	var r := _res(lv, [g("mae_de_ouro", 1, 0), g("mae_de_ouro", 0, 1)])
	_seq(r, [_act(1, 0, _q(1, 0)), _act(0, 1, _q(0, 1))])
	eq(vida(r, 2, 2), 2, "grileiro intacto")


## Item 8: invasor empurrado pelo latido (ordem 2) conta na casa nova. Grileiro em (3,1), a 3
## casas da Mãe (0,0): latido tira 1 e empurra para (2,1), dentro da Área; ela finaliza lá.
func test_mae_de_ouro_acerta_na_casa_nova_quem_o_caramelo_empurrou() -> void:
	var lv := _lv({}, [_inim("grileiro", 3, 1)], ["mae_de_ouro", "caramelo"])
	var r := _res(lv, [g("mae_de_ouro", 0, 0), g("caramelo", 5, 1, ESQUERDA)])
	tem_evento(r, "move")
	_seq(_da_mae(r, Vector2i(0, 0)), [
		_act(0, 0, _q(0, 0)),
		_hit(0, 1, 0), _ev("defeat", 0), _gold(0, 2, 1),
	], "depois do latido")
	eq(r["win"], true, "grileiro caiu")


## Item 8: o latido empurra para FORA da Área: a Mãe não acerta na casa antiga.
func test_mae_de_ouro_nao_acerta_quem_o_caramelo_empurrou_para_fora() -> void:
	var lv := _lv({}, [_inim("grileiro", 2, 1)], ["mae_de_ouro", "caramelo"])
	var r := _res(lv, [g("mae_de_ouro", 0, 0), g("caramelo", 1, 1, DIREITA)])
	_seq(_da_mae(r, Vector2i(0, 0)), [_act(0, 0, _q(0, 0))], "depois do latido")
	eq(vida(r, 3, 1), 1, "grileiro ferido em (3,1), fora da Área")
	sem_evento(r, "gold")


## Item 8: invasor puxado pela Cobra (ordem 3) conta na casa nova. Grileiro na margem (3,2), a 3
## casas da Mãe (0,0): puxado para o rio (2,2), apertado (vida 1) e finalizado lá.
func test_mae_de_ouro_acerta_na_casa_nova_quem_a_cobra_puxou() -> void:
	var lv := _lv({2: "..~...", 3: "..~..."}, [_inim("grileiro", 3, 2)], ["mae_de_ouro", "cobra"])
	var r := _res(lv, [g("mae_de_ouro", 0, 0), g("cobra", 2, 3)])
	tem_evento(r, "pull")
	_seq(_da_mae(r, Vector2i(0, 0)), [
		_act(0, 0, _q(0, 0)),
		_hit(0, 1, 0), _ev("defeat", 0), _gold(0, 2, 2),
	], "depois do puxão")
	eq(r["win"], true, "grileiro caiu")


## Item 3: Turista acertado por ela não desliza (escudo segura 1, sobra vida 1, fica na casa).
func test_turista_acertado_pela_mae_de_ouro_nao_desliza() -> void:
	# Influencer (4,2) protege o Turista (3,2) e fica a 3 casas da Mãe (1,2).
	var lv := _lv({}, [_inim("turista", 3, 2), _inim("influencer", 4, 2)])
	var r := _res(lv, [g("mae_de_ouro", 1, 2)], 2)
	_seq(r, [
		_shield(0, 3, 2),
		_act(1, 2, _q(1, 2)),
		_ev("shield_block", 0), _hit(0, 1, 1),
	])
	sem_evento(r, "move")
	sem_evento(r, "bump")
	eq(vida(r, 3, 2), 1, "turista ficou em (3,2) com 1")


## Item 3: Turista derrotado por ela cai na casa dele, sem deslizar antes.
func test_turista_derrotado_pela_mae_de_ouro_cai_na_casa_dele() -> void:
	var lv := _lv({}, [_inim("turista", 3, 2)])
	var r := _res(lv, [g("mae_de_ouro", 1, 2)], 2)
	_seq(r, [_act(1, 2, _q(1, 2)), _hit(0, 2, 0), _ev("defeat", 0), _gold(0, 3, 2)])
	sem_evento(r, "move")
