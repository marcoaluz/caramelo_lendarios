extends Control
## Carta de guardião em camadas (P47, CARTAS_GUARDIOES §1). Cena: scenes/ui/guardian_card.tscn.
## Uso: var card = SCENE.instantiate(); add_child(card); card.set_card(Data.from_profile(p, id))
## Chaves: as de guardian_card_data.from_profile; opcionais "category" (padrão: estrelas - 1) e
## "layers" (substitui a entrada de data/cartas.json).
## Tudo é montado nas coordenadas da moldura (640x864) e escalado para caber no Control.
## Carta grande: desenhada num SubViewport e inclinada por um shader de perspectiva.
## Miniatura (miniature = true antes de set_card): parada, sem shader e sem partículas.

const Styles = preload("res://scripts/ui/guardian_card_styles.gd")
const Face = preload("res://scripts/ui/guardian_card_face.gd")
const Guardians = preload("res://scripts/ui/guardian_card_guardians.gd")
const Data = preload("res://scripts/ui/guardian_card_data.gd")
const CodeFrame = preload("res://scripts/ui/guardian_card_frame.gd")
const Econ = preload("res://scripts/progress/economy.gd")
const Looks = preload("res://scripts/live/looks.gd")
const Cosmetics = preload("res://scripts/live/cosmetics.gd")
const CardBorder = preload("res://scripts/ui/card_border.gd")

const COMMON := "res://assets/ui/cartas/comum/"
const SH := "res://shaders/card/"

const CANVAS := Vector2(640, 864)
const WINDOW_SEED := Vector2i(320, 288)
const BORDER_USED := Rect2(104, 55, 432, 759)
const WING_LEFT := Rect2(17, 16, 355, 419)
const WING_RIGHT := Rect2(396, 16, 355, 424)
const MEDAL := Rect2(16, 447, 299, 304)
const GEM := Rect2(336, 454, 201, 294)
const PARALLAX := 16.0
## Área desenhada pela carta grande, com a folga do ornamento épico e das partículas.
const BLEED := Rect2(-130, -90, 900, 1040)
## Acelerômetro: m/s² para a inclinação máxima, e o mínimo que conta como movimento.
const ACCEL_RANGE := 2.5
const ACCEL_DEAD := 0.12

var miniature := false
## Enfeites da carta: IN_USE = os que o jogador está usando; as amostras da loja e do passe trocam.
const IN_USE := "*"
var border_id := IN_USE
var coat_id := IN_USE
## Inclinação de -1 a 1 em cada eixo. Com follow_pointer desligado, fica no valor atribuído.
var tilt := Vector2.ZERO
var follow_pointer := true

var _guardian := {}  # geometria
var _paths := {}  # camada -> res://
var _texts := {}
var _face_data := {}
var _nodes := {}  # nome da camada -> CanvasItem
var _sources := {}  # nome da camada -> res://
var _roots: Array[Node] = []
var _back: Node2D  # aura: atrás da carta, fora da perspectiva
var _stage: Node2D
var _view: SubViewport
var _screen: TextureRect
var _perspective: ShaderMaterial
var _layers: Array = []  # [{node, base, depth}]
var _holo: ShaderMaterial
var _glows: Array = []
var _category := 0
var _time := 0.0
var _pointer_idle := 99.0
var _pointer := Vector2.ZERO
var _accel_rest := Vector3.ZERO
static var _mask_cache := {}  # moldura -> ImageTexture
static var _used_cache := {}  # caminho -> Rect2
static var _round_cache := {}  # caminho + região -> ImageTexture


func _init() -> void:
	custom_minimum_size = Vector2(320, 432)
	mouse_filter = Control.MOUSE_FILTER_PASS


func _ready() -> void:
	_set_moving()


func set_card(data: Dictionary) -> void:
	var gid: String = data.get("guardian", "caramelo")
	var stars := int(data.get("stars", int(data.get("category", 0)) + 1))
	_category = clampi(int(data.get("category", stars - 1)), 0, Styles.NAMES.size() - 1)
	_guardian = Guardians.geometry(gid)
	var entry: Dictionary = data["layers"] if data.has("layers") else Data.entry_of(gid)
	_paths = Data.resolve_layers(gid, entry)
	_make_texts(data, gid, stars)
	if miniature:
		custom_minimum_size = Vector2(160, 216)
	_rebuild()
	_set_moving()


func category() -> int:
	return _category


## O que é desenhado: name, level, power, fragments, category (Strings) e stars (cheias).
func texts() -> Dictionary:
	return _texts.duplicate()


func reach_offsets() -> Array:
	var reach: Dictionary = _face_data.get("reach", {})
	var offsets: Array = reach.get("offsets", [])
	return offsets.duplicate()


## Nó de uma camada ("Aura", "Cenario", "Personagem", ...) ou null se a carta não a tem.
func layer(layer_name: String) -> CanvasItem:
	return _nodes.get(layer_name)


## Textura da camada; "" = desenhada em código ou ausente.
func layer_source(layer_name: String) -> String:
	return _sources.get(layer_name, "")


func _make_texts(data: Dictionary, gid: String, stars: int) -> void:
	var filled := clampi(stars, Econ.GUARDIAN_STARS_MIN, Econ.GUARDIAN_STARS_MAX)
	var have := int(data.get("fragments", 0))
	var need := int(data.get("fragments_needed", maxi(0, Econ.star_cost(filled))))
	_texts = {
		"name": str(data.get("name", Data.name_of(gid))),
		"level": str(int(data.get("level", 1))),
		"power": str(int(data.get("power", 1))),
		"fragments": "%d/%d" % [have, need] if need > 0 else str(have),
		"category": str(Econ.TIER_NAMES[_category]).to_upper(),
		"stars": filled,
	}
	var progress := 0.0
	if need > 0:
		progress = clampf(float(have) / float(need), 0.0, 1.0)
	elif filled == Econ.GUARDIAN_STARS_MAX:
		progress = 1.0
	_face_data = _texts.duplicate()
	_face_data["progress"] = progress
	_face_data["reach"] = Data.reach_of(gid)


## Só a carta grande se mexe e ouve o ponteiro.
func _set_moving() -> void:
	set_process(not miniature)
	set_process_input(not miniature)


func _notification(what: int) -> void:
	if what == NOTIFICATION_RESIZED:
		_fit()
	elif what == NOTIFICATION_VISIBILITY_CHANGED and _view:
		_view.render_target_update_mode = (SubViewport.UPDATE_ALWAYS if is_visible_in_tree()
				else SubViewport.UPDATE_DISABLED)


func _input(event: InputEvent) -> void:
	if not follow_pointer:
		return
	if event is InputEventMouseMotion or event is InputEventScreenDrag:
		var local: Vector2 = get_global_transform_with_canvas().affine_inverse() * event.position
		_pointer = ((local - size * 0.5) / (size * 0.5)).clampf(-1.0, 1.0)
		_pointer_idle = 0.0


func _process(delta: float) -> void:
	_time += delta
	_pointer_idle += delta
	if follow_pointer:
		tilt = tilt.lerp(_tilt_target(delta), minf(1.0, delta * 6.0))
	_apply_tilt()
	_pulse()


## Arrastar tem prioridade; depois o celular inclinado; parada, a carta balança sozinha para
## mostrar a profundidade.
func _tilt_target(delta: float) -> Vector2:
	var leaning := _accelerometer_tilt(delta)
	if _pointer_idle < 2.5:
		return _pointer
	if leaning.length() > ACCEL_DEAD:
		return leaning
	return Vector2(sin(_time * 0.9) * 0.55, sin(_time * 0.6) * 0.3)


## Diferença para a posição em que o celular vem sendo segurado (zero sem sensor).
func _accelerometer_tilt(delta: float) -> Vector2:
	var reading := Input.get_accelerometer()
	if reading.is_zero_approx():
		return Vector2.ZERO
	if _accel_rest.is_zero_approx():
		_accel_rest = reading
	_accel_rest = _accel_rest.lerp(reading, minf(1.0, delta * 0.5))
	var off := reading - _accel_rest
	return (Vector2(off.x, -off.y) / ACCEL_RANGE).clampf(-1.0, 1.0)


func _apply_tilt() -> void:
	for layer in _layers:
		var node: Node2D = layer["node"]
		var base: Vector2 = layer["base"]
		var depth: float = layer["depth"]
		node.position = base + tilt * depth * PARALLAX
	if _holo:
		_holo.set_shader_parameter("tilt", tilt)
	if _perspective:
		_perspective.set_shader_parameter("tilt", tilt)


func _pulse() -> void:
	var wave := 0.5 + 0.5 * sin(_time * 2.6)
	for glow in _glows:
		var sprite: Sprite2D = glow
		sprite.modulate.a = 0.45 + 0.4 * wave


func _fit() -> void:
	if _stage == null:
		return
	var k := minf(size.x / CANVAS.x, size.y / CANVAS.y)
	var origin := (size - CANVAS * k) * 0.5
	if _back:
		_back.scale = Vector2(k, k)
		_back.position = origin
	if _view == null:
		_stage.scale = Vector2(k, k)
		_stage.position = origin
		return
	# O SubViewport tem a resolução da tela e cai em pixels inteiros, para não borrar.
	var density := 1.0
	if is_inside_tree():
		density = clampf(get_viewport().get_final_transform().get_scale().x, 0.5, 2.0)
	var corner := ((origin + BLEED.position * k) * density).floor() / density
	var pixels := Vector2i((BLEED.size * k * density).ceil()).max(Vector2i(2, 2))
	_view.size = pixels
	_stage.scale = Vector2(k, k) * density
	_stage.position = (origin - corner) * density
	_screen.position = corner
	_screen.size = Vector2(pixels) / density
	_perspective.set_shader_parameter("rect_size", _screen.size)


func _rebuild() -> void:
	for node in _roots:
		remove_child(node)
		node.queue_free()
	_roots.clear()
	_nodes.clear()
	_sources.clear()
	_layers.clear()
	_glows.clear()
	_holo = null
	_back = null
	_view = null
	_screen = null
	_perspective = null
	var style: Dictionary = Styles.TABLE[_category]
	var ultimate := _category == Styles.Category.ULTIMATE
	if ultimate:
		_build_aura()
	_build_stage()
	if ultimate:
		_build_epic_ornament()
	var card := _group(_stage, 0.0)
	_build_backing(card, style)
	_build_border(card, style)
	_build_window(card, style)
	if _guardian["wings"] and _category >= Styles.Category.OURO:
		_build_wings(card, style)
	_build_frame(card, style)
	_build_ornaments(card, style)
	_build_extra_border(card)
	if ultimate and _guardian["halo"]:
		_build_halo(card)
	_build_face(card, style)
	if int(style["particles"]) > 0 and not miniature:
		_build_front_particles(style)
	_fit()
	_apply_tilt()


func _add_root(node: Node) -> void:
	add_child(node)
	_roots.append(node)


## Miniatura: desenha direto. Carta grande: SubViewport + TextureRect com a perspectiva.
func _build_stage() -> void:
	_stage = Node2D.new()
	if miniature:
		_add_root(_stage)
		return
	_view = SubViewport.new()
	_view.transparent_bg = true
	_view.disable_3d = true
	_view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	_view.add_child(_stage)
	_add_root(_view)
	_screen = TextureRect.new()
	_screen.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_screen.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_screen.texture = _view.get_texture()
	_perspective = _material("perspective", {})
	_screen.material = _perspective
	_add_root(_screen)


func _build_face(card: Node2D, style: Dictionary) -> void:
	var face: Node2D = Face.new()
	if miniature:
		face.use_flat_name()
	face.data = _face_data
	face.accent = style["gem"] if style["gem_lit"] else style["metal"]
	face.z_index = 1  # as faíscas passam por trás do texto
	card.add_child(face)
	_nodes["Textos"] = face


func _group(parent: Node, depth: float, base := Vector2.ZERO) -> Node2D:
	var node := Node2D.new()
	node.position = base
	parent.add_child(node)
	_layers.append({"node": node, "base": base, "depth": depth})
	return node


func _sprite(parent: Node, texture: Texture2D, rect: Rect2, region := Rect2()) -> Sprite2D:
	var s := Sprite2D.new()
	s.texture = texture
	s.centered = false
	s.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	var source := texture.get_size()
	if region.has_area():
		s.region_enabled = true
		s.region_rect = region
		s.region_filter_clip_enabled = true
		source = region.size
	s.position = rect.position
	s.scale = rect.size / source
	parent.add_child(s)
	return s


## Textura da camada, ou null se o guardião não tem essa peça.
func _art(key: String) -> Texture2D:
	var path: String = _paths[key]
	return load(path) if path != "" else null


func _register(layer_name: String, node: CanvasItem, key := "") -> void:
	_nodes[layer_name] = node
	if key != "":
		_sources[layer_name] = _paths[key]


func _material(shader_name: String, params: Dictionary) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = load(SH + shader_name + ".gdshader")
	for key in params:
		m.set_shader_parameter(key, params[key])
	return m


## Tinge uma peça neutra com o metal; na miniatura (sem shader) é só um modulate.
func _tint(item: CanvasItem, metal: Color, gain: float, iridescence: float, shine: float) -> void:
	if miniature:
		item.self_modulate = metal.lightened(0.25)
		return
	item.material = _material("metal_tint", {
		"metal": metal, "gain": gain, "iridescence": iridescence, "shine": shine,
	})


func _metal(item: CanvasItem, style: Dictionary, gain := 1.35) -> void:
	_tint(item, style["metal"], gain, style["iridescence"], style["shine"])


## Aura girando atrás de tudo (só Ultimate); parada na miniatura.
func _build_aura() -> void:
	_back = Node2D.new()
	_add_root(_back)
	var area := Rect2(CANVAS * 0.5 - Vector2(450, 520), Vector2(900, 1040))
	var group := _group(_back, -1.2)
	if miniature:
		var glow := _sprite(group, _dot_texture(), area)
		glow.self_modulate = Color(0.95, 0.70, 1.0, 0.7)
		_register("Aura", glow)
		return
	var aura := ColorRect.new()
	aura.size = area.size
	aura.position = area.position
	aura.mouse_filter = Control.MOUSE_FILTER_IGNORE
	aura.material = _material("aura", {})
	group.add_child(aura)
	_register("Aura", aura)


## Ornamento épico: atrás da carta (só Ultimate).
func _build_epic_ornament() -> void:
	var ornament := _art("ornamento_epico")
	if ornament == null:
		return
	var grown := CANVAS * 1.08
	var stretched := Rect2((CANVAS - grown) * 0.5 + Vector2(0, -22), grown)
	var rect: Rect2 = _guardian.get("epic_rect", stretched)
	var group := _group(_stage, -0.7)
	_register("Ornamento", _sprite(group, ornament, rect), "ornamento_epico")
	var glow := _sprite(group, ornament, rect)
	glow.material = _additive()
	glow.self_modulate = Color(1.0, 0.85, 0.55, 0.35)
	_glows.append(glow)


func _additive() -> CanvasItemMaterial:
	var m := CanvasItemMaterial.new()
	m.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	return m


func _build_wings(card: Node2D, style: Dictionary) -> void:
	var sheet: Texture2D = load(COMMON + "folha_metal.png")
	var left := _sprite(card, sheet, Rect2(152, 4, 142, 168), WING_LEFT)
	var right := _sprite(card, sheet, Rect2(348, 4, 142, 170), WING_RIGHT)
	for wing in [left, right]:
		var s: Sprite2D = wing
		_metal(s, style, 1.4)


## Auréola sobre o brasão (o ornamento épico fica escondido atrás da carta nessa altura).
func _build_halo(card: Node2D) -> void:
	var ring := PackedVector2Array()
	for i in 49:
		var a := TAU * i / 48.0
		ring.append(Vector2(321, 30) + Vector2(cos(a) * 74.0, sin(a) * 17.0))
	for pass_data in [[18.0, Color(1.0, 0.72, 0.25, 0.30)], [8.0, Color(1.0, 0.85, 0.40, 0.75)],
			[3.0, Color(1.0, 0.98, 0.85, 1.0)]]:
		var line := Line2D.new()
		line.points = ring
		line.width = pass_data[0]
		line.default_color = pass_data[1]
		line.antialiased = true
		card.add_child(line)


## Fundo escuro atrás da moldura, para não vazar a tela entre ela e a borda de metal.
func _build_backing(card: Node2D, style: Dictionary) -> void:
	var area: Rect2 = _guardian["backing"]
	var panel := Panel.new()
	panel.position = area.position
	panel.size = area.size
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var box := StyleBoxFlat.new()
	var metal: Color = style["metal"]
	box.bg_color = Color(0.13, 0.08, 0.06).lerp(metal, 0.16)
	box.set_corner_radius_all(26)
	box.shadow_color = Color(0, 0, 0, 0.5)
	box.shadow_size = 22
	box.shadow_offset = Vector2(0, 10)
	panel.add_theme_stylebox_override("panel", box)
	card.add_child(panel)


func _build_border(card: Node2D, style: Dictionary) -> void:
	var frame: Rect2 = _guardian["border"]
	if not frame.has_area():
		return
	var texture: Texture2D = load(COMMON + "borda_metal.png")
	var k := frame.size / BORDER_USED.size
	var rect := Rect2(frame.position - BORDER_USED.position * k, CANVAS * k)
	_metal(_sprite(card, texture, rect), style, 1.55)


## Borda enfeitada (MONETIZACAO §3), por cima do metal da categoria.
func _build_extra_border(card: Node2D) -> void:
	var item := Cosmetics.item(Looks.border if border_id == IN_USE else border_id)
	if item.is_empty():
		return
	var frame: Rect2 = _guardian["border"]
	var extra := CardBorder.new()
	card.add_child(extra)
	extra.setup((frame if frame.has_area() else Guardians.COMMON_BORDER_RECT).grow(-4), item, not miniature)
	_nodes["BordaEnfeite"] = extra


func _build_window(card: Node2D, style: Dictionary) -> void:
	var clip := _sprite(card, _window_mask(), Rect2(Vector2.ZERO, CANVAS))
	clip.clip_children = CanvasItem.CLIP_CHILDREN_ONLY
	# A máscara está em escala 1, então os filhos usam as coordenadas da moldura.
	_build_scenery(clip, style)
	var window: Rect2 = _guardian["window"]
	if float(style["rays"]) > 0.0 and not miniature:
		var rays := ColorRect.new()
		rays.position = window.position - Vector2(8, 8)
		rays.size = window.size + Vector2(16, 16)
		rays.mouse_filter = Control.MOUSE_FILTER_IGNORE
		rays.material = _material("rays", {
			"strength": style["rays"], "ray_color": style["ray_color"],
		})
		clip.add_child(rays)
	if int(style["particles"]) > 0 and not miniature:
		_particles(_group(clip, 0.0), window, int(style["particles"]) / 2, style, 0.7)
	_build_pose(clip, style)
	_build_foreground(clip, style)


func _build_scenery(clip: Node2D, style: Dictionary) -> void:
	var window: Rect2 = _guardian["window"]
	var texture := _art("cenario")
	var source := texture.get_size()
	var zoom: float = _guardian["scenery_zoom"]
	var anchor: Vector2 = _guardian["scenery_anchor"]
	var k := maxf(window.size.x / source.x, window.size.y / source.y) * zoom
	var drawn := source * k
	var at := window.get_center() - drawn * anchor
	var scenery := _sprite(_group(clip, -0.55), texture, Rect2(at, drawn))
	_register("Cenario", scenery, "cenario")
	if miniature:
		var top: Color = style["tint_top"]
		var light := top.lerp(style["tint_bottom"], 0.5) * float(style["brightness"])
		scenery.modulate = Color(light, 1.0)
		return
	scenery.material = _material("scene_light", {
		"saturation": style["saturation"], "brightness": style["brightness"],
		"tint_top": style["tint_top"], "tint_bottom": style["tint_bottom"],
		"fog_color": style["fog_color"], "fog": style["fog"],
		"night_stars": style["stars_sky"],
	})


func _build_pose(clip: Node2D, style: Dictionary) -> void:
	var key := "pose_ultimate" if _category == Styles.Category.ULTIMATE else "pose_carta"
	var window: Rect2 = _guardian["window"]
	var texture := _art(key)
	if texture == null:
		return
	var used := _used_rect(texture, int(_guardian["pose_alpha"]))
	var fit := Guardians.pose_fit(_guardian, _category == Styles.Category.ULTIMATE)
	var box_ratio: Vector2 = fit["box"]
	var box := window.size * box_ratio
	var k := minf(box.x / used.size.x, box.y / used.size.y)
	var drawn := used.size * k
	var margin: float = fit["margin"]
	var bottom := window.end.y - window.size.y * margin
	# A sombra fica sempre na linha dos pés, que é a da pose comum.
	var common_margin: float = _guardian["pose_margin"]
	var floor_y := window.end.y - window.size.y * common_margin
	var rect := Rect2(Vector2(window.get_center().x - drawn.x * 0.5, bottom - drawn.y), drawn)
	var group := _group(clip, 0.28)
	var shadow := _sprite(group, _dot_texture(), Rect2(
			Vector2(rect.get_center().x - drawn.x * 0.48, floor_y - 17), Vector2(drawn.x * 0.96, 30)))
	shadow.modulate = Color(0.05, 0.04, 0.0, 0.6)
	if _category == Styles.Category.ULTIMATE:
		var halo := _sprite(group, _dot_texture(), rect.grow(34))
		halo.material = _additive()
		halo.self_modulate = Color(1.0, 0.80, 0.45)
		_glows.append(halo)
	var pose := _sprite(group, texture, rect, used)
	pose.modulate = style["pose_tint"]
	_register("Personagem", pose, key)
	var coat := Looks.coat if coat_id == IN_USE else coat_id
	for part: Dictionary in Looks.overlays(texture.resource_path, coat, Looks.scarf if coat_id == IN_USE else ""):
		var over := _sprite(group, load(part["path"]), rect, used)
		over.modulate = (part["color"] as Color) * (style["pose_tint"] as Color)


## Retângulo dos pixels com alfa acima de min_alpha (0 = qualquer pixel visível). Vem pronto de
## data/cartas_medidas.json (tools/bake_cards.gd); medir no aparelho travava a tela.
func _used_rect(texture: Texture2D, min_alpha: int) -> Rect2:
	var key := "%s:%d" % [texture.resource_path, min_alpha]
	if _used_cache.is_empty():
		_used_cache = Data.baked_rects()
	if _used_cache.has(key):
		return _used_cache[key]
	var image := texture.get_image()
	if image == null:
		return Rect2(Vector2.ZERO, texture.get_size())
	if image.is_compressed():
		image.decompress()
	_used_cache[key] = compute_used_rect(image, min_alpha)
	return _used_cache[key]


static func compute_used_rect(image: Image, min_alpha: int) -> Rect2:
	if min_alpha > 0:
		image.convert(Image.FORMAT_RGBA8)
		var bytes := image.get_data()
		for i in range(3, bytes.size(), 4):
			if bytes[i] <= min_alpha:
				bytes[i] = 0
		image = Image.create_from_data(
				image.get_width(), image.get_height(), image.has_mipmaps(), Image.FORMAT_RGBA8, bytes)
	return Rect2(image.get_used_rect())


func _build_foreground(clip: Node2D, style: Dictionary) -> void:
	var window: Rect2 = _guardian["window"]
	var texture := _art("primeiro_plano")
	if texture == null:
		return
	var region: Rect2 = _guardian["front_region"]
	var width_ratio: float = _guardian["front_width"]
	var inside: float = _guardian["front_inside"]
	var width := window.size.x * width_ratio
	var drawn := Vector2(width, width * region.size.y / region.size.x)
	var at := Vector2(window.get_center().x - width * 0.5, window.end.y - drawn.y * inside)
	var front := _sprite(_group(clip, 0.65), texture, Rect2(at, drawn), region)
	var light: Color = style["tint_bottom"]
	front.modulate = Color.WHITE.lerp(light, 0.65)
	_register("PrimeiroPlano", front, "primeiro_plano")


## Ordem de baixo para cima: moldura, Ouro, Platina, Prata (níveis cumulativos).
func _build_frame(card: Node2D, style: Dictionary) -> void:
	var frame := _frame_texture()
	var full := Rect2(Vector2.ZERO, CANVAS)
	_register("Moldura", _sprite(card, frame, full), "moldura")
	if float(style["holo"]) > 0.0 and not miniature:
		_holo = _material("holo", {
			"strength": style["holo"], "colorful": style["holo_colorful"],
		})
		var shine := _sprite(card, frame, full)
		shine.material = _holo
		_register("Brilho", shine)
	var flora := _art("ouro_flora")
	if _category >= Styles.Category.OURO and flora:
		var clear: Rect2 = _guardian.get("flora_clear", Rect2())
		if clear.has_area():
			flora = _carve(flora, clear, 22.0)
		_register("OuroFlora", _sprite(card, flora, full), "ouro_flora")
	var crystals := _art("platina_cristais")
	if _category >= Styles.Category.PLATINA and crystals:
		_register("PlatinaCristais", _build_pieces(card, crystals, _guardian["platinum"]))
	var motif := _art("prata_motivo")
	if _category >= Styles.Category.PRATA and motif:
		_register("PrataMotivo", _build_pieces(card, motif, _guardian["silver"]))


func _frame_texture() -> Texture2D:
	var art := _art("moldura")
	return art if art else CodeFrame.texture(_guardian["window"])


func _build_pieces(card: Node2D, texture: Texture2D, pieces: Array) -> Node2D:
	var group := Node2D.new()
	card.add_child(group)
	for entry in pieces:
		var piece: Dictionary = entry
		var region: Rect2 = piece.get("region", Rect2(Vector2.ZERO, CANVAS))
		var offset: Vector2 = piece.get("offset", Vector2.ZERO)
		var at: Vector2 = piece.get("at", region.position + offset)
		var drawn: Vector2 = piece.get("size", region.size)
		var rect := Rect2(at, drawn)
		if piece.get("round", false):
			_sprite(group, _round_crop(texture, region), rect)
		else:
			_sprite(group, texture, rect, region)
	return group


## Apaga a textura dentro de um retângulo, com borda suave de `feather` px (a guirlanda não
## cruza o painel de textos). Resultado em cache.
func _carve(texture: Texture2D, hole: Rect2, feather: float) -> ImageTexture:
	var key := "carve:%s:%s" % [texture.resource_path, hole]
	if _round_cache.has(key):
		return _round_cache[key]
	var image := texture.get_image()
	if image.is_compressed():
		image.decompress()
	image.convert(Image.FORMAT_RGBA8)
	image.clear_mipmaps()
	var area := hole.grow(feather).intersection(Rect2(Vector2.ZERO, Vector2(image.get_size())))
	for y in range(int(area.position.y), int(area.end.y)):
		for x in range(int(area.position.x), int(area.end.x)):
			var dx := maxf(maxf(hole.position.x - x, x - hole.end.x), 0.0)
			var dy := maxf(maxf(hole.position.y - y, y - hole.end.y), 0.0)
			var keep := clampf(Vector2(dx, dy).length() / feather, 0.0, 1.0)
			var color := image.get_pixel(x, y)
			color.a *= keep
			image.set_pixel(x, y, color)
	image.generate_mipmaps()
	_round_cache[key] = ImageTexture.create_from_image(image)
	return _round_cache[key]


## Recorte circular (com borda suave) de uma região da textura.
func _round_crop(texture: Texture2D, region: Rect2) -> ImageTexture:
	var key := "%s:%s" % [texture.resource_path, region]
	if _round_cache.has(key):
		return _round_cache[key]
	var source := texture.get_image()
	if source.is_compressed():
		source.decompress()
	source.convert(Image.FORMAT_RGBA8)
	var image := source.get_region(Rect2i(region))
	image.clear_mipmaps()
	var center := Vector2(image.get_size()) * 0.5
	var radius := minf(center.x, center.y)
	for y in image.get_height():
		for x in image.get_width():
			var color := image.get_pixel(x, y)
			color.a *= clampf(radius - (Vector2(x, y) + Vector2(0.5, 0.5)).distance_to(center), 0.0, 1.0)
			image.set_pixel(x, y, color)
	image.generate_mipmaps()
	_round_cache[key] = ImageTexture.create_from_image(image)
	return _round_cache[key]


func _build_ornaments(card: Node2D, style: Dictionary) -> void:
	var sheet: Texture2D = load(COMMON + "folha_metal.png")
	var lit: bool = style["gem_lit"]
	var gem_color: Color = style["gem"]
	var gem_columns: Array = [158.0, 483.0] if _guardian["side_gems"] else []
	for x in gem_columns:
		var center := Vector2(x, 362)
		if lit:
			var glow := _sprite(card, _dot_texture(), Rect2(center - Vector2(36, 42), Vector2(72, 84)))
			glow.material = _additive()
			glow.self_modulate = gem_color
			_glows.append(glow)
		var gem := _sprite(card, sheet, Rect2(center - Vector2(15, 22), Vector2(30, 44)), GEM)
		_tint(gem, gem_color, 1.45 if lit else 0.9, 0.0, 0.5 if lit else 0.0)
	# Medalhões de baixo: da Platina em diante os cristais ocupam esses cantos.
	var medal_tier := _category == Styles.Category.PRATA or _category == Styles.Category.OURO
	if _guardian["corner_medals"] and medal_tier:
		for x in [142.0, 498.0]:
			var rect := Rect2(Vector2(x - 27, 757), Vector2(54, 55))
			_metal(_sprite(card, sheet, rect, MEDAL), style, 1.4)


func _build_front_particles(style: Dictionary) -> void:
	var area := Rect2(90, 100, 460, 700)
	if _category == Styles.Category.ULTIMATE:
		area = Rect2(30, 60, 580, 780)
	_particles(_group(_stage, 1.1), area, int(style["particles"]), style, 1.0)


func _particles(parent: Node2D, area: Rect2, amount: int, style: Dictionary, size_k: float) -> void:
	var p := CPUParticles2D.new()
	p.position = area.get_center()
	p.amount = maxi(1, amount)
	p.lifetime = 3.2
	p.preprocess = 3.2
	p.texture = _spark_texture()
	p.material = _additive()
	p.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	p.emission_rect_extents = area.size * 0.5
	p.direction = Vector2.UP
	p.spread = 35.0
	p.gravity = Vector2.ZERO
	p.initial_velocity_min = 8.0
	p.initial_velocity_max = 30.0
	p.scale_amount_min = 0.25 * size_k
	p.scale_amount_max = 0.75 * size_k
	var fade := Gradient.new()
	fade.offsets = PackedFloat32Array([0.0, 0.25, 0.7, 1.0])
	fade.colors = PackedColorArray([
		Color(1, 1, 1, 0), Color(1, 1, 1, 1), Color(1, 1, 1, 0.8), Color(1, 1, 1, 0),
	])
	p.color_ramp = fade
	var colors: Array = style["particle_colors"]
	var mix := Gradient.new()
	var offsets := PackedFloat32Array()
	var list := PackedColorArray()
	for i in colors.size():
		offsets.append(float(i) / maxf(1.0, colors.size() - 1.0))
		list.append(colors[i])
	mix.offsets = offsets
	mix.colors = list
	p.color_initial_ramp = mix
	parent.add_child(p)


## Bolinha macia (brilho e sombra).
func _dot_texture() -> GradientTexture2D:
	var g := Gradient.new()
	g.offsets = PackedFloat32Array([0.0, 0.45, 1.0])
	g.colors = PackedColorArray([Color(1, 1, 1, 0.95), Color(1, 1, 1, 0.5), Color(1, 1, 1, 0)])
	var t := GradientTexture2D.new()
	t.gradient = g
	t.width = 64
	t.height = 64
	t.fill = GradientTexture2D.FILL_RADIAL
	t.fill_from = Vector2(0.5, 0.5)
	t.fill_to = Vector2(0.5, 0.0)
	return t


## Faísca de quatro pontas para as partículas.
func _spark_texture() -> ImageTexture:
	var side := 32
	var image := Image.create(side, side, false, Image.FORMAT_RGBA8)
	for y in side:
		for x in side:
			var p := (Vector2(x, y) + Vector2(0.5, 0.5)) / side * 2.0 - Vector2.ONE
			var core := clampf(1.0 - p.length() * 2.2, 0.0, 1.0)
			var rays := clampf(1.0 - (sqrt(absf(p.x)) + sqrt(absf(p.y))), 0.0, 1.0) * 1.8
			image.set_pixel(x, y, Color(1, 1, 1, clampf(core + rays, 0.0, 1.0)))
	return ImageTexture.create_from_image(image)


## Máscara do arco. A pronta fica ao lado da moldura (`<moldura>_janela.png`, tools/bake_cards.gd);
## sem ela (moldura em código ou arte nova), é calculada na hora.
func _window_mask() -> Texture2D:
	var baked := mask_path(str(_paths["moldura"]))
	if baked != "" and ResourceLoader.exists(baked):
		return load(baked)
	var frame := _frame_texture()
	var key := "%s:%s" % [_paths["moldura"], _guardian["window"]]
	if _mask_cache.has(key):
		return _mask_cache[key]
	var source := frame.get_image()
	if source.is_compressed():
		source.decompress()
	_mask_cache[key] = ImageTexture.create_from_image(compute_mask(source))
	return _mask_cache[key]


static func mask_path(frame_path: String) -> String:
	return "" if frame_path == "" else frame_path.get_basename() + "_janela.png"


## Flood fill no alfa da moldura, alargado 3 px para entrar sob a madeira.
static func compute_mask(source: Image) -> Image:
	var w := source.get_width()
	var h := source.get_height()
	var inside := PackedByteArray()
	inside.resize(w * h)
	var queue: Array[Vector2i] = [WINDOW_SEED]
	inside[WINDOW_SEED.y * w + WINDOW_SEED.x] = 1
	while not queue.is_empty():
		var at: Vector2i = queue.pop_back()
		for step in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
			var n: Vector2i = at + step
			if n.x < 0 or n.y < 0 or n.x >= w or n.y >= h or inside[n.y * w + n.x] == 1:
				continue
			if source.get_pixelv(n).a < 0.5:
				inside[n.y * w + n.x] = 1
				queue.append(n)
	var mask := Image.create(w, h, false, Image.FORMAT_RGBA8)
	mask.fill(Color(1, 1, 1, 0))
	for y in h:
		for x in w:
			if inside[y * w + x] == 1:
				mask.fill_rect(Rect2i(x - 3, y - 3, 7, 7), Color.WHITE)
	return mask
