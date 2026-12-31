class_name ResolveState
extends RefCounted
## Estado mutável de uma resolução (RULES 3). Puro: sem Node, cena ou sorte.

const Grid = preload("res://scripts/rules/grid.gd")
const Enemies = preload("res://scripts/data/enemies.gd")
const Guardians = preload("res://scripts/data/guardians.gd")

var level: Dictionary
var placements: Array
var power  # int (vale para todos) ou Dictionary {guardian_id: poder}
var enemies: Array = []  # [{id, type, pos: Vector2i, hp, alive}]
## Casas com guardião. Dictionary (Vector2i -> true) no jogo; no solucionador, um OccView.
## Regras só podem perguntar `occ.has(c)` (o OccView anota cada pergunta; ver Rules._search_inc).
var occ = {}
var pegadas := {}  # Vector2i -> true (Curupira)
var fogo := {}  # Vector2i -> true (Mula)
var sujo := {}  # Vector2i -> true (rio sujo do Garimpeiro)
var escudos := {}  # id do invasor -> int
var shield_by := {}  # id do invasor com escudo -> id do Influencer que o deu
var dance := {}  # Vector2i -> true: diagonais dos Bois-bumbás (RULES 4.16)
var actor_bonus := 0  # +1 enquanto age um par do Boi (RULES 4.16.4); quem escreve é Rules._act_with
var period := "dia"
var events: Array = []
var combo := 0
## false = não guarda eventos (o solucionador só olha quem sobrou vivo). Nenhuma regra lê
## `events`, então desligar o registro não muda o resultado da resolução.
var record_events := true

## Campos que uma resolução escreve. reset() e copy_from() tratam cada um; tests/test_solver.gd
## falha se aparecer variável nova no script que não esteja aqui ou em FIXED_FIELDS.
const MUTABLE_FIELDS := ["placements", "enemies", "occ", "pegadas", "fogo", "sujo", "escudos",
	"shield_by", "dance", "actor_bonus", "period", "events", "combo"]
## Campos que não mudam durante uma resolução.
const FIXED_FIELDS := ["level", "power", "record_events"]


## Ocupação que anota as casas perguntadas (`reads`). Se um guardião posicionado depois não
## cai em nenhuma casa perguntada, a parte da resolução já feita não muda (Rules._search_inc).
class OccView:
	extends RefCounted
	var cells := {}
	var reads := {}

	func has(c: Vector2i) -> bool:
		reads[c] = true
		return cells.has(c)


func _init(p_level: Dictionary, p_placements: Array, p_power) -> void:
	level = p_level
	power = p_power
	reset(p_placements)


## Volta ao estado inicial de uma resolução com outros posicionamentos, sem realocar
## o objeto (o solucionador reaproveita um só estado). Precisa zerar TUDO que uma
## resolução escreve: novo campo mutável aqui = nova linha aqui.
## Quem chama põe os invasores depois (Rules.resolve / Rules.solve).
func reset(p_placements: Array) -> void:
	placements = p_placements
	enemies = []
	period = level.get("period", "dia")
	occ = {}
	for p in placements:
		occ[p["cell"]] = true
	pegadas.clear()
	fogo.clear()
	sujo.clear()
	escudos.clear()
	shield_by.clear()
	dance.clear()
	actor_bonus = 0
	events = []
	combo = 0


## Copia o meio de uma resolução (para o solucionador continuar dali em vários ramos).
## Quem chama costuma trocar `occ` e `placements` depois. Mesma regra de reset: novo
## campo mutável = nova linha aqui.
func copy_from(o: ResolveState) -> void:
	placements = o.placements
	occ = o.occ
	enemies = o.enemies.duplicate(true)
	pegadas = o.pegadas.duplicate()
	fogo = o.fogo.duplicate()
	sujo = o.sujo.duplicate()
	escudos = o.escudos.duplicate()
	shield_by = o.shield_by.duplicate()
	dance = o.dance.duplicate()
	actor_bonus = o.actor_bonus
	period = o.period
	events = o.events.duplicate(true)
	combo = o.combo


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


## Das casas `cells`, as que têm guardião com ação (nunca passivo). Só para o conteúdo de eventos
## (a roda do Boi-bumbá, RULES 4.16): o resultado de uma ação nunca depende disto.
func acting_cells(cells: Array) -> Array:
	var out := []
	for c in cells:
		for p in placements:
			if p["cell"] == c and not Guardians.GUARDIANS[p["type"]]["passive"]:
				out.append(c)
	return out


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
	if not record_events:
		return
	var ev := {"kind": kind}
	ev.merge(data)
	events.append(ev)


## Aplica dano (RULES 3.3). `source` (id do guardião) só vai no evento `hit`. Golpe de guardião
## (`hit`, `drown`) soma +1 no marcado da Caipora (4.15.5) e +1 se quem age é par do Boi (4.16.4),
## antes do escudo; dano de ambiente é sempre o pedido.
func damage(e: Dictionary, dmg: int, kind: String, source: String = "") -> void:
	if kind == "hit" or kind == "drown":
		dmg += actor_bonus
		if e.has("mark"):
			dmg += 1
	var shield: int = escudos.get(e["id"], 0)
	if shield > 0:
		escudos[e["id"]] = shield - 1
		if record_events:
			emit("shield_block", {"id": e["id"], "pos": e["pos"]})
		dmg -= 1
		if dmg <= 0:
			return
	e["hp"] -= dmg
	# Os eventos só são montados se vão ser gravados (emit não faria nada; P11, desempenho).
	if record_events:
		var data := {"id": e["id"], "dmg": dmg, "hp": max(e["hp"], 0), "pos": e["pos"]}
		if kind == "hit":
			data["source"] = source
		emit(kind, data)
	combo += 1
	if e["hp"] <= 0:
		e["alive"] = false
		if record_events:
			emit("defeat", {"id": e["id"], "pos": e["pos"]})
		drop_shields(e)


## Derrotado o Influencer `e`, somem os escudos que ele deu e ainda não foram gastos (RULES 5).
func drop_shields(e: Dictionary) -> void:
	if shield_by.is_empty():
		return
	for o in enemies:
		if shield_by.get(o["id"], -1) == e["id"]:
			shield_by.erase(o["id"])
			if escudos.get(o["id"], 0) > 0:
				escudos[o["id"]] = 0
				emit("shield_lost", {"id": o["id"], "pos": o["pos"]})


## Move um invasor 1 casa em `dir` (RULES 3.4); o Turista repete até parar.
func move(e: Dictionary, dir: Vector2i, kind := "move") -> void:
	var row: Dictionary = Enemies.row_of(e)
	if row["immovable"]:
		if record_events:
			emit("firm", {"id": e["id"], "pos": e["pos"]})
		return
	if row["flying"]:
		return
	while _enter(e, row, e["pos"] + dir, kind):
		if not row["slides"]:
			return


## Soltura do ET (RULES 4.13.5): o movimento 3.4 com `dest` = a casa-alvo (não precisa ser
## vizinha), passos 2 a 6 e sem passo 7 (o Turista não desliza). Quem chama já tratou o
## firme (passo 1) e o que voa (4.13.4). Evento `drop` no lugar de `move`.
func drop(e: Dictionary, dest: Vector2i) -> void:
	_enter(e, Enemies.row_of(e), dest, "drop")


## Passos 2 a 6 de RULES 3.4 para entrar em `nxt`. true = entrou, está vivo e fora do rio
## (o movimento pode continuar, passo 7); false = o movimento termina.
func _enter(e: Dictionary, row: Dictionary, nxt: Vector2i, kind: String) -> bool:
	if not is_free(nxt):
		damage(e, 1, "bump")
		return false
	if pegadas.has(nxt):
		damage(e, 1, "tonto")
		return false
	if record_events:
		emit(kind, {"id": e["id"], "from": e["pos"], "to": nxt})
	e["pos"] = nxt
	if fogo.has(nxt):
		damage(e, 1, "burn")
		if not e["alive"]:
			return false
	if Grid.tile(level, nxt) == Grid.RIO:
		if row["dirties_river"] and not sujo.has(nxt):  # RULES 5.1 item 4
			sujo[nxt] = true
			if record_events:
				emit("dirty", {"id": e["id"], "pos": nxt, "cells": [nxt]})
		if record_events:
			emit("splash", {"id": e["id"], "pos": nxt})
		return false
	return true
