extends Control
## Tela Jogo (P19): tabuleiro, mão, Poder/Evolução, dica, resolução animada e o painel de
## Resultado (campanha, Desafio do Dia e Modo Infinito). Só lê eventos de Rules e desenha.

const Rules = preload("res://scripts/rules.gd")
const BoardScript = preload("res://scripts/board.gd")
const Econ = preload("res://scripts/progress/economy.gd")
const Daily = preload("res://scripts/daily/daily.gd")
const DailyCalendar = preload("res://scripts/daily/calendar.gd")
const Guardians = preload("res://scripts/data/guardians.gd")
const Enemies = preload("res://scripts/data/enemies.gd")
const Kit = preload("res://scripts/ui/ui_kit.gd")
const EventFx = preload("res://scripts/ui/event_fx.gd")
const Actions = preload("res://scripts/rules/actions.gd")
const HintExamples = preload("res://scripts/ui/hint_examples.gd")
const HintPanel = preload("res://scripts/ui/hint_panel.gd")
const Cards = preload("res://scripts/ui/cards.gd")
const Token = preload("res://scripts/ui/token.gd")
const DefeatText = preload("res://scripts/ui/defeat_text.gd")
const Signatures = preload("res://scripts/ui/signatures.gd")
const TextStyles = preload("res://scripts/ui/text_styles.gd")

const STEP := Signatures.STEP  # ESTILO_ARTE 14.7 (era 0,32)
const SLIDE_TIME := 0.14
const BALL_STEP := 0.07  # bola do Batatão, por casa
const NOWHERE := Vector2i(-9, -9)
const SCARE_TIME := 0.5  # derrota: o susto aparece antes de o Resultado escurecer a tela
const EVOLVED_TEXT := "Venceu com guardião evoluído. Desligue a evolução para mais estrelas."
const ET_WAIT_TEXT := "Toque numa casa para o ET soltar."
const DIR_NAMES := ["cima", "a direita", "baixo", "a esquerda"]
const PREVIEW_TEXT := "Sozinho, faria isto."
const POWER_WARN_TEXT := "Com evoluído: vale no máximo ★."  # CARTOES §5.6
## ESTILO_ARTE §15.5: plaquinha do nome na ficha da mão (com arte).
const PLATE_RECT := Rect2(6, 84, 128, 30)
const PLATE_WOOD := Color("#7E5536")
const PLATE_SIZE := 22
const PLATE_MIN_SIZE := 18
const DEFEAT_TITLE_SIZE := 40  # CARTOES §5.1: só na derrota da campanha
const ENEMY_PLURALS := {
	"lenhador": "Lenhadores", "grileiro": "Grileiros", "turista": "Turistas", "trator": "Tratorzões",
	"garimpeiro": "Garimpeiros", "drone": "Caçadores de Drone", "influencer": "Influencers",
}

var app: Control
var level: Dictionary = {}
var level_index := 0
var selected := ""
var aiming := ""             # ET esperando o 2º toque (a casa-alvo); "" = nenhum (RULES 4.13.12)
var busy := false
var _hand_drag := ""         # P23: guardião da mão sob o dedo (possível arrasto)
var _hand_drag_start := Vector2.ZERO
var instant := false         # testes: resolve sem animação nenhuma (sem esperar timers)
var skipping := false        # "Pular animação" apertado nesta resolução
var speed := 1               # velocidade da resolução atual (1× ou 2×)
var last_reward: Dictionary = {}
var hint_cache := {}         # id da fase -> exemplo de solução (Rules.solve)
## Desafio do Dia (DESAFIO §7)
var daily_mode := false
var daily_saved := false     # painel "já jogado hoje" aberto
var daily_date := ""
var daily_attempt: Dictionary = {}
var infinite_mode := false   # Modo Infinito (PROGRESSAO §16)
var turn_gid := ""           # guardião da vez na resolução e no passo a passo (CARTOES §5.4)
var stepping := false        # modo "Ver passo a passo" (CARTOES §5.3)
var step_index := 0
var _step_events: Array = []
var _step_names: Dictionary = {}
var _step_chain: Array = []
var _step_turns: Array = []
var _last_result: Dictionary = {}  # resultado da derrota mostrada (para o passo a passo)
var _last_stars := 0

var board: Control
var backdrop: TextureRect    # P-ARTE: fundo pintado, só quando a fase usa arte
var title_label: Label
var coins_label: Label
var band: PanelContainer
var band_label: Label
var hint_label: Label
var msg_label: Label
var preview_label: Label      # legenda da prévia, fora do tabuleiro
var card_label: Label        # P28: cartão do último guardião selecionado ou tocado (CARTOES §4)
var hand_scroll: ScrollContainer
var hand_box: HBoxContainer
var hand_buttons := {}
var power_row: HBoxContainer
var power_buttons: Array = []
var evo_row: HBoxContainer
var evo_btn: Button
var hand_power_label: Label
var power_warn_label: Label   # CARTOES §5.6
var action_row: HBoxContainer
var anim_row: HBoxContainer
var steps_row: HBoxContainer  # CARTOES §5.3: Próximo e Ver resultado no lugar das ações
var step_next_btn: Button
var _events_done := false     # a cadeia já passou dos eventos: pular não conta (P27)
var _flying := 0              # voos de `defeat` no ar (14.7: correm em paralelo)
var _chain_t := 0.0           # relógio da cadeia em segundos de 1× (soma das esperas)
var _sig_end := 0.0           # fim da última assinatura no relógio da cadeia (14.7 item 3)
var _bend := 0.0              # desvio do próximo `_slide` (puxão em curva da Cobra, 14.2)

signal flights_landed
var back_btn: Button
var clear_btn: Button
var hint_btn: Button
var resolve_btn: Button
var speed_btn: Button
var skip_btn: Button
var overlay: Control
var overlay_title: Label
var overlay_text: Label
var retry_btn: Button
var steps_btn: Button         # CARTOES §5.1: "Ver passo a passo" (só na derrota da campanha)
var overlay_stars: HBoxContainer  # P29: estrelas do kit no lugar do texto "★★☆"
var copy_btn: Button
var overlay_next: Button
var list_btn: Button
var campaign_box: VBoxContainer
var daily_row: HBoxContainer
var hint_panel: HintPanel


func setup(main: Control) -> void:
	app = main
	var col := Kit.frame(self, 8, 0.5)
	_build_backdrop()
	_build_top(col)
	_build_band(col)
	var hint_plate := Kit.panel("Plate")
	hint_label = Kit.label("", 22, Kit.SOFT)
	hint_label.custom_minimum_size = Vector2(0, 56)
	hint_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	hint_plate.add_child(hint_label)
	col.add_child(hint_plate)
	board = BoardScript.new()
	board.size_flags_vertical = Control.SIZE_EXPAND_FILL
	board.custom_minimum_size = Vector2(440, 440)
	board.cell_tapped.connect(tap_cell)
	board.cell_dragged.connect(drag_placed)
	col.add_child(board)
	_build_texts(col)
	_build_hand(col)
	_build_power_rows(col)
	_build_actions(col)
	_build_overlay()
	_build_hint_panel()


## Mensagem da jogada e cartão do guardião, juntos embaixo do tabuleiro.
func _build_texts(col: VBoxContainer) -> void:
	var plate := Kit.panel("Plate")
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 0)
	plate.add_child(box)
	preview_label = Kit.label("", 18, Kit.SOFT)
	preview_label.custom_minimum_size = Vector2(0, 24)  # reservado: o tabuleiro não pula
	box.add_child(preview_label)
	msg_label = Kit.label("", 24, "MsgLabel")
	msg_label.custom_minimum_size = Vector2(0, 34)
	box.add_child(msg_label)
	card_label = Kit.label("", 22, Kit.SOFT)
	card_label.custom_minimum_size = Vector2(0, 56)  # 2 linhas: o tabuleiro não pula
	box.add_child(card_label)
	col.add_child(plate)


## Logo acima do fundo liso de Kit.frame, escurecido para o tabuleiro e os textos lerem.
func _build_backdrop() -> void:
	backdrop = TextureRect.new()
	backdrop.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	backdrop.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	backdrop.mouse_filter = Control.MOUSE_FILTER_IGNORE
	backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	backdrop.modulate = Color(0.5, 0.5, 0.52)
	backdrop.visible = false
	add_child(backdrop)
	move_child(backdrop, 3)  # acima do fundo, da clareira e do escurecimento de Kit.frame


func _build_top(col: VBoxContainer) -> void:
	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 10)
	back_btn = Kit.button("Voltar", func(): app.go_back(), 26, Kit.SIDE)
	Kit.icon(back_btn, "icone_voltar")
	top.add_child(back_btn)
	var plate := Kit.panel("HeaderPlate")
	plate.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_label = Kit.label("", 24, "TitleLabel")
	title_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	plate.add_child(title_label)
	top.add_child(plate)
	var box := Kit.coins_box(22)
	var chip: PanelContainer = box[0]
	coins_label = box[1]
	chip.custom_minimum_size = Vector2(124, 0)
	top.add_child(chip)
	col.add_child(top)


## RULES 6.3: faixa do período (Dia/Noite) com o recorde da fase.
func _build_band(col: VBoxContainer) -> void:
	band = PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.set_corner_radius_all(10)
	sb.content_margin_left = 12
	sb.content_margin_right = 12
	sb.content_margin_top = 4
	sb.content_margin_bottom = 4
	sb.border_color = Color(1, 1, 1, 0.25)
	sb.set_border_width_all(2)
	band.add_theme_stylebox_override("panel", sb)
	band_label = Kit.label("", 20)
	band.add_child(band_label)
	col.add_child(band)


## Mão com N guardiões em fichas de duas linhas (ordem e nome curto): até 4 cabem em
## 720 px de largura; acima disso, rolagem horizontal com a barra visível.
func _build_hand(col: VBoxContainer) -> void:
	hand_scroll = ScrollContainer.new()
	hand_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	hand_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	var bar := Kit.panel("HandBar")
	bar.add_child(hand_scroll)
	col.add_child(bar)
	var center := CenterContainer.new()
	center.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	center.size_flags_vertical = Control.SIZE_EXPAND_FILL
	hand_scroll.add_child(center)
	hand_box = HBoxContainer.new()
	hand_box.add_theme_constant_override("separation", 10)
	center.add_child(hand_box)


func _build_power_rows(col: VBoxContainer) -> void:
	power_row = HBoxContainer.new()
	power_row.alignment = BoxContainer.ALIGNMENT_CENTER
	power_row.add_theme_constant_override("separation", 10)
	power_row.add_child(Kit.label("Poder:", 26, "", false))
	var group := ButtonGroup.new()
	for lvl in [1, 2, 3]:
		var v: int = lvl
		var b := Kit.button("Nv%d" % v, func(): _set_power(v), 26, 100)
		b.toggle_mode = true
		b.theme_type_variation = "ChoiceButton"
		b.button_group = group
		power_buttons.append(b)
		power_row.add_child(b)
	col.add_child(power_row)
	evo_row = HBoxContainer.new()  # PROGRESSAO §12: no lugar da fileira de Nv, mesma altura
	evo_row.add_theme_constant_override("separation", 12)
	evo_btn = Kit.button("", _toggle_evolution, 22, 280)
	evo_row.add_child(evo_btn)
	var lines := VBoxContainer.new()  # Poder e, embaixo, o aviso em linha própria
	lines.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lines.alignment = BoxContainer.ALIGNMENT_CENTER
	lines.add_theme_constant_override("separation", 0)
	hand_power_label = Kit.label("", 21, Kit.SOFT)
	hand_power_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	lines.add_child(hand_power_label)
	power_warn_label = Kit.label("", 20, Kit.WARN, false)
	power_warn_label.custom_minimum_size = Vector2(0, 26)  # mesma altura com e sem aviso
	lines.add_child(power_warn_label)
	evo_row.add_child(lines)
	col.add_child(evo_row)


func _build_actions(col: VBoxContainer) -> void:
	action_row = HBoxContainer.new()
	action_row.add_theme_constant_override("separation", 12)
	clear_btn = Kit.button("Limpar", _on_clear, 26)
	clear_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	clear_btn.theme_type_variation = Kit.DANGER
	Kit.icon(clear_btn, "icone_fechar")
	hint_btn = Kit.button("Dica", use_hint, 26)
	hint_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	Kit.icon(hint_btn, "icone_dica")
	resolve_btn = Kit.button("RESOLVER", resolve, 34)
	resolve_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	resolve_btn.size_flags_stretch_ratio = 1.6
	resolve_btn.custom_minimum_size = Vector2(216, 88)
	resolve_btn.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	resolve_btn.theme_type_variation = Kit.PRIMARY
	for b in [clear_btn, hint_btn, resolve_btn]:
		action_row.add_child(b)
	col.add_child(action_row)
	anim_row = HBoxContainer.new()  # aparece no lugar das ações durante a resolução
	anim_row.add_theme_constant_override("separation", 12)
	speed_btn = Kit.button("", toggle_speed, 26)
	speed_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	Kit.icon(speed_btn, "icone_velocidade")
	skip_btn = Kit.button("Pular animação", skip_animation, 26)
	skip_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	skip_btn.size_flags_stretch_ratio = 1.4
	skip_btn.theme_type_variation = Kit.PRIMARY
	anim_row.add_child(speed_btn)
	anim_row.add_child(skip_btn)
	anim_row.custom_minimum_size = Vector2(0, 88)
	anim_row.visible = false
	col.add_child(anim_row)
	steps_row = HBoxContainer.new()
	steps_row.add_theme_constant_override("separation", 12)
	step_next_btn = Kit.button("Próximo", next_step, 26)
	step_next_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	step_next_btn.size_flags_stretch_ratio = 1.4
	step_next_btn.theme_type_variation = Kit.PRIMARY
	var see := Kit.button("Ver resultado", show_step_result, 26)
	see.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	steps_row.add_child(step_next_btn)
	steps_row.add_child(see)
	steps_row.custom_minimum_size = Vector2(0, 88)
	steps_row.visible = false
	col.add_child(steps_row)


## Painel de Resultado (sobre o tabuleiro).
func _build_overlay() -> void:
	overlay = Control.new()
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	overlay.visible = false
	add_child(overlay)
	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.68)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.add_child(dim)
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.add_child(center)
	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(640, 0)
	center.add_child(panel)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 18)
	panel.add_child(box)
	overlay_title = Kit.label("", 52, "PanelTitle")
	box.add_child(overlay_title)
	overlay_stars = Kit.stars_row(116, 10)
	overlay_stars.visible = false
	box.add_child(overlay_stars)
	overlay_text = Kit.label("", 26, "PanelText")
	box.add_child(overlay_text)
	campaign_box = VBoxContainer.new()
	campaign_box.add_theme_constant_override("separation", 12)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	retry_btn = Kit.button("Tentar de novo", retry, 26)
	retry_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	Kit.icon(retry_btn, "icone_tentar_de_novo")
	overlay_next = Kit.button("Próxima fase", next_level, 26)
	overlay_next.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	steps_btn = Kit.button("Ver passo a passo", start_steps, 26)
	steps_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	steps_btn.visible = false
	row.add_child(retry_btn)
	row.add_child(steps_btn)
	row.add_child(overlay_next)
	campaign_box.add_child(row)
	list_btn = Kit.button("Lista de fases", func(): app.go_back(), 26)
	Kit.icon(list_btn, "icone_voltar")
	campaign_box.add_child(list_btn)
	box.add_child(campaign_box)
	daily_row = HBoxContainer.new()  # DESAFIO §7: sem Tentar de novo e sem Próxima
	daily_row.add_theme_constant_override("separation", 12)
	copy_btn = Kit.button("Copiar resultado", copy_daily, 26)
	copy_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	copy_btn.theme_type_variation = Kit.PRIMARY
	Kit.icon(copy_btn, "icone_compartilhar")
	var back := Kit.button("Voltar", func(): app.go_back(), 26)
	back.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	Kit.icon(back, "icone_voltar")
	daily_row.add_child(copy_btn)
	daily_row.add_child(back)
	daily_row.visible = false
	box.add_child(daily_row)


func _build_hint_panel() -> void:
	hint_panel = HintPanel.new()
	add_child(hint_panel)
	hint_panel.setup(app)
	hint_panel.gained.connect(_on_hint_gained)


# ------------------------------------------------------------------ abrir e sair

func start_level(i: int) -> void:
	infinite_mode = false
	daily_mode = false
	daily_saved = false
	level_index = i
	_show_level(app.levels[i])
	if not _testing() and not app.is_sandbox(i):  # P27 T5: Modo Teste e sandbox não registram
		app.telemetry.open_level(str(level["id"]))
	var info: Dictionary = app.chapter_info(int(level["book"]))
	title_label.text = "%s · Fase %d\n%s" % [info["name"], int(level["number"]), level["name"]]
	TextStyles.sync_gradient(title_label)  # §15.3: o número de linhas mudou


func start_infinite(lv: Dictionary) -> void:
	infinite_mode = true
	daily_mode = false
	daily_saved = false
	_show_level(lv)
	app.telemetry.open_level("inf-%04d" % int(lv["n"]))
	title_label.text = "Infinito · Fase %d" % int(lv["n"])
	TextStyles.sync_gradient(title_label)


func start_daily(date_str: String, lv: Dictionary) -> void:
	infinite_mode = false
	daily_mode = true
	daily_saved = false
	daily_date = date_str
	daily_attempt = {}
	_show_level(lv)
	app.telemetry.open_level(date_str)
	_daily_title(lv)


## Painel do dia já jogado: texto salvo, Copiar resultado e Voltar (sem jogada nova).
func show_daily_saved(date_str: String, lv: Dictionary) -> void:
	infinite_mode = false
	daily_mode = false
	daily_saved = true
	daily_date = date_str
	_show_level(lv)
	_daily_title(lv)
	var entry: Dictionary = app.profile.daily[date_str]
	_set_overlay_daily(true)
	_set_title("Desafio #%d · já jogado hoje" % DailyCalendar.challenge_number(date_str))
	overlay_text.text = _daily_saved_text(entry)
	overlay.visible = true


## Resumo do dia já jogado só com letras e formas (os emojis do texto de compartilhamento
## dependem da fonte do aparelho; o texto completo vai pelo botão Copiar resultado).
func _daily_saved_text(entry: Dictionary) -> String:
	var lines: Array = []
	if bool(entry.get("won", false)):
		lines.append("Vencido: %s" % Kit.stars_text(int(entry.get("stars", 0))))
	else:
		lines.append("Invadiram a vila.")
	lines.append("Combo: %d golpes." % int(entry.get("combo", 0)))
	lines.append("Sequência: %d · Melhor: %d" % [Daily.current_streak(app.profile, daily_date), app.profile.best_streak])
	lines.append("Volte amanhã para um desafio novo.")
	return "\n".join(lines)


func _daily_title(lv: Dictionary) -> void:
	var wd: String = DailyCalendar.WEEKDAY_NAMES[int(lv["weekday"])]
	title_label.text = "Desafio do Dia · #%d\n%s %s" % [int(lv["n"]), wd, Daily.br_date(daily_date)]
	TextStyles.sync_gradient(title_label)


func leave() -> void:
	app.telemetry.leave()
	_cancel_hand_drag()
	_stop_steps()
	board.blink_ids = []  # CARTOES §5.1: ao sair, nada pisca
	overlay.visible = false
	hint_panel.close()
	daily_mode = false
	daily_saved = false
	infinite_mode = false


## Parte comum a campanha, desafio e Infinito: tabuleiro, dica, faixa do período, mão.
func _show_level(lv: Dictionary) -> void:
	level = lv
	overlay.visible = false
	_stop_steps()
	hint_panel.close()
	_cancel_hand_drag()
	board.art_enabled = app.settings.arte
	board.set_level(level)
	_show_backdrop()
	board.show_reach = app.settings.show_reach
	board.hint = {}
	selected = ""
	_set_aiming("")
	hint_label.text = level["hint"]
	TextStyles.apply(title_label, "title")  # §15.3: a arte pode ter mudado
	card_label.text = ""
	speed = app.settings.speed
	_set_msg(enemy_summary(level["enemies"]))
	_rebuild_hand()
	_apply_mode_ui()
	_refresh()


func _show_backdrop() -> void:
	var chapter: int = level.get("chapter", -1)
	var path: String = board.art.background_path(chapter) if board.uses_art() else ""
	backdrop.texture = load(path) if path != "" else null
	var night: bool = level.get("period", "dia") == "noite"
	backdrop.modulate = Color(0.24, 0.29, 0.55) if night else Color(0.5, 0.5, 0.52)
	backdrop.visible = path != ""


func _apply_mode_ui() -> void:
	var testing := _testing()
	power_row.visible = testing and not _daily_any()
	evo_row.visible = not testing and not _daily_any()
	for i in power_buttons.size():
		var b: Button = power_buttons[i]
		b.set_pressed_no_signal(i + 1 == app.profile.test_power)
	evo_btn.text = "Evolução: ligada" if app.profile.evolution else "Evolução: desligada"
	hint_btn.visible = not _daily_any()


func _daily_any() -> bool:
	return daily_mode or daily_saved


## Modo Teste valendo nesta tela: o Infinito é igual nos dois modos (INFINITO §8).
func _testing() -> bool:
	return app.testing() and not infinite_mode


# ------------------------------------------------------------------ mão e textos

func _gname(gid: String) -> String:
	var row: Dictionary = Guardians.GUARDIANS[gid]
	return row["name"]


## Primeira palavra do nome ("Mula sem Cabeça" -> "Mula"): cabe na ficha da mão.
func _short_name(gid: String) -> String:
	return _gname(gid).split(" ")[0]


func _gcolor(gid: String) -> Color:
	var row: Dictionary = Guardians.GUARDIANS[gid]
	return row["color"]


func _is_directional(gid: String) -> bool:
	var row: Dictionary = Guardians.GUARDIANS[gid]
	return row["directional"]


## "Invasores: 2 Lenhadores, 1 Tratorzão", na ordem em que cada tipo aparece na fase.
static func enemy_summary(enemies: Array) -> String:
	var counts := {}
	for e in enemies:
		counts[e["type"]] = counts.get(e["type"], 0) + 1
	var parts := []
	for t in counts:
		var row: Dictionary = Enemies.ENEMIES[t]
		var plural: String = ENEMY_PLURALS.get(t, row["name"])
		parts.append("%d %s" % [counts[t], row["name"] if counts[t] == 1 else plural])
	return "Invasores: " + ", ".join(parts)


func _rebuild_hand() -> void:
	for c in hand_box.get_children():
		hand_box.remove_child(c)
		c.queue_free()
	hand_buttons = {}
	var art := Kit.art_on()
	hand_scroll.custom_minimum_size = Vector2(0, 118 if art else 96)
	var hand: Array = level["hand"].duplicate()
	hand.sort_custom(func(a, b): return Rules.order_index(a) < Rules.order_index(b))
	for gtype in hand:
		var gid: String = gtype
		var b := Kit.button("", func(): select(gid), 22, 140)
		b.toggle_mode = true
		b.button_down.connect(func(): _hand_down(gid))
		b.custom_minimum_size = Vector2(140, 118 if art else 84)
		b.add_theme_color_override("font_color", _gcolor(gid).lightened(0.55 if art else 0.35))
		b.add_theme_color_override("font_pressed_color", Color.WHITE)
		if art:
			b.theme_type_variation = "SlotButton"
			_add_slot_portrait(b, gid)
			_add_slot_marks(b)
			_add_slot_plate(b)
		hand_buttons[gid] = b
		hand_box.add_child(b)
	if hand.size() > 0:
		selected = hand[0]
	hand_scroll.scroll_horizontal = 0


## Medalhão do guardião no alto da ficha (retrato aprovado ou sigla).
func _add_slot_portrait(b: Button, gid: String) -> void:
	var medal := Token.medal(gid, 76, Kit.portrait(gid))
	medal.position = Vector2(32, 4)
	b.add_child(medal)


## Selo de ordem no canto esquerdo e o "check" de já posicionado no direito.
func _add_slot_marks(b: Button) -> void:
	var badge := Kit.image("ui_badge_ordem", Vector2(36, 36))
	badge.name = "Selo"
	badge.position = Vector2(4, 4)
	badge.size = Vector2(36, 36)
	var number := Kit.label("", 20, "CardText", false)
	number.name = "Ordem"
	TextStyles.apply(number, "badge")
	number.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	number.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	badge.add_child(number)
	b.add_child(badge)
	var check := Kit.image("icone_check", Vector2(34, 34))
	check.name = "Posto"
	check.position = Vector2(102, 4)
	check.size = Vector2(34, 34)
	b.add_child(check)


## §15.5: plaquinha de madeira com o nome, abaixo do medalhão; não pega o toque.
func _add_slot_plate(b: Button) -> void:
	var plate := PanelContainer.new()
	plate.name = "Placa"
	plate.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var sb := StyleBoxFlat.new()
	sb.bg_color = PLATE_WOOD
	sb.border_color = TextStyles.SEPIA
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(10)
	sb.shadow_color = Color(Color("#1E2A1E"), 0.30)
	sb.shadow_size = 3
	sb.shadow_offset = Vector2(0, 2)
	sb.content_margin_left = 8
	sb.content_margin_right = 8
	sb.content_margin_top = 1
	sb.content_margin_bottom = 1
	plate.add_theme_stylebox_override("panel", sb)
	var name_label := Kit.label("", PLATE_SIZE, "", false)
	name_label.name = "Nome"
	name_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	name_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	TextStyles.apply(name_label, "plaque")
	plate.add_child(name_label)
	b.add_child(plate)
	plate.position = PLATE_RECT.position
	plate.size = PLATE_RECT.size


## §15.5: o nome cabe em uma linha a 22; se não couber, desce até 18.
func _fit_plate_name(l: Label, text: String) -> void:
	l.text = text
	var font := l.get_theme_font("font")
	var room := PLATE_RECT.size.x - 16.0
	var fs := PLATE_SIZE
	while fs > PLATE_MIN_SIZE and font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x > room:
		fs -= 1
	l.add_theme_font_size_override("font_size", fs)


## Sem arte: "1 ✓" e o nome no texto do botão. Com arte: número no selo, o check ao lado e o
## nome na plaquinha (§15.5).
func _hand_text(b: Button, gtype: String) -> void:
	var order := str(Rules.relative_order(level["hand"], gtype))
	var placed := placement_index(gtype) >= 0
	if b.theme_type_variation != "SlotButton":
		b.text = "%s%s\n%s" % [order, " ✓" if placed else "", _short_name(gtype)]
		return
	b.text = ""
	_fit_plate_name(b.get_node("Placa/Nome") as Label, _short_name(gtype))
	(b.get_node("Selo/Ordem") as Label).text = order
	(b.get_node("Posto") as CanvasItem).visible = placed


func _refresh() -> void:
	var night: bool = level.get("period", "dia") == "noite"
	var period := "Noite" if night else "Dia"  # sem símbolo: depende da fonte do aparelho
	var sb: StyleBoxFlat = band.get_theme_stylebox("panel")
	sb.bg_color = Color(0.16, 0.18, 0.36) if night else Color(0.45, 0.36, 0.10)
	var par := int(level["par"])
	var goal := "Para 3★: vença com %d %s" % [par, "guardião" if par == 1 else "guardiões"]
	if _daily_any():
		band_label.text = "%s · Poder 1 para todos · uma tentativa · %s" % [period, goal]
	else:
		var records: Dictionary = app.profile.inf_stars if infinite_mode else app.profile.stars
		var s: int = int(records.get(level["id"], 0))
		band_label.text = "%s · Recorde %s · %s no Poder 1" % [period, Kit.stars_text(s), goal]
	for gtype in hand_buttons:
		var b: Button = hand_buttons[gtype]
		_hand_text(b, gtype)
		b.disabled = _locked()
	_mark_hand()
	board.drag_enabled = app.settings.arrastar
	action_row.visible = not busy and not stepping
	anim_row.visible = busy
	steps_row.visible = stepping
	step_next_btn.disabled = step_index >= _step_events.size()
	var et_wait := _et_pending()
	resolve_btn.disabled = busy or et_wait
	resolve_btn.text = ET_WAIT_TEXT if et_wait else "RESOLVER"  # RESOLVER bloqueado sem alvo (RULES 4.13.12)
	resolve_btn.add_theme_font_size_override("font_size", 22 if et_wait else 32)
	clear_btn.disabled = busy
	back_btn.disabled = busy
	evo_btn.disabled = _locked()
	for pb in power_buttons:
		(pb as Button).disabled = _locked()
	speed_btn.text = "Velocidade %d×" % speed
	if _testing():
		hint_btn.text = "Dica (grátis)"
	else:
		hint_btn.text = "Dica (%d)" % app.profile.hints
	coins_label.text = str(app.profile.coins) if Kit.art_on() else "Moedas\n%d" % app.profile.coins
	hand_power_label.text = _hand_power_text()
	power_warn_label.text = POWER_WARN_TEXT if _power_warn() else ""
	preview_label.text = PREVIEW_TEXT if board.previewing() and not board.preview.is_empty() else ""
	board.queue_redraw()


## Mão e tabuleiro travados: resolvendo ou no passo a passo (CARTOES §5.3).
func _locked() -> bool:
	return busy or stepping


## Ficha marcada na mão: a da vez enquanto resolve ou no passo a passo; senão a selecionada
## (CARTOES §5.4).
func _mark_hand() -> void:
	var marked := turn_gid if busy or stepping else selected
	for gtype in hand_buttons:
		(hand_buttons[gtype] as Button).set_pressed_no_signal(gtype == marked)


## CARTOES §5.6: linha de Evolução à vista e algum posicionado com Poder > 1 (mesma conta
## das estrelas).
func _power_warn() -> bool:
	if not evo_row.visible or level.is_empty():
		return false
	var used: Variant = Econ.power_in_use(_resolve_power(), board.placements)
	if used is Dictionary:
		for v in (used as Dictionary).values():
			if int(v) > 1:
				return true
		return false
	return int(used) > 1 and not board.placements.is_empty()


func _set_msg(t: String, warn := false) -> void:
	msg_label.text = t
	msg_label.theme_type_variation = Kit.WARN if warn else "MsgLabel"


func _show_card(gid: String) -> void:
	card_label.text = Cards.text_of(gid)


func _set_power(lvl: int) -> void:
	board.preview = {}  # a prévia usa o Poder em uso
	app.profile.test_power = lvl
	app.save()
	if lvl > 1:
		_set_msg("Poder Nv%d simula guardiões evoluídos: vale 1★ no máximo." % lvl)
	else:
		_set_msg("Poder Nv1: a solução pura, que vale 3★.")
	_refresh()


func _toggle_evolution() -> void:
	if _locked():
		return
	app.profile.evolution = not app.profile.evolution
	board.preview = {}
	app.save()
	_apply_mode_ui()
	if app.profile.evolution:
		_set_msg("Evolução ligada: guardião com Poder 2+ vale 1★ no máximo.")
	else:
		_set_msg("Evolução desligada: todos em Poder 1, vale 3★.")
	_refresh()


## PROGRESSAO §8: Poder passado para Rules.resolve.
func _resolve_power() -> Variant:
	if _testing():
		return app.profile.test_power
	if app.profile.evolution:
		return app.profile.power_dict(level["hand"])
	return 1


## Linha "Poder: Caramelo 2 · Saci 1" com o Poder que a mão vai usar (Progressão).
func _hand_power_text() -> String:
	var pw: Variant = _resolve_power()
	var parts: Array = []
	for gtype in hand_buttons:
		var p := int(pw[gtype]) if pw is Dictionary else int(pw)
		parts.append("%s %d" % [_short_name(gtype), p])
	return "Poder: " + " · ".join(parts)


# ------------------------------------------------------------------ posicionar

func placement_index(gtype: String) -> int:
	for i in board.placements.size():
		if board.placements[i]["type"] == gtype:
			return i
	return -1


func _placement_at(c: Vector2i) -> int:
	for i in board.placements.size():
		if board.placements[i]["cell"] == c:
			return i
	return -1


func select(gtype: String) -> void:
	if _locked():
		return
	selected = gtype
	_show_card(gtype)
	_set_aiming("")  # escolher outro guardião da mão cancela a escolha do alvo (o ET fica sem alvo)
	_refresh()


func tap_cell(c: Vector2i) -> void:
	if _locked() or overlay.visible:
		return
	var here := _placement_at(c)
	if here >= 0:
		_show_card(board.placements[here]["type"])
	if aiming != "":
		_tap_target(c)
		return
	if here >= 0:
		var p: Dictionary = board.placements[here]
		if Rules.is_targeted(p["type"]):
			_set_aiming(p["type"])  # toque no ET posicionado = escolher o alvo (de novo)
			_set_msg(_placed_text(p))
		elif _is_directional(p["type"]) and selected == p["type"]:
			p["dir"] = (p["dir"] + 1) % 4
			_set_msg(_gname(p["type"]) + " virou para " + DIR_NAMES[p["dir"]] + ".")
			_clear_hint_if_followed(p)
			_show_preview(p)
		else:
			board.placements.remove_at(here)
			_set_msg("%s voltou para a mão." % _gname(p["type"]))
			selected = p["type"]
			_show_preview({})
		_refresh()
		return
	if selected == "":
		_set_msg("Escolha um guardião embaixo.", true)
		return
	_place_selected(c)


## Posiciona o guardião selecionado em `c`; toque-toque e arrastar usam este mesmo caminho.
func _place_selected(c: Vector2i) -> void:
	var existing := placement_index(selected)
	var err := Rules.placement_error(level, board.placements, selected, c, existing)
	if err != "":
		_set_msg(err, true)
		board.flash_error(c)
		return
	var p := {"type": selected, "cell": c, "dir": 0}
	if _is_directional(selected):
		p["dir"] = _best_dir(c, selected)
	if existing >= 0:
		board.placements[existing] = p
	else:
		board.placements.append(p)
	_set_msg(_placed_text(p))
	_clear_hint_if_followed(p)
	_show_preview(p)
	if Rules.is_targeted(selected):
		_set_aiming(selected)
	# seleciona o próximo guardião ainda fora do grid
	for gtype in hand_buttons:
		if placement_index(gtype) < 0:
			selected = gtype
			break
	_refresh()


## 2º toque do ET (RULES 4.13.12): casa da zona = alvo; inválida = mensagem de placement_error e o
## alvo não muda; casa do próprio ET = ele volta para a mão (mesmo gesto dos outros guardiões).
func _tap_target(c: Vector2i) -> void:
	var i := placement_index(aiming)
	if i < 0:
		_set_aiming("")
		return
	var p: Dictionary = board.placements[i]
	if c == p["cell"]:
		board.placements.remove_at(i)
		selected = p["type"]
		_set_aiming("")
		_set_msg("%s voltou para a mão." % _gname(p["type"]))
		_show_preview({})
		_refresh()
		return
	var err := Rules.placement_error(level, board.placements, p["type"], p["cell"], i, c)
	if err != "":
		_set_msg(err, true)
		board.flash_error(c)
		return
	p["target"] = c
	_set_aiming("")
	_set_msg("O ET vai soltar aqui.")
	_clear_hint_if_followed(p)
	_show_preview(p)
	_refresh()


## P23: prévia do que `p` faria sozinho; {} apaga. "Mostrar alcance" desligado = sem prévia.
func _show_preview(p: Dictionary) -> void:
	if p.is_empty() or not app.settings.show_reach:
		board.preview = {}
	else:
		board.preview = board.preview_alone(p, _resolve_power())
	board.queue_redraw()


# ------------------------------------------------------------------ arrastar (P23)

## Pressionar o guardião da mão e soltar em `to` (fora do grid cancela). Mesmo caminho do
## toque-toque: mesmo placement_error e mesmas mensagens. Sem efeito com o ajuste desligado.
func drag_from_hand(gtype: String, to: Vector2i) -> void:
	if not app.settings.arrastar or _locked() or overlay.visible or not hand_buttons.has(gtype):
		return
	if not Rules.inside(to):
		return
	selected = gtype
	_show_card(gtype)
	_set_aiming("")
	var there := _placement_at(to)
	if there >= 0:
		# Soltar em cima de outro guardião nunca devolve ele para a mão: só avisa.
		if board.placements[there]["type"] != gtype:
			var err := Rules.placement_error(level, board.placements, gtype, to, placement_index(gtype))
			_set_msg(err, true)
			board.flash_error(to)
		_refresh()
		return
	_place_selected(to)


## Arrastar um guardião já posicionado. Casa inválida ou fora do grid: continua onde estava.
func drag_placed(from: Vector2i, to: Vector2i) -> void:
	if not app.settings.arrastar or _locked() or overlay.visible:
		return
	var i := _placement_at(from)
	if i < 0 or to == from or not Rules.inside(to):
		return
	var p: Dictionary = board.placements[i]
	_show_card(p["type"])
	var err := Rules.placement_error(level, board.placements, p["type"], to, i)
	if err != "":
		_set_msg(err, true)
		board.flash_error(to)
		return
	p["cell"] = to
	if _is_directional(p["type"]):
		p["dir"] = _best_dir(to, p["type"])
	if p.has("target"):
		p.erase("target")  # como _place_selected: o ET pede um novo alvo
	_set_msg(_placed_text(p))
	_clear_hint_if_followed(p)
	if Rules.is_targeted(p["type"]) and not p.has("target"):
		_set_aiming(p["type"])
	_show_preview(p)
	_refresh()


## Fichas da mão: apertar começa um possível arrasto (só vale se o ajuste estiver ligado).
func _hand_down(gid: String) -> void:
	if app.settings.arrastar and not _locked():
		_hand_drag = gid
		_hand_drag_start = get_global_mouse_position()


func _cancel_hand_drag() -> void:
	_hand_drag = ""
	board.drag_ghost = ""


func _input(event: InputEvent) -> void:
	if _hand_drag == "" or not is_visible_in_tree():
		return
	if event is InputEventMouseMotion:
		if (get_global_mouse_position() - _hand_drag_start).length() >= BoardScript.DRAG_MIN_PX:
			board.drag_ghost = _hand_drag
			board.drag_pos = board.get_local_mouse_position()
			board.queue_redraw()
	elif event is InputEventMouseButton and not event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		var gid := _hand_drag
		_hand_drag = ""
		board.drag_ghost = ""
		board.queue_redraw()
		if (get_global_mouse_position() - _hand_drag_start).length() >= BoardScript.DRAG_MIN_PX:
			var c: Vector2i = board.cell_at(board.get_local_mouse_position())
			drag_from_hand(gid, c if Rules.inside(c) else Vector2i(-9, -9))


func _set_aiming(gtype: String) -> void:
	aiming = gtype
	board.aiming = gtype
	board.queue_redraw()


## Algum ET posicionado ainda sem alvo: RESOLVER fica bloqueado (RULES 4.13.12).
func _et_pending() -> bool:
	for p in board.placements:
		if Rules.is_targeted(p["type"]) and not p.has("target"):
			return true
	return false


## A marca da Dica some quando o guardião vai para a casa (e direção) indicada.
func _clear_hint_if_followed(p: Dictionary) -> void:
	if not board.hint.is_empty() and _same_spot(p, board.hint):
		board.hint = {}


## Mesmo tipo e casa; para direcionais, também a mesma direção.
func _same_spot(p: Dictionary, q: Dictionary) -> bool:
	if p["type"] != q["type"] or p["cell"] != q["cell"]:
		return false
	if q.has("target") and p.get("target") != q["target"]:
		return false
	return not _is_directional(p["type"]) or int(p["dir"]) == int(q["dir"])


func _placed_text(p: Dictionary) -> String:
	var gid: String = p["type"]
	var gsel: Dictionary = Guardians.GUARDIANS[gid]
	var placed_word := "posicionada" if gsel["article"] == "a" else "posicionado"
	var pronoun := "nela" if gsel["article"] == "a" else "nele"
	var extra: String = " Toque %s para girar." % pronoun if gsel["directional"] else ""
	if gid == "boitata" and Rules.reach_cells(level, board.placements, p).is_empty():
		extra = " Sem trilha do lado: ele não vai agir."
	if gid == "et_varginha":  # RULES 4.13.12
		extra = " Toque numa casa para ele soltar."
	if gid == "lobisomem" and level.get("period", "dia") == "noite":
		extra = " De noite ele bate triplo!"  # RULES 4.10 item 12
	return "%s %s.%s" % [gsel["name"], placed_word, extra]


## Direção inicial de um guardião direcional: a que mira mais invasores.
func _best_dir(c: Vector2i, gtype: String) -> int:
	var best := 0
	var best_n := -1
	for d in 4:
		var probe: Array = board.placements.duplicate()
		probe.append({"type": gtype, "cell": c, "dir": d})
		var n := 0
		for cell in Rules.reach_cells(level, probe, probe[-1]):
			for e in level["enemies"]:
				if Vector2i(e["x"], e["y"]) == cell:
					n += 1
		if n > best_n:
			best_n = n
			best = d
	return best


func _on_clear() -> void:
	if _locked():
		return
	board.placements = []
	board.preview = {}
	board.hint = {}
	_set_aiming("")
	selected = ""
	if hand_buttons.size() > 0:
		selected = hand_buttons.keys()[0]
	_set_msg(enemy_summary(level["enemies"]))
	_refresh()


# ------------------------------------------------------------------ dica

## Mostra a casa de 1 guardião de uma solução (Rules.solve). Na Progressão gasta 1 dica do
## perfil; no Teste é grátis (PROGRESSAO §13.5).
func use_hint() -> void:
	if _locked() or overlay.visible or hint_panel.visible or _daily_any():
		return
	var id: String = level["id"]
	var example := _hint_example(id)
	if example.is_empty():
		_set_msg("Sem dica para esta fase.", true)
		return
	var target := _hint_target(example)
	var blocker := _hint_blocker(example, target)
	if blocker != "":  # não gasta dica: primeiro tire quem atrapalha a solução
		var row: Dictionary = Guardians.GUARDIANS[blocker]
		_set_msg("Dica: tire %s %s do tabuleiro." %[row["article"], row["name"]], true)
		return
	if target.is_empty():
		_set_msg("Tudo no lugar: aperte RESOLVER.")
		return
	var fresh: bool = board.hint != target
	if not _testing() and fresh:  # a mesma marca de novo não gasta
		var profile: Profile = app.profile
		if not profile.spend_hint():
			hint_panel.open()
			_refresh()
			return
		app.save()
	board.hint = target.duplicate()
	if fresh:
		app.telemetry.on_hint()  # P27 T5: só a marca nova
	selected = target["type"]
	var where := "na casa marcada"
	if _is_directional(target["type"]):
		where += ", virado para " + DIR_NAMES[int(target["dir"])]
	_set_msg("Dica: %s %s." % [_gname(target["type"]), where])
	_refresh()


func _on_hint_gained() -> void:
	_set_msg("Você ganhou 1 dica. Toque em Dica para usar.")
	_refresh()


## Exemplo da dica: no Infinito, o meta.example do bloco (o aparelho nunca resolve,
## INFINITO §5.1); nas outras fases, o pré-calculado em data/hint_examples.json (Rules.solve leva até
## ~200 ms nas fases grandes); fora dele (sandbox), calcula na hora e guarda.
func _hint_example(id: String) -> Array:
	if infinite_mode:
		var meta: Dictionary = level["meta"]
		return HintExamples.parse_list(meta.get("example", []))
	if not hint_cache.has(id):
		var pre: Dictionary = HintExamples.load_all()
		if pre.has(id):
			hint_cache[id] = pre[id]
		else:
			var sol: Dictionary = Rules.solve(level, 1, 99, 1)
			hint_cache[id] = sol["example"]
	var example: Array = hint_cache[id]
	return example


## Primeiro guardião da solução que ainda não está no lugar ({} se todos estão).
func _hint_target(example: Array) -> Dictionary:
	for q in example:
		var i := placement_index(q["type"])
		if i < 0 or not _same_spot(board.placements[i], q):
			return q
	return {}


## Guardião em campo que impede seguir a solução: fora dela ou ocupando a casa do alvo.
func _hint_blocker(example: Array, target: Dictionary) -> String:
	var in_solution := {}
	for q in example:
		in_solution[q["type"]] = true
	for p in board.placements:
		if not in_solution.has(p["type"]):
			return p["type"]
	if not target.is_empty():
		var here := _placement_at(target["cell"])
		if here >= 0 and board.placements[here]["type"] != target["type"]:
			return board.placements[here]["type"]
	return ""


# ------------------------------------------------------------------ resolver

func resolve() -> void:
	if _locked():
		return
	if board.placements.is_empty():
		_set_msg("Posicione pelo menos um guardião.", true)
		return
	if _et_pending():
		_set_msg(ET_WAIT_TEXT, true)
		return
	app.telemetry.on_resolve()  # P27 T5: depois das recusas, nos 3 modos
	if daily_mode:
		await _resolve_daily()
		return
	if infinite_mode:
		await _resolve_infinite()
		return
	_begin_anim()
	var pw: Variant = _resolve_power()
	var result := Rules.resolve(level, board.placements, pw)
	board.reset_enemies()
	await _animate(result["events"])
	await _finale(result["win"], result)
	var used: int = board.placements.size()
	# RULES 7: estrelas só com o Poder dos posicionados (PROGRESSAO §8)
	var s := Rules.stars(result["win"], Econ.power_in_use(pw, board.placements), used, level["par"])
	last_reward = {}
	if _records():
		last_reward = _record(result, s)
	_end_anim()
	app.telemetry.on_result(bool(result["win"]), s if result["win"] else 0, result["enemies"])
	_show_result(result, s)


## Grava no perfil só na Progressão, só fases do jogo (o sandbox nunca é salvo) e só fases
## já liberadas: fase bloqueada aberta pelo modo debug não grava nada.
func _records() -> bool:
	if app.testing() or app.is_sandbox(level_index):
		return false
	return app.profile.liberadas.has(level["id"])


func _begin_anim() -> void:
	busy = true
	skipping = instant
	_events_done = false
	_chain_t = 0.0
	_flying = 0
	_sig_end = 0.0
	_bend = 0.0
	_cancel_hand_drag()
	board.hint = {}
	board.preview = {}
	board.resolving = true
	Engine.time_scale = float(speed)
	_refresh()


func _end_anim() -> void:
	busy = false
	skipping = false
	board.resolving = false
	board.resolved = true  # invasores na posição final até reset_enemies
	Engine.time_scale = 1.0
	_refresh()


func toggle_speed() -> void:
	speed = 2 if speed == 1 else 1
	if busy:
		Engine.time_scale = float(speed)
	_refresh()


func skip_animation() -> void:
	if busy:
		if not _events_done:  # os eventos já passaram (inclui o pisca-pisca): não conta (P27)
			app.telemetry.on_skip()
		skipping = true
		board.shake = 0.0
		board.art_clear()
		var sfx: Node = get_node_or_null("/root/Sfx")
		if sfx != null:
			sfx.call("stop_all")


## P23: intensidade do tremor para o `kind`; 0 com o ajuste desligado, pulando a animação
## ou para kind fora da tabela.
func shake_for(kind: String) -> float:
	if not app.settings.tremor or skipping or instant:
		return 0.0
	return float(EventFx.SHAKE_BY_KIND.get(kind, 0.0))


## ESTILO_ARTE 14.7: cada evento começa depois da espera do anterior; o resto da animação
## dele (assentar, rastro, reação, voo) segue em paralelo, sem `await`.
func _animate(events: Array) -> void:
	var combo := 0
	var chain: Array = EventFx.chain_indices(events)
	var turns: Array = EventFx.turns(events)
	turn_gid = ""
	_set_msg("")  # fase 0 (escudo/sujeira) começa sem mensagem velha nem guardião da vez
	for i in events.size():
		var ev: Dictionary = events[i]
		var kind: String = ev["kind"]
		if kind in ["act", "pegadas"]:
			await _signature_lock()
		_set_turn(str(turns[i]))
		if not skipping and kind != "act" and kind != "pegadas":
			_event_trail(str(turns[i]), ev)
		match kind:
			"act":
				_play_sounds(EventFx.sound_of(ev))
				var next: Dictionary = events[i + 1] if i + 1 < events.size() else {}
				await _on_act(ev, str(next.get("kind", "")) in ["charm", "abduct"], next)
			"hit", "drown", "bump", "tonto", "burn":
				combo += 1
				_play_sounds(EventFx.sound_of(ev))
				if combo >= 2:
					_play_sounds(["combo"])
				var e: Dictionary = board.enemy(ev["id"])
				e["hp"] = ev["hp"]
				_floater(EventFx.text_for(ev), e["vis"], kind, str(turns[i]), int(ev.get("dmg", 0)))
				board.shake = maxf(board.shake, shake_for(kind))
				if i in chain and not skipping:
					board.show_chain()
				var pause := Signatures.impact_pause(kind, 1)
				if pause > 0.0:  # 14.3: peça congelada antes da reação, só no Bateu
					await _pace(pause)
				if not skipping:
					board.art_hit(kind, ev["id"])
				await _pace(STEP)
			"move", "pull":
				_play_sounds(EventFx.sound_of(ev))
				var e: Dictionary = board.enemy(ev["id"])
				_floater(EventFx.text_for(ev), Vector2(ev["to"]), kind, str(turns[i]), int(ev.get("dmg", 0)))
				if not skipping:
					board.art_react(kind, ev["id"])
				if kind == "pull" and board.uses_art():
					_bend = float(Signatures.trail(str(turns[i])).get("bend", 0.0))
				await _slide_wait(e, Vector2(ev["from"]), Vector2(ev["to"]))
				if kind == "pull":
					await _pace(STEP * 0.6)  # o "Puxou!" sobe antes do "Splash!" na mesma casa
			"dirty", "fire_trail", "blaze":
				_play_sounds(EventFx.sound_of(ev))
				for c in ev["cells"]:
					if kind == "dirty":
						board.dirty_cells[c] = true
					elif kind == "fire_trail":  # RULES 4.12 item 13: fogo até o fim da resolução
						board.fire_cells[c] = true
					_floater(EventFx.text_for(ev), Vector2(c), kind, str(turns[i]), int(ev.get("dmg", 0)))
				await _pace(STEP * (0.6 if kind == "dirty" else 1.0))
			"pegadas":
				board.active_cell = ev["cell"]
				var none := (ev["cells"] as Array).is_empty()
				_floater("Sem pegadas!" if none else EventFx.text_for(ev), Vector2(ev["cell"]), kind, str(turns[i]), int(ev.get("dmg", 0)))
				if not skipping:
					board.art_pegadas(ev["cell"], ev["cells"])
				_sig_end = _chain_t + Signatures.duration("curupira", 1)
				await _pace(STEP)
			"abduct":  # RULES 4.13.12: raio sobre o abduzido (a peça só anda no `drop`)
				_play_sounds(EventFx.sound_of(ev))
				board.beam_cells = [ev["pos"]]
				board.beam_color = EventFx.of("abduct")["color"]
				_floater(EventFx.text_for(ev), _event_pos(ev), kind, str(turns[i]), int(ev.get("dmg", 0)))
				await _pace(STEP)
			"drop":
				var e: Dictionary = board.enemy(ev["id"])
				_floater(EventFx.text_for(ev), Vector2(ev["to"]), kind, str(turns[i]), int(ev.get("dmg", 0)))
				if not skipping:
					board.art_react(kind, ev["id"])
				await _slide_wait(e, Vector2(ev["from"]), Vector2(ev["to"]))
				await _pace(STEP * 0.6)
			"ricochet":
				_floater(EventFx.text_for(ev), Vector2(ev["cell"]), kind, str(turns[i]), int(ev.get("dmg", 0)))
				await _pace(STEP)
			"defeat":
				var e: Dictionary = board.enemy(ev["id"])
				e["alive"] = false
				_play_sounds(EventFx.sound_of(ev))
				board.shake = maxf(board.shake, shake_for(kind))
				_floater(EventFx.text_for(ev), e["vis"] + Vector2(0, 0.35), kind, str(turns[i]), int(ev.get("dmg", 0)))
				if not skipping:
					board.art_cut(ev["id"])  # 14.7 item 5: o voo sai de onde a reação deixou
				_fly(e)  # em paralelo (14.7)
				await _pace(Signatures.DEFEAT_WAIT)
			_:  # charm, shield, shield_block, shield_lost, splash, firm, gold e qualquer novo
				_play_sounds(EventFx.sound_of(ev))
				_floater(EventFx.text_for(ev), _event_pos(ev), kind, str(turns[i]), int(ev.get("dmg", 0)))
				if not skipping:
					board.art_effect(kind, _event_pos(ev))
					if ev.has("id"):
						board.art_react(kind, ev["id"])
				await _pace(STEP * (0.4 if kind.begins_with("shield") else 0.6 if kind in ["splash", "gold"] else 1.0))
	_events_done = true
	board.beam_cells = []
	board.active_cell = Vector2i(-1, -1)
	_set_turn("")
	if skipping:
		board.floaters = []
		board.combo_text = ""
		board.shake = 0.0
	board.queue_redraw()
	await _pace(Signatures.END_WAIT)


## Espera da cadeia (sempre por `_step`), somada ao relógio da cadeia.
func _pace(t: float) -> void:
	_chain_t += t
	await _step(t)


func _slide_wait(e: Dictionary, from: Vector2, to: Vector2) -> void:
	_chain_t += SLIDE_TIME
	await _slide(e, from, to)


## 14.7 item 3: duas assinaturas nunca se sobrepõem (só com arte, que é quem as desenha).
func _signature_lock() -> void:
	var left := _sig_end - _chain_t
	if left > 0.0001 and not skipping and board.uses_art():
		await _pace(left)


## Rastro disparado por um evento do guardião da vez (`ricochet`, `gold`, `fire_trail`).
func _event_trail(gid: String, ev: Dictionary) -> void:
	var tr := Signatures.trail(gid)
	if tr.get("on", "") == ev["kind"] and not bool(tr.get("peek", false)):
		board.art_trail(gid, NOWHERE, ev)


## Voo do `defeat` em paralelo com a cadeia; `_land_flights` espera os que estão no ar.
func _fly(e: Dictionary) -> void:
	_flying += 1
	await defeat_fly(e)
	_flying = maxi(0, _flying - 1)
	if _flying == 0:
		flights_landed.emit()


## 14.7 item 6: nenhum Resultado com voo no ar.
func _land_flights() -> void:
	while _flying > 0:
		await flights_landed


## CARTOES §5.4: guardião da vez; a mensagem diz "Agora: <n> · <Guardião>" quando muda.
func _set_turn(gid: String) -> void:
	if gid == turn_gid:
		return
	turn_gid = gid
	_set_msg(_turn_text(gid))
	_mark_hand()


func _turn_text(gid: String) -> String:
	if gid == "":
		return ""
	return "Agora: %s · %s" % [Rules.relative_order(level["hand"], gid), _gname(gid)]


## CARTOES §5.1: sobreviventes piscam (0,8 s em 1×) com o flutuante "<vida> de vida" em
## cima; `blink_ids` fica até o tabuleiro ser reiniciado. Quem espera é `_finale`.
func _blink_survivors(result: Dictionary) -> void:
	var left := DefeatText.survivors(result)
	var ids: Array = []
	for e: Dictionary in left:
		ids.append(int(e["id"]))
		var piece: Dictionary = board.enemy(int(e["id"]))
		if not piece.is_empty():
			_floater("%d de vida" % int(e["hp"]), piece["vis"] + Vector2(0, -0.3), "hit")
	board.blink(ids)


## `charmed`: veio `charm` (Boto) ou `abduct` (ET) logo depois do `act`. `next`: o evento
## seguinte; o rastro do Boto e do Boitatá sai dele (ESTILO_ARTE 14.2).
func _on_act(ev: Dictionary, charmed: bool, next: Dictionary = {}) -> void:
	var gid: String = ev["guardian"]
	board.beam_cells = ev["cells"]
	board.beam_color = _gcolor(gid)
	board.active_cell = ev["cell"]
	var row: Dictionary = Guardians.GUARDIANS[gid]
	var shout: String = row["shout"]
	if gid == "boitata":
		shout = "Sem trilha!" if (ev["cells"] as Array).is_empty() else shout
	if not skipping:
		board.art_act(gid, ev["cell"], ev["cells"], next)
		board.add_floater(shout, Vector2(ev["cell"]), _gcolor(gid).lightened(0.5), 34)
		if gid == "boto" and not charmed:
			board.add_floater("Ninguém perto!", Vector2(ev["cell"]) + Vector2(0, 0.4), EventFx.of("charm")["color"], 26)  # RULES 4.7 item 8
		if gid == "et_varginha" and not charmed:
			board.add_floater("Ninguém perto!", Vector2(ev["cell"]) + Vector2(0, 0.4), EventFx.of("abduct")["color"], 26)  # RULES 4.13.12
	board.queue_redraw()
	_sig_end = _chain_t + Signatures.duration(gid, 1)
	await _pace(Signatures.ACT_WAIT)
	if gid == "batatao" and not (ev["cells"] as Array).is_empty():
		_chain_t += BALL_STEP * (ev["cells"] as Array).size()
		await _roll_ball(ev["cell"], ev["cells"])


## P-ARTE + ESTILO_ARTE 14.6: no fim da cadeia, o pulo (vitória) ou o susto (derrota) dos
## guardiões começa junto com o pisca-pisca dos sobreviventes (`blink_from`, só campanha);
## uma espera só: CHEER_WAIT na vitória (o pulo segue por baixo do Resultado), BLINK_TIME
## na derrota com pisca, SCARE_TIME no susto sem pisca. Depois, nenhum voo no ar.
func _finale(win: bool, blink_from: Dictionary = {}) -> void:
	var t := 0.0
	if not skipping and board.uses_art():
		if win:
			board.art_cheer()
			t = Signatures.CHEER_WAIT
		elif board.art_scare():
			t = SCARE_TIME
	if not win and not blink_from.is_empty():
		_blink_survivors(blink_from)
		t = maxf(t, BoardScript.BLINK_TIME)
	if t > 0.0:
		await _step(t)
	await _land_flights()


func _event_pos(ev: Dictionary) -> Vector2:
	if ev.has("pos"):
		return Vector2(ev["pos"])
	if ev.has("id"):
		var e: Dictionary = board.enemy(ev["id"])
		if not e.is_empty():
			return e["vis"]
	return Vector2(ev.get("cell", Vector2i.ZERO))


## ESTILO_ARTE §15.4: cor do guardião da vez (`gid`) e tamanho pela faixa de dano (`dmg`);
## sem dano informado, o tamanho de hoje.
func _floater(text: String, cell: Vector2, kind: String, gid := "", dmg := 0) -> void:
	if skipping:
		return
	var fsize: int = EventFx.floater_size(kind, dmg) if dmg > 0 else int(EventFx.of(kind)["size"])
	board.add_floater(text, cell, EventFx.floater_color(kind, gid), fsize)
	board.queue_redraw()


func _step(t: float) -> void:
	if skipping:
		return
	await get_tree().create_timer(t).timeout


func _slide(e: Dictionary, from: Vector2, to: Vector2) -> void:
	var side := (to - from).normalized().orthogonal() * _bend  # Cobra: puxão em curva (14.2)
	_bend = 0.0
	if skipping:
		e["vis"] = to
		return
	var tw := create_tween()
	tw.tween_method(func(v: float): e["vis"] = from.lerp(to, v) + side * sin(PI * v); board.queue_redraw(), 0.0, 1.0, SLIDE_TIME)
	await tw.finished
	if skipping:
		e["vis"] = to


## P24: ponto (em casas) fora do grid 0..5 pela borda mais próxima da célula.
## Empate: cima, direita, baixo, esquerda.
func defeat_fly_target(cell: Vector2) -> Vector2:
	var last := float(Rules.SIZE - 1)
	var dists := [cell.y, last - cell.x, last - cell.y, cell.x]  # cima, direita, baixo, esquerda
	var best := 0
	for i in 4:
		if dists[i] < dists[best]:
			best = i
	match best:
		0: return Vector2(cell.x, -1.5)
		1: return Vector2(last + 1.5, cell.y)
		2: return Vector2(cell.x, last + 1.5)
	return Vector2(-1.5, cell.y)


## P24: o derrotado sobe, gira e sai pela borda mais próxima (~0,5 s em 1x). Só visual.
func defeat_fly(e: Dictionary) -> void:
	if skipping or instant:
		e["alpha"] = 0.0
		return
	var from: Vector2 = e["vis"]
	var to := defeat_fly_target(from)
	var tw := create_tween()
	tw.tween_method(func(v: float):
		e["vis"] = from.lerp(to, v) + Vector2(0, -0.4 * sin(v * PI))
		e["rot"] = v * TAU * 1.5
		e["alpha"] = 1.0 - maxf(0.0, v - 0.6) / 0.4
		board.queue_redraw(), 0.0, 1.0, 0.5)
	# Pular durante o voo: mata o tween e some na hora.
	while tw.is_valid() and tw.is_running():
		await get_tree().process_frame
		if skipping:
			tw.kill()
			break
	e["alpha"] = 0.0
	e["rot"] = 0.0


## P24: toca ids no Sfx; pulando a animação corta os sons da cadeia.
func _play_sounds(ids: Array) -> void:
	if skipping:
		return
	var sfx: Node = get_node_or_null("/root/Sfx")
	if sfx == null:
		return
	for id in ids:
		sfx.call("play", id)


## P24: som do resultado (vitória/derrota e uma estrela por estrela), mesmo pulando.
func _play_result_sounds(win: bool, stars: int) -> void:
	var sfx: Node = get_node_or_null("/root/Sfx")
	if sfx == null:
		return
	if not win:
		sfx.call("play", "derrota")
		return
	sfx.call("play", "vitoria")
	for i in stars:
		if i > 0 and not instant and not skipping:
			await get_tree().create_timer(0.25).timeout
		sfx.call("play", "estrela")


## Círculo laranja percorrendo as casas do caminho do Batatão (só visual).
func _roll_ball(start: Vector2i, cells: Array) -> void:
	if skipping:
		return
	board.ball_pos = Vector2(start)
	for c in cells:
		if skipping:
			break
		var tw := create_tween()
		tw.tween_method(func(v: Vector2): board.ball_pos = v; board.queue_redraw(), board.ball_pos, Vector2(c), BALL_STEP)
		await tw.finished
	board.ball_pos = Vector2(-9, -9)
	board.queue_redraw()


# ------------------------------------------------------------------ resultado

## Texto do "porquê" das estrelas na tela de resultado (RULES 7.6; PROGRESSAO §12).
## ★ devolve "" (o texto do ★ depende do modo e fica em _show_result).
static func result_why_text(stars: int, par: int) -> String:
	if stars == 3:
		return "Solução pura e enxuta!"
	if stars == 2:
		var noun := "guardião" if par == 1 else "guardiões"
		return "Solução pura. Dá para vencer com %d %s." % [par, noun]
	return ""


func _show_result(result: Dictionary, s: int) -> void:
	_play_result_sounds(result["win"], s)
	_fill_result(result, s)


## Painel de Resultado da campanha, do Treino e do sandbox (sem som; o passo a passo reabre).
func _fill_result(result: Dictionary, s: int) -> void:
	_last_result = result
	_last_stars = s
	_set_overlay_daily(false)
	_set_overlay_buttons("Tentar de novo", "Próxima fase", "Lista de fases")
	overlay.visible = true
	var info: Dictionary = app.chapter_info(int(level["book"]))
	if result["win"]:
		_set_title(Kit.stars_text(s))
		var why := result_why_text(s, int(level["par"]))
		if s < 2 and not app.testing():
			why = EVOLVED_TEXT
		elif s < 2:
			why = "Venceu com poder Nv%d. Tente no Nv1 para mais estrelas." % app.profile.test_power
		overlay_text.text = "%s\n%s\nCombo: %d golpes." % [info["win"], why, result["combo"]]
		if _records():
			overlay_text.text += "\n\n" + _reward_text(last_reward)
		elif app.is_sandbox(level_index):
			overlay_text.text += "\n\nSandbox: nada é salvo."
		elif not app.testing():
			overlay_text.text += "\n\nModo debug: progresso não salvo."
		overlay_next.visible = _has_next()
		if level_index == app.game_count - 1:
			overlay_text.text += "\n\nFim dos capítulos disponíveis. Obrigado por testar!"
		if _records():
			for line in _chapter_lines(last_reward.get("opened", [])):
				overlay_text.text += "\n" + line
	else:
		_set_title(DefeatText.title(result), "PanelWarn")  # CARTOES §5.1
		overlay_title.add_theme_font_size_override("font_size", DEFEAT_TITLE_SIZE)
		overlay_text.text = DefeatText.body(result)
		overlay_next.visible = false
		steps_btn.visible = true
	_mark_main_choice()


## Título do painel; com arte, uma nota em estrelas vira as três estrelas do kit.
func _set_title(text: String, variation := "PanelTitle") -> void:
	overlay_title.text = text
	overlay_title.theme_type_variation = variation
	TextStyles.apply(overlay_title, "title")  # §15.2: sempre, para não vazar da outra tela
	var stars := Kit.art_on() and text.replace("★", "").replace("☆", "") == ""
	if stars:
		Kit.set_stars(overlay_stars, text.count("★"))
	overlay_stars.visible = stars
	overlay_title.visible = not stars


## O botão dourado é o próximo passo: "Próxima" quando existe, senão tentar de novo.
func _mark_main_choice() -> void:
	overlay_next.theme_type_variation = Kit.PRIMARY
	retry_btn.theme_type_variation = &"" if overlay_next.visible else StringName(Kit.PRIMARY)


func _alive_count(result: Dictionary) -> int:
	var left := 0
	for e in result["enemies"]:
		if e["alive"]:
			left += 1
	return left


func _has_next() -> bool:
	var n := level_index + 1
	if n >= app.levels.size() or app.is_sandbox(n) != app.is_sandbox(level_index):
		return false
	return app.is_open(n)


func next_level() -> void:
	if infinite_mode:
		var n := int(level["n"]) + 1
		if _infinite_open(n):
			app.play_infinite(n)
		return
	if not _has_next():
		return
	app.play_level(level_index + 1)


func retry() -> void:
	app.telemetry.on_retry()
	overlay.visible = false
	_stop_steps()
	board.reset_enemies()
	_set_msg(enemy_summary(level["enemies"]))
	_refresh()


func _set_overlay_buttons(again: String, next: String, back: String) -> void:
	retry_btn.text = again
	overlay_next.text = next
	list_btn.text = back


## Alterna os botões do painel entre campanha e desafio (e o tamanho do título).
func _set_overlay_daily(on: bool) -> void:
	campaign_box.visible = not on
	steps_btn.visible = false
	daily_row.visible = on
	overlay_title.add_theme_font_size_override("font_size", 38 if on else 48)


## PROGRESSAO §17.4: capítulo aberto nesta vitória e estrelas que faltam para o próximo.
func _chapter_lines(opened: Array) -> Array:
	var lines: Array = []
	for b in opened:
		if int(app.chapter_key(b)["need"]) > 0:
			lines.append("Capítulo aberto: %s!" % app.chapter_info(b)["name"])
	var next := int(level["book"]) + 1
	if next >= app.game_chapter_count() or app.is_open(app.chapter_range(next)[0]):
		return lines
	var key: Dictionary = app.chapter_key(next)
	var missing := int(key["need"]) - int(key["have"])
	if missing > 0 and app.profile.stars.has(app.chapter_ids(next - 1).back()):
		lines.append("Faltam %d ★ em %s para abrir %s." % [
			missing, app.chapter_info(next - 1)["name"], app.chapter_info(next)["name"]])
	return lines


## PROGRESSAO §7: grava o resultado no perfil (só na Progressão) e salva.
func _record(result: Dictionary, s: int) -> Dictionary:
	var id: String = level["id"]
	var used := _placed_types()
	var prof: Profile = app.profile
	var level_result := {
		"id": id, "mode": Econ.MODE_PROGRESSION, "win": result["win"], "stars": s,
		"best_stars": int(prof.stars.get(id, 0)), "used": used,
		"gold": Econ.gold_count(result["events"]), "best_gold": int(prof.gold.get(id, 0)),
	}
	var next_id := ""
	var chapter_done := -1
	var n: int = app.game_count
	var last_of_book: bool = level_index == n - 1 or int(app.levels[level_index + 1]["book"]) != int(level["book"])
	if last_of_book:  # PROGRESSAO §17.3: o próximo capítulo abre por open_chapters
		chapter_done = int(level["book"])
	else:
		next_id = app.levels[level_index + 1]["id"]
	var ret := prof.record_result(level_result, next_id, chapter_done)
	ret["opened"] = app.open_due_chapters()
	app.save()
	return ret


func _placed_types() -> Array:
	return board.placements.map(func(p): return p["type"])


## PROGRESSAO §12 e §22.7: "+20 moedas · +2 fragmentos (Caramelo, Saci)", uma linha por
## desbloqueio e uma por guardião que já pode subir de estrela.
func _reward_text(r: Dictionary) -> String:
	var parts: Array = []
	var coins := int(r.get("coins", 0))
	if coins > 0:
		parts.append("+%d moedas" % coins)
	var frags: Dictionary = r.get("fragments", {})
	if not frags.is_empty():
		var names: Array = []
		var amount := 0
		for gid in frags:
			names.append(_gname(gid))
			amount = int(frags[gid])
		parts.append("+%d %s (%s)" % [amount, "fragmento" if amount == 1 else "fragmentos", ", ".join(names)])
	var hints := int(r.get("hints", 0))
	if hints > 0:
		parts.append("+%d dica" % hints)  # PROGRESSAO §12: dica de capítulo no fim da linha
	var lines: Array = [" · ".join(parts) if not parts.is_empty() else "Sem recompensa nova."]
	var unlocked: Array = r.get("unlocked", [])
	for gid in unlocked:
		var row: Dictionary = Guardians.GUARDIANS[gid]
		lines.append("%s %s!" % [row["name"], "desbloqueada" if row["article"] == "a" else "desbloqueado"])
	lines.append_array(_star_ready_lines(frags))
	return "\n".join(lines)


## PROGRESSAO §22.7 item 3: só quando os fragmentos desta recompensa cruzaram o custo.
func _star_ready_lines(gained: Dictionary) -> Array:
	var lines: Array = []
	for gid in Econ.visible_guardians():
		if not gained.has(gid):
			continue
		var gd: Dictionary = app.profile.guardians[gid]
		var stars := int(gd["stars"])
		var cost := Econ.star_cost(stars)
		var have := int(gd["fragments"])
		if bool(gd["unlocked"]) and cost > 0 and have >= cost and have - int(gained[gid]) < cost:
			lines.append("%s pode subir para %s!" % [_gname(gid), Econ.tier_name(stars + 1)])
	return lines


# ------------------------------------------------------------------ passo a passo

## CARTOES §5.3: fecha o painel, volta o tabuleiro ao início e mostra a MESMA lista de
## eventos da derrota, um por toque. Não resolve de novo nem grava nada.
func start_steps() -> void:
	if _last_result.is_empty() or busy:
		return
	overlay.visible = false
	_step_events = _last_result["events"]
	_step_names = DefeatText.enemy_names(level)
	_step_chain = EventFx.chain_indices(_step_events)
	_step_turns = EventFx.turns(_step_events)
	step_index = 0
	stepping = true
	turn_gid = ""
	board.reset_enemies()
	board.resolving = true  # sem prévia nem arrasto; pegadas como na resolução
	_set_msg("0/%d · Antes de resolver." % _step_events.size())
	_refresh()


## Aplica um evento, sem tween, som nem tremor.
func next_step() -> void:
	if not stepping or step_index >= _step_events.size():
		return
	var ev: Dictionary = _step_events[step_index]
	board.step_arrow = {}
	board.clear_chain()
	_apply_step_event(ev)
	if step_index in _step_chain:
		board.show_chain(true)
	turn_gid = str(_step_turns[step_index])
	step_index += 1
	_set_msg("%d/%d · %s" % [step_index, _step_events.size(), DefeatText.step_text(ev, _step_names)])
	_refresh()


## Reabre o mesmo painel de derrota (sem som e sem telemetria), com o tabuleiro no fim.
func show_step_result() -> void:
	if not stepping:
		return
	while step_index < _step_events.size():
		_apply_step_event(_step_events[step_index])
		step_index += 1
	_stop_steps()
	board.resolved = true
	board.blink(_blink_ids(_last_result))
	_fill_result(_last_result, _last_stars)
	overlay.visible = true
	_refresh()


func _stop_steps() -> void:
	if not stepping:
		return
	stepping = false
	turn_gid = ""
	board.resolving = false
	board.step_arrow = {}
	board.clear_chain()
	board.beam_cells = []
	board.active_cell = Vector2i(-1, -1)
	board.ball_pos = Vector2(NOWHERE)


func _blink_ids(result: Dictionary) -> Array:
	var ids: Array = []
	for e: Dictionary in DefeatText.survivors(result):
		ids.append(int(e["id"]))
	return ids


## Estado que a animação deixaria depois de `ev` (vida, casa, derrota, rio sujo, fogo, vez).
func _apply_step_event(ev: Dictionary) -> void:
	var kind := str(ev["kind"])
	var e: Dictionary = board.enemy(int(ev["id"])) if ev.has("id") else {}
	match kind:
		"act":
			board.active_cell = ev["cell"]
			board.beam_cells = ev["cells"]
			board.beam_color = _gcolor(str(ev["guardian"]))
			board.ball_pos = Vector2(NOWHERE)
		"ricochet":  # a bola do Batatão fica na casa onde girou (RULES 4.4)
			board.ball_pos = Vector2(ev["cell"])
		"pegadas":
			board.active_cell = ev["cell"]
			board.beam_cells = []
		"hit", "drown", "bump", "tonto", "burn":
			e["hp"] = ev["hp"]
		"move", "pull", "drop":
			e["vis"] = Vector2(ev["to"])
			board.step_arrow = {"from": ev["from"], "to": ev["to"]}
			board.step_arrow_color = EventFx.of(kind)["color"]
		"dirty":
			for c in ev["cells"]:
				board.dirty_cells[c] = true
		"fire_trail":
			for c in ev["cells"]:
				board.fire_cells[c] = true
		"abduct":
			board.beam_cells = [ev["pos"]]
			board.beam_color = EventFx.of("abduct")["color"]
		"defeat":
			e["alive"] = false
			e["alpha"] = 0.0
	board.queue_redraw()


# ------------------------------------------------------------------ desafio do dia

## DESAFIO §7: make_result -> record_attempt -> salva ANTES da animação -> anima.
func _resolve_daily() -> void:
	_begin_anim()
	var result: Dictionary = Daily.make_result(level, board.placements)
	daily_attempt = Daily.record_attempt(app.profile, daily_date, result)
	app.save()
	board.reset_enemies()
	await _animate(result["events"])
	await _finale(result["win"])
	_end_anim()
	app.telemetry.on_result(bool(result["win"]), int(result["stars"]) if result["win"] else 0, result["enemies"])
	_show_daily_result(result)


func _show_daily_result(result: Dictionary) -> void:
	_play_result_sounds(result["win"], int(result.get("stars", 0)))
	_set_overlay_daily(true)
	var n := DailyCalendar.challenge_number(daily_date)
	var lines: Array = []
	if result["win"]:
		var s := int(result["stars"])
		_set_title(Kit.stars_text(s))
		lines.append("Desafio #%d vencido!" % n)
	else:
		var alive: Array = result["alive"]
		_set_title("Invadiram a vila!", "PanelWarn")
		lines.append("Sobrou %d invasor(es) de pé." % alive.size())
	lines.append("Combo: %d golpes." % int(result["combo"]))
	if int(daily_attempt.get("coins", 0)) > 0:
		lines.append(_reward_text(daily_attempt))
	lines.append("Sequência: %d · Melhor: %d" % [Daily.current_streak(app.profile, daily_date), app.profile.best_streak])
	overlay_text.text = "\n".join(lines)
	overlay.visible = true


func copy_daily() -> void:
	var entry: Dictionary = app.profile.daily.get(daily_date, {})
	if entry.is_empty():
		return
	DisplayServer.clipboard_set(str(entry["text"]))
	if not overlay_text.text.ends_with("Resultado copiado!"):
		overlay_text.text += "\n\nResultado copiado!"


# ------------------------------------------------------------------ modo infinito

## PROGRESSAO §16.3: a vitória é gravada e salva ANTES da animação; derrota não muda nada.
## Nunca chama record_result: a campanha não muda.
func _resolve_infinite() -> void:
	_begin_anim()
	var pw: Variant = _resolve_power()
	var result := Rules.resolve(level, board.placements, pw)
	var used: int = board.placements.size()
	var s := Rules.stars(result["win"], Econ.power_in_use(pw, board.placements), used, level["par"])
	last_reward = {}
	if result["win"]:
		last_reward = Infinite.record_win(app.profile, int(level["n"]), s, _placed_types())
		app.save()
	board.reset_enemies()
	await _animate(result["events"])
	await _finale(result["win"])
	_end_anim()
	app.telemetry.on_result(bool(result["win"]), s if result["win"] else 0, result["enemies"])
	_show_infinite_result(result, s)


## A fase n existe no bloco e está liberada (INFINITO §6).
func _infinite_open(n: int) -> bool:
	return n <= Infinite.total() and Infinite.lock_message(app.profile, n, app.chapter_last_ids()) == ""


func _show_infinite_result(result: Dictionary, s: int) -> void:
	_play_result_sounds(result["win"], s)
	_set_overlay_daily(false)
	var win: bool = result["win"]
	_set_overlay_buttons("Jogar de novo" if win else "Tentar de novo", "Próxima", "Voltar")
	if win:
		_set_title(Kit.stars_text(s))
	else:
		_set_title("Invadiram a vila!", "PanelWarn")
	overlay_next.visible = win and _infinite_open(int(level["n"]) + 1)
	_mark_main_choice()
	if win:
		overlay_text.text = "\n".join(_infinite_win_lines(s))
	else:
		overlay_text.text = "Sobrou %d invasor(es) de pé." % _alive_count(result)
	overlay.visible = true


## PROGRESSAO §16.3: só estas linhas, nesta ordem, cada uma só se valer.
func _infinite_win_lines(s: int) -> Array:
	var n := int(level["n"])
	var first := bool(last_reward.get("first", false))
	var lines: Array = ["Fase %d vencida!" % n]
	if first:
		lines.append(_reward_text(last_reward))
	if s == 1:
		lines.append(EVOLVED_TEXT)
	if n == Infinite.total():
		if first:
			lines.append("Você venceu as %d fases do Infinito!" % Infinite.total())
	elif not _infinite_open(n + 1):
		lines.append(Infinite.lock_message(app.profile, n + 1, app.chapter_last_ids()))
	return lines
