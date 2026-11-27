extends "res://tests/base_test.gd"
## Boto (RULES 4.7). Casos B1-B10 do P10.
## Letras no mapa ficam sobre Mata; invasor em rio/trilha entra por `enemies` (extras).
## Ids de invasor: ordem de leitura do mapa e depois os extras.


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


## Compara a lista de eventos (filtrada por `filtro`, se houver) com `esperado`:
## cada item é um Dictionary com `kind` e os campos que importam (os demais são ignorados).
func _seq(r: Dictionary, esperado: Array, filtro: Array = []) -> void:
	var evs: Array = []
	for ev in r["events"]:
		if filtro.is_empty() or filtro.has(ev["kind"]):
			evs.append(ev)
	var vistos := []
	for ev in evs:
		vistos.append(ev["kind"])
	eq(evs.size(), esperado.size(), "quantidade de eventos (vieram %s)" % str(vistos))
	for i in mini(evs.size(), esperado.size()):
		var ex: Dictionary = esperado[i]
		var ev: Dictionary = evs[i]
		for k in ex:
			eq(ev.get(k), ex[k], "evento %d (%s) campo %s" % [i, str(ex["kind"]), k])


func _linhas(sobrescritas: Dictionary) -> Array:
	var out := []
	for y in 6:
		out.append(sobrescritas.get(y, "......"))
	return out


## B1 alvo = mais próximo (distância <= 3); golpe no vizinho
func test_boto_encanta_o_mais_proximo_e_ele_fere_o_vizinho() -> void:
	var lv := fase(_linhas({2: "..GL..", 3: "...G.."}), ["boto"])
	var r := resolver(lv, [g("boto", 5, 4)])
	_seq(r, [
		{"kind": "act"},
		{"kind": "charm", "id": 2, "pos": Vector2i(3, 3), "cells": _cs([[3, 2], [2, 3], [4, 3], [3, 4]])},
		{"kind": "hit", "id": 1, "dmg": 1, "hp": 0, "source": "boto"},
		{"kind": "defeat", "id": 1},
	])
	eq(vida(r, 3, 3), 2, "alvo não leva dano")
	eq(vida(r, 2, 2), 2, "grileiro fora do golpe intacto")
	eq(r["win"], false, "ainda há grileiros")


## B2 empate: ordem de leitura
func test_boto_empate_de_distancia_vai_pela_ordem_de_leitura() -> void:
	var lv := fase(["....L.", "....G.", "......", "G.....", "L.....", "......"], ["boto"])
	var r := resolver(lv, [g("boto", 2, 2)])
	_seq(r, [
		{"kind": "act"},
		{"kind": "charm", "id": 1, "pos": Vector2i(4, 1)},
		{"kind": "hit", "id": 0, "source": "boto"},
		{"kind": "defeat", "id": 0},
	])
	eq(vida(r, 0, 4), 1, "o lenhador do outro lado não foi tocado")
	eq(vida(r, 0, 3), 2, "o outro grileiro empatado não foi o alvo")


## B3 ninguém a <= 3: só act; act.cells = alcance 1..4
func test_boto_sem_alvo_so_emite_act_com_alcance_1_a_4() -> void:
	var lv := fase(_linhas({2: "..GL.."}), ["boto"])
	var r := resolver(lv, [g("boto", 0, 0)])
	eq(kinds(r), ["act"], "só o act")
	var acts := _evs(r, "act")
	if acts.is_empty():
		return
	var cells: Array = acts[0]["cells"]
	eq(cells.size(), 14, "casas a distância 1 a 4 do canto")
	if not cells.is_empty():
		eq(cells[0], Vector2i(1, 0), "ordem de leitura")


## B3b sempre o mais próximo, mesmo sem vizinhos
func test_boto_encanta_o_mais_proximo_mesmo_sem_vizinhos() -> void:
	var lv := fase(["......", "......", "L.....", "......", "...GL.", "......"], ["boto"])
	var r := resolver(lv, [g("boto", 0, 4)])
	_seq(r, [
		{"kind": "act"},
		{"kind": "charm", "id": 0, "pos": Vector2i(0, 2), "cells": _cs([[0, 1], [1, 2], [0, 3]])},
	])
	sem_evento(r, "hit")
	eq(vida(r, 0, 2), 1, "alvo intacto")
	eq(vida(r, 4, 4), 1, "outro lenhador intacto")


## B4 olha as 4 vizinhas em ordem cima, esquerda, direita, baixo
func test_boto_encantado_golpeia_tres_vizinhos_em_ordem_de_leitura() -> void:
	var lv := fase(["......", "..L...", ".LGL..", "......", "......", "......"], ["boto"])
	var r := resolver(lv, [g("boto", 2, 3)])
	_seq(r, [
		{"kind": "act"},
		{"kind": "charm", "id": 2, "cells": _cs([[2, 1], [1, 2], [3, 2], [2, 3]])},
		{"kind": "hit", "id": 0, "source": "boto"},
		{"kind": "defeat", "id": 0},
		{"kind": "hit", "id": 1, "source": "boto"},
		{"kind": "defeat", "id": 1},
		{"kind": "hit", "id": 3, "source": "boto"},
		{"kind": "defeat", "id": 3},
	])
	eq(vida(r, 2, 2), 2, "alvo intacto")


## B5 Influencer derrotado pelo encantado: escudos somem na hora
func test_boto_derruba_influencer_e_o_escudo_do_alvo_some() -> void:
	var lv := fase(["......", "......", "..IL..", "......", "......", "......"], ["boto"])
	var r := resolver(lv, [g("boto", 4, 3)])
	_seq(r, [
		{"kind": "shield", "id": 1},
		{"kind": "act"},
		{"kind": "charm", "id": 1},
		{"kind": "hit", "id": 0, "dmg": 1, "hp": 0, "source": "boto"},
		{"kind": "defeat", "id": 0},
		{"kind": "shield_lost", "id": 1},
	])
	eq(vida(r, 3, 2), 1, "alvo vivo e sem dano")


## B6 drone nunca é alvo nem é acertado
func test_boto_nao_encanta_nem_acerta_drone() -> void:
	var lv := fase([".V....", ".GL...", "......", "......", "......", "......"], ["boto"])
	var r := resolver(lv, [g("boto", 0, 0)])
	_seq(r, [
		{"kind": "act"},
		{"kind": "charm", "id": 1},
		{"kind": "hit", "id": 2},
		{"kind": "defeat", "id": 2},
	])
	for ev in r["events"]:
		ok(ev.get("id", -1) != 0, "nenhum evento com o drone (%s)" % str(ev["kind"]))
	eq(vida(r, 1, 0), 1, "drone intacto")


## B7 a casa do momento: o Caramelo (ordem 2) empurra antes do Boto (ordem 4)
func test_boto_usa_a_casa_do_invasor_depois_do_empurrao_do_caramelo() -> void:
	var lv := fase(["......", "......", "......", ".G....", "L.....", "......"], ["caramelo", "boto"])
	var r := resolver(lv, [g("caramelo", 1, 0, BAIXO), g("boto", 3, 5)])
	_seq(r, [
		{"kind": "act"},
		{"kind": "hit", "id": 0, "dmg": 1, "hp": 1, "source": "caramelo"},
		{"kind": "move", "id": 0, "from": Vector2i(1, 3), "to": Vector2i(1, 4)},
		{"kind": "act"},
		{"kind": "charm", "id": 0, "pos": Vector2i(1, 4)},
		{"kind": "hit", "id": 1, "dmg": 1, "hp": 0, "source": "boto"},
		{"kind": "defeat", "id": 1},
	])
	# controle: só o Boto, o grileiro ainda está a distância 4
	var c := resolver(lv, [g("boto", 3, 5)])
	eq(kinds(c), ["act"], "sem o empurrão não há alvo")


## B8 Poder 2 dobra o golpe
func test_boto_poder_2_dobra_o_dano_do_golpe() -> void:
	var lv := fase(_linhas({2: "..LG.."}), ["boto"])
	var r2 := resolver(lv, [g("boto", 0, 2)], 2)
	_seq(r2, [
		{"kind": "act"},
		{"kind": "charm", "id": 0},
		{"kind": "hit", "id": 1, "dmg": 2, "hp": 0, "source": "boto"},
		{"kind": "defeat", "id": 1},
	])
	eq(vida(r2, 2, 2), 1, "alvo sem dano em Poder 2")
	var r1 := resolver(lv, [g("boto", 0, 2)], 1)
	_seq(r1, [
		{"kind": "act"},
		{"kind": "charm", "id": 0},
		{"kind": "hit", "id": 1, "dmg": 1, "hp": 1, "source": "boto"},
	])
	eq(vida(r1, 2, 2), 1, "alvo sem dano em Poder 1")


## B9 pedra não bloqueia, alvo no rio, combo com a Iara
func test_boto_ignora_pedra_alvo_no_rio_e_combina_com_a_iara() -> void:
	var lv := fase(["..~...", ".#~...", "..~...", "......", "......", "......"], ["boto", "iara"],
		{"enemies": [_inim("lenhador", 2, 0), _inim("grileiro", 2, 1)]})
	var r := resolver(lv, [g("boto", 0, 1), g("iara", 2, 2)])
	_seq(r, [
		{"kind": "act"},
		{"kind": "charm", "id": 1, "cells": _cs([[2, 0], [3, 1], [2, 2]])},
		{"kind": "hit", "id": 0, "source": "boto"},
		{"kind": "defeat", "id": 0},
		{"kind": "act"},
		{"kind": "drown", "id": 1, "dmg": 2, "hp": 0},
		{"kind": "defeat", "id": 1},
	])
	eq(r["win"], true, "vitória")


## B10 Tratorzão como alvo; Turista vizinho não desliza
func test_boto_encanta_tratorzao_e_o_golpe_nao_desliza_turista() -> void:
	var lv := fase(["......", "......", "..RT..", "..L...", "......", "......"], ["boto"])
	var r := resolver(lv, [g("boto", 1, 1)])
	_seq(r, [
		{"kind": "act"},
		{"kind": "charm", "id": 0},
		{"kind": "hit", "id": 1, "dmg": 1, "hp": 1, "source": "boto"},
		{"kind": "hit", "id": 2, "dmg": 1, "hp": 0, "source": "boto"},
		{"kind": "defeat", "id": 2},
	])
	sem_evento(r, "firm")
	sem_evento(r, "move")
	eq(vida(r, 3, 2), 1, "turista parado")
	eq(vida(r, 2, 2), 3, "trator intacto")
