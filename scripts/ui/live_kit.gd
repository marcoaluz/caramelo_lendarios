extends RefCounted
## Peças comuns das telas do jogo completo (Loja, Passe, Missões, Convidados): lista rolável,
## cartão de pergaminho, linha com ícone e barra. Só monta nós; nenhuma regra mora aqui.

const Kit = preload("res://scripts/ui/ui_kit.gd")
const Cosmetics = preload("res://scripts/live/cosmetics.gd")
const ChapterArt = preload("res://scripts/ui/chapter_art.gd")
const Guardians = preload("res://scripts/data/guardians.gd")
const Token = preload("res://scripts/ui/token.gd")
const Looks = preload("res://scripts/live/looks.gd")
const CardScene = preload("res://scenes/ui/guardian_card.tscn")

const WIDTH := 684.0  # 720 menos as margens da tela
const WILD_COLORS := [Color("#E8503A"), Color("#F5B62E"), Color("#5CB85C"), Color("#3D86F5"), Color("#B04FD0")]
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
			box.add_child(dog_portrait("", id))
		"pelo":
			box.add_child(dog_portrait(id, ""))
		"borda":
			sb.set_content_margin_all(2)
			box.add_child(border_card(id, side - 8.0))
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


## Caramelo parado com o visual e o lenço dados ("" = o de sempre).
static func dog_portrait(coat: String, scarf: String) -> Control:
	var holder := Control.new()
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var cat: RefCounted = Kit.catalog()
	if cat == null or not bool(cat.call("has_art", "caramelo")):
		return holder
	var path := str(cat.call("texture_path", "caramelo"))
	holder.draw.connect(func(): Looks.draw_glow(holder, coat, holder.size / 2.0, holder.size.y * 0.5, 0.0, 1.6))
	var atlas := AtlasTexture.new()
	atlas.atlas = load(path)
	atlas.region = cat.call("frame_region", "caramelo", 0.0)
	var view := Looks.layer(path, atlas.atlas, atlas.region, Color.WHITE)
	view.texture = atlas
	holder.add_child(view)
	Looks.dress(view, coat, scarf)
	return holder


## Carta do Caramelo em miniatura com a borda dada ("" = só o metal).
static func border_card(id: String, height: float, coat := "") -> Control:
	var holder := CenterContainer.new()
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if not Kit.art_on():
		return holder
	var card: Control = CardScene.instantiate()
	card.miniature = true
	card.border_id = id
	card.coat_id = coat
	card.set_card({"guardian": "caramelo", "stars": 3, "level": 1, "power": 1, "fragments": 0})
	card.custom_minimum_size = Vector2(height * 640.0 / 864.0, height)
	card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	holder.add_child(card)
	return holder


## Curinga: a ficha de fragmento com uma estrela de todas as cores.
static func wild_icon(side: float) -> Control:
	var c := Control.new()
	c.custom_minimum_size = Vector2(side, side)
	c.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.draw.connect(func():
		var mid := c.size / 2.0
		var r := side * 0.46
		c.draw_circle(mid, r, Color(0.24, 0.15, 0.08))
		for k in 5:
			var pts := PackedVector2Array([mid])
			for i in 7:
				pts.append(mid + Vector2.from_angle(TAU * (k + i / 6.0) / 5.0 - PI / 2.0) * r * 0.90)
			c.draw_colored_polygon(pts, WILD_COLORS[k])
		var star := PackedVector2Array()
		for i in 10:
			star.append(mid + Vector2.from_angle(TAU * i / 10.0 - PI / 2.0) * r * (0.66 if i % 2 == 0 else 0.29))
		c.draw_colored_polygon(star, Color(1.0, 0.97, 0.86))
		star.append(star[0])
		c.draw_polyline(star, Color(0.24, 0.15, 0.08), maxf(1.5, side * 0.03), true))
	return c
