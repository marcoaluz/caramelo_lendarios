extends "res://tests/base_test.gd"
## Galafuz (RULES 4.8). Casos G1-G9 do P09.
## Letras no mapa ficam sobre Mata; invasor em rio/trilha entra por `enemies` (extras).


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


## G1 posicionamento (seção 2)
func test_galafuz_so_fica_no_rio() -> void:
	var lv := fase(["=.....", "......", "..~...", "......", "...#..", "......"], ["galafuz"])
	eq(Rules.placement_error(lv, [], "galafuz", Vector2i(1, 1)), "O Galafuz só fica no rio.", "mata")
	eq(Rules.placement_error(lv, [], "galafuz", Vector2i(0, 0)), "Trilha não dá para ocupar.", "trilha")
	eq(Rules.placement_error(lv, [], "galafuz", Vector2i(3, 4)), "Pedra não dá para ocupar.", "pedra")
	eq(Rules.placement_error(lv, [], "galafuz", Vector2i(2, 2)), "", "rio livre")


## G2 básico: acerta invasor em qualquer rio, ignora terra; act.cells = rios menos o dele
func test_galafuz_acerta_invasor_no_rio_distante() -> void:
	var lv := fase(["~.....", "......", "..~...", "......", "......", "....~~"], ["galafuz"],
		{"enemies": [_inim("lenhador", 0, 0), _inim("grileiro", 4, 5)]})
	var r := resolver(lv, [g("galafuz", 2, 2)])
	var acts := _evs(r, "act")
	eq(acts.size(), 1, "um act")
	if acts.is_empty():
		return
	eq(acts[0]["cells"], _cs([[0, 0], [4, 5], [5, 5]]), "act.cells = rios menos o dele, ordem de leitura")
	var hits := _evs(r, "hit")
	eq(hits.size(), 2, "dois acertos")
	if hits.is_empty():
		return
	eq(hits[0]["source"], "galafuz", "origem")
	eq(hits[0]["dmg"], 1, "dano P")
	eq(r["win"], false, "grileiro com 2 de vida segue vivo")
	eq(vida(r, 4, 5), 1, "grileiro 2 - 1")
	eq(vida(r, 0, 0), -1, "lenhador derrotado")
	tem_evento(r, "defeat")


func test_galafuz_nao_move_nem_faz_splash() -> void:
	var lv := fase(["......", "......", "..~...", "......", "......", "....~."], ["galafuz"],
		{"enemies": [_inim("trator", 4, 5)]})
	var r := resolver(lv, [g("galafuz", 2, 2)])
	sem_evento(r, "move")
	sem_evento(r, "firm")
	sem_evento(r, "bump")
	sem_evento(r, "splash")
	eq(vida(r, 4, 5), 2, "trator 3 - 1")


## G3 pedra e guardião no caminho não bloqueiam
func test_galafuz_pedra_e_guardiao_nao_bloqueiam() -> void:
	var lv := fase(["......", "......", "..~...", "..#...", "......", "..~..."], ["galafuz", "boitata"],
		{"enemies": [_inim("grileiro", 2, 5)]})
	var r := resolver(lv, [g("galafuz", 2, 2), g("boitata", 2, 4)])
	eq(vida(r, 2, 5), 1, "pedra e guardião na coluna não protegem")


func test_galafuz_distancia_e_borda_nao_importam() -> void:
	var lv := fase(["~.....", "......", "......", "......", "......", ".....~"], ["galafuz"],
		{"enemies": [_inim("grileiro", 0, 0)]})
	var r := resolver(lv, [g("galafuz", 5, 5)])
	eq(vida(r, 0, 0), 1, "canto oposto")


## G4 terra colada, diagonal e trilha não levam
func test_galafuz_nao_acerta_terra_colada_diagonal_nem_trilha() -> void:
	var lv := fase(["......", "..=...", "..~G..", "...G..", "......", "......"], ["galafuz"],
		{"enemies": [_inim("grileiro", 2, 1)]})
	var r := resolver(lv, [g("galafuz", 2, 2)])
	eq(vida(r, 3, 2), 2, "colado em mata")
	eq(vida(r, 3, 3), 2, "diagonal em mata")
	eq(vida(r, 2, 1), 2, "trilha")
	sem_evento(r, "hit")
	var acts := _evs(r, "act")
	eq(acts.size(), 1, "act emitido")
	if acts.is_empty():
		return
	eq(acts[0]["cells"], [], "único rio é o dele: cells vazio")


## G5 ordem: Galafuz (8) antes da Iara (9)
func test_galafuz_age_antes_da_iara() -> void:
	var lv := fase(["~.....", "......", "..~...", "......", "....~.", "......"], ["galafuz", "iara"],
		{"enemies": [_inim("trator", 4, 4)]})
	var r := resolver(lv, [g("galafuz", 2, 2), g("iara", 0, 0)])
	var hits := _evs(r, "hit")
	var afogos := _evs(r, "drown")
	eq(hits.size(), 1, "um hit do Galafuz")
	if hits.is_empty():
		return
	eq(hits[0]["source"], "galafuz", "origem")
	eq(hits[0]["hp"], 2, "trator 3 - 1")
	eq(afogos.size(), 1, "um afogamento")
	if afogos.is_empty():
		return
	eq(afogos[0]["dmg"], 2, "2 x P")
	eq(afogos[0]["hp"], 0, "2 - 2")
	var ks := kinds(r)
	ok(ks.find("hit") < ks.find("drown"), "hit antes do drown")
	eq(r["win"], true, "trator cai")


## G6 Poder 2 dobra o dano
func test_galafuz_poder_2_dobra_o_dano() -> void:
	var lv := fase(["......", "......", "..~...", "......", "....~.", "......"], ["galafuz"],
		{"enemies": [_inim("trator", 4, 4)]})
	var r := resolver(lv, [g("galafuz", 2, 2)], 2)
	var hits := _evs(r, "hit")
	eq(hits.size(), 1, "um hit")
	if hits.is_empty():
		return
	eq(hits[0]["dmg"], 2, "dano 2 x 1")
	eq(vida(r, 4, 4), 1, "trator 3 - 2")


## G7 especiais no rio
func test_galafuz_acerta_turista_no_rio() -> void:
	var lv := fase(["......", "......", "..~...", "......", "....~.", "......"], ["galafuz"],
		{"enemies": [_inim("turista", 4, 4)]})
	var r := resolver(lv, [g("galafuz", 2, 2)])
	eq(vida(r, 4, 4), 1, "turista 2 - 1")
	sem_evento(r, "move")


func test_galafuz_acerta_garimpeiro_em_rio_sujo() -> void:
	var lv := fase(["......", "......", "..~...", "......", "....~.", "......"], ["galafuz"],
		{"enemies": [_inim("garimpeiro", 4, 4)]})
	var r := resolver(lv, [g("galafuz", 2, 2)])
	eq(vida(r, 4, 4), 1, "garimpeiro (rio sujo) 2 - 1")
	var hits := _evs(r, "hit")
	eq(hits.size(), 1, "um acerto")
	if hits.is_empty():
		return
	eq(hits[0]["source"], "galafuz", "origem")


func test_galafuz_escudo_absorve_um() -> void:
	var lv := fase(["......", "......", "..~...", "......", "....~.", "....I."], ["galafuz"],
		{"enemies": [_inim("grileiro", 4, 4)]})
	var r := resolver(lv, [g("galafuz", 2, 2)])
	tem_evento(r, "shield_block")
	eq(vida(r, 4, 4), 2, "em Poder 1 o escudo absorve tudo")
	sem_evento(r, "hit")


func test_galafuz_derrota_influencer_e_escudos_somem() -> void:
	# lenhador (0,4) em terra, vizinho do influencer (1,4) que está em rio: recebe escudo e o perde
	var lv := fase(["......", "......", "..~...", "......", ".~....", "......"], ["galafuz"],
		{"enemies": [_inim("lenhador", 0, 4), _inim("influencer", 1, 4)]})
	var r := resolver(lv, [g("galafuz", 2, 2)])
	var ks := kinds(r)
	var sh := _evs(r, "shield")
	eq(sh.size(), 1, "um shield")
	var lost := _evs(r, "shield_lost")
	eq(lost.size(), 1, "um shield_lost")
	tem_evento(r, "defeat")
	if sh.is_empty() or lost.is_empty():
		return
	eq(sh[0]["id"], 0, "shield no lenhador (id 0)")
	eq(sh[0]["pos"], Vector2i(0, 4), "shield em (0,4)")
	eq(lost[0]["id"], 0, "shield_lost do lenhador (id 0)")
	eq(lost[0]["pos"], Vector2i(0, 4), "shield_lost em (0,4)")
	ok(ks.find("defeat") < ks.find("shield_lost"), "defeat antes de shield_lost")
	eq(ks.find("defeat") + 1, ks.find("shield_lost"), "shield_lost logo depois do defeat")
	eq(vida(r, 0, 4), 1, "lenhador intacto (Galafuz não acerta terra)")


func test_galafuz_ignora_drone_no_rio() -> void:
	var lv := fase(["......", "......", "..~...", "......", "....~.", "......"], ["galafuz"],
		{"enemies": [_inim("drone", 4, 4)]})
	var r := resolver(lv, [g("galafuz", 2, 2)])
	eq(vida(r, 4, 4), 1, "drone voa: sem dano")
	sem_evento(r, "hit")
	sem_evento(r, "defeat")


## G8 combo: Caramelo empurra para o rio (ordem 2), Galafuz acerta (ordem 8)
func test_galafuz_acerta_quem_o_caramelo_empurrou_para_o_rio() -> void:
	var lv := fase(["......", "....~.", "..~...", "..G...", "......", "......"], ["caramelo", "galafuz"])
	var r := resolver(lv, [g("caramelo", 2, 5, CIMA), g("galafuz", 4, 1)])
	eq(r["win"], true, "latido (1) + Galafuz (1) derrotam o grileiro")
	var ks := kinds(r)
	ok(ks.find("splash") < ks.find("hit", ks.find("splash")), "splash antes do hit do Galafuz")
	var sem := resolver(fase(["......", "......", "..~...", "..G...", "......", "......"], ["caramelo"]),
		[g("caramelo", 2, 5, CIMA)])
	eq(sem["win"], false, "sem o Galafuz o grileiro sobrevive")


## G9 alcance
func test_galafuz_reach_igual_ao_act_e_independe_de_guardioes_e_invasores() -> void:
	var lv := fase(["~.....", "......", "..~...", "......", "......", "....~~"], ["galafuz", "iara"],
		{"enemies": [_inim("grileiro", 4, 5)]})
	var p := g("galafuz", 2, 2)
	var esperado := _cs([[0, 0], [4, 5], [5, 5]])
	eq(Rules.reach_cells(lv, [p], p), esperado, "reach_cells")
	eq(Rules.reach_cells(lv, [p, g("iara", 0, 0)], p), esperado, "guardião em rio não muda o alcance")
	var vazio := fase(["~.....", "......", "..~...", "......", "......", "....~~"], ["galafuz"])
	eq(Rules.reach_cells(vazio, [p], p), esperado, "sem invasores")
	var r := resolver(lv, [p])
	var acts := _evs(r, "act")
	eq(acts.size(), 1, "um act")
	if acts.is_empty():
		return
	eq(acts[0]["cells"], esperado, "act.cells = reach_cells")


func test_galafuz_reach_vazio_com_um_so_rio() -> void:
	var lv := fase(["......", "......", "..~...", "......", "......", "......"], ["galafuz"])
	var p := g("galafuz", 2, 2)
	eq(Rules.reach_cells(lv, [p], p), [], "só o rio dele")
