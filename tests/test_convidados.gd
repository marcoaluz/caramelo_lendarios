extends "res://tests/base_test.gd"
## Cuca (RULES 4.14), Caipora (4.15) e Boi-bumbá na alternativa B, "Roda do boi" (4.16.16): os casos de
## exemplo da RULES, a função Rules.dancers e o solucionador contra a busca direta.
## Peças por função: K Cuca, P Caipora, B Boi; `inv` põe invasores na ordem da lista (= id).

const Actions = preload("res://scripts/rules/actions.gd")
const Guardians = preload("res://scripts/data/guardians.gd")

const NOMES := {"T": "trator", "U": "turista", "G": "garimpeiro", "I": "influencer", "D": "drone",
	"L": "lenhador", "R": "grileiro"}


## Fase vazia com os terrenos dados e os invasores `inv` = [[letra, x, y], ...] na ordem do id.
func _lv(inv: Array, rio: Array = [], pedra: Array = [], extras: Dictionary = {}) -> Dictionary:
	var mapa := []
	for y in 6:
		var linha := ""
		for x in 6:
			linha += "~" if [x, y] in rio else ("#" if [x, y] in pedra else ".")
		mapa.append(linha)
	var inimigos := []
	for i in inv:
		inimigos.append({"type": NOMES[i[0]], "x": i[1], "y": i[2]})
	return {"name": "teste", "map": mapa, "enemies": inimigos, "hand": extras.get("hand", []),
		"par": 1, "period": extras.get("period", "dia")}


func _k(x: int, y: int) -> Dictionary: return g("cuca", x, y)
func _p(x: int, y: int) -> Dictionary: return g("caipora", x, y)
func _b(x: int, y: int) -> Dictionary: return g("boi_bumba", x, y)
func _c(x: int, y: int, dir: int) -> Dictionary: return g("caramelo", x, y, dir)
func _s(x: int, y: int) -> Dictionary: return g("saci", x, y)


func _et(x: int, y: int, tx: int, ty: int) -> Dictionary:
	var d := g("et_varginha", x, y)
	d["target"] = Vector2i(tx, ty)
	return d


## Eventos em texto curto: "frog 0", "hit 0 1", "act cuca", "mark 0", "dance 2"...
func _t(r: Dictionary) -> Array:
	var out := []
	for ev in r["events"]:
		var k: String = ev["kind"]
		match k:
			"act": out.append("act " + str(ev["guardian"]))
			"hit", "drown", "bump", "tonto", "burn": out.append("%s %d %d" % [k, ev["id"], ev["dmg"]])
			"dance": out.append("dance %d" % (ev["cells"] as Array).size())
			"move", "pull", "drop": out.append("%s %d %d,%d" % [k, ev["id"], ev["to"].x, ev["to"].y])
			"dirty", "fire_trail", "pegadas", "blaze": out.append(k)
			_: out.append("%s %d" % [k, ev.get("id", -9)])
	return out


func _confere(lv: Dictionary, pos: Array, eventos: Array, venceu: bool, nome: String, poder := 1) -> Dictionary:
	var r := resolver(lv, pos, poder)
	eq(_t(r), eventos, nome + ": eventos")
	eq(r["win"], venceu, nome + ": vitória")
	return r


func _hp(r: Dictionary, id: int) -> int:
	return maxi(0, int(r["enemies"][id]["hp"]))


# ------------------------------------------------------------------ Cuca (4.14.15)

func test_cuca_01_trator_sapo_bate_na_pedra() -> void:
	var lv := _lv([["T", 3, 2]], [], [[4, 2]])
	var r := _confere(lv, [_c(0, 2, 1), _k(2, 4)],
		["act cuca", "frog 0", "act caramelo", "hit 0 1", "bump 0 1"], false, "básico")
	eq(_hp(r, 0), 1, "sobra 1")
	eq(r["events"][1], {"kind": "frog", "id": 0, "pos": Vector2i(3, 2), "cell": Vector2i(2, 4)}, "campos do frog")
	_confere(lv, [_c(0, 2, 1)], ["act caramelo", "hit 0 1", "firm 0"], false, "sem a Cuca")


func test_cuca_02_pedra_so_sai_da_zona_e_drone_sapo_apanha() -> void:
	var lv := _lv([["D", 2, 0]], [], [[1, 0]])
	var r := _confere(lv, [_k(0, 0), g("lobisomem", 3, 1)],
		["act cuca", "frog 0", "act lobisomem", "hit 0 1", "defeat 0"], true, "drone sapo")
	eq((r["events"][0]["cells"] as Array).size(), 8, "zona do canto sem a pedra")
	ok(not resolver(lv, [g("lobisomem", 3, 1)])["win"], "sem a Cuca o Lobisomem não acerta o drone")


func test_cuca_03_turista_sapo_nao_desliza() -> void:
	var lv := _lv([["U", 3, 3]])
	_confere(lv, [_c(2, 3, 1), _k(1, 4)],
		["act cuca", "frog 0", "act caramelo", "hit 0 1", "move 0 4,3"], false, "turista sapo")
	ok(resolver(lv, [_c(2, 3, 1)])["win"], "sem a Cuca ele desliza até a borda e cai")


func test_cuca_04_borda_e_limite_de_3() -> void:
	var lv := _lv([["D", 3, 1], ["T", 1, 2]])
	var r := _confere(lv, [_k(0, 0)], ["act cuca", "frog 1"], false, "limite")
	eq(r["events"][0]["cells"], [Vector2i(1, 0), Vector2i(2, 0), Vector2i(3, 0), Vector2i(0, 1), Vector2i(1, 1),
		Vector2i(2, 1), Vector2i(0, 2), Vector2i(1, 2), Vector2i(0, 3)], "zona em ordem de leitura")


func test_cuca_05_drone_sapo_no_rio_e_afogado() -> void:
	var lv := _lv([["D", 4, 2]], [[4, 1], [4, 2], [4, 3]])
	_confere(lv, [g("iara", 4, 1), _k(2, 3)],
		["act cuca", "frog 0", "act iara", "drown 0 2", "defeat 0"], true, "drone afogado")
	ok(not resolver(lv, [g("iara", 4, 1)])["win"], "sem a Cuca a Iara ignora o drone")


func test_cuca_06_garimpeiro_sapo_nao_suja() -> void:
	var lv := _lv([["G", 1, 1]], [[4, 1], [4, 2], [4, 3]])
	_confere(lv, [g("iara", 4, 1), _k(0, 2), _et(2, 3, 4, 2)],
		["act cuca", "frog 0", "act et_varginha", "abduct 0", "drop 0 4,2", "splash 0", "act iara", "drown 0 2",
			"defeat 0"], true, "garimpeiro sapo")
	var r := _confere(lv, [g("iara", 4, 1), _et(2, 3, 4, 2)],
		["act et_varginha", "abduct 0", "drop 0 4,2", "dirty", "splash 0", "act iara", "hit 0 1"], false, "sem a Cuca")
	eq(_hp(r, 0), 1, "sem a Cuca sobra 1")


func test_cuca_07_influencer_sapo_desfaz_os_escudos() -> void:
	var lv := _lv([["I", 2, 2], ["L", 2, 1], ["R", 3, 2]])
	var pos := [g("lobisomem", 3, 1), _k(0, 3), g("mae_de_ouro", 5, 4)]
	_confere(lv, pos, ["shield 1", "shield 2", "act cuca", "frog 0", "shield_lost 1", "shield_lost 2",
		"act lobisomem", "hit 1 1", "defeat 1", "hit 0 1", "defeat 0", "hit 2 1",
		"act mae_de_ouro", "hit 2 1", "defeat 2", "gold 2"], true, "influencer sapo")
	ok(not resolver(lv, [pos[0], pos[2]])["win"], "sem a Cuca sobra o Lenhador")


func test_cuca_08_caramelo_empurra_e_iara_afoga() -> void:
	var lv := _lv([["T", 1, 2]], [[2, 2], [2, 3], [2, 4]])
	_confere(lv, [_k(1, 0), _c(0, 2, 1), g("iara", 2, 4)],
		["act cuca", "frog 0", "act caramelo", "hit 0 1", "move 0 2,2", "splash 0", "act iara", "drown 0 2",
			"defeat 0"], true, "combo do rio")
	ok(not resolver(lv, [_c(0, 2, 1), g("iara", 2, 4)])["win"], "sem a Cuca ele é firme")


func test_cuca_09_poder_2_nao_muda_o_feitico() -> void:
	var lv := _lv([["T", 3, 2]], [], [[4, 2]])
	_confere(lv, [_c(0, 2, 1), _k(2, 4)],
		["act cuca", "frog 0", "act caramelo", "hit 0 2", "bump 0 1", "defeat 0"], true, "poder 2", 2)


func test_cuca_10_empate_por_leitura_e_comuns_ignorados() -> void:
	var lv := _lv([["L", 2, 1], ["U", 4, 2], ["D", 2, 4]])
	_confere(lv, [_k(2, 2)], ["act cuca", "frog 1"], false, "empate")


func test_cuca_11_trator_sapo_queima_no_fogo_da_mula() -> void:
	var lv := _lv([["T", 2, 2]])
	var r := _confere(lv, [_k(1, 0), _c(0, 2, 1), g("mula", 3, 5, 0)],
		["act cuca", "frog 0", "act mula", "fire_trail", "act caramelo", "hit 0 1", "move 0 3,2", "burn 0 1"], false, "fogo")
	eq(_hp(r, 0), 1, "vida 1")


func test_cuca_12_sem_candidato_so_age() -> void:
	_confere(_lv([["R", 3, 2], ["L", 2, 3]]), [_k(2, 2)], ["act cuca"], false, "sem candidato")


func test_cuca_13_duas_cucas_na_ordem_dos_posicionamentos() -> void:
	var lv := _lv([["T", 1, 1], ["U", 1, 2]])
	_confere(lv, [_k(0, 0), _k(2, 1)], ["act cuca", "frog 0", "act cuca", "frog 1"], false, "duas")
	var r := resolver(lv, [_k(2, 1), _k(0, 0)])
	eq([r["events"][1]["id"], r["events"][1]["cell"]], [0, Vector2i(2, 1)], "a primeira pega o mais perto")
	eq([r["events"][3]["id"], r["events"][3]["cell"]], [1, Vector2i(0, 0)], "a segunda fica com o outro")


func test_cuca_14_cobra_puxa_o_trator_sapo() -> void:
	var rio := []
	for y in 6:
		rio.append([3, y])
	var lv := _lv([["T", 2, 2]], rio)
	var r := _confere(lv, [_k(0, 2), g("cobra", 3, 4)],
		["act cuca", "frog 0", "act cobra", "pull 0 3,2", "splash 0", "hit 0 1"], false, "puxão")
	eq(_hp(r, 0), 2, "aperto tira 1")


# ------------------------------------------------------------------ Caipora (4.15.15)

func test_caipora_01_golpe_no_marcado_vale_mais_1() -> void:
	var lv := _lv([["T", 3, 2]])
	var r := _confere(lv, [_c(0, 2, 1), _p(3, 3), _s(1, 4)],
		["mark 0", "act caramelo", "hit 0 2", "firm 0", "act saci", "hit 0 2", "defeat 0"], true, "básico")
	eq(r["events"][0], {"kind": "mark", "id": 0, "pos": Vector2i(3, 2), "cell": Vector2i(3, 3)}, "campos do mark")
	ok(not resolver(lv, [_c(0, 2, 1), _s(1, 4)])["win"], "sem a Caipora sobra 1")


func test_caipora_02_maior_vida_vence_a_distancia_e_drone_nunca() -> void:
	_confere(_lv([["D", 3, 2], ["L", 2, 3], ["T", 4, 3]]), [_p(2, 2)], ["mark 2"], false, "maior vida")


func test_caipora_03_escudo_absorve_1_do_total() -> void:
	var lv := _lv([["I", 1, 1], ["T", 2, 1]])
	_confere(lv, [_s(4, 3), _p(2, 4)], ["shield 1", "mark 1", "act saci", "shield_block 1", "hit 1 1"], false, "escudo")
	_confere(lv, [_s(4, 3)], ["shield 1", "act saci", "shield_block 1"], false, "sem a Caipora")


func test_caipora_04_empate_vida_distancia_leitura() -> void:
	_confere(_lv([["R", 2, 0], ["U", 0, 2], ["G", 5, 2], ["L", 2, 3]]), [_p(2, 2)], ["mark 0"], false, "empate")


func test_caipora_05_pedra_nao_bloqueia() -> void:
	var lv := _lv([["T", 2, 0]], [], [[1, 0]])
	eq(_hp(resolver(lv, [_p(0, 0), _s(1, 1)]), 0), 1, "2 de dano")
	eq(_hp(resolver(lv, [_s(1, 1)]), 0), 2, "sem ela, 1 de dano")


func test_caipora_06_borda_e_sem_alvo() -> void:
	_confere(_lv([["T", 3, 1], ["L", 0, 3]]), [_p(0, 0)], ["mark 1"], false, "fora da zona")
	var r := _confere(_lv([["T", 5, 5]]), [_p(0, 0)], ["mark -1"], false, "sem alvo")
	eq(r["events"][0]["pos"], Vector2i(0, 0), "sem alvo, pos = casa dela")


func test_caipora_07_afogado_com_mais_1() -> void:
	var lv := _lv([["T", 3, 3]], [[3, 1], [3, 2], [3, 3]])
	_confere(lv, [g("iara", 3, 1), _p(1, 3)], ["mark 0", "act iara", "drown 0 3", "defeat 0"], true, "afogado")
	eq(_hp(resolver(lv, [g("iara", 3, 1)]), 0), 1, "sem ela sobra 1")


func test_caipora_08_mae_de_ouro_escolhe_pela_vida() -> void:
	var lv := _lv([["R", 3, 3]])
	_confere(lv, [g("mae_de_ouro", 2, 2), _p(0, 3)], ["mark 0", "act mae_de_ouro"], false, "poder 1")
	_confere(lv, [g("mae_de_ouro", 2, 2), _p(0, 3)],
		["mark 0", "act mae_de_ouro", "hit 0 3", "defeat 0", "gold 0"], true, "poder 2", 2)


func test_caipora_09_combo_com_a_cuca_no_rio() -> void:
	var lv := _lv([["T", 2, 2]], [[3, 2], [3, 3], [3, 4]])
	var pos := [_k(2, 0), _c(0, 2, 1), _p(1, 3), g("galafuz", 3, 4)]
	_confere(lv, pos, ["mark 0", "act cuca", "frog 0", "act caramelo", "hit 0 2", "move 0 3,2", "splash 0",
		"act galafuz", "hit 0 2", "defeat 0"], true, "combo")
	ok(not resolver(lv, [pos[0], pos[1], pos[3]])["win"], "sem a Caipora")
	ok(not resolver(lv, [pos[1], pos[2], pos[3]])["win"], "sem a Cuca")


func test_caipora_10_dano_de_ambiente_continua_1() -> void:
	var lv := _lv([["T", 3, 2]], [], [[4, 2]])
	_confere(lv, [_c(0, 2, 1), _k(2, 4), _p(3, 3)],
		["mark 0", "act cuca", "frog 0", "act caramelo", "hit 0 2", "bump 0 1", "defeat 0"], true, "ambiente")


func test_caipora_11_duas_caiporas_nao_acumulam() -> void:
	var r := _confere(_lv([["T", 1, 1], ["R", 1, 2]]), [_p(0, 0), _p(2, 1)], ["mark 0", "mark 1"], false, "duas")
	eq([r["events"][0]["cell"], r["events"][1]["cell"]], [Vector2i(0, 0), Vector2i(2, 1)], "uma marca de cada")


# ------------------------------------------------------------------ Boi-bumbá (4.16.16.10)

func test_boi_01_saci_par_fere_2() -> void:
	var lv := _lv([["R", 0, 0]])
	var r := _confere(lv, [_b(2, 2), _s(1, 1)], ["dance 1", "act saci", "hit 0 2", "defeat 0"], true, "básico")
	eq(r["events"][0], {"kind": "dance", "cell": Vector2i(2, 2), "cells": [Vector2i(1, 1)]}, "campos do dance")
	eq(_hp(resolver(lv, [_s(1, 1)]), 0), 1, "sem o Boi")


func test_boi_02_pedra_nao_bloqueia_e_sai_do_alcance() -> void:
	var lv := _lv([["T", 2, 0]], [], [[2, 1], [1, 2], [3, 3]])
	eq(Rules.reach_cells(lv, [_b(2, 2)], _b(2, 2)), [Vector2i(1, 1), Vector2i(3, 1), Vector2i(1, 3)], "alcance")
	eq(_hp(resolver(lv, [_b(2, 2), _s(1, 1)]), 0), 1, "2 de dano")


func test_boi_03_a_2_na_diagonal_nao_e_par() -> void:
	var lv := _lv([["R", 3, 1], ["U", 5, 5]])
	_confere(lv, [_b(2, 2), _c(1, 1, 1), _s(4, 4)],
		["dance 1", "act caramelo", "hit 0 2", "defeat 0", "act saci", "hit 1 1"], false, "só o vizinho")


func test_boi_04_canto_e_trator() -> void:
	var lv := _lv([["T", 3, 1]])
	eq(Rules.reach_cells(lv, [_b(0, 0)], _b(0, 0)), [Vector2i(1, 1)], "canto: 1 diagonal")
	_confere(lv, [_b(0, 0), _c(1, 1, 1)], ["dance 1", "act caramelo", "hit 0 2", "firm 0"], false, "canto")


func test_boi_05_combo_com_a_cuca() -> void:
	var lv := _lv([["T", 3, 2]], [], [[4, 2]])
	_confere(lv, [_c(0, 2, 1), _k(2, 4), _b(1, 3)],
		["dance 2", "act cuca", "frog 0", "act caramelo", "hit 0 2", "bump 0 1", "defeat 0"], true, "combo")


func test_boi_06_iara_par_afoga_com_3() -> void:
	var lv := _lv([["T", 3, 3]], [[3, 1], [3, 2], [3, 3]])
	_confere(lv, [g("iara", 3, 1), _b(2, 2)], ["dance 1", "act iara", "drown 0 3", "defeat 0"], true, "iara")


func test_boi_07_drone_com_escudo() -> void:
	var lv := _lv([["I", 2, 1], ["D", 2, 2]])
	_confere(lv, [_s(0, 4), _b(1, 5)],
		["shield 1", "dance 1", "act saci", "shield_block 1", "hit 1 1", "defeat 1"], false, "drone")


func test_boi_08_iara_par_em_rio_sujo() -> void:
	var lv := _lv([["G", 3, 2]], [[3, 1], [3, 2], [3, 3]])
	_confere(lv, [g("iara", 3, 1), _b(2, 2)], ["dirty", "dance 1", "act iara", "hit 0 2", "defeat 0"], true, "rio sujo")


func test_boi_09_turista_cai_antes_de_deslizar() -> void:
	_confere(_lv([["U", 2, 2]]), [_b(1, 3), _c(0, 2, 1)], ["dance 1", "act caramelo", "hit 0 2", "defeat 0"], true, "turista")


func test_boi_10_poder_2() -> void:
	var lv := _lv([["T", 3, 1]])
	_confere(lv, [_b(0, 0), _c(1, 1, 1)], ["dance 1", "act caramelo", "hit 0 3", "defeat 0"], true, "poder 2", 2)
	var so_boi := Rules.resolve(lv, [_b(0, 0), _c(1, 1, 1)], {"boi_bumba": 2})
	eq(_hp(so_boi, 0), 1, "Poder do Boi não muda nada")


func test_boi_11_combo_com_a_caipora() -> void:
	var lv := _lv([["T", 2, 0]])
	_confere(lv, [_s(0, 2), _b(1, 3), _p(4, 1)], ["mark 0", "dance 1", "act saci", "hit 0 3", "defeat 0"], true, "+2")
	eq(_hp(resolver(lv, [_s(0, 2), _p(4, 1)]), 0), 1, "sem o Boi")
	eq(_hp(resolver(lv, [_s(0, 2), _b(1, 3)]), 0), 1, "sem a Caipora")


func test_boi_12_dois_bois_mais_1_uma_vez() -> void:
	var r := _confere(_lv([["T", 0, 0]]), [_b(1, 1), _b(3, 3), _s(2, 2)],
		["dance 1", "dance 1", "act saci", "hit 0 2"], false, "dois bois")
	eq(_hp(r, 0), 1, "uma vez só")


func test_boi_13_a_ordem_nao_muda() -> void:
	_confere(_lv([["R", 2, 2]]), [_s(0, 0), _b(3, 4), _c(2, 5, 0)],
		["dance 1", "act caramelo", "hit 0 2", "defeat 0", "act saci"], true, "ordem")


func test_boi_14_bonus_nao_vaza_para_quem_nao_e_par() -> void:
	# O Saci (par) bate 2; a Mãe-de-Ouro, longe da roda, bate 1.
	var lv := _lv([["R", 0, 0], ["L", 4, 3]])
	_confere(lv, [_b(2, 2), _s(1, 1), g("mae_de_ouro", 5, 5)],
		["dance 1", "act saci", "hit 0 2", "defeat 0", "act mae_de_ouro", "hit 1 1", "defeat 1", "gold 1"], true, "vaza")


func test_dancers_passivos_nunca_e_uniao_dos_bois() -> void:
	eq(Rules.dancers([g("curupira", 1, 1, 3), _b(2, 2), _p(3, 3)]), [], "passivos não entram")
	eq(Rules.dancers([_b(2, 2), g("mula", 1, 1, 1), _s(3, 3), _c(0, 5, 0)]), [1, 2], "dois pares")
	eq(Rules.dancers([_b(1, 1), _b(3, 3), _s(2, 2)]), [2], "união")
	eq(Rules.dancers([g("iara", 3, 1), _b(2, 2)]), [0], "aquático também")


func test_fase_0_na_ordem_pegadas_marca_danca() -> void:
	var r := resolver(_lv([["L", 5, 5]]), [_b(2, 2), _p(3, 3), g("curupira", 1, 1, 3)])
	eq(_t(r), ["pegadas", "mark -1", "dance 0"], "ordem das etapas, não dos posicionamentos")


# ------------------------------------------------------------------ solucionador

## Fase sorteada pequena (muita pedra) para a busca direta caber no tempo.
func _rand(rng: RandomNumberGenerator, hand: Array, rocks: int) -> Dictionary:
	var cells := []
	for i in 36:
		cells.append(i)
	for i in range(35, 0, -1):
		var j := rng.randi_range(0, i)
		var tmp: int = cells[i]
		cells[i] = cells[j]
		cells[j] = tmp
	var inv := []
	var tipos := ["T", "U", "G", "I", "D", "L", "R"]
	for k in rng.randi_range(1, 2):
		var c: int = cells.pop_back()
		inv.append([tipos[rng.randi_range(0, 6)], c % 6, c / 6])
	var pedra := []
	for k in rocks:
		var c: int = cells.pop_back()
		pedra.append([c % 6, c / 6])
	var rio := []
	var rx := rng.randi_range(1, 4)
	for y in 6:
		if not [rx, y] in pedra and rng.randi_range(0, 2) > 0:
			rio.append([rx, y])
	return _lv(inv, rio, pedra, {"hand": hand, "period": "noite" if rng.randi_range(0, 3) == 0 else "dia"})


func test_solve_rapido_igual_a_busca_direta_com_convidados() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 31122026
	var maos := [["cuca", "caramelo"], ["cuca", "cobra"], ["cuca", "et_varginha"], ["cuca", "iara"],
		["cuca", "mae_de_ouro"], ["caipora", "saci"], ["caipora", "boto"], ["caipora", "cobra"],
		["caipora", "mae_de_ouro"], ["boi_bumba", "cobra"], ["boi_bumba", "mae_de_ouro"], ["boi_bumba", "saci"],
		["boi_bumba", "caipora", "saci"], ["curupira", "caipora", "caramelo"], ["cuca", "boi_bumba", "lobisomem"],
		["curupira", "boi_bumba", "mula"], ["cuca", "caipora", "batatao"], ["cuca", "saci", "caramelo"]]
	var com_vitoria := 0
	for i in maos.size() * 4:
		var hand: Array = maos[i % maos.size()]
		var lv := _rand(rng, hand, 23 if hand.size() == 3 else 14)
		for pw in [1, 2]:
			var fast := Rules._solve(lv, pw, 99, 0, Rules.SEARCH_FAST)
			var direct := Rules._solve(lv, pw, 99, 0, Rules.SEARCH_DIRECT)
			eq(str(fast), str(direct), "caso %d %s Poder %d: %s" % [i, str(hand), pw, str(lv["map"])])
			if int(direct["par"]) > 0:
				com_vitoria += 1
	ok(com_vitoria >= 15, "casos com vitória de sobra (%d)" % com_vitoria)


func test_contratos_do_alcance_e_do_touch_da_cuca() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 414
	for i in 200:
		var lv := _rand(rng, ["cuca"], 6)
		var p := _k(rng.randi_range(0, 5), rng.randi_range(0, 5))
		var st := ResolveState.new(lv, [p], 1)
		st.enemies = Rules.new_enemies(lv)
		var touch: Array = Actions.touch_cuca(st, p)
		Actions.act_cuca(st, p, [])
		for e in st.enemies:
			if e.has("frog"):
				eq(touch, [e["pos"]], "touch = casa do sapo")
				ok(Actions.reach_cuca(lv, {}, p).has(e["pos"]) or e["pos"] == p["cell"], "alvo dentro da zona")
			ok(e["alive"], "o feitiço não derruba ninguém")
	eq(Guardians.GUARDIANS["cuca"]["order"], 1, "a Cuca age primeiro")
