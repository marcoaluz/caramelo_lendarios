extends RefCounted
## Ações dos guardiões (RULES 4). Uma dupla reach_<id>/act_<id> por guardião;
## o despacho por tabela fica em scripts/rules.gd. Puro e determinístico.
## Passivos usam phase0_<id>(st, p); invasores com passivo, phase0_enemy_<id>(st, e).
## idle_<id>(level, enemy_cells, p) é opcional e só serve à poda do solucionador.
## Ocupação: `occ` (em reach_<id> e st.occ) pode ser Dictionary ou ResolveState.OccView;
## só pergunte `occ.has(c)`. Ações não leem `st.placements` (o solucionador roda ações com
## só parte dos guardiões posicionados; ver Rules._search_inc).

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


# ---------------------------------------------------------------- Iara (RULES 4.6)

## Todos os rios (ordem de leitura), depois vizinhos ortogonais que não sejam pedra.
static func reach_iara(level: Dictionary, _occ, p: Dictionary) -> Array:
	var cells := []
	var cell: Vector2i = p["cell"]
	var rows: Array = level["map"]
	for y in Grid.SIZE:
		# Mesmo que testar Grid.tile casa a casa, mas a busca pelo "~" roda em C++ (P04).
		var row: String = rows[y]
		var x := row.find(Grid.RIO)
		while x != -1 and x < Grid.SIZE:
			var c := Vector2i(x, y)
			if c != cell:
				cells.append(c)
			x = row.find(Grid.RIO, x + 1)
	for d in Grid.ORTHO:
		var c: Vector2i = cell + d
		if Grid.inside(c) and Grid.tile(level, c) != Grid.PEDRA and not cells.has(c):
			cells.append(c)
	return cells


## Invasor no rio leva 2 x P (Afogou); fora do rio e colado na Iara leva P.
static func act_iara(st: ResolveState, p: Dictionary, _cells: Array) -> void:
	var pw := st.power_of("iara")
	var cell: Vector2i = p["cell"]
	for e in st.enemies:
		if not e["alive"]:
			continue
		var pos: Vector2i = e["pos"]
		if Grid.tile(st.level, pos) == Grid.RIO:
			st.damage(e, pw * 2, "drown", "iara")
		elif abs(pos.x - cell.x) + abs(pos.y - cell.y) == 1:
			st.damage(e, pw, "hit", "iara")
