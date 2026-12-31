extends RefCounted
## Festa da vitória (enfeite `vitoria`, MONETIZACAO §3): muda só as partículas do painel de vitória.
## Sem enfeite, o estouro padrão do P54 fica como está.

const SIZE := 16

static var _shapes := {}  # nome -> Texture2D


## Ajusta `p` ao estilo do enfeite. `width` = largura da tela, para o que cai de cima.
static func apply(p: CPUParticles2D, style: String, color: Color, width: float) -> void:
	match style:
		"folhas", "fitas":
			p.texture = _shape("folha" if style == "folhas" else "fita")
			p.color = color
			_rain(p, width)
			p.color_initial_ramp = _ramp([color, color.lightened(0.35), color.darkened(0.25)] if style == "folhas"
				else [Color("#E0409F"), Color("#FFC83D"), Color("#35C4E8"), Color("#4CC24A")])
		"confete":
			p.texture = _shape("quadrado")
			p.color = Color.WHITE
			p.amount = 60
			p.angular_velocity_min = -360.0
			p.angular_velocity_max = 360.0
			p.scale_amount_min = 0.7
			p.scale_amount_max = 1.2
			p.color_initial_ramp = _ramp([Color("#FF5FA8"), Color("#FFC83D"), Color("#35C4E8"), Color("#8CCB2E")])
		"luzes", "vagalumes":
			p.color = color
			p.amount = 26
			p.lifetime = 2.2
			p.explosiveness = 0.3
			p.gravity = Vector2(0, -60)
			p.spread = 180.0
			p.initial_velocity_min = 40.0
			p.initial_velocity_max = 170.0 if style == "luzes" else 90.0
			p.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
			p.emission_rect_extents = Vector2(width * 0.42, 150)


static func _rain(p: CPUParticles2D, width: float) -> void:
	p.amount = 44
	p.lifetime = 2.4
	p.explosiveness = 0.25
	p.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	p.emission_rect_extents = Vector2(width * 0.48, 10)
	p.direction = Vector2.DOWN
	p.spread = 30.0
	p.gravity = Vector2(0, 130)
	p.initial_velocity_min = 90.0
	p.initial_velocity_max = 190.0
	p.angular_velocity_min = -160.0
	p.angular_velocity_max = 160.0
	p.scale_amount_min = 1.0
	p.scale_amount_max = 1.7


static func _ramp(colors: Array) -> Gradient:
	var g := Gradient.new()
	g.interpolation_mode = Gradient.GRADIENT_INTERPOLATE_CONSTANT
	g.offsets = PackedFloat32Array(range(colors.size()).map(func(i): return float(i) / colors.size()))
	g.colors = PackedColorArray(colors)
	return g


## Forma branca de 16 px desenhada por código (a cor vem da partícula).
static func _shape(kind: String) -> Texture2D:
	if _shapes.has(kind):
		return _shapes[kind]
	var img := Image.create(SIZE, SIZE, false, Image.FORMAT_RGBA8)
	for y in SIZE:
		for x in SIZE:
			var v := Vector2(x + 0.5, y + 0.5) / SIZE * 2.0 - Vector2.ONE
			var inside := false
			match kind:
				"folha":  # duas curvas que se encontram nas pontas
					inside = absf(v.y) < 0.5 * (1.0 - v.x * v.x)
				"fita":
					inside = absf(v.y - 0.3 * sin(v.x * PI)) < 0.22
				_:
					inside = absf(v.x) < 0.7 and absf(v.y) < 0.45
			img.set_pixel(x, y, Color(1, 1, 1, 1.0 if inside else 0.0))
	_shapes[kind] = ImageTexture.create_from_image(img)
	return _shapes[kind]
