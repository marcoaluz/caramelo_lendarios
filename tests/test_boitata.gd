extends "res://tests/base_test.gd"
## Boitatá e Trilha (RULES 1, 2.6, 3.4, 4.5, 8, 9).
## TODO (fora do P05, tipos ainda desabilitados):
##  - T15 Influencer: escudo absorve 1 do Boitatá; influencer derrotado na trilha remove
##    escudos antes das casas seguintes de F (fica para P09/P10).
##  - T16 Drone e Garimpeiro: drone em trilha sem efeito e sem evento; garimpeiro leva 2 x P
##    (fica para P09/P10/P14).

const Loader = preload("res://scripts/level_loader.gd")
const TMP := "user://test_boitata_tmp"


## Monta a fase: `linhas` começam na linha y0; o resto do mapa é mata.
## Invasores sempre por `inimigos` ([[tipo, x, y], ...]); ids na ordem da lista.
func _fase(y0: int, linhas: Array, inimigos: Array, mao: Array) -> Dictionary:
	var mapa: Array = []
	for _i in y0:
		mapa.append("......")
	mapa.append_array(linhas)
	while mapa.size() < 6:
		mapa.append("......")
	var ex: Array = []
	for i in inimigos:
		ex.append({"type": i[0], "x": i[1], "y": i[2]})
	return fase(mapa, mao, {"enemies": ex})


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


func _hits_de(r: Dictionary, fonte: String) -> Array:
	var out: Array = []
	for ev in _evs(r, "hit"):
		if ev.get("source", "") == fonte:
			out.append(ev)
	return out


# ------------------------------------------------------------------ T1

func test_boitata_queima_toda_a_trilha_conectada_em_ordem_de_leitura() -> void:
	var lv := _fase(0, ["......", ".===..", "...=..", "...=B."],
		[["lenhador", 1, 1], ["grileiro", 3, 1], ["grileiro", 3, 3]], ["boitata"])
	var r := resolver(lv, [g("boitata", 4, 3)])
	var f := _cs([[1, 1], [2, 1], [3, 1], [3, 2], [3, 3]])
	eq(kinds(r), ["act", "blaze", "hit", "defeat", "hit", "defeat", "hit", "defeat"], "sequência de eventos")
	var act: Dictionary = _evs(r, "act")[0] if not _evs(r, "act").is_empty() else {}
	eq(act.get("guardian", ""), "boitata", "act do boitata")
	eq(act.get("cells", []), f, "act.cells = F")
	var bl: Array = _evs(r, "blaze")
	ok(not bl.is_empty() and bl[0]["cells"] == f, "blaze.cells = F em ordem de leitura")
	var hits := _evs(r, "hit")
	eq(hits.size(), 3, "três hits")
	for i in hits.size():
		eq(hits[i]["id"], i, "hit na ordem de leitura, invasor #%d" % i)
		eq(hits[i]["dmg"], 2, "dano 2 x Poder 1")
		eq(hits[i]["hp"], 0, "hp 0 após o hit")
		eq(hits[i]["source"], "boitata", "source")
	eq(r["win"], true, "vitória")


# ------------------------------------------------------------------ T2

func test_boitata_so_incendeia_a_trilha_ligada_as_brasas() -> void:
	var lv := _fase(2, [".==.==", "..B..."], [["grileiro", 1, 2], ["grileiro", 4, 2]], ["boitata"])
	var r := resolver(lv, [g("boitata", 2, 3)])
	eq(_evs(r, "blaze")[0]["cells"] if not _evs(r, "blaze").is_empty() else [], _cs([[1, 2], [2, 2]]), "F")
	eq(vida(r, 1, 2), -1, "grileiro #0 derrotado")
	eq(vida(r, 4, 2), 2, "grileiro #1 intacto na outra trilha")
	eq(r["win"], false, "derrota")


func test_boitata_com_duas_brasas_une_as_trilhas() -> void:
	var lv := _fase(2, [".==.==", "..B..."], [["grileiro", 1, 2], ["grileiro", 4, 2]], ["boitata"])
	var r := resolver(lv, [g("boitata", 3, 2)])
	eq(_evs(r, "blaze")[0]["cells"] if not _evs(r, "blaze").is_empty() else [],
		_cs([[1, 2], [2, 2], [4, 2], [5, 2]]), "F é a união, sem repetir")
	eq(r["win"], true, "vitória")


func test_pedra_interrompe_a_trilha() -> void:
	var lv := _fase(2, [".=#=..", ".B...."], [["grileiro", 1, 2], ["grileiro", 3, 2]], ["boitata"])
	var r := resolver(lv, [g("boitata", 1, 3)])
	eq(_evs(r, "blaze")[0]["cells"] if not _evs(r, "blaze").is_empty() else [], _cs([[1, 2]]), "F para na pedra")
	eq(vida(r, 1, 2), -1, "grileiro #0 morre")
	eq(vida(r, 3, 2), 2, "grileiro #1 além da pedra intacto")


# ------------------------------------------------------------------ T3

func test_boitata_sem_brasa_nao_faz_nada() -> void:
	var lv := _fase(1, [".=....", "..B..."], [["grileiro", 1, 1]], ["boitata"])
	var r := resolver(lv, [g("boitata", 2, 2)])
	eq(kinds(r), ["act"], "apenas act")
	var acts := _evs(r, "act")
	if acts.size() == 1:
		eq(acts[0].get("cells", null), [], "act.cells vazio (trilha só na diagonal)")
	sem_evento(r, "blaze")
	sem_evento(r, "hit")
	eq(vida(r, 1, 1), 2, "grileiro intacto")


# ------------------------------------------------------------------ T4

func test_boitata_so_acerta_quem_esta_na_trilha_incendiada() -> void:
	var lv := _fase(0, ["......", ".===..", "..B..."],
		[["lenhador", 2, 1], ["lenhador", 1, 0], ["lenhador", 4, 1]], ["boitata"])
	var r := resolver(lv, [g("boitata", 2, 2)])
	eq(_evs(r, "blaze")[0]["cells"] if not _evs(r, "blaze").is_empty() else [],
		_cs([[1, 1], [2, 1], [3, 1]]), "F")
	eq(_hits_de(r, "boitata").size(), 1, "um hit")
	eq(vida(r, 1, 0), 1, "lenhador na mata ao lado da trilha ileso")
	eq(vida(r, 4, 1), 1, "lenhador fora de F ileso")
	eq(vida(r, 2, 1), -1, "lenhador na trilha morreu")


# ------------------------------------------------------------------ T5 / T7

func test_boitata_causa_2_de_dano_e_nao_derruba_trator() -> void:
	var lv := _fase(2, ["..==..", "..B..."], [["trator", 3, 2]], ["boitata"])
	var r := resolver(lv, [g("boitata", 2, 3)])
	var h := _evs(r, "hit")
	eq(h.size(), 1, "um hit")
	if h.size() == 1:
		eq(h[0]["dmg"], 2, "dmg 2")
		eq(h[0]["hp"], 1, "trator 3 - 2")
	sem_evento(r, "firm")
	sem_evento(r, "defeat")
	eq(r["win"], false, "derrota")


func test_boitata_poder_2_causa_4_e_derrota_o_trator() -> void:
	var lv := _fase(2, ["..==..", "..B..."], [["trator", 3, 2]], ["boitata"])
	var r := resolver(lv, [g("boitata", 2, 3)], 2)
	var h := _evs(r, "hit")
	eq(h.size(), 1, "um hit")
	if h.size() == 1:
		eq(h[0]["dmg"], 4, "dmg 2 x 2")
		eq(h[0]["hp"], 0, "hp 0")
	tem_evento(r, "defeat")
	eq(r["win"], true, "vitória")


func test_boitata_poder_por_guardiao_2_causa_4() -> void:
	var lv := _fase(2, ["..==..", "..B..."], [["trator", 3, 2]], ["boitata"])
	var r := Rules.resolve(lv, [g("boitata", 2, 3)], {"boitata": 2})
	var h := _evs(r, "hit")
	eq(h.size(), 1, "um hit")
	if h.size() == 1:
		eq(h[0]["dmg"], 4, "dmg 2 x 2 (poder por guardião)")
	eq(r["win"], true, "vitória")


# ------------------------------------------------------------------ T6

func test_boitata_queima_quem_o_caramelo_empurrou_para_a_trilha() -> void:
	var lv := _fase(2, ["...=..", "...B.."], [["grileiro", 2, 2]], ["caramelo", "boitata"])
	var r := resolver(lv, [g("caramelo", 0, 2, DIREITA), g("boitata", 3, 3)])
	eq(kinds(r), ["act", "hit", "move", "act", "blaze", "hit", "defeat"], "sequência")
	var hits := _evs(r, "hit")
	if hits.size() == 2:
		eq(hits[0]["source"], "caramelo", "1o hit")
		eq(hits[0]["dmg"], 1, "latido 1")
		eq(hits[0]["hp"], 1, "hp 1 após o latido")
		eq(hits[1]["source"], "boitata", "2o hit")
		eq(hits[1]["dmg"], 2, "fogo 2")
		eq(hits[1]["hp"], 0, "hp 0")
	var mv := _evs(r, "move")
	if mv.size() == 1:
		eq(mv[0]["from"], Vector2i(2, 2), "move from")
		eq(mv[0]["to"], Vector2i(3, 2), "move to")
	var acts := _evs(r, "act")
	if acts.size() == 2:
		eq(acts[1]["guardian"], "boitata", "2o act é do boitata")
		eq(acts[1]["cells"], _cs([[3, 2]]), "act.cells")
	var bl := _evs(r, "blaze")
	if bl.size() == 1:
		eq(bl[0]["cells"], _cs([[3, 2]]), "blaze.cells")
	eq(r["win"], true, "vitória")


func test_invasor_empurrado_para_fora_da_trilha_antes_da_ordem_7_escapa() -> void:
	var lv := _fase(2, ["...=..", "...B.."], [["grileiro", 3, 2]], ["caramelo", "boitata"])
	var r := resolver(lv, [g("caramelo", 0, 2, DIREITA), g("boitata", 3, 3)])
	var bl := _evs(r, "blaze")
	eq(bl.size(), 1, "blaze acontece")
	if bl.size() == 1:
		eq(bl[0]["cells"], _cs([[3, 2]]), "blaze.cells")
	eq(_hits_de(r, "boitata").size(), 0, "nenhum hit do boitata")
	eq(vida(r, 4, 2), 1, "grileiro em (4,2) com hp 1")


# ------------------------------------------------------------------ T8

func test_nenhum_guardiao_fica_em_trilha() -> void:
	var lv := _fase(0, ["..=...", "..=..."], [["grileiro", 2, 1]], ["boitata", "caramelo", "iara"])
	for t in ["boitata", "caramelo", "iara"]:
		eq(Rules.placement_error(lv, [], t, Vector2i(2, 0)), "Trilha não dá para ocupar.", "%s na trilha" % t)


func test_trilha_com_invasor_recusa_com_a_mensagem_de_trilha() -> void:
	var lv := _fase(0, ["..=...", "..=..."], [["grileiro", 2, 1]], ["boitata"])
	eq(Rules.placement_error(lv, [], "boitata", Vector2i(2, 1)), "Trilha não dá para ocupar.", "trilha antes de invasor")


func test_boitata_na_mata_e_aceito() -> void:
	var lv := _fase(0, ["..=...", "..=..."], [["grileiro", 2, 1]], ["boitata"])
	eq(Rules.placement_error(lv, [], "boitata", Vector2i(3, 0)), "", "mata livre")


func test_solucionador_nunca_poe_guardiao_em_trilha() -> void:
	var lv := _fase(0, ["..=...", "..=..."], [["grileiro", 2, 1]], ["boitata", "caramelo"])
	var res := Rules.solve(lv, 1)
	for p in res["example"]:
		ok(lv["map"][p["cell"].y][p["cell"].x] != "=", "exemplo põe %s em trilha" % p["type"])
	for sol in Rules.solutions(lv, 1):
		var lista = sol["placements"] if sol is Dictionary and sol.has("placements") else sol
		if lista is Array:
			for p in lista:
				ok(lv["map"][p["cell"].y][p["cell"].x] != "=", "solução põe %s em trilha" % p["type"])
	ok(res["par"] > 0, "a fase tem solução com boitata (precisa estar habilitado)")


# ------------------------------------------------------------------ T9

func _escreve(nome: String, d: Dictionary) -> String:
	DirAccess.make_dir_recursive_absolute(TMP)
	var p := TMP.path_join(nome + ".json")
	var f := FileAccess.open(p, FileAccess.WRITE)
	f.store_string(JSON.stringify(d))
	f.close()
	return p


func _limpa() -> void:
	for f in DirAccess.get_files_at(TMP):
		DirAccess.remove_absolute(TMP.path_join(f))
	DirAccess.remove_absolute(TMP)


func _json(mapa: Array, x: int, y: int) -> Dictionary:
	return {
		"id": "tb01", "chapter": 0, "name": "Teste", "hint": "dica", "period": "dia",
		"map": mapa, "enemies": [{"type": "grileiro", "x": x, "y": y}],
		"hand": ["caramelo"], "par": 1,
	}


func test_carregador_aceita_trilha_e_invasor_na_trilha() -> void:
	var lv := Loader.load_file(_escreve("a", _json(["......", "..=...", "......", "......", "......", "......"], 2, 1)))
	_limpa()
	ok(not lv.has("error"), "trilha com invasor é válida: " + str(lv.get("error", "")))


func test_carregador_rejeita_invasor_na_pedra_com_mensagem_exata() -> void:
	var lv := Loader.load_file(_escreve("b", _json(["......", "..#...", "..=...", "......", "......", "......"], 2, 1)))
	_limpa()
	ok(lv.has("error"), "deveria dar erro")
	ok(String(lv.get("error", "")).ends_with("invasor 'grileiro' em casa não permitida (2,1 é '#')."),
		"mensagem: " + String(lv.get("error", "")))


# ------------------------------------------------------------------ T10

func test_alcance_do_boitata_e_a_trilha_incendiada_em_ordem_de_leitura() -> void:
	var lv := _fase(0, ["==#=..", "B=.=..", ".===~=", "....~="], [["lenhador", 5, 0]], ["boitata"])
	var p := g("boitata", 0, 1)
	eq(Rules.reach_cells(lv, [p], p),
		_cs([[0, 0], [1, 0], [3, 0], [1, 1], [3, 1], [1, 2], [2, 2], [3, 2]]),
		"F: rio e pedra cortam; (5,2) e (5,3) fora")


func test_alcance_do_boitata_sem_brasa_e_vazio() -> void:
	var lv := _fase(0, ["==#=..", "B=.=..", ".===~=", "....~="], [["lenhador", 5, 0]], ["boitata"])
	var p := g("boitata", 4, 4)
	eq(Rules.reach_cells(lv, [p], p), [], "sem brasa")


func test_alcance_do_boitata_nao_depende_de_outros_guardioes() -> void:
	var lv := _fase(0, ["==#=..", "B=.=..", ".===~=", "....~="], [["lenhador", 5, 0]], ["boitata", "caramelo"])
	var p := g("boitata", 0, 1)
	eq(Rules.reach_cells(lv, [p, g("caramelo", 2, 2, CIMA)], p).size(), 8, "guardião sobre a trilha não corta F")


# ------------------------------------------------------------------ T11

func test_turista_desliza_sobre_trilha_e_para_no_rio_antes_do_fogo() -> void:
	var lv := _fase(2, ["..==~.", "..B..."], [["turista", 1, 2]], ["caramelo", "boitata"])
	var r := resolver(lv, [g("caramelo", 0, 2, DIREITA), g("boitata", 2, 3)])
	eq(kinds(r), ["act", "hit", "move", "move", "move", "splash", "act", "blaze"], "sequência")
	var mv := _evs(r, "move")
	if mv.size() == 3:
		eq(mv[0]["to"], Vector2i(2, 2), "1a casa (trilha)")
		eq(mv[1]["to"], Vector2i(3, 2), "2a casa (trilha, sem parar)")
		eq(mv[2]["to"], Vector2i(4, 2), "rio")
	var bl := _evs(r, "blaze")
	if bl.size() == 1:
		eq(bl[0]["cells"], _cs([[2, 2], [3, 2]]), "blaze")
	eq(_hits_de(r, "boitata").size(), 0, "turista no rio não queima")
	eq(vida(r, 4, 2), 1, "turista em (4,2) hp 1")


# ------------------------------------------------------------------ T12

func test_saci_e_boitata_derrubam_o_trator_em_sequencia() -> void:
	var lv := _fase(1, [".S....", "..==..", "...B.."], [["trator", 2, 2]], ["saci", "boitata"])
	var r := resolver(lv, [g("saci", 1, 1), g("boitata", 3, 3)])
	var hits := _evs(r, "hit")
	eq(hits.size(), 2, "dois hits")
	if hits.size() == 2:
		eq(hits[0]["source"], "saci", "saci primeiro (ordem 5)")
		eq(hits[0]["dmg"], 1, "saci 1")
		eq(hits[0]["hp"], 2, "hp 2")
		eq(hits[1]["source"], "boitata", "boitata depois (ordem 7)")
		eq(hits[1]["dmg"], 2, "boitata 2")
		eq(hits[1]["hp"], 0, "hp 0")
	var bl := _evs(r, "blaze")
	if bl.size() == 1:
		eq(bl[0]["cells"], _cs([[2, 2], [3, 2]]), "blaze")
	tem_evento(r, "defeat")
	eq(r["win"], true, "vitória")


# ------------------------------------------------------------------ T13

func test_boitata_e_iara_somam_no_mesmo_invasor_sem_afogar() -> void:
	var lv := _fase(2, ["..==~.", "...B.."], [["trator", 3, 2]], ["boitata", "iara"])
	var r := resolver(lv, [g("boitata", 3, 3), g("iara", 4, 2)])
	var hits := _evs(r, "hit")
	eq(hits.size(), 2, "dois hits")
	if hits.size() == 2:
		eq(hits[0]["source"], "boitata", "boitata primeiro")
		eq(hits[0]["dmg"], 2, "2")
		eq(hits[0]["hp"], 1, "hp 1")
		eq(hits[1]["source"], "iara", "iara depois")
		eq(hits[1]["dmg"], 1, "1 (colado em terra)")
		eq(hits[1]["hp"], 0, "hp 0")
	sem_evento(r, "drown")
	tem_evento(r, "defeat")
	eq(r["win"], true, "vitória")


# ------------------------------------------------------------------ T14

func test_boitata_incendeia_trilha_na_borda_toda() -> void:
	var lv := _fase(0, ["======", "B....."], [["lenhador", 0, 0], ["lenhador", 5, 0]], ["boitata"])
	var r := resolver(lv, [g("boitata", 0, 1)])
	var bl := _evs(r, "blaze")
	eq(bl.size(), 1, "um blaze")
	if bl.size() == 1:
		eq((bl[0]["cells"] as Array).size(), 6, "F tem 6 casas")
	eq(_hits_de(r, "boitata").size(), 2, "dois hits")
	eq(r["win"], true, "vitória")
