extends RefCounted
## Regras puras do Caramelo e os Lendários (sem interface).
## O mesmo código é usado pelo jogo e pelo solucionador de fases.

const Grid = preload("res://scripts/rules/grid.gd")

const SIZE := Grid.SIZE
const DIRS := Grid.DIRS
const DIAGS := Grid.DIAGS
const ORTHO := Grid.ORTHO

const MATA := Grid.MATA
const RIO := Grid.RIO
const PEDRA := Grid.PEDRA

const Guardians = preload("res://scripts/data/guardians.gd")
const Enemies = preload("res://scripts/data/enemies.gd")
const Terrain = preload("res://scripts/data/terrain.gd")
const State = preload("res://scripts/rules/state.gd")
const Actions = preload("res://scripts/rules/actions.gd")

## Despacho por tabela: id habilitado -> Callable de Actions (act_<id> / reach_<id>).
static var _act: Dictionary = _build_dispatch("act_")
static var _reach: Dictionary = _build_dispatch("reach_")
## Fase 0 (RULES 3.1): phase0_enemy_<id>(st, e) dos invasores, depois phase0_<id>(st, p) dos passivos.
static var _phase0_enemy: Dictionary = _build_enemy_phase0()
static var _phase0: Dictionary = _build_dispatch("phase0_")
## Ids habilitados, não passivos e com ação, na ordem global de ação (RULES 3.2).
static var _order: Array = _build_order()


static func _build_dispatch(prefix: String) -> Dictionary:
	var script: Script = Actions
	var names := {}
	for m in script.get_script_method_list():
		names[m["name"]] = true
	var table := {}
	for id in Guardians.GUARDIANS:
		var row: Dictionary = Guardians.GUARDIANS[id]
		if row["enabled"] and names.has(prefix + id):
			table[id] = Callable(Actions, prefix + id)
	return table


static func _build_enemy_phase0() -> Dictionary:
	var script: Script = Actions
	var names := {}
	for m in script.get_script_method_list():
		names[m["name"]] = true
	var table := {}
	for id in Enemies.ENEMIES:
		var row: Dictionary = Enemies.ENEMIES[id]
		if row["enabled"] and names.has("phase0_enemy_" + id):
			table[id] = Callable(Actions, "phase0_enemy_" + id)
	return table


static func _build_order() -> Array:
	var ids := []
	for id in Guardians.GUARDIANS:
		var row: Dictionary = Guardians.GUARDIANS[id]
		if row["enabled"] and not row["passive"] and _act.has(id):
			ids.append(id)
	ids.sort_custom(func(a, b): return Guardians.GUARDIANS[a]["order"] < Guardians.GUARDIANS[b]["order"])
	return ids



static func inside(p: Vector2i) -> bool:
	return Grid.inside(p)


static func tile(level: Dictionary, p: Vector2i) -> String:
	return Grid.tile(level, p)


## Coluna "Ordem" da RULES 3.2; -1 se o guardião não existe.
static func order_index(gtype: String) -> int:
	if not Guardians.GUARDIANS.has(gtype):
		return -1
	var row: Dictionary = Guardians.GUARDIANS[gtype]
	return row["order"]


## Número mostrado na interface: posição relativa na mão ("P" para passivo). RULES 3.2.
static func relative_order(hand: Array, gtype: String) -> String:
	if not Guardians.GUARDIANS.has(gtype):
		return ""
	var row: Dictionary = Guardians.GUARDIANS[gtype]
	if row["passive"]:
		return "P"
	var rank := 1
	var seen := {}
	for other in hand:
		if seen.has(other) or other == gtype or not Guardians.GUARDIANS.has(other):
			continue
		seen[other] = true
		var orow: Dictionary = Guardians.GUARDIANS[other]
		if not orow["passive"] and orow["order"] < row["order"]:
			rank += 1
	return str(rank)


static func enemy_start_cells(level: Dictionary) -> Dictionary:
	var cells := {}
	for e in level["enemies"]:
		cells[Vector2i(e["x"], e["y"])] = true
	return cells


## Devolve "" se pode posicionar, ou o motivo em português se não pode.
static func placement_error(level: Dictionary, placements: Array, gtype: String, cell: Vector2i, ignore_index := -1) -> String:
	if not inside(cell):
		return "Fora do mapa."
	var terr: Dictionary = Terrain.TERRAIN[tile(level, cell)]
	if not terr["land_guardian"] and not terr["water_guardian"]:
		return terr["deny"]
	if enemy_start_cells(level).has(cell):
		return "Já tem invasor aí."
	var g: Dictionary = Guardians.GUARDIANS[gtype]
	if g["aquatic"]:
		if not terr["water_guardian"]:
			return "%s %s só fica no rio." % [String(g["article"]).capitalize(), g["name"]]
	elif not terr["land_guardian"]:
		return terr["deny"]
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
	var occ := {}
	for q in placements:
		occ[q["cell"]] = true
	var gid: String = p["type"]
	if not _reach.has(gid):
		return []
	var fn: Callable = _reach[gid]
	return fn.call(level, occ, p)


static func new_enemies(level: Dictionary) -> Array:
	var list := []
	var i := 0
	for e in level["enemies"]:
		list.append({
			"id": i,
			"type": e["type"],
			"pos": Vector2i(e["x"], e["y"]),
			"hp": Enemies.ENEMIES[e["type"]]["hp"],
			"alive": true,
		})
		i += 1
	return list


## Resolve a fase. Devolve {win, events, combo, enemies}.
static func resolve(level: Dictionary, placements: Array, power) -> Dictionary:
	var st := State.new(level, placements, power)
	st.enemies = new_enemies(level)
	_run_phase0(st)
	for gid in _order:
		var act: Callable = _act[gid]
		for p in placements:
			if p["type"] != gid:
				continue
			var cells := reach_cells(level, placements, p)
			st.emit("act", {"guardian": gid, "cell": p["cell"], "cells": cells})
			act.call(st, p, cells)
	var win := true
	for e in st.enemies:
		if e["alive"]:
			win = false
	return {"win": win, "events": st.events, "combo": st.combo, "enemies": st.enemies}


## Fase 0 na ordem da RULES 3.1: invasores (rio sujo, escudos), depois passivos (pegadas).
static func _run_phase0(st: State) -> void:
	for e in st.enemies:
		if _phase0_enemy.has(e["type"]):
			var fe: Callable = _phase0_enemy[e["type"]]
			fe.call(st, e)
	for gid in _phase0:
		for p in st.placements:
			if p["type"] == gid:
				var fp: Callable = _phase0[gid]
				fp.call(st, p)


static func stars(win: bool, power, used: int, par: int) -> int:
	if not win:
		return 0
	if _any_boosted(power):
		return 1
	if used <= par:
		return 3
	return 2


## Poder int > 1, ou Dictionary com algum guardião acima de 1 (RULES 7).
static func _any_boosted(power) -> bool:
	if power is Dictionary:
		var d: Dictionary = power
		for k in d:
			if int(d[k]) > 1:
				return true
		return false
	return int(power) > 1


# ---------------------------------------------------------------- solucionador

## Procura soluções puras (poder 1). Devolve {par, count, example, full_count}.
## par = menor número de guardiões que vence; count = soluções com esse número.
static func solve(level: Dictionary, power = 1, max_size := 99) -> Dictionary:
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


static func _search(level: Dictionary, subset: Array, idx: int, placed: Array, power, found: Array) -> int:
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
			var dirs := [0, 1, 2, 3] if Guardians.GUARDIANS[gtype]["directional"] else [0]
			for d in dirs:
				placed.append({"type": gtype, "cell": cell, "dir": d})
				total += _search(level, subset, idx + 1, placed, power, found)
				placed.pop_back()
	return total
