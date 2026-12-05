extends Control
## Tela "Guardiões" (docs/PROGRESSAO.md §12): moedas, uma linha por guardião na ordem fixa,
## botão Evoluir. Só lê e altera o Profile recebido; quem salva é o callback `save`.

signal closed

const Econ = preload("res://scripts/progress/economy.gd")
const Guardians = preload("res://scripts/data/guardians.gd")

var profile: Profile
var save: Callable
var view_only := false  # PROGRESSAO §12: no modo Teste a tela é só de consulta

var coins_label: Label
var test_label: Label
var msg_label: Label
var list_box: VBoxContainer


func setup(p: Profile, save_cb: Callable, only_view := false) -> void:
	profile = p
	save = save_cb
	view_only = only_view
	if list_box == null:
		_build()
	msg_label.text = ""
	test_label.visible = view_only
	refresh()


func _build() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	var bg := ColorRect.new()
	bg.color = Color(0.105, 0.149, 0.098)
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for side in ["left", "right", "top", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 20)
	add_child(margin)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 12)
	margin.add_child(col)

	var header := HBoxContainer.new()
	var back := Button.new()
	back.text = "Voltar"
	back.custom_minimum_size = Vector2(150, 72)
	back.pressed.connect(func(): closed.emit())
	header.add_child(back)
	var title := Label.new()
	title.text = "Guardiões"
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 34)
	header.add_child(title)
	coins_label = Label.new()
	coins_label.custom_minimum_size = Vector2(150, 0)
	coins_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	coins_label.add_theme_color_override("font_color", Color(1.0, 0.84, 0.2))
	header.add_child(coins_label)
	col.add_child(header)

	test_label = Label.new()
	test_label.text = "Modo Teste: evoluir só na Progressão."
	test_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	test_label.add_theme_font_size_override("font_size", 24)
	test_label.add_theme_color_override("font_color", Color(0.8, 0.85, 0.75))
	col.add_child(test_label)

	msg_label = Label.new()
	msg_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	msg_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	msg_label.custom_minimum_size = Vector2(0, 40)
	msg_label.add_theme_font_size_override("font_size", 24)
	col.add_child(msg_label)

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	col.add_child(scroll)
	list_box = VBoxContainer.new()
	list_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list_box.add_theme_constant_override("separation", 10)
	scroll.add_child(list_box)


func refresh() -> void:
	coins_label.text = "Moedas: %d" % profile.coins
	for c in list_box.get_children():
		c.queue_free()
	for gid in Econ.GUARDIAN_ORDER:
		list_box.add_child(_row(gid))


func _row(gid: String) -> Control:
	var data: Dictionary = Guardians.GUARDIANS[gid]
	var gd: Dictionary = profile.guardians[gid]
	var unlocked: bool = gd["unlocked"]
	var level: int = gd["level"]
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)

	var square := PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = data["color"]
	sb.set_corner_radius_all(10)
	square.add_theme_stylebox_override("panel", sb)
	square.custom_minimum_size = Vector2(64, 64)
	var letter := Label.new()
	letter.text = data["letter"]
	letter.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	letter.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	letter.add_theme_color_override("font_color", Color(0.08, 0.1, 0.07))
	square.add_child(letter)
	row.add_child(square)

	var info := VBoxContainer.new()
	info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	info.add_theme_constant_override("separation", 0)
	var name_label := Label.new()
	name_label.text = data["name"]
	name_label.add_theme_font_size_override("font_size", 26)
	info.add_child(name_label)
	var stats := Label.new()
	var frags := "Fragmentos %d" % int(gd["fragments"])
	if not unlocked:
		frags = "Fragmentos %d/%d" % [int(gd["fragments"]), Econ.FRAGMENTS_TO_UNLOCK]
	stats.text = "Nv %d · Poder %d · %s" % [level, Econ.power_for_level(level), frags]
	stats.add_theme_font_size_override("font_size", 20)
	stats.add_theme_color_override("font_color", Color(0.8, 0.85, 0.75))
	info.add_child(stats)
	row.add_child(info)

	var btn := Button.new()
	btn.custom_minimum_size = Vector2(190, 72)  # alvo de toque ≥ 72 px (P19)
	btn.add_theme_font_size_override("font_size", 22)
	if not unlocked:
		btn.text = "Bloqueado"
		btn.disabled = true
	elif level >= Econ.MAX_LEVEL:
		btn.text = "Máximo"
		btn.disabled = true
	else:
		btn.text = "Evoluir (%d)" % Econ.level_cost(level)
		btn.disabled = view_only
	btn.pressed.connect(func(): evolve(gid))
	row.add_child(btn)
	return row


## PROGRESSAO §6: evolui e mostra a mensagem; salva se deu certo.
func evolve(gid: String) -> void:
	if view_only:  # Teste: nada chama Profile.evolve, nada gasta, nada salva
		return
	var before := Econ.power_for_level(int(profile.guardians[gid]["level"]))
	var err := profile.evolve(gid)
	if err != "":
		_set_msg(err, true)
		return
	var level: int = profile.guardians[gid]["level"]
	var power := Econ.power_for_level(level)
	var gname: String = Guardians.GUARDIANS[gid]["name"]
	if power != before:
		_set_msg("%s subiu para o Nv %d! Poder %d." % [gname, level, power])
	else:
		_set_msg("%s subiu para o Nv %d." % [gname, level])
	save.call()
	refresh()


func _set_msg(t: String, warn := false) -> void:
	msg_label.text = t
	msg_label.add_theme_color_override("font_color", Color(1, 0.5, 0.45) if warn else Color(0.85, 0.9, 0.8))
