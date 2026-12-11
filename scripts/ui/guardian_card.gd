extends Control
## Carta de guardião em camadas (protótipo visual, CARTAS_GUARDIOES.md).
## Uso: var card := GuardianCard.new(); card.size = ...; add_child(card); card.set_card({...})
## Chaves: category (Styles.Category), name, level, stars, power, reach,
## fragments, fragments_needed.
## Tudo é montado nas coordenadas da moldura (640x864) e escalado para caber no Control.

const Styles = preload("res://scripts/ui/guardian_card_styles.gd")
const Face = preload("res://scripts/ui/guardian_card_face.gd")

const DIR := "res://assets/ui/cartas/caramelo/"
const COMMON := "res://assets/ui/cartas/comum/"
const BACKGROUND := "res://assets/backgrounds/mata/mata_manha_v3.png"
const SH := "res://shaders/card/"

const CANVAS := Vector2(640, 864)
const WINDOW := Rect2(191, 165, 259, 303)
const WINDOW_SEED := Vector2i(320, 288)
const FRAME_RECT := Rect2(100, 46, 439, 770)
const BORDER_USED := Rect2(104, 55, 432, 759)
const WING_LEFT := Rect2(17, 16, 355, 419)
const WING_RIGHT := Rect2(396, 16, 355, 424)
const MEDAL := Rect2(16, 447, 299, 304)
const GEM := Rect2(336, 454, 201, 294)
const SIDE_MEDALS := [Rect2(46, 96, 168, 164), Rect2(428, 96, 166, 164)]
const PARALLAX := 16.0

## Inclinação de -1 a 1 em cada eixo. Com follow_pointer desligado, fica no valor atribuído.
var tilt := Vector2.ZERO
var follow_pointer := true

var _data := {}
var _stage: Node2D
var _layers: Array = []  # [{node, base, depth}]
var _holo: ShaderMaterial
var _glows: Array = []
var _category := 0
var _time := 0.0
var _pointer_idle := 99.0
var _pointer := Vector2.ZERO
static var _mask_cache: ImageTexture


func _init() -> void:
	custom_minimum_size = Vector2(320, 432)
	mouse_filter = Control.MOUSE_FILTER_PASS


func set_card(data: Dictionary) -> void:
	_data = data.duplicate(true)
	_category = int(_data.get("category", Styles.Category.BRONZE))
	_rebuild()


func _notification(what: int) -> void:
	if what == NOTIFICATION_RESIZED:
		_fit()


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
		# Sem toque há um tempo, a carta balança sozinha para mostrar a profundidade.
		var idle := Vector2(sin(_time * 0.9) * 0.55, sin(_time * 0.6) * 0.3)
		var target := _pointer if _pointer_idle < 2.5 else idle
		tilt = tilt.lerp(target, minf(1.0, delta * 6.0))
	_apply_tilt()
	_pulse()


func _apply_tilt() -> void:
	for layer in _layers:
		var node: Node2D = layer["node"]
		var base: Vector2 = layer["base"]
		var depth: float = layer["depth"]
		node.position = base + tilt * depth * PARALLAX
	if _holo:
		_holo.set_shader_parameter("tilt", tilt)


func _pulse() -> void:
	var wave := 0.5 + 0.5 * sin(_time * 2.6)
	for glow in _glows:
		var sprite: Sprite2D = glow
		sprite.modulate.a = 0.45 + 0.4 * wave


func _fit() -> void:
	if _stage == null:
		return
	var k := minf(size.x / CANVAS.x, size.y / CANVAS.y)
	_stage.scale = Vector2(k, k)
	_stage.position = (size - CANVAS * k) * 0.5


func _rebuild() -> void:
	if _stage:
		_stage.queue_free()
	_layers.clear()
	_glows.clear()
	_holo = null
	_stage = Node2D.new()
	add_child(_stage)
	var style: Dictionary = Styles.TABLE[_category]
	var ultimate := _category == Styles.Category.ULTIMATE
	if ultimate:
		_build_epic_back()
	var card := _group(_stage, 0.0)
	_build_backing(card, style)
	_build_border(card, style)
	_build_window(card, style)
	if _category >= Styles.Category.OURO:
		_build_wings(card, style)
	_build_frame(card, style)
	_build_ornaments(card, style)
	if ultimate:
		_build_halo(card)
	var face: Node2D = Face.new()
	face.data = _data
	face.category_name = Styles.NAMES[_category]
	face.accent = style["gem"] if style["gem_lit"] else style["metal"]
	face.z_index = 1  # as faíscas passam por trás do texto
	card.add_child(face)
	if int(style["particles"]) > 0:
		_build_front_particles(style)
	_fit()
	_apply_tilt()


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


func _material(shader_name: String, params: Dictionary) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = load(SH + shader_name + ".gdshader")
	for key in params:
		m.set_shader_parameter(key, params[key])
	return m


func _metal(style: Dictionary, gain := 1.35) -> ShaderMaterial:
	return _material("metal_tint", {
		"metal": style["metal"], "gain": gain,
		"iridescence": style["iridescence"], "shine": style["shine"],
	})


## Aura girando e ornamento épico: ficam atrás de tudo (só Ultimate).
func _build_epic_back() -> void:
	var aura := ColorRect.new()
	aura.size = Vector2(900, 1040)
	aura.position = CANVAS * 0.5 - aura.size * 0.5
	aura.mouse_filter = Control.MOUSE_FILTER_IGNORE
	aura.material = _material("aura", {})
	_group(_stage, -1.2).add_child(aura)
	var ornament: Texture2D = load(DIR + "ornamento_epico.png")
	var grown := CANVAS * 1.08
	var rect := Rect2((CANVAS - grown) * 0.5 + Vector2(0, -22), grown)
	var layer := _group(_stage, -0.7)
	_sprite(layer, ornament, rect)
	var glow := _sprite(layer, ornament, rect)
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
		s.material = _metal(style, 1.4)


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
	var panel := Panel.new()
	panel.position = Vector2(121, 72)
	panel.size = Vector2(398, 724)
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
	var texture: Texture2D = load(COMMON + "borda_metal.png")
	var k := FRAME_RECT.size / BORDER_USED.size
	var rect := Rect2(FRAME_RECT.position - BORDER_USED.position * k, CANVAS * k)
	_sprite(card, texture, rect).material = _metal(style, 1.55)


func _build_window(card: Node2D, style: Dictionary) -> void:
	var clip := _sprite(card, _window_mask(), Rect2(Vector2.ZERO, CANVAS))
	clip.clip_children = CanvasItem.CLIP_CHILDREN_ONLY
	# A máscara está em escala 1, então os filhos usam as coordenadas da moldura.
	_build_scenery(clip, style)
	if float(style["rays"]) > 0.0:
		var rays := ColorRect.new()
		rays.position = WINDOW.position - Vector2(8, 8)
		rays.size = WINDOW.size + Vector2(16, 16)
		rays.mouse_filter = Control.MOUSE_FILTER_IGNORE
		rays.material = _material("rays", {
			"strength": style["rays"], "ray_color": style["ray_color"],
		})
		clip.add_child(rays)
	if int(style["particles"]) > 0:
		var area := Rect2(WINDOW.position, WINDOW.size)
		_particles(_group(clip, 0.0), area, int(style["particles"]) / 2, style, 0.7)
	_build_pose(clip, style)
	_build_fern(clip, style)


func _build_scenery(clip: Node2D, style: Dictionary) -> void:
	var texture: Texture2D = load(BACKGROUND)
	var source := texture.get_size()
	var k := maxf(WINDOW.size.x / source.x, WINDOW.size.y / source.y) * 1.18
	var drawn := source * k
	var at := WINDOW.get_center() - drawn * Vector2(0.5, 0.52)
	var layer := _group(clip, -0.55)
	_sprite(layer, texture, Rect2(at, drawn)).material = _material("scene_light", {
		"saturation": style["saturation"], "brightness": style["brightness"],
		"tint_top": style["tint_top"], "tint_bottom": style["tint_bottom"],
		"fog_color": style["fog_color"], "fog": style["fog"],
		"night_stars": style["stars_sky"],
	})


func _build_pose(clip: Node2D, style: Dictionary) -> void:
	var file := "pose_ultimate.png" if _category == Styles.Category.ULTIMATE else "pose_carta.png"
	var texture: Texture2D = load(DIR + file)
	var used := Rect2(texture.get_image().get_used_rect())
	var box := WINDOW.size * Vector2(0.90, 0.76)
	var k := minf(box.x / used.size.x, box.y / used.size.y)
	var drawn := used.size * k
	var bottom := WINDOW.end.y - WINDOW.size.y * 0.06
	var rect := Rect2(Vector2(WINDOW.get_center().x - drawn.x * 0.5, bottom - drawn.y), drawn)
	var layer := _group(clip, 0.28)
	var shadow := _sprite(layer, _dot_texture(), Rect2(
			Vector2(rect.get_center().x - drawn.x * 0.48, bottom - 17), Vector2(drawn.x * 0.96, 30)))
	shadow.modulate = Color(0.05, 0.04, 0.0, 0.6)
	if _category == Styles.Category.ULTIMATE:
		var halo := _sprite(layer, _dot_texture(), rect.grow(34))
		halo.material = _additive()
		halo.self_modulate = Color(1.0, 0.80, 0.45)
		_glows.append(halo)
	_sprite(layer, texture, rect, used).modulate = style["pose_tint"]


func _build_fern(clip: Node2D, style: Dictionary) -> void:
	var texture: Texture2D = load(DIR + "primeiro_plano.png")
	var region := Rect2(0, 466, 640, 398)
	var width := WINDOW.size.x * 1.14
	var drawn := Vector2(width, width * region.size.y / region.size.x)
	var at := Vector2(WINDOW.get_center().x - width * 0.5, WINDOW.end.y - drawn.y * 0.70)
	var fern := _sprite(_group(clip, 0.65), texture, Rect2(at, drawn), region)
	var light: Color = style["tint_bottom"]
	fern.modulate = Color.WHITE.lerp(light, 0.65)


## Ordem de baixo para cima: moldura, Ouro, Platina, Prata (níveis cumulativos).
func _build_frame(card: Node2D, style: Dictionary) -> void:
	var frame: Texture2D = load(DIR + "moldura.png")
	var full := Rect2(Vector2.ZERO, CANVAS)
	_sprite(card, frame, full)
	if float(style["holo"]) > 0.0:
		_holo = _material("holo", {
			"strength": style["holo"], "colorful": style["holo_colorful"],
		})
		_sprite(card, frame, full).material = _holo
	if _category >= Styles.Category.OURO:
		_sprite(card, load(DIR + "ouro_flora.png"), full)
	if _category >= Styles.Category.PLATINA:
		_sprite(card, load(DIR + "platina_cristais.png"), full)
	if _category >= Styles.Category.PRATA:
		var silver: Texture2D = load(DIR + "prata_motivo.png")
		for medal in SIDE_MEDALS:
			var r: Rect2 = medal
			_sprite(card, silver, r, r)


func _build_ornaments(card: Node2D, style: Dictionary) -> void:
	var sheet: Texture2D = load(COMMON + "folha_metal.png")
	var lit: bool = style["gem_lit"]
	var gem_color: Color = style["gem"]
	for x in [158.0, 483.0]:
		var center := Vector2(x, 362)
		if lit:
			var glow := _sprite(card, _dot_texture(), Rect2(center - Vector2(36, 42), Vector2(72, 84)))
			glow.material = _additive()
			glow.self_modulate = gem_color
			_glows.append(glow)
		var gem := _sprite(card, sheet, Rect2(center - Vector2(15, 22), Vector2(30, 44)), GEM)
		gem.material = _material("metal_tint", {
			"metal": gem_color, "gain": 1.45 if lit else 0.9,
			"shine": 0.5 if lit else 0.0, "iridescence": 0.0,
		})
	# Medalhões de baixo: da Platina em diante os cristais ocupam esses cantos.
	if _category == Styles.Category.PRATA or _category == Styles.Category.OURO:
		for x in [142.0, 498.0]:
			var rect := Rect2(Vector2(x - 27, 757), Vector2(54, 55))
			_sprite(card, sheet, rect, MEDAL).material = _metal(style, 1.4)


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


## Máscara do arco: flood fill no alfa da moldura, alargada 3 px para entrar sob a madeira.
func _window_mask() -> ImageTexture:
	if _mask_cache:
		return _mask_cache
	var frame: Texture2D = load(DIR + "moldura.png")
	var source := frame.get_image()
	if source.is_compressed():
		source.decompress()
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
	_mask_cache = ImageTexture.create_from_image(mask)
	return _mask_cache
