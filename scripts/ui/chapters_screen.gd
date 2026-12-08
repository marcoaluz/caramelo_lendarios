extends Control
## Tela Capítulos (P19): um botão por capítulo do jogo; o sandbox só aparece no modo debug.

const Kit = preload("res://scripts/ui/ui_kit.gd")

var app: Control
var list_box: VBoxContainer
var buttons: Array = []  # Button por capítulo, na ordem de app.chapter_count()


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
	list_box.add_theme_constant_override("separation", 16)
	scroll.add_child(list_box)


func refresh() -> void:
	for c in list_box.get_children():
		list_box.remove_child(c)
		c.queue_free()
	buttons = []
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
		b.custom_minimum_size = Vector2(0, 120)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var head := "Cap. %d · %s" % [book, info["name"]] if book < app.game_chapter_count() else String(info["name"])
		if open:
			b.text = "%s\n%d/%d fases · %d/%d ★" % [head, done, total, stars, total * 3]
		else:
			b.text = "%s\n%s" % [head, _locked_line(book)]
			b.disabled = true
		list_box.add_child(b)
		buttons.append(b)


## PROGRESSAO §17.4: diz quantas estrelas faltam; sem mínimo (ou já atingido), "bloqueado".
func _locked_line(book: int) -> String:
	if book > 0 and book < app.game_chapter_count():
		var key: Dictionary = app.chapter_key(book)
		if int(key["need"]) > 0 and int(key["have"]) < int(key["need"]):
			return "★ %d/%d para abrir" % [int(key["have"]), int(key["need"])]
	return "bloqueado"
