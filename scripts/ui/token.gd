extends RefCounted
## P29: ficha redonda no estilo do kit para quem ainda não tem arte (MIGRACAO_ARTE §5) e
## medalhão de retrato. Guardião: aro de madeira dourada com folhas. Invasor: aro vermelho
## serrilhado. Só desenho; as cores e siglas vêm das tabelas de dados.

const Guardians = preload("res://scripts/data/guardians.gd")
const Enemies = preload("res://scripts/data/enemies.gd")
const Fonts = preload("res://scripts/ui/fonts.gd")

const INK := Color(0.13, 0.07, 0.03)
const CREAM := Color(1.0, 0.97, 0.89)
const WOOD := Color(0.66, 0.43, 0.19)
const GOLD := Color(1.0, 0.82, 0.34)
const LEAF := Color(0.36, 0.66, 0.24)
const FOE := Color(0.80, 0.16, 0.10)
const FOE_DARK := Color(0.28, 0.05, 0.04)
const PARCHMENT := Color(0.97, 0.91, 0.78)
## Nomes que não cabem numa casa; os demais usam a primeira palavra.
const SHORT_NAMES := {"drone": "Drone", "mae_de_ouro": "Mãe-Ouro"}

static var _plate := StyleBoxFlat.new()  # reaproveitada: a ficha é redesenhada a cada quadro


static func font() -> Font:
	return Fonts.title_font()  # ESTILO_ARTE §15.1: letras das fichas


static func is_enemy(id: String) -> bool:
	return Enemies.ENEMIES.has(id)


static func row_of(id: String) -> Dictionary:
	var table: Dictionary = Enemies.ENEMIES if is_enemy(id) else Guardians.GUARDIANS
	return table[id]


static func short_name(id: String) -> String:
	if SHORT_NAMES.has(id):
		return SHORT_NAMES[id]
	var full: String = row_of(id)["name"]
	return full.split(" ")[0]


# ------------------------------------------------------------------ desenho

static func _a(color: Color, alpha: float) -> Color:
	return Color(color, color.a * alpha)


## Texto centrado em `center`, encolhido até caber em `width`, com contorno.
static func text(ci: CanvasItem, center: Vector2, value: String, size: float, width: float,
		color: Color, alpha: float) -> void:
	var f := font()
	var fs := maxi(8, int(size))
	while fs > 8 and f.get_string_size(value, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x > width:
		fs -= 1
	var w := f.get_string_size(value, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	var pos := center + Vector2(-w / 2.0, (f.get_ascent(fs) - f.get_descent(fs)) / 2.0)
	ci.draw_string_outline(f, pos, value, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, maxi(3, fs / 4), _a(INK, alpha))
	ci.draw_string(f, pos, value, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, _a(color, alpha))


## Aro e miolo (sem sigla). `fill` é a cor do miolo.
static func ring(ci: CanvasItem, center: Vector2, r: float, enemy: bool, fill: Color, alpha := 1.0) -> void:
	ci.draw_circle(center + Vector2(0, r * 0.14), r * 1.06, _a(Color(0, 0, 0, 0.35), alpha))
	if enemy:
		var teeth := PackedVector2Array()
		for k in 28:
			teeth.append(center + Vector2.from_angle(TAU * k / 28.0) * r * (1.17 if k % 2 == 0 else 0.98))
		ci.draw_colored_polygon(teeth, _a(FOE, alpha))
		teeth.append(teeth[0])
		ci.draw_polyline(teeth, _a(FOE_DARK, alpha), maxf(1.5, r * 0.07), true)
		ci.draw_circle(center, r * 0.93, _a(FOE_DARK, alpha))
	else:
		ci.draw_circle(center, r * 1.08, _a(INK, alpha))
		ci.draw_circle(center, r, _a(WOOD, alpha))
		ci.draw_arc(center, r * 0.9, 0, TAU, 40, _a(GOLD, alpha), maxf(1.5, r * 0.1), true)
	ci.draw_circle(center, r * 0.8, _a(fill, alpha))
	ci.draw_arc(center, r * 0.66, PI * 1.08, PI * 1.62, 12, _a(Color(1, 1, 1, 0.35), alpha), r * 0.11, true)


## CARTOES §7.1: marca genérica de guardião (patinha em disco verde), sem ouro para não
## parecer moeda.
static func paw(ci: CanvasItem, center: Vector2, r: float, alpha := 1.0) -> void:
	ci.draw_circle(center, r * 1.14, _a(INK, alpha))
	ci.draw_circle(center, r, _a(LEAF.darkened(0.3), alpha))
	ci.draw_circle(center + Vector2(0, r * 0.3), r * 0.38, _a(PARCHMENT, alpha))
	for toe: Vector2 in [Vector2(-0.56, -0.12), Vector2(-0.22, -0.52), Vector2(0.22, -0.52), Vector2(0.56, -0.12)]:
		ci.draw_circle(center + toe * r, r * 0.19, _a(PARCHMENT, alpha))


## Duas folhas no alto do aro do guardião.
static func leaves(ci: CanvasItem, center: Vector2, r: float, alpha := 1.0) -> void:
	var top := center + Vector2(0, -r * 0.98)
	for side in [-1.0, 1.0]:
		var tip: Vector2 = top + Vector2(side * r * 0.62, -r * 0.2)
		var mid: Vector2 = top.lerp(tip, 0.5)
		var leaf := PackedVector2Array([top, mid + Vector2(0, -r * 0.2), tip, mid + Vector2(0, r * 0.16)])
		ci.draw_colored_polygon(leaf, _a(LEAF, alpha))
		leaf.append(top)
		ci.draw_polyline(leaf, _a(INK, alpha), maxf(1.0, r * 0.05), true)


static func fill_of(id: String) -> Color:
	var color: Color = row_of(id)["color"]
	if is_enemy(id):
		return color.lerp(Color(0.25, 0.2, 0.2), 0.45)
	return color.darkened(0.12)


## Ficha na casa do tabuleiro; `corner` = canto superior esquerdo da casa de lado `cs`.
static func draw_piece(ci: CanvasItem, id: String, corner: Vector2, cs: float, alpha := 1.0) -> void:
	var enemy := is_enemy(id)
	var center := corner + Vector2(cs * 0.5, cs * (0.40 if enemy else 0.39))
	var r := cs * 0.30
	ring(ci, center, r, enemy, fill_of(id), alpha)
	if not enemy:
		leaves(ci, center, r, alpha)
	text(ci, center, str(row_of(id)["letter"]), cs * 0.28, r * 1.4, CREAM, alpha)
	var plate_center := corner + Vector2(cs * 0.5, cs * 0.70)
	var plate := Rect2(plate_center - Vector2(cs * 0.47, cs * 0.105), Vector2(cs * 0.94, cs * 0.21))
	var box := _plate
	box.set_corner_radius_all(int(cs * 0.08))
	box.bg_color = _a(FOE_DARK if enemy else Color(0.22, 0.13, 0.05), alpha)
	box.border_color = _a(FOE if enemy else GOLD, alpha)
	box.set_border_width_all(maxi(1, int(cs * 0.022)))
	ci.draw_style_box(box, plate)
	text(ci, plate_center, short_name(id), cs * 0.18, plate.size.x - cs * 0.06, CREAM, alpha)


# ------------------------------------------------------------------ medalhão (telas)

## Medalhão de lado `side` para a mão e a tela Guardiões: com `portrait`, o retrato recortado
## em círculo; sem ele, a sigla do guardião.
static func medal(id: String, side: float, portrait: TextureRect = null) -> Control:
	var holder := Control.new()
	holder.custom_minimum_size = Vector2(side, side)
	holder.size = Vector2(side, side)
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var center := Vector2(side, side) / 2.0
	var r := side * 0.44
	var fill := fill_of(id) if portrait == null else PARCHMENT
	holder.draw.connect(func():
		ring(holder, center, r, false, fill)
		if portrait == null:
			leaves(holder, center, r)
			text(holder, center, str(row_of(id)["letter"]), side * 0.4, r * 1.4, CREAM, 1.0))
	if portrait != null:
		var window := Control.new()  # o retrato fica recortado no círculo desenhado aqui
		window.mouse_filter = Control.MOUSE_FILTER_IGNORE
		window.clip_children = CanvasItem.CLIP_CHILDREN_AND_DRAW
		window.size = Vector2(side, side)
		window.draw.connect(func(): window.draw_circle(center, r * 0.84, PARCHMENT))
		portrait.position = center - Vector2(r, r) * 0.86
		portrait.size = Vector2(r, r) * 1.72
		window.add_child(portrait)
		holder.add_child(window)
	return holder
