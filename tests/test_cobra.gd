extends "res://tests/base_test.gd"
## Cobra Grande (RULES 4.9). Casos C1-C18 do P11.
## O mapa só tem terreno; os invasores entram por `enemies` (extras) para o `id` ser a ordem
## da lista.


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


## Fase com as linhas dadas em `terreno` (as outras são Mata).
func _lv(terreno: Dictionary, invasores: Array, mao: Array = ["cobra"]) -> Dictionary:
	var linhas := []
	for y in 6:
		linhas.append(terreno.get(y, "......"))
	return fase(linhas, mao, {"enemies": invasores})


## Resolve conferindo antes que o posicionamento é válido (RULES 2).
func _res(lv: Dictionary, posicoes: Array, poder: int = 1) -> Dictionary:
	for i in posicoes.size():
		var p: Dictionary = posicoes[i]
		eq(Rules.placement_error(lv, posicoes.slice(0, i), p["type"], p["cell"]), "",
			"posicionamento válido de %s em %s" % [p["type"], str(p["cell"])])
	return resolver(lv, posicoes, poder)


## Compara a lista completa de eventos com `esperado`: cada item é um Dictionary com `kind`
## e os campos que importam (os demais são ignorados).
func _seq(r: Dictionary, esperado: Array, rotulo: String = "") -> void:
	var evs: Array = r["events"]
	eq(evs.size(), esperado.size(), "%s quantidade de eventos (vieram %s)" % [rotulo, str(kinds(r))])
	for i in mini(evs.size(), esperado.size()):
		var ex: Dictionary = esperado[i]
		var ev: Dictionary = evs[i]
		for k in ex:
			eq(ev.get(k), ex[k], "%s evento %d (%s) campo %s" % [rotulo, i, str(ex["kind"]), k])


func _act(x: int, y: int) -> Dictionary:
	return {"kind": "act", "guardian": "cobra", "cell": Vector2i(x, y)}


func _pull(id: int, de: Array, para: Array) -> Dictionary:
	return {"kind": "pull", "id": id, "from": Vector2i(de[0], de[1]), "to": Vector2i(para[0], para[1])}


func _splash(id: int, x: int, y: int) -> Dictionary:
	return {"kind": "splash", "id": id, "pos": Vector2i(x, y)}


func _hit(id: int, dmg: int, hp: int, fonte: String = "cobra") -> Dictionary:
	return {"kind": "hit", "id": id, "dmg": dmg, "hp": hp, "source": fonte}


func _defeat(id: int) -> Dictionary:
	return {"kind": "defeat", "id": id}


## Nenhum evento cita o invasor `id`.
func _sem_eventos_do(r: Dictionary, id: int, rotulo: String = "") -> void:
	for ev in r["events"]:
		ok(ev.get("id", -1) != id, "%s não esperava evento do invasor %d (veio %s)" % [rotulo, id, str(ev["kind"])])


## C1 básico: puxa da margem para o rio e aperta
func test_cobra_puxa_da_margem_para_o_rio_e_aperta() -> void:
	var lv := _lv({2: ".~~..."}, [_inim("grileiro", 2, 1)])
	var r := _res(lv, [g("cobra", 1, 2)])
	_seq(r, [
		{"kind": "act", "guardian": "cobra", "cell": Vector2i(1, 2),
			"cells": _cs([[1, 1], [2, 1], [0, 2], [2, 2], [3, 2], [1, 3], [2, 3]])},
		_pull(0, [2, 1], [2, 2]),
		_splash(0, 2, 2),
		_hit(0, 1, 1),
	])
	sem_evento(r, "move")
	eq(vida(r, 2, 2), 1, "grileiro no rio com 1 de vida")
	eq(r["win"], false, "ainda vivo")


## C2 destino: cima, direita, baixo, esquerda; sem destino nada acontece
func test_cobra_escolhe_destino_cima_direita_baixo_esquerda() -> void:
	var anel := {1: ".~~~..", 2: ".~.~..", 3: ".~~~.."}
	var casos := [
		{"nome": "a (cima)", "cobra": [1, 1], "drones": [], "destino": [2, 1]},
		{"nome": "b (direita)", "cobra": [2, 1], "drones": [], "destino": [3, 2]},
		{"nome": "c (baixo)", "cobra": [2, 1], "drones": [[3, 2]], "destino": [2, 3]},
		{"nome": "d (esquerda)", "cobra": [2, 1], "drones": [[3, 2], [2, 3]], "destino": [1, 2]},
		{"nome": "e (sem destino)", "cobra": [2, 1], "drones": [[3, 2], [2, 3], [1, 2]], "destino": []},
	]
	for caso in casos:
		var nome: String = caso["nome"]
		var invasores := [_inim("grileiro", 2, 2)]
		var drones: Array = caso["drones"]
		for d in drones:
			invasores.append(_inim("drone", d[0], d[1]))
		var c: Array = caso["cobra"]
		var destino: Array = caso["destino"]
		var r := _res(_lv(anel, invasores), [g("cobra", c[0], c[1])])
		if destino.is_empty():
			_seq(r, [_act(c[0], c[1])], nome)
			sem_evento(r, "pull")
			sem_evento(r, "bump")
			sem_evento(r, "firm")
			eq(vida(r, 2, 2), 2, nome + ": grileiro parado e sem aperto")
		else:
			_seq(r, [
				_act(c[0], c[1]),
				_pull(0, [2, 2], destino),
				_splash(0, destino[0], destino[1]),
				_hit(0, 1, 1),
			], nome)
			eq(vida(r, destino[0], destino[1]), 1, nome + ": grileiro no destino com 1 de vida")
		for i in drones.size():
			_sem_eventos_do(r, i + 1, nome)
			eq(vida(r, drones[i][0], drones[i][1]), 1, nome + ": drone intacto")


## C3a casa ocupada é pulada; aperto fere quem já estava no rio e o recém-puxado
func test_cobra_pula_casa_ocupada_e_aperta_em_ordem_de_leitura() -> void:
	var lv := _lv({1: "...~..", 2: ".~~~.."}, [_inim("grileiro", 2, 1), _inim("lenhador", 3, 1)])
	var r := _res(lv, [g("cobra", 1, 2)])
	_seq(r, [
		_act(1, 2),
		_pull(0, [2, 1], [2, 2]),
		_splash(0, 2, 2),
		_hit(1, 1, 0),
		_defeat(1),
		_hit(0, 1, 1),
	])
	eq(vida(r, 2, 2), 1, "grileiro com 1 de vida")


## C3b sem casa livre: sem puxão e sem Bateu
func test_cobra_sem_casa_livre_nao_puxa_nem_da_bateu() -> void:
	var lv := _lv({1: "...~..", 2: ".~~~.."},
		[_inim("grileiro", 2, 1), _inim("lenhador", 3, 1), _inim("lenhador", 2, 2)])
	var r := _res(lv, [g("cobra", 1, 2)])
	_seq(r, [
		_act(1, 2),
		_hit(1, 1, 0),
		_defeat(1),
		_hit(2, 1, 0),
		_defeat(2),
	])
	sem_evento(r, "pull")
	sem_evento(r, "bump")
	_sem_eventos_do(r, 0)
	eq(vida(r, 2, 1), 2, "grileiro intacto na margem")


## C3c guardião no rio não é destino; combo com o Galafuz
func test_cobra_nao_puxa_para_guardiao_e_combina_com_o_galafuz() -> void:
	var lv := _lv({1: "...~..", 2: ".~~~.."}, [_inim("grileiro", 2, 1)], ["cobra", "galafuz"])
	var r := _res(lv, [g("cobra", 1, 2), g("galafuz", 3, 1)])
	_seq(r, [
		_act(1, 2),
		_pull(0, [2, 1], [2, 2]),
		_splash(0, 2, 2),
		_hit(0, 1, 1),
		{"kind": "act", "guardian": "galafuz"},
		_hit(0, 1, 0, "galafuz"),
		_defeat(0),
	])
	eq(r["win"], true, "vitória")


## C4 vários na margem: ordem de leitura da casa, não do id
func test_cobra_puxa_na_ordem_de_leitura_da_casa_e_nao_do_id() -> void:
	var rio := {2: "..~~.."}
	var a := _res(_lv(rio, [_inim("grileiro", 1, 2), _inim("grileiro", 2, 1)]), [g("cobra", 3, 2)])
	_seq(a, [
		_act(3, 2),
		_pull(1, [2, 1], [2, 2]),
		_splash(1, 2, 2),
		_hit(1, 1, 1),
	], "a")
	eq(vida(a, 2, 2), 1, "a: id1 no rio com 1 de vida")
	eq(vida(a, 1, 2), 2, "a: id0 ficou na margem")
	var b := _res(_lv(rio, [_inim("grileiro", 2, 3), _inim("grileiro", 1, 2)]), [g("cobra", 3, 2)])
	_seq(b, [
		_act(3, 2),
		_pull(1, [1, 2], [2, 2]),
		_splash(1, 2, 2),
		_hit(1, 1, 1),
	], "b")
	eq(vida(b, 2, 2), 1, "b: id1 no rio com 1 de vida")
	eq(vida(b, 2, 3), 2, "b: id0 ficou na margem")


## C5a Tratorzão na margem: firm, sem aperto, e a casa continua livre
func test_cobra_tratorzao_da_firm_e_deixa_o_destino_livre() -> void:
	var lv := _lv({2: ".~~..."}, [_inim("trator", 2, 1), _inim("lenhador", 3, 2)])
	var r := _res(lv, [g("cobra", 1, 2)])
	_seq(r, [
		_act(1, 2),
		{"kind": "firm", "id": 0, "pos": Vector2i(2, 1)},
		_pull(1, [3, 2], [2, 2]),
		_splash(1, 2, 2),
		_hit(1, 1, 0),
		_defeat(1),
	])
	eq(vida(r, 2, 1), 3, "trator parado e sem dano")


## C5b e C5c Tratorzão no rio leva aperto; sem destino não há firm
func test_cobra_aperta_tratorzao_no_rio_e_sem_destino_nao_ha_firm() -> void:
	var b := _res(_lv({2: ".~~..."}, [_inim("trator", 2, 2)]), [g("cobra", 1, 2)])
	_seq(b, [_act(1, 2), _hit(0, 1, 2)], "b")
	sem_evento(b, "firm")
	eq(vida(b, 2, 2), 2, "b: trator no rio com 2 de vida")
	var c := _res(_lv({2: ".~~..."}, [_inim("trator", 2, 1), _inim("lenhador", 2, 2)]), [g("cobra", 1, 2)])
	_seq(c, [_act(1, 2), _hit(1, 1, 0), _defeat(1)], "c")
	sem_evento(c, "firm")
	eq(vida(c, 2, 1), 3, "c: trator intacto na margem")


## C6 drone não é puxado nem apertado, mas ocupa a casa
func test_cobra_ignora_drone_mas_ele_ocupa_a_casa() -> void:
	var a := _res(_lv({2: ".~~..."}, [_inim("drone", 2, 1), _inim("grileiro", 3, 2)]), [g("cobra", 1, 2)])
	_seq(a, [
		_act(1, 2),
		_pull(1, [3, 2], [2, 2]),
		_splash(1, 2, 2),
		_hit(1, 1, 1),
	], "a")
	_sem_eventos_do(a, 0, "a")
	eq(vida(a, 2, 1), 1, "a: drone intacto na margem")
	eq(vida(a, 2, 2), 1, "a: grileiro puxado com 1 de vida")
	var b := _res(_lv({2: ".~~..."}, [_inim("drone", 2, 2), _inim("lenhador", 2, 1)]), [g("cobra", 1, 2)])
	_seq(b, [_act(1, 2)], "b")
	eq(vida(b, 2, 2), 1, "b: drone no rio sem aperto")
	eq(vida(b, 2, 1), 1, "b: lenhador sem puxão nem Bateu")


## C7 aperto em toda a região, inclusive recém-puxado; Turista não desliza
func test_cobra_aperta_a_regiao_inteira_inclusive_o_recem_puxado() -> void:
	var lv := _lv({0: "~~....", 1: ".~....", 2: ".~~~..", 3: "...~..", 4: "...~~~"},
		[_inim("lenhador", 0, 0), _inim("grileiro", 5, 4), _inim("turista", 2, 3)])
	var r := _res(lv, [g("cobra", 1, 2)])
	_seq(r, [
		_act(1, 2),
		_pull(2, [2, 3], [2, 2]),
		_splash(2, 2, 2),
		_hit(0, 1, 0),
		_defeat(0),
		_hit(2, 1, 1),
		_hit(1, 1, 1),
	])
	sem_evento(r, "move")
	eq(vida(r, 2, 2), 1, "turista parou no primeiro rio")
	eq(vida(r, 5, 4), 1, "grileiro no fim do rio levou o aperto")


## C8 outra região de rio e diagonal não são afetadas
func test_cobra_nao_afeta_outra_regiao_nem_a_diagonal() -> void:
	var lv := _lv({1: ".~~...", 4: "...~~."},
		[_inim("lenhador", 4, 4), _inim("grileiro", 3, 3), _inim("grileiro", 3, 2), _inim("lenhador", 2, 2)])
	var r := _res(lv, [g("cobra", 1, 1)])
	_seq(r, [
		{"kind": "act", "cells": _cs([[1, 0], [2, 0], [0, 1], [2, 1], [3, 1], [1, 2], [2, 2]])},
		_pull(3, [2, 2], [2, 1]),
		_splash(3, 2, 1),
		_hit(3, 1, 0),
		_defeat(3),
	])
	eq(vida(r, 4, 4), 1, "lenhador na outra região")
	eq(vida(r, 3, 3), 2, "grileiro na margem da outra região")
	eq(vida(r, 3, 2), 2, "grileiro na diagonal")


## C9a rio sujo não muda nada para a Cobra
func test_cobra_age_igual_em_rio_sujo() -> void:
	var rio := {2: ".~~~.."}
	var r := _res(_lv(rio, [_inim("garimpeiro", 3, 1), _inim("grileiro", 2, 1)]), [g("cobra", 1, 2)])
	_seq(r, [
		{"kind": "dirty", "id": 0, "cells": _cs([[3, 2]])},
		_act(1, 2),
		_pull(1, [2, 1], [2, 2]),
		_splash(1, 2, 2),
		_pull(0, [3, 1], [3, 2]),
		_splash(0, 3, 2),
		_hit(1, 1, 1),
		_hit(0, 1, 1),
	])
	# controle: o mesmo mapa sem sujeira (grileiro no lugar do garimpeiro, mesma vida)
	var c := _res(_lv(rio, [_inim("grileiro", 3, 1), _inim("grileiro", 2, 1)]), [g("cobra", 1, 2)])
	sem_evento(c, "dirty")
	for casa in [[2, 2], [3, 2]]:
		eq(vida(r, casa[0], casa[1]), 1, "com sujeira: 1 de vida em %s" % str(casa))
		eq(vida(c, casa[0], casa[1]), 1, "sem sujeira: 1 de vida em %s" % str(casa))


## C9b combo com o Caramelo: Garimpeiro suja o rio ao ser puxado
func test_cobra_puxa_garimpeiro_empurrado_pelo_caramelo_e_ele_suja_o_rio() -> void:
	var lv := _lv({2: ".~~~.."}, [_inim("garimpeiro", 4, 1)], ["caramelo", "cobra"])
	var r := _res(lv, [g("caramelo", 5, 1, ESQUERDA), g("cobra", 1, 2)])
	_seq(r, [
		{"kind": "act", "guardian": "caramelo"},
		_hit(0, 1, 1, "caramelo"),
		{"kind": "move", "id": 0, "from": Vector2i(4, 1), "to": Vector2i(3, 1)},
		_act(1, 2),
		_pull(0, [3, 1], [3, 2]),
		{"kind": "dirty", "id": 0, "pos": Vector2i(3, 2), "cells": _cs([[3, 2]])},
		_splash(0, 3, 2),
		_hit(0, 1, 0),
		_defeat(0),
	])
	eq(r["win"], true, "vitória")


## C10 combo Cobra, Galafuz e Iara
func test_cobra_combina_com_galafuz_e_iara() -> void:
	var rio := {2: ".~~~..", 3: "...~..", 4: "....~."}
	var invasores := [_inim("grileiro", 2, 1), _inim("trator", 3, 2)]
	var lv := _lv(rio, invasores, ["cobra", "galafuz", "iara"])
	var r := _res(lv, [g("cobra", 1, 2), g("iara", 3, 3), g("galafuz", 4, 4)])
	_seq(r, [
		{"kind": "act", "guardian": "cobra", "cells": _cs([[1, 1], [2, 1], [3, 1], [0, 2], [2, 2], [3, 2],
			[4, 2], [1, 3], [2, 3], [3, 3], [4, 3], [3, 4]])},
		_pull(0, [2, 1], [2, 2]),
		_splash(0, 2, 2),
		_hit(0, 1, 1),
		_hit(1, 1, 2),
		{"kind": "act", "guardian": "galafuz"},
		_hit(0, 1, 0, "galafuz"),
		_defeat(0),
		_hit(1, 1, 1, "galafuz"),
		{"kind": "act", "guardian": "iara"},
		{"kind": "drown", "id": 1, "dmg": 2, "hp": 0},
		_defeat(1),
	])
	eq(r["win"], true, "vitória")
	# controle: sem a Cobra o grileiro fica em terra
	var c := _res(lv, [g("iara", 3, 3), g("galafuz", 4, 4)])
	eq(vida(c, 2, 1), 2, "sem a Cobra o grileiro fica em terra, intacto")
	eq(c["win"], false, "sem a Cobra não vence")


## C11 sequência exata: act, pull, splash, hit
func test_cobra_emite_pull_no_lugar_do_move_e_turista_nao_desliza() -> void:
	var lv := _lv({2: ".~~~~."}, [_inim("turista", 2, 1)])
	var r := _res(lv, [g("cobra", 1, 2)])
	eq(kinds(r), ["act", "pull", "splash", "hit"], "sequência exata")
	_seq(r, [
		_act(1, 2),
		_pull(0, [2, 1], [2, 2]),
		_splash(0, 2, 2),
		_hit(0, 1, 1),
	])
	sem_evento(r, "move")
	eq(vida(r, 2, 2), 1, "turista parado no rio")


## C12 Poder 2 dobra o aperto; o puxão continua sem dano
func test_cobra_poder_2_dobra_o_aperto_e_o_puxao_nao_fere() -> void:
	var lv := _lv({2: ".~~~.."}, [_inim("grileiro", 2, 1), _inim("trator", 3, 2), _inim("lenhador", 3, 1)])
	var r := _res(lv, [g("cobra", 1, 2)], 2)
	_seq(r, [
		_act(1, 2),
		_pull(0, [2, 1], [2, 2]),
		_splash(0, 2, 2),
		_hit(0, 2, 0),
		_defeat(0),
		_hit(1, 2, 1),
	])
	sem_evento(r, "bump")
	eq(vida(r, 3, 1), 1, "lenhador sem destino fica intacto")
	eq(vida(r, 3, 2), 1, "trator com 1 de vida")


## C13a Influencer derrubado no aperto: o escudo foi junto com o puxado e some
func test_cobra_derruba_influencer_e_o_escudo_do_puxado_some() -> void:
	var lv := _lv({2: ".~~~.."}, [_inim("influencer", 2, 1), _inim("grileiro", 3, 1)])
	var r := _res(lv, [g("cobra", 1, 2)])
	_seq(r, [
		{"kind": "shield", "id": 1},
		_act(1, 2),
		_pull(0, [2, 1], [2, 2]),
		_splash(0, 2, 2),
		_pull(1, [3, 1], [3, 2]),
		_splash(1, 3, 2),
		_hit(0, 1, 0),
		_defeat(0),
		{"kind": "shield_lost", "id": 1, "pos": Vector2i(3, 2)},
		_hit(1, 1, 1),
	])
	eq(vida(r, 3, 2), 1, "grileiro com 1 de vida")


## C13b escudo absorve o aperto
func test_cobra_aperto_e_absorvido_pelo_escudo() -> void:
	var lv := _lv({2: ".~~~.."}, [_inim("grileiro", 2, 1), _inim("influencer", 3, 1)])
	var r := _res(lv, [g("cobra", 1, 2)])
	_seq(r, [
		{"kind": "shield", "id": 0},
		_act(1, 2),
		_pull(0, [2, 1], [2, 2]),
		_splash(0, 2, 2),
		_pull(1, [3, 1], [3, 2]),
		_splash(1, 3, 2),
		{"kind": "shield_block", "id": 0, "pos": Vector2i(2, 2)},
		_hit(1, 1, 0),
		_defeat(1),
	])
	sem_evento(r, "shield_lost")
	eq(vida(r, 2, 2), 2, "grileiro protegido")


## C14 Pedra corta a região e não é destino
func test_cobra_pedra_corta_a_regiao_e_nao_e_destino() -> void:
	var lv := _lv({1: ".~....", 2: ".~#~..", 3: "...~.."}, [_inim("grileiro", 2, 1), _inim("lenhador", 3, 2)])
	var r := _res(lv, [g("cobra", 1, 2)])
	_seq(r, [
		{"kind": "act", "cells": _cs([[1, 0], [0, 1], [1, 1], [2, 1], [0, 2], [1, 3]])},
		_pull(0, [2, 1], [1, 1]),
		_splash(0, 1, 1),
		_hit(0, 1, 1),
	])
	_sem_eventos_do(r, 1)
	eq(vida(r, 3, 2), 1, "lenhador do outro lado da pedra")


## C15 borda: casa fora do grid é pulada, sem Bateu
func test_cobra_na_borda_pula_casa_fora_do_grid() -> void:
	var rio := {0: ".~....", 1: "~~...."}
	var a := _res(_lv(rio, [_inim("grileiro", 0, 0)]), [g("cobra", 1, 1)])
	_seq(a, [
		{"kind": "act", "cells": _cs([[0, 0], [1, 0], [2, 0], [0, 1], [2, 1], [0, 2], [1, 2]])},
		_pull(0, [0, 0], [1, 0]),
		_splash(0, 1, 0),
		_hit(0, 1, 1),
	], "a")
	sem_evento(a, "bump")
	var b := _res(_lv(rio, [_inim("grileiro", 0, 0), _inim("drone", 1, 0)]), [g("cobra", 1, 1)])
	_seq(b, [
		_act(1, 1),
		_pull(0, [0, 0], [0, 1]),
		_splash(0, 0, 1),
		_hit(0, 1, 1),
	], "b")
	sem_evento(b, "bump")
	eq(vida(b, 1, 0), 1, "b: drone intacto")


## C16 sair de uma pegada não dá Tonto
func test_cobra_puxa_invasor_de_cima_da_pegada_sem_tonto() -> void:
	var lv := _lv({2: ".~~..."}, [_inim("grileiro", 2, 1)], ["curupira", "cobra"])
	var r := _res(lv, [g("curupira", 4, 1, ESQUERDA), g("cobra", 1, 2)])
	_seq(r, [
		{"kind": "pegadas", "cells": _cs([[3, 1], [2, 1], [1, 1]])},
		_act(1, 2),
		_pull(0, [2, 1], [2, 2]),
		_splash(0, 2, 2),
		_hit(0, 1, 1),
	])
	sem_evento(r, "tonto")
	eq(vida(r, 2, 2), 1, "grileiro no rio")


## C17a o alcance depende só do mapa e da casa da Cobra
func test_cobra_alcance_depende_so_do_mapa_e_da_casa() -> void:
	var rio := {2: ".~~~..", 3: "...~..", 4: "....~."}
	var esperado := _cs([[1, 1], [2, 1], [3, 1], [0, 2], [2, 2], [3, 2], [4, 2], [1, 3], [2, 3], [3, 3],
		[4, 3], [3, 4]])
	var com := _lv(rio, [_inim("grileiro", 2, 1), _inim("trator", 3, 2)], ["cobra", "galafuz", "iara"])
	var sem := _lv(rio, [], ["cobra", "galafuz", "iara"])
	var cobra := g("cobra", 1, 2)
	var outros := [g("iara", 3, 3), g("galafuz", 4, 4)]
	for lv in [com, sem]:
		eq(Rules.reach_cells(lv, [], cobra), esperado, "alcance sem outros guardiões")
		eq(Rules.reach_cells(lv, outros, cobra), esperado, "alcance com Iara e Galafuz")
	var da_cobra: Array = _evs(_res(com, [cobra, outros[0], outros[1]]), "act").filter(
		func(ev): return ev["guardian"] == "cobra")
	eq(da_cobra.size(), 1, "um act da Cobra")
	if not da_cobra.is_empty():
		eq(da_cobra[0]["cells"], esperado, "act.cells = reach_cells")


## C17b Cobra cercada de Pedra e borda: alcance vazio, só o act
func test_cobra_cercada_de_pedra_so_emite_act_vazio() -> void:
	var lv := _lv({0: "~#....", 1: "#....."}, [_inim("grileiro", 1, 1)])
	eq(Rules.reach_cells(lv, [], g("cobra", 0, 0)), [], "alcance vazio")
	var r := _res(lv, [g("cobra", 0, 0)])
	_seq(r, [{"kind": "act", "guardian": "cobra", "cell": Vector2i(0, 0), "cells": []}])
	eq(vida(r, 1, 1), 2, "grileiro intacto")


## C18 posicionamento: só no rio
func test_cobra_so_fica_no_rio() -> void:
	var lv := _lv({2: ".~~..."}, [])
	eq(Rules.placement_error(lv, [], "cobra", Vector2i(1, 1)), "A Cobra Grande só fica no rio.", "mata")
	eq(Rules.placement_error(lv, [], "cobra", Vector2i(1, 2)), "", "rio livre")


## Extra (RULES 4.9.2 e 1): Trilha também é margem
func test_cobra_trilha_e_margem_e_o_invasor_e_puxado_dela() -> void:
	var lv := _lv({1: "..=...", 2: ".~~..."}, [_inim("grileiro", 2, 1)])
	var r := _res(lv, [g("cobra", 1, 2)])
	_seq(r, [
		{"kind": "act", "cells": _cs([[1, 1], [2, 1], [0, 2], [2, 2], [3, 2], [1, 3], [2, 3]])},
		_pull(0, [2, 1], [2, 2]),
		_splash(0, 2, 2),
		_hit(0, 1, 1),
	])
	eq(vida(r, 2, 2), 1, "grileiro puxado da trilha")
