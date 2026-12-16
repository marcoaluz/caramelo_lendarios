extends Control
## Tela "Guardiões" (docs/PROGRESSAO.md §12, §15.6, §22.7; docs/CARTOES.md §8): grade de
## miniaturas e, por cima, a página da carta grande com Evoluir, Subir estrela ou Comprar.
## Só lê e altera o Profile recebido; quem salva é o callback `save`.

signal closed

const Econ = preload("res://scripts/progress/economy.gd")
const Guardians = preload("res://scripts/data/guardians.gd")
const Cards = preload("res://scripts/ui/cards.gd")
const Kit = preload("res://scripts/ui/ui_kit.gd")
const Data = preload("res://scripts/ui/guardian_card_data.gd")
const Styles = preload("res://scripts/ui/guardian_card_styles.gd")
const Ceremony = preload("res://scripts/ui/card_ceremony.gd")
const CardScene = preload("res://scenes/ui/guardian_card.tscn")

const SILHOUETTE := Color(0.07, 0.05, 0.04)  # retrato de guardião bloqueado
const GRID_COLUMNS := 3
const TILE_SIZE := Vector2(220, 318)  # CARTOES 8.2
const MINI_RECT := Rect2(10, 2, 200, 270)
const ULTIMATE_SPARK := Color(0.82, 0.55, 1.0)
const TEXT_LIGHT := Color(1.0, 0.94, 0.78)  # texto sobre o fundo escuro da floresta
const TEXT_SOFT := Color(0.86, 0.80, 0.66)
const FLASH_COLOR := Color(1.0, 0.97, 0.85)

var profile: Profile
var save: Callable
var view_only := false  # PROGRESSAO §12: no modo Teste a tela é só de consulta
var provider: PurchaseProvider  # PROGRESSAO §15.5: recebido a cada abertura

var coins_label: Label
var test_label: Label
var msg_label: Label
var grid: GridContainer
var tiles: Dictionary = {}  # gid -> Button

var card_view: Control
var card_gid := ""
var big_card: Control
var card_title: Label
var card_coins_label: Label
var card_text: Label
var card_info: VBoxContainer
var card_actions: HBoxContainer
var card_status: Label
var card_msg: Label

var ceremony_fx: Control
var ceremony_running := false
var ceremony_t := 0.0
var ceremony_from := 0
var ceremony_to := 0

var _scroll: ScrollContainer
var _card_col: VBoxContainer
var _stats_label: Label
var _tier_label: Label
var _lent_label: Label
var _big_lock: TextureRect
var _after: Dictionary = {}
var _swapped := false
var _flash: ColorRect
var _burst: CPUParticles2D
var _burst_done := false


func setup(p: Profile, save_cb: Callable, shop: PurchaseProvider, only_view := false) -> void:
	profile = p
	provider = shop
	save = save_cb
	view_only = only_view
	if grid == null:
		_build()
	close_card()
	msg_label.text = ""
	card_msg.text = ""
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
	_scroll = scroll
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	col.add_child(scroll)
	grid = GridContainer.new()
	grid.columns = GRID_COLUMNS
	grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	grid.add_theme_constant_override("h_separation", 12)
	grid.add_theme_constant_override("v_separation", 12)
	scroll.add_child(grid)
	_build_card_view()
	visibility_changed.connect(_on_visibility_changed)


# ------------------------------------------------------------------ grade

func grid_ids() -> Array:
	return Econ.visible_guardians()


## CARTOES 8.2: "aberto", "bloqueado" ou "pago" (emprestado); "" fora da grade.
func tile_state(gid: String) -> String:
	if not tiles.has(gid):
		return ""
	return _state_of(gid)


func refresh() -> void:
	var text := str(profile.coins) if Kit.art_on() else "Moedas: %d" % profile.coins
	coins_label.text = text
	card_coins_label.text = text
	_clear(grid)
	tiles.clear()
	for gid: String in grid_ids():
		var tile := _tile(gid)
		tiles[gid] = tile
		grid.add_child(tile)
	if card_gid != "":
		if tiles.has(card_gid):
			_fill_card()
		else:
			close_card()


func _clear(node: Node) -> void:
	for c in node.get_children():
		node.remove_child(c)
		c.queue_free()


func _tile(gid: String) -> Button:
	var state := _state_of(gid)
	var tile := Kit.button("", open_card.bind(gid), 0, int(TILE_SIZE.x))
	tile.flat = true
	tile.custom_minimum_size = TILE_SIZE
	tile.focus_mode = Control.FOCUS_NONE
	var mini := _miniature(gid, state == "bloqueado")
	tile.add_child(mini)
	var name_label := Kit.label(Guardians.GUARDIANS[gid]["name"], 22, "CardTitle", false)
	name_label.name = "Nome"
	name_label.clip_text = true
	name_label.add_theme_color_override("font_color", TEXT_LIGHT)
	_place(name_label, Rect2(0, 272, TILE_SIZE.x, 28))
	tile.add_child(name_label)
	if state == "pago":
		var tag := Kit.label("Emprestado", 20, "CardNote", false)
		tag.name = "Etiqueta"
		tag.add_theme_color_override("font_color", TEXT_SOFT)
		_place(tag, Rect2(0, 294, TILE_SIZE.x, 24))
		tile.add_child(tag)
	if state == "bloqueado":
		var lock := Kit.image("ui_cadeado", Vector2(56, 56))
		lock.name = "Cadeado"
		var center := MINI_RECT.position + MINI_RECT.size * Vector2(0.5, 0.4)
		_place(lock, Rect2(center - Vector2(28, 28), Vector2(56, 56)))
		tile.add_child(lock)
	_ignore_mouse(tile)
	return tile


func _state_of(gid: String) -> String:
	if bool(profile.guardians[gid]["unlocked"]):
		return "aberto"
	return "pago" if Econ.is_paid(gid) else "bloqueado"


func _place(c: Control, rect: Rect2) -> void:
	c.anchor_left = 0.0
	c.anchor_top = 0.0
	c.anchor_right = 0.0
	c.anchor_bottom = 0.0
	c.offset_left = rect.position.x
	c.offset_top = rect.position.y
	c.offset_right = rect.end.x
	c.offset_bottom = rect.end.y


## Os filhos da miniatura não pegam o toque: ele é do botão.
func _ignore_mouse(node: Node) -> void:
	for c in node.get_children():
		if c is Control:
			(c as Control).mouse_filter = Control.MOUSE_FILTER_IGNORE
		_ignore_mouse(c)


func _miniature(gid: String, locked: bool) -> Control:
	var mini: Control
	if Kit.art_on():
		var card: Control = CardScene.instantiate()
		card.miniature = true
		card.set_card(Data.from_profile(profile, gid))
		card.custom_minimum_size = MINI_RECT.size
		if locked:
			_silhouette(card)
		mini = card
	else:
		mini = _plain_portrait(gid)
		if locked:
			mini.modulate = Color(0.45, 0.45, 0.45)
	mini.name = "Miniatura"
	_place(mini, MINI_RECT)
	return mini


func _silhouette(card: Control) -> void:
	var body: CanvasItem = card.call("layer", "Personagem")
	if body != null:
		body.modulate = SILHOUETTE


## Sem arte: quadrado na cor do guardião com a letra.
func _plain_portrait(gid: String) -> Control:
	var data: Dictionary = Guardians.GUARDIANS[gid]
	var holder := Control.new()
	var square := PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = data["color"]
	sb.set_corner_radius_all(14)
	square.add_theme_stylebox_override("panel", sb)
	square.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var letter := Kit.label(data["letter"], 72, "CardText", false)
	letter.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	letter.add_theme_color_override("font_color", Color(0.08, 0.1, 0.07))
	square.add_child(letter)
	holder.add_child(square)
	holder.custom_minimum_size = Vector2(MINI_RECT.size.x, MINI_RECT.size.x)
	return holder


# ------------------------------------------------------------------ carta grande

func _build_card_view() -> void:
	card_view = Control.new()
	card_view.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	card_view.visible = false
	add_child(card_view)
	_card_col = Kit.frame(card_view, 12)
	var box := Kit.coins_box(24)
	card_coins_label = box[1]
	card_title = Kit.header(_card_col, "", close_card, box[0])

	card_info = VBoxContainer.new()
	card_info.add_theme_constant_override("separation", 6)
	card_text = _wrapped("", 22, "CardText")
	card_text.add_theme_color_override("font_color", TEXT_LIGHT)
	card_info.add_child(card_text)
	_stats_label = _wrapped("", 22, "CardNote")
	_stats_label.add_theme_color_override("font_color", TEXT_SOFT)
	card_info.add_child(_stats_label)
	_tier_label = _wrapped("", 22, "CardNote")
	_tier_label.add_theme_color_override("font_color", TEXT_SOFT)
	card_info.add_child(_tier_label)
	_lent_label = _wrapped("", 22, "CardNote")
	_lent_label.add_theme_color_override("font_color", TEXT_SOFT)
	card_info.add_child(_lent_label)
	_card_col.add_child(card_info)

	card_actions = HBoxContainer.new()
	card_actions.alignment = BoxContainer.ALIGNMENT_CENTER
	card_actions.add_theme_constant_override("separation", 12)
	_card_col.add_child(card_actions)
	card_status = _wrapped("Bloqueado", 22, Kit.SOFT)
	card_status.visible = false
	_card_col.add_child(card_status)
	card_msg = _wrapped("", 24, "MsgLabel")
	card_msg.custom_minimum_size.y = 64
	_card_col.add_child(card_msg)

	ceremony_fx = Control.new()
	ceremony_fx.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	ceremony_fx.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ceremony_fx.gui_input.connect(_on_fx_input)
	card_view.add_child(ceremony_fx)


## Texto que quebra linha já nasce com a largura da página: sem isso a 1ª passada de layout
## mede o texto em 1 px de largura e a coluna incha.
func _wrapped(text: String, font: int, variation: String) -> Label:
	var label := Kit.label(text, font, variation)
	label.custom_minimum_size.x = 720 - 2 * Kit.MARGIN
	return label


func open_card(gid: String) -> void:
	if not grid_ids().has(gid):
		return
	if ceremony_running:
		_finish_ceremony(false)
	card_gid = gid
	card_msg.text = ""
	card_msg.theme_type_variation = "MsgLabel"
	_ensure_big_card()
	_fill_card()
	card_view.visible = true
	# As cartas desenham com z_index próprio e passariam por cima da página: a grade se esconde.
	_scroll.visible = false


func close_card() -> void:
	if grid == null:
		return
	if ceremony_running:
		_finish_ceremony(false)
	card_gid = ""
	card_view.visible = false
	_scroll.visible = true


## Voltar do Android / Esc: fecha a carta aberta. `false` = não havia carta (o main volta).
func handle_back() -> bool:
	if card_gid == "":
		return false
	close_card()
	return true


func _on_visibility_changed() -> void:
	if not visible:
		close_card()


func _ensure_big_card() -> void:
	if not Kit.art_on():
		if big_card != null:
			_card_col.remove_child(big_card)
			big_card.queue_free()
			big_card = null
			_big_lock = null
		return
	if big_card != null:
		return
	big_card = CardScene.instantiate()
	big_card.miniature = false
	big_card.mouse_filter = Control.MOUSE_FILTER_STOP
	big_card.size_flags_vertical = Control.SIZE_EXPAND_FILL
	big_card.size_flags_horizontal = Control.SIZE_FILL
	_card_col.add_child(big_card)
	_card_col.move_child(big_card, 1)
	_big_lock = Kit.image("ui_cadeado", Vector2(96, 96))
	_big_lock.visible = false
	big_card.add_child(_big_lock)
	big_card.resized.connect(_place_lock)


func _place_lock() -> void:
	if big_card == null or _big_lock == null:
		return
	_big_lock.size = Vector2(96, 96)
	_big_lock.position = big_card.size * Vector2(0.5, 0.4) - Vector2(48, 48)


## Preenche a página inteira com os dados de hoje do guardião `card_gid`.
func _fill_card() -> void:
	var gid := card_gid
	var gd: Dictionary = profile.guardians[gid]
	var unlocked: bool = gd["unlocked"]
	var lent := Econ.is_paid(gid) and not unlocked  # PROGRESSAO §15.3
	card_title.text = Guardians.GUARDIANS[gid]["name"]
	var skill := Cards.text_of(gid)
	card_text.text = skill
	card_text.visible = skill != ""
	_stats_label.text = _stats_text(gid)
	var stars := int(gd["stars"])
	_tier_label.text = "%d★ %s" % [stars, Econ.tier_name(stars)]
	_lent_label.text = _lent_text(gid) if lent else ""
	_lent_label.visible = lent
	_fill_actions(gid, unlocked, lent)
	if big_card != null:
		if not ceremony_running:  # na cerimônia a carta só troca na virada (8.4)
			big_card.set_card(Data.from_profile(profile, gid))
		var locked := not unlocked and not lent
		if locked:
			_silhouette(big_card)
		_big_lock.visible = locked and Kit.art_on()
		_place_lock()


func _fill_actions(gid: String, unlocked: bool, lent: bool) -> void:
	_clear(card_actions)
	card_status.visible = not unlocked and not lent
	if lent:
		card_actions.add_child(_buy_button(gid))
	elif unlocked:
		card_actions.add_child(_evolve_button(gid, int(profile.guardians[gid]["level"])))
		card_actions.add_child(_star_button(gid, int(profile.guardians[gid]["stars"])))
	for action: Button in card_actions.get_children():
		if not action.disabled:
			action.theme_type_variation = Kit.PRIMARY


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


func _action(text: String, disabled: bool) -> Button:
	var btn := Button.new()
	btn.custom_minimum_size = Vector2(300, 80)  # alvo de toque ≥ 72 px (P19)
	btn.add_theme_font_size_override("font_size", 24)
	btn.text = text
	btn.disabled = disabled
	return btn


func _evolve_button(gid: String, level: int) -> Button:
	var btn: Button
	if level >= Econ.MAX_LEVEL:
		btn = _action("Máximo", true)
	else:
		btn = _action("Evoluir (%d)" % Econ.level_cost(level), view_only)
	btn.pressed.connect(func(): evolve(gid))
	return btn


## PROGRESSAO §22.7: ativo mesmo sem saldo (o toque explica quanto falta).
func _star_button(gid: String, stars: int) -> Button:
	var cost := Econ.star_cost(stars)
	var btn: Button
	if cost < 0:
		btn = _action("Ultimate", true)
	else:
		btn = _action("Subir estrela (%d)" % cost, view_only)
	btn.pressed.connect(func(): raise_star(gid))
	return btn


func _buy_button(gid: String) -> Button:
	if not provider.is_available():
		return _action("Emprestado", true)
	var btn := _action("Comprar", view_only)
	btn.pressed.connect(func(): buy(gid))
	return btn


# ------------------------------------------------------------------ ações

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
## CARTOES 8.4: se a categoria mudou e a carta grande dele está aberta, começa a cerimônia.
func raise_star(gid: String) -> void:
	if view_only:
		return
	var stars_before := int(profile.guardians[gid]["stars"])
	var err := profile.raise_star(gid)
	if err != "":
		_set_msg(err, true)
		return
	var stars := int(profile.guardians[gid]["stars"])
	_set_msg("%s agora é %s (%d★)!" % [Guardians.GUARDIANS[gid]["name"], Econ.tier_name(stars), stars])
	save.call()
	if card_gid == gid and big_card != null and Ceremony.should_play(stars_before, stars):
		_start_ceremony(Data.from_profile(profile, gid))
	refresh()


func _set_msg(t: String, warn := false) -> void:
	var variation: String = Kit.WARN if warn else "MsgLabel"
	for label in [msg_label, card_msg]:
		label.text = t
		label.theme_type_variation = variation


# ------------------------------------------------------------------ cerimônia (8.4)

func _start_ceremony(after: Dictionary) -> void:
	if ceremony_running:
		skip_ceremony()
	_after = after
	_swapped = false
	_burst_done = false
	ceremony_t = 0.0
	ceremony_from = big_card.category()
	ceremony_to = clampi(int(after["stars"]) - 1, 0, Styles.NAMES.size() - 1)
	ceremony_running = true
	ceremony_fx.mouse_filter = Control.MOUSE_FILTER_STOP
	_hold_still()
	_flash = ColorRect.new()
	_flash.color = Color(FLASH_COLOR, 0.0)
	_flash.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ceremony_fx.add_child(_flash)
	_apply_ceremony()


func _process(delta: float) -> void:
	if ceremony_running:
		advance_ceremony(delta)


## Relógio da cerimônia: sem Tween, a linha do tempo é a de CardCeremony.
func advance_ceremony(dt: float) -> void:
	if not ceremony_running:
		return
	ceremony_t += dt
	if ceremony_t >= Ceremony.total():
		skip_ceremony()
		return
	_apply_ceremony()


func skip_ceremony() -> void:
	_finish_ceremony(true)


func _apply_ceremony() -> void:
	var t := ceremony_t
	big_card.pivot_offset = big_card.size * 0.5
	big_card.scale.x = maxf(Ceremony.flip_scale(t), 0.01)
	if Ceremony.swapped(t) and not _swapped:
		_swap_card(true)
	var rect := _card_rect()
	_flash.position = rect.position
	_flash.size = rect.size
	_flash.color.a = Ceremony.flash_alpha(t)
	if Ceremony.burst_on(t):
		if _burst == null and not _burst_done:
			_spawn_burst(rect)
	elif _burst != null:
		_remove_burst()


func _swap_card(play_sound: bool) -> void:
	_swapped = true
	big_card.set_card(_after)
	_hold_still()
	if play_sound:
		var sfx: Node = get_node_or_null("/root/Sfx")
		if sfx != null:
			sfx.call("play", "estrela")


func _hold_still() -> void:
	big_card.follow_pointer = false
	big_card.tilt = Vector2.ZERO


func _card_rect() -> Rect2:
	var origin := big_card.global_position - ceremony_fx.global_position
	return Rect2(origin, big_card.size)


func _spawn_burst(rect: Rect2) -> void:
	_burst_done = true
	var spark := CPUParticles2D.new()
	spark.one_shot = true
	spark.explosiveness = 1.0
	spark.amount = Ceremony.BURST_AMOUNT
	spark.lifetime = Ceremony.BURST_LIFE
	spark.texture = Kit.texture("icone_fragmento")
	spark.position = rect.get_center()
	spark.direction = Vector2(0, -1)
	spark.spread = 180.0
	spark.initial_velocity_min = 200.0
	spark.initial_velocity_max = 420.0
	spark.gravity = Vector2(0, 500)
	spark.scale_amount_min = 0.5
	spark.scale_amount_max = 1.0
	var color: Color = Styles.TABLE[ceremony_to]["metal"]
	if ceremony_to == Styles.Category.ULTIMATE:
		color = ULTIMATE_SPARK
	var fade := Gradient.new()
	fade.set_color(0, color)
	fade.set_color(1, Color(color, 0.0))
	spark.color_ramp = fade
	ceremony_fx.add_child(spark)
	spark.emitting = true
	_burst = spark


func _remove_burst() -> void:
	if _burst != null:
		ceremony_fx.remove_child(_burst)
		_burst.queue_free()
		_burst = null


## Estado final. `play_missing`: toca o som da virada se ele ainda não tocou.
func _finish_ceremony(play_missing: bool) -> void:
	if not ceremony_running:
		return
	ceremony_running = false
	ceremony_fx.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_remove_burst()
	if _flash != null:
		ceremony_fx.remove_child(_flash)
		_flash.queue_free()
		_flash = null
	if big_card != null:
		if not _swapped:
			_swap_card(play_missing)
		big_card.scale.x = 1.0
		big_card.follow_pointer = true


## Qualquer toque no `ceremony_fx` pula a cerimônia e não chega aos botões.
func _on_fx_input(event: InputEvent) -> void:
	if not ceremony_running:
		return
	var tap := event is InputEventScreenTouch and (event as InputEventScreenTouch).pressed
	var click := event is InputEventMouseButton and (event as InputEventMouseButton).pressed
	if tap or click:
		ceremony_fx.accept_event()
		skip_ceremony()
