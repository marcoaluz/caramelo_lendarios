extends RefCounted
## Ações dos guardiões (RULES 4). Uma dupla reach_<id>/act_<id> por guardião;
## o despacho por tabela fica em scripts/rules.gd. Puro e determinístico.
## Passivos usam phase0_<id>(st, p); invasores com passivo, phase0_enemy_<id>(st, e).
## idle_<id>(level, enemy_cells, p) é opcional e só serve à poda do solucionador.
## Ocupação: `occ` (em reach_<id> e st.occ) pode ser Dictionary ou ResolveState.OccView;
## só pergunte `occ.has(c)`. Ações não leem `st.placements` (o solucionador roda ações com
## só parte dos guardiões posicionados; ver Rules._search_inc).
## Alcance: act_<id>(st, p, cells) só altera (dano, movimento, derrota) invasores vivos que,
## quando a ação começa, estão numa casa de `cells` (o reach_<id> com a mesma ocupação).
## E reach_<id>(level, occ, p) ⊆ reach_<id>(level, {}, p): outros guardiões só encurtam o
## alcance. O solucionador depende dos dois (Rules, otimização 6); tests/test_solver.gd confere.

const Grid = preload("res://scripts/rules/grid.gd")
const Enemies = preload("res://scripts/data/enemies.gd")


# ---------------------------------------------------------------- Caramelo (RULES 4.1)

## Linha a partir da vizinha até pedra, guardião ou borda; ordem perto -> longe.
static func reach_caramelo(level: Dictionary, occ, p: Dictionary) -> Array:
	var cells := []
	var d: Vector2i = Grid.DIRS[p.get("dir", 0)]
	var c: Vector2i = p["cell"] + d
	while Grid.inside(c) and Grid.tile(level, c) != Grid.PEDRA and not occ.has(c):
		cells.append(c)
		c += d
	return cells


## Do mais distante para o mais próximo: dano P e depois empurrão de 1 casa.
static func act_caramelo(st: ResolveState, p: Dictionary, cells: Array) -> void:
	var d: Vector2i = Grid.DIRS[p.get("dir", 0)]
	var pw := st.power_of("caramelo")
	var targets := []
	for k in range(cells.size() - 1, -1, -1):
		var e := st.enemy_at(cells[k])
		if not e.is_empty():
			targets.append(e)
	for e in targets:
		st.damage(e, pw, "hit", "caramelo")
		if e["alive"]:
			st.move(e, d)


## Para o solucionador (P04, poda das direções "paradas"): true se act_caramelo com certeza
## não faz nada quando ele é o primeiro a agir e os invasores estão em `enemy_cells`.
## Prova: act_caramelo só mexe em invasores que estão em `cells` (reach_caramelo); com
## guardiões no mapa a linha só encurta (occ só acrescenta parada), então basta olhar a
## linha com occ vazio. Mudou act_caramelo ou reach_caramelo? Revise esta função
## (tests/test_solver.gd confere a propriedade em casos sorteados).
static func idle_caramelo(level: Dictionary, enemy_cells: Dictionary, p: Dictionary) -> bool:
	for c in reach_caramelo(level, {}, p):
		if enemy_cells.has(c):
			return false
	return true


# ---------------------------------------------------------------- Saci (RULES 4.2)

## Quatro diagonais, até 2 casas; o raio para em pedra ou borda.
static func reach_saci(level: Dictionary, _occ, p: Dictionary) -> Array:
	var cells := []
	var cell: Vector2i = p["cell"]
	for d in Grid.DIAGS:
		for k in range(1, 3):
			var c: Vector2i = cell + d * k
			if not Grid.inside(c) or Grid.tile(level, c) == Grid.PEDRA:
				break
			cells.append(c)
	return cells


static func act_saci(st: ResolveState, _p: Dictionary, cells: Array) -> void:
	var pw := st.power_of("saci")
	for c in cells:
		var e := st.enemy_at(c)
		if not e.is_empty():
			st.damage(e, pw, "hit", "saci")


# ---------------------------------------------------------------- Batatão (RULES 4.4)

const BATATAO_MAX_STEPS := 12

## Percurso da bola: {cells, ric_at, ric_cell, ric_dir}. `ric_at` = quantos passos já foram
## dados quando a bola gira (-1 = sem giro). Só pergunta `occ.has(n)` para casas dentro do
## grid que não são Pedra, na ordem do caminho (contrato do OccView).
static func _batatao_walk(level: Dictionary, occ, p: Dictionary) -> Dictionary:
	var cells := []
	var dir: int = p.get("dir", 0)
	var c: Vector2i = p["cell"]
	var out := {"cells": cells, "ric_at": -1, "ric_cell": c, "ric_dir": dir}
	var turned := false
	while true:
		var n: Vector2i = c + Grid.DIRS[dir]
		if not Grid.inside(n):
			break
		if Grid.tile(level, n) == Grid.PEDRA:
			if turned:
				break
			turned = true
			dir = (dir + 1) % 4
			out["ric_at"] = cells.size()
			out["ric_cell"] = c
			out["ric_dir"] = dir
			continue
		if occ.has(n):
			break
		cells.append(n)
		c = n
		if cells.size() >= BATATAO_MAX_STEPS:
			break
	return out


## Casas dos passos, na ordem (= act.cells).
static func reach_batatao(level: Dictionary, occ, p: Dictionary) -> Array:
	return _batatao_walk(level, occ, p)["cells"]


## Dano P em cada passo (inclusive drone); não move ninguém. O `ricochet` sai no momento do giro.
static func act_batatao(st: ResolveState, p: Dictionary, cells: Array) -> void:
	var ric_at := -1
	var ric := {}
	if st.record_events:
		ric = _batatao_walk(st.level, st.occ, p)
		ric_at = ric["ric_at"]
	var pw := st.power_of("batatao")
	if ric_at == 0:
		st.emit("ricochet", {"cell": ric["ric_cell"], "dir": ric["ric_dir"]})
	for k in cells.size():
		var e := st.enemy_at(cells[k])
		if not e.is_empty():
			st.damage(e, pw, "hit", "batatao")
		if ric_at == k + 1:
			st.emit("ricochet", {"cell": ric["ric_cell"], "dir": ric["ric_dir"]})


## Para o solucionador (poda das direções "paradas"): true se act_batatao com certeza não
## acerta ninguém quando ele é o primeiro a agir e os invasores estão em `enemy_cells`.
## Prova: act_batatao só fere invasores em `cells`. O percurso só consulta occ para decidir
## parar; com qualquer occ ele é idêntico ao de occ vazio até a primeira casa ocupada e aí
## termina, ou seja, é prefixo do caminho com occ vazio (mesmo giro, se chegou a ele).
## Basta olhar o caminho com occ vazio. Mudou _batatao_walk? Revise esta função
## (tests/test_batatao.gd confere a propriedade em casos sorteados).
static func idle_batatao(level: Dictionary, enemy_cells: Dictionary, p: Dictionary) -> bool:
	for c in reach_batatao(level, {}, p):
		if enemy_cells.has(c):
			return false
	return true


# ---------------------------------------------------------------- Boitatá (RULES 4.5)

## F: trilhas ligadas por Trilha às brasas (vizinhas ortogonais), em ordem de leitura.
## Depende só do mapa (nem `occ` nem invasores contam).
static func reach_boitata(level: Dictionary, _occ, p: Dictionary) -> Array:
	var seen := {}
	var stack: Array = []
	for d in Grid.ORTHO:
		var b: Vector2i = p["cell"] + d
		if Grid.inside(b) and Grid.tile(level, b) == Grid.TRILHA and not seen.has(b):
			seen[b] = true
			stack.append(b)
	while not stack.is_empty():
		var c: Vector2i = stack.pop_back()
		for d in Grid.ORTHO:
			var n: Vector2i = c + d
			if Grid.inside(n) and Grid.tile(level, n) == Grid.TRILHA and not seen.has(n):
				seen[n] = true
				stack.append(n)
	var cells := []
	for y in Grid.SIZE:
		for x in Grid.SIZE:
			if seen.has(Vector2i(x, y)):
				cells.append(Vector2i(x, y))
	return cells


## Cada invasor terrestre em F leva 2 x P, em ordem de leitura; não move nem deixa fogo.
static func act_boitata(st: ResolveState, _p: Dictionary, cells: Array) -> void:
	if cells.is_empty():
		return
	st.emit("blaze", {"cells": cells})
	var pw := st.power_of("boitata")
	for c in cells:
		var e := st.enemy_at(c)
		if e.is_empty() or Enemies.ENEMIES[e["type"]]["flying"]:
			continue
		st.damage(e, 2 * pw, "hit", "boitata")


# ---------------------------------------------------------------- Curupira (RULES 4.3)

## Pegadas: 3 casas à frente; para (sem marcar) em borda, pedra ou guardião; rio conta
## para o limite mas não recebe pegada. Perto -> longe. Depende só de mapa, casa, direção e guardiões.
static func reach_curupira(level: Dictionary, occ, p: Dictionary) -> Array:
	var cells := []
	var d: Vector2i = Grid.DIRS[p.get("dir", 0)]
	var c: Vector2i = p["cell"]
	for _k in 3:
		c += d
		if not Grid.inside(c) or Grid.tile(level, c) == Grid.PEDRA or occ.has(c):
			break
		if Grid.tile(level, c) != Grid.RIO:
			cells.append(c)
	return cells


## Fase 0: marca as pegadas e emite sempre um `pegadas` (mesmo vazio).
static func phase0_curupira(st: ResolveState, p: Dictionary) -> void:
	var cells: Array = reach_curupira(st.level, st.occ, p)
	for c in cells:
		st.pegadas[c] = true
	if st.record_events:
		st.emit("pegadas", {"cell": p["cell"], "cells": cells})


# ---------------------------------------------------------------- Rio sujo (RULES 5.1)

## Casas de rio que um Garimpeiro com início em `start` suja na fase 0: a própria casa (se for
## rio) e as vizinhas ortogonais de rio, em ordem de leitura. Só depende do mapa.
static func garimpeiro_cells(level: Dictionary, start: Vector2i) -> Array:
	var cells := []
	for c in [start + Grid.ORTHO[0], start + Grid.ORTHO[3], start, start + Grid.ORTHO[1], start + Grid.ORTHO[2]]:
		var cc: Vector2i = c
		if Grid.inside(cc) and Grid.tile(level, cc) == Grid.RIO:
			cells.append(cc)
	return cells  # cima, esquerda, ele, direita, baixo = ordem de leitura


## S0 (RULES 5.1): união das casas sujas na fase 0 por todos os Garimpeiros da fase.
## Depende só do mapa e do início dos Garimpeiros.
static func s0(level: Dictionary) -> Dictionary:
	var out := {}
	for e in level["enemies"]:
		if Enemies.ENEMIES[e["type"]]["dirties_river"]:
			for c in garimpeiro_cells(level, Vector2i(e["x"], e["y"])):
				out[c] = true
	return out


## Fase 0 do Garimpeiro: suja as casas dele; `dirty` só com as casas novas, nada se não há.
static func phase0_enemy_garimpeiro(st: ResolveState, e: Dictionary) -> void:
	var fresh := []
	for c in garimpeiro_cells(st.level, e["pos"]):
		if not st.sujo.has(c):
			st.sujo[c] = true
			fresh.append(c)
	if not fresh.is_empty():
		st.emit("dirty", {"id": e["id"], "pos": e["pos"], "cells": fresh})


# ---------------------------------------------------------------- Influencer (RULES 5)

## Fase 0: invasores vivos ortogonalmente vizinhos ao início dele ganham escudo 1 (`shield`).
static func phase0_enemy_influencer(st: ResolveState, e: Dictionary) -> void:
	var pos: Vector2i = e["pos"]
	for o in st.enemies:
		var op: Vector2i = o["pos"]
		if o["alive"] and o["id"] != e["id"] and abs(op.x - pos.x) + abs(op.y - pos.y) == 1 				and st.escudos.get(o["id"], 0) == 0:
			st.escudos[o["id"]] = 1
			st.shield_by[o["id"]] = e["id"]
			st.emit("shield", {"id": o["id"], "pos": op})


# ---------------------------------------------------------------- Iara (RULES 4.6)

## Rios fora de S0 (menos o da Iara; os de S0 colados nela ficam como vizinhas), em ordem de
## leitura, depois vizinhos ortogonais que não sejam pedra (RULES 4.6 item 5).
static func reach_iara(level: Dictionary, _occ, p: Dictionary) -> Array:
	var cells := []
	var cell: Vector2i = p["cell"]
	var rows: Array = level["map"]
	var dirty0 := s0(level)
	for y in Grid.SIZE:
		# Mesmo que testar Grid.tile casa a casa, mas a busca pelo "~" roda em C++ (P04).
		var row: String = rows[y]
		var x := row.find(Grid.RIO)
		while x != -1 and x < Grid.SIZE:
			var c := Vector2i(x, y)
			if c != cell and not dirty0.has(c):
				cells.append(c)
			x = row.find(Grid.RIO, x + 1)
	for d in Grid.ORTHO:
		var c: Vector2i = cell + d
		if Grid.inside(c) and Grid.tile(level, c) != Grid.PEDRA and not cells.has(c):
			cells.append(c)
	return cells


## Invasor terrestre em rio limpo leva 2 x P (Afogou); senão, ortogonalmente colado (terra ou
## rio sujo) leva P. Rio sujo é terra para a Iara. Drone (voa): nada. RULES 4.6.
static func act_iara(st: ResolveState, p: Dictionary, _cells: Array) -> void:
	var pw := st.power_of("iara")
	var cell: Vector2i = p["cell"]
	for e in st.enemies:
		if not e["alive"] or Enemies.ENEMIES[e["type"]]["flying"]:
			continue
		var pos: Vector2i = e["pos"]
		if Grid.tile(st.level, pos) == Grid.RIO and not st.sujo.has(pos):
			st.damage(e, pw * 2, "drown", "iara")
		elif abs(pos.x - cell.x) + abs(pos.y - cell.y) == 1:
			st.damage(e, pw, "hit", "iara")


# ---------------------------------------------------------------- Galafuz (RULES 4.8)

## Todo rio do mapa menos a casa dele, em ordem de leitura. Depende só do mapa e da casa.
static func reach_galafuz(level: Dictionary, _occ, p: Dictionary) -> Array:
	var cells := []
	var rows: Array = level["map"]
	for y in Grid.SIZE:
		var row: String = rows[y]
		var x := row.find(Grid.RIO)
		while x != -1 and x < Grid.SIZE:
			var c := Vector2i(x, y)
			if c != p["cell"]:
				cells.append(c)
			x = row.find(Grid.RIO, x + 1)
	return cells


## Invasor terrestre em qualquer rio (sujo ou não) leva P; na ordem da lista. Drone: nada.
static func act_galafuz(st: ResolveState, p: Dictionary, _cells: Array) -> void:
	var pw := st.power_of("galafuz")
	for e in st.enemies:
		if not e["alive"] or Enemies.ENEMIES[e["type"]]["flying"]:
			continue
		var pos: Vector2i = e["pos"]
		if pos != p["cell"] and Grid.tile(st.level, pos) == Grid.RIO:
			st.damage(e, pw, "hit", "galafuz")
