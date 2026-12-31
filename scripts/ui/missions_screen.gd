extends Control
## Tela Missões (PROGRESSAO §24 e §25): presente do dia (sete em roda) e as três missões da data.

const Kit = preload("res://scripts/ui/ui_kit.gd")
const L = preload("res://scripts/ui/live_kit.gd")
const DailyGift = preload("res://scripts/live/daily_gift.gd")
const Missions = preload("res://scripts/live/missions.gd")
const Rewards = preload("res://scripts/live/rewards.gd")

const PAUSE_NOTE := "Pulou um dia? A roda espera por você: nada zera."
const TODAY_COLOR := Color(1.0, 0.86, 0.42)

var app: Control
var msg_label: Label
var gift_grid: GridContainer
var gift_btn: Button
var list: VBoxContainer
var claim_buttons: Dictionary = {}  # id da missão -> Button


func setup(main: Control) -> void:
	app = main
	var col := Kit.frame(self, 14)
	Kit.header(col, "Missões", app.go_back)
	msg_label = Kit.label("", 24, "MsgLabel")
	msg_label.custom_minimum_size = Vector2(L.WIDTH, 0)
	msg_label.visible = false
	col.add_child(msg_label)
	L.section(col, "Presente do dia")
	gift_grid = GridContainer.new()
	gift_grid.columns = 4
	gift_grid.add_theme_constant_override("h_separation", 10)
	gift_grid.add_theme_constant_override("v_separation", 10)
	col.add_child(gift_grid)
	gift_btn = L.button("", claim_gift, true, 300)
	gift_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	col.add_child(gift_btn)
	L.note(col, PAUSE_NOTE, 20)
	L.section(col, "Missões de hoje")
	list = L.scroll_list(col)


func refresh() -> void:
	_set_msg("")
	_fill()


## Quantas coisas esperam o toque do jogador (a Início mostra o número no botão).
static func waiting(p: Profile, date: String) -> int:
	return int(DailyGift.can_claim(p.live.gift, date)) + Missions.ready(p.live.missions).size()


func _fill() -> void:
	var p: Profile = app.profile
	var can: bool = DailyGift.can_claim(p.live.gift, app.today()) and not app.testing()
	var next := DailyGift.next_index(p.live.gift)
	L.clear(gift_grid)
	for i in DailyGift.GIFTS.size():
		gift_grid.add_child(_gift_cell(i, next, can))
	gift_btn.text = "Receber presente" if can else "Próximo presente amanhã"
	gift_btn.disabled = not can
	L.clear(list)
	claim_buttons = {}
	for id: String in p.live.missions["ids"]:
		_mission_card(p, id)


func _gift_cell(i: int, next: int, can: bool) -> Control:
	var panel := Kit.panel("CardPanel")
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	panel.custom_minimum_size = Vector2(150, 128)
	var box := VBoxContainer.new()
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_theme_constant_override("separation", 2)
	panel.add_child(box)
	box.add_child(Kit.label("Hoje" if i == next and can else "Dia %d" % (i + 1), 20, "CardTitle", false))
	var reward := DailyGift.gift(i)
	var icon := Kit.image(Rewards.icon_id(reward), Vector2(40, 40))
	icon.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	box.add_child(icon)
	var text := Kit.label(Rewards.text(reward), 17, "CardText")
	text.custom_minimum_size.x = 118
	box.add_child(text)
	if i < next:
		panel.modulate = Color(0.62, 0.62, 0.58)
	elif i == next:
		panel.self_modulate = TODAY_COLOR
	return panel


func _mission_card(p: Profile, id: String) -> void:
	var state: Dictionary = p.live.missions
	var row := L.card(list)
	var info := L.texts(row, str(Missions.LIST[id]["text"]), "%s + %d XP do passe" % [Rewards.text(Missions.REWARD), Missions.XP], 420.0)
	var n := Missions.progress(state, id)
	info.add_child(L.bar(float(n) / Missions.goal(id), 20.0))
	var b: Button
	if Missions.is_claimed(state, id):
		b = L.button("Recebida", claim_mission.bind(id), false, 150)
		b.disabled = true
	elif Missions.is_done(state, id):
		b = L.button("Receber", claim_mission.bind(id), true, 150)
		b.disabled = app.testing()
	else:
		b = L.button("%d de %d" % [n, Missions.goal(id)], claim_mission.bind(id), false, 150)
		b.disabled = true
	row.add_child(b)
	claim_buttons[id] = b


func claim_gift() -> void:
	if app.testing():
		return
	var got := LiveOps.claim_gift(app.profile, app.today())
	_after(got)


func claim_mission(id: String) -> void:
	if app.testing():
		return
	_after(LiveOps.claim_mission(app.profile, id))


func _after(got: Dictionary) -> void:
	if got.is_empty():
		return
	app.save()
	_fill()
	_set_msg("Você ganhou %s." % Rewards.text(got))


func _set_msg(text: String) -> void:
	msg_label.text = text
	msg_label.visible = text != ""
