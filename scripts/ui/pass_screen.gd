extends Control
## Tela Passe (PROGRESSAO §26): nível e XP da temporada, as 30 recompensas das duas trilhas à
## vista antes de comprar, `Receber tudo` e a compra da trilha premium.

const Kit = preload("res://scripts/ui/ui_kit.gd")
const L = preload("res://scripts/ui/live_kit.gd")
const Season = preload("res://scripts/live/season.gd")
const Rewards = preload("res://scripts/live/rewards.gd")
const Shop = preload("res://scripts/live/shop.gd")
const Missions = preload("res://scripts/live/missions.gd")

const HOW := "Fase nova vencida: %d XP · Desafio do Dia: %d XP · Missão: %d XP"
const DOUBLE := "Fragmentos em dobro em toda vitória, até a temporada acabar"
const WILD := "%d curingas: viram fragmento de qualquer carta sua"
const NO_SEASON := "A próxima temporada ainda não começou."
const DONE := Color(0.55, 0.52, 0.42)

var app: Control
var title_label: Label
var level_label: Label
var time_label: Label
var bar: ProgressBar
var msg_label: Label
var claim_btn: Button
var premium_btn: Button
var list: VBoxContainer
var cells: Dictionary = {}  # "free:3" -> PanelContainer
var showcase: PanelContainer  # vitrine da premium, no alto da lista
var bonus_row: Control        # prêmios depois do nível 30


func setup(main: Control) -> void:
	app = main
	var col := Kit.frame(self, 10)
	title_label = Kit.header(col, "Passe", app.go_back)
	var top := Kit.panel("CardPanel")
	col.add_child(top)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 8)
	top.add_child(box)
	level_label = Kit.label("", 28, "CardTitle")
	box.add_child(level_label)
	bar = L.bar(0.0, 28.0)
	box.add_child(bar)
	time_label = Kit.label("", 21, "CardText")
	box.add_child(time_label)
	var how := Kit.label(HOW % [Season.XP_NEW_STAGE, Season.XP_DAILY_WIN, Missions.XP], 19, "CardNote")
	box.add_child(how)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	col.add_child(row)
	claim_btn = L.button("Receber tudo", claim_all, true)
	premium_btn = L.button("", buy_premium)
	for b: Button in [claim_btn, premium_btn]:
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(b)
	msg_label = Kit.label("", 24, "MsgLabel")
	msg_label.custom_minimum_size = Vector2(L.WIDTH, 0)
	msg_label.visible = false
	col.add_child(msg_label)
	list = L.scroll_list(col, 8)


func _fill_heads() -> void:
	var heads := HBoxContainer.new()
	heads.add_theme_constant_override("separation", 10)
	list.add_child(heads)
	var gap := Control.new()
	gap.custom_minimum_size.x = 70
	heads.add_child(gap)
	for t in ["Grátis", "Premium"]:
		var l := Kit.label(t, 26, Kit.GOLD, false)
		l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		heads.add_child(l)


func refresh() -> void:
	_set_msg("")
	_fill()


func _fill() -> void:
	var p: Profile = app.profile
	var season := Season.by_id(p.live.season_id)
	L.clear(list)
	cells = {}
	var on := not season.is_empty()
	title_label.text = str(season.get("name", "Passe"))
	claim_btn.visible = on
	premium_btn.visible = on
	if not on:
		level_label.text = NO_SEASON
		time_label.text = ""
		bar.value = 0.0
		return
	var level := Season.level_of(p.live.season_xp)
	var in_level := Season.xp_in_level(p.live.season_xp)
	level_label.text = "Nível %d de %d · %d/%d XP" % [level, Season.LEVELS, in_level, Season.xp_per_level()]
	bar.value = float(in_level) / Season.xp_per_level()
	if level >= Season.LEVELS:  # a barra passa a contar o próximo prêmio extra
		var extra := (p.live.season_xp - Season.LEVELS * Season.xp_per_level()) % Season.BONUS_XP
		level_label.text = "Nível %d · próximo extra: %d/%d XP" % [level, extra, Season.BONUS_XP]
		bar.value = float(extra) / Season.BONUS_XP
	var days := Season.days_left(season, app.today())
	time_label.text = "Fica aberta até a próxima temporada." if days < 0 else \
		"Último dia." if days == 1 else "Faltam %d dias." % days
	var ready := 0
	for track: String in Season.TRACKS:
		ready += LiveOps.pass_ready(p, track).size() + LiveOps.bonus_ready(p, track)
	claim_btn.text = "Receber tudo (%d)" % ready if ready > 0 else "Nada para receber"
	claim_btn.disabled = ready == 0 or app.testing()
	_fill_premium(p, season)
	_fill_showcase(season, p.live.has_premium())
	_fill_heads()
	for n in range(1, Season.LEVELS + 1):
		_level_row(p, season, n, level)
	_fill_bonus(p)


## O que a premium dá, à vista antes de comprar: os dois visuais, a borda e o que acelera as cartas.
## Depois de comprar, sobra só o lembrete do que segue valendo.
func _fill_showcase(season: Dictionary, owned: bool) -> void:
	showcase = Kit.panel("CardPanel")
	list.add_child(showcase)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 10)
	showcase.add_child(box)
	if owned:
		box.add_child(Kit.label(DOUBLE, 21, "CardText"))
		var left: int = app.profile.live.wild
		box.add_child(Kit.label("%s para usar na página de cada carta" % Rewards.plural(left, "curinga", "curingas"), 21, "CardText"))
		return
	box.add_child(Kit.label("Na premium desta temporada", 26, "CardTitle"))
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	box.add_child(row)
	for id: String in Season.highlights(season):
		var col := VBoxContainer.new()
		col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var pic := L.swatch(id, 190.0)
		pic.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		col.add_child(pic)
		var name_label := Kit.label(L.Cosmetics.name_of(id), 20, "CardText")
		name_label.custom_minimum_size.x = 200
		col.add_child(name_label)
		row.add_child(col)
	for text: String in [WILD % Season.total(season, "premium", "wild"), DOUBLE]:
		box.add_child(Kit.label(text, 21, "CardText"))


func _fill_bonus(p: Profile) -> void:
	var ready := LiveOps.bonus_ready(p, "free") + LiveOps.bonus_ready(p, "premium")
	var row := L.card(list)
	row.add_child(Kit.image("ui_estrela_cheia", Vector2(56, 56)))
	L.texts(row, "Depois do %d" % Season.LEVELS, "A cada %d XP: %s no grátis e %s na premium.%s" % [Season.BONUS_XP,
		Rewards.text(Season.BONUS["free"]), Rewards.text(Season.BONUS["premium"]), " Pronto!" if ready > 0 else ""], 500.0)
	bonus_row = row


func _fill_premium(p: Profile, season: Dictionary) -> void:
	var id := str(season["product"])
	var provider: PurchaseProvider = app.purchase_provider
	if p.live.has_premium():
		premium_btn.text = "Premium liberada"
		premium_btn.disabled = true
		return
	premium_btn.disabled = not provider.is_available()
	var price := Shop.price_text(id, provider.price_label(id))
	premium_btn.text = "Liberar premium\n%s%s" % [price, " (teste)" if provider.is_test() else ""]


func _level_row(p: Profile, season: Dictionary, n: int, level: int) -> void:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	var num := Kit.label(str(n), 28, Kit.GOLD if n <= level else Kit.SOFT, false)
	num.custom_minimum_size.x = 70
	num.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	row.add_child(num)
	for track: String in Season.TRACKS:
		row.add_child(_cell(p, season, track, n, level))
	list.add_child(row)


func _cell(p: Profile, season: Dictionary, track: String, n: int, level: int) -> Control:
	var reward := Season.reward(season, track, n)
	var claimed: bool = (p.live.claimed[track] as Array).has(n)
	var panel := Kit.panel("CardPanel")
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	panel.custom_minimum_size = Vector2(290, 96)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	panel.add_child(row)
	row.add_child(_picture(reward))
	var state := ""
	if claimed:
		state = "Recebido"
	elif n <= level:
		state = "Pronto!" if track == "free" or p.live.has_premium() else "Com a premium"
	L.texts(row, "", Rewards.text(reward), 180.0)
	if state != "":
		var l := Kit.label(state, 19, "CardNote")
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		row.get_child(1).add_child(l)
	if claimed:
		panel.modulate = Color(0.75, 0.75, 0.72)
	cells["%s:%d" % [track, n]] = panel
	return panel


func _picture(reward: Dictionary) -> Control:
	if reward.has("guardian"):
		return L.medal(str(reward["guardian"]), 72.0)
	if reward.has("fragments"):
		return L.medal(str((reward["fragments"] as Dictionary).keys()[0]), 60.0)
	if reward.has("wild"):
		return L.wild_icon(60.0)
	if reward.has("cosmetics"):
		return L.swatch(str((reward["cosmetics"] as Array)[0]), 72.0)
	return Kit.image(Rewards.icon_id(reward), Vector2(56, 56))


func claim_all() -> void:
	if app.testing():
		return
	var got := LiveOps.claim_all_pass(app.profile)
	if got.is_empty():
		return
	app.save()
	_fill()
	_set_msg("Recebido: %d %s." % [got.size(), "recompensa" if got.size() == 1 else "recompensas"])


func buy_premium() -> void:
	var season := Season.by_id(app.profile.live.season_id)
	if season.is_empty():
		return
	app.buy_product(str(season["product"]), func(done: bool, message: String):
		_fill()
		_set_msg("Premium liberada! Toque em Receber tudo." if done else message, not done))


func _set_msg(text: String, warn := false) -> void:
	msg_label.text = text
	msg_label.theme_type_variation = Kit.WARN if warn else "MsgLabel"
	msg_label.visible = text != ""
