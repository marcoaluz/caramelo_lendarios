extends Control
## Tela principal do protótipo v0.1.

const Rules = preload("res://scripts/rules.gd")
const BoardScript = preload("res://scripts/board.gd")
const GuardiansScreen = preload("res://scripts/guardians_screen.gd")
const Econ = preload("res://scripts/progress/economy.gd")
const Daily = preload("res://scripts/daily/daily.gd")
const DailyCalendar = preload("res://scripts/daily/calendar.gd")

const Guardians = preload("res://scripts/data/guardians.gd")
const Enemies = preload("res://scripts/data/enemies.gd")
const STEP := 0.32
const TOP_FONT := 19  # barra do topo com 4 botões + moedas cabe em 720 px

var levels: Array = []
var level_index := 0
var level: Dictionary = {}
var selected := ""
var busy := false
## Perfil (PROGRESSAO §9). O playtest troca os caminhos antes de entrar na árvore.
var profile: Profile
var profile_path := Profile.DEFAULT_PATH
var legacy_path := Profile.LEGACY_PATH
var game_count := 0               # fases do jogo em `levels` (o playtest acrescenta o sandbox)
var last_reward: Dictionary = {}  # retorno de record_result da última resolução
## Desafio do Dia (DESAFIO §7). `today_override` só para o playtest (data fixa).
var today_override := ""
var daily_mode := false
var daily_date := ""
var daily_attempt: Dictionary = {}  # retorno de record_attempt da última tentativa

var board: Control
var title_label: Label
var stars_label: Label
var period_label: Label
var hint_label: Label
var msg_label: Label
var hand_box: GridContainer
var hand_buttons := {}
var power_buttons := []
var power_row: HBoxContainer
var evo_row: HBoxContainer
var evo_btn: Button
var hand_power_label: Label
var mode_buttons := {}
var coins_label: Label
var guardians_screen: Control
var prev_btn: Button
var next_btn: Button
var resolve_btn: Button
var clear_btn: Button
var overlay: Control
var overlay_title: Label
var overlay_text: Label
var overlay_next: Button
var campaign_row: HBoxContainer
var daily_row: HBoxContainer
var top_campaign: Array = []  # controles da barra do topo que somem no desafio


func _ready() -> void:
	levels = LevelLoader.load_game()
	game_count = levels.size()
	_build_theme()
	_build_ui()
	var startup_msg := _load_profile()
	_apply_mode_ui()
	_load_level(_last_open_index())
	if startup_msg != "":
		_set_msg(startup_msg, true)


# ------------------------------------------------------------------ interface

func _build_theme() -> void:
	var th := Theme.new()
	th.default_font_size = 28
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.20, 0.28, 0.18)
	sb.set_corner_radius_all(14)
	sb.content_margin_left = 14
	sb.content_margin_right = 14
	sb.content_margin_top = 10
	sb.content_margin_bottom = 10
	var sb_h := sb.duplicate()
	sb_h.bg_color = Color(0.27, 0.37, 0.24)
	var sb_p := sb.duplicate()
	sb_p.bg_color = Color(0.85, 0.55, 0.20)
	var sb_d := sb.duplicate()
	sb_d.bg_color = Color(0.16, 0.20, 0.15)
	th.set_stylebox("normal", "Button", sb)
	th.set_stylebox("hover", "Button", sb_h)
	th.set_stylebox("pressed", "Button", sb_p)
	th.set_stylebox("hover_pressed", "Button", sb_p)
	th.set_stylebox("disabled", "Button", sb_d)
	th.set_stylebox("focus", "Button", StyleBoxEmpty.new())
	th.set_color("font_color", "Button", Color(0.95, 0.95, 0.9))
	th.set_color("font_pressed_color", "Button", Color.WHITE)
	th.set_color("font_disabled_color", "Button", Color(0.5, 0.5, 0.5))
	th.set_color("font_color", "Label", Color(0.95, 0.95, 0.9))
	var panel := StyleBoxFlat.new()
	panel.bg_color = Color(0.08, 0.11, 0.07, 0.96)
	panel.set_corner_radius_all(22)
	panel.border_color = Color(0.85, 0.55, 0.20)
	panel.set_border_width_all(4)
	panel.content_margin_left = 30
	panel.content_margin_right = 30
	panel.content_margin_top = 26
	panel.content_margin_bottom = 26
	th.set_stylebox("panel", "PanelContainer", panel)
	theme = th


func _build_ui() -> void:
	var bg := ColorRect.new()
	bg.color = Color(0.105, 0.149, 0.098)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)

	var margin := MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	for side in ["left", "right", "top", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 20)
	add_child(margin)

	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 12)
	margin.add_child(col)

	# PROGRESSAO §12: seletor de modo, Guardiões e moedas
	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 6)
	var mgroup := ButtonGroup.new()
	for m in [[Econ.MODE_PROGRESSION, "Progressão"], [Econ.MODE_TEST, "Teste (Nv fixo)"]]:
		var mode_id: String = m[0]
		var mb := _button(m[1], func(): _set_mode(mode_id))
		mb.toggle_mode = true
		mb.button_group = mgroup
		mb.add_theme_font_size_override("font_size", TOP_FONT)
		mb.custom_minimum_size = Vector2(0, 52)
		mode_buttons[mode_id] = mb
		top_campaign.append(mb)
		top.add_child(mb)
	var gbtn := _button("Guardiões", _open_guardians)
	gbtn.add_theme_font_size_override("font_size", TOP_FONT)
	gbtn.custom_minimum_size = Vector2(0, 52)
	top.add_child(gbtn)
	var dbtn := _button("Desafio do Dia", _open_daily)  # DESAFIO §7
	dbtn.add_theme_font_size_override("font_size", TOP_FONT)
	dbtn.custom_minimum_size = Vector2(0, 52)
	top.add_child(dbtn)
	coins_label = Label.new()
	coins_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	coins_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	coins_label.add_theme_font_size_override("font_size", TOP_FONT)
	coins_label.add_theme_color_override("font_color", Color(1.0, 0.84, 0.2))
	top.add_child(coins_label)
	col.add_child(top)

	# cabeçalho
	var header := HBoxContainer.new()
	prev_btn = _button("◀", func(): _change_level(-1))
	next_btn = _button("▶", func(): _change_level(1))
	title_label = Label.new()
	title_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title_label.add_theme_font_size_override("font_size", 32)
	header.add_child(prev_btn)
	header.add_child(title_label)
	header.add_child(next_btn)
	col.add_child(header)

	stars_label = Label.new()
	stars_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	stars_label.add_theme_color_override("font_color", Color(1.0, 0.82, 0.25))
	col.add_child(stars_label)

	period_label = Label.new()  # RULES 6.3: faixa Dia/Noite
	period_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	period_label.add_theme_font_size_override("font_size", 22)
	col.add_child(period_label)

	hint_label = Label.new()
	hint_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hint_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint_label.add_theme_font_size_override("font_size", 24)
	hint_label.add_theme_color_override("font_color", Color(0.8, 0.85, 0.75))
	hint_label.custom_minimum_size = Vector2(0, 64)
	col.add_child(hint_label)

	board = BoardScript.new()
	board.size_flags_vertical = Control.SIZE_EXPAND_FILL
	board.custom_minimum_size = Vector2(520, 520)  # cabe com a fileira de modo (PROGRESSAO §12)
	board.cell_tapped.connect(_on_cell_tapped)
	col.add_child(board)

	msg_label = Label.new()
	msg_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	msg_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	msg_label.custom_minimum_size = Vector2(0, 40)
	msg_label.add_theme_font_size_override("font_size", 24)
	col.add_child(msg_label)

	# grade: até 3 botões em uma linha, 4 em 2x2 (cabe nos 720 px lógicos)
	hand_box = GridContainer.new()
	hand_box.columns = 3
	hand_box.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	hand_box.add_theme_constant_override("h_separation", 12)
	hand_box.add_theme_constant_override("v_separation", 8)
	col.add_child(hand_box)

	power_row = HBoxContainer.new()
	power_row.alignment = BoxContainer.ALIGNMENT_CENTER
	power_row.add_theme_constant_override("separation", 10)
	var pl := Label.new()
	pl.text = "Poder:"
	power_row.add_child(pl)
	var group := ButtonGroup.new()
	for lvl in [1, 2, 3]:
		var b := _button("Nv%d" % lvl, func(): _set_power(lvl))
		b.toggle_mode = true
		b.button_group = group
		power_buttons.append(b)
		power_row.add_child(b)
	col.add_child(power_row)

	evo_row = HBoxContainer.new()  # PROGRESSAO §12: no lugar da fileira de Nv, mesma altura
	evo_row.alignment = BoxContainer.ALIGNMENT_CENTER
	evo_row.add_theme_constant_override("separation", 16)
	evo_btn = _button("", _toggle_evolution)
	evo_btn.custom_minimum_size = Vector2(330, 72)
	evo_btn.add_theme_font_size_override("font_size", 24)
	evo_row.add_child(evo_btn)
	hand_power_label = Label.new()
	hand_power_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hand_power_label.add_theme_font_size_override("font_size", 22)
	evo_row.add_child(hand_power_label)
	col.add_child(evo_row)

	var actions := HBoxContainer.new()
	actions.add_theme_constant_override("separation", 14)
	clear_btn = _button("Limpar", _on_clear)
	clear_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	resolve_btn = _button("RESOLVER", _on_resolve)
	resolve_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	resolve_btn.add_theme_font_size_override("font_size", 34)
	resolve_btn.custom_minimum_size = Vector2(0, 84)
	actions.add_child(clear_btn)
	actions.add_child(resolve_btn)
	col.add_child(actions)

	_build_overlay()
	guardians_screen = GuardiansScreen.new()
	guardians_screen.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	guardians_screen.visible = false
	guardians_screen.closed.connect(_close_guardians)
	add_child(guardians_screen)


func _build_overlay() -> void:
	overlay = Control.new()
	overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	overlay.visible = false
	add_child(overlay)
	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.55)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay.add_child(dim)
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay.add_child(center)
	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(560, 0)
	center.add_child(panel)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 18)
	panel.add_child(box)
	overlay_title = Label.new()
	overlay_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	overlay_title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	overlay_title.add_theme_font_size_override("font_size", 52)
	box.add_child(overlay_title)
	overlay_text = Label.new()
	overlay_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	overlay_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	box.add_child(overlay_text)
	campaign_row = HBoxContainer.new()
	campaign_row.add_theme_constant_override("separation", 14)
	var retry := _button("Tentar de novo", _on_retry)
	retry.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	overlay_next = _button("Próxima fase", func(): _hide_overlay(); _change_level(1))
	overlay_next.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	campaign_row.add_child(retry)
	campaign_row.add_child(overlay_next)
	box.add_child(campaign_row)
	daily_row = HBoxContainer.new()  # DESAFIO §7: sem Tentar de novo e sem Próxima
	daily_row.add_theme_constant_override("separation", 14)
	var copy := _button("Copiar resultado", _copy_daily)
	copy.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var back := _button("Voltar", _leave_daily)
	back.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	daily_row.add_child(copy)
	daily_row.add_child(back)
	daily_row.visible = false
	box.add_child(daily_row)


func _button(text: String, cb: Callable) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(72, 72)
	b.pressed.connect(cb)
	return b


# ------------------------------------------------------------------ fases

func _load_level(i: int) -> void:
	if daily_mode:
		daily_mode = false
		_apply_mode_ui()
	level_index = clamp(i, 0, levels.size() - 1)
	_show_level(levels[level_index])
	var book: Dictionary = LevelLoader.GAME_CHAPTERS[int(level["book"])]
	title_label.text = "%s · Fase %d\n%s" % [book["name"], int(level["number"]), level["name"]]


## Parte comum a campanha e desafio: tabuleiro, dica, faixa do período, mão.
func _show_level(lv: Dictionary) -> void:
	level = lv
	board.set_level(level)
	selected = ""
	hint_label.text = level["hint"]
	var night: bool = level.get("period", "dia") == "noite"
	period_label.text = "☾ Noite" if night else "☀ Dia"
	period_label.add_theme_color_override("font_color", Color(0.65, 0.72, 1.0) if night else Color(1.0, 0.85, 0.4))
	_set_msg(_enemy_summary())
	_rebuild_hand()
	_refresh()


func _change_level(delta: int) -> void:
	if busy:
		return
	var target := level_index + delta
	if target < 0 or target >= levels.size():
		return
	if not _is_open(target):
		_set_msg("Vença esta fase para liberar a próxima.")
		return
	_load_level(target)


func _gname(gid: String) -> String:
	var row: Dictionary = Guardians.GUARDIANS[gid]
	return row["name"]


func _gcolor(gid: String) -> Color:
	var row: Dictionary = Guardians.GUARDIANS[gid]
	return row["color"]


func _gshout(gid: String) -> String:
	var row: Dictionary = Guardians.GUARDIANS[gid]
	return row["shout"]


func _is_directional(gid: String) -> bool:
	var row: Dictionary = Guardians.GUARDIANS[gid]
	return row["directional"]


func _enemy_summary() -> String:
	var counts := {}
	for e in level["enemies"]:
		counts[e["type"]] = counts.get(e["type"], 0) + 1
	var parts := []
	for t in counts:
		parts.append("%d %s" % [counts[t], Enemies.ENEMIES[t]["name"]])
	return "Invasores: " + ", ".join(parts)


func _rebuild_hand() -> void:
	for c in hand_box.get_children():
		c.queue_free()
	hand_buttons = {}
	var hand: Array = level["hand"].duplicate()
	hand_box.columns = 2 if hand.size() == 4 else 3
	hand.sort_custom(func(a, b): return Rules.order_index(a) < Rules.order_index(b))
	for gtype in hand:
		var b := _button("", func(): _select(gtype))
		b.toggle_mode = true
		b.custom_minimum_size = Vector2(190, 76)
		b.add_theme_font_size_override("font_size", 26)  # 3 nomes longos cabem em uma linha
		b.add_theme_color_override("font_color", _gcolor(gtype).lightened(0.35))
		hand_buttons[gtype] = b
		hand_box.add_child(b)
	if hand.size() > 0:
		_select(hand[0])


func _refresh() -> void:
	if daily_mode:
		stars_label.text = "Poder igualado: todos em Poder 1 · uma tentativa.\n3★ = Nv1 com %d guardião(ões)" % level["par"]
	else:
		var s: int = int(profile.stars.get(level["id"], 0))
		stars_label.text = "Recorde: " + ("★".repeat(s) + "☆".repeat(3 - s)) + "   ·   3★ = Nv1 com %d guardião(ões)" % level["par"]
	for gtype in hand_buttons:
		var b: Button = hand_buttons[gtype]
		var placed := _placement_index(gtype) >= 0
		b.text = "%s %s%s" % [Rules.relative_order(level["hand"], gtype), _gname(gtype), " ✓" if placed else ""]
		b.set_pressed_no_signal(gtype == selected)
	prev_btn.disabled = busy or level_index == 0
	next_btn.disabled = busy or not _is_open(level_index + 1)
	resolve_btn.disabled = busy
	clear_btn.disabled = busy
	coins_label.text = "Moedas: %d" % profile.coins
	hand_power_label.text = _hand_power_text()
	board.queue_redraw()


func _set_msg(t: String, warn := false) -> void:
	msg_label.text = t
	msg_label.add_theme_color_override("font_color", Color(1, 0.5, 0.45) if warn else Color(0.85, 0.9, 0.8))


func _set_power(lvl: int) -> void:
	profile.test_power = lvl
	_save()
	if lvl > 1:
		_set_msg("Poder Nv%d simula guardiões evoluídos: vale 1★ no máximo." % lvl)
	else:
		_set_msg("Poder Nv1: a solução pura, que vale 3★.")


# ------------------------------------------------------------------ posicionar

func _placement_index(gtype: String) -> int:
	for i in board.placements.size():
		if board.placements[i]["type"] == gtype:
			return i
	return -1


func _placement_at(c: Vector2i) -> int:
	for i in board.placements.size():
		if board.placements[i]["cell"] == c:
			return i
	return -1


func _select(gtype: String) -> void:
	selected = gtype
	_refresh()


func _on_cell_tapped(c: Vector2i) -> void:
	if busy or overlay.visible:
		return
	var here := _placement_at(c)
	if here >= 0:
		var p: Dictionary = board.placements[here]
		if _is_directional(p["type"]) and selected == p["type"]:
			p["dir"] = (p["dir"] + 1) % 4
			_set_msg(_gname(p["type"]) + " virou para " + ["cima", "a direita", "baixo", "a esquerda"][p["dir"]] + ".")
		else:
			board.placements.remove_at(here)
			_set_msg("%s voltou para a mão." % _gname(p["type"]))
			selected = p["type"]
		_refresh()
		return
	if selected == "":
		_set_msg("Escolha um guardião embaixo.", true)
		return
	var existing := _placement_index(selected)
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
	var gsel: Dictionary = Guardians.GUARDIANS[selected]
	var placed_word := "posicionada" if gsel["article"] == "a" else "posicionado"
	var pronoun := "nela" if gsel["article"] == "a" else "nele"
	var extra: String = " Toque %s para girar." % pronoun if gsel["directional"] else ""
	if selected == "boitata" and Rules.reach_cells(level, board.placements, p).is_empty():
		extra = " Sem trilha do lado: ele não vai agir."
	if selected == "lobisomem" and level.get("period", "dia") == "noite":
		extra = " De noite ele bate triplo!"  # RULES 4.10 item 12
	_set_msg("%s %s.%s" % [gsel["name"], placed_word, extra])
	# seleciona o próximo guardião ainda fora do grid
	for gtype in hand_buttons:
		if _placement_index(gtype) < 0:
			selected = gtype
			break
	_refresh()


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
	if busy:
		return
	board.placements = []
	selected = ""
	if hand_buttons.size() > 0:
		selected = hand_buttons.keys()[0]
	_set_msg(_enemy_summary())
	_refresh()


# ------------------------------------------------------------------ resolver

func _on_resolve() -> void:
	if busy:
		return
	if board.placements.is_empty():
		_set_msg("Posicione pelo menos um guardião.", true)
		return
	if daily_mode:
		await _resolve_daily()
		return
	busy = true
	_refresh()
	var pw: Variant = _resolve_power()
	var result := Rules.resolve(level, board.placements, pw)
	board.reset_enemies()
	await _animate(result["events"])
	var used: int = board.placements.size()
	# RULES 7: estrelas só com o Poder dos posicionados (PROGRESSAO §8)
	var s := Rules.stars(result["win"], Econ.power_in_use(pw, board.placements), used, level["par"])
	last_reward = {}
	if not _testing():
		last_reward = _record(result, s)
	busy = false
	_refresh()
	_show_result(result, s, used)


func _animate(events: Array) -> void:
	var combo := 0
	for i in events.size():
		var ev: Dictionary = events[i]
		match ev["kind"]:
			"act":
				board.beam_cells = ev["cells"]
				board.beam_color = _gcolor(ev["guardian"])
				board.active_cell = ev["cell"]
				var shout := _gshout(ev["guardian"])
				if ev["guardian"] == "boitata":
					shout = "Sem trilha!" if (ev["cells"] as Array).is_empty() else "Boitatá!"
				board.add_floater(shout, Vector2(ev["cell"]), Color.WHITE, 34)
				if ev["guardian"] == "boto" and (i + 1 >= events.size() or events[i + 1]["kind"] != "charm"):
					board.add_floater("Ninguém perto!", Vector2(ev["cell"]), Color(1, 0.75, 0.88), 26)  # RULES 4.7 item 8
				board.queue_redraw()
				await _wait(STEP * 1.4)
				if ev["guardian"] == "batatao" and not (ev["cells"] as Array).is_empty():
					await _roll_ball(ev["cell"], ev["cells"])
			"charm":
				board.add_floater("Encantado!", Vector2(ev["pos"]), Color(1, 0.75, 0.88), 28)
				board.queue_redraw()
				await _wait(STEP)
			"ricochet":
				board.add_floater("Ricochete!", Vector2(ev["cell"]), Color(1, 0.6, 0.2), 30)
				board.queue_redraw()
				await _wait(STEP)
			"blaze":
				for c in ev["cells"]:
					board.add_floater("Fogo!", Vector2(c), Color(1, 0.6, 0.15), 26)
				board.queue_redraw()
				await _wait(STEP)
			"fire_trail":  # RULES 4.12 item 13: casas em fogo até o fim da resolução
				for c in ev["cells"]:
					board.fire_cells[c] = true
					board.add_floater("Fogo!", Vector2(c), Color(1, 0.45, 0.15), 26)
				board.queue_redraw()
				await _wait(STEP)
			"pegadas":
				var peg_txt := "Sem pegadas!" if (ev["cells"] as Array).is_empty() else "Pegadas!"
				board.add_floater(peg_txt, Vector2(ev["cell"]), Color.WHITE, 30)
				board.queue_redraw()
				await _wait(STEP)
			"dirty":
				for c in ev["cells"]:
					board.dirty_cells[c] = true
					board.add_floater("Sujou!", Vector2(c), Color(0.75, 0.7, 0.5), 26)
				board.queue_redraw()
				await _wait(STEP * 0.6)
			"shield":
				board.add_floater("Escudo!", Vector2(ev["pos"]), Color(0.8, 0.9, 1.0), 24)
				await _wait(STEP * 0.4)
			"shield_lost":
				board.add_floater("Sem escudo!", Vector2(ev["pos"]), Color(0.8, 0.9, 1.0), 20)
				await _wait(STEP * 0.4)
			"shield_block":
				await _wait(STEP * 0.4)
			"hit", "drown", "bump", "tonto", "burn":
				combo += 1
				var e: Dictionary = board.enemy(ev["id"])
				e["hp"] = ev["hp"]
				var txt := "-%d" % ev["dmg"]
				var col := Color(1, 0.35, 0.3)
				if ev["kind"] == "bump":
					txt = "Bateu! -1"
					col = Color(1, 0.75, 0.2)
					board.shake = 1.0
				elif ev["kind"] == "tonto":
					txt = "Tonto! -1"
					col = Color(0.9, 0.6, 1.0)
				elif ev["kind"] == "burn":
					txt = "Queimou! -1"
					col = Color(1, 0.45, 0.15)
				elif ev["kind"] == "drown":
					txt = "Afogou! -%d" % ev["dmg"]
					col = Color(0.5, 0.85, 1.0)
				board.add_floater(txt, e["vis"], col, 30)
				if combo >= 2:
					board.show_combo(combo)
				board.queue_redraw()
				await _wait(STEP)
			"move", "pull":
				if ev["kind"] == "pull":  # RULES 4.9 item 10
					board.add_floater("Puxou!", Vector2(ev["to"]), Color(0.6, 1.0, 0.75), 28)
				var e: Dictionary = board.enemy(ev["id"])
				var tw := create_tween()
				tw.tween_method(func(v: Vector2): e["vis"] = v; board.queue_redraw(), Vector2(ev["from"]), Vector2(ev["to"]), 0.14)
				await tw.finished
				if ev["kind"] == "pull":
					await _wait(STEP * 0.6)  # o "Puxou!" sobe antes do "Splash!" na mesma casa
			"splash":
				board.add_floater("Splash!", Vector2(ev["pos"]), Color(0.5, 0.85, 1.0), 28)
				await _wait(STEP * 0.6)
			"firm":
				board.add_floater("Nem se mexeu!", Vector2(ev["pos"]), Color(1, 0.9, 0.5), 26)
				await _wait(STEP)
			"gold":  # RULES 4.11 item 13: só sinal visual, sem valor
				board.add_floater("+ouro", Vector2(ev["pos"]), Color(1.0, 0.84, 0.2), 28)
				await _wait(STEP * 0.6)
			"defeat":
				var e: Dictionary = board.enemy(ev["id"])
				e["alive"] = false
				var tw := create_tween()
				tw.tween_method(func(v: float): e["alpha"] = v; board.queue_redraw(), 1.0, 0.0, 0.25)
				await tw.finished
	board.beam_cells = []
	board.active_cell = Vector2i(-1, -1)
	board.queue_redraw()
	await _wait(0.3)


## Círculo laranja percorrendo as casas do caminho do Batatão (só visual).
func _roll_ball(start: Vector2i, cells: Array) -> void:
	board.ball_pos = Vector2(start)
	for c in cells:
		var tw := create_tween()
		tw.tween_method(func(v: Vector2): board.ball_pos = v; board.queue_redraw(), board.ball_pos, Vector2(c), 0.07)
		await tw.finished
	board.ball_pos = Vector2(-9, -9)
	board.queue_redraw()


func _wait(t: float) -> void:
	await get_tree().create_timer(t).timeout


func _show_result(result: Dictionary, s: int, used: int) -> void:
	_set_overlay_daily(false)
	overlay.visible = true
	if result["win"]:
		overlay_title.add_theme_color_override("font_color", Color(1.0, 0.82, 0.25))
		overlay_title.text = "★".repeat(s) + "☆".repeat(3 - s)
		var why := ""
		if s == 3:
			why = "Solução pura e enxuta!"
		elif s == 2:
			why = "Solução pura. Dá para vencer com %d guardião(ões)." % level["par"]
		elif not _testing():
			why = "Venceu com guardião evoluído. Desligue a evolução para mais estrelas."
		else:
			why = "Venceu com poder Nv%d. Tente no Nv1 para mais estrelas." % profile.test_power
		var book: Dictionary = LevelLoader.GAME_CHAPTERS[int(level["book"])]
		overlay_text.text = "%s\n%s\nCombo: %d golpes." % [book["win"], why, result["combo"]]
		if not _testing():
			overlay_text.text += "\n\n" + _reward_text(last_reward)
		overlay_next.visible = _is_open(level_index + 1)
		if level_index == levels.size() - 1:
			overlay_text.text += "\n\nFim dos capítulos disponíveis. Obrigado por testar!"
	else:
		var left := 0
		for e in result["enemies"]:
			if e["alive"]:
				left += 1
		overlay_title.add_theme_color_override("font_color", Color(1, 0.5, 0.45))
		overlay_title.text = "Invadiram a vila!"
		overlay_text.text = "Sobrou %d invasor(es) de pé.\nMude a posição ou a ordem do combo." % left
		overlay_next.visible = false


func _hide_overlay() -> void:
	overlay.visible = false


func _on_retry() -> void:
	_hide_overlay()
	board.reset_enemies()
	_set_msg(_enemy_summary())
	_refresh()


# ------------------------------------------------------------------ perfil e modos

## PROGRESSAO §9.3: carrega, migra ou começa um perfil novo. Devolve a mensagem para mostrar.
func _load_profile() -> String:
	var ids: Array = []
	for lv in levels:
		ids.append(lv["id"])
	var res: Dictionary = Profile.load_from(profile_path, ids, legacy_path)
	profile = res["profile"]
	var err: String = res["error"]
	if err == Profile.ERR_LEGACY_UNREADABLE:
		_save()  # §9.3: o legado fica intacto e não é copiado; o perfil novo é salvo
	elif not bool(res["ok"]) and not profile.read_only:
		# ilegível ou sem versão: guarda o arquivo ruim antes de salvar o novo; se a cópia
		# falhar, não salva nada nesta sessão para não perder o arquivo ruim
		if Profile.backup(profile_path) == OK:
			_save()
		else:
			profile.read_only = true
			err += "\nNão foi possível guardar uma cópia do perfil antigo. Nada será salvo nesta sessão."
	elif bool(res["migrated"]):
		_save()
	return err


func _save() -> void:
	if profile.read_only:
		return
	profile.save_to(profile_path)


func _testing() -> bool:
	return profile.mode == Econ.MODE_TEST


## Fase navegável: no Teste, todas; na Progressão, as liberadas.
func _is_open(i: int) -> bool:
	if i < 0 or i >= levels.size():
		return false
	return _testing() or profile.liberadas.has(levels[i]["id"])


func _last_open_index() -> int:
	var last := 0
	for i in levels.size():
		if _is_open(i):
			last = i
	return last


func _set_mode(m: String) -> void:
	if busy or m == profile.mode:
		_apply_mode_ui()
		return
	profile.mode = m
	_save()
	_apply_mode_ui()
	if _testing():
		_set_msg("Modo Teste: tudo aberto, nada é salvo.")
	else:
		if not _is_open(level_index):
			_load_level(_last_open_index())
		_set_msg(_enemy_summary())
	_refresh()


func _apply_mode_ui() -> void:
	var testing := _testing()
	for mid in mode_buttons:
		var mb: Button = mode_buttons[mid]
		mb.set_pressed_no_signal(mid == profile.mode)
	power_row.visible = testing and not daily_mode
	evo_row.visible = not testing and not daily_mode
	prev_btn.visible = not daily_mode
	next_btn.visible = not daily_mode
	for c in top_campaign:
		(c as Control).visible = not daily_mode
	for i in power_buttons.size():
		var b: Button = power_buttons[i]
		b.set_pressed_no_signal(i + 1 == profile.test_power)
	evo_btn.text = "Evolução: ligada" if profile.evolution else "Evolução: desligada"


func _toggle_evolution() -> void:
	if busy:
		return
	profile.evolution = not profile.evolution
	_save()
	_apply_mode_ui()
	if profile.evolution:
		_set_msg("Evolução ligada: guardião com Poder 2+ vale 1★ no máximo.")
	else:
		_set_msg("Evolução desligada: todos em Poder 1, vale 3★.")
	_refresh()


## PROGRESSAO §8: Poder passado para Rules.resolve.
func _resolve_power() -> Variant:
	if _testing():
		return profile.test_power
	if profile.evolution:
		return profile.power_dict(level["hand"])
	return 1


## Linha "C P2 · S P1" com o Poder que a mão vai usar (Progressão).
func _hand_power_text() -> String:
	var pw: Variant = _resolve_power()
	var parts: Array = []
	for gtype in hand_buttons:
		var row: Dictionary = Guardians.GUARDIANS[gtype]
		var p := int(pw[gtype]) if pw is Dictionary else int(pw)
		parts.append("%s P%d" % [row["letter"], p])
	return " · ".join(parts)


## PROGRESSAO §7: grava o resultado no perfil (só na Progressão) e salva.
func _record(result: Dictionary, s: int) -> Dictionary:
	var id: String = level["id"]
	var used: Array = []
	for p in board.placements:
		used.append(p["type"])
	var level_result := {
		"id": id, "mode": Econ.MODE_PROGRESSION, "win": result["win"], "stars": s,
		"best_stars": int(profile.stars.get(id, 0)), "used": used,
		"gold": Econ.gold_count(result["events"]), "best_gold": int(profile.gold.get(id, 0)),
	}
	var next_id := ""
	var chapter_done := -1
	if level_index < game_count:
		var last_of_book := level_index == game_count - 1 or int(levels[level_index + 1]["book"]) != int(level["book"])
		if level_index + 1 < game_count:
			next_id = levels[level_index + 1]["id"]
		if last_of_book:
			chapter_done = int(level["book"])
	var ret := profile.record_result(level_result, next_id, chapter_done)
	_save()
	return ret


## PROGRESSAO §12: "+20 moedas · +2 fragmentos (Caramelo, Saci)" e uma linha por desbloqueio.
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
	var lines: Array = [" · ".join(parts) if not parts.is_empty() else "Sem recompensa nova."]
	var unlocked: Array = r.get("unlocked", [])
	for gid in unlocked:
		var row: Dictionary = Guardians.GUARDIANS[gid]
		lines.append("%s %s!" % [row["name"], "desbloqueada" if row["article"] == "a" else "desbloqueado"])
	return "\n".join(lines)


# ------------------------------------------------------------------ desafio do dia

## DESAFIO §7: o único lugar que lê o relógio; passa a data local como "AAAA-MM-DD".
func _today() -> String:
	if today_override != "":
		return today_override
	return Time.get_date_string_from_system()


func _open_daily() -> void:
	if busy or overlay.visible:
		return
	var today := _today()
	var lv: Dictionary = Daily.level_for(today)
	if lv.has("error"):
		_set_msg(str(lv["error"]), true)
		return
	if profile.daily.has(today):
		_show_daily_saved(today)
		return
	daily_mode = true
	daily_date = today
	daily_attempt = {}
	_apply_mode_ui()
	_show_level(lv)
	var wd: String = DailyCalendar.WEEKDAY_NAMES[int(lv["weekday"])]
	title_label.text = "Desafio do Dia · #%d\n%s %s" % [int(lv["n"]), wd, Daily.br_date(today)]


## Painel do dia já jogado: texto salvo, Copiar resultado e Voltar (sem tabuleiro).
func _show_daily_saved(date_str: String) -> void:
	daily_date = date_str
	var entry: Dictionary = profile.daily[date_str]
	_set_overlay_daily(true)
	overlay_title.add_theme_color_override("font_color", Color(1.0, 0.82, 0.25))
	overlay_title.text = "Desafio #%d · já jogado hoje" % DailyCalendar.challenge_number(date_str)
	overlay_text.text = str(entry["text"])
	overlay.visible = true


## DESAFIO §7: make_result -> record_attempt -> salva ANTES da animação -> anima.
func _resolve_daily() -> void:
	busy = true
	_refresh()
	var result: Dictionary = Daily.make_result(level, board.placements)
	daily_attempt = Daily.record_attempt(profile, daily_date, result)
	_save()
	board.reset_enemies()
	await _animate(result["events"])
	busy = false
	_refresh()
	_show_daily_result(result)


func _show_daily_result(result: Dictionary) -> void:
	_set_overlay_daily(true)
	var n := DailyCalendar.challenge_number(daily_date)
	var lines: Array = []
	if result["win"]:
		var s := int(result["stars"])
		overlay_title.add_theme_color_override("font_color", Color(1.0, 0.82, 0.25))
		overlay_title.text = "★".repeat(s) + "☆".repeat(3 - s)
		lines.append("Desafio #%d vencido!" % n)
	else:
		var alive: Array = result["alive"]
		overlay_title.add_theme_color_override("font_color", Color(1, 0.5, 0.45))
		overlay_title.text = "Invadiram a vila!"
		lines.append("Sobrou %d invasor(es) de pé." % alive.size())
	lines.append("Combo: %d golpes." % int(result["combo"]))
	var coins := int(daily_attempt.get("coins", 0))
	if coins > 0:
		lines.append("+%d moedas" % coins)
	lines.append("Sequência: %d · Melhor: %d" % [Daily.current_streak(profile, daily_date), profile.best_streak])
	overlay_text.text = "\n".join(lines)
	overlay.visible = true


## Alterna os botões do painel entre campanha e desafio (e o tamanho do título).
func _set_overlay_daily(on: bool) -> void:
	campaign_row.visible = not on
	daily_row.visible = on
	overlay_title.add_theme_font_size_override("font_size", 40 if on else 52)


func _copy_daily() -> void:
	var entry: Dictionary = profile.daily.get(daily_date, {})
	if entry.is_empty():
		return
	DisplayServer.clipboard_set(str(entry["text"]))
	_set_msg("Resultado copiado!")


## Voltar: fecha o painel; se o desafio estava aberto, volta à fase da campanha.
func _leave_daily() -> void:
	_hide_overlay()
	_set_overlay_daily(false)
	if daily_mode:
		_load_level(level_index)


func _open_guardians() -> void:
	if busy:
		return
	guardians_screen.setup(profile, _save, _testing())
	guardians_screen.visible = true


func _close_guardians() -> void:
	guardians_screen.visible = false
	_refresh()
