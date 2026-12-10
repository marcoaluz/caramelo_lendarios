extends RefCounted
## P-ARTE: desenha a arte dentro do `_draw` do tabuleiro (piso, moldura, sombra, sprites e
## efeitos) e guarda o estado das animações. Só visual: não lê nem altera nenhuma regra.
## Tempos em segundos de jogo: Engine.time_scale (velocidade 2×) já vale para o `delta`.

const Token = preload("res://scripts/ui/token.gd")

const GROUND := 0.88       # linha dos pés dentro da casa
const FPS_REDRAW := 8.0
const HIT_TIME := 0.3
const ACT_TIME := 0.35
const CHEER_TIME := 1.6
const EFFECT_TIME := 0.45
const RIM_PX := 2.5
const FADE_FROM := 0.65  # fração da animação em que o efeito começa a sumir
## Acima de 1 de propósito: clareia o próprio traço escuro e vira um halo creme.
const RIM_COLOR := Color(6.0, 5.8, 4.8, 0.2)
## Largura do efeito (em casas) e deslocamento a partir do centro da casa.
const EFFECT_LOOK := {
	"latido": {"width": 1.25, "offset": Vector2.ZERO},
	"splash": {"width": 1.3, "offset": Vector2(0, 0.05)},
	"redemoinho": {"width": 1.35, "offset": Vector2(0, -0.05), "glow": Color(0.97, 1.0, 0.80, 0.22)},
	"afogar": {"width": 0.5, "offset": Vector2(0, -0.1)},
	"impacto": {"width": 0.8, "offset": Vector2(0, 0.05)},
	"tonto": {"width": 0.75, "offset": Vector2(0, -0.45)},
}

var catalog: RefCounted:
	set(value):
		catalog = value
		_border_box = null
var clock := 0.0
var effects: Array = []  # {id, cell: Vector2, t, rot, scale, flip}
var punches := {}        # chave do personagem -> {kind, t, dir: Vector2}
var cheer_t := -1.0      # >= 0: guardiões comemorando
var poses := {}          # chave do personagem -> {id, anim, t, hold}: animação no lugar do parado
var _textures := {}
var _border_box: StyleBoxTexture  # reaproveitado entre quadros; refeito se o catálogo mudar
var _border_metrics: Dictionary = {}


func reset() -> void:
	effects = []
	punches = {}
	cheer_t = -1.0
	poses = {}


## Toca a animação `anim` no personagem `key`; false se ele não a tem. A mesma animação ainda
## em andamento não recomeça (o Turista desliza em vários `move` seguidos). Com `hold` fica no
## último quadro até `reset` (quem caiu).
func play(key: String, id: String, anim: String, hold := false) -> bool:
	if catalog == null or catalog.anim_entry(id, anim).is_empty():
		return false
	var now: Dictionary = poses.get(key, {})
	if now.get("anim", "") == anim and now["t"] < catalog.anim_duration(id, anim):
		now["hold"] = hold or now["hold"]
		return true
	poses[key] = {"id": id, "anim": anim, "t": 0.0, "hold": hold}
	return true


## Avança as animações; true quando o tabuleiro precisa ser redesenhado.
func advance(delta: float) -> bool:
	var tick := int(clock * FPS_REDRAW)
	clock += delta
	var busy := not effects.is_empty() or not punches.is_empty() or cheer_t >= 0.0
	for f in effects:
		f["t"] += delta
	effects = effects.filter(func(f): return f["t"] < _effect_life(f["id"]))
	for key in punches.keys():
		punches[key]["t"] += delta
		if punches[key]["t"] >= (HIT_TIME if punches[key]["kind"] == "hit" else ACT_TIME):
			punches.erase(key)
	for key in poses.keys():
		var p: Dictionary = poses[key]
		var duration: float = catalog.anim_duration(p["id"], p["anim"])
		busy = busy or p["t"] < duration
		p["t"] += delta
		if p["t"] >= duration and not p["hold"]:
			poses.erase(key)  # volta ao parado
	if cheer_t >= 0.0:
		cheer_t += delta
		if cheer_t >= CHEER_TIME:
			cheer_t = -1.0
	return busy or int(clock * FPS_REDRAW) != tick


## Efeito animado vive a animação inteira; o parado, EFFECT_TIME.
func _effect_life(id: String) -> float:
	var duration: float = catalog.effect_duration(id) if catalog != null else 0.0
	return duration if duration > 0.0 else EFFECT_TIME


static func effect_alpha(t: float, duration: float) -> float:
	return clampf((duration - t) / (duration * (1.0 - FADE_FROM)), 0.0, 1.0)


static func enemy_key(id: int) -> String:
	return "e%d" % id


static func guardian_key(cell: Vector2i) -> String:
	return "g%d,%d" % [cell.x, cell.y]


func punch(key: String, kind: String, dir := Vector2.ZERO) -> void:
	punches[key] = {"kind": kind, "t": 0.0, "dir": dir}


func add_effect(id: String, cell: Vector2, rot := 0.0, scale := 1.0, flip := false) -> void:
	if id != "" and EFFECT_LOOK.has(id):
		effects.append({"id": id, "cell": cell, "t": 0.0, "rot": rot, "scale": scale, "flip": flip})


func texture(path: String) -> Texture2D:
	if path == "":
		return null
	if not _textures.has(path):
		_textures[path] = load(path)
	return _textures[path]


# ------------------------------------------------------------------ piso e moldura

## Marca de chão (pegada, fogo) inteira dentro de `r`, sem distorcer; false se não houver arte.
func draw_mark(ci: CanvasItem, id: String, r: Rect2, color := Color.WHITE) -> bool:
	var tex := texture(catalog.mark_path(id))
	if tex == null:
		return false
	var size := tex.get_size() * minf(r.size.x / tex.get_width(), r.size.y / tex.get_height())
	ci.draw_texture_rect(tex, Rect2(r.get_center() - size / 2.0, size), false, color)
	return true


## Chama solta (recorte da marca de fogo) em `r`; false se não houver arte.
func draw_flame(ci: CanvasItem, r: Rect2) -> bool:
	var tex := texture(catalog.mark_path("fogo_chao"))
	var crop: Rect2 = catalog.flame_crop()
	if tex == null or not crop.has_area():
		return false
	ci.draw_texture_rect_region(tex, r, crop)
	return true


## Pedaço de `path` (textura que cobre `span` casas por lado) correspondente a `cell`.
func draw_floor(ci: CanvasItem, path: String, span: int, cell: Vector2i, r: Rect2, tint: Color) -> void:
	var tex := texture(path)
	if tex == null:
		return
	var part := tex.get_size() / span
	ci.draw_texture_rect_region(tex, r, Rect2(Vector2(cell.x % span, cell.y % span) * part, part), tint)


## Moldura em 9 fatias em volta de `grid`, com a madeira de `wood_px` de espessura.
func draw_border(ci: CanvasItem, grid: Rect2, wood_px: float, tint: Color) -> void:
	var tex := texture(catalog.border_path())
	if tex == null:
		return
	if _border_box == null:
		_border_metrics = catalog.border_metrics()
		_border_box = StyleBoxTexture.new()
		_border_box.texture = tex
		_border_box.set_texture_margin_all(float(_border_metrics["corner"]))
		_border_box.draw_center = false
	var m := _border_metrics
	var k: float = wood_px / float(m["wood"])
	_border_box.modulate_color = tint
	var outer := Rect2(
		grid.position / k - Vector2(float(m["left"]), float(m["top"])),
		grid.size / k + Vector2(float(m["left"]) + float(m["right"]), float(m["top"]) + float(m["bottom"])))
	ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2(k, k))
	ci.draw_style_box(_border_box, outer)
	ci.draw_set_transform(Vector2.ZERO)


# ------------------------------------------------------------------ personagens

## Sombra no chão; para quem é do rio, uma poça com ondas.
func draw_shadow(ci: CanvasItem, id: String, feet: Vector2, cs: float, alpha: float) -> void:
	if catalog.in_water(id):
		ci.draw_set_transform(feet, 0.0, Vector2(1.0, 0.36))
		ci.draw_circle(Vector2.ZERO, cs * 0.48, Color(0.16, 0.52, 0.72, 0.9 * alpha))
		ci.draw_arc(Vector2.ZERO, cs * 0.47, 0, TAU, 40, Color(0.86, 0.97, 1.0, 0.9 * alpha), 4.0, true)
		ci.draw_arc(Vector2.ZERO, cs * 0.33, 0, TAU, 32, Color(0.86, 0.97, 1.0, 0.5 * alpha), 3.0, true)
		ci.draw_set_transform(Vector2.ZERO)
		return
	ci.draw_set_transform(feet, 0.0, Vector2(1.0, 0.3))
	ci.draw_circle(Vector2.ZERO, cs * 0.36, Color(0, 0, 0, 0.22 * alpha))
	ci.draw_circle(Vector2.ZERO, cs * 0.27, Color(0, 0, 0, 0.2 * alpha))
	ci.draw_set_transform(Vector2.ZERO)


## Quadro atual de `id` com os pés em `feet`. `look`: {flip, alpha, rot, key, cheer, phase}.
func draw_actor(ci: CanvasItem, id: String, feet: Vector2, cs: float, look: Dictionary) -> void:
	var token: bool = not catalog.has_art(id) or texture(catalog.texture_path(id)) == null \
		or catalog.frame_size(id).y <= 0.0
	var offset := Vector2.ZERO
	var stretch := Vector2.ONE
	var color := Color(1, 1, 1, float(look.get("alpha", 1.0)))
	var key: String = look.get("key", "")
	if punches.has(key):
		var p: Dictionary = punches[key]
		if p["kind"] == "hit":  # golpe: treme, amassa e avermelha
			var left: float = 1.0 - p["t"] / HIT_TIME
			offset.x += sin(p["t"] * 55.0) * cs * 0.08 * left
			stretch = Vector2(1.0 + 0.16 * left, 1.0 - 0.14 * left)
			color = Color(1.0, 1.0 - 0.45 * left, 1.0 - 0.5 * left, color.a)
		else:  # ação: avança na direção e dá um salto curto
			var wave: float = sin(PI * p["t"] / ACT_TIME)
			var dir: Vector2 = p["dir"]
			offset += dir * cs * 0.14 * wave + Vector2(0, -cs * 0.1 * wave)
			stretch = Vector2(1.0 - 0.06 * wave, 1.0 + 0.1 * wave)
	if cheer_t >= 0.0 and bool(look.get("cheer", false)):
		var hop := absf(sin(cheer_t * 8.0 + float(look.get("phase", 0.0))))
		offset.y -= cs * 0.2 * hop
		stretch = Vector2(1.0 - 0.05 * hop, 1.0 + 0.08 * hop)
	stretch.x *= float(catalog.width_scale(id))
	var mirrored: bool = bool(look.get("flip", false)) and not token  # texto nunca espelha
	var scale := Vector2(-stretch.x if mirrored else stretch.x, stretch.y)
	var half := Vector2(0, catalog.height_cells(id) * cs * 0.5)
	var xf := Transform2D(0.0, feet + offset - half) \
		* Transform2D(float(look.get("rot", 0.0)), Vector2.ZERO) * Transform2D(0.0, half) \
		* Transform2D(0.0, scale, 0.0, Vector2.ZERO)
	ci.draw_set_transform_matrix(xf)
	if token:
		Token.draw_piece(ci, id, Vector2(-0.5, -GROUND) * cs, cs, color.a)
	else:
		_draw_sprite(ci, id, cs, color, look)
	ci.draw_set_transform_matrix(Transform2D.IDENTITY)


## Quadro do sprite com os pés na origem da transformação atual.
func _draw_sprite(ci: CanvasItem, id: String, cs: float, color: Color, look: Dictionary) -> void:
	var playing: Dictionary = poses.get(look.get("key", ""), {})
	var frame: Dictionary = catalog.pose(id, playing.get("anim", ""), playing.get("t", 0.0),
		clock + float(look.get("phase", 0.0)))
	var tex := texture(frame["texture"])
	var size: Vector2 = frame["size"]
	var s: float = float(frame["height"]) * cs / size.y
	var anchor: Vector2 = frame["anchor"]
	var region: Rect2 = frame["region"]
	var rect := Rect2(-anchor * s, size * s)
	if catalog.has_rim(id):  # cópias deslocadas por baixo formam o contorno
		var rim := Color(RIM_COLOR, RIM_COLOR.a * color.a)
		for k in 8:
			var shift := Vector2.from_angle(TAU * k / 8.0) * RIM_PX
			ci.draw_texture_rect_region(tex, Rect2(rect.position + shift, rect.size), region, rim)
	ci.draw_texture_rect_region(tex, rect, region, color)


# ------------------------------------------------------------------ efeitos

## Efeito animado (folha) ou imagem parada que cresce rápido; os dois somem no fim.
## `o` = canto do grid, `cs` = casa.
func draw_effects(ci: CanvasItem, o: Vector2, cs: float) -> void:
	for f in effects:
		var id: String = f["id"]
		var t: float = f["t"]
		var tex: Texture2D
		var region := Rect2()
		var grow := 1.0
		var frame: Texture2D = catalog.effect_frame(id, t)
		if frame != null:
			tex = (frame as AtlasTexture).atlas if frame is AtlasTexture else frame
			region = catalog.effect_region(id, t)
		else:
			tex = texture(catalog.effect_path(id))
			if tex == null:
				continue
			region = Rect2(Vector2.ZERO, tex.get_size())
			grow = lerpf(0.6, 1.05, minf(1.0, t / EFFECT_TIME * 3.0))
		var row: Dictionary = EFFECT_LOOK[id]
		var w: float = float(row["width"]) * cs * grow * float(f["scale"])
		var size := Vector2(w, w * region.size.y / region.size.x)
		var offset: Vector2 = row["offset"]
		var cell: Vector2 = f["cell"]
		var center := o + (cell + Vector2(0.5, 0.5) + offset) * cs
		var alpha := effect_alpha(t, _effect_life(id))
		if row.has("glow"):  # clarão atrás: o golpe verde aparece sobre a mata
			var glow: Color = row["glow"]
			for k in [0.44, 0.32]:
				ci.draw_circle(center, cs * k, Color(glow, glow.a * alpha))
		ci.draw_set_transform(center, float(f["rot"]), Vector2(-1.0 if f["flip"] else 1.0, 1.0))
		ci.draw_texture_rect_region(tex, Rect2(-size / 2.0, size), region, Color(1, 1, 1, alpha))
		ci.draw_set_transform(Vector2.ZERO)
