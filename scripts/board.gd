extends Control
## Tabuleiro 6×6: desenha terreno, alcance, guardiões, invasores e efeitos.
## Com arte (data/arte.json) desenha pisos, sprites e fichas; sem ela, formas e letras.

signal cell_tapped(cell: Vector2i)
## P23: guardião já posicionado arrastado de `from` até `to` (fora do grid = `OUTSIDE`).
signal cell_dragged(from: Vector2i, to: Vector2i)

const OUTSIDE := Vector2i(-9, -9)
const DRAG_MIN_PX := 12.0

const Rules = preload("res://scripts/rules.gd")
const Guardians = preload("res://scripts/data/guardians.gd")
const Enemies = preload("res://scripts/data/enemies.gd")
const Terrain = preload("res://scripts/data/terrain.gd")
const Actions = preload("res://scripts/rules/actions.gd")
const ArtCatalog = preload("res://scripts/ui/art_catalog.gd")
const BoardArt = preload("res://scripts/ui/board_art.gd")
const Signatures = preload("res://scripts/ui/signatures.gd")
const Fonts = preload("res://scripts/ui/fonts.gd")

## ESTILO_ARTE §15.4: entrada do texto flutuante (cresce e salta) e contorno sépia.
const FLOATER_ENTER := 0.30     # entrada, em 1x; teto 0,4
const FLOATER_LIFE := 1.1       # vida total
const FLOATER_POP_FROM := 0.5   # escala inicial
const FLOATER_HOP := 0.12       # salto, em fração da casa
const FLOATER_OUTLINE := 8
const TEXT_OUTLINE := Color("#3A2A20")
const CHAIN_OUTLINE := 10
const FRAME_PAD := 0.12  # casas reservadas de cada lado para a moldura (o resto sai na margem)
const FRAME_WOOD := 0.2  # espessura da madeira, em casas

const COL_MATA_A := Color(0.30, 0.55, 0.25)
const COL_MATA_B := Color(0.27, 0.50, 0.23)
const COL_RIO: Color = Terrain.TERRAIN["~"]["color"]
const COL_RIO_SUJO := Color(0.42, 0.50, 0.55)  # rio sujo (RULES 5.1), provisório
const COL_PEDRA: Color = Terrain.TERRAIN["#"]["color"]
const COL_TRILHA: Color = Terrain.TERRAIN["="]["color"]
const COL_FOGO := Color(0.90, 0.30, 0.12)  # fogo da Mula (RULES 4.12), provisório
const DIRTY_TINT := Color(1.3, 1.05, 0.75)   # lama mais quente: não se confunde com a mata
const TRAIL_TINT := Color(0.88, 0.76, 0.60)  # terra batida: não parece casa realçada


const FROG_TINT := Color(0.62, 1.05, 0.55)  # invasor virado sapo pela Cuca (RULES 4.14.13)
const CHAIN_TEXT := "Cadeia!"
const BLINK_TIME := 0.8
const BLINK_PERIOD := 0.2
const BLINK_LOW := 0.35

var level: Dictionary = {}
var placements: Array = []
## Estado visual dos invasores: {id, type, hp, max_hp, alive, vis: Vector2, alpha}
var enemies: Array = []
var beam_cells: Array = []
var beam_color := Color.WHITE
var active_cell := Vector2i(-1, -1)
var error_cell := Vector2i(-1, -1)
var show_reach := true
var floaters: Array = []  # {text, pos: Vector2 (px), t, color, size}
var dirty_cells := {}  # Vector2i -> true: rio sujo durante a resolução (eventos `dirty`)
var fire_cells := {}  # Vector2i -> true: fogo da Mula durante a resolução (eventos `fire_trail`)
var ball_pos := Vector2(-9, -9)  # bola do Batatão em casas (x < -5 = escondida)
var shake := 0.0
var combo_text := ""
var combo_t := 0.0
var combo_hold := false    # passo a passo: o "Cadeia!" fica parado até o próximo toque (CARTOES §5.3)
var blink_ids: Array = []  # sobreviventes da derrota em ordem de leitura (CARTOES §5.1)
var blink_left := 0.0      # segundos de pisca-pisca que faltam (0 = parado)
var step_arrow: Dictionary = {}  # passo a passo: {from, to} do move/pull/drop (CARTOES §5.3)
var step_arrow_color := Color.WHITE
var hint: Dictionary = {}  # {type, cell, dir}: casa de um guardião da solução (botão Dica)
var resolving := false     # resolução em andamento (ligado/desligado pela tela Jogo)
var resolved := false      # invasores na posição final: a pré-visualização não vale mais
var aiming := ""           # tipo do guardião com alvo (ET) esperando o 2º toque: a zona aparece sempre
## P23: prévia do que o guardião recém-posicionado faria sozinho ({} = sem prévia);
## {key, events, cells, arrows, marks}. O cache é por (tipo, casa, direção, alvo) + Poder.
var preview: Dictionary = {}
var preview_computes := 0
var drag_enabled := false  # "Arrastar para posicionar": guardião do tabuleiro pode ser arrastado
var drag_ghost := ""       # tipo do guardião sendo arrastado (desenhado sob o dedo)
var drag_pos := Vector2.ZERO
var _preview_cache := {}
var _press_cell := Vector2i(-1, -1)
var _press_pos := Vector2.ZERO
var _boto_key := ""        # cache do alvo provável do Boto (recalcula quando a mão muda)
var _boto_targets: Array = []
var _guest_key := "-"      # cache dos alvos da Cuca e da Caipora (recalcula quando a mão muda)
var _guest_targets := {"frog": [], "mark": []}
var dancing := {}          # casas de quem está na roda do Boi-bumbá durante a resolução

## P-ARTE: catálogo e ajuste "Arte". A fase usa arte se o cenário dela tiver (decidido em set_level).
var art: RefCounted = ArtCatalog.load_from()
var art_enabled := true
var painter := BoardArt.new()
var frame_tint := Color.WHITE  # enfeite da moldura (MONETIZACAO §3)
var _art_on := false

var _font: Font


func _ready() -> void:
	_font = Fonts.title_font()
	mouse_filter = Control.MOUSE_FILTER_STOP


func set_level(lv: Dictionary) -> void:
	level = lv
	placements = []
	hint = {}
	aiming = ""
	preview = {}
	_preview_cache = {}
	drag_ghost = ""
	_press_cell = Vector2i(-1, -1)
	_boto_key = ""
	_boto_targets = []
	_guest_key = "-"
	_art_on = uses_art()
	painter.catalog = art
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS if _art_on else CanvasItem.TEXTURE_FILTER_PARENT_NODE
	reset_enemies()


func reset_enemies() -> void:
	enemies = []
	dirty_cells = {}
	fire_cells = {}
	dancing = {}
	for c in Actions.s0(level):  # pré-visualização: S0 já aparece suja (RULES 5.1 item 7)
		dirty_cells[c] = true
	for e in Rules.new_enemies(level):
		enemies.append({
			"id": e["id"], "type": e["type"], "hp": e["hp"], "max_hp": e["hp"],
			"alive": true, "vis": Vector2(e["pos"]), "alpha": 1.0,
		})
	beam_cells = []
	active_cell = Vector2i(-1, -1)
	floaters = []
	resolved = false
	combo_text = ""  # não carrega o combo de uma resolução/fase para a próxima
	combo_hold = false
	blink_ids = []
	blink_left = 0.0
	step_arrow = {}
	shake = 0.0
	ball_pos = Vector2(-9, -9)
	painter.reset()
	queue_redraw()


func uses_art() -> bool:
	return art != null and art.can_use_art(level, art_enabled)


## "sprite" (arte da peça), "token" (ficha do kit) ou "plain" (sem arte no tabuleiro).
func piece_look(id: String) -> String:
	if not uses_art():
		return "plain"
	return "sprite" if art.has_art(id) else "token"


## Piso pintado na casa (o rio sujo troca a textura da água); "" sem arte no tabuleiro.
func floor_path(cell: Vector2i) -> String:
	if not uses_art():
		return ""
	var t := Rules.tile(level, cell)
	if t == Rules.RIO and dirty_cells.has(cell):
		var mud: String = art.mark_path("rio_sujo")
		if mud != "":
			return mud
		# sem o arquivo da marca: o piso do rio, que _draw_art_cell tinge com DIRTY_TINT
	if t == Rules.TRILHA and not art.has_art(t):
		t = "."
	return art.tile_path(t, cell.x, cell.y)


func enemy(id: int) -> Dictionary:
	for e in enemies:
		if e["id"] == id:
			return e
	return {}


func cell_size() -> float:
	var span := Rules.SIZE + (2.0 * FRAME_PAD if _art_on else 0.0)
	return floor(min(size.x, size.y) / span)


func origin() -> Vector2:
	# CARTOES §7.4 (P68): grade no alto do board; a sobra vertical fica embaixo, onde abrem os balões.
	var cs := cell_size()
	return Vector2((size.x - cs * Rules.SIZE) / 2.0, FRAME_PAD * cs if _art_on else 0.0)


func cell_center(c: Vector2) -> Vector2:
	var cs := cell_size()
	return origin() + (c + Vector2(0.5, 0.5)) * cs


func add_floater(text: String, cell: Vector2, color := Color.WHITE, fsize := 30) -> void:
	var pos := cell_center(cell)
	if _art_on:
		pos.y -= cell_size() * 0.25  # o texto começa acima do rosto do personagem
	# na primeira fileira ele começa mais baixo, para não subir por cima da dica da fase
	pos.y = maxf(pos.y, origin().y + fsize + cell_size() * 0.6)
	floaters.append({"text": text, "pos": pos, "t": 0.0, "color": color, "size": fsize})


## CARTOES §5.5: "Cadeia!" no lugar do antigo contador; `hold` = parado (passo a passo).
func show_chain(hold := false) -> void:
	combo_text = CHAIN_TEXT
	combo_t = 0.0
	combo_hold = hold
	queue_redraw()


func clear_chain() -> void:
	combo_text = ""
	combo_hold = false
	queue_redraw()


## CARTOES §5.1: sobreviventes piscam 1,0 <-> 0,35 a cada 0,2 s por 0,8 s (tempo de jogo:
## o 2× divide pelo time_scale). `ids` ficam em `blink_ids` até o tabuleiro ser reiniciado.
func blink(ids: Array) -> void:
	blink_ids = ids.duplicate()
	blink_left = BLINK_TIME
	queue_redraw()


func _advance_blink(delta: float) -> void:
	blink_left = maxf(0.0, blink_left - delta)
	var on := blink_left <= 0.0 or int((BLINK_TIME - blink_left) / BLINK_PERIOD) % 2 == 0
	for id in blink_ids:
		var e := enemy(int(id))
		if not e.is_empty() and e["alive"]:
			e["alpha"] = 1.0 if on else BLINK_LOW


# ------------------------------------------------------------------ animação da arte
# Chamadas pela tela Jogo a partir dos eventos; sem arte não fazem nada.

## `act`: a assinatura do guardião (ESTILO_ARTE 14.2) e, se houver, o efeito na direção dele.
## `reached` são as casas do evento (o rastro de quem dispara no `act` cai nelas, nunca na
## casa de quem age). `peek`: o evento seguinte, quando o rastro vem dele (`charm`, `blaze`).
func art_act(gid: String, cell: Vector2i, reached: Array = [], peek: Dictionary = {}) -> void:
	if not _art_on:
		return
	var dir := Vector2.ZERO
	var rot := 0.0
	var flip := false
	for p in placements:
		if p["cell"] == cell and Guardians.GUARDIANS[p["type"]]["directional"]:
			var d := int(p.get("dir", 0))
			dir = Vector2(Rules.DIRS[d])
			flip = ArtCatalog.flip_h(false, d)  # MIGRACAO_ARTE §5: esquerda espelha, não gira
			rot = 0.0 if flip else (d - 1) * PI / 2.0
	painter.punch(BoardArt.guardian_key(cell), "act", dir, gid)
	painter.play(BoardArt.guardian_key(cell), gid, ArtCatalog.anim_for("act"))
	painter.add_effect(art.effect_for("act", gid), Vector2(cell) + dir * 0.7, rot, 1.0, flip)
	var tr := Signatures.trail(gid)
	if tr.get("on", "") == "act":
		_trail(gid, cell, reached)
	elif bool(tr.get("peek", false)) and str(peek.get("kind", "")) == str(tr["on"]):
		art_trail(gid, cell, peek)


## Rastro do guardião `gid` disparado pelo evento `ev` (`ricochet`, `gold`, `fire_trail`...).
func art_trail(gid: String, cell: Vector2i, ev: Dictionary) -> void:
	if not _art_on:
		return
	var tr := Signatures.trail(gid)
	var cells: Array = []
	if str(tr.get("cells", "")) == "pos":
		cells = [ev.get("pos", cell)]
	elif ev.has("cells"):
		cells = ev["cells"]
	else:
		cells = [ev.get("cell", cell)]
	_trail(gid, cell, cells)


## Curupira (passivo, sem `act`): a assinatura toca no `pegadas` (RULES 4.3).
func art_pegadas(cell: Vector2i, cells: Array) -> void:
	art_passive("curupira", cell, cells)


## Assinatura de um passivo no evento de fase 0 dele (`pegadas`, `mark`, `dance`).
func art_passive(gid: String, cell: Vector2i, cells: Array) -> void:
	if not _art_on:
		return
	painter.punch(BoardArt.guardian_key(cell), "act", _facing(cell), gid)
	_trail(gid, cell, cells)


## `frog`, `mark` e `dance` no estado desenhado: selo no invasor ou roda aberta. Devolve as
## casas de quem foi atingido ([] = ninguém). Usado pela animação e pelo passo a passo.
func apply_guest_event(ev: Dictionary) -> Array:
	if ev["kind"] == "dance":
		for c in ev["cells"]:
			dancing[c] = true
		return ev["cells"]
	var e := enemy(int(ev["id"]))
	if e.is_empty():
		return []
	e[str(ev["kind"])] = true
	return [Vector2i(ev["pos"])]


func _facing(cell: Vector2i) -> Vector2:
	for p in placements:
		if p["cell"] == cell and Guardians.GUARDIANS[p["type"]]["directional"]:
			return Vector2(Rules.DIRS[int(p.get("dir", 0))])
	return Vector2.ZERO


## ESTILO_ARTE 14.1/14.2: casas do rastro escalonadas na ordem de `cells`.
func _trail(gid: String, cell: Vector2i, cells: Array) -> void:
	var tr := Signatures.trail(gid)
	var shape := str(tr.get("shape", ""))
	if shape == "" or shape == "curve":
		return
	var list := _trail_cells(str(tr.get("cells", "event")), cell, cells)
	var start := float(tr.get("start", 0.0))
	var life := float(tr.get("life", 0.3))
	var count := int(tr.get("count", 1))
	if shape in ["heart", "coin"]:  # vários que saem da mesma casa
		var from := Vector2(cell) if shape == "heart" else Vector2(list[0]) if not list.is_empty() else Vector2(cell)
		var to := Vector2(list[0]) if not list.is_empty() else from
		if shape == "heart" and list.is_empty():
			return
		for k in count:
			painter.add_shape(shape, from, start + float(tr["stagger"]) * k, life, _extra(tr, {"to": to, "k": k}))
		return
	var st := Signatures.stagger_for(gid, list.size())
	for i in list.size():
		var delay := start + st * i
		if shape == "fx":
			painter.add_timed_effect(str(tr["fx"]), Vector2(list[i]), delay, life, float(tr.get("scale", 1.0)))
		else:
			painter.add_shape(shape, Vector2(list[i]), delay, life, _extra(tr, {}))


func _trail_cells(mode: String, cell: Vector2i, cells: Array) -> Array:
	var out: Array = []
	match mode:
		"grid":
			return [Vector2i.ZERO]
		"map_river":
			for y in Rules.SIZE:
				for x in Rules.SIZE:
					if Rules.tile(level, Vector2i(x, y)) == Rules.RIO:
						out.append(Vector2i(x, y))
			return out
	for c in cells:
		var v := Vector2i(c)
		if v == cell and mode != "pos":
			continue
		if mode == "river" and Rules.tile(level, v) != Rules.RIO:
			continue
		out.append(v)
	return out


## Campos de desenho do rastro (cor, tamanho...) mais `more`.
static func _extra(tr: Dictionary, more: Dictionary) -> Dictionary:
	var out := more.duplicate()
	for key in ["color", "core", "size", "count", "radius", "arc", "alpha", "rise", "hold"]:
		if tr.has(key):
			out[key] = tr[key]
	return out


## `hit`/`drown`/`bump`/`tonto`/`burn`: reação do invasor (14.3; pisca branco) mais o efeito.
func art_hit(kind: String, id: int) -> void:
	var e := enemy(id)
	if not _art_on or e.is_empty():
		return
	painter.punch(BoardArt.enemy_key(id), "hit", Vector2.ZERO, kind)
	painter.add_effect(art.effect_for(kind), e["vis"], 0.0, 0.75 if kind == "hit" else 1.0)
	art_react(kind, id)


## Reação animada do invasor ao evento (`move`/`pull`/`drop`, `drown`, `firm`), se ele tiver,
## mais a reação por código de 14.3 (corpo em `punches`, anel e fumaça em `effects`).
## Quem ficou sem vida para no último quadro até sair.
func art_react(kind: String, id: int) -> void:
	var e := enemy(id)
	if not _art_on or e.is_empty():
		return
	painter.play(BoardArt.enemy_key(id), e["type"], ArtCatalog.anim_for(kind), e["hp"] <= 0)
	var row: Dictionary = Signatures.REACTIONS.get(kind, {})
	if row.is_empty():
		return
	if not Signatures.reaction_body(kind).is_empty():
		painter.punch(BoardArt.enemy_key(id), "hit", Vector2.ZERO, kind)
	var fx: Dictionary = row.get("fx", {})
	if fx.is_empty():
		return
	var stagger := float(fx.get("stagger", 0.0))
	for k in (int(fx.get("count", 1)) if stagger > 0.0 else 1):
		painter.add_shape(str(fx["shape"]), e["vis"], stagger * k, float(fx["life"]), _extra(fx, {}))


## 14.7 item 5: o `defeat` corta a reação e o voo sai de onde a peça está.
func art_cut(id: int) -> void:
	var e := enemy(id)
	if _art_on and not e.is_empty():
		e["vis"] = Vector2(e["vis"]) + painter.cut(BoardArt.enemy_key(id))


func art_effect(kind: String, cell: Vector2) -> void:
	if _art_on:
		painter.add_effect(art.effect_for(kind), cell)


## Vitória: os guardiões pulam e quem tem animação comemora.
func art_cheer() -> void:
	if _art_on:
		painter.cheer_t = 0.0
		_play_guardians("win")


## Derrota: quem tem animação se assusta; false se ninguém no tabuleiro tem.
func art_scare() -> bool:
	return _art_on and _play_guardians("lose")


func _play_guardians(moment: String) -> bool:
	var any := false
	for p in placements:
		if painter.play(BoardArt.guardian_key(p["cell"]), p["type"], ArtCatalog.anim_for(moment)):
			any = true
	return any


## "Pular animação": some com efeitos e golpes em andamento.
func art_clear() -> void:
	painter.reset()
	queue_redraw()


func flash_error(c: Vector2i) -> void:
	error_cell = c
	queue_redraw()
	await get_tree().create_timer(0.5).timeout
	error_cell = Vector2i(-1, -1)
	queue_redraw()


func _process(delta: float) -> void:
	var dirty := false
	for f in floaters:
		f["t"] += delta
		dirty = true
	floaters = floaters.filter(func(f): return f["t"] < FLOATER_LIFE)
	if shake > 0.0:
		shake = max(0.0, shake - delta * 3.0)
		dirty = true
	if combo_text != "" and not combo_hold:
		combo_t += delta
		dirty = true
		if combo_t > 1.6:
			combo_text = ""
	if blink_left > 0.0:
		_advance_blink(delta)
		dirty = true
	if _art_on and is_visible_in_tree() and painter.advance(delta):
		dirty = true
	if dirty or not hint.is_empty():
		queue_redraw()


## Casa sob um ponto local (pode estar fora do grid).
func cell_at(pos: Vector2) -> Vector2i:
	var cs := cell_size()
	var local: Vector2 = pos - origin()
	return Vector2i(floor(local.x / cs), floor(local.y / cs))


func _placed_at(c: Vector2i) -> bool:
	for p in placements:
		if p["cell"] == c:
			return true
	return false


## Toque normal emite `cell_tapped` ao apertar. Com arrastar ligado, apertar num guardião
## posicionado espera: soltar na mesma casa = toque; soltar em outra = `cell_dragged`.
func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		var c := cell_at(event.position)
		if event.pressed:
			if not Rules.inside(c):
				return
			if drag_enabled and _placed_at(c) and not resolving:
				_press_cell = c
				_press_pos = event.position
			else:
				cell_tapped.emit(c)
			accept_event()
		elif _press_cell.x >= 0:
			var from := _press_cell
			_press_cell = Vector2i(-1, -1)
			drag_ghost = ""
			queue_redraw()
			var moved: bool = (event.position - _press_pos).length() >= DRAG_MIN_PX
			if c == from or not moved:
				cell_tapped.emit(from)
			else:
				cell_dragged.emit(from, c if Rules.inside(c) else OUTSIDE)
			accept_event()
	elif event is InputEventMouseMotion and _press_cell.x >= 0:
		if (event.position - _press_pos).length() >= DRAG_MIN_PX:
			for p in placements:
				if p["cell"] == _press_cell:
					drag_ghost = p["type"]
			drag_pos = event.position
			queue_redraw()


## Caipora e Boi-bumbá mudam o golpe dos outros: a prévia conta com eles se já estão no tabuleiro.
func preview_helpers(gid: String) -> Array:
	if Guardians.GUARDIANS[gid]["passive"]:
		return []
	return placements.filter(func(q): return q["type"] in ["caipora", "boi_bumba"])


## A prévia na tela conta com a Caipora ou o Boi-bumbá? (a chave dela lista os ajudantes no fim)
func preview_helped() -> bool:
	return (preview.get("key", []) as Array).size() > 4


## P23: o que `p` faria sozinho (Rules.resolve numa cópia da fase, só com ele). Não mexe em
## `placements`. Cache por (tipo, casa, direção, alvo) + Poder; `preview_computes` conta os cálculos.
func preview_alone(p: Dictionary, power: Variant) -> Dictionary:
	var helpers := preview_helpers(str(p["type"]))
	var key: Array = [p["type"], p["cell"], int(p.get("dir", 0)), p.get("target", null)]
	for q in helpers:
		key.append([q["type"], q["cell"]])
	var ck := var_to_str([key, power])
	if _preview_cache.has(ck):
		var hit: Dictionary = _preview_cache[ck]
		return hit
	preview_computes += 1
	var solo: Dictionary = p.duplicate(true)
	var res := {"key": key, "events": [], "cells": [], "arrows": [], "marks": []}
	if Rules.is_targeted(solo["type"]) and not solo.has("target"):
		res["cells"] = Rules.reach_cells(level, [solo], solo)  # ET sem alvo: só a zona
	else:
		var evs: Array = Rules.resolve(level.duplicate(true), helpers + [solo], power)["events"]
		res["events"] = evs
		_fill_preview(res, evs)
	_preview_cache[ck] = res
	return res


## Casas atingidas, setas e marcas (-N / ✕) a partir dos eventos; segue as posições dos invasores.
func _fill_preview(res: Dictionary, evs: Array) -> void:
	var pos := {}
	for e in Rules.new_enemies(level):
		pos[e["id"]] = Vector2i(e["pos"])
	var cells: Array = res["cells"]
	var arrows: Array = res["arrows"]
	var marks: Array = res["marks"]
	for ev in evs:
		var kind: String = ev["kind"]
		match kind:
			"act":
				cells.append_array(ev["cells"])
			"move", "pull", "drop":
				pos[ev["id"]] = Vector2i(ev["to"])
				arrows.append({"from": Vector2i(ev["from"]), "to": Vector2i(ev["to"])})
			"hit", "drown", "bump", "tonto", "burn":
				var at: Vector2i = ev.get("pos", pos.get(ev["id"], OUTSIDE))
				cells.append(at)
				marks.append({"cell": at, "text": "-%d" % int(ev.get("dmg", 1))})
			"defeat":
				var at2: Vector2i = ev.get("pos", pos.get(ev["id"], OUTSIDE))
				marks.append({"cell": at2, "text": ""})  # texto vazio = ✕


func _draw() -> void:
	if level.is_empty():
		return
	var cs := cell_size()
	var o := origin()
	if shake > 0.0:
		o += Vector2(sin(Time.get_ticks_msec() * 0.08), cos(Time.get_ticks_msec() * 0.11)) * shake * 6.0
	# terreno (à noite as casas ficam mais escuras; textos não, RULES 6.3)
	var night: bool = level.get("period", "dia") == "noite"
	var tint := Color.WHITE
	if night:
		tint = Color(0.52, 0.60, 0.98) if _art_on else Color(0.70, 0.70, 0.85)
	for y in Rules.SIZE:
		for x in Rules.SIZE:
			var c := Vector2i(x, y)
			var r := Rect2(o + Vector2(x, y) * cs, Vector2(cs, cs))
			var t := Rules.tile(level, c)
			if _art_on:
				_draw_art_cell(c, t, r, tint)
				continue
			var base := COL_MATA_A if (x + y) % 2 == 0 else COL_MATA_B
			draw_rect(r, base * tint)
			if t == Rules.RIO:
				draw_rect(r, (COL_RIO_SUJO if dirty_cells.has(c) else COL_RIO) * tint)
				for k in 3:
					var yy := r.position.y + cs * (0.28 + 0.22 * k)
					draw_line(Vector2(r.position.x + cs * 0.18, yy), Vector2(r.position.x + cs * 0.42, yy - cs * 0.05), Color(1, 1, 1, 0.35), 2.0)
					draw_line(Vector2(r.position.x + cs * 0.42, yy - cs * 0.05), Vector2(r.position.x + cs * 0.7, yy), Color(1, 1, 1, 0.35), 2.0)
			elif t == Rules.PEDRA:
				var pr := r.grow(-cs * 0.12)
				draw_rect(pr, COL_PEDRA * tint)
				draw_rect(Rect2(pr.position, Vector2(pr.size.x, pr.size.y * 0.25)), Color(1, 1, 1, 0.15))
				draw_rect(pr, Color(0, 0, 0, 0.35), false, 3.0)
			if t == Rules.TRILHA:
				draw_rect(r, COL_TRILHA * tint)
			if fire_cells.has(c):
				draw_rect(r, COL_FOGO * tint)
			draw_rect(r, Color(0, 0, 0, 0.12), false, 1.0)
	if _art_on:
		painter.draw_border(self, Rect2(o, Vector2(cs, cs) * Rules.SIZE), cs * FRAME_WOOD, tint * frame_tint)
	# alcance dos guardiões posicionados
	if previewing() or aiming != "":
		for p in placements:
			if not previewing() and p["type"] != aiming:
				continue
			var col: Color = Guardians.GUARDIANS[p["type"]]["color"]
			col.a = 0.22
			for c in Rules.reach_cells(level, placements, p):
				if p["type"] == "boto" and abs(c.x - p["cell"].x) + abs(c.y - p["cell"].y) > 3:
					continue  # RULES 4.7 item 8: a faixa 4 não aparece
				var cell_rect := Rect2(o + Vector2(c) * cs, Vector2(cs, cs))
				if p["type"] == "cobra":
					_draw_cobra_mark(c, cell_rect, col)
				else:
					draw_rect(cell_rect.grow(-2), col)
					if _art_on:  # sobre o piso pintado só o preenchimento some
						draw_rect(cell_rect.grow(-4), Color(col.lightened(0.45), 0.85), false, 3.0)
				if p["type"] == "mula" and Rules.tile(level, c) != Rules.RIO:
					_draw_fire_mark(cell_rect)
	# pegadas do Curupira (pré-visualização e resolução; RULES 4.3)
	for p in placements:
		if p["type"] == "curupira" and (previewing() or resolving):
			for c in Rules.reach_cells(level, placements, p):
				var pc := o + (Vector2(c) + Vector2(0.5, 0.5)) * cs
				if _art_on and _draw_art_footprints(pc, cs):
					continue
				draw_string(_font, pc + Vector2(-cs * 0.5, cs * 0.16), "↶", HORIZONTAL_ALIGNMENT_CENTER, cs, int(cs * 0.5), Color(1, 1, 1, 0.9))
	# caminho da bola do Batatão: linha tracejada laranja (RULES 4.4, item 9)
	if previewing():
		for p in placements:
			if p["type"] == "batatao":
				var from: Vector2 = o + (Vector2(p["cell"]) + Vector2(0.5, 0.5)) * cs
				for c in Rules.reach_cells(level, placements, p):
					var to: Vector2 = o + (Vector2(c) + Vector2(0.5, 0.5)) * cs
					draw_dashed_line(from, to, Color(1.0, 0.5, 0.1), 4.0, 8.0)
					from = to
	if ball_pos.x > -5.0:
		draw_circle(o + (ball_pos + Vector2(0.5, 0.5)) * cs, cs * 0.2, Color(1.0, 0.5, 0.1))
	# ação em andamento
	for c in beam_cells:
		var col := beam_color
		col.a = 0.5
		draw_rect(Rect2(o + Vector2(c) * cs, Vector2(cs, cs)).grow(-2), col)
	if not hint.is_empty():
		_draw_hint(o, cs)
	if _art_on:
		if previewing() and not preview.is_empty():
			_draw_preview_floor(o, cs)
		_draw_art_actors(o, cs)
	else:
		# guardiões
		for i in placements.size():
			var p: Dictionary = placements[i]
			_draw_guardian(p, o, cs)
		# invasores
		for e in enemies:
			if e["alpha"] <= 0.01:
				continue
			_draw_enemy(e, o, cs)
	if previewing():
		_draw_boto_targets(o, cs)
	_draw_guest_marks(o, cs)
	if not resolved:
		_draw_et_targets(o, cs)
	if previewing() and not preview.is_empty():
		_draw_preview(o, cs)
	if drag_ghost != "":
		_draw_ghost(o, cs)
	# erro
	if error_cell.x >= 0:
		draw_rect(Rect2(o + Vector2(error_cell) * cs, Vector2(cs, cs)).grow(-3), Color(1, 0.2, 0.2), false, 5.0)
	# textos flutuantes
	for f in floaters:
		_draw_floater(f, cs)
	if not step_arrow.is_empty():
		_draw_step_arrow(o, cs)
	# "Cadeia!" (CARTOES §5.5)
	if combo_text != "":
		var ca: float = clamp(2.0 - combo_t * 1.25, 0.0, 1.0)
		var grow: float = 1.0 + max(0.0, 0.25 - combo_t) * 1.2
		var fs := int(cs * 0.55 * grow)
		var cpos := o + Vector2(0, cs * Rules.SIZE * 0.5 + fs * 0.35)
		draw_string_outline(_font, cpos, combo_text, HORIZONTAL_ALIGNMENT_CENTER, cs * Rules.SIZE, fs, CHAIN_OUTLINE, Color(TEXT_OUTLINE, ca))
		draw_string(_font, cpos, combo_text, HORIZONTAL_ALIGNMENT_CENTER, cs * Rules.SIZE, fs, Color(1, 0.88, 0.3, ca))


var _plate_box: StyleBoxFlat

func _floater_plate() -> StyleBoxFlat:
	if _plate_box == null:
		_plate_box = StyleBoxFlat.new()
		_plate_box.set_corner_radius_all(10)
	return _plate_box


## §15.4: escala da entrada do flutuante (0,5 -> 1,0 com o passo do BACK, pico ~1,05).
static func floater_scale(t: float) -> float:
	var e := minf(t, FLOATER_ENTER)
	return float(Tween.interpolate_value(FLOATER_POP_FROM, 1.0 - FLOATER_POP_FROM, e, FLOATER_ENTER,
		Tween.TRANS_BACK, Tween.EASE_OUT))


## §15.4: escala pelo tamanho da fonte (texto nítido), salto na entrada, sobe e some.
func _draw_floater(f: Dictionary, cs: float) -> void:
	var t: float = f["t"]
	var a: float = clamp(1.4 - t * 1.3, 0.0, 1.0)
	var col: Color = f["color"]
	col.a = a
	var s := floater_scale(t)
	var fs := int(round(float(f["size"]) * s))
	var outline := int(round(FLOATER_OUTLINE * s))
	# centralizado na casa, mas sem sair do tabuleiro (texto cortado na borda)
	var w: float = _font.get_string_size(f["text"], HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	var x: float = clamp(f["pos"].x - w / 2.0, 4.0, max(4.0, size.x - w - 4.0))
	var y: float = f["pos"].y - t * cs * 0.6
	if t < FLOATER_ENTER:
		y -= FLOATER_HOP * cs * sin(PI * t / FLOATER_ENTER)
	var pos := Vector2(x, y)
	# P68 (tarefa 4): placa escura atrás do texto; sem ela o dourado do guardião some sobre as
	# casas douradas do golpe. A cor do texto e a duração não mudam.
	var asc := _font.get_ascent(fs)
	var plate := Rect2(pos + Vector2(-9, -asc - 2), Vector2(w + 18, asc + _font.get_descent(fs) + 4))
	_floater_plate().bg_color = Color(TEXT_OUTLINE, 0.62 * a)
	draw_style_box(_floater_plate(), plate)
	draw_string_outline(_font, pos, f["text"], HORIZONTAL_ALIGNMENT_LEFT, -1, fs, outline, Color(TEXT_OUTLINE, a))
	draw_string(_font, pos, f["text"], HORIZONTAL_ALIGNMENT_LEFT, -1, fs, col)


## Passo a passo: seta de `from` até `to` na cor do flutuante do evento (CARTOES §5.3).
func _draw_step_arrow(o: Vector2, cs: float) -> void:
	var a: Vector2 = o + (Vector2(step_arrow["from"]) + Vector2(0.5, 0.5)) * cs
	var b: Vector2 = o + (Vector2(step_arrow["to"]) + Vector2(0.5, 0.5)) * cs
	var d := (b - a).normalized()
	if d == Vector2.ZERO:
		return
	var tip := b - d * cs * 0.18
	var side := Vector2(-d.y, d.x) * cs * 0.16
	var back := tip - d * cs * 0.26
	var shaft := PackedVector2Array([a, back])
	draw_polyline(shaft, Color(0, 0, 0, 0.7), 12.0, true)
	draw_polyline(shaft, step_arrow_color, 6.0, true)
	draw_colored_polygon(PackedVector2Array([tip, back + side, back - side]), step_arrow_color)


## P23: prévia em tinta fraca (sem animação, som nem combo).
func _draw_preview(o: Vector2, cs: float) -> void:
	if not _art_on:  # com arte as casas são pintadas antes dos sprites (_draw_preview_floor)
		var ink := Color(1, 1, 1, 0.16)
		for c in preview["cells"]:
			draw_rect(Rect2(o + Vector2(c) * cs, Vector2(cs, cs)).grow(-3), ink)
	for ev in preview["events"]:
		if ev["kind"] == "pegadas":  # Curupira mostra as pegadas
			for c in ev["cells"]:
				var pc := o + (Vector2(c) + Vector2(0.5, 0.5)) * cs
				draw_string(_font, pc + Vector2(-cs * 0.5, cs * 0.16), "↶", HORIZONTAL_ALIGNMENT_CENTER, cs, int(cs * 0.5), Color(1, 1, 1, 0.45))
	for a in preview["arrows"]:
		var from: Vector2 = o + (Vector2(a["from"]) + Vector2(0.5, 0.5)) * cs
		var to: Vector2 = o + (Vector2(a["to"]) + Vector2(0.5, 0.5)) * cs
		var d := (to - from).normalized()
		var side := Vector2(-d.y, d.x) * cs * 0.1
		draw_line(from, to - d * cs * 0.1, Color(1, 1, 1, 0.5), 4.0)
		draw_colored_polygon(PackedVector2Array([to, to - d * cs * 0.2 + side, to - d * cs * 0.2 - side]), Color(1, 1, 1, 0.55))
	for m in preview["marks"]:
		var c: Vector2i = m["cell"]
		if not Rules.inside(c):
			continue
		var center := o + (Vector2(c) + Vector2(0.5, 0.5)) * cs
		var txt: String = m["text"]
		if txt == "":  # ✕ em quem cairia
			var r := cs * 0.22
			var xc := Color(1, 0.35, 0.3, 0.7)
			draw_line(center + Vector2(-r, -r), center + Vector2(r, r), xc, 6.0)
			draw_line(center + Vector2(-r, r), center + Vector2(r, -r), xc, 6.0)
		else:
			var fs := int(cs * 0.3)
			var tp := center + Vector2(-cs * 0.5, -cs * 0.12)
			var ink_a := 0.5
			var text_col := Color(1, 0.55, 0.5, 0.75)
			if _art_on:  # sobre o sprite: no canto de cima, longe do rosto, e mais forte
				tp = center + Vector2(-cs * 0.2, -cs * 0.17)
				ink_a = 0.9
				text_col = Color(1, 0.62, 0.55)
			draw_string_outline(_font, tp, txt, HORIZONTAL_ALIGNMENT_CENTER, cs, fs, 7 if _art_on else 4, Color(0, 0, 0, ink_a))
			draw_string(_font, tp, txt, HORIZONTAL_ALIGNMENT_CENTER, cs, fs, text_col)


## Com arte: casas atingidas pela prévia pintadas no chão, sem desbotar os personagens.
func _draw_preview_floor(o: Vector2, cs: float) -> void:
	var done := {}  # a mesma casa pode vir repetida; pintar de novo escureceria
	for c in preview["cells"]:
		if done.has(c):
			continue
		done[c] = true
		var r := Rect2(o + Vector2(c) * cs, Vector2(cs, cs)).grow(-5)
		draw_rect(r, Color(1, 0.97, 0.8, 0.2))
		draw_rect(r, Color(1, 0.97, 0.8, 0.8), false, 2.0)


## Guardião sendo arrastado: círculo com a letra sob o dedo e moldura na casa de destino.
func _draw_ghost(o: Vector2, cs: float) -> void:
	var c := cell_at(drag_pos)
	if Rules.inside(c):
		draw_rect(Rect2(o + Vector2(c) * cs, Vector2(cs, cs)).grow(-3), Color(1, 1, 1, 0.8), false, 4.0)
	if _art_on:
		painter.draw_actor(self, drag_ghost, drag_pos + Vector2(0, cs * 0.4), cs, {"alpha": 0.8})
		return
	var col: Color = Guardians.GUARDIANS[drag_ghost]["color"]
	col.a = 0.75
	draw_circle(drag_pos, cs * 0.36, col)
	var letter: String = Guardians.GUARDIANS[drag_ghost]["letter"]
	draw_string(_font, drag_pos + Vector2(-cs * 0.5, cs * 0.13), letter, HORIZONTAL_ALIGNMENT_CENTER, cs, int(cs * 0.38), Color.WHITE)


## Pré-visualização só antes de resolver: depois os invasores já não estão na posição inicial.
func previewing() -> bool:
	return show_reach and not resolving and not resolved


## Casas do alvo provável do Boto (RULES 4.7): resolve só com o Boto e lê o `charm`.
## Cacheado pela casa do Boto; [] sem Boto ou sem invasor a 3 casas.
func boto_targets() -> Array:
	var key := ""
	for p in placements:
		if p["type"] == "boto":
			key += str(p["cell"])
	if key != _boto_key:
		_boto_key = key
		_boto_targets = []
		for p in placements:
			if p["type"] == "boto":
				for ev in Rules.resolve(level, [p], 1)["events"]:
					if ev["kind"] == "charm":
						_boto_targets.append(ev["pos"])
	return _boto_targets


## Alvo provável do Boto (RULES 4.7): resolve só com o Boto e lê o `charm` (o alvo de verdade
## pode mudar se outro guardião agir antes). Anel rosa em volta do invasor.
func _draw_boto_targets(o: Vector2, cs: float) -> void:
	var col: Color = Guardians.GUARDIANS["boto"]["color"]
	for c in boto_targets():
		var center := o + (Vector2(c) + Vector2(0.5, 0.5)) * cs
		if _art_on:
			draw_arc(center, cs * 0.46, 0, TAU, 32, Color(0.1, 0.05, 0.03, 0.8), 9.0, true)
		draw_arc(center, cs * 0.46, 0, TAU, 32, col, 5.0)
		draw_string_outline(_font, center + Vector2(-cs * 0.5, cs * 0.47), "alvo", HORIZONTAL_ALIGNMENT_CENTER, cs, int(cs * 0.2), 4, Color(0, 0, 0, 0.8))
		draw_string(_font, center + Vector2(-cs * 0.5, cs * 0.47), "alvo", HORIZONTAL_ALIGNMENT_CENTER, cs, int(cs * 0.2), col)


## Quem a Cuca enfeitiça e quem a Caipora marca, resolvendo só com elas (RULES 4.14.13 e
## 4.15.13): {"frog": [casas], "mark": [casas]}. Cacheado pelas casas delas.
func guest_targets() -> Dictionary:
	var guests: Array = placements.filter(func(p): return p["type"] in ["cuca", "caipora"])
	var key := ""
	for p in guests:
		key += str([p["type"], p["cell"]])
	if key != _guest_key:
		_guest_key = key
		_guest_targets = {"frog": [], "mark": []}
		if not guests.is_empty():
			for ev in Rules.resolve(level, guests, 1)["events"]:
				var kind := str(ev["kind"])
				if _guest_targets.has(kind) and int(ev["id"]) >= 0:
					(_guest_targets[kind] as Array).append(ev["pos"])
	return _guest_targets


## Casas dos guardiões na roda do Boi-bumbá: antes de resolver, quem já está na diagonal dele.
func dancing_cells() -> Array:
	if resolving:
		return dancing.keys()
	if not previewing():
		return []
	return Rules.dancers(placements).map(func(i): return placements[i]["cell"])


## Selos dos convidados: sapo e folha no invasor, "+1" em quem está na roda.
func _draw_guest_marks(o: Vector2, cs: float) -> void:
	if previewing():
		var t := guest_targets()
		for c in t["frog"]:
			_draw_frog_seal(o + (Vector2(c) + Vector2(0.84, 0.18)) * cs, cs, 1.0)
		for c in t["mark"]:
			_draw_leaf_seal(o + (Vector2(c) + Vector2(0.16, 0.18)) * cs, cs, 1.0)
	else:
		for e in enemies:
			if e["alpha"] <= 0.01 or not e["alive"]:
				continue
			if e.has("frog"):
				_draw_frog_seal(o + (e["vis"] + Vector2(0.84, 0.18)) * cs, cs, e["alpha"])
			if e.has("mark"):
				_draw_leaf_seal(o + (e["vis"] + Vector2(0.16, 0.18)) * cs, cs, e["alpha"])
	for c in dancing_cells():
		var at := o + (Vector2(c) + Vector2(0.84, 0.18)) * cs
		draw_circle(at, cs * 0.16, TEXT_OUTLINE)
		draw_circle(at, cs * 0.135, Guardians.GUARDIANS["boi_bumba"]["color"])
		draw_string(_font, at + Vector2(-cs * 0.15, cs * 0.07), "+1", HORIZONTAL_ALIGNMENT_CENTER, cs * 0.3, int(cs * 0.19), Color.WHITE)


## Cara de sapo: disco escuro, cabeça verde, dois olhos e a boca.
func _draw_frog_seal(at: Vector2, cs: float, a: float) -> void:
	var u := cs * 0.16
	var green := Color(0.42, 0.78, 0.25, a)
	draw_circle(at, u * 1.12, Color(TEXT_OUTLINE, a))
	draw_circle(at + Vector2(0, u * 0.15), u * 0.8, green)
	for s in [-1.0, 1.0]:
		var eye := at + Vector2(s * u * 0.48, -u * 0.5)
		draw_circle(eye, u * 0.38, green)
		draw_circle(eye, u * 0.25, Color(1, 1, 1, a))
		draw_circle(eye, u * 0.12, Color(0.08, 0.08, 0.05, a))
	draw_arc(at + Vector2(0, u * 0.05), u * 0.5, PI * 0.15, PI * 0.85, 12, Color(0.12, 0.28, 0.08, a), maxf(2.0, u * 0.14), true)


## Folha dourada da Caipora.
func _draw_leaf_seal(at: Vector2, cs: float, a: float) -> void:
	var u := cs * 0.16
	draw_circle(at, u * 1.12, Color(TEXT_OUTLINE, a))
	var pts := PackedVector2Array()
	for k in 9:  # um lado da folha
		var x := k / 8.0
		pts.append(at + Vector2(lerpf(-0.75, 0.75, x), -0.45 * sin(PI * x)).rotated(-PI / 4.0) * u)
	for k in range(7, 0, -1):  # e o outro, de volta
		var x := k / 8.0
		pts.append(at + Vector2(lerpf(-0.75, 0.75, x), 0.45 * sin(PI * x)).rotated(-PI / 4.0) * u)
	draw_colored_polygon(pts, Color(1.0, 0.80, 0.22, a))
	draw_line(pts[0], pts[8], Color(0.55, 0.34, 0.05, a), maxf(1.5, u * 0.12), true)


## Alvo do ET (RULES 4.13.12): círculo pontilhado verde na casa-alvo, com uma linha tracejada
## fraca saindo do ET.
func _draw_et_targets(o: Vector2, cs: float) -> void:
	for p in placements:
		if not p.has("target"):
			continue
		var col: Color = Guardians.GUARDIANS[p["type"]]["color"]
		var from: Vector2 = o + (Vector2(p["cell"]) + Vector2(0.5, 0.5)) * cs
		var to: Vector2 = o + (Vector2(p["target"]) + Vector2(0.5, 0.5)) * cs
		draw_dashed_line(from, to, Color(col, 0.45), 3.0, 8.0)
		if _art_on:
			draw_arc(to, cs * 0.42, 0, TAU, 40, Color(0.05, 0.08, 0.03, 0.6), 9.0, true)
		var n := 12
		for k in n:  # 12 arcos curtos com folga = círculo pontilhado
			var a0 := TAU * k / n
			draw_arc(to, cs * 0.42, a0, a0 + TAU / n * 0.55, 6, col, 5.0)


## Dica: moldura amarela pulsante na casa, com a letra do guardião e a seta da direção.
func _draw_hint(o: Vector2, cs: float) -> void:
	var c: Vector2i = hint["cell"]
	var r := Rect2(o + Vector2(c) * cs, Vector2(cs, cs)).grow(-4)
	var pulse := 0.6 + 0.4 * sin(Time.get_ticks_msec() * 0.008)
	draw_rect(r, Color(1, 0.9, 0.2, 0.25 * pulse))
	draw_rect(r, Color(1, 0.9, 0.2, pulse), false, 5.0)
	if hint.has("target"):  # ET: onde ele solta (círculo pontilhado amarelo)
		var tc: Vector2 = o + (Vector2(hint["target"]) + Vector2(0.5, 0.5)) * cs
		for k in 12:
			var a0 := TAU * k / 12
			draw_arc(tc, cs * 0.42, a0, a0 + TAU / 12 * 0.55, 6, Color(1, 0.9, 0.2, pulse), 5.0)
	var row: Dictionary = Guardians.GUARDIANS[hint["type"]]
	var center := r.get_center()
	if _art_on:
		var look := {"alpha": 0.65, "flip": ArtCatalog.flip_h(false, int(hint.get("dir", 0)))}
		painter.draw_actor(self, hint["type"], _feet(Vector2(c), o, cs), cs, look)
	else:
		draw_string(_font, center + Vector2(-cs * 0.5, cs * 0.14), row["letter"], HORIZONTAL_ALIGNMENT_CENTER, cs, int(cs * 0.42), Color(1, 0.95, 0.5, 0.9))
	if row["directional"]:
		var d: Vector2 = Vector2(Rules.DIRS[int(hint.get("dir", 0))])
		var tip := center + d * cs * 0.45
		var side := Vector2(-d.y, d.x) * cs * 0.12
		var back := center + d * cs * 0.28
		draw_colored_polygon(PackedVector2Array([tip, back + side, back - side]), Color(1, 0.95, 0.5, 0.9))


## Pré-visualização da Mula (RULES 4.12 item 13): casa de Mata/Trilha que vai pegar fogo
## ganha uma chama provisória (triângulo laranja-avermelhado) no canto.
func _draw_fire_mark(r: Rect2) -> void:
	if _art_on:
		var side := r.size.x * 0.36
		var corner := Rect2(r.end - Vector2(side, side) * 1.08, Vector2(side, side))
		draw_circle(corner.get_center(), side * 0.56, Color(0.2, 0.05, 0.0, 0.75))
		if painter.draw_flame(self, corner):
			return
	var base := r.position + r.size * Vector2(0.8, 0.9)
	var w := r.size.x * 0.1
	var tip := base + Vector2(0, -r.size.y * 0.25)
	draw_colored_polygon(PackedVector2Array([tip, base + Vector2(w, 0), base - Vector2(w, 0)]), Color(COL_FOGO, 0.9))


## Pré-visualização da Cobra (RULES 4.9 item 10): rio (aperto) preenchido; margem (puxão)
## só com moldura e um ponto.
func _draw_cobra_mark(c: Vector2i, r: Rect2, col: Color) -> void:
	if Rules.tile(level, c) == Rules.RIO:
		draw_rect(r.grow(-2), Color(col, 0.5))
		return
	var mark := col.lightened(0.7)
	mark.a = 0.85
	draw_rect(r.grow(-r.size.x * 0.1), mark, false, 4.0)
	draw_circle(r.position + r.size * Vector2(0.8, 0.8), r.size.x * 0.06, mark)


func _draw_guardian(p: Dictionary, o: Vector2, cs: float) -> void:
	var c: Vector2i = p["cell"]
	var r := Rect2(o + Vector2(c) * cs, Vector2(cs, cs)).grow(-cs * 0.1)
	var col: Color = Guardians.GUARDIANS[p["type"]]["color"]
	if c == active_cell:
		draw_rect(r.grow(cs * 0.06), Color(1, 1, 1, 0.9))
	draw_rect(r, col)
	draw_rect(r, Color(0, 0, 0, 0.5), false, 3.0)
	var center := r.get_center()
	var letter: String = Guardians.GUARDIANS[p["type"]]["letter"]
	var fs := cs * (0.42 if letter.length() == 1 else 0.3)  # duas letras cabem na casa
	draw_string(_font, center + Vector2(-cs * 0.5, fs / 3.0), letter, HORIZONTAL_ALIGNMENT_CENTER, cs, int(fs), Color.WHITE)
	_draw_guardian_marks(p, r, cs)


## Número de ordem e seta (por cima do guardião, com ou sem arte).
func _draw_guardian_marks(p: Dictionary, r: Rect2, cs: float) -> void:
	var center := r.get_center()
	# número de ordem
	var badge := r.position + Vector2(cs * 0.14, cs * 0.14)
	draw_circle(badge, cs * 0.13, Color(0.1, 0.1, 0.1))
	draw_string(_font, badge + Vector2(-cs * 0.13, cs * 0.07), Rules.relative_order(level["hand"], p["type"]), HORIZONTAL_ALIGNMENT_CENTER, cs * 0.26, int(cs * 0.2), Color.WHITE)
	if Guardians.GUARDIANS[p["type"]]["directional"]:
		var d: Vector2 = Vector2(Rules.DIRS[p.get("dir", 0)])
		var tip := center + d * cs * 0.47
		var side := Vector2(-d.y, d.x) * cs * 0.13
		var back := center + d * cs * 0.3
		if _art_on:  # na borda da casa, para não cobrir o rosto, e com contorno escuro
			tip = center + d * cs * 0.52
			back = center + d * cs * 0.36
			draw_polyline(PackedVector2Array([tip, back + side, back - side, tip]), Color(0.1, 0.07, 0.04), 5.0, true)
		draw_colored_polygon(PackedVector2Array([tip, back + side, back - side]), Color.WHITE)


func _draw_enemy(e: Dictionary, o: Vector2, cs: float) -> void:
	var center: Vector2 = o + (e["vis"] + Vector2(0.5, 0.5)) * cs
	var erow: Dictionary = Enemies.ENEMIES[e["type"]]
	var col: Color = erow["color"]
	col.a = e["alpha"]
	var rot: float = e.get("rot", 0.0)  # P24: giro do voo do derrotado
	if rot != 0.0:
		draw_set_transform_matrix(Transform2D(rot, center - center.rotated(rot)))
	var outline := Color(0, 0, 0, 0.6 * e["alpha"])
	if erow["immovable"]:
		var r := Rect2(center - Vector2(cs, cs) * 0.38, Vector2(cs, cs) * 0.76)
		draw_rect(r, col)
		draw_rect(r, outline, false, 3.0)
	else:
		draw_circle(center, cs * 0.34, col)
		draw_arc(center, cs * 0.34, 0, TAU, 32, outline, 3.0)
	var txt_col := Color(0.1, 0.1, 0.1, e["alpha"]) if erow["immovable"] else Color(1, 1, 1, e["alpha"])
	draw_string(_font, center + Vector2(-cs * 0.5, cs * 0.12), erow["letter"], HORIZONTAL_ALIGNMENT_CENTER, cs, int(cs * 0.34), txt_col)
	if rot != 0.0:
		draw_set_transform_matrix(Transform2D.IDENTITY)
	_draw_life(e, center + Vector2(0, -cs * 0.44), cs)


func _draw_life(e: Dictionary, at: Vector2, cs: float) -> void:
	var mx: int = e["max_hp"]
	var w := cs * 0.16
	var start := at + Vector2(-w * (mx - 1) / 2.0, 0)
	if _art_on:  # placa escura: a vida precisa ler sobre piso e sprite
		var ink := Color(0.08, 0.05, 0.03, 0.8 * e["alpha"])
		draw_line(start, start + Vector2(w * (mx - 1), 0), ink, cs * 0.17)
		draw_circle(start, cs * 0.085, ink)
		draw_circle(start + Vector2(w * (mx - 1), 0), cs * 0.085, ink)
	for k in mx:
		var pc := start + Vector2(w * k, 0)
		var filled: bool = k < e["hp"]
		draw_circle(pc, cs * 0.065, Color(0.9, 0.15, 0.2, e["alpha"]) if filled else Color(0.2, 0.2, 0.2, 0.6 * e["alpha"]))


# ------------------------------------------------------------------ arte

func _draw_art_cell(c: Vector2i, t: String, r: Rect2, tint: Color) -> void:
	var dirty := t == Rules.RIO and dirty_cells.has(c)
	var mud: bool = dirty and art.mark_path("rio_sujo") != ""
	var span: int = art.mark_span("rio_sujo") if mud else art.tile_span(t if art.has_art(t) else ".")
	var shade := DIRTY_TINT if dirty else (TRAIL_TINT if t == Rules.TRILHA else Color.WHITE)
	painter.draw_floor(self, floor_path(c), span, c, r, tint * shade)
	if t == Rules.TRILHA:
		_draw_art_trail(c, r, tint)
	for p in placements:  # água mais funda sob a Iara: ela se destaca do rio
		if p["cell"] == c and t == Rules.RIO and art.has_rim(p["type"]):
			draw_rect(r, Color(0.0, 0.07, 0.13, 0.32))
	if t == Rules.PEDRA:  # borda escura: a casa lê como obstáculo
		draw_rect(r.grow(-2), Color(0.12, 0.1, 0.08, 0.75), false, 4.0)
	elif (c.x + c.y) % 2 == 1:  # xadrez leve para contar casas
		draw_rect(r, Color(0, 0, 0, 0.1))
	if fire_cells.has(c):
		_draw_art_fire(r)
	draw_rect(r, Color(0.03, 0.08, 0.02, 0.4), false, 1.5)


## Beirada de terra nos lados que não continuam a Trilha: o caminho lê como caminho.
func _draw_art_trail(c: Vector2i, r: Rect2, tint: Color) -> void:
	if not art.has_art(Rules.TRILHA):  # sem piso próprio: terra por cima da Mata
		draw_rect(r.grow(-r.size.x * 0.1), COL_TRILHA * tint)
		return
	var w := r.size.x * 0.07
	var half := r.size / 2.0 - Vector2(w, w) / 2.0
	for d in Rules.DIRS:
		var n: Vector2i = c + d
		if Rules.inside(n) and Rules.tile(level, n) == Rules.TRILHA:
			continue
		var mid := r.get_center() + Vector2(d) * half
		var along := Vector2(absf(d.y), absf(d.x)) * r.size.x / 2.0
		draw_line(mid - along, mid + along, Color(0.42, 0.26, 0.12) * tint, w)


## Fogo da Mula: chão em brasa com as chamas da marca.
func _draw_art_fire(r: Rect2) -> void:
	draw_rect(r, Color(0.35, 0.07, 0.02, 0.6))
	draw_rect(r.grow(-2), Color(1.0, 0.72, 0.2, 0.9), false, 3.0)
	painter.draw_mark(self, "fogo_chao", r.grow(r.size.x * 0.04))


## Pegadas do Curupira sobre um disco escuro (a marca verde some na mata sem ele).
func _draw_art_footprints(center: Vector2, cs: float) -> bool:
	if art.mark_path("pegada") == "":
		return false
	draw_circle(center, cs * 0.4, Color(0.18, 0.08, 0.02, 0.7))
	draw_arc(center, cs * 0.4, 0, TAU, 32, Color(1.0, 0.62, 0.25), 3.0, true)
	painter.draw_mark(self, "pegada", Rect2(center - Vector2(cs, cs) * 0.36, Vector2(cs, cs) * 0.72))
	return true


## Ponto dos pés na casa `cell` (pode ser fracionária durante o movimento).
func _feet(cell: Vector2, o: Vector2, cs: float) -> Vector2:
	return o + (cell + Vector2(0.5, BoardArt.GROUND)) * cs


## Sombras, depois sprites de trás para a frente, efeitos e por fim os indicadores.
func _draw_art_actors(o: Vector2, cs: float) -> void:
	var actors: Array = []  # {id, cell: Vector2, look}
	for p in placements:
		var c: Vector2i = p["cell"]
		if c == active_cell:
			var r := Rect2(o + Vector2(c) * cs, Vector2(cs, cs)).grow(-3)
			draw_rect(r, Color(1, 1, 1, 0.3))
			draw_rect(r, Color.WHITE, false, 4.0)
		actors.append({"id": p["type"], "cell": Vector2(c), "look": {
			"flip": ArtCatalog.flip_h(false, int(p.get("dir", 0))), "key": BoardArt.guardian_key(c),
			"cheer": true, "phase": (c.x + c.y) * 0.4}})
	for e in enemies:
		if e["alpha"] <= 0.01:
			continue
		actors.append({"id": e["type"], "cell": e["vis"], "look": {
			"flip": ArtCatalog.flip_h(true, 0), "key": BoardArt.enemy_key(e["id"]),
			"alpha": e["alpha"], "rot": e.get("rot", 0.0), "phase": e["id"] * 0.4,
			"tint": FROG_TINT if e.has("frog") else Color.WHITE}})
	actors.sort_custom(func(a, b): return [a["cell"].y, a["cell"].x] < [b["cell"].y, b["cell"].x])
	for a in actors:
		if a["look"].get("rot", 0.0) == 0.0 and art.has_art(a["id"]):  # voando ou ficha: sem sombra
			painter.draw_shadow(self, a["id"], _feet(a["cell"], o, cs), cs, a["look"].get("alpha", 1.0))
	for a in actors:
		painter.draw_actor(self, a["id"], _feet(a["cell"], o, cs), cs, a["look"])
	painter.draw_effects(self, o, cs)
	for p in placements:
		_draw_guardian_marks(p, Rect2(o + Vector2(p["cell"]) * cs, Vector2(cs, cs)).grow(-cs * 0.1), cs)
	for e in enemies:
		if e["alpha"] > 0.01 and e.get("rot", 0.0) == 0.0:
			_draw_life(e, o + (e["vis"] + Vector2(0.5, 0.92)) * cs, cs)
