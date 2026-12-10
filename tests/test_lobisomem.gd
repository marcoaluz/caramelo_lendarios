extends "res://tests/base_test.gd"
## Lobisomem (RULES 4.10) e Período (RULES 6). Casos L1-L17 do P13.
## O mapa só tem terreno; os invasores entram por `enemies` (extras) para o `id` ser a ordem
## da lista. Coordenadas (x, y).


func _cs(pares: Array) -> Array:
	var out := []
	for p in pares:
		out.append(Vector2i(p[0], p[1]))
	return out


func _inim(tipo: String, x: int, y: int) -> Dictionary:
	return {"type": tipo, "x": x, "y": y}


## Fase com as linhas dadas em `terreno` (as outras são Mata).
func _lv(terreno: Dictionary, invasores: Array, mao: Array = ["lobisomem"], periodo: String = "dia") -> Dictionary:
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
	return Rules.resolve(lv, posicoes, poder)  # sem o resolver() da base: o Poder pode ser Dictionary


## Compara a lista completa de eventos com `esperado` (só os campos citados são conferidos).
func _seq(r: Dictionary, esperado: Array, rotulo: String = "") -> void:
	var evs: Array = r["events"]
	eq(evs.size(), esperado.size(), "%s quantidade de eventos (vieram %s)" % [rotulo, str(kinds(r))])
	for i in mini(evs.size(), esperado.size()):
		var ex: Dictionary = esperado[i]
		var ev: Dictionary = evs[i]
		for k in ex:
			eq(ev.get(k), ex[k], "%s evento %d (%s) campo %s" % [rotulo, i, str(ex["kind"]), k])


## `act` do Lobisomem; `cells` em pares [x, y].
func _act(x: int, y: int, cells: Array) -> Dictionary:
	return {"kind": "act", "guardian": "lobisomem", "cell": Vector2i(x, y), "cells": _cs(cells)}


func _hit(id: int, dmg: int, hp: int, fonte: String = "lobisomem") -> Dictionary:
	return {"kind": "hit", "id": id, "dmg": dmg, "hp": hp, "source": fonte}


func _defeat(id: int) -> Dictionary:
	return {"kind": "defeat", "id": id}


func _vizinhas_de(x: int, y: int) -> Array:
	return [[x - 1, y - 1], [x, y - 1], [x + 1, y - 1], [x - 1, y], [x + 1, y], [x - 1, y + 1], [x, y + 1], [x + 1, y + 1]]


## Nenhum evento cita o invasor `id`.
func _sem_eventos_do(r: Dictionary, id: int, rotulo: String = "") -> void:
	for ev in r["events"]:
		ok(ev.get("id", -1) != id, "%s não esperava evento do invasor %d (veio %s)" % [rotulo, id, str(ev["kind"])])


func _oito_grileiros() -> Array:
	var out := []
	for c in _vizinhas_de(2, 2):
		out.append(_inim("grileiro", c[0], c[1]))
	return out


# ---------------------------------------------------------------- L1-L3: alcance e dano

## L1 dia: as 8 vizinhas levam P, em ordem de leitura, ninguém cai
func test_lobisomem_de_dia_acerta_as_oito_vizinhas_em_ordem_de_leitura() -> void:
	var inv := _oito_grileiros()
	inv.append(_inim("lenhador", 4, 4))
	var r := _res(_lv({}, inv), [g("lobisomem", 2, 2)])
	var esperado: Array = [_act(2, 2, _vizinhas_de(2, 2))]
	for id in 8:
		esperado.append(_hit(id, 1, 1))
	_seq(r, esperado, "L1")
	sem_evento(r, "defeat")
	_sem_eventos_do(r, 8, "L1 lenhador a 2 casas")
	eq(r["win"], false, "L1 ainda há invasores")


## L2 noite: dano triplo derruba os 8 grileiros
func test_lobisomem_de_noite_bate_triplo() -> void:
	var r := _res(_lv({}, _oito_grileiros(), ["lobisomem"], "noite"), [g("lobisomem", 2, 2)])
	var esperado: Array = [_act(2, 2, _vizinhas_de(2, 2))]
	for id in 8:
		esperado.append(_hit(id, 3, 0))
		esperado.append(_defeat(id))
	_seq(r, esperado, "L2")
	eq(r["win"], true, "L2 vence")


## L3a canto: só 3 vizinhas
func test_lobisomem_no_canto_tem_tres_vizinhas() -> void:
	var inv := [_inim("lenhador", 1, 0), _inim("lenhador", 0, 1), _inim("lenhador", 1, 1), _inim("grileiro", 2, 2)]
	var r := _res(_lv({}, inv), [g("lobisomem", 0, 0)])
	_seq(r, [
		_act(0, 0, [[1, 0], [0, 1], [1, 1]]),
		_hit(0, 1, 0), _defeat(0),
		_hit(1, 1, 0), _defeat(1),
		_hit(2, 1, 0), _defeat(2),
	], "L3a")
	eq(vida(r, 2, 2), 2, "L3a grileiro a 2 casas intacto")
	eq(r["win"], false, "L3a grileiro vivo")


## L3b borda: 5 vizinhas no alcance, sem invasores só o act
func test_lobisomem_na_borda_tem_cinco_vizinhas_e_sem_invasor_so_o_act() -> void:
	var r := _res(_lv({}, []), [g("lobisomem", 0, 3)])
	_seq(r, [_act(0, 3, [[0, 2], [1, 2], [1, 3], [0, 4], [1, 4]])], "L3b")


# ---------------------------------------------------------------- L4-L5: quem não é acertado

## L4 noite: o drone não leva golpe, nem triplo
func test_lobisomem_nao_acerta_drone_nem_de_noite() -> void:
	var inv := [_inim("grileiro", 1, 2), _inim("drone", 3, 2)]
	var r := _res(_lv({}, inv, ["lobisomem"], "noite"), [g("lobisomem", 2, 2)])
	_seq(r, [
		_act(2, 2, _vizinhas_de(2, 2)),
		_hit(0, 3, 0), _defeat(0),
	], "L4")
	_sem_eventos_do(r, 1, "L4 drone")
	eq(r["win"], false, "L4 o drone segue vivo")


## L5 guardião vizinho não é ferido; entra no alcance
func test_lobisomem_nao_fere_guardiao_vizinho() -> void:
	var inv := [_inim("lenhador", 2, 1)]
	var r := _res(_lv({}, inv, ["lobisomem", "saci"]), [g("lobisomem", 2, 2), g("saci", 3, 3)])
	var acts := []
	for ev in r["events"]:
		if ev["kind"] == "act":
			acts.append(ev)
	eq(acts.size(), 2, "L5 dois act")
	if acts.size() == 2:
		eq(acts[0]["guardian"], "saci", "L5 Saci age primeiro")
		eq(acts[1]["guardian"], "lobisomem", "L5 Lobisomem depois")
		ok(acts[1]["cells"].has(Vector2i(3, 3)), "L5 a casa do Saci está no alcance")
	var hits := []
	for ev in r["events"]:
		if ev["kind"] == "hit":
			hits.append(ev)
	eq(hits.size(), 1, "L5 um único hit")
	if hits.size() == 1:
		eq(hits[0]["id"], 0, "L5 no lenhador")
		eq(hits[0]["source"], "lobisomem", "L5 pelo Lobisomem")
	eq(kinds(r).count("defeat"), 1, "L5 um defeat")
	eq(r["win"], true, "L5 vence")


# ---------------------------------------------------------------- L6-L7: ordem e Poder

## L6 ordem 10 depois da Iara: o trator afogado (hp 1) leva o golpe na casa dele
func test_lobisomem_age_depois_da_iara_e_acerta_quem_ela_feriu() -> void:
	var lv := _lv({2: "..~...", 4: "....~."}, [_inim("trator", 2, 2)], ["lobisomem", "iara"])
	var r := _res(lv, [g("lobisomem", 1, 1), g("iara", 4, 4)])
	_seq(r, [
		{"kind": "act", "guardian": "iara"},
		{"kind": "drown", "id": 0, "dmg": 2, "hp": 1},
		_act(1, 1, _vizinhas_de(1, 1)),
		_hit(0, 1, 0), _defeat(0),
	], "L6")
	eq(r["win"], true, "L6 vence com os dois")
	# contraprova: só o Lobisomem
	var solo := _res(_lv({2: "..~...", 4: "....~."}, [_inim("trator", 2, 2)]), [g("lobisomem", 1, 1)])
	_seq(solo, [
		_act(1, 1, _vizinhas_de(1, 1)),
		_hit(0, 1, 2),
	], "L6 só ele")
	eq(solo["win"], false, "L6 sozinho não vence")


## L7 Poder por id: Lobisomem 2 (noite = 6), Saci 1
func test_lobisomem_poder_por_id_e_noite() -> void:
	var inv := [_inim("trator", 2, 3), _inim("lenhador", 4, 4)]
	var poder := {"lobisomem": 2, "saci": 1}
	var pos := [g("lobisomem", 2, 2), g("saci", 5, 5)]
	var noite := _res(_lv({}, inv, ["lobisomem", "saci"], "noite"), pos, poder)
	_seq(noite, [
		{"kind": "act", "guardian": "saci"},
		_hit(1, 1, 0, "saci"), _defeat(1),
		_act(2, 2, _vizinhas_de(2, 2)),
		_hit(0, 6, 0), _defeat(0),
	], "L7 noite")
	eq(noite["win"], true, "L7 noite vence")
	var dia := _res(_lv({}, inv, ["lobisomem", "saci"], "dia"), pos, poder)
	var hits := []
	for ev in dia["events"]:
		if ev["kind"] == "hit" and ev["source"] == "lobisomem":
			hits.append(ev)
	eq(hits.size(), 1, "L7 dia: um golpe do Lobisomem")
	if hits.size() == 1:
		eq(hits[0]["dmg"], 2, "L7 dia: dano 2")
		eq(hits[0]["hp"], 1, "L7 dia: trator fica com 1")
	eq(dia["win"], false, "L7 dia não vence")


# ---------------------------------------------------------------- L9: o período só muda o Lobisomem

## Mesma fase e mesmo posicionamento sem Lobisomem: dia, noite e sem a chave dão o mesmo.
func _periodo_nao_muda(lv0: Dictionary, rotulo: String) -> Array:
	var ex: Array = Rules.solve(lv0, 1, 99, 1)["example"]
	ok(not ex.is_empty(), "%s tem solução de exemplo" % rotulo)
	var dia := lv0.duplicate(true)
	dia["period"] = "dia"
	var noite := lv0.duplicate(true)
	noite["period"] = "noite"
	var sem := lv0.duplicate(true)
	sem.erase("period")
	var rd := resolver(dia, ex)
	var rn := resolver(noite, ex)
	var rs := resolver(sem, ex)
	eq(rd["win"], true, "%s vence de dia" % rotulo)
	eq(str(rn["events"]), str(rd["events"]), "%s eventos de noite = de dia" % rotulo)
	eq(rn["win"], rd["win"], "%s resultado de noite = de dia" % rotulo)
	eq(str(rs["events"]), str(rd["events"]), "%s sem a chave = dia" % rotulo)
	eq(rs["win"], rd["win"], "%s resultado sem a chave = dia" % rotulo)
	return ex


func test_periodo_nao_muda_outros_guardioes_prototipo() -> void:
	for id in ["p01", "p05", "p08", "p10"]:
		_periodo_nao_muda(LevelLoader.load_file(id), id)


func test_periodo_nao_muda_iara_cobra_galafuz_boto_cap2() -> void:
	# c2-20: Iara e Cobra; c2-15: Cobra e Galafuz; c2-10: Iara e Boto; c2-18: Cobra e Boto.
	var usados := {}
	for id in ["c2-20", "c2-15", "c2-10", "c2-18"]:
		var lv := LevelLoader.load_file(id)
		ok(not lv.has("error"), "%s carrega" % id)
		if not lv.has("error"):
			for p in _periodo_nao_muda(lv, id):
				usados[p["type"]] = true
	# Se uma fase mudar de mão, a cobertura não pode sumir em silêncio.
	for gid in ["iara", "cobra", "galafuz", "boto"]:
		ok(usados.has(gid), "nenhuma solução de exemplo usa %s" % gid)


# ---------------------------------------------------------------- L10-L11: terreno, tipos, escudo

## L10 terreno e tipos: Pedra fora do alcance; trilha, rio limpo, rio sujo e mata não mudam nada
func test_lobisomem_acerta_em_trilha_e_rio_sem_mover_nem_afogar() -> void:
	var terreno := {1: ".#=~..", 3: ".~...."}
	var inv := [_inim("turista", 2, 1), _inim("trator", 3, 1), _inim("garimpeiro", 1, 3), _inim("grileiro", 3, 3)]
	var r := _res(_lv(terreno, inv), [g("lobisomem", 2, 2)])
	_seq(r, [
		{"kind": "dirty", "id": 2, "cells": _cs([[1, 3]])},
		_act(2, 2, [[2, 1], [3, 1], [1, 2], [3, 2], [1, 3], [2, 3], [3, 3]]),
		_hit(0, 1, 1), _hit(1, 1, 2), _hit(2, 1, 1), _hit(3, 1, 1),
	], "L10")
	for k in ["move", "firm", "splash", "drown", "bump", "defeat"]:
		sem_evento(r, k)
	eq(r["win"], false, "L10 ninguém caiu")


## L11a dia: o Influencer cai antes do Grileiro (leitura); o escudo some antes da vez dele
func test_lobisomem_derruba_influencer_e_o_escudo_some_antes_da_vizinha_seguinte() -> void:
	var inv := [_inim("influencer", 2, 1), _inim("grileiro", 3, 1)]
	var r := _res(_lv({}, inv), [g("lobisomem", 2, 2)])
	_seq(r, [
		{"kind": "shield", "id": 1},
		_act(2, 2, _vizinhas_de(2, 2)),
		_hit(0, 1, 0), _defeat(0),
		{"kind": "shield_lost", "id": 1},
		_hit(1, 1, 1),
	], "L11a")
	eq(r["win"], false, "L11a grileiro vivo")


## L11b dia: o Grileiro vem antes na leitura, o escudo absorve o golpe todo (dano 1)
func test_lobisomem_de_dia_e_absorvido_pelo_escudo() -> void:
	var inv := [_inim("influencer", 2, 1), _inim("grileiro", 1, 1)]
	var r := _res(_lv({}, inv), [g("lobisomem", 2, 2)])
	_seq(r, [
		{"kind": "shield", "id": 1},
		_act(2, 2, _vizinhas_de(2, 2)),
		{"kind": "shield_block", "id": 1},
		_hit(0, 1, 0), _defeat(0),
	], "L11b")
	sem_evento(r, "shield_lost")
	eq(vida(r, 1, 1), 2, "L11b grileiro com a vida inteira")
	eq(r["win"], false, "L11b grileiro vivo")


## L11c noite: o escudo absorve 1 do golpe triplo (leva 2) e nada mais
func test_lobisomem_de_noite_o_escudo_absorve_so_um() -> void:
	var inv := [_inim("influencer", 2, 1), _inim("grileiro", 1, 1)]
	var r := _res(_lv({}, inv, ["lobisomem"], "noite"), [g("lobisomem", 2, 2)])
	_seq(r, [
		{"kind": "shield", "id": 1},
		_act(2, 2, _vizinhas_de(2, 2)),
		{"kind": "shield_block", "id": 1},
		_hit(1, 2, 0), _defeat(1),
		_hit(0, 3, 0), _defeat(0),
	], "L11c")
	eq(r["win"], true, "L11c vence")


# ---------------------------------------------------------------- L12-L15: combos

## L12 depois do Caramelo: o empurrado é acertado na casa nova
func test_lobisomem_acerta_quem_o_caramelo_empurrou_para_perto() -> void:
	var lv := _lv({}, [_inim("grileiro", 2, 4)], ["caramelo", "lobisomem"])
	var r := _res(lv, [g("caramelo", 0, 4, DIREITA), g("lobisomem", 4, 3)])
	_seq(r, [
		{"kind": "act", "guardian": "caramelo"},
		_hit(0, 1, 1, "caramelo"),
		{"kind": "move", "id": 0, "from": Vector2i(2, 4), "to": Vector2i(3, 4)},
		_act(4, 3, _vizinhas_de(4, 3)),
		_hit(0, 1, 0), _defeat(0),
	], "L12")
	eq(r["win"], true, "L12 vence")
	# contraprova: sem o Caramelo o grileiro está a 2 casas
	var solo := _res(_lv({}, [_inim("grileiro", 2, 4)]), [g("lobisomem", 4, 3)])
	_seq(solo, [_act(4, 3, _vizinhas_de(4, 3))], "L12 sem Caramelo")


## L13 quem o Saci derrotou antes sai do grid: nada em (1,1)
func test_lobisomem_nao_ve_quem_o_saci_ja_derrotou() -> void:
	var inv := [_inim("lenhador", 1, 1), _inim("grileiro", 3, 2)]
	var r := _res(_lv({}, inv, ["saci", "lobisomem"]), [g("saci", 0, 0), g("lobisomem", 2, 1)])
	_seq(r, [
		{"kind": "act", "guardian": "saci"},
		_hit(0, 1, 0, "saci"), _defeat(0),
		_act(2, 1, _vizinhas_de(2, 1)),
		_hit(1, 1, 1),
	], "L13")
	eq(r["win"], false, "L13 grileiro vivo")


## L14 noite: Saci tira o drone, Lobisomem derruba o trator (3) e o grileiro (2)
func test_lobisomem_de_noite_com_saci_vence_e_de_dia_nao() -> void:
	var inv := [_inim("drone", 4, 4), _inim("trator", 1, 2), _inim("grileiro", 2, 3)]
	var pos := [g("saci", 5, 5), g("lobisomem", 2, 2)]
	var noite := _res(_lv({}, inv, ["saci", "lobisomem"], "noite"), pos)
	_seq(noite, [
		{"kind": "act", "guardian": "saci"},
		_hit(0, 1, 0, "saci"), _defeat(0),
		_act(2, 2, _vizinhas_de(2, 2)),
		_hit(1, 3, 0), _defeat(1),
		_hit(2, 3, 0), _defeat(2),
	], "L14 noite")
	eq(noite["win"], true, "L14 noite vence com 2")
	var dia := _res(_lv({}, inv, ["saci", "lobisomem"], "dia"), pos)
	eq(dia["win"], false, "L14 de dia não vence")


## L15 dois Lobisomens: agem um depois do outro e não se acertam
func test_dois_lobisomens_agem_em_sequencia_e_nao_se_acertam() -> void:
	var lv := _lv({}, [_inim("grileiro", 3, 2)], ["lobisomem", "lobisomem"])
	var r := _res(lv, [g("lobisomem", 2, 2), g("lobisomem", 3, 3)])
	_seq(r, [
		_act(2, 2, _vizinhas_de(2, 2)),
		_hit(0, 1, 1),
		_act(3, 3, _vizinhas_de(3, 3)),
		_hit(0, 1, 0), _defeat(0),
	], "L15")
	eq(r["win"], true, "L15 vence")


# ---------------------------------------------------------------- L16-L17: posicionamento e contrato

## L16 só em Mata
func test_lobisomem_so_fica_em_mata() -> void:
	var lv := _lv({1: ".~#=.."}, [_inim("lenhador", 5, 5)])
	eq(Rules.placement_error(lv, [], "lobisomem", Vector2i(1, 1)), "Só a Iara fica no rio.", "rio")
	eq(Rules.placement_error(lv, [], "lobisomem", Vector2i(3, 1)), "Trilha não dá para ocupar.", "trilha")
	eq(Rules.placement_error(lv, [], "lobisomem", Vector2i(2, 1)), "Pedra não dá para ocupar.", "pedra")
	eq(Rules.placement_error(lv, [], "lobisomem", Vector2i(0, 1)), "", "mata")


## L17 teto de dano do solucionador: 3 x Poder no terrestre, 0 no drone, em qualquer período
func test_max_dmg_lobisomem_e_tres_vezes_o_poder_e_zero_no_drone() -> void:
	ok(Rules._order.has("lobisomem"), "Lobisomem habilitado e age (Rules._order: %s)" % str(Rules._order))
	ok(Rules._max_dmg.has("lobisomem"), "max_dmg_lobisomem registrado")
	ok(Rules._reach.has("lobisomem"), "reach_lobisomem registrado")
	if not Rules._max_dmg.has("lobisomem"):
		return
	var fn: Callable = Rules._max_dmg["lobisomem"]
	eq(fn.call(1, "grileiro"), 3, "Poder 1, grileiro")
	eq(fn.call(2, "trator"), 6, "Poder 2, trator")
	eq(fn.call(3, "drone"), 0, "drone nunca leva")
	eq(fn.call(1, "lenhador"), 3, "Poder 1, lenhador")
