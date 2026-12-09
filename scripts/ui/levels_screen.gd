extends Control
## Tela Lista de fases (P19): grade com número e estrelas; bloqueadas pelo perfil
## (`liberadas`) no modo Progressão, todas abertas no Teste e no debug.

const Kit = preload("res://scripts/ui/ui_kit.gd")
const ChapterArt = preload("res://scripts/ui/chapter_art.gd")

var app: Control
var book := 0
var title_label: Label
var summary_box: VBoxContainer  # com arte: progresso do capítulo acima da grade
var grid: GridContainer
var buttons: Array = []  # Button por fase do capítulo, na ordem


func setup(main: Control) -> void:
	app = main
	var col := Kit.frame(self)
	title_label = Kit.header(col, "", app.go_back)
	summary_box = VBoxContainer.new()
	col.add_child(summary_box)
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	col.add_child(scroll)
	grid = GridContainer.new()
	grid.size_flags_horizontal = Control.SIZE_SHRINK_CENTER | Control.SIZE_EXPAND
	grid.size_flags_vertical = Control.SIZE_EXPAND_FILL
	grid.add_theme_constant_override("h_separation", 14)
	grid.add_theme_constant_override("v_separation", 14)
	scroll.add_child(grid)


func show_book(b: int) -> void:
	book = b
	refresh()


func refresh() -> void:
	var info: Dictionary = app.chapter_info(book)
	title_label.text = String(info["name"])
	for c in grid.get_children():
		grid.remove_child(c)
		c.queue_free()
	buttons = []
	var r: Array = app.chapter_range(book)
	var art := Kit.art_on()
	var few: bool = art and r[1] - r[0] <= 12  # capítulo curto: casas maiores enchem a tela
	grid.columns = 3 if few else 4
	_show_summary(r)
	for i in range(r[0], r[1]):
		var lv: Dictionary = app.levels[i]
		var idx: int = i
		var b := Kit.button("", func(): app.play_level(idx), 30)
		b.custom_minimum_size = Vector2(214 if few else 158, 128)
		if art:
			b.size_flags_vertical = Control.SIZE_EXPAND_FILL
		if app.is_open(i):
			_open_tile(b, int(lv["number"]), int(app.profile.stars.get(lv["id"], 0)))
		else:
			_locked_tile(b, int(lv["number"]))
		grid.add_child(b)
		buttons.append(b)


func _show_summary(r: Array) -> void:
	for c in summary_box.get_children():
		summary_box.remove_child(c)
		c.queue_free()
	if not Kit.art_on():
		return
	var done := 0
	var stars := 0
	var total: int = r[1] - r[0]
	for i in range(r[0], r[1]):
		var s := int(app.profile.stars.get(app.levels[i]["id"], 0))
		stars += s
		done += 1 if s > 0 else 0
	var card := Kit.panel("CardPanel")
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 20)
	card.add_child(row)
	row.add_child(ChapterArt.vignette(book, 132))
	var info := VBoxContainer.new()
	info.alignment = BoxContainer.ALIGNMENT_CENTER
	info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	info.add_theme_constant_override("separation", 10)
	info.add_child(Kit.label("%d de %d fases vencidas" % [done, total], 28, "CardTitle"))
	info.add_child(Kit.label("%d de %d ★" % [stars, total * 3], 26, "CardText"))
	info.add_child(ChapterArt.bar(float(stars) / maxf(1.0, total * 3.0)))
	row.add_child(info)
	summary_box.add_child(card)


## Com arte: número e as três estrelas do kit; a fase ainda sem estrela é a principal.
func _open_tile(b: Button, number: int, s: int) -> void:
	if not Kit.art_on():
		b.text = "%d\n%s" % [number, Kit.stars_text(s)]
		return
	b.text = "%d\n " % number  # a segunda linha é o espaço das estrelas
	if s == 0:
		b.theme_type_variation = Kit.PRIMARY
	var row := Kit.stars_row(36, 2)
	Kit.set_stars(row, s)
	row.set_anchors_and_offsets_preset(Control.PRESET_HCENTER_WIDE)
	row.offset_top = 6
	row.offset_bottom = 46
	b.add_child(row)


func _locked_tile(b: Button, number: int) -> void:
	b.disabled = true
	if not Kit.art_on():
		b.text = "%d\nbloqueada" % number
		b.add_theme_font_size_override("font_size", 22)
		return
	b.text = str(number)
	b.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	b.vertical_icon_alignment = VERTICAL_ALIGNMENT_BOTTOM
	b.add_theme_constant_override("icon_max_width", 44)
	Kit.icon(b, "ui_cadeado")
