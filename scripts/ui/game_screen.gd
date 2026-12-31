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
const Cosmetics = preload("res://scripts/live/cosmetics.gd")
const WinStyles = preload("res://scripts/ui/win_styles.gd")
const EventFx = preload("res://scripts/ui/event_fx.gd")
const Actions = preload("res://scripts/rules/actions.gd")
const HintExamples = preload("res://scripts/ui/hint_examples.gd")
const HintPanel = preload("res://scripts/ui/hint_panel.gd")
const Cards = preload("res://scripts/ui/cards.gd")
const Token = preload("res://scripts/ui/token.gd")
const DefeatText = preload("res://scripts/ui/defeat_text.gd")
const Signatures = preload("res://scripts/ui/signatures.gd")
const TextStyles = preload("res://scripts/ui/text_styles.gd")
const GoalStrip = preload("res://scripts/ui/goal_strip.gd")
const ResultFx = preload("res://scripts/ui/result_fx.gd")
const Haptics = preload("res://scripts/ui/haptics.gd")
const Terrain = preload("res://scripts/data/terrain.gd")
const FirstGuide = preload("res://scripts/ui/first_guide.gd")
const BalloonLayout = preload("res://scripts/ui/balloon_layout.gd")

const STEP := Signatures.STEP  # ESTILO_ARTE 14.7 (era 0,32)
const SLIDE_TIME := 0.14
const BALL_STEP := 0.07  # bola do Batatão, por casa
const NOWHERE := Vector2i(-9, -9)
const SCARE_TIME := 0.5  # derrota: o susto aparece antes de o Resultado escurecer a tela
const EVOLVED_TEXT := "Venceu com guardião evoluído. Desligue a evolução para mais estrelas."
const ET_WAIT_TEXT := "Toque numa casa para o ET soltar."
const DIR_NAMES := ["cima", "a direita", "baixo", "a esquerda"]
const PREVIEW_TEXT := "Prévia: só este guardião, sem os outros."
const PREVIEW_HELPED := "Prévia: este guardião com quem ajuda ele."  # Caipora ou Boi-bumbá no tabuleiro
const POWER_WARN_TEXT := "Com evoluído: vale no máximo ★."  # CARTOES §5.6
## ESTILO_ARTE §15.5: plaquinha do nome na ficha da mão (com arte).
const PLATE_RECT := Rect2(6, 84, 128, 30)
const PLATE_WOOD := Color("#7E5536")
const PLATE_SIZE := 22
const PLATE_MIN_SIZE := 18
const DEFEAT_TITLE_SIZE := 40  # CARTOES §5.1: só na derrota da campanha
const GOAL_SHRINK := 0.2  # CARTOES §7.2: encolher até a faixa
const STRIP_FONT := 20
const NEXT_FONT := 34    # CARTOES §7.11: Próxima fase, o botão principal da vitória
const NEXT_HEIGHT := 100.0
const SEPIA := Color("#3A2A20")
## P54: partículas da vitória. Cor por capítulo (índice = book): piso do capítulo; o resto, dourado.
const CHAPTER_TILES := [".", ".", "~", "="]
const DEFAULT_GOLD := Color(1.0, 0.80, 0.22)  # barra de estrelas (chapter_art)
const WIN_PARTICLES := 48
const WIN_PARTICLES_LIFE := 1.0
const DOT_SIZE := 64  # textura da bolinha do confete (P68)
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
var _fresh := ""             # CARTOES §4.1: recém-posicionado; o toque nele ainda gira
var _hint_out := ""          # CARTOES §4.1: a Dica mandou tirar este; o toque nele devolve
var _hint_used := false  # houve dica nesta fase (missão "sem dica")
var _win_look := ""      # enfeite da festa da vitória em uso
var tall_spacer: Control     # CARTOES §7.7.1: desce faixa e grade em tela alta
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
var band: PanelContainer      # CARTOES §7.1: faixa de ícones do objetivo
var band_strip: HBoxContainer
var goal_parts: Array = []    # último GoalStrip.parts desenhado
var _strip_key := ""
var goal_popup: PanelContainer  # CARTOES §7.2: texto completo do objetivo
var _goal_auto := false        # aberto sozinho ao abrir a fase (fecha encolhendo até a faixa)
var card_bubble: PanelContainer  # CARTOES §7.3: cartão e prévia do guardião tocado
var card_bubble_side := ""     # CARTOES §7.7: "lower" ou "upper"; "" fechado
var card_bubble_compact := false  # sem a linha da prévia (só quando falta altura)
var goal_popup_side := ""      # idem, para o balão do objetivo
var goal_popup_compact := false   # sem o band_label (a faixa de ícones já resume)
var msg_plate: PanelContainer  # placa do msg_label: o balão nunca a cobre
var _placing := false          # _place_balloons em andamento (resized dispara de novo)
var coins_chip: PanelContainer
var hand_bar: PanelContainer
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
var result_row: HBoxContainer  # CARTOES §7.11: Tentar de novo (e Trilha ou Ver passo a passo)
var daily_row: HBoxContainer
var hint_panel: HintPanel
## CARTOES §7.5: Resultado animado da vitória.
var result_fx: Control
var result_anim_running := false
var result_anim_t := 0.0
var result_stars_landed := 0
var result_coins_label: Label
var result_coins_shown := 0
var reward_minis: HBoxContainer
var result_frags_shown: Dictionary = {}
var _result_chip: PanelContainer
var _fx_stars := 0
var _fx_amount := 0
var _fx_frags: Dictionary = {}
var _fx_line: Dictionary = {}
var _fx_pieces: Array = []     # [estrelas, moedas, fragmentos] que voam no result_fx
var _fx_mini_labels: Dictionary = {}  # gid -> Label "+k"
var _fx_minis: Dictionary = {}        # gid -> coluna da miniatura
var _was_skipping := false     # "Pular animação" (ou instant) valia nesta resolução
var win_particles: CPUParticles2D  # P54: estouro de confete da vitória (só com arte)

# P67 (CARTOES §12): guia da primeira partida. Só desenho; nada vai para o perfil.
var guide_touched := false     # tocou a ficha do Caramelo (select); zera ao abrir a fase e em Limpar
var guide_layer: Control       # por cima de tudo, ignora o toque
var guide_t := 0.0             # segundos desde a última troca de passo (só apresentação)
var _guide_last := ""
var _guide_tween: Tween
var guide_step: String:
	get:
		return _guide_step()
var guide_cells: Array:
	get:
		return FirstGuide.cells(level, board.placements) if _guide_step() != "" else []


const COL_GAP := 8
const TALL_BASE_H := 1280.0  # CARTOES §7.7.1: altura lógica da tela base
const TALL_RATIO := 0.25     # parte da sobra de altura que vai para cima da faixa


func setup(main: Control) -> void:
	app = main
	var col := Kit.frame(self, COL_GAP, 0.5)
	_build_backdrop()
	_build_top(col)
	_build_tall_spacer(col)
	_build_band(col)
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
	_build_balloons()
	_build_overlay()
	_build_hint_panel()
	band.item_rect_changed.connect(_place_balloons)
	board.item_rect_changed.connect(_place_balloons)
	hand_bar.item_rect_changed.connect(_place_balloons)
	msg_plate.item_rect_changed.connect(_place_balloons)
	_build_guide()


## CARTOES §7.7.1: espaço entre o cabeçalho e a faixa em tela mais alta que a base. Na base
## fica escondido: controle invisível não ocupa lugar nem separação na coluna.
func _build_tall_spacer(col: VBoxContainer) -> void:
	tall_spacer = Control.new()
	tall_spacer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tall_spacer.visible = false
	col.add_child(tall_spacer)
	resized.connect(_fit_tall)


## Só depende da altura da tela: balão, mensagem e linha de Poder não mexem a grade.
func _fit_tall() -> void:
	var h := tall_shift(size.y) - COL_GAP  # a separação da coluna faz parte da descida
	tall_spacer.custom_minimum_size = Vector2(0, maxf(0.0, h))
	tall_spacer.visible = h >= 0.0


## Quanto a faixa e a grade descem, em px lógicos.
static func tall_shift(screen_h: float) -> float:
	return floorf(maxf(0.0, screen_h - TALL_BASE_H) * TALL_RATIO)


## Mensagem da jogada embaixo do tabuleiro (CARTOES §7.3: o cartão e a prévia vão ao balão).
func _build_texts(col: VBoxContainer) -> void:
	msg_plate = Kit.panel("Plate")
	msg_label = Kit.label("", 24, "MsgLabel")
	msg_label.custom_minimum_size = Vector2(0, 34)
	msg_plate.add_child(msg_label)
	col.add_child(msg_plate)


## CARTOES §7.2/§7.3: os dois balões, fora da coluna (não empurram o tabuleiro) e sem pegar
## o toque (ele passa para o que está embaixo).
func _build_balloons() -> void:
	goal_popup = _balloon()
	band_label = Kit.label("", 20, "CardText")
	hint_label = Kit.label("", 22, "CardText")
	_balloon_box(goal_popup, [band_label, hint_label])
	card_bubble = _balloon()
	preview_label = Kit.label("", 18, "CardNote")
	card_label = Kit.label("", 22, "CardText")
	_balloon_box(card_bubble, [preview_label, card_label])


func _balloon() -> PanelContainer:
	var p := PanelContainer.new()
	p.visible = false
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.resized.connect(_place_balloons)
	p.minimum_size_changed.connect(_refit_balloons)
	add_child(p)
	return p


func _balloon_box(p: PanelContainer, labels: Array) -> void:
	var box := VBoxContainer.new()
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_theme_constant_override("separation", 4)
	for l in labels:
		var label: Label = l
		label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		label.resized.connect(_refit_balloons)  # largura nova = altura nova
		box.add_child(label)
	p.add_child(box)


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
	coins_chip = box[0]
	coins_label = box[1]
	coins_chip.custom_minimum_size = Vector2(124, 0)
	top.add_child(coins_chip)
	col.add_child(top)


## RULES 6.3 + CARTOES §7.1: faixa do período (Dia/Noite) com os ícones do objetivo; o toque
## abre o balão do objetivo.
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
	band.custom_minimum_size = Vector2(0, 38)
	band.mouse_filter = Control.MOUSE_FILTER_STOP
	band.gui_input.connect(_on_band_input)
	band_strip = HBoxContainer.new()
	band_strip.alignment = BoxContainer.ALIGNMENT_CENTER
	band_strip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	band_strip.add_theme_constant_override("separation", 10)
	band.add_child(band_strip)
	col.add_child(band)


## Mão com N guardiões em fichas de duas linhas (ordem e nome curto): até 4 cabem em
## 720 px de largura; acima disso, rolagem horizontal com a barra visível.
func _build_hand(col: VBoxContainer) -> void:
	hand_scroll = ScrollContainer.new()
	hand_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	hand_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	hand_bar = Kit.panel("HandBar")
	hand_bar.add_child(hand_scroll)
	col.add_child(hand_bar)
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
	reward_minis = HBoxContainer.new()  # CARTOES §7.5: uma miniatura por guardião com fragmento
	reward_minis.alignment = BoxContainer.ALIGNMENT_CENTER
	reward_minis.mouse_filter = Control.MOUSE_FILTER_IGNORE
	reward_minis.add_theme_constant_override("separation", 24)
	reward_minis.visible = false
	box.add_child(reward_minis)
	campaign_box = VBoxContainer.new()
	campaign_box.add_theme_constant_override("separation", 12)
	# CARTOES §7.11 (P68): "Próxima fase" sozinha na 1ª linha; Tentar de novo e Trilha embaixo.
	overlay_next = Kit.button("Próxima fase", next_level, NEXT_FONT)
	overlay_next.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	overlay_next.custom_minimum_size.y = NEXT_HEIGHT
	campaign_box.add_child(overlay_next)
	result_row = HBoxContainer.new()
	result_row.add_theme_constant_override("separation", 12)
	retry_btn = Kit.button("Tentar de novo", retry, 26)
	retry_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	Kit.icon(retry_btn, "icone_tentar_de_novo")
	steps_btn = Kit.button("Ver passo a passo", start_steps, 26)
	steps_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	steps_btn.visible = false
	result_row.add_child(retry_btn)
	result_row.add_child(steps_btn)
	campaign_box.add_child(result_row)
	list_btn = Kit.button("Lista de fases", func(): app.go_back(), 26)
	list_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	Kit.icon(list_btn, "icone_voltar")
	campaign_box.add_child(list_btn)
	box.add_child(campaign_box)
	daily_row = HBoxContainer.new()  # DESAFIO §7: sem Tentar de novo e sem Próxima
	daily_row.add_theme_constant_override("separation", 12)
	copy_btn = Kit.button("Copiar resultado", copy_daily, 26)
	copy_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	copy_btn.theme_type_variation = Kit.PRIMARY
	Kit.icon(copy_btn, "icone_compartilhar")
	if app.can_share():
		copy_btn.text = "Compartilhar"
	var back := Kit.button("Voltar", func(): app.go_back(), 26)
	back.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	Kit.icon(back, "icone_voltar")
	daily_row.add_child(copy_btn)
	daily_row.add_child(back)
	daily_row.visible = false
	box.add_child(daily_row)
	_build_result_fx()


## CARTOES §7.5: camada por cima do painel, onde voam as peças; engole o toque só enquanto anima.
## Irmã logo acima do overlay (o painel só tem painéis com textura) e visível junto com ele.
func _build_result_fx() -> void:
	result_fx = Control.new()
	result_fx.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	result_fx.mouse_filter = Control.MOUSE_FILTER_IGNORE
	result_fx.visible = false
	result_fx.gui_input.connect(_on_result_fx_input)
	add_child(result_fx)
	overlay.visibility_changed.connect(func(): result_fx.visible = overlay.visible)
	var chip_box := Kit.coins_box(22)
	_result_chip = chip_box[0]
	result_coins_label = chip_box[1]
	_result_chip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_result_chip.visible = false
	result_fx.add_child(_result_chip)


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
	_auto_open_goal()


func start_infinite(lv: Dictionary) -> void:
	infinite_mode = true
	daily_mode = false
	daily_saved = false
	_show_level(lv)
	app.telemetry.open_level("inf-%04d" % int(lv["n"]))
	title_label.text = "Infinito · Fase %d" % int(lv["n"])
	TextStyles.sync_gradient(title_label)
	_auto_open_goal()


func start_daily(date_str: String, lv: Dictionary) -> void:
	infinite_mode = false
	daily_mode = true
	daily_saved = false
	daily_date = date_str
	daily_attempt = {}
	_show_level(lv)
	app.telemetry.open_level(date_str)
	_daily_title(lv)
	_auto_open_goal()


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
	_clear_result_fx()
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
	lines.append(combo_text(int(entry.get("combo", 0))))
	lines.append("Sequência: %d · Melhor: %d" % [Daily.current_streak(app.profile, daily_date), app.profile.best_streak])
	lines.append("Volte amanhã para um desafio novo.")
	return "\n".join(lines)


func _daily_title(lv: Dictionary) -> void:
	var wd: String = DailyCalendar.WEEKDAY_NAMES[int(lv["weekday"])]
	title_label.text = "Desafio do Dia · #%d\n%s %s" % [int(lv["n"]), wd, Daily.br_date(daily_date)]
	TextStyles.sync_gradient(title_label)


func leave() -> void:
	_guide_stop()
	app.telemetry.leave()
	_duck(false)  # P38: sair no meio da resolução não deixa a música abaixada
	_cancel_hand_drag()
	_stop_steps()
	board.blink_ids = []  # CARTOES §5.1: ao sair, nada pisca
	if result_anim_running:  # CARTOES §7.5: nada fica no ar e as estrelas que faltavam não tocam
		_finish_result_fx()
	_free_win_particles()
	_close_balloons()
	overlay.visible = false
	hint_panel.close()
	daily_mode = false
	daily_saved = false
	infinite_mode = false


## Parte comum a campanha, desafio e Infinito: tabuleiro, dica, faixa do período, mão.
func _show_level(lv: Dictionary) -> void:
	level = lv
	_set_audio_scene()
	_clear_result_fx()
	_close_balloons()
	overlay.visible = false
	_stop_steps()
	hint_panel.close()
	_cancel_hand_drag()
	_fit_tall()  # o `resized` pode ter vindo antes do setup
	board.art_enabled = app.settings.arte
	board.set_level(level)
	_show_backdrop()
	board.show_reach = app.settings.show_reach
	board.hint = {}
	selected = ""
	_set_aiming("")
	hint_label.text = level["hint"]
	hint_label.visible = hint_label.text != ""  # CARTOES §7.2: sem dica, só a linha 1
	TextStyles.apply(title_label, "title")  # §15.3: a arte pode ter mudado
	card_label.text = ""
	guide_touched = false
	_fresh = ""
	_hint_out = ""
	_hint_used = false
	_apply_looks()
	speed = app.settings.speed
	_set_msg(enemy_summary(level["enemies"]))
	_rebuild_hand()
	_apply_mode_ui()
	_refresh()


## Enfeites em uso (MONETIZACAO §3): só aparência. Sem loja, o padrão do jogo.
func _apply_looks() -> void:
	var live: LiveState = app.profile.live
	var on: bool = app.live_on()
	board.frame_tint = Cosmetics.color(live.using("moldura")) if on else Color.WHITE
	_win_look = live.using("vitoria") if on else ""


## P38: música e ambiente do modo (campanha por capítulo; Desafio e Infinito provisórios).
func _set_audio_scene() -> void:
	var sfx: Node = get_node_or_null("/root/Sfx")
	if sfx == null:
		return
	if infinite_mode:
		sfx.call("set_scene", "infinito")
	elif daily_mode or daily_saved:
		sfx.call("set_scene", "desafio")
	else:
		sfx.call("set_scene", "campanha", int(level.get("book", 1)))


func _play_voice(gid: String) -> void:
	if skipping:
		return
	var sfx: Node = get_node_or_null("/root/Sfx")
	if sfx != null:
		sfx.call("play_voice", gid)


## P38: música e ambiente abaixam durante a resolução e voltam no fim.
func _duck(on: bool) -> void:
	var sfx: Node = get_node_or_null("/root/Sfx")
	if sfx != null:
		sfx.call("duck", on)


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
	evo_row.visible = shows_evo_row(testing, _daily_any(), app.profile.guardians, level["hand"])
	for i in power_buttons.size():
		var b: Button = power_buttons[i]
		b.set_pressed_no_signal(i + 1 == app.profile.test_power)
	evo_btn.text = "Evolução: ligada" if app.profile.evolution else "Evolução: desligada"
	hint_btn.visible = not _daily_any()


## CARTOES §7.9 (P68): a linha de Evolução e Poder só aparece quando algum guardião da mão tem
## Nível > 1 (até lá o botão não muda nada). Provisório: o P43b troca o botão.
## P68: plural em um lugar só (n negativo vale 0).
static func count_text(n: int, zero: String, one: String, many: String) -> String:
	if n <= 0:
		return zero
	if n == 1:
		return one
	return many % n


static func combo_text(n: int) -> String:
	return count_text(n, "Combo: nenhum golpe.", "Combo: 1 golpe.", "Combo: %d golpes.")


static func left_text(n: int) -> String:
	return count_text(n, "Nenhum invasor de pé.", "Sobrou 1 invasor de pé.", "Sobraram %d invasores de pé.")


static func shows_evo_row(testing: bool, daily: bool, guardians: Dictionary, hand: Array) -> bool:
	if testing or daily:
		return false
	for gid in hand:
		var row: Dictionary = guardians.get(gid, {})
		if int(row.get("level", 1)) > 1:
			return true
	return false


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
	var s := 0
	var mode := GoalStrip.MODE_DAILY
	if _daily_any():
		band_label.text = "%s · Poder 1 para todos · uma tentativa · %s" % [period, goal]
	else:
		var records: Dictionary = app.profile.inf_stars if infinite_mode else app.profile.stars
		s = int(records.get(level["id"], 0))
		band_label.text = "%s · Recorde %s · %s no Poder 1" % [period, Kit.stars_text(s), goal]
		mode = GoalStrip.MODE_INFINITE if infinite_mode else GoalStrip.MODE_CAMPAIGN
	_draw_strip(GoalStrip.parts(period, par, mode, s))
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
	preview_label.text = (PREVIEW_HELPED if board.preview_helped() else PREVIEW_TEXT) if board.previewing() and not board.preview.is_empty() else ""
	preview_label.visible = preview_label.text != "" and not card_bubble_compact  # CARTOES 7.7: compacto sem a linha da prévia
	board.queue_redraw()
	_guide_sync()


# ------------------------------------------------------------------ faixa e balões (CARTOES §7)

## Redesenha a faixa só quando os itens (ou a arte) mudam.
func _draw_strip(parts: Array) -> void:
	goal_parts = parts
	var key := "%s|%s" % [str(parts), Kit.art_on()]
	if key == _strip_key:
		return
	_strip_key = key
	for c in band_strip.get_children():
		band_strip.remove_child(c)
		c.queue_free()
	for i in parts.size():
		var part: Dictionary = parts[i]
		var kind := str(part["kind"])
		if i > 0 and GoalStrip.dot_before(kind):
			band_strip.add_child(_strip_text("·"))
		band_strip.add_child(_strip_item(part))


func _strip_item(part: Dictionary) -> Control:
	match str(part["kind"]):
		"record":
			if not Kit.art_on():
				return _strip_text(Kit.stars_text(int(part["stars"])))
			var row := Kit.stars_row(24, 2)
			Kit.set_stars(row, int(part["stars"]))
			return row
		"guardians":
			var box := HBoxContainer.new()
			box.mouse_filter = Control.MOUSE_FILTER_IGNORE
			box.add_theme_constant_override("separation", 2)
			box.add_child(_ring_icon(28))
			box.add_child(_strip_text(str(part["text"])))
			return box
		"more":
			return _more_icon(26, str(part["text"]))
	return _strip_text(str(part["text"]))


func _strip_text(t: String) -> Label:
	var l := Kit.label(t, STRIP_FONT, "", false)
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l


## Aro de guardião sem sigla, desenhado por código (CARTOES §7.1).
func _ring_icon(side: float) -> Control:
	var c := Control.new()
	c.custom_minimum_size = Vector2(side, side)
	c.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var center := Vector2(side, side) / 2.0 + Vector2(0, side * 0.08)
	var r := side * 0.36
	c.draw.connect(func(): Token.paw(c, center, r))
	return c


## Círculo creme com "?": diz "toque aqui".
func _more_icon(side: float, t: String) -> Control:
	var c := Control.new()
	c.custom_minimum_size = Vector2(side, side)
	c.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var center := Vector2(side, side) / 2.0
	c.draw.connect(func():
		c.draw_circle(center, side / 2.0, SEPIA)
		c.draw_circle(center, side / 2.0 - 2.0, Token.CREAM))
	var l := Kit.label(t, STRIP_FONT, "", false)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.add_theme_color_override("font_color", SEPIA)
	l.add_theme_constant_override("outline_size", 0)
	l.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	l.grow_horizontal = Control.GROW_DIRECTION_BOTH  # a linha da fonte passa de 26: cresce por igual
	l.grow_vertical = Control.GROW_DIRECTION_BOTH
	c.add_child(l)
	return c


func _on_band_input(event: InputEvent) -> void:
	var press: bool = (event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT) \
			or (event is InputEventScreenTouch and event.pressed)
	if press:
		open_goal()
		band.accept_event()


## Pergaminho com arte; sem arte, o painel liso do tema.
func _balloon_style(p: PanelContainer) -> void:
	p.theme_type_variation = &"CardPanel" if Kit.art_on() else &""
	# CARTOES §7.7: margem de cima e de baixo = PAD_Y, numa cópia só deste balão (o tema não muda)
	p.remove_theme_stylebox_override("panel")
	var base: StyleBox = p.get_theme_stylebox("panel")
	if base != null:
		var sb: StyleBox = base.duplicate()
		sb.content_margin_top = BalloonLayout.PAD_Y
		sb.content_margin_bottom = BalloonLayout.PAD_Y
		p.add_theme_stylebox_override("panel", sb)


func _auto_open_goal() -> void:
	open_goal()
	_goal_auto = goal_popup.visible


## CARTOES §7.2: abre o texto completo do objetivo (fora da resolução e do passo a passo).
func open_goal() -> void:
	if _locked() or overlay.visible:
		return
	close_card()
	_goal_auto = false
	_balloon_style(goal_popup)
	goal_popup.visible = true
	_fit_balloon(goal_popup)


## Fecha o balão do objetivo; o aberto sozinho encolhe até a faixa (só visual).
func close_goal(animate := true) -> void:
	if not goal_popup.visible:
		return
	goal_popup.visible = false
	goal_popup_side = ""
	goal_popup_compact = false
	if animate and _goal_auto and is_inside_tree() and not instant:
		_shrink_ghost()
	_goal_auto = false


func _shrink_ghost() -> void:
	var ghost: PanelContainer = goal_popup.duplicate()
	ghost.visible = true
	ghost.mouse_filter = Control.MOUSE_FILTER_IGNORE
	# a cópia nasce sem largura: o texto com quebra ficaria alto (684x1479). Fixa a largura de cada
	# Label na do original para o fantasma ter o mesmo tamanho do balão.
	var src_labels := _balloon_labels(goal_popup)
	var ghost_labels := _balloon_labels(ghost)
	for k in mini(src_labels.size(), ghost_labels.size()):
		var src: Control = src_labels[k]
		var dst: Control = ghost_labels[k]
		dst.custom_minimum_size = Vector2(src.size.x, 0)
	add_child(ghost)
	ghost.position = goal_popup.position
	ghost.size = goal_popup.size
	ghost.pivot_offset = ghost.size / 2.0
	var band_center := band.get_global_rect().get_center() - get_global_rect().position
	var to := band_center - ghost.size / 2.0
	var tw := ghost.create_tween().set_parallel(true).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.tween_property(ghost, "scale", Vector2(0.3, 0.3), GOAL_SHRINK)
	tw.tween_property(ghost, "modulate:a", 0.0, GOAL_SHRINK)
	tw.tween_property(ghost, "position", to, GOAL_SHRINK)
	tw.chain().tween_callback(ghost.queue_free)


## CARTOES §7.3: cartão (e prévia) do guardião do toque, colado nele.
func open_card(gid: String) -> void:
	if _locked() or overlay.visible or gid == "":
		return
	card_label.text = Cards.text_of(gid)
	preview_label.visible = preview_label.text != ""
	if card_label.text == "" and preview_label.text == "":
		return
	close_goal()
	_balloon_style(card_bubble)
	card_bubble.visible = true
	_fit_balloon(card_bubble)


## Só esconde: o texto do último cartão fica (CARTOES §4).
func close_card() -> void:
	card_bubble.visible = false
	card_bubble_side = ""
	card_bubble_compact = false


func _close_balloons() -> void:
	close_goal(false)
	close_card()


## Largura e altura do balão a partir do conteúdo. A Label com quebra só sabe a altura depois
## de ter a largura, por isso a largura vai direto nela (a tela pode ainda não ter layout).
func _fit_balloon(p: PanelContainer) -> void:
	var w := _balloon_width()
	p.custom_minimum_size = Vector2(w, 0)
	var inner := w - p.get_theme_stylebox("panel").get_minimum_size().x
	for l in _balloon_labels(p):
		var label: Label = l
		label.size = Vector2(inner, 0)
		label.size = Vector2(inner, 0)  # 2ª vez: altura mínima já na largura nova
	_refit_balloons()


func _balloon_width() -> float:
	return get_viewport_rect().size.x - 2.0 * Kit.MARGIN


func _balloon_labels(p: PanelContainer) -> Array:
	return p.get_child(0).get_children() if p.get_child_count() > 0 else []


## Encolhe/estica cada balão aberto até o tamanho do conteúdo e recoloca.
func _refit_balloons() -> void:
	if _placing or goal_popup == null or card_bubble == null:
		return
	_placing = true
	for b in [goal_popup, card_bubble]:
		var p: PanelContainer = b
		if p.visible and p.size != p.get_combined_minimum_size():
			p.reset_size()
	_placing = false
	_place_balloons()


## CARTOES §7.7: cada balão aberto vai para a faixa entre o tabuleiro e a placa da mensagem
## (lower) ou, se não couber, acima da grade (upper); sem altura, perde a linha de cima.
func _place_balloons() -> void:
	if _placing or goal_popup == null or card_bubble == null:
		return
	_placing = true
	if goal_popup.visible:
		var r := _place_one(goal_popup, band_label, true)
		goal_popup_side = r["side"]
		goal_popup_compact = r["compact"]
	if card_bubble.visible:
		var r := _place_one(card_bubble, preview_label, preview_label.text != "")
		card_bubble_side = r["side"]
		card_bubble_compact = r["compact"]
	_placing = false


## Mede o balão inteiro e sem a linha de cima, pergunta ao BalloonLayout e aplica.
func _place_one(p: PanelContainer, top: Label, has_top: bool) -> Dictionary:
	top.visible = has_top
	if msg_plate.size.x < _balloon_width() * 0.5:  # layout ainda não resolvido (tela recém-montada): nada a medir
		p.reset_size()
		return {"side": "lower", "compact": false}
	p.reset_size()
	var full_h := p.get_combined_minimum_size().y
	top.visible = false
	p.reset_size()
	var compact_h := p.get_combined_minimum_size().y if has_top else full_h
	var r := BalloonLayout.place(full_h, compact_h, board_rect(), msg_plate.get_global_rect().position.y,
			get_global_rect().position.y + Kit.MARGIN)
	var compact: bool = r["compact"] and has_top
	top.visible = has_top and not compact
	p.reset_size()
	p.position = Vector2(Kit.MARGIN, float(r["y"]) - get_global_rect().position.y)
	return {"side": r["side"], "compact": compact}


## CARTOES §7.4: as 36 casas, em coordenadas globais (a moldura fica de fora).
func board_rect() -> Rect2:
	var cs: float = board.cell_size()
	return Rect2(board.global_position + board.origin(), Vector2(cs, cs) * float(Rules.SIZE))


func _cell_global(c: Vector2i) -> Rect2:
	var cs: float = board.cell_size()
	return Rect2(board.get_global_rect().position + board.origin() + Vector2(c) * cs, Vector2(cs, cs))


## CARTOES §7.3: todo toque fecha o balão do guardião e, fora da faixa, o do objetivo. Não
## consome o toque. Com o Resultado aberto, nada (ele tem o próprio toque).
func screen_pressed(pos: Vector2) -> void:
	if overlay.visible:
		return
	if goal_popup.visible and not band.get_global_rect().has_point(pos):
		close_goal()
	close_card()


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
	_fresh = ""  # escolheu na mão: o toque no posicionado volta a devolver
	guide_touched = true  # §12.3: só o botão da mão chama select
	_show_card(gtype)
	_set_aiming("")  # escolher outro guardião da mão cancela a escolha do alvo (o ET fica sem alvo)
	_refresh()
	open_card(gtype)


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
		elif _turns_on_tap(str(p["type"])):
			p["dir"] = (p["dir"] + 1) % 4
			_set_msg(_gname(p["type"]) + " virou para " + DIR_NAMES[p["dir"]] + ".")
			_clear_hint_if_followed(p)
			_show_preview(p)
		else:
			board.placements.remove_at(here)
			if _fresh == p["type"]:
				_fresh = ""
			_hint_out = ""
			_set_msg("%s voltou para a mão." % _gname(p["type"]))
			selected = p["type"]
			_show_preview({})
		_refresh()
		open_card(str(p["type"]))
		return
	if selected == "":
		_set_msg("Escolha um guardião embaixo.", true)
		return
	_place_selected(c)


## CARTOES §4.1: o toque num posicionado gira (true) ou devolve para a mão (false).
func _turns_on_tap(gid: String) -> bool:
	return _is_directional(gid) and _hint_out != gid and (selected == gid or _fresh == gid)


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
	_fresh = selected
	_hint_out = ""
	_set_msg(_placed_text(p))
	_clear_hint_if_followed(p)
	_show_preview(p)
	if Rules.is_targeted(selected):
		_set_aiming(selected)
	# seleciona o próximo guardião ainda fora do grid
	var placed: String = p["type"]
	for gtype in hand_buttons:
		if placement_index(gtype) < 0:
			selected = gtype
			break
	_refresh()
	open_card(placed)  # CARTOES §7.3: o posicionado, não o próximo selecionado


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
		_hint_out = ""
		selected = p["type"]
		_set_aiming("")
		_set_msg("%s voltou para a mão." % _gname(p["type"]))
		_show_preview({})
		_refresh()
		open_card(str(p["type"]))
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
	open_card(str(p["type"]))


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
	_fresh = str(p["type"])
	_hint_out = ""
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
	open_card(str(p["type"]))


## Fichas da mão: apertar começa um possível arrasto (só vale se o ajuste estiver ligado).
func _hand_down(gid: String) -> void:
	if app.settings.arrastar and not _locked():
		_hand_drag = gid
		_hand_drag_start = get_global_mouse_position()


func _cancel_hand_drag() -> void:
	_hand_drag = ""
	board.drag_ghost = ""


## Com `emulate_mouse_from_touch` ligado (padrão no Android), cada toque já chega também como
## InputEventMouseButton: tratar o ScreenTouch faria `screen_pressed` rodar duas vezes e fechar
## o balão que o `cell_tapped` (no apertar) acabou de abrir. Só sem a emulação o toque conta.
func _touch_makes_mouse() -> bool:
	return bool(ProjectSettings.get_setting("input_devices/pointing/emulate_mouse_from_touch", true))


func _input(event: InputEvent) -> void:
	if not is_visible_in_tree():
		return
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		screen_pressed(get_global_mouse_position())  # CARTOES §7.3: sem consumir o toque
	elif event is InputEventScreenTouch and event.pressed and not _touch_makes_mouse():
		screen_pressed(get_canvas_transform().affine_inverse() * (event as InputEventScreenTouch).position)
	if _hand_drag == "":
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
		var on_board: bool = board.get_global_rect().has_point(get_global_mouse_position())
		if on_board and (get_global_mouse_position() - _hand_drag_start).length() >= BoardScript.DRAG_MIN_PX:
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
	if gid == "boi_bumba":  # RULES 4.16.16
		extra = " Na diagonal dele, golpe +1."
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
	_close_balloons()
	guide_touched = false
	_fresh = ""
	_hint_out = ""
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
	if _locked():
		return
	_close_balloons()
	if overlay.visible or hint_panel.visible or _daily_any():
		return
	var id: String = level["id"]
	var example := _hint_example(id)
	if example.is_empty():
		_set_msg("Sem dica para esta fase.", true)
		return
	var target := _hint_target(example)
	var blocker := _hint_blocker(example, target)
	_hint_out = blocker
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
	_hint_used = true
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
	_close_balloons()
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
	if app.is_guest(level_index):  # PROGRESSAO §27: abertas pelas estrelas, não por `liberadas`
		return app.is_open(level_index) and app.guests_unlocked()
	return app.profile.liberadas.has(level["id"])


func _begin_anim() -> void:
	_duck(true)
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
	_duck(false)
	busy = false
	_was_skipping = skipping  # CARTOES §7.5: o Resultado abre no estado final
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


## P54: vibração do evento (só `bump` e `defeat` estão na tabela); nada pulando ou em `instant`.
func _pulse(kind: String) -> void:
	if not skipping and not instant:
		Haptics.pulse(kind, app.settings)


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
		var opens_turn: bool = kind == "act" or EventFx.PASSIVE_TURN.has(kind)
		if opens_turn:
			await _signature_lock()
		_set_turn(str(turns[i]))
		if not skipping and not opens_turn:
			_event_trail(str(turns[i]), ev)
		match kind:
			"act":
				_play_sounds(EventFx.sound_of(ev))
				_play_voice(str(ev["guardian"]))
				var next: Dictionary = events[i + 1] if i + 1 < events.size() else {}
				await _on_act(ev, str(next.get("kind", "")) in EventFx.TARGET_EVENT.values(), next)
			"hit", "drown", "bump", "tonto", "burn":
				combo += 1
				_play_sounds(EventFx.sound_of(ev))
				if combo >= 2:
					_play_sounds(["combo"])
				var e: Dictionary = board.enemy(ev["id"])
				e["hp"] = ev["hp"]
				_floater(EventFx.text_for(ev), e["vis"], kind, str(turns[i]), int(ev.get("dmg", 0)))
				board.shake = maxf(board.shake, shake_for(kind))
				_pulse(kind)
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
					# "Trilha em chamas!" é mais largo que a casa: um só, no meio do trecho, sem se sobrepor
					if kind != "blaze":
						_floater(EventFx.text_for(ev), Vector2(c), kind, str(turns[i]), int(ev.get("dmg", 0)))
				if kind == "blaze" and not (ev["cells"] as Array).is_empty():
					var mid := Vector2(ev["cells"][ev["cells"].size() / 2])
					_floater(EventFx.text_for(ev), mid, kind, str(turns[i]), int(ev.get("dmg", 0)))
				await _pace(STEP * (0.6 if kind == "dirty" else 1.0))
			"pegadas":
				_play_voice("curupira")
				board.active_cell = ev["cell"]
				var none := (ev["cells"] as Array).is_empty()
				_floater("Sem pegadas!" if none else EventFx.text_for(ev), Vector2(ev["cell"]), kind, str(turns[i]), int(ev.get("dmg", 0)))
				if not skipping:
					board.art_pegadas(ev["cell"], ev["cells"])
				_sig_end = _chain_t + Signatures.duration("curupira", 1)
				await _pace(STEP)
			"mark", "dance":  # Caipora e Boi-bumbá, passivos (RULES 4.15.13 e 4.16.16)
				var gid := str(turns[i])
				var row: Dictionary = Guardians.GUARDIANS[gid]
				board.active_cell = ev["cell"]
				var hit_cells: Array = board.apply_guest_event(ev)
				var here := Vector2(ev["cell"])
				if hit_cells.is_empty():
					_floater(EventFx.NOBODY_TEXT[kind], here, kind, gid)
				else:
					if kind == "dance":
						_floater(str(row["shout"]), here, kind, gid)
					for c in hit_cells:
						_floater(EventFx.text_for(ev), Vector2(c), kind, gid)
				if not skipping:
					board.art_passive(gid, ev["cell"], hit_cells)
				_sig_end = _chain_t + Signatures.duration(gid, 1)
				await _pace(STEP)
			"frog":  # RULES 4.14.13: o selo de sapo fica até o fim da resolução
				_play_sounds(EventFx.sound_of(ev))
				board.apply_guest_event(ev)
				_floater(EventFx.text_for(ev), _event_pos(ev), kind, str(turns[i]))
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
				_pulse(kind)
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


## `charmed`: veio `charm` (Boto), `abduct` (ET) ou `frog` (Cuca) logo depois do `act`. `next`: o evento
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
		if EventFx.TARGET_EVENT.has(gid) and not charmed:  # RULES 4.7 item 8, 4.13.12 e 4.14.13
			var wanted := str(EventFx.TARGET_EVENT[gid])
			board.add_floater(EventFx.NOBODY_TEXT[wanted], Vector2(ev["cell"]) + Vector2(0, 0.4), EventFx.of(wanted)["color"], 26)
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
	var anim := _result_animates(result["win"])
	_play_result_sounds(result["win"], 0 if anim else s)  # §7.5: animado, `estrela` no pouso
	_fill_result(result, s)
	var coins := 0
	var frags: Dictionary = {}
	if _records():
		coins = int(last_reward.get("coins", 0))
		frags = last_reward.get("fragments", {})
	_start_result_fx(result["win"], s, coins, frags, anim)


## Painel de Resultado da campanha, do Treino e do sandbox (sem som; o passo a passo reabre).
func _fill_result(result: Dictionary, s: int) -> void:
	_last_result = result
	_last_stars = s
	_set_overlay_daily(false)
	var book := int(level["book"])
	var in_trail: bool = book >= 1 and book < app.game_chapter_count()  # PROGRESSAO §23.1
	_set_overlay_buttons("Tentar de novo", "Próxima fase", "Trilha" if in_trail else "Convidados" if app.is_guest(level_index) else "Lista de fases")
	overlay.visible = true
	var info: Dictionary = app.chapter_info(int(level["book"]))
	if result["win"]:
		_set_title(Kit.stars_text(s))
		var why := result_why_text(s, int(level["par"]))
		if s < 2 and not app.testing():
			why = EVOLVED_TEXT
		elif s < 2:
			why = "Venceu com poder Nv%d. Tente no Nv1 para mais estrelas." % app.profile.test_power
		overlay_text.text = "%s\n%s\n%s" % [info["win"], why, combo_text(int(result["combo"]))]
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
	_mark_main_choice(result["win"])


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
func _mark_main_choice(win := false) -> void:
	overlay_next.theme_type_variation = Kit.PRIMARY
	retry_btn.theme_type_variation = &"" if overlay_next.visible else StringName(Kit.PRIMARY)
	# CARTOES §7.11: na vitória, Tentar de novo e Trilha dividem a linha; na derrota a Trilha desce
	var target: Control = result_row if win else campaign_box
	if list_btn.get_parent() != target:
		list_btn.get_parent().remove_child(list_btn)
		target.add_child(list_btn)


func _alive_count(result: Dictionary) -> int:
	var left := 0
	for e in result["enemies"]:
		if e["alive"]:
			left += 1
	return left


func _has_next() -> bool:
	var n := level_index + 1
	if n >= app.levels.size() or app.is_sandbox(n) != app.is_sandbox(level_index) \
			or app.is_guest(n) != app.is_guest(level_index):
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
	_clear_result_fx()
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
	var last_of_book: bool = level_index >= n - 1 or int(app.levels[level_index + 1]["book"]) != int(level["book"])
	if app.is_guest(level_index):  # não abre capítulo nem entra em `liberadas`
		pass
	elif last_of_book:  # PROGRESSAO §17.3: o próximo capítulo abre por open_chapters
		chapter_done = int(level["book"])
	else:
		next_id = app.levels[level_index + 1]["id"]
	var ret := prof.record_result(level_result, next_id, chapter_done)
	# PROGRESSAO §23.5: só a 1ª vitória de uma fase de capítulo faz o token andar na trilha
	if bool(result["win"]) and int(level_result["best_stars"]) == 0 and int(level["book"]) >= 1 \
			and not app.is_guest(level_index):
		app.trail_walk_from = id
	ret["opened"] = app.open_due_chapters()
	_report_live("fase", result, s, int(level_result["best_stars"]) == 0, ret)
	app.save()
	return ret


## Passe e missões (main.on_stage_result): `first_win` = primeira vitória desta fase. `reward` é o que
## a fase deu: com a trilha premium, os fragmentos dobram e o painel mostra o total.
func _report_live(kind: String, result: Dictionary, s: int, first_win: bool, reward: Dictionary) -> void:
	var events: Array = result["events"]
	var extra: Dictionary = app.on_stage_result({
		"kind": kind, "win": bool(result["win"]), "stars": s, "used": _placed_types(),
		"defeated": events.filter(func(ev): return ev["kind"] == "defeat").size(),
		"chains": EventFx.chain_indices(events).size(), "hint": _hint_used,
		"first_win": first_win and bool(result["win"]), "fragments": reward.get("fragments", {}),
	})
	var more: Dictionary = extra.get("fragments", {})
	if more.is_empty():
		return
	var total: Dictionary = (reward["fragments"] as Dictionary).duplicate()
	for gid in more:
		total[gid] = int(total[gid]) + int(more[gid])
	reward["fragments"] = total
	reward["unlocked"] = (reward.get("unlocked", []) as Array) + (extra["unlocked"] as Array)
	reward["doubled"] = true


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
		parts.append("+%d %s (%s)%s" % [amount, "fragmento" if amount == 1 else "fragmentos", ", ".join(names),
			", em dobro" if bool(r.get("doubled", false)) else ""])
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
	_close_balloons()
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
		"mark", "dance":
			board.active_cell = ev["cell"]
			board.beam_cells = []
			board.apply_guest_event(ev)
		"frog":
			board.apply_guest_event(ev)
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
	_report_live("desafio", result, int(result["stars"]), true, daily_attempt)
	app.save()
	board.reset_enemies()
	await _animate(result["events"])
	await _finale(result["win"])
	_end_anim()
	app.telemetry.on_result(bool(result["win"]), int(result["stars"]) if result["win"] else 0, result["enemies"])
	_show_daily_result(result)


func _show_daily_result(result: Dictionary) -> void:
	var anim := _result_animates(result["win"])
	_play_result_sounds(result["win"], 0 if anim else int(result.get("stars", 0)))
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
		lines.append(left_text(alive.size()))
	lines.append(combo_text(int(result["combo"])))
	if int(daily_attempt.get("coins", 0)) > 0:
		lines.append(_reward_text(daily_attempt))
	lines.append("Sequência: %d · Melhor: %d" % [Daily.current_streak(app.profile, daily_date), app.profile.best_streak])
	overlay_text.text = "\n".join(lines)
	overlay.visible = true
	var frags: Variant = daily_attempt.get("fragments", {})
	_start_result_fx(result["win"], int(result.get("stars", 0)), int(daily_attempt.get("coins", 0)),
		frags if frags is Dictionary else {}, anim)


func copy_daily() -> void:
	var entry: Dictionary = app.profile.daily.get(daily_date, {})
	if entry.is_empty():
		return
	DisplayServer.clipboard_set(str(entry["text"]))  # sempre: é a reserva se a folha não abrir
	if app.can_share() and app.share_text(str(entry["text"])):
		return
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
	_report_live("infinito", result, s, bool(last_reward.get("first", false)), last_reward)
	if result["win"] or app.live_on():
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
	var anim := _result_animates(result["win"])
	_play_result_sounds(result["win"], 0 if anim else s)
	_set_overlay_daily(false)
	var win: bool = result["win"]
	_set_overlay_buttons("Jogar de novo" if win else "Tentar de novo", "Próxima", "Voltar")
	if win:
		_set_title(Kit.stars_text(s))
	else:
		_set_title("Invadiram a vila!", "PanelWarn")
	overlay_next.visible = win and _infinite_open(int(level["n"]) + 1)
	_mark_main_choice(win)
	if win:
		overlay_text.text = "\n".join(_infinite_win_lines(s))
	else:
		overlay_text.text = left_text(_alive_count(result))
	overlay.visible = true
	var first := bool(last_reward.get("first", false))
	var frags: Variant = last_reward.get("fragments", {})
	_start_result_fx(win, s, int(last_reward.get("coins", 0)) if first else 0,
		frags if frags is Dictionary else {}, anim)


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


# ------------------------------------------------------------------ resultado animado (CARTOES §7.5)

## Anima só a vitória, com arte, sem `instant` e sem "Pular animação" nesta resolução.
func _result_animates(win: bool) -> bool:
	return win and Kit.art_on() and not instant and not _was_skipping


func _process(delta: float) -> void:
	if result_anim_running:
		advance_result(delta)


# ------------------------------------------------------------------ guia da primeira partida (P67)

func _build_guide() -> void:
	guide_layer = Control.new()
	guide_layer.name = "GuideLayer"
	guide_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	guide_layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	guide_layer.draw.connect(_draw_guide)
	add_child(guide_layer)


func _guide_context() -> String:
	if daily_saved:
		return "daily_saved"
	if daily_mode:
		return "daily"
	if infinite_mode:
		return "infinite"
	if app.is_sandbox(level_index):
		return "sandbox"
	return "treino" if int(level.get("book", 0)) < 1 else "campaign"


func _guide_step() -> String:
	if level.is_empty() or app == null or str(level.get("id", "")) != FirstGuide.LEVEL_ID:
		return ""
	var ids: Array = []
	for i in mini(app.game_count, app.levels.size()):
		var lv: Dictionary = app.levels[i]
		if int(lv["book"]) >= 1:
			ids.append(str(lv["id"]))
	var on := FirstGuide.active(str(level["id"]), _guide_context(), _testing(), app.profile.stars, ids)
	return FirstGuide.step(on, placement_index(FirstGuide.GID) >= 0, guide_touched)


## Retângulos globais que pulsam agora; [] quando nada pulsa (§12.3 e §12.5). Lê o estado na hora.
func guide_rects() -> Array:
	var s := _guide_step()
	if s == "" or busy or stepping or overlay.visible or hint_panel.visible:
		return []
	var out: Array = []
	match s:
		"hand":
			if hand_buttons.has(FirstGuide.GID):
				var b: Button = hand_buttons[FirstGuide.GID]
				out.append(b.get_global_rect().grow(4.0))
		"cells":
			if not board.hint.is_empty():
				return []
			for c in FirstGuide.cells(level, board.placements):
				var cr := _cell_global(c)
				out.append(cr.grow(-cr.size.x * 0.04))
		"board":
			var i := placement_index(FirstGuide.GID)
			if i >= 0:
				out.append(_cell_global(board.placements[i]["cell"]).grow(-4.0))
			out.append(resolve_btn.get_global_rect().grow(4.0))
	return out


## Um pulso por passo; o tempo só existe aqui, na apresentação (a decisão do guia é pura).
## Chamado por _refresh (toda troca de passo passa por ele) e por leave() (apaga).
func _guide_sync() -> void:
	if guide_layer == null or not is_inside_tree():
		return
	var s := _guide_step()
	if s == _guide_last:
		return
	_guide_last = s
	guide_t = 0.0
	if _guide_tween != null:
		_guide_tween.kill()
		_guide_tween = null
	if s != "":
		_guide_tween = create_tween().set_loops()
		_guide_tween.tween_method(_guide_tick, 0.0, FirstGuide.PERIOD, FirstGuide.PERIOD)
	guide_layer.queue_redraw()


func _guide_stop() -> void:
	_guide_last = ""
	if _guide_tween != null:
		_guide_tween.kill()
		_guide_tween = null
	if guide_layer != null:
		guide_layer.queue_redraw()


func _guide_tick(t: float) -> void:
	guide_t = t
	guide_layer.queue_redraw()


## Só contorno cor creme, sem preenchimento (§12.6).
func _draw_guide() -> void:
	var rects := guide_rects()
	if rects.is_empty():
		return
	var cells_step := _guide_step() == "cells"
	var a := FirstGuide.alpha(guide_t, FirstGuide.CELL_HIGH if cells_step else FirstGuide.HIGH)
	var color := Color(Token.CREAM, a)
	var origin := guide_layer.get_global_rect().position
	for r in rects:
		var rect: Rect2 = r
		guide_layer.draw_rect(Rect2(rect.position - origin, rect.size), color, false, 3.0 if cells_step else 4.0)


## Painel de vitória: estrelas, moedas (`coins` = o que o texto diz) e fragmentos. Sem `anim`,
## abre direto no estado final.
func _start_result_fx(win: bool, s: int, coins: int, frags: Dictionary, anim: bool) -> void:
	_clear_result_fx()
	if not win:
		return
	if not instant and not _was_skipping:
		Haptics.pulse("win", app.settings)
	if anim:
		_spawn_win_particles()
	var art := Kit.art_on()
	_fx_stars = s
	_fx_amount = maxi(0, coins)
	_fx_frags = frags.duplicate()
	if art:
		_build_minis()
	reward_minis.visible = art and not _fx_frags.is_empty()
	_result_chip.visible = art and _fx_amount > 0
	_place_result_chip()
	if not anim:
		_finish_result_fx()
		return
	_fx_line = ResultFx.timeline(s, _fx_amount, _fx_frags)
	result_anim_running = true
	result_anim_t = 0.0
	result_stars_landed = 0
	result_coins_shown = int(app.profile.coins) - _fx_amount
	result_coins_label.text = str(result_coins_shown)
	result_frags_shown = {}
	for gid in _fx_frags:
		result_frags_shown[gid] = 0
	Kit.set_stars(overlay_stars, 0)
	_spawn_pieces()
	result_fx.mouse_filter = Control.MOUSE_FILTER_STOP
	set_process(true)
	_draw_result_fx()


## Soma `dt` (segundos reais) × velocidade e desenha pela linha do tempo; no fim, estado final.
func advance_result(dt: float) -> void:
	if not result_anim_running:
		return
	result_anim_t += dt * float(speed)
	_draw_result_fx()
	if result_anim_t >= float(_fx_line["total"]):
		skip_result_anim()


## Pula para o estado final; as `estrela` que faltavam tocam na hora (total = estrelas).
func skip_result_anim() -> void:
	if not result_anim_running:
		return
	for i in maxi(0, _fx_stars - result_stars_landed):
		_sfx("estrela")
	_finish_result_fx()


func _finish_result_fx() -> void:
	result_anim_running = false
	set_process(false)
	result_fx.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_free_pieces()
	result_stars_landed = _fx_stars
	if Kit.art_on():
		Kit.set_stars(overlay_stars, _fx_stars)
	result_coins_shown = int(app.profile.coins)
	result_coins_label.text = str(result_coins_shown)
	result_frags_shown = _fx_frags.duplicate()
	for gid in _fx_mini_labels:
		(_fx_mini_labels[gid] as Label).text = "+%d" % int(_fx_frags.get(gid, 0))
	_reset_settle()


## Painel sem nada da animação (derrota, já jogado, abrir fase, tentar de novo).
func _clear_result_fx() -> void:
	_free_win_particles()
	result_anim_running = false
	set_process(false)
	result_anim_t = 0.0
	if result_fx == null:
		return
	result_fx.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_free_pieces()
	_reset_settle()
	_result_chip.visible = false
	for c in reward_minis.get_children():
		reward_minis.remove_child(c)
		c.queue_free()
	reward_minis.visible = false
	_fx_mini_labels = {}
	_fx_minis = {}
	_fx_stars = 0
	_fx_amount = 0
	_fx_frags = {}
	result_frags_shown = {}


## P54: cor das partículas da vitória pelo capítulo (`book`; -1 = Infinito e Desafio).
static func chapter_color(book: int) -> Color:
	if book < 0 or book >= CHAPTER_TILES.size():
		return DEFAULT_GOLD
	var c: Color = Terrain.TERRAIN[CHAPTER_TILES[book]]["color"]
	return c


## P54: um estouro só (one_shot) por cima do painel, saindo das estrelas; não cria espera.
func _spawn_win_particles() -> void:
	_free_win_particles()
	var p := CPUParticles2D.new()
	p.name = "WinParticles"
	p.one_shot = true
	p.amount = WIN_PARTICLES
	p.lifetime = WIN_PARTICLES_LIFE
	p.explosiveness = 0.9
	p.direction = Vector2.UP
	p.spread = 70.0
	p.gravity = Vector2(0, 900)
	p.initial_velocity_min = 380.0
	p.initial_velocity_max = 620.0
	# P68 (tarefa 9): bolinha macia em vez do quadrado chapado (sem textura, cada partícula era
	# um bloco serrilhado em 1080x2400). Tamanho em tela igual ao de antes: 6 a 12 px.
	p.texture = _dot_texture()
	p.scale_amount_min = 6.0 / DOT_SIZE
	p.scale_amount_max = 12.0 / DOT_SIZE
	p.color = chapter_color(int(level.get("book", -1)))
	var ramp := Gradient.new()  # some no fim em vez de sumir de repente
	ramp.set_color(0, Color.WHITE)
	ramp.set_color(1, Color(1, 1, 1, 0))
	p.color_ramp = ramp
	if _win_look != "":
		WinStyles.apply(p, str(Cosmetics.item(_win_look).get("style", "")), Cosmetics.color(_win_look), size.x)
	result_fx.add_child(p)
	p.position = overlay_stars.get_global_rect().get_center() - result_fx.get_global_rect().position
	if p.direction == Vector2.DOWN:  # chuva: cai do alto da tela inteira
		p.position = Vector2(size.x / 2.0, 0.0)
	p.finished.connect(p.queue_free)  # liberada sozinha quando o estouro acaba
	p.emitting = true
	win_particles = p


static var _dot_tex: GradientTexture2D

static func _dot_texture() -> Texture2D:
	if _dot_tex == null:
		var g := Gradient.new()
		g.offsets = PackedFloat32Array([0.0, 0.7, 1.0])
		g.colors = PackedColorArray([Color.WHITE, Color.WHITE, Color(1, 1, 1, 0)])
		_dot_tex = GradientTexture2D.new()
		_dot_tex.gradient = g
		_dot_tex.fill = GradientTexture2D.FILL_RADIAL
		_dot_tex.fill_from = Vector2(0.5, 0.5)
		_dot_tex.fill_to = Vector2(1.0, 0.5)
		_dot_tex.width = DOT_SIZE
		_dot_tex.height = DOT_SIZE
	return _dot_tex


func _free_win_particles() -> void:
	if win_particles != null and is_instance_valid(win_particles):
		win_particles.emitting = false
		if win_particles.get_parent() != null:
			win_particles.get_parent().remove_child(win_particles)
		win_particles.queue_free()
	win_particles = null


func _build_minis() -> void:
	for gid in _fx_frags:
		var col := VBoxContainer.new()
		col.mouse_filter = Control.MOUSE_FILTER_IGNORE
		col.add_theme_constant_override("separation", 2)
		var medal := Token.medal(str(gid), 64, Kit.portrait(str(gid)))
		medal.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		col.add_child(medal)
		var l := Kit.label("", 22, "PanelText", false)
		l.custom_minimum_size = Vector2(0, 30)
		col.add_child(l)
		reward_minis.add_child(col)
		_fx_mini_labels[gid] = l
		_fx_minis[gid] = medal


## O chip do Resultado fica no mesmo retângulo do chip de moedas do topo.
func _place_result_chip() -> void:
	var r := coins_chip.get_global_rect()
	_result_chip.custom_minimum_size = r.size
	_result_chip.position = r.position - result_fx.get_global_rect().position
	_result_chip.size = r.size


func _spawn_pieces() -> void:
	var stars: Array = []
	for i in _fx_stars:
		stars.append(_piece("ui_estrela_cheia", 116.0))
	var coins: Array = []
	for j in (_fx_line["coins"] as Array).size():
		coins.append(_piece("icone_moeda", 40.0))
	var frags: Array = []
	for k in (_fx_line["frags"] as Array).size():
		frags.append(_piece("icone_fragmento", 32.0))
	_fx_pieces = [stars, coins, frags]


func _piece(id: String, side: float) -> TextureRect:
	var t := Kit.image(id, Vector2(side, side))
	t.size = Vector2(side, side)
	t.pivot_offset = t.size / 2.0
	t.visible = false
	result_fx.add_child(t)
	return t


func _free_pieces() -> void:
	for list in _fx_pieces:
		for n in list:
			var piece: Node = n
			if is_instance_valid(piece):
				piece.get_parent().remove_child(piece)
				piece.queue_free()
	_fx_pieces = []


func _reset_settle() -> void:
	for c in overlay_stars.get_children():
		(c as Control).scale = Vector2.ONE
	_result_chip.scale = Vector2.ONE
	for gid in _fx_minis:
		(_fx_minis[gid] as Control).scale = Vector2.ONE


## Desenha tudo em `result_anim_t` (segundos de 1×): poses, pousos, contadores e assentar.
func _draw_result_fx() -> void:
	if _fx_pieces.is_empty():
		return
	var t := result_anim_t
	var fx_pos := result_fx.get_global_rect().position
	var from := overlay_stars.get_global_rect().get_center() - fx_pos
	_draw_stars(t, fx_pos)
	_draw_coins(t, from, fx_pos)
	_draw_frags(t, from, fx_pos)


func _draw_stars(t: float, fx_pos: Vector2) -> void:
	var line: Array = _fx_line["stars"]
	for i in line.size():
		var it: Dictionary = line[i]
		var piece: TextureRect = _fx_pieces[0][i]
		var slot: Control = overlay_stars.get_child(i)
		var land := float(it["land"])
		if t >= land:
			piece.visible = false
			if result_stars_landed <= i:
				result_stars_landed = i + 1
				Kit.set_stars(overlay_stars, i + 1)
				_sfx("estrela")
			_settle(slot, t - land)
			continue
		var start := float(it["start"])
		piece.visible = t >= start
		if not piece.visible:
			continue
		var pose := ResultFx.star_pose((t - start) / ResultFx.STAR_FALL)
		var center := slot.get_global_rect().get_center() - fx_pos
		piece.position = center - piece.size / 2.0 + Vector2(0, float(pose["offset_y"]))
		piece.rotation_degrees = float(pose["rot"])
		piece.scale = Vector2(float(pose["scale_x"]), float(pose["scale_y"]))
		piece.modulate = Color(0.8, 0.8, 0.8) if bool(pose["dark"]) else Color.WHITE


func _draw_coins(t: float, from: Vector2, fx_pos: Vector2) -> void:
	var line: Array = _fx_line["coins"]
	if line.is_empty():
		return
	var to := result_coins_label.get_global_rect().get_center() - fx_pos
	var landed := 0
	var last_land := -1.0
	for j in line.size():
		var it: Dictionary = line[j]
		var piece: TextureRect = _fx_pieces[1][j]
		if _fly_piece(piece, it, t, from, to, ResultFx.COIN_FLY):
			landed += 1
			last_land = float(it["land"])
	var before := int(app.profile.coins) - _fx_amount
	result_coins_shown = ResultFx.counter_at(before, _fx_amount, landed, line.size())
	result_coins_label.text = str(result_coins_shown)
	if last_land >= 0.0:
		_settle(_result_chip, t - last_land)


func _draw_frags(t: float, from: Vector2, fx_pos: Vector2) -> void:
	var line: Array = _fx_line["frags"]
	var counts := {}
	var last := {}
	for k in line.size():
		var it: Dictionary = line[k]
		var gid := str(it["gid"])
		var target: Control = _fx_minis.get(gid)
		var to := target.get_global_rect().get_center() - fx_pos if target != null else from
		if _fly_piece(_fx_pieces[2][k], it, t, from, to, ResultFx.FRAG_FLY):
			counts[gid] = int(counts.get(gid, 0)) + 1
			last[gid] = float(it["land"])
	for gid in _fx_frags:
		var n := int(counts.get(gid, 0))
		result_frags_shown[gid] = n
		if _fx_mini_labels.has(gid):
			(_fx_mini_labels[gid] as Label).text = "+%d" % n if n > 0 else ""
		if last.has(gid) and _fx_minis.has(gid):
			_settle(_fx_minis[gid], t - float(last[gid]))


## Voo em arco de uma moeda ou fragmento; true se já chegou.
func _fly_piece(piece: TextureRect, it: Dictionary, t: float, from: Vector2, to: Vector2, dur: float) -> bool:
	var start := float(it["start"])
	if t >= float(it["land"]):
		piece.visible = false
		return true
	piece.visible = t >= start
	if piece.visible:
		var u := (t - start) / dur
		var at := ResultFx.arc_point(from, to, ResultFx.ease_in_out(u))
		piece.position = at - piece.size / 2.0
		var k := lerpf(1.0, 0.7, clampf(u, 0.0, 1.0))
		piece.scale = Vector2(k, k)
	return false


## Assentar do pouso (BACK out em LAND_TIME).
func _settle(node: Control, since: float) -> void:
	node.pivot_offset = node.size / 2.0
	node.scale = ResultFx.settle_scale(since / ResultFx.LAND_TIME)


## Toque no Resultado enquanto anima: engolido, pula para o estado final.
func _on_result_fx_input(event: InputEvent) -> void:
	if not result_anim_running:
		return
	var press: bool = (event is InputEventMouseButton and event.pressed) \
			or (event is InputEventScreenTouch and event.pressed)
	if press:
		skip_result_anim()
		result_fx.accept_event()


func _sfx(id: String) -> void:
	var sfx: Node = get_node_or_null("/root/Sfx")
	if sfx != null:
		sfx.call("play", id)
