extends "res://tests/base_test.gd"
## Batatão e bola de fogo (RULES 3.2, 4.4 v1.3, 8). Casos T1-T19 do designer.
## Legenda: B(x,y)dD = Batatão em (x,y) com direção D (0 cima, 1 direita, 2 baixo, 3 esquerda).
## Vidas: L=1, G=2, T=2, TR=3, DR=1. Mapas: tudo mata, salvo indicado. Poder 1, salvo indicado.
## TODO (fora do P07, tipos ainda desabilitados):
##  - T20 Influencer/escudo: escudo absorve 1 da bola (shield_block em Poder 1; Poder 2 leva 1)
##    e influencer derrotado num passo remove os escudos antes dos passos seguintes (P14).
##  - Garimpeiro (D) como alvo da bola (P09/P10/P14).

const ACTIONS := "res://scripts/rules/actions.gd"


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


## Mapa 6x6 de mata; `pedras` = [[x, y], ...]; `linhas` = {y: "texto"} (sobrepõe).
func _mapa(pedras: Array = [], linhas: Dictionary = {}) -> Array:
	var g: Array = []
	for _y in 6:
		g.append("......")
	for k in linhas:
		g[k] = linhas[k]
	for p in pedras:
		var row: String = g[p[1]]
		g[p[1]] = row.substr(0, p[0]) + "#" + row.substr(p[0] + 1)
	return g


## Fase com invasores [[tipo, x, y], ...] (ids na ordem da lista).
func _f(mapa: Array, inimigos: Array, mao: Array) -> Dictionary:
	var ex: Array = []
	for i in inimigos:
		ex.append({"type": i[0], "x": i[1], "y": i[2]})
	return fase(mapa, mao, {"enemies": ex})


func _bat(x: int, y: int, d: int) -> Dictionary:
	return g("batatao", x, y, d)


## Primeiro act do guardião `quem` ({} se não houver).
func _act(r: Dictionary, quem: String) -> Dictionary:
	for ev in _evs(r, "act"):
		if ev.get("guardian", "") == quem:
			return ev
	return {}


func _hit(r: Dictionary, id: int, fonte: String = "batatao") -> Dictionary:
	for ev in _evs(r, "hit"):
		if ev.get("id", -1) == id and ev.get("source", "") == fonte:
			return ev
	return {}


func _tem(r: Dictionary, kind: String, id: int) -> bool:
	for ev in _evs(r, kind):
		if ev.get("id", -1) == id:
			return true
	return false


## Confere o hit do batatão no invasor `id`: dano, hp e (opcional) pos.
func _chk_hit(r: Dictionary, id: int, dmg: int, hp: int, pos = null) -> void:
	var h := _hit(r, id)
	ok(not h.is_empty(), "hit do batatão no invasor #%d" % id)
	if h.is_empty():
		return
	eq(h["dmg"], dmg, "dmg no #%d" % id)
	eq(h["hp"], hp, "hp após o hit no #%d" % id)
	if pos != null:
		eq(h["pos"], pos, "pos do hit no #%d" % id)


func _chk_ric(r: Dictionary, cell: Vector2i, dir: int) -> void:
	var rs := _evs(r, "ricochet")
	eq(rs.size(), 1, "exatamente um ricochet")
	if rs.size() >= 1:
		eq(rs[0].get("cell", null), cell, "ricochet.cell")
		eq(rs[0].get("dir", null), dir, "ricochet.dir")


func _chk_cells(r: Dictionary, quem: String, cells: Array) -> void:
	var a := _act(r, quem)
	ok(not a.is_empty(), "act de %s existe" % quem)
	if not a.is_empty():
		eq(a.get("cells", null), _cs(cells), "act.cells de %s" % quem)


# ------------------------------------------------------------------ T1

func _lv_t1() -> Dictionary:
	return _f(_mapa(), [["lenhador", 1, 2], ["grileiro", 3, 2], ["trator", 5, 2]], ["batatao"])


func test_bola_atravessa_a_linha_e_acerta_todos_sem_mover_ninguem() -> void:
	var r := resolver(_lv_t1(), [_bat(0, 2, DIREITA)])
	_chk_cells(r, "batatao", [[1, 2], [2, 2], [3, 2], [4, 2], [5, 2]])
	_chk_hit(r, 0, 1, 0)
	ok(_tem(r, "defeat", 0), "lenhador derrotado")
	_chk_hit(r, 1, 1, 1)
	_chk_hit(r, 2, 1, 2)
	sem_evento(r, "ricochet")
	sem_evento(r, "firm")
	sem_evento(r, "move")
	eq(r["win"], false, "grileiro e trator sobrevivem")


# ------------------------------------------------------------------ T2 / T11

func _lv_t2() -> Dictionary:
	return _f(_mapa([[2, 0]]), [["lenhador", 2, 2], ["grileiro", 4, 1]], ["batatao"])


func test_bola_gira_na_pedra_e_acerta_depois_do_giro() -> void:
	var r := resolver(_lv_t2(), [_bat(2, 4, CIMA)])
	_chk_cells(r, "batatao", [[2, 3], [2, 2], [2, 1], [3, 1], [4, 1], [5, 1]])
	_chk_hit(r, 0, 1, 0)
	ok(_tem(r, "defeat", 0), "lenhador derrotado antes do giro")
	_chk_ric(r, Vector2i(2, 1), DIREITA)
	_chk_hit(r, 1, 1, 1, Vector2i(4, 1))
	eq(kinds(r), ["act", "hit", "defeat", "ricochet", "hit"], "ricochet no momento do giro, entre os passos")


# ------------------------------------------------------------------ T3

func _t3(bx: int, by: int, d: int, cells: Array, ric_cell: Array, ric_dir: int) -> void:
	var lv := _f(_mapa([[2, 2]]), [["lenhador", 5, 5]], ["batatao"])
	var r := resolver(lv, [_bat(bx, by, d)])
	_chk_cells(r, "batatao", cells)
	_chk_ric(r, Vector2i(ric_cell[0], ric_cell[1]), ric_dir)


func test_giro_horario_cima_vira_direita() -> void:
	_t3(2, 5, CIMA, [[2, 4], [2, 3], [3, 3], [4, 3], [5, 3]], [2, 3], DIREITA)


func test_giro_horario_direita_vira_baixo() -> void:
	_t3(0, 2, DIREITA, [[1, 2], [1, 3], [1, 4], [1, 5]], [1, 2], BAIXO)


func test_giro_horario_baixo_vira_esquerda() -> void:
	_t3(2, 0, BAIXO, [[2, 1], [1, 1], [0, 1]], [2, 1], ESQUERDA)


func test_giro_horario_esquerda_vira_cima() -> void:
	_t3(5, 2, ESQUERDA, [[4, 2], [3, 2], [3, 1], [3, 0]], [3, 2], CIMA)


# ------------------------------------------------------------------ T4

func test_segunda_pedra_encerra_a_bola() -> void:
	var lv := _f(_mapa([[2, 1], [4, 2]]), [["lenhador", 3, 2], ["lenhador", 5, 2]], ["batatao"])
	var r := resolver(lv, [_bat(2, 5, CIMA)])
	_chk_cells(r, "batatao", [[2, 4], [2, 3], [2, 2], [3, 2]])
	_chk_ric(r, Vector2i(2, 2), DIREITA)
	_chk_hit(r, 0, 1, 0)
	ok(_tem(r, "defeat", 0), "lenhador #0 derrotado")
	eq(vida(r, 5, 2), 1, "lenhador além da 2a pedra intacto")
	eq(_evs(r, "hit").size(), 1, "um único hit")


# ------------------------------------------------------------------ T5

func test_guardiao_no_caminho_encerra_a_bola_sem_ser_acertado() -> void:
	var lv := _f(_mapa([[2, 1]]), [["lenhador", 3, 2], ["grileiro", 5, 2]], ["batatao", "boitata"])
	var r := resolver(lv, [_bat(2, 4, CIMA), g("boitata", 4, 2)])
	_chk_cells(r, "batatao", [[2, 3], [2, 2], [3, 2]])
	_chk_ric(r, Vector2i(2, 2), DIREITA)
	_chk_hit(r, 0, 1, 0)
	ok(_tem(r, "defeat", 0), "lenhador derrotado")
	var ab := _act(r, "boitata")
	ok(not ab.is_empty(), "boitata age")
	if not ab.is_empty():
		eq(ab["cell"], Vector2i(4, 2), "act do boitata na sua casa")
		eq(ab["cells"], [], "boitata sem trilha: cells vazio")
	eq(vida(r, 5, 2), 2, "grileiro além do guardião intacto")
	eq(r["win"], false, "derrota")


# ------------------------------------------------------------------ T6

func test_bola_para_na_borda_sem_ricochete() -> void:
	var lv := _f(_mapa(), [["lenhador", 0, 0], ["grileiro", 1, 0]], ["batatao"])
	var r := resolver(lv, [_bat(0, 3, CIMA)])
	_chk_cells(r, "batatao", [[0, 2], [0, 1], [0, 0]])
	_chk_hit(r, 0, 1, 0)
	ok(_tem(r, "defeat", 0), "lenhador derrotado")
	sem_evento(r, "ricochet")
	eq(vida(r, 1, 0), 2, "grileiro ao lado intacto")


func test_batatao_virado_para_a_borda_so_emite_act_vazio() -> void:
	var lv := _f(_mapa(), [["lenhador", 0, 0]], ["batatao"])
	var r := resolver(lv, [_bat(5, 3, DIREITA)])
	_chk_cells(r, "batatao", [])
	eq(kinds(r), ["act"], "nenhum outro evento")


# ------------------------------------------------------------------ T7

func test_invasor_na_quina_do_giro_leva_um_so_acerto() -> void:
	var lv := _f(_mapa([[2, 0]]), [["grileiro", 2, 1]], ["batatao"])
	var r := resolver(lv, [_bat(2, 4, CIMA)])
	_chk_cells(r, "batatao", [[2, 3], [2, 2], [2, 1], [3, 1], [4, 1], [5, 1]])
	eq(_evs(r, "hit").size(), 1, "um só acerto")
	_chk_hit(r, 0, 1, 1, Vector2i(2, 1))
	_chk_ric(r, Vector2i(2, 1), DIREITA)


# ------------------------------------------------------------------ universo das propriedades

## Mapas das listas de teste (pedras) mais sorteados com seed fixa.
func _universo() -> Array:
	var out: Array = []
	for pedras in [[], [[2, 0]], [[2, 2]], [[2, 1], [4, 2]], [[2, 1]], [[2, 1], [3, 2]], [[5, 0]]]:
		out.append(_mapa(pedras))
	out.append(_mapa([], {0: ".....#"}))
	out.append(_mapa([], {2: ".~~~=.", 4: "..~..."}))
	var rng := RandomNumberGenerator.new()
	rng.seed = 20260707
	for _k in 200:
		var grid: Array = []
		for _y in 6:
			grid.append([".", ".", ".", ".", ".", "."])
		for _i in rng.randi_range(0, 10):
			grid[rng.randi_range(0, 5)][rng.randi_range(0, 5)] = "#"
		for _i in rng.randi_range(0, 3):
			grid[rng.randi_range(0, 5)][rng.randi_range(0, 5)] = "~"
		var rows: Array = []
		for y in 6:
			rows.append("".join(grid[y]))
		out.append(rows)
	return out


## Todas as (mapa, casa de mata, direção) -> alcance do Batatão sozinho em occ={casa}.
func _alcances() -> Array:
	var out: Array = []
	for m in _universo():
		var lv := _f(m, [], ["batatao"])
		for y in 6:
			for x in 6:
				if m[y][x] != ".":
					continue
				for d in 4:
					var p := _bat(x, y, d)
					out.append({"cell": Vector2i(x, y), "reach": Rules.reach_cells(lv, [p], p)})
	return out


func test_alcance_nunca_repete_casa_nem_contem_a_do_batatao() -> void:
	var nao_vazios := 0
	for a in _alcances():
		var reach: Array = a["reach"]
		if not reach.is_empty():
			nao_vazios += 1
		var vistas := {}
		for c in reach:
			ok(not vistas.has(c), "casa repetida %s no alcance a partir de %s" % [str(c), str(a["cell"])])
			vistas[c] = true
		ok(not vistas.has(a["cell"]), "alcance contém a casa do Batatão %s" % str(a["cell"]))
	ok(nao_vazios > 500, "a propriedade precisa de alcances reais para testar (%d)" % nao_vazios)


# ------------------------------------------------------------------ T8

func test_caminho_em_ele_tem_nove_casas() -> void:
	var lv := _f(_mapa([], {0: ".....#"}), [["lenhador", 4, 5]], ["batatao"])
	var r := resolver(lv, [_bat(0, 0, DIREITA)])
	_chk_cells(r, "batatao", [[1, 0], [2, 0], [3, 0], [4, 0], [4, 1], [4, 2], [4, 3], [4, 4], [4, 5]])
	_chk_ric(r, Vector2i(4, 0), BAIXO)
	_chk_hit(r, 0, 1, 0, Vector2i(4, 5))
	ok(_tem(r, "defeat", 0), "lenhador derrotado")
	eq(r["win"], true, "vitória")


func test_alcance_tem_no_maximo_nove_casas() -> void:
	var maior := 0
	for a in _alcances():
		maior = maxi(maior, (a["reach"] as Array).size())
		ok((a["reach"] as Array).size() <= 9, "alcance com mais de 9 casas a partir de %s" % str(a["cell"]))
	ok(maior >= 7, "algum alcance longo existe no universo (maior %d)" % maior)


# ------------------------------------------------------------------ T9

func test_pedra_colada_gira_na_casa_do_batatao() -> void:
	var lv := _f(_mapa([[2, 1]]), [["grileiro", 4, 2]], ["batatao"])
	var r := resolver(lv, [_bat(2, 2, CIMA)])
	_chk_cells(r, "batatao", [[3, 2], [4, 2], [5, 2]])
	_chk_ric(r, Vector2i(2, 2), DIREITA)
	_chk_hit(r, 0, 1, 1)


func test_pedra_colada_e_segunda_pedra_colada_nao_andam() -> void:
	var lv := _f(_mapa([[2, 1], [3, 2]]), [["grileiro", 4, 2]], ["batatao"])
	var r := resolver(lv, [_bat(2, 2, CIMA)])
	_chk_cells(r, "batatao", [])
	_chk_ric(r, Vector2i(2, 2), DIREITA)
	eq(vida(r, 4, 2), 2, "grileiro intacto")
	sem_evento(r, "hit")


# ------------------------------------------------------------------ T10

func test_poder_2_causa_2_de_dano_em_cada_acerto() -> void:
	for poder in [2, {"batatao": 2}]:
		var r := Rules.resolve(_lv_t1(), [_bat(0, 2, DIREITA)], poder)
		_chk_hit(r, 0, 2, 0)
		ok(_tem(r, "defeat", 0), "lenhador derrotado (%s)" % str(poder))
		_chk_hit(r, 1, 2, 0)
		ok(_tem(r, "defeat", 1), "grileiro derrotado (%s)" % str(poder))
		_chk_hit(r, 2, 2, 1)
		eq(r["win"], false, "trator sobrevive com 1 (%s)" % str(poder))


# ------------------------------------------------------------------ T11

func test_ricochet_tem_so_kind_cell_e_dir_e_no_maximo_um_por_act() -> void:
	var casos: Array = []
	casos.append([resolver(_lv_t2(), [_bat(2, 4, CIMA)])])
	var lv3 := _f(_mapa([[2, 2]]), [["lenhador", 5, 5]], ["batatao"])
	for b in [_bat(2, 5, CIMA), _bat(0, 2, DIREITA), _bat(2, 0, BAIXO), _bat(5, 2, ESQUERDA)]:
		casos.append([resolver(lv3, [b])])
	casos.append([resolver(_f(_mapa([[2, 1]]), [["grileiro", 4, 2]], ["batatao"]), [_bat(2, 2, CIMA)])])
	for c in casos:
		var rs := _evs(c[0], "ricochet")
		eq(rs.size(), 1, "um ricochet por act")
		for ev in rs:
			var chaves: Array = ev.keys()
			chaves.sort()
			eq(chaves, ["cell", "dir", "kind"], "ricochet sem id/pos")
			eq(typeof(ev.get("cell", null)), TYPE_VECTOR2I, "cell é Vector2i")
			eq(typeof(ev.get("dir", null)), TYPE_INT, "dir é int")


# ------------------------------------------------------------------ T12

func test_alcance_e_igual_a_act_cells_e_nao_depende_de_invasores() -> void:
	var casos := [
		[_lv_t2(), _bat(2, 4, CIMA)],
		[_f(_mapa([[2, 2]]), [["lenhador", 5, 5]], ["batatao"]), _bat(2, 5, CIMA)],
		[_f(_mapa([[2, 2]]), [["lenhador", 5, 5]], ["batatao"]), _bat(5, 2, ESQUERDA)],
		[_f(_mapa([], {0: ".....#"}), [["lenhador", 4, 5]], ["batatao"]), _bat(0, 0, DIREITA)],
		[_f(_mapa([[2, 1], [3, 2]]), [["grileiro", 4, 2]], ["batatao"]), _bat(2, 2, CIMA)],
	]
	for c in casos:
		var lv: Dictionary = c[0]
		var p: Dictionary = c[1]
		var r := resolver(lv, [p])
		var a := _act(r, "batatao")
		var reach := Rules.reach_cells(lv, [p], p)
		ok(not a.is_empty(), "act existe")
		eq(reach, a.get("cells", null), "reach_cells == act.cells")
		var vazio: Dictionary = lv.duplicate(true)
		vazio["enemies"] = []
		eq(Rules.reach_cells(vazio, [p], p), reach, "alcance igual sem invasores")
	var p9 := _bat(2, 2, CIMA)
	eq(Rules.reach_cells(casos[4][0], [p9], p9), [], "T9b: alcance vazio")


func test_alcance_considera_guardiao_no_caminho_depois_do_giro() -> void:
	var lv := _f(_mapa([[2, 1]]), [["lenhador", 3, 2], ["grileiro", 5, 2]], ["batatao", "boitata"])
	var p := _bat(2, 4, CIMA)
	var bt := g("boitata", 4, 2)
	eq(Rules.reach_cells(lv, [p, bt], p), _cs([[2, 3], [2, 2], [3, 2]]), "com o Boitatá a bola para antes")
	eq(Rules.reach_cells(lv, [p], p), _cs([[2, 3], [2, 2], [3, 2], [4, 2], [5, 2]]), "sem ele segue até a borda")


# ------------------------------------------------------------------ T13

func test_bola_passa_sobre_rio_e_trilha_e_acerta_invasor_na_agua() -> void:
	var lv := _f(_mapa([], {2: ".~~~=."}), [["grileiro", 2, 2], ["lenhador", 4, 2]], ["batatao"])
	var r := resolver(lv, [_bat(0, 2, DIREITA)])
	_chk_cells(r, "batatao", [[1, 2], [2, 2], [3, 2], [4, 2], [5, 2]])
	_chk_hit(r, 0, 1, 1, Vector2i(2, 2))
	_chk_hit(r, 1, 1, 0)
	ok(_tem(r, "defeat", 1), "lenhador na trilha derrotado")
	sem_evento(r, "splash")


# ------------------------------------------------------------------ T14

func test_bola_acerta_drone_e_nao_para_nele() -> void:
	var lv := _f(_mapa(), [["drone", 2, 1], ["lenhador", 4, 1]], ["batatao"])
	var r := resolver(lv, [_bat(0, 1, DIREITA)])
	_chk_hit(r, 0, 1, 0)
	ok(_tem(r, "defeat", 0), "drone derrotado")
	_chk_hit(r, 1, 1, 0)
	ok(_tem(r, "defeat", 1), "lenhador depois do drone derrotado")
	eq(r["win"], true, "vitória")


# ------------------------------------------------------------------ T15

func test_bola_nao_move_turista_nem_derruba_trator() -> void:
	var lv := _f(_mapa([], {4: "..~..."}), [["turista", 1, 4], ["trator", 3, 4]], ["batatao"])
	var r := resolver(lv, [_bat(0, 4, DIREITA)])
	_chk_hit(r, 0, 1, 1)
	_chk_hit(r, 1, 1, 2)
	sem_evento(r, "move")
	sem_evento(r, "firm")
	sem_evento(r, "splash")
	eq(vida(r, 1, 4), 1, "turista continua em (1,4)")


# ------------------------------------------------------------------ T16

func test_caramelo_empurra_e_batatao_acerta_na_casa_nova() -> void:
	var lv := _f(_mapa(), [["grileiro", 1, 2]], ["caramelo", "batatao"])
	var ps := [g("caramelo", 1, 0, BAIXO), _bat(0, 3, DIREITA)]
	var r := resolver(lv, ps)
	_chk_cells(r, "caramelo", [[1, 1], [1, 2], [1, 3], [1, 4], [1, 5]])
	var hc := _hit(r, 0, "caramelo")
	ok(not hc.is_empty(), "latido acerta")
	if not hc.is_empty():
		eq(hc["dmg"], 1, "latido 1")
		eq(hc["hp"], 1, "hp 1")
	var mv := _evs(r, "move")
	ok(mv.size() >= 1, "o grileiro anda")
	if mv.size() >= 1:
		eq(mv[0]["from"], Vector2i(1, 2), "move from")
		eq(mv[0]["to"], Vector2i(1, 3), "move to")
	_chk_cells(r, "batatao", [[1, 3], [2, 3], [3, 3], [4, 3], [5, 3]])
	_chk_hit(r, 0, 1, 0, Vector2i(1, 3))
	ok(_tem(r, "defeat", 0), "grileiro derrotado pela bola")
	eq(r["win"], true, "vitória em combo")
	var so := resolver(lv, [_bat(0, 3, DIREITA)])
	eq(so["win"], false, "só o Batatão: o grileiro está fora do caminho")


# ------------------------------------------------------------------ T17

func test_pegadas_nao_param_a_bola_e_batatao_acerta_na_pegada() -> void:
	var lv := _f(_mapa(), [["lenhador", 0, 2]], ["curupira", "batatao"])
	var r := resolver(lv, [g("curupira", 0, 0, BAIXO), _bat(3, 2, ESQUERDA)])
	var pg := _evs(r, "pegadas")
	eq(pg.size(), 1, "um evento pegadas")
	if pg.size() == 1:
		eq(pg[0]["cell"], Vector2i(0, 0), "pegadas.cell")
		eq(pg[0]["cells"], _cs([[0, 1], [0, 2], [0, 3]]), "pegadas.cells")
	_chk_cells(r, "batatao", [[2, 2], [1, 2], [0, 2]])
	_chk_hit(r, 0, 1, 0)
	ok(_tem(r, "defeat", 0), "lenhador derrotado")


func test_ricochet_depois_do_giro_a_bola_para_no_curupira() -> void:
	var lv := _f(_mapa([[0, 2]]), [["lenhador", 1, 1]], ["curupira", "batatao"])
	var r := resolver(lv, [g("curupira", 1, 0, DIREITA), _bat(3, 2, ESQUERDA)])
	var pg := _evs(r, "pegadas")
	eq(pg.size(), 1, "um evento pegadas")
	if pg.size() == 1:
		eq(pg[0]["cell"], Vector2i(1, 0), "pegadas.cell")
		eq(pg[0]["cells"], _cs([[2, 0], [3, 0], [4, 0]]), "pegadas.cells")
	_chk_cells(r, "batatao", [[2, 2], [1, 2], [1, 1]])
	_chk_ric(r, Vector2i(1, 2), CIMA)
	_chk_hit(r, 0, 1, 0)
	ok(_tem(r, "defeat", 0), "lenhador derrotado")


# ------------------------------------------------------------------ T18

func _lv_t18() -> Dictionary:
	return _f(_mapa([[2, 1]]), [["lenhador", 5, 2]], ["batatao", "boitata"])


func test_solucionador_com_batatao_rapido_igual_direto_igual_replay() -> void:
	var lv := _lv_t18()
	var fast := Rules.solve(lv, 1)
	var direct: Dictionary = Rules._solve(lv, 1, 99, 0, Rules.SEARCH_DIRECT)
	var forced: Dictionary = Rules._solve(lv, 1, 99, 0, Rules.SEARCH_FORCE_REPLAY)
	eq(fast["par"], 1, "par 1 (Batatão sozinho)")
	for o in [direct, forced]:
		eq(fast["par"], o["par"], "par igual")
		eq(fast["count"], o["count"], "count igual")
		eq(str(fast["by_size"]), str(o["by_size"]), "by_size igual")
		eq(str(fast["example"]), str(o["example"]), "exemplo igual")
	ok(fast["count"] > 0, "há soluções com o Batatão")


func test_resolve_batatao_sozinho_vence_e_com_boitata_no_caminho_nao() -> void:
	var lv := _lv_t18()
	eq(resolver(lv, [_bat(2, 4, CIMA)])["win"], true, "ricochete acerta o lenhador")
	eq(resolver(lv, [_bat(2, 4, CIMA), g("boitata", 4, 2)])["win"], false, "guardião barra a bola")


# ------------------------------------------------------------------ T19

func _tem_metodo(script: Script, nome: String) -> bool:
	for m in script.get_script_method_list():
		if m["name"] == nome:
			return true
	return false


func test_idle_batatao_na_fase_do_giro() -> void:
	var actions: Script = load(ACTIONS)
	ok(_tem_metodo(actions, "idle_batatao"), "actions.gd define idle_batatao(level, enemy_cells, p)")
	if not _tem_metodo(actions, "idle_batatao"):
		return
	var p := _bat(2, 4, CIMA)
	var lv1 := _f(_mapa([[2, 0]]), [["lenhador", 5, 1]], ["batatao"])
	var lv2 := _f(_mapa([[2, 0]]), [["lenhador", 0, 0]], ["batatao"])
	eq(actions.idle_batatao(lv1, Rules.enemy_start_cells(lv1), p), false, "invasor em (5,1) está no caminho")
	eq(actions.idle_batatao(lv2, Rules.enemy_start_cells(lv2), p), true, "invasor em (0,0) fora do caminho")


func test_idle_batatao_garante_nenhum_hit_do_batatao() -> void:
	var actions: Script = load(ACTIONS)
	ok(_tem_metodo(actions, "idle_batatao"), "actions.gd define idle_batatao(level, enemy_cells, p)")
	if not _tem_metodo(actions, "idle_batatao"):
		return
	var rng := RandomNumberGenerator.new()
	rng.seed = 19
	var parados := 0
	var ocupados := 0
	for _k in 40:
		var grid: Array = []
		for _y in 6:
			grid.append([".", ".", ".", ".", ".", "."])
		for _i in rng.randi_range(0, 8):
			grid[rng.randi_range(0, 5)][rng.randi_range(0, 5)] = "#"
		var rows: Array = []
		for y in 6:
			rows.append("".join(grid[y]))
		var inim: Array = []
		var usadas := {}
		for _i in rng.randi_range(1, 4):
			var x := rng.randi_range(0, 5)
			var y := rng.randi_range(0, 5)
			if rows[y][x] == "." and not usadas.has(Vector2i(x, y)):
				usadas[Vector2i(x, y)] = true
				inim.append([["lenhador", "grileiro", "trator"][rng.randi() % 3], x, y])
		var lv := _f(rows, inim, ["batatao"])
		var starts := Rules.enemy_start_cells(lv)
		for y in 6:
			for x in 6:
				if rows[y][x] != "." or starts.has(Vector2i(x, y)):
					continue
				for d in 4:
					var p := _bat(x, y, d)
					var idle: bool = actions.idle_batatao(lv, starts, p)
					var r := resolver(lv, [p])
					var teve := not _hit_algum(r)
					if idle:
						parados += 1
						ok(teve, "idle_batatao true mas a bola acertou: %s dir %d mapa %s" % [str(Vector2i(x, y)), d, str(rows)])
					else:
						ocupados += 1
	ok(parados > 100 and ocupados > 100, "casos dos dois tipos (%d parados, %d com efeito)" % [parados, ocupados])


## true se algum hit tem source batatao.
func _hit_algum(r: Dictionary) -> bool:
	for ev in _evs(r, "hit"):
		if ev.get("source", "") == "batatao":
			return true
	return false
