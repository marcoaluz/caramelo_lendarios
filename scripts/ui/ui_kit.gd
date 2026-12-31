extends RefCounted
## Peças comuns das telas (P19): fundo, margem, cabeçalho com Voltar, botões ≥ 72 px.
## P29: kit de arte da interface. Cores e caixas ficam no tema (ui_theme.gd); aqui só o estado
## da arte, os 9-slices e os nós que mostram textura. Sem o pacote inteiro, nada de arte.

const Looks = preload("res://scripts/live/looks.gd")
const ArtCatalog = preload("res://scripts/ui/art_catalog.gd")

const BG := Color(0.105, 0.149, 0.098)
const TOUCH := 72    # alvo de toque mínimo (px lógicos)
const MARGIN := 18   # margem lateral igual em todas as telas
const SAFE_GAP := 6    # folga entre o recorte da câmera e a interface
const SAFE_MAX := 0.08
const SIDE := 164    # largura das duas pontas do cabeçalho

## Variações de tema (ui_theme.gd) usadas pelas telas.
const GOLD := "GoldLabel"
const SOFT := "SoftLabel"
const WARN := "WarnLabel"
const PRIMARY := "PrimaryButton"
const DANGER := "DangerButton"

## 9-slice por peça (px da textura): área útil (sem a borda transparente) e cantos
## [esq, cima, dir, baixo], grandes o bastante para a curva inteira não esticar.
const PIECES := {
	"primario": {"id": "ui_botao_primario", "region": Rect2(40, 38, 688, 243), "slice": [64, 56, 64, 60]},
	"pressionado": {"id": "ui_botao_primario", "region": Rect2(40, 38, 688, 243), "slice": [64, 56, 64, 60]},
	"secundario": {"id": "ui_botao_secundario", "region": Rect2(42, 38, 683, 242), "slice": [64, 56, 64, 60]},
	"perigo": {"id": "ui_botao_perigo", "region": Rect2(42, 41, 684, 238), "slice": [64, 56, 64, 60]},
	"redondo": {"id": "ui_botao_redondo", "region": Rect2(7, 8, 175, 175), "slice": [0, 0, 0, 0]},
	"painel": {"id": "ui_painel", "region": Rect2(43, 41, 682, 686), "slice": [160, 160, 160, 160]},
	"barra_mao": {"id": "ui_barra_mao", "region": Rect2(37, 38, 725, 244), "slice": [116, 80, 116, 84]},
	"slot": {"id": "ui_slot_guardiao", "region": Rect2(10, 9, 172, 174), "slice": [50, 50, 50, 50]},
}

## Margens do recorte da câmera e da barra de gestos (esq, cima, dir, baixo), em px lógicos.
## main.gd mede; as telas montadas com `frame` e os nós de `keep_safe` se ajustam em `apply_safe`.
static var safe_insets := Vector4.ZERO

static var _on := false
static var _catalog: RefCounted
static var _small := {}  # "caminho|escala|cinza" -> ImageTexture reduzida


static func set_art(on: bool, catalog_path := "res://data/arte.json") -> void:
	_on = on
	_catalog = ArtCatalog.load_from(catalog_path)


static func art_on() -> bool:
	return _on and _catalog != null and _catalog.has_ui_pack()


static func catalog() -> RefCounted:
	return _catalog


## Retrato recortado do guardião; null sem arte ou sem retrato aprovado.
static func portrait(gid: String) -> TextureRect:
	if not art_on() or _catalog.portrait_path(gid) == "":
		return null
	var atlas := AtlasTexture.new()
	atlas.atlas = load(_catalog.portrait_path(gid))
	atlas.region = _catalog.portrait_crop(gid)
	var t := TextureRect.new()
	t.texture = atlas
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	t.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if gid == "caramelo":
		Looks.dress(t, Looks.coat, Looks.scarf)
	return t


static func texture(id: String) -> Texture2D:
	if not art_on():
		return null
	var path: String = _catalog.ui_path(id)
	if path == "":
		return null
	return load(path)


## Caixa 9-slice nova a cada chamada (quem recebe pode mudar cor e margens).
static func stylebox(kind: String) -> StyleBoxTexture:
	if not art_on() or not PIECES.has(kind):
		return null
	var piece: Dictionary = PIECES[kind]
	var sb := StyleBoxTexture.new()
	sb.texture = texture(piece["id"])
	sb.region_rect = piece["region"]
	var slice: Array = piece["slice"]
	for side in 4:  # SIDE_LEFT, SIDE_TOP, SIDE_RIGHT, SIDE_BOTTOM
		sb.set_texture_margin(side, slice[side])
	if kind == "pressionado":
		sb.modulate_color = Color(0.86, 0.84, 0.8)
	return sb


## A caixa desenha os cantos em 1:1 e as peças vêm em alta resolução: reduz a textura (e as
## medidas junto) para o canto caber no botão sem amassar. `gray` = versão apagada.
static func shrink(sb: StyleBoxTexture, factor: float, gray := false) -> StyleBoxTexture:
	var key := "%s|%.2f|%s" % [sb.texture.resource_path, factor, gray]
	if not _small.has(key):
		var img := sb.texture.get_image()
		if img.is_compressed():
			img.decompress()
		img.convert(Image.FORMAT_RGBA8)
		img.resize(roundi(img.get_width() * factor), roundi(img.get_height() * factor), Image.INTERPOLATE_LANCZOS)
		if gray:
			_grayscale(img)
		_small[key] = ImageTexture.create_from_image(img)
	sb.texture = _small[key]
	sb.region_rect = Rect2(sb.region_rect.position * factor, sb.region_rect.size * factor)
	for side in 4:
		sb.set_texture_margin(side, sb.get_texture_margin(side) * factor)
	return sb


static func _grayscale(img: Image) -> void:
	img.adjust_bcs(1.0, 1.0, 0.0)  # nativo: pixel a pixel em GDScript pesava na abertura


# ------------------------------------------------------------------ nós com arte

## Ícone do kit no botão ("" = sem ícone). Some sozinho com a arte desligada.
static func icon(b: Button, id: String) -> Button:
	b.set_meta("art_icon", id)
	b.icon = texture(id) if id != "" else null
	return b


## Imagem do kit com tamanho fixo; invisível e sem textura quando não há arte.
static func image(id: String, size: Vector2, stretch := TextureRect.STRETCH_KEEP_ASPECT_CENTERED) -> TextureRect:
	var t := TextureRect.new()
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = stretch
	t.custom_minimum_size = size
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	t.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	t.set_meta("art_tex", id)
	t.set_meta("art_only", true)
	t.texture = texture(id)
	t.visible = art_on()
	return t


## Reaplica ícones, imagens e visibilidade depois de ligar ou desligar a arte.
static func apply_art(root: Node) -> void:
	if root is Button and root.has_meta("art_icon"):
		icon(root, root.get_meta("art_icon"))
	if root is TextureRect and root.has_meta("art_tex"):
		(root as TextureRect).texture = texture(root.get_meta("art_tex"))
	if root.has_meta("art_only"):
		(root as CanvasItem).visible = art_on()
	if root.has_meta("plain_only"):
		(root as CanvasItem).visible = not art_on()
	if root.has_meta("text_style"):
		text_style(root as Control, str(root.get_meta("text_style")))
	for c in root.get_children():
		apply_art(c)


## ESTILO_ARTE §15.2: estilo de texto nomeado, refeito quando a arte liga ou desliga.
## (load em vez de preload: text_styles.gd já carrega este arquivo.)
static func text_style(c: Control, id: String) -> void:
	c.set_meta("text_style", id)
	load("res://scripts/ui/text_styles.gd").apply(c, id)


# ------------------------------------------------------------------ peças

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


static func label(text: String, font := 0, variation := "", wrap := true) -> Label:
	var l := Label.new()
	l.text = text
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	if wrap:
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	if font > 0:
		l.add_theme_font_size_override("font_size", font)
	l.theme_type_variation = variation
	return l


static func panel(variation: String) -> PanelContainer:
	var p := PanelContainer.new()
	p.theme_type_variation = variation
	return p


## Fundo + margem + coluna. Devolve a coluna (VBoxContainer) onde a tela monta o conteúdo.
## Com arte o fundo é a clareira do menu, escurecida (`dim`) para os textos lerem.
static func frame(screen: Control, separation := 14, dim := 0.64) -> VBoxContainer:
	screen.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	screen.mouse_filter = Control.MOUSE_FILTER_STOP
	var bg := ColorRect.new()
	bg.color = BG
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	screen.add_child(bg)
	var picture := image("fundo_menu", Vector2.ZERO, TextureRect.STRETCH_KEEP_ASPECT_COVERED)
	picture.size_flags_vertical = Control.SIZE_FILL
	picture.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	screen.add_child(picture)
	var shade := ColorRect.new()
	shade.color = Color(0.03, 0.07, 0.04, dim)
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shade.set_meta("art_only", true)
	shade.visible = art_on()
	screen.add_child(shade)
	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin.set_meta("safe_frame", true)
	apply_safe(margin)
	screen.add_child(margin)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", separation)
	margin.add_child(col)
	return col


## Margem de cada lado: a normal ou a do recorte com uma folga, a que for maior.
static func safe_margin(side: int) -> int:
	var inset := safe_insets[side]
	return MARGIN if inset <= 0.0 else maxi(MARGIN, ceili(inset) + SAFE_GAP)


## Nó preso ao topo fora de `frame` (botão de som): desce junto com o recorte.
static func keep_safe(node: Control) -> void:
	node.set_meta("safe_top", node.offset_top)
	apply_safe(node)


static func apply_safe(root: Node) -> void:
	if root.has_meta("safe_frame"):
		var names := ["margin_left", "margin_top", "margin_right", "margin_bottom"]
		for side in 4:
			(root as Control).add_theme_constant_override(names[side], safe_margin(side))
	if root.has_meta("safe_top"):
		var node := root as Control
		var height := node.offset_bottom - node.offset_top
		node.offset_top = float(root.get_meta("safe_top")) + safe_margin(1) - MARGIN
		node.offset_bottom = node.offset_top + height
	for c in root.get_children():
		apply_safe(c)


## Recorte em px lógicos a partir do que o sistema informa em px da tela. Valores absurdos (o
## Android pode responder antes de a janela existir) são cortados em SAFE_MAX da altura/largura.
static func insets_from(window: Vector2, safe: Rect2, logical: Vector2) -> Vector4:
	if window.x <= 0.0 or window.y <= 0.0 or not safe.has_area():
		return Vector4.ZERO
	var k := logical / window
	var top := logical * SAFE_MAX
	return Vector4(
		clampf(safe.position.x * k.x, 0.0, top.x), clampf(safe.position.y * k.y, 0.0, top.y),
		clampf((window.x - safe.end.x) * k.x, 0.0, top.x), clampf((window.y - safe.end.y) * k.y, 0.0, top.y))


## Cabeçalho: [Voltar] título centralizado [ponta do mesmo tamanho]. Devolve o título.
## `right` ocupa a ponta direita (padrão: espaço vazio).
static func header(col: VBoxContainer, title: String, back_cb: Callable, right: Control = null) -> Label:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	var back := button("Voltar", back_cb, 26, SIDE)
	back.name = "Voltar"
	icon(back, "icone_voltar")
	row.add_child(back)
	var plate := panel("HeaderPlate")
	plate.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var t := label(title, 32, "TitleLabel")
	text_style(t, "title")
	plate.add_child(t)
	row.add_child(plate)
	if right == null:
		right = Control.new()
	right.custom_minimum_size = Vector2(SIDE, 0)
	row.add_child(right)
	col.add_child(row)
	return t


## Moedas no canto: com arte, moeda + número; sem arte, só o texto. Devolve [caixa, label].
static func coins_box(font := 24) -> Array:
	var chip := panel("Chip")
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 8)
	row.add_child(image("icone_moeda", Vector2(40, 40)))
	var l := label("", font, GOLD, false)
	row.add_child(l)
	chip.add_child(row)
	return [chip, l]


static func stars_text(s: int) -> String:
	var full := "★".repeat(s)
	return full + "☆".repeat(3 - s)


## Três estrelas do kit em linha; `set_stars` troca quais estão cheias.
static func stars_row(size: float, separation := 4) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", separation)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for i in 3:
		row.add_child(image("ui_estrela_vazia", Vector2(size, size)))
	return row


static func set_stars(row: HBoxContainer, s: int) -> void:
	for i in row.get_child_count():
		var star: TextureRect = row.get_child(i)
		star.set_meta("art_tex", "ui_estrela_cheia" if i < s else "ui_estrela_vazia")
		star.texture = texture(star.get_meta("art_tex"))
