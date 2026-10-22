extends RefCounted
## Geometria do grid 6x6 (RULES 1). Puro, sem estado.

const SIZE := 6
const DIRS := [Vector2i(0, -1), Vector2i(1, 0), Vector2i(0, 1), Vector2i(-1, 0)]
const DIAGS := [Vector2i(1, 1), Vector2i(1, -1), Vector2i(-1, 1), Vector2i(-1, -1)]
const ORTHO := [Vector2i(0, -1), Vector2i(1, 0), Vector2i(0, 1), Vector2i(-1, 0)]

const MATA := "."
const RIO := "~"
const PEDRA := "#"
const TRILHA := "="


static func inside(p: Vector2i) -> bool:
	return p.x >= 0 and p.y >= 0 and p.x < SIZE and p.y < SIZE


static func tile(level: Dictionary, p: Vector2i) -> String:
	return level["map"][p.y][p.x]
