extends Control
## Tela Capítulos (P19): um botão por capítulo do jogo, com o Treino (book 0) depois deles
## (PROGRESSAO §21.2); o sandbox só aparece no modo debug.

const Kit = preload("res://scripts/ui/ui_kit.gd")
const ChapterArt = preload("res://scripts/ui/chapter_art.gd")

const VIGNETTE := 148.0
const BOX_STATES := ["normal", "hover", "pressed", "hover_pressed", "disabled"]

var app: Control
var list_box: VBoxContainer
var buttons: Array = []  # Button por capítulo, indexado por book (a ordem na tela é outra)


func setup(main: Control) -> void:
	app = main
	var col := Kit.frame(self)
	Kit.header(col, "Capítulos", app.go_back)
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	col.add_child(scroll)
	list_box = VBoxContainer.new()
	list_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list_box.size_flags_vertical = Control.SIZE_EXPAND_FILL
	list_box.add_theme_constant_override("separation", 14)
	scroll.add_child(list_box)


func refresh() -> void:
	for c in list_box.get_children():
		list_box.remove_child(c)
		c.queue_free()
	buttons = []
	var ratios: Array = []
	for book in app.chapter_count():
		var info: Dictionary = app.chapter_info(book)
		var r: Array = app.chapter_range(book)
		var done := 0
		var stars := 0
		for i in range(r[0], r[1]):
			var id: String = app.levels[i]["id"]
			var s := int(app.profile.stars.get(id, 0))
			stars += s
			if s > 0:
				done += 1
		var total: int = r[1] - r[0]
		var open: bool = app.is_open(r[0])
		var b := Kit.button("", func(): app.open_levels(book), 30)
		b.custom_minimum_size = Vector2(0, 128)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var numbered: bool = book > 0 and book < app.game_chapter_count()
		var head := "Cap. %d · %s" % [book, info["name"]] if numbered else String(info["name"])
		if open:
			b.text = "%s\n%d/%d fases · %d/%d ★" % [head, done, total, stars, total * 3]
		else:
			b.text = "%s\n%s" % [head, _locked_line(book)]
			b.disabled = true
		buttons.append(b)
		ratios.append(float(stars) / maxf(1.0, total * 3.0))
	for book in _screen_order():
		list_box.add_child(buttons[book])
	_highlight_current()
	if Kit.art_on():
		for book in buttons.size():
			_decorate(buttons[book], book, ratios[book])


## PROGRESSAO §21.2: capítulos, depois o Treino, depois o sandbox.
func _screen_order() -> Array:
	var order: Array = range(buttons.size())
	order.erase(0)
	order.insert(app.game_chapter_count() - 1, 0)
	return order


## Com arte o cartão cresce até encher a tela: vinheta à esquerda, texto no resto e a barra
## de estrelas embaixo dele.
func _decorate(b: Button, book: int, ratio: float) -> void:
	b.custom_minimum_size = Vector2(0, 190)
	b.size_flags_vertical = Control.SIZE_EXPAND_FILL
	for state in BOX_STATES:
		var box: StyleBox = b.get_theme_stylebox(state).duplicate()
		box.content_margin_left = VIGNETTE + 36
		box.content_margin_bottom = box.content_margin_top + (0 if b.disabled else 40)
		b.add_theme_stylebox_override(state, box)
	var picture := ChapterArt.vignette(book, VIGNETTE, b.disabled)
	picture.set_anchors_preset(Control.PRESET_CENTER_LEFT)
	picture.offset_left = 22
	picture.offset_right = 22 + VIGNETTE
	picture.offset_top = -VIGNETTE / 2.0
	picture.offset_bottom = VIGNETTE / 2.0
	b.add_child(picture)
	if b.disabled:
		return
	var bar := ChapterArt.bar(ratio)
	bar.set_anchors_preset(Control.PRESET_CENTER)
	bar.anchor_left = 0.0
	bar.anchor_right = 1.0
	bar.offset_left = VIGNETTE + 66
	bar.offset_right = -46
	bar.offset_top = 40
	bar.offset_bottom = 62
	b.add_child(bar)


## O capítulo do jogo mais adiante já aberto é o botão principal; o Treino nunca é.
func _highlight_current() -> void:
	for book in range(mini(buttons.size(), app.game_chapter_count()) - 1, 0, -1):
		var b: Button = buttons[book]
		if not b.disabled:
			b.theme_type_variation = Kit.PRIMARY
			return


## PROGRESSAO §17.4: diz quantas estrelas faltam; sem mínimo (ou já atingido), "bloqueado".
func _locked_line(book: int) -> String:
	if book > 0 and book < app.game_chapter_count():
		var key: Dictionary = app.chapter_key(book)
		if int(key["need"]) > 0 and int(key["have"]) < int(key["need"]):
			return "★ %d/%d para abrir" % [int(key["have"]), int(key["need"])]
	return "bloqueado"
