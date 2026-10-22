extends RefCounted
## Regras puras do Caramelo e os Lendários (sem interface).
## O mesmo código é usado pelo jogo e pelo solucionador de fases.

const SIZE := 6
const DIRS := [Vector2i(0, -1), Vector2i(1, 0), Vector2i(0, 1), Vector2i(-1, 0)]
const DIAGS := [Vector2i(1, 1), Vector2i(1, -1), Vector2i(-1, 1), Vector2i(-1, -1)]
const ORTHO := [Vector2i(0, -1), Vector2i(1, 0), Vector2i(0, 1), Vector2i(-1, 0)]

## Ordem fixa de ação dos guardiões.
const ORDER := ["caramelo", "saci", "iara"]

const ENEMY_HP := {"lenhador": 1, "grileiro": 2, "turista": 2, "trator": 3}

const MATA := "."
const RIO := "~"
const PEDRA := "#"


static func inside(p: Vector2i) -> bool:
	return p.x >= 0 and p.y >= 0 and p.x < SIZE and p.y < SIZE


static func tile(level: Dictionary, p: Vector2i) -> String:
	return level["map"][p.y][p.x]


static func order_index(gtype: String) -> int:
	return ORDER.find(gtype)


static func enemy_start_cells(level: Dictionary) -> Dictionary:
	var cells := {}
	for e in level["enemies"]:
		cells[Vector2i(e["x"], e["y"])] = true
	return cells


## Devolve "" se pode posicionar, ou o motivo em português se não pode.
static func placement_error(level: Dictionary, placements: Array, gtype: String, cell: Vector2i, ignore_index := -1) -> String:
	if not inside(cell):
		return "Fora do mapa."
	var t := tile(level, cell)
	if t == PEDRA:
		return "Pedra não dá para ocupar."
	if enemy_start_cells(level).has(cell):
		return "Já tem invasor aí."
	if gtype == "iara" and t != RIO:
		return "A Iara só fica no rio."
	if gtype != "iara" and t == RIO:
		return "Só a Iara fica no rio."
	for i in placements.size():
		if i == ignore_index:
			continue
		var other: Dictionary = placements[i]
		var oc: Vector2i = other["cell"]
		if oc == cell:
			return "Já tem guardião aí."
		if oc.y == cell.y:
			return "Só um guardião por linha."
		if oc.x == cell.x:
			return "Só um guardião por coluna."
	return ""


## Casas que cada guardião alcança (para mostrar o alcance antes de resolver).
static func reach_cells(level: Dictionary, placements: Array, p: Dictionary) -> Array:
	var cells := []
	var occ := {}
	for q in placements:
		occ[q["cell"]] = true
	match p["type"]:
		"caramelo":
			var d: Vector2i = DIRS[p.get("dir", 0)]
			var c: Vector2i = p["cell"] + d
			while inside(c) and tile(level, c) != PEDRA and not occ.has(c):
				cells.append(c)
				c += d
		"saci":
			for d in DIAGS:
				for k in [1, 2]:
					var c: Vector2i = p["cell"] + d * k
					if not inside(c) or tile(level, c) == PEDRA:
						break
					cells.append(c)
		"iara":
			for y in SIZE:
				for x in SIZE:
					var c := Vector2i(x, y)
					if tile(level, c) == RIO and c != p["cell"]:
						cells.append(c)
			for d in ORTHO:
				var c: Vector2i = p["cell"] + d
				if inside(c) and tile(level, c) != PEDRA and not cells.has(c):
					cells.append(c)
	return cells


static func new_enemies(level: Dictionary) -> Array:
	var list := []
	var i := 0
	for e in level["enemies"]:
		list.append({
			"id": i,
			"type": e["type"],
			"pos": Vector2i(e["x"], e["y"]),
			"hp": ENEMY_HP[e["type"]],
			"alive": true,
		})
		i += 1
	return list


static func _enemy_at(enemies: Array, p: Vector2i) -> Dictionary:
	for e in enemies:
		if e["alive"] and e["pos"] == p:
			return e
	return {}


static func _free(level: Dictionary, enemies: Array, occ: Dictionary, p: Vector2i) -> bool:
	if not inside(p):
		return false
	if tile(level, p) == PEDRA:
		return false
	if occ.has(p):
		return false
	return _enemy_at(enemies, p).is_empty()


static func _damage(e: Dictionary, dmg: int, kind: String, events: Array) -> int:
	e["hp"] -= dmg
	events.append({"kind": kind, "id": e["id"], "dmg": dmg, "hp": max(e["hp"], 0), "pos": e["pos"]})
	if e["hp"] <= 0:
		e["alive"] = false
		events.append({"kind": "defeat", "id": e["id"], "pos": e["pos"]})
	return 1


static func _push(level: Dictionary, enemies: Array, occ: Dictionary, e: Dictionary, d: Vector2i, events: Array) -> int:
	if e["type"] == "trator":
		events.append({"kind": "firm", "id": e["id"], "pos": e["pos"]})
		return 0
	var slide: bool = e["type"] == "turista"
	while true:
		var nxt: Vector2i = e["pos"] + d
		if not _free(level, enemies, occ, nxt):
			return _damage(e, 1, "bump", events)
		events.append({"kind": "move", "id": e["id"], "from": e["pos"], "to": nxt})
		e["pos"] = nxt
		if tile(level, nxt) == RIO:
			events.append({"kind": "splash", "id": e["id"], "pos": nxt})
			return 0
		if not slide:
			return 0
	return 0


## Resolve a fase. Devolve {win, events, combo, enemies}.
static func resolve(level: Dictionary, placements: Array, power: int) -> Dictionary:
	var enemies := new_enemies(level)
	var events := []
	var occ := {}
	for p in placements:
		occ[p["cell"]] = true
	var combo := 0
	for gtype in ORDER:
		for p in placements:
			if p["type"] != gtype:
				continue
			var cells := reach_cells(level, placements, p)
			events.append({"kind": "act", "guardian": gtype, "cell": p["cell"], "cells": cells})
			match gtype:
				"caramelo":
					var d: Vector2i = DIRS[p.get("dir", 0)]
					var targets := []
					for k in range(cells.size() - 1, -1, -1):
						var e := _enemy_at(enemies, cells[k])
						if not e.is_empty():
							targets.append(e)
					for e in targets:
						combo += _damage(e, power, "hit", events)
						if e["alive"]:
							combo += _push(level, enemies, occ, e, d, events)
				"saci":
					for c in cells:
						var e := _enemy_at(enemies, c)
						if not e.is_empty():
							combo += _damage(e, power, "hit", events)
				"iara":
					for e in enemies:
						if not e["alive"]:
							continue
						var pos: Vector2i = e["pos"]
						if tile(level, pos) == RIO:
							combo += _damage(e, power * 2, "drown", events)
						elif abs(pos.x - p["cell"].x) + abs(pos.y - p["cell"].y) == 1:
							combo += _damage(e, power, "hit", events)
	var win := true
	for e in enemies:
		if e["alive"]:
			win = false
	return {"win": win, "events": events, "combo": combo, "enemies": enemies}


static func stars(win: bool, power: int, used: int, par: int) -> int:
	if not win:
		return 0
	if power > 1:
		return 1
	if used <= par:
		return 3
	return 2


# ---------------------------------------------------------------- solucionador

## Procura soluções puras (poder 1). Devolve {par, count, example, full_count}.
## par = menor número de guardiões que vence; count = soluções com esse número.
static func solve(level: Dictionary, power := 1, max_size := 99) -> Dictionary:
	var hand: Array = level["hand"]
	var result := {"par": -1, "count": 0, "example": [], "by_size": {}}
	var n := hand.size()
	for size in range(1, min(n, max_size) + 1):
		var total := 0
		var example := []
		for mask in range(1, 1 << n):
			if _bits(mask) != size:
				continue
			var subset := []
			for i in n:
				if mask & (1 << i):
					subset.append(hand[i])
			subset.sort_custom(func(a, b): return order_index(a) < order_index(b))
			var found := []
			total += _search(level, subset, 0, [], power, found)
			if example.is_empty() and not found.is_empty():
				example = found[0]
		result["by_size"][size] = total
		if total > 0 and result["par"] == -1:
			result["par"] = size
			result["count"] = total
			result["example"] = example
	return result


static func _bits(m: int) -> int:
	var c := 0
	while m > 0:
		c += m & 1
		m >>= 1
	return c


static func _search(level: Dictionary, subset: Array, idx: int, placed: Array, power: int, found: Array) -> int:
	if idx == subset.size():
		var r := resolve(level, placed, power)
		if r["win"]:
			if found.size() < 1:
				found.append(placed.duplicate(true))
			return 1
		return 0
	var gtype: String = subset[idx]
	var total := 0
	for y in SIZE:
		for x in SIZE:
			var cell := Vector2i(x, y)
			if placement_error(level, placed, gtype, cell) != "":
				continue
			var dirs := [0, 1, 2, 3] if gtype == "caramelo" else [0]
			for d in dirs:
				placed.append({"type": gtype, "cell": cell, "dir": d})
				total += _search(level, subset, idx + 1, placed, power, found)
				placed.pop_back()
	return total
