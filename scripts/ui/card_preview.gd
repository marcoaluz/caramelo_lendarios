extends Control
## Prévia das cartas de guardião (protótipo visual, fora das telas do jogo).
## Botões de cima trocam o guardião; botões ou teclas 1-5, a categoria.
## Mouse/toque inclina a carta.

const Card = preload("res://scripts/ui/guardian_card.gd")
const Styles = preload("res://scripts/ui/guardian_card_styles.gd")
const Guardians = preload("res://scripts/ui/guardian_card_guardians.gd")

## Valores de exemplo, um por categoria. Não vêm das regras.
const SAMPLES := [
	{"level": 3, "stars": 1, "power": 1, "reach": "1 casa", "fragments": 4, "fragments_needed": 10},
	{"level": 10, "stars": 2, "power": 2, "reach": "1 casa", "fragments": 12, "fragments_needed": 20},
	{"level": 20, "stars": 3, "power": 2, "reach": "2 casas", "fragments": 25, "fragments_needed": 40},
	{"level": 35, "stars": 4, "power": 3, "reach": "2 casas", "fragments": 58, "fragments_needed": 80},
	{"level": 50, "stars": 5, "power": 3, "reach": "3 casas", "fragments": 150, "fragments_needed": 150},
]

var card: Control
var _buttons: Array[Button] = []
var _current: int = Styles.Category.BRONZE
var _guardian := "caramelo"
var _guardian_buttons := {}  # id -> Button


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	_build_background()
	var column := VBoxContainer.new()
	column.set_anchors_preset(Control.PRESET_FULL_RECT)
	column.offset_top = 36
	column.offset_bottom = -36
	column.add_theme_constant_override("separation", 12)
	add_child(column)
	column.add_child(_build_guardian_buttons())
	card = Card.new()
	card.size_flags_vertical = Control.SIZE_EXPAND_FILL
	column.add_child(card)
	column.add_child(_build_buttons())
	var hint := Label.new()
	hint.text = "Passe o mouse ou arraste o dedo para inclinar"
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint.add_theme_font_size_override("font_size", 20)
	hint.modulate = Color(1, 1, 1, 0.6)
	column.add_child(hint)
	show_category(Styles.Category.BRONZE)


func show_guardian(id: String) -> void:
	_guardian = id
	show_category(_current)


func show_category(category: int) -> void:
	_current = category
	var data: Dictionary = SAMPLES[category].duplicate(true)
	data["category"] = category
	data["guardian"] = _guardian
	card.set_card(data)
	for id in _guardian_buttons:
		var button: Button = _guardian_buttons[id]
		button.set_pressed_no_signal(id == _guardian)
	for i in _buttons.size():
		_buttons[i].set_pressed_no_signal(i == category)


func _unhandled_key_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		var index: int = event.keycode - KEY_1
		if index >= 0 and index < Styles.NAMES.size():
			show_category(index)


func _build_background() -> void:
	var gradient := Gradient.new()
	gradient.offsets = PackedFloat32Array([0.0, 0.55, 1.0])
	gradient.colors = PackedColorArray([
		Color(0.07, 0.10, 0.11), Color(0.13, 0.17, 0.13), Color(0.05, 0.07, 0.05),
	])
	var texture := GradientTexture2D.new()
	texture.gradient = gradient
	texture.fill_from = Vector2(0, 0)
	texture.fill_to = Vector2(0, 1)
	var back := TextureRect.new()
	back.texture = texture
	back.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	back.set_anchors_preset(Control.PRESET_FULL_RECT)
	back.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(back)


func _build_buttons() -> Control:
	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 16)
	margin.add_theme_constant_override("margin_right", 16)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	margin.add_child(row)
	for i in Styles.NAMES.size():
		var button := Button.new()
		button.text = Styles.NAMES[i]
		button.toggle_mode = true
		button.focus_mode = Control.FOCUS_NONE
		button.custom_minimum_size = Vector2(0, 84)
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.add_theme_font_size_override("font_size", 23)
		var metal: Color = Styles.TABLE[i]["metal"]
		if i == Styles.Category.ULTIMATE:
			metal = Color(0.82, 0.55, 1.0)
		button.add_theme_stylebox_override("normal", _box(metal.darkened(0.7), metal.darkened(0.3), 2))
		button.add_theme_stylebox_override("hover", _box(metal.darkened(0.6), metal, 2))
		button.add_theme_stylebox_override("pressed", _box(metal.darkened(0.35), metal.lightened(0.4), 5))
		button.add_theme_stylebox_override("hover_pressed", _box(metal.darkened(0.35), metal.lightened(0.4), 5))
		button.pressed.connect(show_category.bind(i))
		row.add_child(button)
		_buttons.append(button)
	return margin


func _build_guardian_buttons() -> Control:
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 12)
	var tone := Color(1.0, 0.80, 0.40)
	for id in Guardians.TABLE:
		var button := Button.new()
		button.text = Guardians.TABLE[id]["name"]
		button.toggle_mode = true
		button.focus_mode = Control.FOCUS_NONE
		button.custom_minimum_size = Vector2(220, 55)
		button.add_theme_font_size_override("font_size", 28)
		button.add_theme_stylebox_override("normal", _box(tone.darkened(0.75), tone.darkened(0.4), 2))
		button.add_theme_stylebox_override("hover", _box(tone.darkened(0.65), tone, 2))
		button.add_theme_stylebox_override("pressed", _box(tone.darkened(0.4), tone.lightened(0.4), 4))
		button.add_theme_stylebox_override("hover_pressed", _box(tone.darkened(0.4), tone.lightened(0.4), 4))
		button.pressed.connect(show_guardian.bind(id))
		row.add_child(button)
		_guardian_buttons[id] = button
	return row


func _box(fill: Color, edge: Color, width: int) -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.bg_color = fill
	box.border_color = edge
	box.set_border_width_all(width)
	box.set_corner_radius_all(14)
	return box
