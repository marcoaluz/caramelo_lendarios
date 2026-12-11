extends Control
## Tela "Guardiões" (docs/PROGRESSAO.md §12): moedas, uma linha por guardião na ordem fixa,
## botão Evoluir (ou Comprar, no guardião pago, §15.6) e, para o dono, Subir estrela
## (§22.7). Só lê e altera o Profile recebido; quem salva é o callback `save`.

signal closed

const Econ = preload("res://scripts/progress/economy.gd")
const Guardians = preload("res://scripts/data/guardians.gd")
const Cards = preload("res://scripts/ui/cards.gd")
const Kit = preload("res://scripts/ui/ui_kit.gd")
const Token = preload("res://scripts/ui/token.gd")

const SILHOUETTE := Color(0.07, 0.05, 0.04)  # retrato de guardião bloqueado

var profile: Profile
var save: Callable
var view_only := false  # PROGRESSAO §12: no modo Teste a tela é só de consulta
var provider: PurchaseProvider  # PROGRESSAO §15.5: recebido a cada abertura

var coins_label: Label
var test_label: Label
var msg_label: Label
var list_box: VBoxContainer


func setup(p: Profile, save_cb: Callable, shop: PurchaseProvider, only_view := false) -> void:
	profile = p
	provider = shop
	save = save_cb
	view_only = only_view
	if list_box == null:
		_build()
	msg_label.text = ""
	test_label.visible = view_only
	refresh()


func _build() -> void:
	var col := Kit.frame(self, 14)
	var box := Kit.coins_box(24)
	coins_label = box[1]
	Kit.header(col, "Guardiões", func(): closed.emit(), box[0])

	test_label = Kit.label("Modo Teste: evoluir só na Progressão.", 24, Kit.SOFT)
	col.add_child(test_label)

	msg_label = Kit.label("", 24, "MsgLabel")
	msg_label.custom_minimum_size = Vector2(0, 40)
	col.add_child(msg_label)

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	col.add_child(scroll)
	list_box = VBoxContainer.new()
	list_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list_box.add_theme_constant_override("separation", 14)
	scroll.add_child(list_box)


func refresh() -> void:
	coins_label.text = str(profile.coins) if Kit.art_on() else "Moedas: %d" % profile.coins
	for c in list_box.get_children():
		c.queue_free()
	for gid in Econ.visible_guardians():
		list_box.add_child(_row(gid))


func _row(gid: String) -> Control:
	var gd: Dictionary = profile.guardians[gid]
	var unlocked: bool = gd["unlocked"]
	var level: int = gd["level"]
	var card := Kit.panel("CardPanel")
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	card.add_child(row)
	var lent := Econ.is_paid(gid) and not unlocked  # PROGRESSAO §15.3
	row.add_child(_portrait(gid, not unlocked and not lent))
	row.add_child(_info(gid, lent))
	var actions := VBoxContainer.new()  # empilhados: a largura da linha não muda
	actions.add_theme_constant_override("separation", 10)
	actions.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	actions.add_child(_buy_button(gid) if lent else _evolve_button(gid, unlocked, level))
	if unlocked:
		actions.add_child(_star_button(gid, int(gd["stars"])))
	for action: Button in actions.get_children():
		if not action.disabled:
			action.theme_type_variation = Kit.PRIMARY
	row.add_child(actions)
	return card


## Com arte: medalhão com o retrato aprovado (ou a sigla). Bloqueado: o retrato vira
## silhueta preta, com um cadeado no meio.
## Sem arte: quadrado na cor do guardião com a letra.
func _portrait(gid: String, locked: bool) -> Control:
	if not Kit.art_on():
		return _plain_portrait(gid)
	var picture := Kit.portrait(gid)
	var holder := Token.medal(gid, 96, picture)
	holder.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	if locked:
		if picture == null:
			holder.modulate = Color(0.45, 0.45, 0.45)
		else:
			picture.modulate = SILHOUETTE
		var lock := Kit.image("ui_cadeado", Vector2.ZERO)
		lock.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
		lock.offset_left = -22
		lock.offset_top = -22
		lock.offset_right = 22
		lock.offset_bottom = 22
		holder.add_child(lock)
	return holder


func _plain_portrait(gid: String) -> Control:
	var data: Dictionary = Guardians.GUARDIANS[gid]
	var holder := Control.new()
	holder.custom_minimum_size = Vector2(64, 64)
	holder.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var square := PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = data["color"]
	sb.set_corner_radius_all(10)
	square.add_theme_stylebox_override("panel", sb)
	square.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var letter := Kit.label(data["letter"], 30, "CardText", false)
	letter.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	letter.add_theme_color_override("font_color", Color(0.08, 0.1, 0.07))
	square.add_child(letter)
	holder.add_child(square)
	return holder


func _info(gid: String, lent: bool) -> VBoxContainer:
	var info := VBoxContainer.new()
	info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	info.add_theme_constant_override("separation", 2)
	var name_label := Kit.label(Guardians.GUARDIANS[gid]["name"], 28, "CardTitle")
	name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	info.add_child(name_label)
	var card := Cards.text_of(gid)
	if card != "":
		info.add_child(_info_label(card, "CardText"))
	info.add_child(_info_label(_stats_text(gid), "CardNote"))
	var stars := int(profile.guardians[gid]["stars"])
	info.add_child(_info_label("%d★ %s" % [stars, Econ.tier_name(stars)], "CardNote"))
	if lent:
		info.add_child(_info_label(_lent_text(gid), "CardNote"))
	return info


func _info_label(t: String, variation: String) -> Label:
	var label := Kit.label(t, 22, variation)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	return label


## PROGRESSAO §12 e §15.6: o pago emprestado joga em Poder 1 e não mostra a meta de fragmentos.
func _stats_text(gid: String) -> String:
	var gd: Dictionary = profile.guardians[gid]
	var level: int = gd["level"]
	var power := Econ.power_for_level(level)
	var frags := "Fragmentos %d" % int(gd["fragments"])
	if not bool(gd["unlocked"]):
		if Econ.is_paid(gid):
			power = 1
		else:
			frags += "/%d" % Econ.FRAGMENTS_TO_UNLOCK
	return "Nv %d · Poder %d · %s" % [level, power, frags]


func _lent_text(gid: String) -> String:
	if not provider.is_available():
		return "Emprestado nas fases"
	return "Emprestado nas fases · %s (compra de teste)" % Econ.PRICE_LABELS[gid]


func _row_action(text: String, disabled: bool) -> Button:
	var btn := Button.new()
	btn.custom_minimum_size = Vector2(176, 80)  # alvo de toque ≥ 72 px (P19)
	btn.add_theme_font_size_override("font_size", 22)
	btn.text = text
	btn.disabled = disabled
	return btn


func _evolve_button(gid: String, unlocked: bool, level: int) -> Button:
	var btn: Button
	if not unlocked:
		btn = _row_action("Bloqueado", true)
	elif level >= Econ.MAX_LEVEL:
		btn = _row_action("Máximo", true)
	else:
		btn = _row_action("Evoluir (%d)" % Econ.level_cost(level), view_only)
	btn.pressed.connect(func(): evolve(gid))
	return btn


## PROGRESSAO §22.7: ativo mesmo sem saldo (o toque explica quanto falta).
func _star_button(gid: String, stars: int) -> Button:
	var cost := Econ.star_cost(stars)
	var btn: Button
	if cost < 0:
		btn = _row_action("Ultimate", true)
	else:
		btn = _row_action("Subir estrela (%d)" % cost, view_only)
	btn.pressed.connect(func(): raise_star(gid))
	return btn


func _buy_button(gid: String) -> Button:
	if not provider.is_available():
		return _row_action("Emprestado", true)
	var btn := _row_action("Comprar", view_only)
	btn.pressed.connect(func(): buy(gid))
	return btn


## PROGRESSAO §15.6: pede a compra ao provedor (nunca no modo Teste).
func buy(gid: String) -> void:
	if view_only or not provider.is_available():
		return
	provider.purchase(gid, _on_purchase.bind(gid))


func _on_purchase(done: bool, gid: String) -> void:
	if not done:
		_set_msg("Compra não concluída: nada mudou.", true)
		return
	var err := profile.buy_guardian(gid)
	if err != "":
		_set_msg(err, true)
		return
	var data: Dictionary = Guardians.GUARDIANS[gid]
	var article := str(data.get("article", "o"))
	var owned := "sua" if article == "a" else "seu"
	_set_msg("%s %s agora é %s! Já pode evoluir." % [article.to_upper(), data["name"], owned])
	save.call()
	refresh()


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


## PROGRESSAO §22.3: sobe uma estrela e mostra a mensagem; salva se deu certo.
func raise_star(gid: String) -> void:
	if view_only:
		return
	var err := profile.raise_star(gid)
	if err != "":
		_set_msg(err, true)
		return
	var stars := int(profile.guardians[gid]["stars"])
	_set_msg("%s agora é %s (%d★)!" % [Guardians.GUARDIANS[gid]["name"], Econ.tier_name(stars), stars])
	save.call()
	refresh()


func _set_msg(t: String, warn := false) -> void:
	msg_label.text = t
	msg_label.theme_type_variation = Kit.WARN if warn else "MsgLabel"
