extends Control
## Tela Início (P29): logo, Jogar, Desafio do Dia, Modo Infinito, Guardiões, Configurações,
## Sobre o jogo, Sair e o botão de som no canto.

const Kit = preload("res://scripts/ui/ui_kit.gd")
const Econ = preload("res://scripts/progress/economy.gd")
const EnergyPanel = preload("res://scripts/ui/energy_panel.gd")

const WIDTH := 500  # largura da pilha de botões
const ENERGY_TICK := 30.0  # PROGRESSAO §19.7: a linha de energia se atualiza sozinha
const MSG_ENERGY_GAINED := "Você ganhou 1 energia. Toque em Modo Infinito para jogar."

var app: Control
var coins_label: Label
var mode_label: Label
var msg_label: Label
var quit_btn: Button
var sound_btn: Button
var energy_panel: EnergyPanel
var _energy_plate: PanelContainer
var _energy_label: Label
var _mute_mark: TextureRect


func setup(main: Control) -> void:
	app = main
	var col := Kit.frame(self, 14, 0.12)
	_spacer(col, 1.0)
	_build_title(col)
	_build_status(col)
	_spacer(col, 0.6)
	_build_menu(col)
	msg_label = Kit.label("", 24, Kit.WARN)
	msg_label.custom_minimum_size = Vector2(0, 64)
	col.add_child(msg_label)
	_spacer(col, 0.4)
	_build_sound()  # último botão visível na árvore: é o 8º
	_build_energy_panel()
	_build_energy_timer()


func _spacer(col: VBoxContainer, ratio: float) -> void:
	var s := Control.new()
	s.size_flags_vertical = Control.SIZE_EXPAND_FILL
	s.size_flags_stretch_ratio = ratio
	col.add_child(s)


func _build_title(col: VBoxContainer) -> void:
	var logo := Kit.image("logo_titulo_v3", Vector2(660, 330))
	logo.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	col.add_child(logo)
	var title := Kit.label("Caramelo\ne os Lendários", 56, Kit.GOLD)
	title.set_meta("plain_only", true)
	Kit.text_style(title, "title")
	title.visible = not Kit.art_on()
	col.add_child(title)


func _build_status(col: VBoxContainer) -> void:
	var box := Kit.coins_box(28)
	var chip: PanelContainer = box[0]
	coins_label = box[1]
	chip.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	col.add_child(chip)
	var plate := Kit.panel("Plate")
	plate.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	mode_label = Kit.label("", 22, Kit.SOFT, false)
	plate.add_child(mode_label)
	col.add_child(plate)


func _build_menu(col: VBoxContainer) -> void:
	var play := _menu_button(col, "Jogar", app.open_chapters, 44, 112)
	play.theme_type_variation = Kit.PRIMARY
	Kit.icon(play, "icone_velocidade")
	Kit.icon(_menu_button(col, "Desafio do Dia", app.open_daily, 32, 88), "icone_calendario")
	Kit.icon(_menu_button(col, "Modo Infinito", app.open_infinite, 32, 88), "icone_tentar_de_novo")
	_build_energy_line(col)
	Kit.icon(_menu_button(col, "Guardiões", app.open_guardians, 32, 88), "icone_fragmento")
	Kit.icon(_menu_button(col, "Configurações", app.open_settings, 32, 88), "icone_config")
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 14)
	row.custom_minimum_size = Vector2(WIDTH, 0)
	row.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	var about := _menu_button(row, "Sobre o jogo", app.open_about, 26, 80)
	about.custom_minimum_size.x = 0
	about.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	about.size_flags_stretch_ratio = 1.4
	quit_btn = _menu_button(row, "Sair", app.quit_game, 26, 80)
	quit_btn.custom_minimum_size.x = 0
	quit_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	quit_btn.theme_type_variation = Kit.DANGER
	Kit.icon(quit_btn, "icone_fechar")
	quit_btn.visible = app.can_quit()
	col.add_child(row)


func _menu_button(parent: Control, text: String, cb: Callable, font: int, height: int) -> Button:
	var b := Kit.button(text, cb, font)
	b.name = text
	b.custom_minimum_size = Vector2(WIDTH, height)
	b.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	b.add_theme_constant_override("icon_max_width", 52 if height > 80 else 38)
	parent.add_child(b)
	return b


func _build_sound() -> void:
	sound_btn = Kit.button("", _toggle_sound, 22, 88)
	sound_btn.custom_minimum_size = Vector2(88, 88)
	sound_btn.theme_type_variation = "RoundButton"
	sound_btn.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sound_btn.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	sound_btn.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	sound_btn.offset_left = -Kit.MARGIN
	sound_btn.offset_right = -Kit.MARGIN
	sound_btn.offset_top = Kit.MARGIN
	add_child(sound_btn)
	_mute_mark = TextureRect.new()
	_mute_mark.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_mute_mark.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_mute_mark.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_mute_mark.position = Vector2(48, 48)
	_mute_mark.size = Vector2(40, 40)
	sound_btn.add_child(_mute_mark)


func _build_energy_line(col: VBoxContainer) -> void:
	_energy_plate = Kit.panel("Plate")
	_energy_plate.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_energy_label = Kit.label("", 22, Kit.SOFT, false)
	_energy_plate.add_child(_energy_label)
	col.add_child(_energy_plate)


func _build_energy_panel() -> void:
	energy_panel = EnergyPanel.new()
	add_child(energy_panel)
	energy_panel.setup(app)
	energy_panel.gained.connect(_on_energy_gained)


func _build_energy_timer() -> void:
	var timer := Timer.new()
	timer.wait_time = ENERGY_TICK
	timer.autostart = true
	timer.timeout.connect(update_energy)
	add_child(timer)


## PROGRESSAO §19.7: a linha some enquanto o Infinito está trancado.
func update_energy() -> void:
	var profile: Profile = app.profile
	_energy_plate.visible = Infinite.lock_message(profile, profile.inf_current, app.chapter_last_ids()) == ""
	_energy_label.text = EnergyPanel.energy_text(profile, app.now())
	if energy_panel.visible:
		energy_panel.update_count()


func _on_energy_gained() -> void:
	set_msg(MSG_ENERGY_GAINED)
	update_energy()


func _toggle_sound() -> void:
	app.settings.mudo = not app.settings.mudo
	app.apply_audio()
	app.save_settings()
	refresh()


func refresh() -> void:
	var art := Kit.art_on()
	coins_label.text = str(app.profile.coins) if art else "Moedas: %d" % app.profile.coins
	var mode := "Teste (tudo aberto, nada é salvo)" if app.testing() else "Progressão"
	mode_label.text = "Modo: " + mode + (" · debug" if app.settings.debug else "")
	var muted: bool = app.settings.mudo
	sound_btn.text = "" if art else ("Som: mudo" if muted else "Som: ligado")
	Kit.icon(sound_btn, "icone_som")
	# Com arte, o mudo é um X sobre o alto-falante.
	_mute_mark.texture = Kit.texture("icone_fechar") if muted else null
	_mute_mark.visible = art and muted
	update_energy()


func set_msg(t: String) -> void:
	msg_label.text = t
