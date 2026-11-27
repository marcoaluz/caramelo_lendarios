extends "res://tests/base_test.gd"
## Caçador de Drone (RULES 5.3). Casos D9-D22 do P10 (D1-D8 já existem em outros arquivos).
## Letras no mapa ficam sobre Mata; invasor em rio/trilha entra por `enemies` (extras).


func _cs(pares: Array) -> Array:
	var out := []
	for p in pares:
		out.append(Vector2i(p[0], p[1]))
	return out


func _inim(tipo: String, x: int, y: int) -> Dictionary:
	return {"type": tipo, "x": x, "y": y}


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


func _sem_id(r: Dictionary, id: int) -> void:
	for ev in r["events"]:
		ok(ev.get("id", -1) != id, "nenhum evento com o id %d (veio %s)" % [id, str(ev["kind"])])


## D9 latido passa pelo drone sem dano nem empurrão e segue
func test_drone_latido_passa_sem_dano_e_acerta_quem_esta_atras() -> void:
	var lv := fase(_linhas({2: "..V.G."}), ["caramelo"])
	var r := resolver(lv, [g("caramelo", 0, 2, DIREITA)])
	_seq(r, [
		{"kind": "act"},
		{"kind": "hit", "id": 1, "dmg": 1, "hp": 1},
		{"kind": "move", "id": 1, "from": Vector2i(4, 2), "to": Vector2i(5, 2)},
	])
	_sem_id(r, 0)
	eq(vida(r, 2, 2), 1, "drone intacto e parado")


## D10 Saci acerta
func test_drone_saci_acerta() -> void:
	var lv := fase(_linhas({3: "...V.."}), ["saci"])
	var r := resolver(lv, [g("saci", 1, 1)])
	_seq(r, [
		{"kind": "hit", "id": 0, "dmg": 1, "hp": 0, "source": "saci"},
		{"kind": "defeat", "id": 0},
	], ["hit", "defeat"])
	eq(r["win"], true, "vitória")


## D11 Batatão acerta o drone sobre o rio e segue; sem splash
func test_drone_batatao_acerta_sobre_o_rio_e_a_bola_segue() -> void:
	var lv := fase(_linhas({3: "..~.L."}), ["batatao"], {"enemies": [_inim("drone", 2, 3)]})
	var r := resolver(lv, [g("batatao", 0, 3, DIREITA)])
	_seq(r, [
		{"kind": "hit", "id": 1},
		{"kind": "defeat", "id": 1},
		{"kind": "hit", "id": 0},
		{"kind": "defeat", "id": 0},
	], ["hit", "defeat", "splash"])
	eq(r["win"], true, "vitória")


## D12 Iara não acerta drone no rio
func test_drone_iara_nao_acerta() -> void:
	var lv := fase(_linhas({2: "..~~..", 3: "...L.."}), ["iara"], {"enemies": [_inim("drone", 2, 2)]})
	var r := resolver(lv, [g("iara", 3, 2)])
	_seq(r, [
		{"kind": "act"},
		{"kind": "hit", "id": 0, "source": "iara"},
		{"kind": "defeat", "id": 0},
	], ["act", "hit", "drown", "defeat"])
	eq(vida(r, 2, 2), 1, "drone intacto")


## D13 Galafuz não acerta drone no rio
func test_drone_galafuz_nao_acerta() -> void:
	var lv := fase(_linhas({2: "..~~..", 3: "..~..."}), ["galafuz"],
		{"enemies": [_inim("drone", 2, 2), _inim("grileiro", 2, 3)]})
	var r := resolver(lv, [g("galafuz", 3, 2)])
	_seq(r, [
		{"kind": "act", "cells": _cs([[2, 2], [2, 3]])},
		{"kind": "hit", "id": 1, "dmg": 1, "hp": 1, "source": "galafuz"},
	])


## D14 Boitatá não acerta drone na trilha
func test_drone_boitata_nao_acerta() -> void:
	var lv := fase(_linhas({2: ".==..."}), ["boitata"],
		{"enemies": [_inim("drone", 1, 2), _inim("lenhador", 2, 2)]})
	var r := resolver(lv, [g("boitata", 0, 2)])
	_seq(r, [
		{"kind": "blaze", "cells": _cs([[1, 2], [2, 2]])},
		{"kind": "hit", "id": 1, "dmg": 2, "hp": 0},
		{"kind": "defeat", "id": 1},
	], ["blaze", "hit", "burn", "defeat"])
	eq(vida(r, 1, 2), 1, "drone intacto")


## D15 pegadas não afetam drone
func test_drone_pegadas_nao_o_deixam_tonto() -> void:
	var lv := fase(_linhas({2: "..V..."}), ["curupira", "saci"])
	var r := resolver(lv, [g("curupira", 0, 2, DIREITA), g("saci", 4, 0)])
	_seq(r, [
		{"kind": "pegadas", "cells": _cs([[1, 2], [2, 2], [3, 2]])},
		{"kind": "act"},
		{"kind": "hit", "id": 0, "source": "saci"},
		{"kind": "defeat", "id": 0},
	])
	sem_evento(r, "tonto")


## D16 empurrado contra o drone leva Bateu; o drone não leva nada
func test_drone_bloqueia_empurrado_que_leva_bateu() -> void:
	var lv := fase(_linhas({2: "..VG.."}), ["caramelo"])
	var r := resolver(lv, [g("caramelo", 5, 2, ESQUERDA)])
	_seq(r, [
		{"kind": "act"},
		{"kind": "hit", "id": 1, "dmg": 1, "hp": 1},
		{"kind": "bump", "id": 1, "dmg": 1, "hp": 0},
		{"kind": "defeat", "id": 1},
	])
	eq(vida(r, 2, 2), 1, "drone intacto no lugar")


## D17 drone nunca entra no rio
func test_drone_nunca_e_empurrado_para_o_rio() -> void:
	var lv := fase(_linhas({2: "...V~."}), ["caramelo"])
	var r := resolver(lv, [g("caramelo", 0, 2, DIREITA)])
	eq(kinds(r), ["act"], "só o act")
	eq(vida(r, 3, 2), 1, "drone parado")


## D18 encantado ao lado do drone não o acerta
func test_drone_encantado_ao_lado_nao_acerta_o_drone() -> void:
	var lv := fase(_linhas({2: "..~...", 3: "..LG.."}), ["boto"], {"enemies": [_inim("drone", 2, 2)]})
	var r := resolver(lv, [g("boto", 2, 5)])
	_seq(r, [
		{"kind": "act"},
		{"kind": "charm", "id": 0, "cells": _cs([[2, 2], [1, 3], [3, 3], [2, 4]])},
		{"kind": "hit", "id": 1, "dmg": 1, "hp": 1, "source": "boto"},
	])
	eq(vida(r, 2, 2), 1, "drone intacto")


## D19 drone sozinho a distância <= 3 não é alvo do Boto
func test_drone_sozinho_perto_do_boto_nao_gera_alvo() -> void:
	var lv := fase(_linhas({0: ".V..L."}), ["boto"])
	var r := resolver(lv, [g("boto", 0, 0)])
	eq(kinds(r), ["act"], "só o act, sem charm")


## D20 combo: pegada + Bateu contra o drone, depois o Saci o derruba
func test_drone_combo_empurrao_contra_drone_e_saci() -> void:
	var lv := fase(_linhas({2: "..V...", 3: "..G..."}), ["curupira", "caramelo", "saci"])
	var r := resolver(lv, [g("curupira", 0, 2, DIREITA), g("caramelo", 2, 5, CIMA), g("saci", 4, 0)])
	_seq(r, [
		{"kind": "pegadas"},
		{"kind": "act"},
		{"kind": "hit", "id": 1, "source": "caramelo"},
		{"kind": "bump", "id": 1},
		{"kind": "defeat", "id": 1},
		{"kind": "act"},
		{"kind": "hit", "id": 0, "source": "saci"},
		{"kind": "defeat", "id": 0},
	], ["pegadas", "act", "hit", "bump", "tonto", "defeat"])
	eq(r["win"], true, "vitória")


## D21 Turista desliza e para no drone
func test_drone_turista_desliza_e_para_no_drone() -> void:
	var lv := fase(_linhas({2: ".T..V."}), ["caramelo"])
	var r := resolver(lv, [g("caramelo", 0, 2, DIREITA)])
	_seq(r, [
		{"kind": "act"},
		{"kind": "hit", "id": 0, "dmg": 1, "hp": 1},
		{"kind": "move", "id": 0, "from": Vector2i(1, 2), "to": Vector2i(2, 2)},
		{"kind": "move", "id": 0, "from": Vector2i(2, 2), "to": Vector2i(3, 2)},
		{"kind": "bump", "id": 0, "dmg": 1, "hp": 0},
		{"kind": "defeat", "id": 0},
	])


## D22 escudo do Influencer vale para o drone
func test_drone_com_escudo_absorve_um_golpe_do_saci() -> void:
	var lv := fase(_linhas({2: "..IV.."}), ["saci"])
	var r := resolver(lv, [g("saci", 1, 0)], 2)  # Poder 2: Saci dá 2, o escudo absorve 1
	_seq(r, [
		{"kind": "shield", "id": 1},
		{"kind": "act"},
		{"kind": "shield_block"},
		{"kind": "hit", "id": 1, "dmg": 1, "hp": 0, "source": "saci"},
		{"kind": "defeat", "id": 1},
	], ["shield", "act", "shield_block", "hit", "defeat", "shield_lost"])
	ok(vida(r, 2, 2) > 0, "influencer vivo")


## D22 / RULES 3.3: com Poder 1 o escudo absorve o único ponto e o golpe para aí
func test_drone_com_escudo_poder_1_so_bloqueia() -> void:
	var lv := fase(_linhas({2: "..IV.."}), ["saci"])
	var r := resolver(lv, [g("saci", 1, 0)], 1)
	_seq(r, [
		{"kind": "shield", "id": 1},
		{"kind": "act"},
		{"kind": "shield_block"},
	], ["shield", "act", "shield_block", "hit", "defeat", "shield_lost"])
	ok(vida(r, 3, 2) > 0, "drone intacto")
	ok(vida(r, 2, 2) > 0, "influencer vivo")
