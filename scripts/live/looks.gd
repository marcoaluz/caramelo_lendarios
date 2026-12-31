extends RefCounted
## Enfeites em uso, num lugar só (MONETIZACAO §3): quem desenha o Caramelo ou uma carta pergunta
## aqui. `main.apply_looks` atualiza; sem loja (a demo) fica tudo no padrão. Só aparência.
##
## O Caramelo é pintado por cima da arte dele com folhas cinza de tools/make_pelo.py
## (`_pelo`, `_mancha`, `_claro`) e de tools/make_lenco.py (`_lenco`).

const Cosmetics = preload("res://scripts/live/cosmetics.gd")

const COAT_PARTS := ["pelo", "mancha", "claro"]  # na ordem de desenho e das cores em `coat`
const SPARKS := 7

static var coat := ""    # item do slot "pelo"
static var scarf := ""   # item do slot "lenco"
static var border := ""  # item do slot "borda"
static var _halo: GradientTexture2D
static var _files: Dictionary = {}  # caminho -> existe


static func apply(live: LiveState, on: bool) -> void:
	coat = live.using("pelo") if on else ""
	scarf = live.using("lenco") if on else ""
	border = live.using("borda") if on else ""


static func reset() -> void:
	coat = ""
	scarf = ""
	border = ""


## O que pintar por cima da imagem `path` do Caramelo: [{"path", "color"}], de baixo para cima.
static func overlays(path: String, coat_id: String, scarf_id: String) -> Array:
	var out: Array = []
	var colors := Cosmetics.coat_colors(coat_id)
	for k in colors.size():
		_add(out, path, COAT_PARTS[k], colors[k])
	if scarf_id != "":
		_add(out, path, "lenco", Cosmetics.color(scarf_id))
	return out


static func _add(out: Array, path: String, part: String, color: Color) -> void:
	var file := "%s_%s.png" % [path.get_basename(), part]
	if not _files.has(file):
		_files[file] = ResourceLoader.exists(file)
	if _files[file]:
		out.append({"path": file, "color": color})


## A mesma região na folha por cima, que pode ser menor que a original.
static func region_on(over: Texture2D, base: Texture2D, region: Rect2) -> Rect2:
	var k := over.get_size() / base.get_size()
	return Rect2(region.position * k, region.size * k)


## Veste um TextureRect que mostra um quadro do Caramelo (AtlasTexture): cria ou acerta as camadas
## filhas. Pode ser chamado a cada quadro.
static func dress(view: TextureRect, coat_id: String, scarf_id: String) -> void:
	var atlas := view.texture as AtlasTexture
	var parts: Array = []
	if atlas != null and atlas.atlas != null:
		parts = overlays(atlas.atlas.resource_path, coat_id, scarf_id)
	var old: Array = view.get_children().filter(func(c): return c.has_meta("camada"))
	for k in maxi(parts.size(), old.size()):
		if k >= parts.size():
			old[k].visible = false
			continue
		var t: TextureRect
		if k < old.size():
			t = old[k]
			t.visible = true
			t.modulate = parts[k]["color"]
			var at := t.texture as AtlasTexture
			if at.atlas.resource_path != str(parts[k]["path"]):
				at.atlas = load(parts[k]["path"])
			at.region = region_on(at.atlas, atlas.atlas, atlas.region)
		else:
			t = layer(parts[k]["path"], atlas.atlas, atlas.region, parts[k]["color"])
			t.name = "Camada%d" % k
			t.set_meta("camada", true)
			view.add_child(t)


## Camada para pôr dentro de um TextureRect que mostra `region` de `path`; preenche o pai.
static func layer(path: String, base: Texture2D, region: Rect2, color: Color) -> TextureRect:
	var atlas := AtlasTexture.new()
	atlas.atlas = load(path)
	atlas.region = region_on(atlas.atlas, base, region)
	var t := TextureRect.new()
	t.texture = atlas
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	t.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	t.modulate = color
	t.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	return t


# ------------------------------------------------------------------ brilho dos visuais especiais

## Luz atrás do Caramelo; `r` = raio. Sem brilho no item, não desenha nada.
static func draw_glow(ci: CanvasItem, coat_id: String, center: Vector2, r: float, t: float, a := 1.0) -> void:
	var c := Cosmetics.glow(coat_id)
	if c.a <= 0.0:
		return
	var beat := 0.85 + 0.15 * sin(t * 2.2)
	var half := Vector2.ONE * r * beat * 1.25
	ci.draw_texture_rect(_halo_texture(), Rect2(center - half, half * 2.0), false, Color(c, 0.62 * minf(a, 1.0)))


static func _halo_texture() -> Texture2D:
	if _halo == null:
		_halo = GradientTexture2D.new()
		_halo.gradient = Gradient.new()
		_halo.gradient.offsets = PackedFloat32Array([0.0, 0.45, 1.0])
		_halo.gradient.colors = PackedColorArray([Color.WHITE, Color(1, 1, 1, 0.55), Color(1, 1, 1, 0)])
		_halo.fill = GradientTexture2D.FILL_RADIAL
		_halo.fill_from = Vector2(0.5, 0.5)
		_halo.fill_to = Vector2(1.0, 0.5)
		_halo.width = 128
		_halo.height = 128
	return _halo


## Faíscas subindo em volta, por cima dele.
static func draw_sparks(ci: CanvasItem, coat_id: String, center: Vector2, r: float, t: float, a := 1.0) -> void:
	var c := Cosmetics.glow(coat_id)
	if c.a <= 0.0:
		return
	for k in SPARKS:
		var life := fposmod(t * (0.22 + 0.03 * (k % 3)) + k * 0.37, 1.0)
		var side := sin(k * 2.4 + t * 0.6) * (0.55 + 0.35 * fposmod(k * 0.61, 1.0))
		var at := center + Vector2(side, 0.75 - 1.7 * life) * r
		var s := r * (0.05 + 0.05 * fposmod(k * 0.43, 1.0)) * sin(PI * life)
		var col := Color(c.lightened(0.35 * (k % 2)), a * sin(PI * life))
		if s < 0.4:
			continue
		var thin := s * 0.32
		ci.draw_colored_polygon(PackedVector2Array([at + Vector2(0, -s * 1.7), at + Vector2(thin, -thin),
			at + Vector2(s * 1.7, 0), at + Vector2(thin, thin), at + Vector2(0, s * 1.7),
			at + Vector2(-thin, thin), at + Vector2(-s * 1.7, 0), at + Vector2(-thin, -thin)]), col)
