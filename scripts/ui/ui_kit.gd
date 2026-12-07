extends RefCounted
## Peças comuns das telas (P19): fundo, margem, cabeçalho com Voltar, botões ≥ 72 px.

const BG := Color(0.105, 0.149, 0.098)
const TOUCH := 72  # alvo de toque mínimo (px lógicos)
const GOLD := Color(1.0, 0.84, 0.2)
const SOFT := Color(0.8, 0.85, 0.75)
const WARN := Color(1, 0.5, 0.45)


static func button(text: String, cb: Callable, font := 0, min_w := TOUCH) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(min_w, TOUCH)
	if font > 0:
		b.add_theme_font_size_override("font_size", font)
	b.pressed.connect(_click)
	b.pressed.connect(cb)
	return b


static func _click() -> void:
	var tree: SceneTree = Engine.get_main_loop()
	var sfx: Node = tree.root.get_node_or_null("Sfx") if tree != null else null
	if sfx != null:
		sfx.call("play", "botao")


static func label(text: String, font := 0, color := Color(0.95, 0.95, 0.9), wrap := true) -> Label:
	var l := Label.new()
	l.text = text
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	if wrap:
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	if font > 0:
		l.add_theme_font_size_override("font_size", font)
	l.add_theme_color_override("font_color", color)
	return l


## Fundo + margem + coluna. Devolve a coluna (VBoxContainer) onde a tela monta o conteúdo.
static func frame(screen: Control, separation := 14) -> VBoxContainer:
	screen.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	screen.mouse_filter = Control.MOUSE_FILTER_STOP
	var bg := ColorRect.new()
	bg.color = BG
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	screen.add_child(bg)
	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for side in ["left", "right", "top", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 20)
	screen.add_child(margin)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", separation)
	margin.add_child(col)
	return col


## Cabeçalho: [Voltar] título centralizado [espaço do mesmo tamanho]. Devolve o título.
static func header(col: VBoxContainer, title: String, back_cb: Callable) -> Label:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	var back := button("Voltar", back_cb, 26, 140)
	back.name = "Voltar"
	row.add_child(back)
	var t := label(title, 32)
	t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(t)
	var pad := Control.new()
	pad.custom_minimum_size = Vector2(140, 0)
	row.add_child(pad)
	col.add_child(row)
	return t


static func stars_text(s: int) -> String:
	return "★".repeat(s) + "☆".repeat(3 - s)
