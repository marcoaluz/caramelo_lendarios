extends Control
## Tela Início (P51, docs/CARTOES.md §9): recursos, Caramelo e logo, Continuar, faixa do Desafio,
## Modo Infinito, três cartas, novidades, rodapé e barra inferior. Só lê o perfil: nada aqui
## salva, gasta ou libera (o gasto de energia continua só em main.open_infinite, PROGRESSAO §19.7).

const Looks = preload("res://scripts/live/looks.gd")
const Kit = preload("res://scripts/ui/ui_kit.gd")
const Econ = preload("res://scripts/progress/economy.gd")
const Daily = preload("res://scripts/daily/daily.gd")
const EnergyPanel = preload("res://scripts/ui/energy_panel.gd")
const HomeData = preload("res://scripts/ui/home_data.gd")
const CardTile = preload("res://scripts/ui/card_tile.gd")
const Cosmetics = preload("res://scripts/live/cosmetics.gd")
const MissionsScreen = preload("res://scripts/ui/missions_screen.gd")

const ENERGY_TICK := 30.0  # PROGRESSAO §19.7: a linha de energia se atualiza sozinha
const MSG_ENERGY_GAINED := "Você ganhou 1 energia. Toque em Modo Infinito para jogar."
const REACT_FALLBACK := 0.6  # CARTOES 9.6: duração do pulinho sem a animação "comemora"
const REACT_SCALE := 0.12
const MINI_TILE := Vector2(140, 198)
const MINI_RECT := Rect2(7, 2, 126, 168)
const HERO_RATIO := 2.0  # com razão 1 o destaque nunca passa de 200 px quando todos os opcionais aparecem
const CARAMELO_SIDE := 200.0
const PLAIN_SIDE := 160.0
const STATE_LIFT := 30.0  # o título do botão sobe para dar lugar à linha de estado
const BOX_STATES := ["normal", "hover", "pressed", "hover_pressed", "disabled"]
const INK := Color(0.20, 0.11, 0.04)  # texto sobre o botão dourado
const CREAM := Color(1.0, 0.97, 0.89)

var app: Control
var coins_label: Label
var hints_label: Label
var frags_label: Label
var mode_label: Label
var mode_plate: PanelContainer
var msg_label: Label
var hero_row: HBoxContainer
var caramelo_btn: Button
var caramelo_view: TextureRect
var caramelo_plain: Control
var caramelo_reacting := false
var caramelo_t := 0.0
var caramelo_react_t := 0.0
var continue_btn: Button
var continue_label: Label
var continue_target: Dictionary = {}
var daily_btn: Button
var daily_label: Label
var daily_state := ""
var infinite_btn: Button
var infinite_label: Label
var top_cards: HBoxContainer
var top_ids: Array = []
var top_tiles: Dictionary = {}  # gid -> Button
var news_strip: PanelContainer
var news_label: Label
var settings_btn: Button
var about_btn: Button
var quit_btn: Button
var bottom_bar: HBoxContainer
var play_btn: Button
var guardians_btn: Button
var shop_btn: Button
var pass_btn: Button
var live_row: HBoxContainer   # Missões e Convidados (jogo completo)
var missions_btn: Button
var guests_btn: Button
var sound_btn: Button
var energy_panel: EnergyPanel
var backdrop: TextureRect    # fundo da tela; o enfeite `fundo` troca a imagem
var _glow_back: Control      # luz atrás do Caramelo (visual especial)
var _glow_front: Control     # faíscas na frente dele
var _mute_mark: TextureRect
var _caramelo_art := -1  # -1 = ainda não montado, 0 = formas, 1 = arte
var _daily_date := ""
var _daily_error := ""
var _chips: Array = []  # [Label, ícone] de cada recurso, para a fonte seguir a arte


func setup(main: Control) -> void:
	app = main
	var col := Kit.frame(self, 10, 0.12)
	backdrop = get_child(1)  # a imagem de Kit.frame
	_build_resources(col)
	_build_mode(col)
	_build_hero(col)
	_spacer(col, "EspacoA")
	_build_actions(col)
	_build_live_row(col)
	_build_message(col)
	_build_cards(col)
	_build_news(col)
	_spacer(col, "EspacoB")
	_build_footer(col)
	_build_bar(col)
	_build_sound()  # último botão visível na árvore
	_build_energy_panel()
	_build_energy_timer()


func _spacer(col: VBoxContainer, node_name: String) -> void:
	var s := Control.new()
	s.name = node_name
	s.size_flags_vertical = Control.SIZE_EXPAND_FILL
	s.size_flags_stretch_ratio = 1.0
	col.add_child(s)


# ------------------------------------------------------------------ construção

func _build_resources(col: VBoxContainer) -> void:
	var row := HBoxContainer.new()
	row.name = "Recursos"
	row.add_theme_constant_override("separation", 10)
	row.custom_minimum_size = Vector2(0, 88)
	coins_label = _chip(row, "Moedas", "icone_moeda")
	hints_label = _chip(row, "Dicas", "icone_dica")
	frags_label = _chip(row, "Fragmentos", "icone_fragmento")
	col.add_child(row)


func _chip(row: HBoxContainer, chip_name: String, icon_id: String) -> Label:
	var chip := Kit.panel("Chip")
	chip.name = chip_name
	chip.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var inner := HBoxContainer.new()
	inner.alignment = BoxContainer.ALIGNMENT_CENTER
	inner.add_theme_constant_override("separation", 8)
	inner.add_child(Kit.image(icon_id, Vector2(36, 36)))
	var label := Kit.label("", 24, Kit.GOLD, false)
	inner.add_child(label)
	chip.add_child(inner)
	row.add_child(chip)
	return label


func _build_mode(col: VBoxContainer) -> void:
	mode_plate = Kit.panel("Plate")
	mode_plate.name = "Modo"
	mode_plate.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	mode_label = Kit.label("", 22, Kit.SOFT, false)
	mode_plate.add_child(mode_label)
	mode_plate.visible = false
	col.add_child(mode_plate)


func _build_hero(col: VBoxContainer) -> void:
	hero_row = HBoxContainer.new()
	hero_row.name = "Destaque"
	hero_row.add_theme_constant_override("separation", 10)
	hero_row.size_flags_vertical = Control.SIZE_EXPAND_FILL
	hero_row.size_flags_stretch_ratio = HERO_RATIO
	caramelo_btn = Kit.button("", poke_caramelo, 0, int(CARAMELO_SIDE))
	caramelo_btn.name = "Caramelo"
	caramelo_btn.flat = true
	caramelo_btn.focus_mode = Control.FOCUS_NONE
	caramelo_btn.custom_minimum_size = Vector2(CARAMELO_SIDE, CARAMELO_SIDE)
	caramelo_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	caramelo_btn.size_flags_vertical = Control.SIZE_EXPAND_FILL
	hero_row.add_child(caramelo_btn)
	var logo := Kit.image("logo_titulo_v3", Vector2(300, 150))
	logo.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	logo.size_flags_vertical = Control.SIZE_EXPAND_FILL
	hero_row.add_child(logo)
	var title := Kit.label("Caramelo\ne os Lendários", 48, Kit.GOLD, false)
	title.set_meta("plain_only", true)
	Kit.text_style(title, "title")
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	title.visible = not Kit.art_on()
	hero_row.add_child(title)
	col.add_child(hero_row)


func _build_actions(col: VBoxContainer) -> void:
	var parts := _state_button(col, "Continuar", app.continue_game, 40, 124, 26, "icone_velocidade")
	continue_btn = parts[0]
	continue_label = parts[1]
	continue_btn.theme_type_variation = Kit.PRIMARY
	continue_btn.add_theme_constant_override("icon_max_width", 52)
	parts = _state_button(col, "Desafio do Dia", app.open_daily, 28, 92, 20, "icone_calendario")
	daily_btn = parts[0]
	daily_label = parts[1]
	parts = _state_button(col, "Modo Infinito", app.open_infinite, 28, 92, 20, "icone_tentar_de_novo")
	infinite_btn = parts[0]
	infinite_label = parts[1]


## Missões e Convidados: só no jogo completo, ao lado um do outro.
func _build_live_row(col: VBoxContainer) -> void:
	live_row = HBoxContainer.new()
	live_row.name = "Extras"
	live_row.add_theme_constant_override("separation", 10)
	missions_btn = _footer_button(live_row, "Missões", app.open_missions, "icone_calendario")
	guests_btn = _footer_button(live_row, "Convidados", app.open_guests, "icone_fragmento")
	live_row.visible = false
	col.add_child(live_row)


## Botão com título e, embaixo, uma linha de estado que não pega o toque (CARTOES 9.2).
func _state_button(col: VBoxContainer, text: String, cb: Callable, font: int, height: int,
		line_font: int, icon_id: String) -> Array:
	var b := Kit.button(text, cb, font, 0)
	b.name = text
	b.custom_minimum_size = Vector2(0, height)
	b.add_theme_constant_override("icon_max_width", 38)
	Kit.icon(b, icon_id)
	var line := Kit.label("", line_font, "CardNote", false)
	line.name = "Estado"
	line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	line.anchor_left = 0.0
	line.anchor_right = 1.0
	line.anchor_top = 1.0
	line.anchor_bottom = 1.0
	line.offset_left = 0.0
	line.offset_right = 0.0
	line.offset_top = -42.0
	line.offset_bottom = -14.0
	b.add_child(line)
	col.add_child(b)
	return [b, line]


func _build_message(col: VBoxContainer) -> void:
	msg_label = Kit.label("", 22, "MsgLabel")
	msg_label.name = "MsgLabel"
	msg_label.custom_minimum_size = Vector2(640, 0)
	msg_label.visible = false
	col.add_child(msg_label)


func _build_cards(col: VBoxContainer) -> void:
	top_cards = HBoxContainer.new()
	top_cards.name = "Cartas"
	top_cards.alignment = BoxContainer.ALIGNMENT_CENTER
	top_cards.add_theme_constant_override("separation", 24)
	top_cards.custom_minimum_size = Vector2(0, MINI_TILE.y)
	col.add_child(top_cards)


func _build_news(col: VBoxContainer) -> void:
	news_strip = Kit.panel("Plate")
	news_strip.name = "Novidades"
	news_label = Kit.label("", 22, "CardText")
	news_label.custom_minimum_size = Vector2(620, 0)
	news_label.add_theme_color_override("font_color", CardTile.TEXT_LIGHT)
	news_strip.add_child(news_label)
	news_strip.visible = false
	col.add_child(news_strip)


func _build_footer(col: VBoxContainer) -> void:
	var row := HBoxContainer.new()
	row.name = "Rodapé"
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 14)
	settings_btn = _footer_button(row, "Configurações", app.open_settings, "icone_config")
	about_btn = _footer_button(row, "Sobre o jogo", app.open_about, "")
	quit_btn = _footer_button(row, "Sair", app.quit_game, "icone_fechar")
	quit_btn.theme_type_variation = Kit.DANGER
	quit_btn.visible = app.can_quit()
	col.add_child(row)


func _footer_button(row: HBoxContainer, text: String, cb: Callable, icon_id: String) -> Button:
	var b := Kit.button(text, cb, 24, 0)
	b.name = text
	b.custom_minimum_size = Vector2(0, 72)
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.add_theme_constant_override("icon_max_width", 32)
	Kit.icon(b, icon_id)
	row.add_child(b)
	return b


func _build_bar(col: VBoxContainer) -> void:
	bottom_bar = HBoxContainer.new()
	bottom_bar.name = "BarraInferior"
	bottom_bar.add_theme_constant_override("separation", 10)
	play_btn = _bar_button("Jogar", app.open_chapters, "icone_velocidade")
	guardians_btn = _bar_button("Guardiões", app.open_guardians, "icone_fragmento")
	shop_btn = _bar_button("Loja", app.open_shop, "icone_moeda")
	pass_btn = _bar_button("Passe", app.open_pass, "ui_estrela_cheia")
	col.add_child(bottom_bar)


func _bar_button(text: String, cb: Callable, icon_id: String) -> Button:
	var b := Kit.button(text, cb, 22, 0)
	b.name = text
	b.custom_minimum_size = Vector2(0, 96)
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.vertical_icon_alignment = VERTICAL_ALIGNMENT_TOP
	b.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	b.expand_icon = true  # sem isto o ícone de 128 px empurra a altura mínima para 132
	b.add_theme_constant_override("icon_max_width", 40)
	Kit.icon(b, icon_id)
	bottom_bar.add_child(b)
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
	sound_btn.offset_bottom = Kit.MARGIN + 88
	add_child(sound_btn)
	Kit.keep_safe(sound_btn)
	_mute_mark = TextureRect.new()
	_mute_mark.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_mute_mark.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_mute_mark.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_mute_mark.position = Vector2(48, 48)
	_mute_mark.size = Vector2(40, 40)
	sound_btn.add_child(_mute_mark)


func _build_energy_panel() -> void:
	energy_panel = EnergyPanel.new()
	add_child(energy_panel)
	energy_panel.setup(app)
	energy_panel.gained.connect(_on_energy_gained)


func _build_energy_timer() -> void:
	var timer := Timer.new()
	timer.wait_time = ENERGY_TICK
	timer.autostart = true
	timer.timeout.connect(_tick)
	add_child(timer)


# ------------------------------------------------------------------ atualização

func refresh() -> void:
	var art := Kit.art_on()
	var profile: Profile = app.profile
	_refresh_resources(art, profile)
	var mode := HomeData.mode_text(app.testing(), app.settings.debug)
	mode_label.text = mode
	mode_plate.visible = mode != ""
	_ensure_caramelo(art)
	_refresh_continue()
	_lift_titles(art)
	update_daily()
	update_energy()
	_refresh_cards()
	_refresh_news()
	shop_btn.visible = HomeData.shop_enabled()
	pass_btn.visible = shop_btn.visible
	_refresh_live(art, profile)
	var muted: bool = app.settings.mudo
	sound_btn.text = "" if art else ("Som: mudo" if muted else "Som: ligado")
	Kit.icon(sound_btn, "icone_som")
	# Com arte, o mudo é um X sobre o alto-falante.
	_mute_mark.texture = Kit.texture("icone_fechar") if muted else null
	_mute_mark.visible = art and muted


func _refresh_live(art: bool, profile: Profile) -> void:
	var on := shop_btn.visible
	live_row.visible = on
	var waiting: int = MissionsScreen.waiting(profile, app.today()) if on else 0
	missions_btn.text = "Missões (%d)" % waiting if waiting > 0 else "Missões"
	missions_btn.theme_type_variation = Kit.PRIMARY if waiting > 0 else &""
	var look := profile.live.using("fundo") if on else ""
	var path := str(Cosmetics.item(look).get("image", ""))
	backdrop.modulate = Cosmetics.color(look)
	if art:
		backdrop.texture = load(path) if path != "" and ResourceLoader.exists(path) else Kit.texture("fundo_menu")


func _refresh_resources(art: bool, profile: Profile) -> void:
	var frags := HomeData.fragment_total(profile.guardians, Econ.visible_guardians())
	var values := {coins_label: [profile.coins, "Moedas"], hints_label: [profile.hints, "Dicas"],
		frags_label: [frags, "Fragmentos"]}
	for label: Label in values:
		var pair: Array = values[label]
		label.text = str(pair[0]) if art else "%s: %d" % [pair[1], int(pair[0])]
		label.add_theme_font_size_override("font_size", 24 if art else 22)


func _refresh_continue() -> void:
	continue_target = app.trail_target()
	var missing := 0
	if str(continue_target["kind"]) == "gate":
		var key: Dictionary = app.chapter_key(int(continue_target["gate_book"]))
		missing = int(key["need"]) - int(key["have"])
	var names: Array = LevelLoader.game_chapters().map(func(c: Dictionary) -> String: return str(c["name"]))
	var lines := HomeData.continue_lines(continue_target, names, missing)
	continue_btn.text = str(lines[0])
	continue_label.text = str(lines[1])
	continue_label.visible = continue_label.text != ""


## Os três botões com linha de estado: o título sobe (margem de baixo + 30) e a linha cabe
## embaixo. Refeito a cada `refresh`, porque ligar a arte troca as caixas do tema.
func _lift_titles(art: bool) -> void:
	for pair: Array in [[continue_btn, continue_label, true], [daily_btn, daily_label, false],
			[infinite_btn, infinite_label, false]]:
		var b: Button = pair[0]
		for state in BOX_STATES:
			b.remove_theme_stylebox_override(state)
			var box: StyleBox = b.get_theme_stylebox(state).duplicate()
			box.content_margin_bottom = box.get_margin(SIDE_BOTTOM) + STATE_LIFT
			b.add_theme_stylebox_override(state, box)
		_paint_state(pair[1], bool(pair[2]), art)


## Cor da linha de estado legível sobre o botão: escura no dourado, clara nos outros.
func _paint_state(label: Label, on_gold: bool, art: bool) -> void:
	if on_gold and art:
		label.add_theme_color_override("font_color", INK)
		label.add_theme_constant_override("outline_size", 0)
		return
	label.add_theme_color_override("font_color", CREAM)
	label.add_theme_color_override("font_outline_color", INK)
	label.add_theme_constant_override("outline_size", 4 if art else 0)


## CARTOES 9.4: a faixa do Desafio; a data só vai ao calendário quando muda.
func update_daily() -> void:
	var date: String = app.today()
	if date != _daily_date:
		_daily_date = date
		_daily_error = str(Daily.level_for(date).get("error", ""))
	var saved: Dictionary = app.profile.daily.get(date, {})
	var strip := HomeData.daily_strip(date, _daily_error, saved, app.seconds_of_day())
	daily_label.text = str(strip["line"])
	daily_state = str(strip["state"])
	daily_btn.disabled = daily_state == "fora"


## CARTOES 9.5: a linha do Infinito é a energia, ou o motivo de ele estar trancado.
func update_energy() -> void:
	var profile: Profile = app.profile
	var lock := Infinite.lock_message(profile, profile.inf_current, app.chapter_last_ids())
	if lock != "":
		infinite_label.text = lock
	elif app.energy_on():
		infinite_label.text = EnergyPanel.energy_text(profile, app.now())
	else:  # PROGRESSAO §19.14: sem energia, a linha diz onde o jogador está
		infinite_label.text = "Fase %d de %d" % [profile.inf_current, Infinite.total()]
	if energy_panel.visible:
		energy_panel.update_count()


func _tick() -> void:
	update_energy()
	update_daily()


func _refresh_cards() -> void:
	for c in top_cards.get_children():
		top_cards.remove_child(c)
		c.queue_free()
	top_tiles.clear()
	var profile: Profile = app.profile
	top_ids = HomeData.top_cards(profile.guardians, Econ.visible_guardians())
	for gid: String in top_ids:
		var tile := CardTile.make(profile, gid, MINI_TILE, MINI_RECT, 18, app.open_gallery.bind(gid))
		top_tiles[gid] = tile
		top_cards.add_child(tile)


## CARTOES 9.9: só a primeira novidade ativa; arquivo ausente ou ruim = faixa escondida.
func _refresh_news() -> void:
	var raw := ""
	if FileAccess.file_exists(app.news_path):
		raw = FileAccess.get_file_as_string(app.news_path)
	var items := HomeData.news_items(raw, app.today())
	news_label.text = str(items[0]) if not items.is_empty() else ""
	news_strip.visible = not items.is_empty()


func set_msg(t: String) -> void:
	msg_label.text = t
	msg_label.visible = t != ""


func _on_energy_gained() -> void:
	set_msg(MSG_ENERGY_GAINED)
	update_energy()


func _toggle_sound() -> void:
	app.settings.mudo = not app.settings.mudo
	app.apply_audio()
	app.save_settings()
	refresh()


# ------------------------------------------------------------------ Caramelo (CARTOES 9.6)

func _process(delta: float) -> void:
	if is_visible_in_tree():
		advance_caramelo(delta)


## Relógio sem Tween: o quadro parado em laço e, tocado, a animação ou o pulinho.
func advance_caramelo(dt: float) -> void:
	caramelo_t += dt
	if caramelo_reacting:
		caramelo_react_t += dt
		if caramelo_react_t >= _react_duration():
			caramelo_reacting = false
	_draw_caramelo()


## Tocar reagindo não faz nada (sem voz repetida); não navega nem mexe no perfil.
func poke_caramelo() -> void:
	if caramelo_reacting:
		return
	caramelo_reacting = true
	caramelo_react_t = 0.0
	var sfx: Node = get_node_or_null("/root/Sfx")
	if sfx != null and not app.settings.mudo:  # o Sfx também filtra, mas o ajuste vale já
		sfx.call("play_voice", "caramelo")
	_draw_caramelo()


func _react_duration() -> float:
	var cat: RefCounted = Kit.catalog()
	if cat != null:
		var d: float = cat.call("anim_duration", "caramelo", "comemora")
		if d > 0.0:
			return d
	return REACT_FALLBACK


func _has_comemora() -> bool:
	var cat: RefCounted = Kit.catalog()
	return cat != null and float(cat.call("anim_duration", "caramelo", "comemora")) > 0.0


## Monta o nó do Caramelo que combina com a arte (troca na hora ao ligar ou desligar a arte).
func _ensure_caramelo(art: bool) -> void:
	var want := 1 if art and bool(Kit.catalog().call("has_art", "caramelo")) else 0
	if want == _caramelo_art:
		_draw_caramelo()
		return
	_caramelo_art = want
	for c in caramelo_btn.get_children():
		caramelo_btn.remove_child(c)
		c.queue_free()
	caramelo_view = null
	caramelo_plain = null
	_glow_back = null
	_glow_front = null
	if want == 1:
		caramelo_view = TextureRect.new()
		caramelo_view.name = "CarameloArte"
		caramelo_view.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		caramelo_view.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		caramelo_view.texture = AtlasTexture.new()
		caramelo_view.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		caramelo_btn.add_child(caramelo_view)
		_glow_back = _glow_node(func(c: Control):
			Looks.draw_glow(c, Looks.coat, c.size * Vector2(0.5, 0.55), c.size.y * 0.55, caramelo_t))
		_glow_back.show_behind_parent = true
		_glow_front = _glow_node(func(c: Control):
			Looks.draw_sparks(c, Looks.coat, c.size * Vector2(0.5, 0.55), c.size.y * 0.5, caramelo_t))
		_glow_front.z_index = 1
	else:
		caramelo_plain = CardTile.plain_portrait("caramelo", PLAIN_SIDE)
		caramelo_plain.name = "CarameloForma"
		caramelo_plain.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
		caramelo_plain.offset_left = -PLAIN_SIDE / 2.0
		caramelo_plain.offset_right = PLAIN_SIDE / 2.0
		caramelo_plain.offset_top = -PLAIN_SIDE / 2.0
		caramelo_plain.offset_bottom = PLAIN_SIDE / 2.0
		caramelo_plain.pivot_offset = Vector2(PLAIN_SIDE, PLAIN_SIDE) / 2.0
		caramelo_btn.add_child(caramelo_plain)
	CardTile.ignore_mouse(caramelo_btn)
	_draw_caramelo()


func _draw_caramelo() -> void:
	var pop := 1.0
	var pose_on := caramelo_reacting and caramelo_view != null and _has_comemora()
	if caramelo_reacting and not pose_on:
		var d := _react_duration()
		pop = 1.0 + REACT_SCALE * sin(PI * minf(caramelo_react_t, d) / d)
	if caramelo_view != null:
		_draw_atlas(pose_on)
		caramelo_view.pivot_offset = caramelo_view.size / 2.0
		caramelo_view.scale = Vector2.ONE * pop
	elif caramelo_plain != null:
		caramelo_plain.scale = Vector2.ONE * pop


func _draw_atlas(pose_on: bool) -> void:
	var cat: RefCounted = Kit.catalog()
	var atlas := caramelo_view.texture as AtlasTexture
	var path: String
	var region: Rect2
	if pose_on:
		var pose: Dictionary = cat.call("pose", "caramelo", "comemora", caramelo_react_t, caramelo_t)
		path = str(pose["texture"])
		region = pose["region"]
	else:
		path = str(cat.call("texture_path", "caramelo"))
		region = cat.call("frame_region", "caramelo", caramelo_t)
	if atlas.atlas == null or atlas.atlas.resource_path != path:
		atlas.atlas = load(path)
	if atlas.region != region:
		atlas.region = region
	Looks.dress(caramelo_view, Looks.coat, Looks.scarf)
	var shining := Cosmetics.glow(Looks.coat).a > 0.0
	for c: Control in [_glow_back, _glow_front]:
		c.visible = shining
		if shining:
			c.queue_redraw()


func _glow_node(draw_it: Callable) -> Control:
	var c := Control.new()
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	c.draw.connect(draw_it.bind(c))
	caramelo_view.add_child(c)
	return c
