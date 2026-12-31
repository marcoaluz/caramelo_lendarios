extends Control
## Tela Configurações (P19, P29): modo de jogo (perfil), velocidade padrão, mostrar alcance e modo
## debug (estes três em user://ajustes.cfg).

const Kit = preload("res://scripts/ui/ui_kit.gd")
const Settings = preload("res://scripts/ui/settings.gd")
const Econ = preload("res://scripts/progress/economy.gd")

var app: Control
var mode_buttons := {}   # modo -> Button
var speed_buttons := {}  # 1/2 -> Button
var reach_btn: Button
var debug_btn: Button
var drag_btn: Button
var shake_btn: Button
var vibrate_btn: Button
var volume_label: Label
var music_label: Label
var mute_btn: Button
var art_btn: Button
var mode_card: Control   # P68: cartões de desenvolvimento (main.dev_options_visible)
var art_note: Label
var debug_card: Control
var telemetry_card: Control  # só com main.telemetry_visible()
var telemetry_btn: Button
var export_btn: Button
var erase_btn: Button
var export_note: Label
var export_box: TextEdit
var confirm_box: VBoxContainer
var msg_label: Label


func setup(main: Control) -> void:
	app = main
	var col := Kit.frame(self, 18)
	Kit.header(col, "Configurações", app.go_back)
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	col.add_child(scroll)
	var list := VBoxContainer.new()
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list.add_theme_constant_override("separation", 16)
	scroll.add_child(list)
	_build_game_cards(list)
	_build_comfort_cards(list)
	msg_label = Kit.label("", 24, Kit.SOFT)
	list.add_child(msg_label)


func _build_game_cards(list: VBoxContainer) -> void:
	var box := _card(list, "Modo de jogo")
	mode_card = box.get_parent()
	var modes := _choice_row(box)
	var mgroup := ButtonGroup.new()
	for m in [[Econ.MODE_PROGRESSION, "Progressão"], [Econ.MODE_TEST, "Teste (Nv fixo)"]]:
		var mid: String = m[0]
		var b := _toggle(m[1], mgroup, func(): _on_mode(mid))
		mode_buttons[mid] = b
		modes.add_child(b)

	box = _card(list, "Velocidade padrão da resolução")
	var speeds := _choice_row(box)
	var sgroup := ButtonGroup.new()
	for sp in [1, 2]:
		var v: int = sp
		var b := _toggle("%d×" % v, sgroup, func(): _on_speed(v))
		speed_buttons[v] = b
		speeds.add_child(b)

	box = _card(list, "Visual")
	art_btn = _switch(box, _on_art)
	art_note = Kit.label("Desligada: tabuleiro em formas e letras.", 22, "CardNote")
	box.add_child(art_note)
	reach_btn = _switch(box, _on_reach)


func _build_comfort_cards(list: VBoxContainer) -> void:
	var box := _card(list, "Som")
	var vrow := _choice_row(box)
	var vminus := Kit.button("−", func(): change_volume(-Settings.VOLUME_STEP), 36, 120)
	var vplus := Kit.button("+", func(): change_volume(Settings.VOLUME_STEP), 36, 120)
	volume_label = Kit.label("", 28, "CardText")
	volume_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	volume_label.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	vrow.add_child(vminus)
	vrow.add_child(volume_label)
	vrow.add_child(vplus)
	var mrow := _choice_row(box)
	var mminus := Kit.button("−", func(): change_music_volume(-Settings.VOLUME_STEP), 36, 120)
	var mplus := Kit.button("+", func(): change_music_volume(Settings.VOLUME_STEP), 36, 120)
	music_label = Kit.label("", 28, "CardText")
	music_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	music_label.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var micon := Kit.icon(Kit.button("", func(): pass, 26), "icone_musica")
	micon.flat = true
	micon.focus_mode = Control.FOCUS_NONE
	mrow.add_child(micon)
	mrow.add_child(mminus)
	mrow.add_child(music_label)
	mrow.add_child(mplus)
	mute_btn = _switch(box, _on_mute)

	box = _card(list, "Ritmo")
	drag_btn = _switch(box, _on_drag)
	box.add_child(Kit.label("Ligado: arraste o guardião até a casa. O toque continua valendo.", 22, "CardNote"))
	shake_btn = _switch(box, _on_shake)
	vibrate_btn = _switch(box, _on_vibrate)

	_build_telemetry_card(list)

	box = _card(list, "Modo debug")
	debug_card = box.get_parent()
	debug_btn = _switch(box, _on_debug)
	box.add_child(Kit.label("O debug libera todas as fases e o capítulo Sandbox.", 22, "CardNote"))


## Cartão com título; devolve a coluna onde entram os controles.
func _card(list: VBoxContainer, title: String) -> VBoxContainer:
	var card := Kit.panel("CardPanel")
	list.add_child(card)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 12)
	card.add_child(box)
	var l := Kit.label(title, 28, "CardTitle")
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	box.add_child(l)
	return box


func _switch(box: VBoxContainer, cb: Callable) -> Button:
	var b := Kit.button("", cb, 26)
	box.add_child(b)
	return b


func _choice_row(box: VBoxContainer) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	box.add_child(row)
	return row


func _toggle(text: String, group: ButtonGroup, cb: Callable) -> Button:
	var b := Kit.button(text, cb, 26)
	b.toggle_mode = true
	b.theme_type_variation = "ChoiceButton"
	b.button_group = group
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return b


## P27 (TESTE_HUMANO T1/T2): registrar, exportar e apagar os dados do teste (só no aparelho).
func _build_telemetry_card(list: VBoxContainer) -> void:
	var box := _card(list, "Dados do teste")
	telemetry_card = box.get_parent()
	telemetry_btn = _switch(box, _on_telemetry)
	export_btn = _switch(box, export_telemetry)
	export_btn.text = "Exportar dados do teste"
	erase_btn = _switch(box, _on_erase)
	erase_btn.text = "Apagar dados do teste"
	confirm_box = VBoxContainer.new()
	confirm_box.add_theme_constant_override("separation", 12)
	confirm_box.visible = false
	box.add_child(confirm_box)
	confirm_box.add_child(Kit.label("Apagar os dados do teste? O progresso do jogo não muda.", 24, "CardNote"))
	var row := _choice_row(confirm_box)
	var yes := Kit.button("Apagar", erase_telemetry, 26)
	yes.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var no := Kit.button("Cancelar", _on_erase_cancel, 26)
	no.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(yes)
	row.add_child(no)
	export_note = Kit.label("", 22, "CardNote")
	export_note.visible = false
	box.add_child(export_note)
	export_box = TextEdit.new()
	export_box.editable = false
	export_box.custom_minimum_size = Vector2(0, 360)
	export_box.visible = false
	box.add_child(export_box)


func refresh() -> void:
	var dev: bool = app.dev_options_visible()
	mode_card.visible = dev
	art_btn.visible = dev
	art_note.visible = dev
	debug_card.visible = dev
	telemetry_card.visible = app.telemetry_visible()
	for mid in mode_buttons:
		var mb: Button = mode_buttons[mid]
		mb.set_pressed_no_signal(mid == app.profile.mode)
	for sp in speed_buttons:
		var sb: Button = speed_buttons[sp]
		sb.set_pressed_no_signal(sp == app.settings.speed)
	reach_btn.text = "Mostrar alcance: " + ("ligado" if app.settings.show_reach else "desligado")
	debug_btn.text = "Debug: " + ("ligado" if app.settings.debug else "desligado")
	drag_btn.text = "Arrastar para posicionar: " + ("ligado" if app.settings.arrastar else "desligado")
	shake_btn.text = "Tremor da tela: " + ("ligado" if app.settings.tremor else "desligado")
	vibrate_btn.text = "Vibração: " + ("ligada" if app.settings.vibrar else "desligada")
	volume_label.text = "Efeitos: %d%%" % app.settings.volume
	music_label.text = "Música: %d%%" % app.settings.musica
	mute_btn.text = "Som: " + ("mudo" if app.settings.mudo else "ligado")
	art_btn.text = "Arte: " + ("ligada" if app.settings.arte else "desligada")
	telemetry_btn.text = "Registrar dados do teste: " + ("ligado" if app.settings.telemetria else "desligado")
	# Com arte, o que está ligado ganha o "check".
	for pair in [[reach_btn, app.settings.show_reach], [debug_btn, app.settings.debug],
			[drag_btn, app.settings.arrastar], [shake_btn, app.settings.tremor],
			[vibrate_btn, app.settings.vibrar], [art_btn, app.settings.arte]]:
		Kit.icon(pair[0], "icone_check" if pair[1] else "icone_fechar")
	Kit.icon(mute_btn, "icone_som")


func _on_mode(m: String) -> void:
	app.set_mode(m)
	msg_label.text = "Modo Teste: tudo aberto, nada é salvo." if app.testing() else "Modo Progressão: fases liberadas aos poucos."
	refresh()


func _on_speed(v: int) -> void:
	app.settings.speed = v
	app.save_settings()
	refresh()


func _on_reach() -> void:
	app.settings.show_reach = not app.settings.show_reach
	app.save_settings()
	refresh()


func _on_art() -> void:
	app.settings.arte = not app.settings.arte
	app.save_settings()
	app.apply_art()
	refresh()


func _on_drag() -> void:
	app.settings.arrastar = not app.settings.arrastar
	app.save_settings()
	refresh()


func _on_shake() -> void:
	app.settings.tremor = not app.settings.tremor
	app.save_settings()
	refresh()


func _on_vibrate() -> void:
	app.settings.vibrar = not app.settings.vibrar
	app.save_settings()
	refresh()


func _on_debug() -> void:
	app.settings.debug = not app.settings.debug
	app.save_settings()
	msg_label.text = "Debug ligado: todas as fases e o Sandbox abertos." if app.settings.debug else "Debug desligado."
	refresh()


func _on_telemetry() -> void:
	app.settings.telemetria = not app.settings.telemetria
	app.save_settings()
	app.telemetry.set_enabled(app.settings.telemetria)
	refresh()


## Copia o texto para a área de transferência e o mostra, rolável; a linha de aviso não é copiada.
func export_telemetry() -> void:
	var txt: String = app.telemetry.export_text()
	DisplayServer.clipboard_set(txt)
	export_note.text = "Copiado para a área de transferência."
	export_note.visible = true
	export_box.text = txt
	export_box.visible = true


func _on_erase() -> void:
	confirm_box.visible = true


func _on_erase_cancel() -> void:
	confirm_box.visible = false


func erase_telemetry() -> void:
	app.telemetry.clear()
	confirm_box.visible = false
	export_box.visible = false
	export_note.visible = false
	msg_label.text = "Dados do teste apagados."


## P24: soma `delta` ao volume (0..100), aplica no Sfx e toca `botao` como amostra.
func change_volume(delta: int) -> void:
	app.settings.volume = clampi(app.settings.volume + delta, 0, 100)
	app.apply_audio()
	app.save_settings()
	var sfx: Node = get_node_or_null("/root/Sfx")
	if sfx != null:
		sfx.call("play", "botao")
	refresh()


## P38: soma `delta` ao volume da Música (0..100) e aplica no Sfx.
func change_music_volume(delta: int) -> void:
	app.settings.musica = clampi(app.settings.musica + delta, 0, 100)
	app.apply_audio()
	app.save_settings()
	refresh()


func _on_mute() -> void:
	app.settings.mudo = not app.settings.mudo
	app.apply_audio()
	app.save_settings()
	refresh()
