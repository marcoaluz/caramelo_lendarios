extends RefCounted
## P29: enfeites das telas Capítulos e Fases com a arte que já existe: vinheta do capítulo
## (piso + um personagem) e barra de estrelas. Só usado com a arte ligada.

const Kit = preload("res://scripts/ui/ui_kit.gd")

## Piso, personagem e tom por capítulo (índice = book); o último serve para o resto.
const SCENES := [
	{"tile": ".", "who": "caramelo", "tint": Color.WHITE},
	{"tile": ".", "who": "saci", "tint": Color.WHITE},
	{"tile": "~", "who": "iara", "tint": Color.WHITE},
	{"tile": "#", "who": "trator", "tint": Color(0.60, 0.66, 1.0)},
	{"tile": ".", "who": "grileiro", "tint": Color.WHITE},
]


static func vignette(book: int, side: float, locked := false) -> Control:
	var scene: Dictionary = SCENES[mini(book, SCENES.size() - 1)]
	var cat: RefCounted = Kit.catalog()
	var tint: Color = Color(0.45, 0.45, 0.45) if locked else scene["tint"]
	var frame := PanelContainer.new()
	frame.custom_minimum_size = Vector2(side, side)
	frame.size = Vector2(side, side)
	frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var box := StyleBoxFlat.new()
	box.bg_color = Color(0.45, 0.28, 0.12)
	box.set_corner_radius_all(18)
	box.set_content_margin_all(7)
	box.border_color = Color(0.93, 0.74, 0.36)
	box.set_border_width_all(3)
	frame.add_theme_stylebox_override("panel", box)
	var tile_path: String = cat.tile_path(scene["tile"], 0, 0)
	if tile_path != "":
		var floor_tex := _picture(load(tile_path), TextureRect.STRETCH_SCALE)
		floor_tex.modulate = tint
		frame.add_child(floor_tex)
	var who: String = scene["who"]
	if cat.has_art(who):
		var atlas := AtlasTexture.new()
		atlas.atlas = load(cat.texture_path(who))
		atlas.region = cat.frame_region(who, 0.0)
		var actor := _picture(atlas, TextureRect.STRETCH_KEEP_ASPECT_CENTERED)
		actor.modulate = tint
		frame.add_child(actor)
	if locked:
		var lock := Kit.image("ui_cadeado", Vector2(side * 0.42, side * 0.42))
		lock.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		frame.add_child(lock)
	return frame


static func _picture(tex: Texture2D, stretch: TextureRect.StretchMode) -> TextureRect:
	var t := TextureRect.new()
	t.texture = tex
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = stretch
	t.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return t


## Barra dourada de progresso (0..1).
static func bar(ratio: float) -> ProgressBar:
	var b := ProgressBar.new()
	b.max_value = 1.0
	b.step = 0.0
	b.value = ratio
	b.show_percentage = false
	b.custom_minimum_size = Vector2(0, 22)
	b.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var back := StyleBoxFlat.new()
	back.bg_color = Color(0.14, 0.08, 0.03, 0.85)
	back.set_corner_radius_all(11)
	back.border_color = Color(0.62, 0.40, 0.18)
	back.set_border_width_all(3)
	var fill := StyleBoxFlat.new()
	fill.bg_color = Color(1.0, 0.80, 0.22)
	fill.set_corner_radius_all(11)
	fill.border_color = Color(0.62, 0.40, 0.18)
	fill.set_border_width_all(3)
	b.add_theme_stylebox_override("background", back)
	b.add_theme_stylebox_override("fill", fill)
	return b
