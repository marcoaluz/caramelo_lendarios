extends RefCounted
## Ações dos guardiões (RULES 4). Uma dupla reach_<id>/act_<id> por guardião;
## o despacho por tabela fica em scripts/rules.gd. Puro e determinístico.
## Passivos usam phase0_<id>(st, p); invasores com passivo, phase0_enemy_<id>(st, e).

const Grid = preload("res://scripts/rules/grid.gd")


# ---------------------------------------------------------------- Caramelo (RULES 4.1)

## Linha a partir da vizinha até pedra, guardião ou borda; ordem perto -> longe.
static func reach_caramelo(level: Dictionary, occ: Dictionary, p: Dictionary) -> Array:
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


# ---------------------------------------------------------------- Saci (RULES 4.2)

## Quatro diagonais, até 2 casas; o raio para em pedra ou borda.
static func reach_saci(level: Dictionary, _occ: Dictionary, p: Dictionary) -> Array:
	var cells := []
	for d in Grid.DIAGS:
		for k in [1, 2]:
			var c: Vector2i = p["cell"] + d * k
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


# ---------------------------------------------------------------- Iara (RULES 4.6)

## Todos os rios (ordem de leitura), depois vizinhos ortogonais que não sejam pedra.
static func reach_iara(level: Dictionary, _occ: Dictionary, p: Dictionary) -> Array:
	var cells := []
	for y in Grid.SIZE:
		for x in Grid.SIZE:
			var c := Vector2i(x, y)
			if Grid.tile(level, c) == Grid.RIO and c != p["cell"]:
				cells.append(c)
	for d in Grid.ORTHO:
		var c: Vector2i = p["cell"] + d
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
