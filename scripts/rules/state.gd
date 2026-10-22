class_name ResolveState
extends RefCounted
## Estado mutável de uma resolução (RULES 3). Puro: sem Node, cena ou sorte.

const Grid = preload("res://scripts/rules/grid.gd")
const Enemies = preload("res://scripts/data/enemies.gd")

var level: Dictionary
var placements: Array
var power  # int (vale para todos) ou Dictionary {guardian_id: poder}
var enemies: Array = []  # [{id, type, pos: Vector2i, hp, alive}]
var occ := {}  # Vector2i -> true (casas com guardião)
var pegadas := {}  # Vector2i -> true (Curupira)
var fogo := {}  # Vector2i -> true (Mula)
var sujo := {}  # Vector2i -> true (rio sujo do Garimpeiro)
var escudos := {}  # id do invasor -> int
var period := "dia"
var events: Array = []
var combo := 0


func _init(p_level: Dictionary, p_placements: Array, p_power) -> void:
	level = p_level
	placements = p_placements
	power = p_power
	period = p_level.get("period", "dia")
	for p in placements:
		occ[p["cell"]] = true


## Poder de um guardião: int vale para todos; Dictionary usa 1 se faltar.
func power_of(gid: String) -> int:
	if power is Dictionary:
		var d: Dictionary = power
		return int(d.get(gid, 1))
	return int(power)


## Invasor vivo na casa, ou {} se vazia.
func enemy_at(c: Vector2i) -> Dictionary:
	for e in enemies:
		if e["alive"] and e["pos"] == c:
			return e
	return {}


## Casa dentro do mapa, sem pedra, sem guardião e sem invasor vivo.
func is_free(c: Vector2i) -> bool:
	if not Grid.inside(c):
		return false
	if Grid.tile(level, c) == Grid.PEDRA:
		return false
	if occ.has(c):
		return false
	return enemy_at(c).is_empty()


func emit(kind: String, data: Dictionary) -> void:
	var ev := {"kind": kind}
	ev.merge(data)
	events.append(ev)


## Aplica dano (RULES 3.3). `source` (id do guardião) só vai no evento `hit`.
func damage(e: Dictionary, dmg: int, kind: String, source: String = "") -> void:
	var shield: int = escudos.get(e["id"], 0)
	if shield > 0:
		escudos[e["id"]] = shield - 1
		emit("shield_block", {"id": e["id"], "pos": e["pos"]})
		dmg -= 1
		if dmg <= 0:
			return
	e["hp"] -= dmg
	var data := {"id": e["id"], "dmg": dmg, "hp": max(e["hp"], 0), "pos": e["pos"]}
	if kind == "hit":
		data["source"] = source
	emit(kind, data)
	combo += 1
	if e["hp"] <= 0:
		e["alive"] = false
		emit("defeat", {"id": e["id"], "pos": e["pos"]})


## Move um invasor 1 casa em `dir` (RULES 3.4); o Turista repete até parar.
func move(e: Dictionary, dir: Vector2i, kind := "move") -> void:
	var row: Dictionary = Enemies.ENEMIES[e["type"]]
	if row["immovable"]:
		emit("firm", {"id": e["id"], "pos": e["pos"]})
		return
	if row["flying"]:
		return
	while true:
		var nxt: Vector2i = e["pos"] + dir
		if not is_free(nxt):
			damage(e, 1, "bump")
			return
		if pegadas.has(nxt):
			damage(e, 1, "tonto")
			return
		emit(kind, {"id": e["id"], "from": e["pos"], "to": nxt})
		e["pos"] = nxt
		if fogo.has(nxt):
			damage(e, 1, "burn")
			if not e["alive"]:
				return
		if Grid.tile(level, nxt) == Grid.RIO:
			if row["dirties_river"]:
				sujo[nxt] = true
				emit("dirty", {"cells": [nxt]})
			emit("splash", {"id": e["id"], "pos": nxt})
			return
		if not row["slides"]:
			return
