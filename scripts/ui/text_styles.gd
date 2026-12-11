extends RefCounted
## Estilos de texto nomeados (ESTILO_ARTE §15.2). O `ui_theme.gd` monta as variações do tema
## a partir de STYLES; `apply` põe um estilo por override num rótulo avulso (título dourado,
## plaquinha, selo). Sem LabelSettings: tudo é override de tema (o tamanho fica com a tela).

const Fonts = preload("res://scripts/ui/fonts.gd")
const Kit = preload("res://scripts/ui/ui_kit.gd")

const SHADER := "res://assets/shaders/title_gradient.gdshader"
## §15.3: liga o degradê do título; falso = GOLD chapado.
const GRADIENT_ON := true

const SEPIA := Color("#3A2A20")
const CREAM := Color(1.0, 0.97, 0.89)
const INK := Color(0.20, 0.11, 0.04)
const GOLD := Color(1.0, 0.86, 0.30)
const SHADOW_ALPHA := 0.55
const SHADOW_Y := 4
const TITLE_OUTLINE := 8
const TITLE_OUTLINE_SMALL := 6  # abaixo de TITLE_SMALL_BELOW
const TITLE_SMALL_BELOW := 32
## Sem arte, o título fica com a cor de hoje desta variação do tema.
const PLAIN_TITLE := Color(0.95, 0.95, 0.9)

## id -> fonte (Fonts.WEIGHTS), variações do tema, cor e contorno com arte (§15.2).
## `spacing` encurta a linha (FontVariation.spacing_top/bottom) para caber na plaquinha.
const STYLES := {
	"title": {"font": "title", "variations": ["TitleLabel", "GoldLabel"], "outline": TITLE_OUTLINE},
	"heading": {"font": "title", "variations": ["PanelTitle", "CardTitle"], "color": INK, "outline": 0},
	"button": {"font": "bold", "variations": ["Button", "ChoiceButton", "PrimaryButton", "DangerButton", "RoundButton"]},
	"plaque": {"font": "bold", "variations": ["SlotButton"], "color": CREAM, "outline": 5, "spacing": -4},
	"caption": {"font": "medium", "variations": ["Label", "MsgLabel", "SoftLabel", "WarnLabel"], "outline": 6},
	"body": {"font": "body", "variations": ["PanelText", "CardText"], "color": INK, "outline": 0},
	"body_warn": {"font": "body", "variations": ["PanelWarn"], "outline": 0},
	"note": {"font": "note", "variations": ["CardNote"], "outline": 0},
	"badge": {"font": "title", "variations": [], "color": INK, "outline": 0},
	"floater": {"font": "title", "variations": [], "outline": 8},
	"chain": {"font": "title", "variations": [], "color": Color(1, 0.88, 0.3), "outline": 10},
}


## Fonte do estilo `id`.
static func font_of(id: String) -> Font:
	var st: Dictionary = STYLES[id]
	if st.has("spacing"):
		var sp: int = st["spacing"]
		return Fonts.tight_font(str(st["font"]), sp, sp)
	return Fonts.get_font(str(st["font"]))


## Põe o estilo `id` por override (fonte sempre; cor e contorno só com arte).
static func apply(c: Control, id: String) -> void:
	c.add_theme_font_override("font", font_of(id))
	if id == "title":
		apply_title(c, GRADIENT_ON)
		return
	var st: Dictionary = STYLES[id]
	if not Kit.art_on():
		return
	if st.has("color"):
		c.add_theme_color_override("font_color", st["color"])
	var outline: int = st.get("outline", 0)
	c.add_theme_color_override("font_outline_color", SEPIA)
	c.add_theme_constant_override("outline_size", outline)


## §15.3: degradê dourado (com arte e `gradient`), GOLD chapado (com arte, sem degradê ou sem
## shader) ou a cor de hoje (sem arte). Sempre limpa o estado anterior: o painel troca de
## título sem recriar o nó.
static func apply_title(c: Control, gradient: bool) -> void:
	c.add_theme_font_override("font", font_of("title"))
	var shadow := ["font_shadow_color"]
	var consts := ["outline_size", "shadow_offset_x", "shadow_offset_y", "shadow_outline_size"]
	if not Kit.art_on():
		c.material = null
		c.add_theme_color_override("font_color", _plain_color(c))
		c.remove_theme_color_override("font_outline_color")
		for k in shadow:
			c.remove_theme_color_override(k)
		for k in consts:
			c.remove_theme_constant_override(k)
		return
	var shader: Shader = gradient_shader() if gradient else null
	if shader != null:
		if not (c.material is ShaderMaterial) or (c.material as ShaderMaterial).shader != shader:
			var mat := ShaderMaterial.new()  # um por rótulo: os uniforms são por rótulo
			mat.shader = shader
			c.material = mat
		c.add_theme_color_override("font_color", Color.WHITE)
	else:
		c.material = null
		c.add_theme_color_override("font_color", GOLD)
	var fs := c.get_theme_font_size("font_size")
	var outline := TITLE_OUTLINE if fs >= TITLE_SMALL_BELOW else TITLE_OUTLINE_SMALL
	c.add_theme_color_override("font_outline_color", SEPIA)
	c.add_theme_constant_override("outline_size", outline)
	c.add_theme_color_override("font_shadow_color", Color(SEPIA, SHADOW_ALPHA))
	c.add_theme_constant_override("shadow_offset_x", 0)
	c.add_theme_constant_override("shadow_offset_y", SHADOW_Y)
	c.add_theme_constant_override("shadow_outline_size", outline)
	if c is Label and not c.has_meta("_gradient_sync"):
		c.set_meta("_gradient_sync", true)
		var l: Label = c
		l.resized.connect(func(): sync_gradient(l))
	if c is Label:
		sync_gradient(c as Label)


## Shader do degradê (§15.3); null se não existir.
static func gradient_shader() -> Shader:
	if not ResourceLoader.exists(SHADER):
		return null
	var sh: Shader = load(SHADER)
	return sh


## Cor de hoje (sem arte) da variação do rótulo.
static func _plain_color(c: Control) -> Color:
	var labels: Dictionary = load("res://scripts/ui/ui_theme.gd").LABELS
	var row: Array = labels.get(str(c.theme_type_variation), [PLAIN_TITLE])
	return row[0]


## §15.3: acerta `line_px` e `top_px` do degradê pela altura da linha, pelo alinhamento
## vertical, pelo número de linhas e pela margem do stylebox.
static func sync_gradient(label: Label) -> void:
	if not (label.material is ShaderMaterial):
		return
	var mat: ShaderMaterial = label.material
	var fs := label.get_theme_font_size("font_size")
	var spacing := label.get_theme_constant("line_spacing")
	var line_px := maxf(1.0, label.get_theme_font("font").get_height(fs) + spacing)
	label.get_line_count()  # força o shaping: logo depois de `text =` a contagem visível ainda é a do texto anterior
	var lines := maxi(1, label.get_visible_line_count())
	var total := lines * line_px - spacing
	var sb := label.get_theme_stylebox("normal")
	var top := sb.get_margin(SIDE_TOP) if sb != null else 0.0
	var bottom := sb.get_margin(SIDE_BOTTOM) if sb != null else 0.0
	var free := label.size.y - top - bottom - total
	var top_px := top
	match label.vertical_alignment:
		VERTICAL_ALIGNMENT_CENTER:
			top_px += floorf(free / 2.0)
		VERTICAL_ALIGNMENT_BOTTOM:
			top_px += free
	mat.set_shader_parameter("line_px", line_px)
	mat.set_shader_parameter("top_px", top_px)
