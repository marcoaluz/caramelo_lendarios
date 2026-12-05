extends Control
## Tela Lista de fases (P19): grade com número e estrelas; bloqueadas pelo perfil
## (`liberadas`) no modo Progressão, todas abertas no Teste e no debug.

const Kit = preload("res://scripts/ui/ui_kit.gd")

var app: Control
var book := 0
var title_label: Label
var grid: GridContainer
var buttons: Array = []  # Button por fase do capítulo, na ordem


func setup(main: Control) -> void:
	app = main
	var col := Kit.frame(self)
	title_label = Kit.header(col, "", app.go_back)
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	col.add_child(scroll)
	var center := CenterContainer.new()
	center.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(center)
	grid = GridContainer.new()
	grid.columns = 4
	grid.add_theme_constant_override("h_separation", 14)
	grid.add_theme_constant_override("v_separation", 14)
	center.add_child(grid)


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
	for i in range(r[0], r[1]):
		var lv: Dictionary = app.levels[i]
		var idx: int = i
		var b := Kit.button("", func(): app.play_level(idx), 26)
		b.custom_minimum_size = Vector2(150, 120)
		if app.is_open(i):
			var s := int(app.profile.stars.get(lv["id"], 0))
			b.text = "%d\n%s" % [int(lv["number"]), Kit.stars_text(s)]
		else:
			b.text = "%d\nbloqueada" % int(lv["number"])
			b.add_theme_font_size_override("font_size", 22)
			b.disabled = true
		grid.add_child(b)
		buttons.append(b)
