extends RefCounted
## Tema do jogo (P29). Sem arte: o visual liso de sempre. Com arte: o kit v3. As telas só
## marcam `theme_type_variation`; ligar ou desligar a arte é trocar o tema.
## Contraste (≥ 4,5:1): texto escuro no botão amarelo e no pergaminho; creme com contorno
## escuro no botão verde e vermelho (escurecidos) e sobre o fundo.

const Kit = preload("res://scripts/ui/ui_kit.gd")
const Fonts = preload("res://scripts/ui/fonts.gd")
const TextStyles = preload("res://scripts/ui/text_styles.gd")

const CREAM := Color(1.0, 0.97, 0.89)
const INK := Color(0.20, 0.11, 0.04)
const INK_SOFT := Color(0.33, 0.21, 0.10)
const INK_WARN := Color(0.60, 0.10, 0.06)
const OUTLINE := Color("#3A2A20")  # ESTILO_ARTE §3 / §15.2
const GOLD := Color(1.0, 0.86, 0.30)
const ACCENT := Color(0.85, 0.55, 0.20)
const FONT_COLORS := ["font_color", "font_hover_color", "font_focus_color"]
const PRESSED_COLORS := ["font_pressed_color", "font_hover_pressed_color"]

## Redução de cada peça (as texturas vêm no dobro ou mais do tamanho de uso).
const SCALE := {"redondo": 0.55, "slot": 0.62, "painel": 0.72, "barra_mao": 0.5}

## variação -> [cor sem arte, cor com arte, contorno com arte]
const LABELS := {
	"Label": [Color(0.95, 0.95, 0.9), CREAM, 6],
	"TitleLabel": [Color(0.95, 0.95, 0.9), GOLD, 6],
	"GoldLabel": [Color(1.0, 0.84, 0.2), GOLD, 6],
	"SoftLabel": [Color(0.8, 0.85, 0.75), Color(0.94, 0.95, 0.84), 6],
	"WarnLabel": [Color(1, 0.5, 0.45), Color(1.0, 0.70, 0.62), 6],
	"MsgLabel": [Color(0.85, 0.9, 0.8), CREAM, 6],
	"PanelTitle": [Color(1.0, 0.82, 0.25), INK, 0],
	"PanelText": [Color(0.95, 0.95, 0.9), INK, 0],
	"PanelWarn": [Color(1, 0.5, 0.45), INK_WARN, 0],
	"CardTitle": [Color(1.0, 0.84, 0.2), INK, 0],
	"CardText": [Color(0.95, 0.95, 0.9), INK, 0],
	"CardNote": [Color(0.8, 0.85, 0.75), INK_SOFT, 0],
}


static func build() -> Theme:
	var th := Theme.new()
	th.default_font_size = 28
	var art := Kit.art_on()
	_labels(th, art)
	_fonts(th)
	if art:
		_title_shadow(th)
		_art_buttons(th)
		_art_panels(th)
	else:
		_plain_buttons(th)
		_plain_panels(th)
	return th


static func _labels(th: Theme, art: bool) -> void:
	for type in LABELS:
		var row: Array = LABELS[type]
		if type != "Label":
			th.set_type_variation(type, "Label")
		th.set_color("font_color", type, row[1] if art else row[0])
		if art:
			th.set_color("font_outline_color", type, OUTLINE)
			th.set_constant("outline_size", type, row[2])


## ESTILO_ARTE §15.2: a fonte de cada variação vem do estilo (com e sem arte).
static func _fonts(th: Theme) -> void:
	th.default_font = Fonts.medium_font()
	for id in TextStyles.STYLES:
		var st: Dictionary = TextStyles.STYLES[id]
		var types: Array = st["variations"]
		for type in types:
			th.set_font("font", type, Fonts.get_font(str(st["font"])))


## §15.2: sombra sépia do título (as variações `title` do tema).
static func _title_shadow(th: Theme) -> void:
	var types: Array = TextStyles.STYLES["title"]["variations"]
	for type in types:
		var row: Array = LABELS[type]
		th.set_color("font_shadow_color", type, Color(OUTLINE, TextStyles.SHADOW_ALPHA))
		th.set_constant("shadow_offset_x", type, 0)
		th.set_constant("shadow_offset_y", type, TextStyles.SHADOW_Y)
		th.set_constant("shadow_outline_size", type, row[2])


# ------------------------------------------------------------------ sem arte

static func _flat(color: Color, radius: int, pad_x: float, pad_y: float) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = color
	sb.set_corner_radius_all(radius)
	_pad(sb, pad_x, pad_y)
	return sb


static func _pad(sb: StyleBox, x: float, y: float) -> void:
	sb.content_margin_left = x
	sb.content_margin_right = x
	sb.content_margin_top = y
	sb.content_margin_bottom = y


static func _plain_buttons(th: Theme) -> void:
	var colors := {"normal": Color(0.20, 0.28, 0.18), "hover": Color(0.27, 0.37, 0.24),
		"pressed": ACCENT, "hover_pressed": ACCENT, "disabled": Color(0.16, 0.20, 0.15)}
	for state in colors:
		th.set_stylebox(state, "Button", _flat(colors[state], 14, 16, 10))
	th.set_stylebox("focus", "Button", StyleBoxEmpty.new())
	th.set_color("font_color", "Button", Color(0.95, 0.95, 0.9))
	th.set_color("font_pressed_color", "Button", Color.WHITE)
	th.set_color("font_disabled_color", "Button", Color(0.62, 0.64, 0.6))


static func _plain_panels(th: Theme) -> void:
	var panel := _flat(Color(0.08, 0.11, 0.07, 0.96), 22, 30, 26)
	panel.border_color = ACCENT
	panel.set_border_width_all(4)
	th.set_stylebox("panel", "PanelContainer", panel)
	for type in ["HeaderPlate", "Chip", "Plate", "CardPanel", "HandBar"]:
		th.set_type_variation(type, "PanelContainer")
		th.set_stylebox("panel", type, StyleBoxEmpty.new())


# ------------------------------------------------------------------ com arte

static func _piece(kind: String, tint: Color, pad_x: float, pad_y: float, sink := 0.0,
		gray := false) -> StyleBoxTexture:
	var sb: StyleBoxTexture = Kit.shrink(Kit.stylebox(kind), SCALE.get(kind, 0.5), gray)
	sb.modulate_color *= tint
	_pad(sb, pad_x, pad_y)
	sb.content_margin_top += sink  # o texto "afunda" junto com o botão apertado
	sb.content_margin_bottom -= sink
	return sb


## Um tipo de botão: caixas por estado e cor do texto (normal e apertado/selecionado).
static func _button_type(th: Theme, type: String, boxes: Dictionary, text: Color, pressed: Color,
		outline: int) -> void:
	if type != "Button":
		th.set_type_variation(type, "Button")
	for state in boxes:
		th.set_stylebox(state, type, boxes[state])
	th.set_stylebox("hover_pressed", type, boxes["pressed"])
	th.set_stylebox("focus", type, StyleBoxEmpty.new())
	for c in FONT_COLORS:
		th.set_color(c, type, text)
	for c in PRESSED_COLORS:
		th.set_color(c, type, pressed)
	th.set_color("font_disabled_color", type, Color(0.86, 0.86, 0.82))
	th.set_color("font_outline_color", type, OUTLINE)
	th.set_constant("outline_size", type, outline)


static func _states(kind: String, tint: Color, selected: StyleBoxTexture) -> Dictionary:
	return {
		"normal": _piece(kind, tint, 16, 10),
		"hover": _piece(kind, tint.lightened(0.08), 16, 10),
		"pressed": selected,
		"disabled": _piece("secundario", Color(0.74, 0.74, 0.70), 16, 10, 0.0, true),
	}


static func _art_buttons(th: Theme) -> void:
	th.set_constant("icon_max_width", "Button", 36)
	th.set_constant("h_separation", "Button", 8)
	th.set_color("icon_disabled_color", "Button", Color(1, 1, 1, 0.85))
	var gold := _piece("pressionado", Color.WHITE, 16, 10, 2)
	var green := Color(0.76, 0.76, 0.76)
	_button_type(th, "Button", _states("secundario", green, gold), CREAM, INK, 4)
	# Escolha entre opções (fica marcada em dourado): sem contorno, que borraria o texto escuro.
	var choice := _states("secundario", green, _piece("primario", Color.WHITE, 16, 10, 2))
	_button_type(th, "ChoiceButton", choice, CREAM, INK, 0)
	# Apertado/selecionado vira texto escuro sobre dourado: sem contorno.
	var primary := _states("primario", Color.WHITE, _piece("pressionado", Color(0.94, 0.9, 0.85), 16, 10, 2))
	_button_type(th, Kit.PRIMARY, primary, INK, INK, 0)
	th.set_color("font_disabled_color", Kit.PRIMARY, CREAM)
	var red := _states("perigo", Color(0.92, 0.92, 0.92), _piece("perigo", Color(0.7, 0.7, 0.7), 16, 10, 2))
	_button_type(th, Kit.DANGER, red, CREAM, CREAM, 4)
	var round_states := {
		"normal": _piece("redondo", Color.WHITE, 14, 14),
		"hover": _piece("redondo", Color.WHITE, 14, 14),
		"pressed": _piece("redondo", Color(0.82, 0.8, 0.76), 14, 14),
		"disabled": _piece("redondo", Color(0.6, 0.6, 0.6), 14, 14),
	}
	_button_type(th, "RoundButton", round_states, INK, INK, 0)
	th.set_constant("icon_max_width", "RoundButton", 56)
	# Fichas da mão: apagadas até serem escolhidas; o contorno garante a leitura.
	var slot := {
		"normal": _piece("slot", Color(0.55, 0.55, 0.55), 6, 6),
		"hover": _piece("slot", Color(0.65, 0.65, 0.65), 6, 6),
		"pressed": _piece("slot", Color(1.12, 1.12, 1.05), 6, 6),
		"disabled": _piece("slot", Color(0.45, 0.45, 0.45), 6, 6),
	}
	for state in slot:  # o medalhão do guardião ocupa o alto da ficha
		var box: StyleBoxTexture = slot[state]
		box.content_margin_top = 78
		box.content_margin_bottom = 4
	_button_type(th, "SlotButton", slot, CREAM, Color.WHITE, 8)


static func _art_panels(th: Theme) -> void:
	var big := _piece("painel", Color.WHITE, 62, 52)
	th.set_stylebox("panel", "PanelContainer", big)
	# Os cantos do painel (com folhas) passam de 110 px: num cartão pequeno amassam, então ele
	# usam pergaminho liso nas mesmas cores.
	var card := _flat(Color(0.95, 0.89, 0.79), 18, 14, 14)
	card.border_color = Color(0.55, 0.34, 0.16)
	card.set_border_width_all(5)
	card.shadow_color = Color(0, 0, 0, 0.35)
	card.shadow_size = 5
	var plate := _flat(Color(0.16, 0.09, 0.04, 0.88), 16, 14, 6)
	plate.border_color = Color(0.62, 0.40, 0.18)
	plate.set_border_width_all(3)
	var bar := _piece("barra_mao", Color.WHITE, 34, 8)
	var types := {
		"CardPanel": card,
		"HeaderPlate": plate,
		"Chip": plate.duplicate(),
		"Plate": _flat(Color(0.05, 0.09, 0.05, 0.72), 14, 12, 4),
		"HandBar": bar,
	}
	for type in types:
		th.set_type_variation(type, "PanelContainer")
		th.set_stylebox("panel", type, types[type])
