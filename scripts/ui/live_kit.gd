extends RefCounted
## Peças comuns das telas do jogo completo (Loja, Passe, Missões, Convidados): lista rolável,
## cartão de pergaminho, linha com ícone e barra. Só monta nós; nenhuma regra mora aqui.

const Kit = preload("res://scripts/ui/ui_kit.gd")
const Cosmetics = preload("res://scripts/live/cosmetics.gd")
const ChapterArt = preload("res://scripts/ui/chapter_art.gd")
const Guardians = preload("res://scripts/data/guardians.gd")
const Token = preload("res://scripts/ui/token.gd")

const WIDTH := 684.0  # 720 menos as margens da tela
const TEXT_LIGHT := Color(1.0, 0.94, 0.78)


## ScrollContainer vertical; devolve a coluna de dentro.
static func scroll_list(col: VBoxContainer, separation := 12) -> VBoxContainer:
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	col.add_child(scroll)
	var list := VBoxContainer.new()
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list.add_theme_constant_override("separation", separation)
	scroll.add_child(list)
	return list


static func clear(node: Node) -> void:
	for c in node.get_children():
		node.remove_child(c)
		c.queue_free()


## Cartão de pergaminho; devolve a linha de dentro.
static func card(list: Container, separation := 14) -> HBoxContainer:
	var panel := Kit.panel("CardPanel")
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", separation)
	panel.add_child(row)
	list.add_child(panel)
	return row


## Título e texto alinhados à esquerda, ocupando o que sobra da linha.
static func texts(row: HBoxContainer, title: String, text: String, width := 300.0) -> VBoxContainer:
	var col := VBoxContainer.new()
	col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	col.alignment = BoxContainer.ALIGNMENT_CENTER
	col.add_theme_constant_override("separation", 4)
	for pair in [[title, 26, "CardTitle"], [text, 21, "CardText"]]:
		if str(pair[0]) == "":
			continue
		var l := Kit.label(pair[0], pair[1], pair[2])
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		l.custom_minimum_size.x = width
		col.add_child(l)
	row.add_child(col)
	return col


static func button(text: String, cb: Callable, primary := false, width := 180) -> Button:
	var b := Kit.button(text, cb, 22, width)
	b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	if primary:
		b.theme_type_variation = Kit.PRIMARY
	return b


static func section(list: Container, text: String) -> Label:
	var l := Kit.label(text, 28, "TitleLabel")
	l.custom_minimum_size.y = 48
	l.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
	list.add_child(l)
	return l


static func note(list: Container, text: String, font := 22, variation := "SoftLabel") -> Label:
	var l := Kit.label(text, font, variation)
	l.custom_minimum_size.x = WIDTH
	list.add_child(l)
	return l


static func bar(ratio: float, height := 24.0) -> ProgressBar:
	var b := ChapterArt.bar(ratio)
	b.custom_minimum_size.y = height
	return b


static func medal(gid: String, side := 96.0) -> Control:
	var m := Token.medal(gid, side, Kit.portrait(gid))
	m.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	return m


## Amostra do enfeite: o Caramelo com o lenço, a moldura, a festa ou o fundo.
static func swatch(id: String, side := 96.0) -> Control:
	var row := Cosmetics.item(id)
	var box := PanelContainer.new()
	box.custom_minimum_size = Vector2(side, side)
	box.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.clip_contents = true
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.22, 0.34, 0.20)
	sb.set_corner_radius_all(14)
	sb.border_color = Color(0.62, 0.40, 0.18)
	sb.set_border_width_all(3)
	box.add_theme_stylebox_override("panel", sb)
	if row.is_empty():
		return box
	var color := Cosmetics.color(id)
	match str(row["slot"]):
		"lenco":
			box.add_child(scarf_portrait(id))
		"moldura":
			sb.bg_color = Color(0.36, 0.60, 0.28)
			sb.border_color = color
			sb.set_border_width_all(int(side * 0.16))
		"fundo":
			var pic := TextureRect.new()
			pic.texture = load(str(row["image"])) if ResourceLoader.exists(str(row.get("image", ""))) else null
			pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
			pic.modulate = color
			box.add_child(pic)
		"vitoria":
			var dots := Control.new()
			dots.draw.connect(func():
				for k in 9:
					var at := Vector2(fposmod(k * 0.37 + 0.12, 0.84) + 0.08, fposmod(k * 0.53 + 0.2, 0.84) + 0.08) * dots.size
					dots.draw_circle(at, side * (0.05 + 0.02 * (k % 3)), color.lightened(0.2 * (k % 3))))
			box.add_child(dots)
	return box


## Caramelo parado com o lenço na cor do enfeite `id` ("" = o vermelho).
static func scarf_portrait(id: String) -> Control:
	var holder := Control.new()
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var cat: RefCounted = Kit.catalog()
	if cat == null or not bool(cat.call("has_art", "caramelo")):
		return holder
	var path := str(cat.call("texture_path", "caramelo"))
	var region: Rect2 = cat.call("frame_region", "caramelo", 0.0)
	holder.add_child(_layer(path, region, Color.WHITE))
	var over := Cosmetics.scarf_path(path)
	if id != "" and over != "":
		holder.add_child(_layer(over, region, Cosmetics.color(id)))
	return holder


static func _layer(path: String, region: Rect2, color: Color) -> TextureRect:
	var atlas := AtlasTexture.new()
	atlas.atlas = load(path)
	atlas.region = region
	var t := TextureRect.new()
	t.texture = atlas
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	t.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	t.modulate = color
	t.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	return t
