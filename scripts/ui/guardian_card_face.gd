extends Node2D
## Texto e estrelas da carta, desenhados pelo Godot em coordenadas da moldura (640x864).

const Fonts = preload("res://scripts/ui/fonts.gd")
const TextStyles = preload("res://scripts/ui/text_styles.gd")
const SHEET_WOOD := preload("res://assets/ui/cartas/comum/folha_madeira.png")
const LEVEL_REGION := Rect2(46, 227, 217, 220)

const INK := Color(0.27, 0.15, 0.07)
const INK_SOFT := Color(0.47, 0.31, 0.17)
const CREAM := Color(1.0, 0.95, 0.80)
const OUTLINE := Color(0.20, 0.10, 0.04)
const REACH_HIT := Color(0.93, 0.45, 0.08)

## Mini grade do alcance: no lugar do valor da linha "Alcance" (mapa 6x6, casas de 5 px).
const REACH_AT := Vector2(414, 656)
const REACH_CELL := 5.0

const NAME_CENTER := Vector2(322, 523)
const STARS_CENTER := Vector2(321, 584)
const LEVEL_CENTER := Vector2(183, 455)

## guardian_card.texts() mais "progress" (0..1 da barra) e "reach" (guardian_card_data.reach_of).
var data := {}
var accent := Color.WHITE

var _bold: Font
## §15.2/15.3: o nome vai numa camada filha com o shader do degradê (o material vale para o
## nó inteiro; o resto da face fica sem ele). null = sem shader: nome em CREAM como antes.
var _name_layer: Node2D


func _init() -> void:
	_bold = Fonts.title_font()  # ESTILO_ARTE §15.1
	var shader := TextStyles.gradient_shader() if TextStyles.GRADIENT_ON else null
	if shader != null:
		_name_layer = Node2D.new()
		_name_layer.name = "Nome"
		var mat := ShaderMaterial.new()
		mat.shader = shader
		_name_layer.material = mat
		_name_layer.draw.connect(_draw_gradient_name)
		add_child(_name_layer)


## Miniatura: nome em cor lisa, sem o shader do degradê.
func use_flat_name() -> void:
	if _name_layer:
		_name_layer.free()
		_name_layer = null


func _draw() -> void:
	if data.is_empty():
		return
	if _name_layer == null:
		_draw_name()
	else:
		_name_layer.queue_redraw()
	_draw_panel()
	_draw_stars(int(data.get("stars", 0)))
	_draw_level(str(data.get("level", "1")))


func _name_size(text: String) -> int:
	var size := 38
	while size > 20 and _width(text, size) > 270.0:
		size -= 2
	return size


func _draw_name() -> void:
	var text: String = data.get("name", "")
	_outlined(text, NAME_CENTER, _name_size(text), CREAM, 9)


## Nome com o degradê dourado: preenchimento branco (o shader pinta), contorno e sombra sépia.
func _draw_gradient_name() -> void:
	if data.is_empty():
		return
	var text: String = data.get("name", "")
	var size := _name_size(text)
	var at := _baseline(NAME_CENTER, text, size)
	var mat: ShaderMaterial = _name_layer.material
	mat.set_shader_parameter("line_px", _bold.get_height(size))
	mat.set_shader_parameter("top_px", at.y - _bold.get_ascent(size))
	var shadow := Color(TextStyles.SEPIA, TextStyles.SHADOW_ALPHA)
	var off := Vector2(0, TextStyles.SHADOW_Y)
	var outline := TextStyles.TITLE_OUTLINE
	_name_layer.draw_string_outline(_bold, at + off, text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, outline, shadow)
	_name_layer.draw_string(_bold, at + off, text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, shadow)
	_name_layer.draw_string_outline(_bold, at, text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, outline, TextStyles.SEPIA)
	_name_layer.draw_string(_bold, at, text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, Color.WHITE)


func _draw_panel() -> void:
	_centered(str(data.get("category", "")), Vector2(321, 613), 17, INK_SOFT)
	_row("Poder", str(data.get("power", "")), 640.0)
	_row("Alcance", "", 671.0)
	_draw_reach(data.get("reach", {}))
	_row("Fragmentos", str(data.get("fragments", "")), 702.0)
	var bar := Rect2(205, 729, 232, 10)
	_pill(bar.grow(2), INK)
	_pill(bar, Color(0.80, 0.68, 0.48))
	var ratio: float = data.get("progress", 0.0)
	if ratio > 0.0:
		_pill(Rect2(bar.position, Vector2(maxf(10.0, bar.size.x * ratio), bar.size.y)), accent)


func _row(label: String, value: String, y: float) -> void:
	draw_string(_bold, Vector2(197, y + 8), label, HORIZONTAL_ALIGNMENT_LEFT, -1, 22, INK_SOFT)
	var w := _width(value, 25)
	draw_string(_bold, Vector2(445 - w, y + 9), value, HORIZONTAL_ALIGNMENT_LEFT, -1, 25, INK)
	draw_line(Vector2(197, y + 16), Vector2(445, y + 16), Color(INK_SOFT, 0.25), 1.0, true)


## Casa escura = o guardião; laranja = onde o golpe alcança.
func _draw_reach(reach: Dictionary) -> void:
	if reach.is_empty():
		return
	var map: Array = reach["map"]
	var cell: Vector2i = reach["cell"]
	var offsets: Array = reach["offsets"]
	var side := map.size()
	draw_rect(Rect2(REACH_AT, Vector2.ONE * (side * REACH_CELL + 1.0)), INK_SOFT)
	for y in side:
		for x in side:
			var at := Vector2i(x, y)
			var color := Color(0.94, 0.86, 0.68)
			if at == cell:
				color = INK
			elif offsets.has(at - cell):
				color = REACH_HIT
			var corner := REACH_AT + Vector2.ONE + Vector2(at) * REACH_CELL
			draw_rect(Rect2(corner, Vector2.ONE * (REACH_CELL - 1.0)), color)


func _pill(rect: Rect2, color: Color) -> void:
	var box := StyleBoxFlat.new()
	box.bg_color = color
	box.set_corner_radius_all(int(rect.size.y * 0.5))
	draw_style_box(box, rect)


func _draw_stars(filled: int) -> void:
	for i in 5:
		var offset := float(i - 2)
		var center := STARS_CENTER + Vector2(offset * 38.0, absf(offset) * -1.5)
		var radius := 19.0 if i == 2 else 17.0
		_star(center, radius, i < filled)


## Estrela lapidada: dez facetas, claras e escuras alternadas.
func _star(center: Vector2, radius: float, lit: bool) -> void:
	var points := PackedVector2Array()
	for i in 10:
		var r := radius if i % 2 == 0 else radius * 0.48
		points.append(center + Vector2.from_angle(-PI / 2.0 + i * PI / 5.0) * r)
	var shadow := PackedVector2Array()
	for p in points:
		shadow.append(center + (p - center) * 1.22 + Vector2(0, 1.5))
	draw_colored_polygon(shadow, OUTLINE)
	var light := Color(1.0, 0.93, 0.50) if lit else Color(0.56, 0.49, 0.42)
	var dark := Color(0.93, 0.58, 0.08) if lit else Color(0.36, 0.30, 0.26)
	for i in 10:
		var facet := PackedVector2Array([center, points[i], points[(i + 1) % 10]])
		var shade := light if i % 2 == 0 else dark
		if i >= 3 and i <= 6:
			shade = shade.darkened(0.12)
		draw_colored_polygon(facet, shade)
	points.append(points[0])
	draw_polyline(points, Color(1.0, 0.97, 0.75, 0.9 if lit else 0.25), 1.0, true)
	if lit:
		draw_circle(center + Vector2(-radius * 0.18, -radius * 0.25), radius * 0.11, Color.WHITE)


func _draw_level(level: String) -> void:
	var size := Vector2(78, 79)
	var rect := Rect2(LEVEL_CENTER - size * 0.5, size)
	draw_circle(LEVEL_CENTER + Vector2(0, 4), 39.0, Color(0, 0, 0, 0.35))
	draw_texture_rect_region(SHEET_WOOD, rect, LEVEL_REGION)
	draw_arc(LEVEL_CENTER, 39.0, 0.0, TAU, 48, accent, 3.0, true)
	_outlined("NÍVEL", LEVEL_CENTER + Vector2(0, -15), 13, CREAM, 5)
	_outlined(level, LEVEL_CENTER + Vector2(0, 11), 33, CREAM, 8)


func _width(text: String, size: int) -> float:
	return _bold.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x


func _baseline(center: Vector2, text: String, size: int) -> Vector2:
	var half := (_bold.get_ascent(size) - _bold.get_descent(size)) * 0.5
	return Vector2(center.x - _width(text, size) * 0.5, center.y + half)


func _centered(text: String, center: Vector2, size: int, color: Color) -> void:
	draw_string(_bold, _baseline(center, text, size), text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, color)


func _outlined(text: String, center: Vector2, size: int, color: Color, outline: int) -> void:
	var at := _baseline(center, text, size)
	draw_string_outline(_bold, at, text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, outline, OUTLINE)
	draw_string(_bold, at, text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, color)
