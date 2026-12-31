extends Control
## Tela Convidados (PROGRESSAO §27): um cartão por guardião convidado, com a habilidade dele e as
## cinco fases. Cada fase nova dá fragmentos dele: dez e ele entra no time (a Cuca é da loja).

const Kit = preload("res://scripts/ui/ui_kit.gd")
const L = preload("res://scripts/ui/live_kit.gd")
const Cards = preload("res://scripts/ui/cards.gd")
const Guardians = preload("res://scripts/data/guardians.gd")
const Econ = preload("res://scripts/progress/economy.gd")

const LOCKED := "Vença a última fase de A Mata para abrir os convidados."

var app: Control
var lock_label: Label
var list: VBoxContainer
var stage_buttons: Dictionary = {}  # índice em app.levels -> Button


func setup(main: Control) -> void:
	app = main
	var col := Kit.frame(self, 14)
	Kit.header(col, "Convidados", app.go_back)
	lock_label = Kit.label(LOCKED, 24, Kit.WARN)
	col.add_child(lock_label)
	list = L.scroll_list(col, 16)


func refresh() -> void:
	L.clear(list)
	stage_buttons = {}
	lock_label.visible = not (app.guests_unlocked() or app.testing() or app.settings.debug)
	var by_guest := {}
	var r: Array = app.chapter_range(app.guest_book())
	for i in range(r[0], r[1]):
		var gid: String = app.guest_of(i)
		if not by_guest.has(gid):
			by_guest[gid] = []
		(by_guest[gid] as Array).append(i)
	for gid in Econ.GUEST_GUARDIANS:
		if by_guest.has(gid):
			_guest_card(gid, by_guest[gid])


func _guest_card(gid: String, indexes: Array) -> void:
	var panel := Kit.panel("CardPanel")
	list.add_child(panel)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 12)
	panel.add_child(box)
	var head := HBoxContainer.new()
	head.add_theme_constant_override("separation", 14)
	box.add_child(head)
	head.add_child(L.medal(gid, 112.0))
	var skill := Cards.text_of(gid)
	skill = skill.substr(skill.find(": ") + 2)
	L.texts(head, str(Guardians.GUARDIANS[gid]["name"]), skill.left(1).to_upper() + skill.substr(1), 470.0) \
		.add_child(_state_label(gid))
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	box.add_child(row)
	var n := 0
	for i: int in indexes:
		n += 1
		var b := _stage_button(i, n)
		row.add_child(b)
		stage_buttons[i] = b


func _state_label(gid: String) -> Label:
	var gd: Dictionary = app.profile.guardians[gid]
	var text := "Já é do seu time."
	if not bool(gd["unlocked"]):
		text = "Emprestada aqui. Para ficar com ela: Loja." if Econ.is_paid(gid) \
			else "Emprestado aqui. Fragmentos para ficar com ele: %d/%d." % [mini(int(gd["fragments"]), Econ.FRAGMENTS_TO_UNLOCK), Econ.FRAGMENTS_TO_UNLOCK]
		if str(Guardians.GUARDIANS[gid]["article"]) == "a":
			text = text.replace("Emprestado", "Emprestada").replace("com ele", "com ela")
	var l := Kit.label(text, 20, "CardNote")
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	return l


func _stage_button(i: int, n: int) -> Button:
	var b := Kit.button("", func(): app.play_level(i), 28, 100)
	b.custom_minimum_size = Vector2(100, 108)
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var stars := int(app.profile.stars.get(app.levels[i]["id"], 0))
	if not app.is_open(i):
		b.disabled = true
		b.text = str(n)
		return b
	if not Kit.art_on():
		b.text = "%d\n%s" % [n, Kit.stars_text(stars)]
		return b
	b.text = "%d\n " % n
	if stars == 0:
		b.theme_type_variation = Kit.PRIMARY
	var row := Kit.stars_row(26, 0)
	Kit.set_stars(row, stars)
	row.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	row.offset_top = -48
	row.offset_bottom = -20
	b.add_child(row)
	return b
