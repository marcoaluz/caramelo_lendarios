extends Control
## Tela Trilha (P52, PROGRESSAO §23, textos em CARTOES §10): os capítulos 1 a 3 numa trilha única, de
## baixo para cima, com um nó por fase, o token do Caramelo, um portão por capítulo, o Treino no pé
## e a rolagem que já abre na fase atual. Só LÊ o perfil: nada aqui salva, libera, gasta ou grava
## resultado (o gasto continua em main, a gravação em game_screen). Sem Tween: relógios em
## `advance_trail`, que o `_process` chama só com a trilha visível.

const Looks = preload("res://scripts/live/looks.gd")
const Kit = preload("res://scripts/ui/ui_kit.gd")
const TrailState = preload("res://scripts/map/trail_state.gd")
const TrailMap = preload("res://scripts/map/trail_map.gd")
const TrailArt = preload("res://scripts/map/trail_art.gd")
const Guardians = preload("res://scripts/data/guardians.gd")

const WALK_STEP := 0.8
const WALK_PORTAL := 1.2
const POP := 0.3
const RING_PERIOD := 1.6
const HOPS := 3
const HOP_H := 14.0
const SHAKE := 0.25

const MSG_BLOCKED := "Vença as fases anteriores para abrir."
const MAP_WIDTH := 720.0
const NODE_R := 52.0
const PROVA_R := 72.0
const TOKEN_SIDE := 88.0
const TOKEN_DX := 72.0
const TOKEN_DY := -24.0
const BAND_SHADE := 0.82
const BAND_BLEND := 300.0  # px em que uma faixa de fundo se mistura com a de baixo
const STONE_SIZE := Vector2(104.0, 91.0)      # no_pedra 768x672 reduzida
const MOSS_SIZE := Vector2(104.0, 104.0)      # no_musgo 784x784 (miolo transparente: o número aparece)
const PROVA_SIZE := Vector2(144.0, 132.0)     # no_prova 768x704
const PROVA_NUMBER_Y := 92.0                  # centro da pedra grande dentro do no_prova
const MARCO_SIZE := Vector2(104.0, 159.0)     # marco 512x784; a placa em branco fica em y 26..79
const LOCKED_SHADE := Color(0.62, 0.62, 0.66)
const TAP_SLOP := 10.0

const FILL_LOCKED := Color("#6E6A60")
const FILL_OPEN := Color("#D8BE8A")
const FILL_WON := Color("#7FA35A")
const OUTLINE := Color("#3A2A20")
const RING := Color("#E8B64A")
const INK := Color("#2A1C12")
const INK_LOCKED := Color("#4A4640")
const PATH_COLOR := Color("#B5895A")
const PILLAR := Color("#5B3A22")
const VINE := Color("#3F6B2E")
const FOG := Color("#CDEFEA")
const TEXT_LIGHT := Color("#F6F1E0")
const CHAPTER_COLORS := {1: Color("#2F5D2A"), 2: Color("#1F5F6B"), 3: Color("#22325A")}

var app: Control
var scroll: ScrollContainer
var world: Control
var nodes := {}          # id -> Button
var _portal_tex := {}    # book -> Texture2D (ou null), portal 240x160 (arte 720x480)
var _vine_tex: Texture2D = null  # cipó que fecha o portal (ou null)
var _node_tex := {}      # vaga -> Texture2D (ou null), lida uma vez
var banner_labels := {}  # book -> Label
var portals := {}        # book -> Control
var treino_btn: Button
var sandbox_btn: Button
var current_btn: Button
var msg_label: Label
var token: Control
var token_id := ""
var focus_id := ""
var states := {}         # TrailState.node_states
var portal_info := {}    # TrailState.portal_states
var map := {}            # TrailMap (data/mapa.json ou o calculado)
var content_h := 0
var walk := {}           # TrailState.walk_plan
var walk_t := 0.0
var walking := false
var trail_t := 0.0

var _holder: Control
var _launch := false
var _chapters := 4
var _all_open := false
var _info := {}          # id -> {x, up, kind, number, book}
var _chapter_map := {}   # book -> capítulo do mapa
var _pins: Array = []    # {node, x, up, off, size}
var _bands: Array = []   # {node, lo, hi}
var _fogs: Array = []    # {node, at}
var _path_keys: Array = []
var _walked: Line2D
var _ahead: Control
var _token_atlas: AtlasTexture
var _pop_t := -1.0
var _pop_nodes: Array = []
var _shake := {}         # id -> tempo
var _pending_focus := false
var _tap_from := Vector2.ZERO


func setup(main: Control) -> void:
	app = main
	var col := Kit.frame(self)
	var right := Control.new()
	sandbox_btn = Kit.button("Sandbox", func() -> void: app.open_levels(app.game_chapter_count()), 22, Kit.SIDE)
	sandbox_btn.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	sandbox_btn.visible = false
	right.add_child(sandbox_btn)
	Kit.header(col, "Trilha", app.go_back, right)
	_holder = Control.new()
	_holder.name = "Vista"
	_holder.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_holder.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	col.add_child(_holder)
	scroll = ScrollContainer.new()
	scroll.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.scroll_deadzone = int(TAP_SLOP)
	_holder.add_child(scroll)
	world = Control.new()
	world.name = "Mundo"
	world.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	world.mouse_filter = Control.MOUSE_FILTER_PASS
	world.gui_input.connect(_on_world_input)
	scroll.add_child(world)
	current_btn = Kit.button("", go_current, 22, 160)
	current_btn.name = "FaseAtual"
	current_btn.visible = false
	_holder.add_child(current_btn)
	msg_label = Kit.label("", 22, "MsgLabel")
	msg_label.name = "MsgLabel"
	msg_label.custom_minimum_size = Vector2(0, 64)
	msg_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	col.add_child(msg_label)
	scroll.get_v_scroll_bar().value_changed.connect(_on_scrolled)
	scroll.resized.connect(_on_view_resized)
	world.resized.connect(_place)


# ------------------------------------------------------------------ dados

## Lê o perfil e monta a tela. Consome a marca da caminhada (PROGRESSAO §23.5) antes de desenhar.
func refresh(focus := "") -> void:
	focus_id = focus
	var from: String = app.trail_walk_from
	app.trail_walk_from = ""
	_launch = LevelLoader.is_launch()
	_chapters = app.game_chapter_count()
	_all_open = app.testing() or app.settings.debug
	var game_levels: Array = app.levels.slice(0, app.game_count)
	map = TrailMap.load_map(TrailMap.PATH, game_levels)
	content_h = TrailMap.content_height(map, _chapters - 1)
	states = TrailState.node_states(app.levels, app.profile, _launch, _all_open)
	token_id = TrailState.token_id(app.levels, app.profile, _launch)
	portal_info = TrailState.portal_states(app.levels, app.profile, _launch, app.min_stars, _all_open)
	walk = TrailState.walk_plan(app.levels, _launch, from, token_id)
	walking = bool(walk["walk"])
	walk_t = 0.0
	_pop_t = -1.0
	_pop_nodes = []
	_shake = {}
	_index_map()
	_build()
	set_msg("")
	_pending_focus = true


func _index_map() -> void:
	_info = {}
	_chapter_map = {}
	var list: Array = map["chapters"]
	for ch: Dictionary in list:
		var book := int(ch["book"])
		if book < 1 or book >= _chapters:
			continue
		_chapter_map[book] = ch
		var chapter_nodes: Array = ch["nodes"]
		for n: Dictionary in chapter_nodes:
			if states.has(str(n["id"])):
				_info[str(n["id"])] = {"x": int(n["x"]), "up": int(n["up"]), "kind": str(n["kind"]),
					"number": int(n["number"]), "book": book}


func node_state(id: String) -> String:
	var row: Dictionary = states.get(id, {})
	return str(row.get("state", ""))


## Capítulo fechado (mesma regra da lista de fases: aberto = primeira fase navegável).
func chapter_locked(book: int) -> bool:
	return not app.is_open(int(app.chapter_range(book)[0]))


func set_msg(text: String) -> void:
	msg_label.text = text


# ------------------------------------------------------------------ geometria

func _w() -> float:
	return maxf(world.size.x, 1.0)


func _pt(x: int, up: int) -> Vector2:
	return Vector2(float(x) * _w() / MAP_WIDTH, float(content_h - up))


func node_center(id: String) -> Vector2:
	var info: Dictionary = _info.get(id, {})
	if info.is_empty():
		return Vector2.ZERO
	return _pt(int(info["x"]), int(info["up"]))


func portal_center(book: int) -> Vector2:
	var ch: Dictionary = _chapter_map.get(book, {})
	if ch.is_empty():
		return Vector2.ZERO
	var portal: Dictionary = ch["portal"]
	return _pt(int(portal["x"]), int(portal["up"]))


func _key_center(key: String) -> Vector2:
	if key.begins_with("portal:"):
		return portal_center(int(key.substr(7)))
	return node_center(key)


func _pin(node: Control, x: int, up: int, box: Vector2, off := Vector2.ZERO) -> void:
	node.size = box
	_pins.append({"node": node, "x": x, "up": up, "off": off, "size": box})


## Põe cada peça no lugar a partir do mapa e da largura atual do mundo (refeito ao redimensionar).
func _place() -> void:
	var w := _w()
	for pin: Dictionary in _pins:
		var n: Control = pin["node"]
		var box: Vector2 = pin["size"]
		var off: Vector2 = pin["off"]
		n.position = _pt(int(pin["x"]), int(pin["up"])) + off - box / 2.0
	for band: Dictionary in _bands:
		var b: Control = band["node"]
		b.position = Vector2(0.0, float(content_h - int(band["hi"])))
		var height := float(int(band["hi"]) - int(band["lo"]))
		if b.material != null:  # desce sobre a faixa de baixo e some aos poucos: sem emenda
			height += BAND_BLEND
			(b.material as ShaderMaterial).set_shader_parameter("height", height)
		b.size = Vector2(w, height)
	for fog: Dictionary in _fogs:
		var f: Control = fog["node"]
		f.position = Vector2(0.0, float(content_h - int(fog["at"])) - 80.0)
		f.size = Vector2(w, 160.0)
	_update_path()
	_update_token()


# ------------------------------------------------------------------ construção

func _build() -> void:
	for c in world.get_children():
		world.remove_child(c)
		c.queue_free()
	nodes = {}
	banner_labels = {}
	portals = {}
	_pins = []
	_bands = []
	_fogs = []
	_path_keys = []
	world.custom_minimum_size = Vector2(0.0, float(content_h))
	_build_backgrounds()
	_build_path()
	_build_banners()
	_build_portals()
	_build_markers()
	_build_nodes()
	_build_treino()
	_build_token()
	_build_current()
	sandbox_btn.visible = app.settings.debug
	_place()


func _build_backgrounds() -> void:
	var fog_tex := _fog_texture()
	for book: int in _chapter_map:
		var ch: Dictionary = _chapter_map[book]
		var lo := 0 if book == 1 else int(ch["base"])
		var hi := content_h
		if _chapter_map.has(book + 1):
			var next: Dictionary = _chapter_map[book + 1]
			hi = int(next["base"])
		var step := floori((hi - lo) / 3.0)
		for k in range(1, 4):
			var top := hi if k == 3 else lo + step * k
			var piece := _band_piece(book, k)
			if lo + step * (k - 1) > 0:
				piece.material = _blend_material()
			world.add_child(piece)
			_bands.append({"node": piece, "lo": lo + step * (k - 1), "hi": top})
			if k < 3:
				var fog := TextureRect.new()
				fog.texture = fog_tex
				fog.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
				fog.stretch_mode = TextureRect.STRETCH_SCALE
				fog.mouse_filter = Control.MOUSE_FILTER_IGNORE
				world.add_child(fog)
				_fogs.append({"node": fog, "at": lo + step * k})


## Faixa de fundo: textura aprovada (a da vaga ou a aprovada do mesmo capítulo) ou cor do capítulo.
func _band_piece(book: int, k: int) -> Control:
	var key := {1: "mata", 2: "rio"}.get(book, "") as String
	var tex: Texture2D = null
	var flip := false
	if key != "":
		tex = TrailArt.texture("fundo_%s_f%d" % [key, k])
		if tex == null:
			tex = TrailArt.texture("fundo_mata_f1" if book == 1 else "fundo_rio_f2")
			flip = k == 2 and tex != null
	if tex == null:
		var color := ColorRect.new()
		color.color = CHAPTER_COLORS.get(book, CHAPTER_COLORS[3])
		color.mouse_filter = Control.MOUSE_FILTER_IGNORE
		return color
	var rect := TextureRect.new()
	rect.texture = tex
	rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	rect.flip_h = flip
	rect.modulate = Color(BAND_SHADE, BAND_SHADE, BAND_SHADE)
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return rect


static func _blend_material() -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = load("res://shaders/band_blend.gdshader")
	m.set_shader_parameter("blend", BAND_BLEND)
	return m


static func _fog_texture() -> GradientTexture2D:
	var grad := Gradient.new()
	grad.offsets = PackedFloat32Array([0.0, 0.5, 1.0])
	grad.colors = PackedColorArray([Color(FOG, 0.0), Color(FOG, 0.5), Color(FOG, 0.0)])
	var tex := GradientTexture2D.new()
	tex.gradient = grad
	tex.fill_from = Vector2(0.0, 0.0)
	tex.fill_to = Vector2(0.0, 1.0)
	tex.width = 4
	tex.height = 160
	return tex


func _build_path() -> void:
	for book: int in _chapter_map:
		var ch: Dictionary = _chapter_map[book]
		var chapter_nodes: Array = ch["nodes"]
		for n: Dictionary in chapter_nodes:
			if _info.has(str(n["id"])):
				_path_keys.append(str(n["id"]))
		if portal_info.has(book):
			_path_keys.append("portal:%d" % book)
	_walked = Line2D.new()
	_walked.name = "CaminhoPisado"
	var tile := TrailArt.texture("caminho")
	if tile != null:
		_walked.texture = tile
		_walked.texture_mode = Line2D.LINE_TEXTURE_TILE
		_walked.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
		_walked.width = 40.0
	else:
		_walked.default_color = PATH_COLOR
		_walked.width = 24.0
	_walked.joint_mode = Line2D.LINE_JOINT_ROUND
	_walked.begin_cap_mode = Line2D.LINE_CAP_ROUND
	_walked.end_cap_mode = Line2D.LINE_CAP_ROUND
	world.add_child(_walked)
	_ahead = Control.new()
	_ahead.name = "CaminhoAFrente"
	_ahead.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ahead.draw.connect(_draw_ahead)
	world.add_child(_ahead)


func _build_banners() -> void:
	var token_book := int(_info[token_id]["book"]) if _info.has(token_id) else -1
	for book: int in _chapter_map:
		var ch: Dictionary = _chapter_map[book]
		var banner: Dictionary = ch["banner"]
		var label := Kit.label(_banner_text(book), 26, Kit.GOLD if book == token_book else "CardTitle", false)
		label.name = "Faixa%d" % book
		if book != token_book:
			label.add_theme_color_override("font_color", TEXT_LIGHT)
		label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var box := StyleBoxFlat.new()
		box.bg_color = Color(0.05, 0.09, 0.05, 0.78)
		box.set_corner_radius_all(16)
		box.set_border_width_all(3)
		box.border_color = OUTLINE
		label.add_theme_stylebox_override("normal", box)
		label.custom_minimum_size = Vector2(480, 100)
		label.pivot_offset = Vector2(240, 50)
		world.add_child(label)
		_pin(label, int(banner["x"]), int(banner["up"]), Vector2(480, 100))
		banner_labels[book] = label


## O mesmo texto do botão da antiga tela Capítulos (PROGRESSAO §23.3).
func _banner_text(book: int) -> String:
	var info: Dictionary = app.chapter_info(book)
	var head := "Cap. %d · %s" % [book, info["name"]]
	if chapter_locked(book):
		return "%s\n%s" % [head, _locked_line(book)]
	var r: Array = app.chapter_range(book)
	var progress := _progress(r)
	return "%s\n%d/%d fases · %d/%d ★" % [head, progress[0], progress[2], progress[1], progress[2] * 3]


## [fases vencidas, estrelas, total de fases] do intervalo `r` de `app.levels`.
func _progress(r: Array) -> Array:
	var done := 0
	var stars := 0
	for i in range(int(r[0]), int(r[1])):
		var s := int(app.profile.stars.get(str(app.levels[i]["id"]), 0))
		stars += s
		if s > 0:
			done += 1
	return [done, stars, int(r[1]) - int(r[0])]


## PROGRESSAO §17.4: diz quantas estrelas faltam; sem mínimo (ou já atingido), "bloqueado".
func _locked_line(book: int) -> String:
	var key: Dictionary = app.chapter_key(book)
	if int(key["need"]) > 0 and int(key["have"]) < int(key["need"]):
		return "★ %d/%d para abrir" % [int(key["have"]), int(key["need"])]
	return "bloqueado"


func _build_nodes() -> void:
	for slot: String in ["no_pedra", "no_musgo", "no_prova"]:
		_node_tex[slot] = TrailArt.texture(slot)
	for id: String in _info:
		var button := _make_node(id)
		world.add_child(button)
		var info: Dictionary = _info[id]
		var side := (PROVA_R if str(info["kind"]) == "prova" else NODE_R) * 2.0
		_pin(button, int(info["x"]), int(info["up"]), Vector2(side, side))
		nodes[id] = button


func _make_node(id: String) -> Button:
	var info: Dictionary = _info[id]
	var row: Dictionary = states[id]
	var state := str(row["state"])
	var radius := PROVA_R if str(info["kind"]) == "prova" else NODE_R
	var side := radius * 2.0
	var b := Kit.button("", _on_node_pressed.bind(id), 0, int(side))
	b.name = id
	b.flat = true
	b.focus_mode = Control.FOCUS_NONE
	b.action_mode = BaseButton.ACTION_MODE_BUTTON_RELEASE
	b.custom_minimum_size = Vector2(side, side)
	b.pivot_offset = Vector2(radius, radius)
	b.draw.connect(_draw_node.bind(b, id))
	var locked := state == "bloqueada"
	var number := Kit.label(str(info["number"]), 40 if str(info["kind"]) == "prova" else 34, "", false)
	number.add_theme_color_override("font_color", INK_LOCKED if locked else INK)
	number.add_theme_constant_override("outline_size", 0)
	number.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	number.mouse_filter = Control.MOUSE_FILTER_IGNORE
	number.size = Vector2(side, 48)
	var number_y := radius - 24.0
	var prova_art := str(info["kind"]) == "prova" and _node_tex.get("no_prova") != null
	if prova_art:
		number_y = PROVA_NUMBER_Y - 24.0
	number.position = Vector2(0.0, number_y - ((8.0 if prova_art else 12.0) if locked else 0.0))
	b.add_child(number)
	if locked:
		var lock := Kit.image("ui_cadeado", Vector2(40, 40))
		lock.size = Vector2(40, 40)
		lock.position = Vector2(radius - 20.0, radius + (30.0 if prova_art else 4.0))
		b.add_child(lock)
	elif state != "atual":
		_add_stars(b, radius, int(row["stars"]))
	return b


## Estrelas 28 px abaixo da borda do disco: as três do kit com arte, o texto sem arte.
func _add_stars(b: Button, radius: float, stars: int) -> void:
	if Kit.art_on():
		var stars_box := Kit.stars_row(28)
		Kit.set_stars(stars_box, stars)
		stars_box.size = Vector2(92, 28)
		stars_box.position = Vector2(radius - 46.0, radius * 2.0 + 14.0)
		b.add_child(stars_box)
		return
	var text := Kit.label(Kit.stars_text(stars), 24, "", false)
	text.mouse_filter = Control.MOUSE_FILTER_IGNORE
	text.size = Vector2(radius * 2.0, 32)
	text.position = Vector2(0.0, radius * 2.0 + 12.0)
	b.add_child(text)


func _draw_node(b: Button, id: String) -> void:
	var info: Dictionary = _info[id]
	var state := node_state(id)
	var prova := str(info["kind"]) == "prova"
	var radius := PROVA_R if prova else NODE_R
	var c := Vector2(radius, radius)
	var art := _node_texture(prova, state)
	if prova and art == null:
		_draw_horns(b, c, radius)
	if state == "atual":
		var pulse := 1.0 + 0.025 * (1.0 - cos(TAU * trail_t / RING_PERIOD))
		b.draw_arc(c, (radius + 8.0) * pulse, 0.0, TAU, 64, RING, 8.0, true)
	if art != null:
		var size := PROVA_SIZE if prova else (MOSS_SIZE if state == "vencida" else STONE_SIZE)
		var shade := LOCKED_SHADE if state == "bloqueada" else Color.WHITE
		b.draw_texture_rect(art, Rect2(c - size / 2.0, size), false, shade)
		return
	var fill := FILL_LOCKED if state == "bloqueada" else (FILL_WON if state == "vencida" else FILL_OPEN)
	b.draw_circle(c, radius, fill)
	b.draw_arc(c, radius - 2.0, 0.0, TAU, 64, OUTLINE, 4.0, true)
	if state == "bloqueada" and not Kit.art_on():
		_draw_lock(b, c + Vector2(0.0, 22.0), 1.0)


## Arte do nó (só vagas aprovadas): prova = no_prova; vencida = musgo; senão pedra. null = reserva em código.
func _node_texture(prova: bool, state: String) -> Texture2D:
	var slot := "no_prova" if prova else ("no_musgo" if state == "vencida" else "no_pedra")
	if not _node_tex.has(slot):
		_node_tex[slot] = TrailArt.texture(slot)
	return _node_tex[slot]


## Três "chifres de raiz" (triângulos escuros) acima do disco da `prova`.
func _draw_horns(b: Button, c: Vector2, radius: float) -> void:
	for a: float in [-2.1, -1.5708, -1.0416]:
		var dir := Vector2(cos(a), sin(a))
		var side := Vector2(-dir.y, dir.x)
		var base := c + dir * (radius - 4.0)
		b.draw_colored_polygon(PackedVector2Array([base - side * 12.0, base + side * 12.0, base + dir * 30.0]), OUTLINE)


## Cadeado desenhado (arco + retângulo), para a trilha sem arte.
func _draw_lock(item: CanvasItem, center: Vector2, k: float) -> void:
	item.draw_arc(center + Vector2(0.0, -4.0) * k, 8.0 * k, PI, TAU, 16, OUTLINE, 4.0 * k, true)
	item.draw_rect(Rect2(center + Vector2(-12.0, -4.0) * k, Vector2(24.0, 18.0) * k), OUTLINE)


func _build_markers() -> void:
	for id: String in _info:
		var info: Dictionary = _info[id]
		if str(info["kind"]) != "marco":
			continue
		var s := TrailState.marco_stars(app.levels, app.profile, id)
		var holder := Control.new()
		holder.name = "Marco_%s" % id
		holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var sign_tex := TrailArt.texture("marco")
		if sign_tex != null:
			_add_marco_art(holder, sign_tex, "%d/%d ★" % [s[0], s[1]])
			world.add_child(holder)
			var side := 1.0 if int(info["x"]) >= 360 else -1.0
			_pin(holder, int(info["x"]), int(info["up"]), MARCO_SIZE, Vector2(side * 108.0, 0.0))
			continue
		var pole := ColorRect.new()
		pole.color = PILLAR
		pole.mouse_filter = Control.MOUSE_FILTER_IGNORE
		pole.position = Vector2(30, 0)
		pole.size = Vector2(12, 64)
		holder.add_child(pole)
		var plate := Kit.label("%d/%d ★" % [s[0], s[1]], 18, "CardText", false)
		plate.add_theme_color_override("font_color", TEXT_LIGHT)
		plate.mouse_filter = Control.MOUSE_FILTER_IGNORE
		plate.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		var box := StyleBoxFlat.new()
		box.bg_color = Color(0.05, 0.09, 0.05, 0.78)
		box.set_corner_radius_all(8)
		plate.add_theme_stylebox_override("normal", box)
		plate.position = Vector2.ZERO
		plate.size = Vector2(72, 36)
		holder.add_child(plate)
		world.add_child(holder)
		var out := 1.0 if int(info["x"]) >= 360 else -1.0
		_pin(holder, int(info["x"]), int(info["up"]), Vector2(72, 64), Vector2(out * 84.0, -8.0))


## Marco com a arte aprovada: o texto "N/60 ★" vai sobre a placa em branco.
func _add_marco_art(holder: Control, tex: Texture2D, text: String) -> void:
	var img := TextureRect.new()
	img.texture = tex
	img.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	img.stretch_mode = TextureRect.STRETCH_SCALE
	img.mouse_filter = Control.MOUSE_FILTER_IGNORE
	img.size = MARCO_SIZE
	holder.add_child(img)
	var plate := Kit.label(text, 17, "", false)
	plate.add_theme_color_override("font_color", INK)
	plate.add_theme_constant_override("outline_size", 0)
	plate.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	plate.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	plate.mouse_filter = Control.MOUSE_FILTER_IGNORE
	plate.position = Vector2(18.0, 38.0)
	plate.size = Vector2(68.0, 28.0)
	holder.add_child(plate)


func _build_portals() -> void:
	# Arte aprovada dos portais e do cipó (null = reserva desenhada em código); lida uma vez por montagem.
	_portal_tex = {1: TrailArt.texture("portal_mata"), 2: TrailArt.texture("portal_rio")}
	_vine_tex = TrailArt.texture("cipo_fechado")
	for book: int in portal_info:
		if not _chapter_map.has(book):
			continue
		var ch: Dictionary = _chapter_map[book]
		var at: Dictionary = ch["portal"]
		var portal := _make_portal(book)
		world.add_child(portal)
		_pin(portal, int(at["x"]), int(at["up"]), Vector2(240, 160))
		portals[book] = portal


func _make_portal(book: int) -> Control:
	var row: Dictionary = portal_info[book]
	var state := str(row["state"])
	var closed := state in ["chave", "fechado", "em_breve"] or (state == "fim" and not bool(row["done"]))
	var portal := Control.new()
	portal.name = "Portal%d" % book
	portal.custom_minimum_size = Vector2(240, 160)
	portal.mouse_filter = Control.MOUSE_FILTER_PASS if state in ["chave", "fechado"] else Control.MOUSE_FILTER_IGNORE
	if state in ["chave", "fechado"]:
		portal.gui_input.connect(_on_portal_input.bind(book))
	var portal_art: Texture2D = _portal_tex.get(book)
	portal.draw.connect(_draw_portal.bind(portal, closed, state != "fim" and closed, portal_art))
	if closed and state != "fim" and portal_art != null and _vine_tex != null:
		var vine := TextureRect.new()  # cruza o vão (x 70..170 da caixa), acima do chão
		vine.texture = _vine_tex
		vine.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		vine.stretch_mode = TextureRect.STRETCH_SCALE
		vine.mouse_filter = Control.MOUSE_FILTER_IGNORE
		vine.size = Vector2(130.0, 48.0)
		vine.position = Vector2(55.0, 84.0)
		portal.add_child(vine)
	if closed and state != "fim":
		var lock := Kit.image("ui_cadeado", Vector2(48, 48))
		lock.size = Vector2(48, 48)
		lock.position = Vector2(96, 96)
		portal.add_child(lock)
	var text := _plate_text(book, row)
	if text != "":
		var plate := Kit.label(text, 22, "CardText", false)
		plate.add_theme_color_override("font_color", TEXT_LIGHT)
		plate.mouse_filter = Control.MOUSE_FILTER_IGNORE
		plate.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		var box := StyleBoxFlat.new()
		box.bg_color = Color(0.05, 0.09, 0.05, 0.82)
		box.set_corner_radius_all(10)
		box.content_margin_left = 8
		box.content_margin_right = 8
		plate.add_theme_stylebox_override("normal", box)
		plate.size = Vector2(240, 64 if text.contains("\n") else 36)
		plate.position = Vector2(0.0, 34.0)
		portal.add_child(plate)
	return portal


## Placa do portal (PROGRESSAO §23.3).
func _plate_text(book: int, row: Dictionary) -> String:
	var win := str(app.chapter_info(book)["win"]) if bool(row["done"]) else ""
	match str(row["state"]):
		"em_breve":
			return "%s\nEm breve." % win if win != "" else "Em breve."
		"chave":
			return "★ %d/%d" % [int(row["have"]), int(row["need"])]
		"fechado":
			return ""
	return win


func _draw_portal(portal: Control, closed: bool, vines: bool, art: Texture2D = null) -> void:
	if art != null:  # arte aprovada: vão de x 70..170 e chão em y ~157 (iguais nos dois portais)
		portal.draw_texture_rect(art, Rect2(Vector2.ZERO, Vector2(240, 160)), false)
		return
	portal.draw_rect(Rect2(0, 20, 28, 140), PILLAR)
	portal.draw_rect(Rect2(212, 20, 28, 140), PILLAR)
	var arch := PackedVector2Array()
	for i in 17:
		var a := PI + PI * float(i) / 16.0
		arch.append(Vector2(120.0 + 106.0 * cos(a), 44.0 + 40.0 * sin(a)))
	portal.draw_polyline(arch, PILLAR, 22.0, true)
	if not closed:
		return
	if vines:  # fechado com cadeado: cipós e cadeado
		for x in [70.0, 120.0, 170.0]:
			var line := PackedVector2Array()
			for j in 9:
				line.append(Vector2(x + (8.0 if j % 2 == 0 else -8.0), 40.0 + 15.0 * float(j)))
			portal.draw_polyline(line, VINE, 6.0, true)
	if vines and not Kit.art_on():
		_draw_lock(portal, Vector2(120.0, 118.0), 1.6)


func _build_treino() -> void:
	var r: Array = app.chapter_range(0)
	var progress := _progress(r)
	treino_btn = Kit.button("%s\n%d/%d fases · %d/%d ★" % [app.chapter_info(0)["name"], progress[0],
		progress[2], progress[1], progress[2] * 3], func() -> void: app.open_levels(0), 22, 320)
	treino_btn.name = "Treino"
	treino_btn.custom_minimum_size = Vector2(320, 100)
	var at: Dictionary = map["training"]
	world.add_child(treino_btn)
	_pin(treino_btn, int(at["x"]), int(at["up"]), Vector2(320, 100))


func _build_token() -> void:
	token = Control.new()
	token.name = "Token"
	token.mouse_filter = Control.MOUSE_FILTER_IGNORE
	token.size = Vector2(TOKEN_SIDE, TOKEN_SIDE)
	token.pivot_offset = Vector2(TOKEN_SIDE, TOKEN_SIDE) / 2.0
	_token_atlas = null
	var cat: RefCounted = Kit.catalog()
	if Kit.art_on() and cat != null and bool(cat.call("has_art", "caramelo")):
		var view := TextureRect.new()
		view.name = "CarameloArte"
		view.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		view.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		view.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_token_atlas = AtlasTexture.new()
		view.texture = _token_atlas
		view.size = token.size
		token.add_child(view)
	else:
		var row: Dictionary = Guardians.GUARDIANS["caramelo"]
		token.draw.connect(func() -> void: token.draw_circle(token.size / 2.0, 36.0, row["color"]))
		var letter := Kit.label(str(row["letter"]), 40, "CardText", false)
		letter.add_theme_color_override("font_color", Color(0.08, 0.1, 0.07))
		letter.add_theme_constant_override("outline_size", 0)
		letter.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		letter.mouse_filter = Control.MOUSE_FILTER_IGNORE
		letter.size = token.size
		token.add_child(letter)
	token.visible = token_id != ""
	world.add_child(token)


## "Fase atual": a pata no botão redondo (arte) ou o texto (sem arte). Canto de baixo à direita.
func _build_current() -> void:
	for c in current_btn.get_children():
		current_btn.remove_child(c)
		c.queue_free()
	var art := Kit.art_on()
	var w := 96.0 if art else 160.0
	var h := 96.0 if art else 72.0
	current_btn.text = "" if art else "Fase atual"
	current_btn.theme_type_variation = &"RoundButton" if art else StringName(Kit.PRIMARY)
	current_btn.custom_minimum_size = Vector2(w, h)
	current_btn.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	current_btn.offset_right = -24.0
	current_btn.offset_left = -24.0 - w
	current_btn.offset_bottom = -24.0
	current_btn.offset_top = -24.0 - h
	if art:
		var paw := Control.new()
		paw.mouse_filter = Control.MOUSE_FILTER_IGNORE
		paw.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		paw.draw.connect(_draw_paw.bind(paw))
		current_btn.add_child(paw)


func _draw_paw(paw: Control) -> void:
	var c := paw.size / 2.0
	paw.draw_set_transform(c + Vector2(0.0, 8.0), 0.0, Vector2(1.25, 1.0))
	paw.draw_circle(Vector2.ZERO, 12.0, OUTLINE)
	paw.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	for d: Vector2 in [Vector2(-15, -8), Vector2(-5, -17), Vector2(5, -17), Vector2(15, -8)]:
		paw.draw_circle(c + d + Vector2(0.0, 2.0), 7.0, OUTLINE)


# ------------------------------------------------------------------ caminho

func _update_path() -> void:
	if _walked == null:
		return
	var pts := PackedVector2Array()
	for key: String in _path_keys:
		pts.append(_key_center(key))
	var k := _path_keys.find(walk["from"] if walking else token_id)
	var walked := PackedVector2Array()
	for i in range(0, k + 1):
		walked.append(pts[i])
	_walked.points = walked if walked.size() >= 2 else PackedVector2Array()
	var ahead := PackedVector2Array()
	for i in range(maxi(k, 0), pts.size()):
		ahead.append(pts[i])
	_ahead.set_meta("pts", ahead)
	_ahead.position = Vector2.ZERO
	_ahead.size = world.size
	_ahead.queue_redraw()


## Bolinhas de raio 6 a cada 28 px no caminho que falta.
func _draw_ahead() -> void:
	var pts: PackedVector2Array = _ahead.get_meta("pts", PackedVector2Array())
	var color := Color(PATH_COLOR, 0.7)
	var carry := 0.0
	for i in range(pts.size() - 1):
		var a := pts[i]
		var b := pts[i + 1]
		var length := a.distance_to(b)
		var d := carry
		while d <= length:
			_ahead.draw_circle(a.lerp(b, d / length), 6.0, color)
			d += 28.0
		carry = d - length


# ------------------------------------------------------------------ token e caminhada

func _rest_offset(id: String) -> Vector2:
	var info: Dictionary = _info.get(id, {})
	var side := -1.0 if int(info.get("x", 0)) >= 360 else 1.0
	return Vector2(side * TOKEN_DX, TOKEN_DY)


func _walk_time() -> float:
	return WALK_PORTAL if bool(walk.get("portal", false)) else WALK_STEP


func _walk_center(u: float) -> Vector2:
	var from := str(walk["from"])
	var to := str(walk["to"])
	var a := node_center(from)
	var b := node_center(to)
	var p := a.lerp(b, u)
	if bool(walk["portal"]):
		var mid := portal_center(int(_info[from]["book"]))
		p = a.lerp(mid, u * 2.0) if u < 0.5 else mid.lerp(b, (u - 0.5) * 2.0)
	var off := _rest_offset(from).lerp(_rest_offset(to), u) * (1.0 - sin(PI * u))
	return p + off + Vector2(0.0, -HOP_H * absf(sin(float(HOPS) * PI * u)))


## Centro do token no mundo (o mesmo sistema de `node_center`).
func token_position() -> Vector2:
	if token_id == "" or not _info.has(token_id):
		return Vector2.ZERO
	if walking:
		return _walk_center(clampf(walk_t / _walk_time(), 0.0, 1.0))
	return node_center(token_id) + _rest_offset(token_id)


func _update_token() -> void:
	if token == null:
		return
	token.visible = token_id != "" and _info.has(token_id)
	if not token.visible:
		return
	token.position = token_position() - token.size / 2.0
	if _token_atlas != null:
		var cat: RefCounted = Kit.catalog()
		var path := str(cat.call("texture_path", "caramelo"))
		if _token_atlas.atlas == null or _token_atlas.atlas.resource_path != path:
			_token_atlas.atlas = load(path)
		var region: Rect2 = cat.call("frame_region", "caramelo", trail_t)
		if _token_atlas.region != region:
			_token_atlas.region = region
		Looks.dress(token.get_node("CarameloArte"), Looks.coat, Looks.scarf)


func _process(delta: float) -> void:
	if is_visible_in_tree():
		advance_trail(delta)


## Relógios da trilha (sem Tween): token parado, anel do nó atual, caminhada, pop e tremida.
func advance_trail(dt: float) -> void:
	if nodes.is_empty():
		return
	trail_t += dt
	var pop_dt := 0.0
	if walking:
		walk_t += dt
		if walk_t >= _walk_time():
			_end_walk(walk_t - _walk_time())
	else:
		pop_dt = dt
	_advance_pop(pop_dt)
	_advance_shake(dt)
	_update_token()
	for id: String in nodes:
		if node_state(id) == "atual":
			(nodes[id] as Button).queue_redraw()


## Fim da caminhada: token no lugar, caminho pisado até `to` e, se não foi pulada, o pop.
func _end_walk(over: float) -> void:
	walking = false
	walk_t = _walk_time()
	_pop_nodes = []
	if over >= 0.0:
		_pop_t = over
		var to := str(walk["to"])
		if nodes.has(to):
			_pop_nodes.append(nodes[to])
		if bool(walk["portal"]) and _info.has(to) and banner_labels.has(int(_info[to]["book"])):
			_pop_nodes.append(banner_labels[int(_info[to]["book"])])
	_update_path()


## Qualquer toque durante a caminhada só a termina (token no fim, sem pop).
func skip_walk() -> void:
	if not walking:
		return
	_end_walk(-1.0)
	_pop_t = -1.0
	_update_token()


func _advance_pop(dt: float) -> void:
	if _pop_t < 0.0:
		return
	_pop_t += dt
	var factor := 1.0
	if _pop_t < POP:
		factor = 1.0 + 0.12 * sin(PI * _pop_t / POP)
	for n: Control in _pop_nodes:
		if is_instance_valid(n):
			n.scale = Vector2.ONE * factor
	if _pop_t >= POP:
		_pop_t = -1.0
		_pop_nodes = []


func _advance_shake(dt: float) -> void:
	for id: String in _shake.keys():
		var t: float = float(_shake[id]) + dt
		var button: Button = nodes.get(id)
		if button == null:
			_shake.erase(id)
			continue
		var rest := node_center(id) - button.size / 2.0
		if t >= SHAKE:
			_shake.erase(id)
			button.position = rest
		else:
			_shake[id] = t
			button.position = rest + Vector2(6.0 * sin(TAU * 3.0 * t / SHAKE), 0.0)


# ------------------------------------------------------------------ rolagem e "Fase atual"

func _focus_up() -> int:
	if walking and _info.has(str(walk["from"])) and _info.has(str(walk["to"])):
		return floori((int(_info[str(walk["from"])]["up"]) + int(_info[str(walk["to"])]["up"])) * 0.5)
	if _info.has(focus_id):
		return int(_info[focus_id]["up"])
	if _info.has(token_id):
		return int(_info[token_id]["up"])
	if not _info.is_empty():
		return int(_info[_info.keys()[0]]["up"])
	return 0


## Rola até o foco (23.6). Sem vista medida ainda, espera o `resized` da rolagem.
func apply_focus() -> void:
	if scroll.size.y <= 0.0:
		_pending_focus = true
		return
	_pending_focus = false
	_sort_scroll()
	var ratio := 0.5 if walking else TrailState.FOCUS_RATIO
	scroll.scroll_vertical = TrailState.focus_scroll(_focus_up(), content_h, scroll.size.y, ratio)
	_sort_scroll()
	_update_current()


func _sort_scroll() -> void:
	scroll.notification(Container.NOTIFICATION_SORT_CHILDREN)


func _on_view_resized() -> void:
	if _pending_focus:
		apply_focus.call_deferred()


func _on_scrolled(_value: float) -> void:
	_update_current()


func _update_current() -> void:
	var far := false
	if token_id != "" and _info.has(token_id) and scroll.size.y > 0.0:
		far = TrailState.far_from_view(int(_info[token_id]["up"]), content_h, float(scroll.scroll_vertical), scroll.size.y)
	current_btn.visible = far


## Toque em "Fase atual": volta o token a 62% da vista, na hora, sem animação.
func go_current() -> void:
	if token_id == "" or not _info.has(token_id):
		return
	_sort_scroll()
	scroll.scroll_vertical = TrailState.focus_scroll(int(_info[token_id]["up"]), content_h, scroll.size.y)
	_sort_scroll()
	_update_current()


# ------------------------------------------------------------------ toques

func _on_node_pressed(id: String) -> void:
	press_node(id)


## Durante a caminhada o toque só a pula: não abre fase nem rola. Num nó bloqueado ainda avisa
## por que (mensagem e tremida não mudam estado nem navegam).
func press_node(id: String) -> void:
	if walking:
		skip_walk()
		if node_state(id) != "bloqueada":
			return
	set_msg("")
	if not _info.has(id):
		return
	if node_state(id) == "bloqueada":
		_shake[id] = 0.0
		set_msg(_blocked_message(int(_info[id]["book"])))
		return
	for i in app.levels.size():
		if str(app.levels[i]["id"]) == id:
			app.play_level(i)
			return


## Portal `chave` ou `fechado`: a mesma mensagem do nó bloqueado; os outros não fazem nada.
func press_portal(book: int) -> void:
	var state := str((portal_info.get(book, {}) as Dictionary).get("state", ""))
	if walking:
		skip_walk()
		if state != "chave" and state != "fechado":
			return
	set_msg("")
	if state == "chave" or state == "fechado":
		set_msg(_blocked_message(book + 1))


## `book` é o capítulo que o toque tentou abrir (PROGRESSAO §23.10).
func _blocked_message(book: int) -> String:
	if book >= 2 and portal_info.has(book - 1):
		var p: Dictionary = portal_info[book - 1]
		var missing := int(p["need"]) - int(p["have"])
		if str(p["state"]) == "chave" and missing > 0:
			return "Faltam %d ★ em %s para abrir %s." % [missing, app.chapter_info(book - 1)["name"],
				app.chapter_info(book)["name"]]
	return MSG_BLOCKED


## Toque no portal: só vale se o dedo não arrastou (a rolagem é do ScrollContainer).
func _on_portal_input(event: InputEvent, book: int) -> void:
	var click := event as InputEventMouseButton
	if click == null or click.button_index != MOUSE_BUTTON_LEFT:
		return
	if click.pressed:
		_tap_from = click.global_position
	elif click.global_position.distance_to(_tap_from) <= TAP_SLOP:
		press_portal(book)


func _on_world_input(event: InputEvent) -> void:
	var click := event as InputEventMouseButton
	if walking and click != null and click.pressed:
		skip_walk()
