extends "res://tests/base_test.gd"
## ET de Varginha (RULES 2.6.8, 2.7, 3.2, 3.4, 4.13, 8). Casos T1-T20 do P22.
## Mapas ASCII (x = coluna, y = linha); mapa todo Mata salvo dito; Poder 1 salvo dito.
## Letras no mapa ficam sobre Mata; invasor em rio/trilha entra por `enemies` (extras).
## Ids de invasor: ordem de leitura do mapa (linha a linha) e depois os extras.
## O posicionamento do ET leva o campo `target` (Vector2i).

const ET := "et_varginha"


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


## Posicionamento do ET com alvo.
func _et(x: int, y: int, tx: int, ty: int) -> Dictionary:
	var d := g(ET, x, y)
	d["target"] = Vector2i(tx, ty)
	return d


## Fase com o ET na mão (mais os guardiões de `extra_mao`).
func _lv(linhas: Array, extra_mao: Array = [], extras: Dictionary = {}) -> Dictionary:
	var mao: Array = [ET]
	mao.append_array(extra_mao)
	return fase(linhas, mao, extras)


## Compara a lista de eventos (filtrada por `filtro`, se houver) com `esperado`.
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


## Mapa do rio em x = 5, y = 2..4 (T9, T10, T18).
func _mapa_rio(linha0: String) -> Array:
	return [linha0, "......", ".....~", ".....~", ".....~", "......"]


# ------------------------------------------------------------------ T1

func test_et_abduz_o_invasor_e_solta_no_alvo() -> void:
	var lv := _lv(["......", "..G...", "......", "......", "......", "......"])
	var r := resolver(lv, [_et(2, 3, 4, 3)])
	_seq(r, [
		{"kind": "act", "guardian": ET, "cell": Vector2i(2, 3)},
		{"kind": "abduct", "id": 0, "pos": Vector2i(2, 1), "cell": Vector2i(2, 3), "to": Vector2i(4, 3)},
		{"kind": "drop", "id": 0, "from": Vector2i(2, 1), "to": Vector2i(4, 3)},
	])
	eq(vida(r, 4, 3), 2, "grileiro no alvo, sem dano")
	eq(vida(r, 2, 1), -1, "casa de origem livre")
	eq(r["win"], false, "o raio não fere: grileiro vivo")
	sem_evento(r, "hit")


# ------------------------------------------------------------------ T2

func test_et_empate_de_distancia_vai_pela_ordem_de_leitura() -> void:
	var lv := _lv(["..L...", "......", "L.....", "......", "......", "......"])
	var r := resolver(lv, [_et(2, 2, 3, 2)])
	_seq(r, [
		{"kind": "act"},
		{"kind": "abduct", "id": 0, "pos": Vector2i(2, 0), "to": Vector2i(3, 2)},
		{"kind": "drop", "id": 0, "from": Vector2i(2, 0), "to": Vector2i(3, 2)},
	])
	eq(vida(r, 3, 2), 1, "A (y menor) foi solto no alvo")
	eq(vida(r, 0, 2), 1, "B ficou onde estava")


# ------------------------------------------------------------------ T3

func test_et_sem_invasor_a_ate_3_so_emite_act() -> void:
	var lv := _lv(["......", "......", "......", "......", "......", "...G.."])
	# G em (3,5): distância 1 + 3 = 4 do ET (2,2)
	var r := resolver(lv, [_et(2, 2, 3, 2)])
	eq(kinds(r), ["act"], "invasor a 4: só o act")
	eq(vida(r, 3, 5), 2, "nada mudou")
	# sem alvo: só o act, mesmo com invasor perto
	var lv2 := _lv(["......", "..G...", "......", "......", "......", "......"])
	var r2 := resolver(lv2, [g(ET, 2, 3)])
	eq(kinds(r2), ["act"], "sem target: só o act")
	eq(vida(r2, 2, 1), 2, "sem target nada mudou")


func test_et_com_alvo_fora_da_zona_so_emite_act() -> void:
	var lv := _lv(["......", "..G...", "......", "......", "......", "......"])
	var r := resolver(lv, [_et(2, 3, 5, 5)])  # distância 3 + 2 = 5
	eq(kinds(r), ["act"], "alvo longe demais: só o act")
	var r2 := resolver(lv, [_et(2, 3, 2, 3)])  # alvo = casa do próprio ET
	eq(kinds(r2), ["act"], "alvo = casa do ET: só o act")
	eq(vida(r2, 2, 1), 2, "grileiro no lugar")


# ------------------------------------------------------------------ T4

func test_et_solta_em_cima_de_invasor_e_o_abduzido_leva_bateu() -> void:
	# L (id 0) em (2,1); G (id 1) entra por extras em (4,2), o alvo
	var lv := _lv(["......", "..L...", "......", "......", "......", "......"],
		[], {"enemies": [{"type": "grileiro", "x": 4, "y": 2}]})
	var r := resolver(lv, [_et(2, 2, 4, 2)])
	_seq(r, [
		{"kind": "act"},
		{"kind": "abduct", "id": 0, "pos": Vector2i(2, 1), "to": Vector2i(4, 2)},
		{"kind": "bump", "id": 0, "dmg": 1, "hp": 0},
		{"kind": "defeat", "id": 0},
	])
	eq(vida(r, 4, 2), 2, "quem ocupa o alvo não leva nada")
	eq(vida(r, 2, 1), -1, "lenhador derrotado na casa de origem")
	eq(r["win"], false, "grileiro vivo")
	sem_evento(r, "drop")


# ------------------------------------------------------------------ T5

func test_et_solta_em_cima_de_guardiao_e_o_abduzido_leva_bateu_e_fica() -> void:
	var lv := _lv(["......", "......", "......", ".G....", "......", "......"], ["caramelo"])
	var r := resolver(lv, [g("caramelo", 3, 2, DIREITA), _et(1, 1, 3, 2)])
	_seq(r, [
		{"kind": "abduct", "id": 0, "pos": Vector2i(1, 3), "to": Vector2i(3, 2)},
		{"kind": "bump", "id": 0, "dmg": 1, "hp": 1},
	], ["abduct", "bump", "drop", "defeat"])
	eq(_evs(r, "act").size(), 2, "dois act (Caramelo e ET)")
	eq(vida(r, 1, 3), 1, "grileiro ficou na origem com 1 de vida")
	sem_evento(r, "drop")


# ------------------------------------------------------------------ T6

func test_et_ignora_pedra_no_caminho_e_a_zona_nao_inclui_a_pedra() -> void:
	var lv := _lv(["......", ".G....", ".#....", "......", "......", "......"])
	var r := resolver(lv, [_et(1, 3, 0, 4)])
	_seq(r, [
		{"kind": "act"},
		{"kind": "abduct", "id": 0, "pos": Vector2i(1, 1), "to": Vector2i(0, 4)},
		{"kind": "drop", "id": 0, "from": Vector2i(1, 1), "to": Vector2i(0, 4)},
	])
	eq(vida(r, 0, 4), 2, "grileiro solto em (0,4)")
	var acts := _evs(r, "act")
	if not acts.is_empty():
		var cells: Array = acts[0]["cells"]
		ok(not cells.has(Vector2i(1, 2)), "a pedra não entra em act.cells")
		ok(cells.has(Vector2i(0, 4)), "o alvo está na zona")
		ok(not cells.has(Vector2i(1, 3)), "a casa do ET não está na zona")


# ------------------------------------------------------------------ T7

## placement_error com `target` (RULES 2.6.8). Chamada dinâmica: hoje a função tem 5 parâmetros,
## e uma chamada estática com 6 viraria erro de parse do arquivo inteiro.
func _perr(lv: Dictionary, outros: Array, gtype: String, cell: Vector2i, target: Vector2i) -> String:
	var fn := Callable(Rules, "placement_error")
	return fn.callv([lv, outros, gtype, cell, -1, target])


func _mapa_erros() -> Dictionary:
	return fase(["......", "......", "..~#..", "......", "......", "......"], [ET])


func test_placement_error_do_alvo_do_et() -> void:
	var lv := _mapa_erros()
	eq(_perr(lv, [], ET, Vector2i(1, 2), Vector2i(-1, 2)), "O ET só solta dentro do mapa.", "alvo fora do grid")
	eq(_perr(lv, [], ET, Vector2i(1, 2), Vector2i(1, 2)), "O ET não solta em cima dele.", "alvo = casa do ET")
	eq(_perr(lv, [], ET, Vector2i(0, 2), Vector2i(4, 2)), "Longe demais: o ET solta até 3 casas dele.", "alvo a 4")
	eq(_perr(lv, [], ET, Vector2i(1, 2), Vector2i(3, 2)), "O ET não solta na pedra.", "alvo na pedra")
	eq(_perr(lv, [], ET, Vector2i(0, 2), Vector2i(0, 5)), "", "alvo válido a 3")


func test_placement_error_et_em_rio_vem_antes_da_checagem_do_alvo() -> void:
	var lv := _mapa_erros()
	eq(_perr(lv, [], ET, Vector2i(2, 2), Vector2i(5, 5)), "Só a Iara fica no rio.", "ET no rio, alvo longe")
	eq(Rules.placement_error(lv, [], ET, Vector2i(2, 2)), "Só a Iara fica no rio.", "ET no rio, sem alvo")


func test_placement_error_alvo_com_guardiao_ou_rio_e_valido_e_sem_alvo_nao_confere() -> void:
	var lv := _mapa_erros()
	var outros := [g("caramelo", 2, 1)]
	# controle (sem ele estes casos "válidos" passariam vazios): o alvo longe é recusado
	eq(_perr(lv, [], ET, Vector2i(1, 2), Vector2i(5, 5)), "Longe demais: o ET solta até 3 casas dele.", "controle: alvo a 7")
	eq(Rules.placement_error(lv, [], ET, Vector2i(1, 2)), "", "ET em Mata é aceito")
	eq(_perr(lv, outros, ET, Vector2i(1, 2), Vector2i(2, 1)), "", "alvo com guardião")
	eq(_perr(lv, [], ET, Vector2i(1, 2), Vector2i(2, 2)), "", "alvo no rio")
	eq(Rules.placement_error(lv, [], ET, Vector2i(1, 2)), "", "sem alvo não confere")
	eq(Rules.placement_error(lv, [], ET, Vector2i(3, 2)), "Pedra não dá para ocupar.", "ET na pedra")


# ------------------------------------------------------------------ T8

func test_et_na_borda_tem_zona_cortada_e_abduz_a_distancia_3_nao_a_4() -> void:
	var lv := _lv(["...L..", "......", "..G...", "......", "......", "......"])
	var r := resolver(lv, [_et(0, 0, 1, 0)])
	var acts := _evs(r, "act")
	ok(not acts.is_empty(), "tem act")
	if not acts.is_empty():
		eq(acts[0]["cells"], _cs([[1, 0], [2, 0], [3, 0], [0, 1], [1, 1], [2, 1], [0, 2], [1, 2], [0, 3]]), "zona do canto em ordem de leitura")
	_seq(r, [
		{"kind": "act"},
		{"kind": "abduct", "id": 0, "pos": Vector2i(3, 0), "to": Vector2i(1, 0)},
		{"kind": "drop", "id": 0},
	])
	eq(vida(r, 1, 0), 1, "lenhador a 3 foi abduzido")
	eq(vida(r, 2, 2), 2, "grileiro a 4 ficou")


# ------------------------------------------------------------------ T9 e T10

func test_et_solta_em_rio_limpo_e_a_iara_afoga() -> void:
	var lv := _lv(_mapa_rio("..G..."), ["iara"])
	var r := resolver(lv, [_et(2, 2, 5, 2), g("iara", 5, 4)])
	_seq(r, [
		{"kind": "act", "guardian": ET},
		{"kind": "abduct", "id": 0, "to": Vector2i(5, 2)},
		{"kind": "drop", "id": 0, "from": Vector2i(2, 0), "to": Vector2i(5, 2)},
		{"kind": "splash", "id": 0},
		{"kind": "act", "guardian": "iara"},
		{"kind": "drown", "id": 0, "dmg": 2, "hp": 0},
		{"kind": "defeat", "id": 0},
	])
	eq(r["win"], true, "vitória")


func test_et_solta_garimpeiro_em_rio_limpo_suja_e_a_iara_so_acerta_colada() -> void:
	var lv := _lv(_mapa_rio("..D..."), ["iara"])
	var r := resolver(lv, [_et(2, 2, 5, 2), g("iara", 5, 3)])
	_seq(r, [
		{"kind": "act", "guardian": ET},
		{"kind": "abduct", "id": 0},
		{"kind": "drop", "id": 0, "to": Vector2i(5, 2)},
		{"kind": "dirty", "id": 0},
		{"kind": "splash", "id": 0},
		{"kind": "act", "guardian": "iara"},
		{"kind": "hit", "id": 0, "dmg": 1, "hp": 1, "source": "iara"},
	])
	eq(r["win"], false, "garimpeiro vivo")
	eq(vida(r, 5, 2), 1, "garimpeiro no rio com 1")


# ------------------------------------------------------------------ T11

func test_et_solta_na_trilha_e_o_boitata_queima() -> void:
	var lv := _lv(["......", "..G...", "......", "......", "======", "......"], ["boitata"])
	var r := resolver(lv, [_et(2, 3, 2, 4), g("boitata", 4, 5)])
	_seq(r, [
		{"kind": "act", "guardian": ET},
		{"kind": "abduct", "id": 0, "to": Vector2i(2, 4)},
		{"kind": "drop", "id": 0, "to": Vector2i(2, 4)},
		{"kind": "act", "guardian": "boitata"},
		{"kind": "blaze"},
		{"kind": "hit", "id": 0, "dmg": 2, "hp": 0, "source": "boitata"},
		{"kind": "defeat", "id": 0},
	])
	eq(r["win"], true, "vitória")


# ------------------------------------------------------------------ T12 e T13

func test_et_leva_o_drone_sem_dano_e_o_saci_o_derruba() -> void:
	var lv := _lv(["......", "......", "......", ".V....", "......", "......"], ["saci"])
	var r := resolver(lv, [_et(1, 1, 2, 2), g("saci", 4, 4)])
	_seq(r, [
		{"kind": "act", "guardian": ET},
		{"kind": "abduct", "id": 0, "pos": Vector2i(1, 3), "to": Vector2i(2, 2)},
		{"kind": "drop", "id": 0, "from": Vector2i(1, 3), "to": Vector2i(2, 2)},
		{"kind": "act", "guardian": "saci"},
		{"kind": "hit", "id": 0, "dmg": 1, "hp": 0, "source": "saci"},
		{"kind": "defeat", "id": 0},
	])
	eq(r["win"], true, "vitória")


func test_et_drone_com_alvo_ocupado_fica_sem_evento() -> void:
	# alvo com guardião
	var lv := _lv(["......", "......", "......", ".V....", "......", "......"], ["caramelo"])
	var r := resolver(lv, [g("caramelo", 2, 2, BAIXO), _et(1, 1, 2, 2)])
	eq(kinds(r), ["act", "act", "abduct"], "caramelo age; ET só abduz")
	eq(vida(r, 1, 3), 1, "drone no lugar")
	# alvo com invasor vivo (o drone é o mais perto)
	var lv2 := _lv(["......", "......", ".V....", "..G...", "......", "......"])
	var r2 := resolver(lv2, [_et(1, 1, 2, 3)])
	# V (1,2) dist 1; G (2,3) dist 3, alvo ocupado e não é concorrente
	eq(kinds(r2), ["act", "abduct"], "alvo com invasor: só act e abduct")
	eq(vida(r2, 1, 2), 1, "drone no lugar")
	eq(vida(r2, 2, 3), 2,"quem ocupa o alvo não leva nada")


# ------------------------------------------------------------------ T14

func test_et_tenta_abduzir_tratorzao_e_ele_nao_sai_do_lugar() -> void:
	var lv := _lv(["......", "......", "......", "..R...", "......", "......"])
	var r := resolver(lv, [_et(2, 2, 0, 2)])
	_seq(r, [
		{"kind": "act"},
		{"kind": "abduct", "id": 0, "pos": Vector2i(2, 3), "to": Vector2i(0, 2)},
		{"kind": "firm", "id": 0},
	])
	eq(vida(r, 2, 3), 3, "trator intacto na mesma casa")


# ------------------------------------------------------------------ T15

func test_et_solta_turista_no_fogo_da_mula_e_ele_nao_desliza() -> void:
	var lv := _lv(["...T..", "......", "......", "......", "......", "......"], ["mula"])
	var r := resolver(lv, [g("mula", 0, 4, DIREITA), _et(3, 2, 3, 4)])
	_seq(r, [
		{"kind": "act", "guardian": "mula"},
		{"kind": "fire_trail"},
		{"kind": "act", "guardian": ET},
		{"kind": "abduct", "id": 0, "pos": Vector2i(3, 0), "to": Vector2i(3, 4)},
		{"kind": "drop", "id": 0, "to": Vector2i(3, 4)},
		{"kind": "burn", "id": 0, "dmg": 1, "hp": 1},
	])
	eq(vida(r, 3, 4), 1, "turista parado no fogo, sem deslizar")
	sem_evento(r, "move")


# ------------------------------------------------------------------ T16

func test_et_solta_na_pegada_do_curupira_e_o_invasor_leva_tonto() -> void:
	var lv := _lv(["..L...", "......", "......", "......", "......", "......"], ["curupira"])
	var r := resolver(lv, [g("curupira", 0, 4, DIREITA), _et(2, 2, 2, 4)])
	_seq(r, [
		{"kind": "pegadas"},
		{"kind": "act", "guardian": ET},
		{"kind": "abduct", "id": 0, "to": Vector2i(2, 4)},
		{"kind": "tonto", "id": 0, "dmg": 1, "hp": 0},
		{"kind": "defeat", "id": 0},
	])
	eq(r["win"], true, "vitória")
	sem_evento(r, "drop")


# ------------------------------------------------------------------ T17

func test_et_abduzido_com_escudo_absorve_o_bateu() -> void:
	var lv := _lv(["...GI.", "......", "......", "......", "......", "......"])
	var r := resolver(lv, [_et(3, 2, 4, 0)])
	_seq(r, [
		{"kind": "shield", "id": 0},
		{"kind": "act", "guardian": ET},
		{"kind": "abduct", "id": 0, "pos": Vector2i(3, 0), "to": Vector2i(4, 0)},
		{"kind": "shield_block", "id": 0},
	])
	eq(vida(r, 3, 0), 2, "grileiro sem dano, na origem")
	sem_evento(r, "bump")
	sem_evento(r, "drop")


# ------------------------------------------------------------------ T18

func test_et_poder_2_dobra_o_golpe_da_iara_mas_nao_muda_o_et() -> void:
	var lv := _lv(_mapa_rio("..D..."), ["iara"])
	var r := resolver(lv, [_et(2, 2, 5, 2), g("iara", 5, 3)], 2)
	_seq(r, [
		{"kind": "act", "guardian": ET},
		{"kind": "abduct", "id": 0},
		{"kind": "drop", "id": 0},
		{"kind": "dirty", "id": 0},
		{"kind": "splash", "id": 0},
		{"kind": "act", "guardian": "iara"},
		{"kind": "hit", "id": 0, "dmg": 2, "hp": 0, "source": "iara"},
		{"kind": "defeat", "id": 0},
	])
	eq(r["win"], true, "vitória em Poder 2")


func test_et_poder_3_resolve_igual_ao_poder_1() -> void:
	var lv := _lv(["......", "..G...", "......", "......", "......", "......"])
	var r1 := resolver(lv, [_et(2, 3, 4, 3)], 1)
	var r3 := resolver(lv, [_et(2, 3, 4, 3)], 3)
	eq(str(r3["events"]), str(r1["events"]), "mesmos eventos")
	eq(vida(r3, 4, 3), 2, "sem dano em Poder 3")
	sem_evento(r3, "hit")
	var rd := Rules.resolve(lv, [_et(2, 3, 4, 3)], {ET: 3})
	eq(str(rd["events"]), str(r1["events"]), "Poder por Dictionary também não muda")


# ------------------------------------------------------------------ T19

func test_et_ve_a_casa_nova_de_quem_o_caramelo_empurrou() -> void:
	var lv := _lv(["......", "...L..", "G.....", "......", "......", "......"], ["caramelo"])
	var r := resolver(lv, [g("caramelo", 0, 0, BAIXO), _et(2, 3, 2, 5)])
	# Lenhador id 0 (3,1); Grileiro id 1 (0,2). Latido: G vai para (0,3), a 2 do ET.
	_seq(r, [
		{"kind": "abduct", "id": 1, "pos": Vector2i(0, 3), "to": Vector2i(2, 5)},
		{"kind": "drop", "id": 1, "from": Vector2i(0, 3), "to": Vector2i(2, 5)},
	], ["abduct", "drop"])
	eq(vida(r, 2, 5), 1, "grileiro ferido pelo latido e solto no alvo")
	eq(vida(r, 3, 1), 1, "lenhador ficou")
	# controle: sem o Caramelo o mais perto (empate a 3) é o Lenhador, que vem antes na leitura
	var c := resolver(lv, [_et(2, 3, 2, 5)])
	_seq(c, [{"kind": "abduct", "id": 0, "pos": Vector2i(3, 1)}], ["abduct"])


# ------------------------------------------------------------------ T20

func test_et_alvo_na_casa_do_abduzido_so_abduz() -> void:
	var lv := _lv(["..G...", "......", "......", "......", "......", "......"])
	var r := resolver(lv, [_et(2, 2, 2, 0)])
	eq(kinds(r), ["act", "abduct"], "volta para a mesma casa, sem evento")
	eq(vida(r, 2, 0), 2, "grileiro no lugar")


# ------------------------------------------------------------------ extras

func test_et_dois_ets_agem_na_ordem_e_o_segundo_ve_o_que_o_primeiro_deixou() -> void:
	var lv := _lv(["......", ".G....", "......", "......", "......", "......"], [ET])
	var r := resolver(lv, [_et(1, 3, 3, 3), _et(4, 4, 3, 3)])
	# 1o ET (1,3): G (1,1) a 2 -> solto em (3,3). 2o ET (4,4): G em (3,3) a 2 -> alvo (3,3) é a casa dele.
	_seq(r, [
		{"kind": "act", "cell": Vector2i(1, 3)},
		{"kind": "abduct", "id": 0, "pos": Vector2i(1, 1), "to": Vector2i(3, 3)},
		{"kind": "drop", "id": 0, "to": Vector2i(3, 3)},
		{"kind": "act", "cell": Vector2i(4, 4)},
		{"kind": "abduct", "id": 0, "pos": Vector2i(3, 3), "to": Vector2i(3, 3)},
	])


func test_et_fica_depois_da_mula_e_antes_do_boto_na_ordem_global() -> void:
	var lv := _lv(["......", "......", "......", "......", "......", "......"], ["mula", "boto"])
	var r := resolver(lv, [g("boto", 0, 0), _et(2, 2, 3, 2), g("mula", 4, 5, CIMA)])
	var guardioes := []
	for ev in _evs(r, "act"):
		guardioes.append(ev["guardian"])
	eq(guardioes, ["mula", ET, "boto"], "ordem 1 Mula, 4 ET, 5 Boto")


func test_et_nunca_emite_hit() -> void:
	var lv := _lv(["......", "..G...", "......", "......", "......", "......"])
	for poder in [1, 2, 3]:
		var r := resolver(lv, [_et(2, 3, 2, 1)], poder)
		tem_evento(r, "abduct")
		sem_evento(r, "hit")
		var r2 := resolver(lv, [_et(2, 3, 4, 3)], poder)
		tem_evento(r2, "abduct")
		sem_evento(r2, "hit")


# ------------------------------------------------------------------ solucionador

func test_solve_acha_solucao_com_et_e_o_exemplo_leva_o_alvo() -> void:
	# Lenhador sozinho: o ET o leva para o rio e a Iara afoga.
	var lv := _lv(_mapa_rio("..L..."), ["iara"], {"par": 2})
	var res := Rules.solve(lv, 1)
	ok(int(res["count"]) > 0, "há solução (%s)" % str(res["count"]))
	var ex: Array = res["example"]
	var achou := false
	for p in ex:
		if p["type"] == ET:
			achou = true
			ok(p.has("target"), "o exemplo traz o target do ET")
	ok(achou, "o exemplo usa o ET")
	# a solução do exemplo vence na resolução direta
	if not ex.is_empty():
		eq(resolver(lv, ex)["win"], true, "exemplo vence")


# ------------------------------------------------------------------ contratos do solucionador

## Fase sorteada com Rio, Trilha, Pedra e todos os tipos de invasor.
func _rand_et_level(rng: RandomNumberGenerator, n_enemies: int) -> Dictionary:
	var types := ["lenhador", "grileiro", "turista", "trator", "garimpeiro", "drone", "influencer"]
	var rows := []
	for y in 6:
		var row := ""
		for x in 6:
			var d := rng.randi() % 100
			row += "#" if d < 12 else ("~" if d < 24 else ("=" if d < 34 else "."))
		rows.append(row)
	var enemies := []
	var used := {}
	for n in n_enemies:
		for t in 60:
			var c := Vector2i(rng.randi_range(0, 5), rng.randi_range(0, 5))
			if used.has(c) or rows[c.y][c.x] == "#":
				continue
			used[c] = true
			enemies.append({"type": types[rng.randi() % types.size()], "x": c.x, "y": c.y})
			break
	return {"name": "sorteada et", "map": rows, "enemies": enemies, "hand": [ET], "par": 1, "period": "dia"}


func test_et_contratos_touch_max_dmg_e_so_o_abduzido_muda() -> void:
	# Sorteia o ET com `target` no alcance (RULES 4.13.10): só o abduzido muda (casa, vida,
	# vivo); touch = [casa do abduzido] ou []; nunca mais que 1 de dano; trator e drone: 0.
	ok(Rules._touch.has(ET), "touch_et_varginha existe")
	ok(Rules._max_dmg.has(ET), "max_dmg_et_varginha existe")
	ok(Rules._reach.has(ET), "reach_et_varginha existe")
	if not (Rules._touch.has(ET) and Rules._max_dmg.has(ET) and Rules._reach.has(ET)):
		return
	var rng := RandomNumberGenerator.new()
	rng.seed = 2204
	var checked := 0
	var changed := 0
	var idle := 0
	for k in 400:
		var lv := _rand_et_level(rng, 2 + k % 4)
		var free: Array = []
		for y in 6:
			for x in 6:
				if lv["map"][y][x] != "#":
					free.append(Vector2i(x, y))
		var pw := rng.randi_range(1, 3)
		var st := ResolveState.new(lv, [], pw)
		st.enemies = Rules.new_enemies(lv)
		Rules._run_phase0_enemies(st)
		var taken := {}
		for e in st.enemies:
			if rng.randi() % 3 == 0:
				var c: Vector2i = free[rng.randi_range(0, free.size() - 1)]
				if not taken.has(c):
					e["pos"] = c
			taken[e["pos"]] = true
			e["hp"] = rng.randi_range(1, 3)
			if rng.randi() % 6 == 0:
				e["alive"] = false
		for i in rng.randi_range(0, 3):  # pegadas e fogo só em Mata/Trilha
			var c: Vector2i = free[rng.randi_range(0, free.size() - 1)]
			if Rules.tile(lv, c) != Rules.RIO:
				if rng.randi() % 2 == 0:
					st.pegadas[c] = true
				else:
					st.fogo[c] = true
		var spots: Array = []
		for c in free:
			if not taken.has(c) and Rules._cell_error(lv, ET, c) == "":
				spots.append(c)
		if spots.is_empty():
			continue
		var p := {"type": ET, "cell": spots[rng.randi_range(0, spots.size() - 1)], "dir": 0}
		var zona: Array = Rules._reach_of(lv, {}, p)
		if zona.is_empty():
			continue
		p["target"] = zona[rng.randi_range(0, zona.size() - 1)]
		var view := ResolveState.OccView.new()
		view.cells[p["cell"]] = true
		for i in rng.randi_range(0, 3):
			var c: Vector2i = free[rng.randi_range(0, free.size() - 1)]
			if not taken.has(c):
				view.cells[c] = true
		st.placements = [p]
		st.occ = view
		var touch: Array = Rules._touch[ET].call(st, p)
		eq(view.reads.size(), 0, "touch perguntou a ocupação")
		ok(touch.size() <= 1, "touch tem no máximo a casa do abduzido: %s" % str(touch))
		var before: Array = st.enemies.duplicate(true)
		var reach: Array = Rules._reach_of(lv, view, p)
		eq(reach, zona, "alcance não depende da ocupação")
		Rules._act_with(st, p, reach)
		var where := "ET em %s alvo %s, mapa %s" % [str(p["cell"]), str(p["target"]), str(lv["map"])]
		if touch.is_empty():
			idle += 1
		for i in before.size():
			var b: Dictionary = before[i]
			var a: Dictionary = st.enemies[i]
			if not b["alive"]:
				eq(str(a), str(b), "morto mudou, " + where)
				continue
			var lost: int = int(b["hp"]) - int(a["hp"])
			var cap: int = Rules._max_dmg[ET].call(pw, b["type"])
			ok(cap < 0 or lost <= cap, "perdeu %d > teto %d (%s), %s" % [lost, cap, str(b), where])
			if touch.has(b["pos"]):
				if str(a) != str(b):
					changed += 1
				continue
			checked += 1
			eq(str(a), str(b), "fora do touch mudou: %s -> %s, %s" % [str(b), str(a), where])
		for ev in st.events:
			ok(ev["kind"] != "hit", "o ET não emite hit, " + where)
	ok(checked > 400 and changed > 40 and idle > 10, "casos (%d fora do touch, %d alterados, %d sem alvo)" % [checked, changed, idle])


# ------------------------------------------------------------------ acréscimos (revisão): 4.13.5 escudo e 4.13.10

func test_et_derrota_o_influencer_na_soltura_e_o_escudo_dele_some() -> void:
	# G (id 0) ganha escudo do Influencer I (id 1). ET (4,2): I a 2, G a 3. Alvo (4,5) ocupado
	# por invasor (id 2, a 3): o Influencer leva Bateu (1 de vida), é derrotado e o escudo some.
	var lv := _lv(["...GI.", "......", "......", "......", "......", "......"], [],
		{"enemies": [{"type": "grileiro", "x": 4, "y": 5}]})
	var r := resolver(lv, [_et(4, 2, 4, 5)])
	_seq(r, [
		{"kind": "abduct", "id": 1, "pos": Vector2i(4, 0), "to": Vector2i(4, 5)},
		{"kind": "bump", "id": 1, "dmg": 1, "hp": 0},
		{"kind": "defeat", "id": 1},
		{"kind": "shield_lost", "id": 0},
	], ["abduct", "bump", "defeat", "shield_lost"])
	eq(vida(r, 3, 0), 2, "grileiro segue com 2 de vida, sem o escudo")


func test_et_escudo_absorve_o_queimou_na_soltura_e_o_invasor_entra() -> void:
	# G (id 0) com escudo; fogo da Mula em (3,4); ET (3,2) solta G (a 2) ali.
	var lv := _lv(["...GI.", "......", "......", "......", "......", "......"], ["mula"])
	var r := resolver(lv, [g("mula", 0, 4, DIREITA), _et(3, 2, 3, 4)])
	_seq(r, [
		{"kind": "abduct", "id": 0, "pos": Vector2i(3, 0), "to": Vector2i(3, 4)},
		{"kind": "drop", "id": 0, "from": Vector2i(3, 0), "to": Vector2i(3, 4)},
		{"kind": "shield_block", "id": 0},
	], ["abduct", "shield_block", "drop", "burn", "bump", "tonto"])
	eq(vida(r, 3, 4), 2, "entrou no fogo sem perder vida")
	eq(vida(r, 3, 0), -1, "casa de origem livre")


func test_et_escudo_absorve_o_tonto_na_soltura_e_o_invasor_nao_entra() -> void:
	# G (id 0) com escudo; pegada do Curupira em (2,4); ET (2,2) tenta soltar G (a 2) ali.
	var lv := _lv(["..GI..", "......", "......", "......", "......", "......"], ["curupira"])
	var r := resolver(lv, [g("curupira", 0, 4, DIREITA), _et(2, 2, 2, 4)])
	_seq(r, [
		{"kind": "abduct", "id": 0, "pos": Vector2i(2, 0), "to": Vector2i(2, 4)},
		{"kind": "shield_block", "id": 0},
	], ["abduct", "shield_block", "drop", "tonto", "bump", "burn"])
	eq(vida(r, 2, 0), 2, "ficou na origem, sem dano")
	eq(vida(r, 2, 4), -1, "não entrou na casa com pegada")


func test_et_varginha_nao_esta_em_never_clears() -> void:
	ok(not Rules._never_clears.has(ET), "o ET pode derrubar o último invasor (Bateu/Tonto/Queimou)")
	ok(Rules._never_clears.has("boto"), "controle: o Boto está em never_clears")
