extends RefCounted
## P-ARTE: desenha a arte dentro do `_draw` do tabuleiro (piso, moldura, sombra, sprites e
## efeitos) e guarda o estado das animações. Só visual: não lê nem altera nenhuma regra.
## Tempos em segundos de jogo: Engine.time_scale (velocidade 2×) já vale para o `delta`.

const Token = preload("res://scripts/ui/token.gd")
const Signatures = preload("res://scripts/ui/signatures.gd")

const Looks = preload("res://scripts/live/looks.gd")

const GROUND := 0.88       # linha dos pés dentro da casa
const FPS_REDRAW := 8.0
const HIT_TIME := 0.3
const ACT_TIME := 0.35
const CHEER_TIME := 1.0  # ESTILO_ARTE 14.6 item 2 (era 1,6)
const EFFECT_TIME := 0.45
const BREATH := 0.022        # quanto a imagem parada sobe e desce (sem folha de quadros)
const BREATH_SPEED := 2.4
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
var effects: Array = []  # {id, cell: Vector2, t, rot, scale, flip}; formas: {shape, cell, t, life, ...}
var punches := {}        # chave do personagem -> {kind, t, dir: Vector2, sig}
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
	effects = effects.filter(func(f): return f["t"] < _life_of(f))
	for key in punches.keys():
		punches[key]["t"] += delta
		if punches[key]["t"] >= punch_time(punches[key]):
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


## Vida de um item de `effects`: a pedida pelo rastro (14.1) ou a do efeito.
func _life_of(f: Dictionary) -> float:
	if f.has("life"):
		return float(f["life"])
	return _effect_life(f["id"])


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


## `kind` "act" (guardião) ou "hit" (invasor); `sig` = gid da assinatura (14.2) ou kind da
## reação (14.3). Sem `sig` conhecida: golpe genérico (ET) ou o pisca branco do `hit`.
func punch(key: String, kind: String, dir := Vector2.ZERO, sig := "") -> void:
	punches[key] = {"kind": kind, "t": 0.0, "dir": dir, "sig": sig}


func punch_time(p: Dictionary) -> float:
	var sig: String = p.get("sig", "")
	if p["kind"] == "act":
		var own := Signatures.sig_of(sig)
		return ACT_TIME if own.is_empty() else float(own["time"])
	var row: Dictionary = Signatures.REACTIONS.get(sig, {})
	return float(row.get("time", HIT_TIME))


## Pose do golpe em andamento: {off (casas), rot (rad), scale, mod, a}.
func punch_pose(p: Dictionary) -> Dictionary:
	var t: float = p["t"]
	var dir: Vector2 = p["dir"]
	var sig: String = p.get("sig", "")
	var keys: Array = []
	var trans := Tween.TRANS_SINE
	var ease := Tween.EASE_IN_OUT
	var front := Vector2.RIGHT  # invasor olha para a esquerda: +x é para trás (14.3)
	var spin := 1.0
	if p["kind"] == "act":
		var row := Signatures.sig_of(sig)
		if row.is_empty():
			return _generic_act(t, dir)
		var body: Dictionary = row["body"]
		keys = body["keys"]
		trans = int(row["trans"])
		ease = int(row["ease"])
		front = dir if dir != Vector2.ZERO else Vector2.RIGHT
		spin = -1.0 if dir.x < 0.0 else 1.0
	else:
		var react := Signatures.reaction_body(sig)
		if react.is_empty():
			react = Signatures.reaction_body("hit")
		keys = react["keys"]
		trans = int(react["trans"])
		ease = int(react["ease"])
	var po := Signatures.pose(keys, t, trans, ease)
	return {"off": front * float(po["f"]) + Vector2(0, -float(po["u"])),
		"rot": deg_to_rad(float(po["r"])) * spin, "scale": Vector2(float(po["sx"]), float(po["sy"])),
		"mod": po["m"], "a": float(po["a"])}


## Golpe genérico de antes do P37 (guardião sem assinatura).
func _generic_act(t: float, dir: Vector2) -> Dictionary:
	var wave: float = sin(PI * t / ACT_TIME)
	return {"off": dir * 0.14 * wave + Vector2(0, -0.1 * wave), "rot": 0.0,
		"scale": Vector2(1.0 - 0.06 * wave, 1.0 + 0.1 * wave), "mod": Color(1, 1, 1), "a": 1.0}


## ESTILO_ARTE 14.7 item 5: o `defeat` corta a reação; devolve o deslocamento (em casas) em
## que a peça estava, para o voo começar dali.
func cut(key: String) -> Vector2:
	if not punches.has(key):
		return Vector2.ZERO
	var off: Vector2 = punch_pose(punches[key])["off"]
	punches.erase(key)
	return off


func add_effect(id: String, cell: Vector2, rot := 0.0, scale := 1.0, flip := false) -> void:
	if id != "" and EFFECT_LOOK.has(id):
		effects.append({"id": id, "cell": cell, "t": 0.0, "rot": rot, "scale": scale, "flip": flip})


## Efeito de EFFECT_LOOK que começa `delay` s depois e vive `life` s (rastro escalonado, 14.1).
func add_timed_effect(id: String, cell: Vector2, delay: float, life: float, scale := 1.0) -> void:
	if id != "" and EFFECT_LOOK.has(id):
		effects.append({"id": id, "cell": cell, "t": -delay, "life": life, "rot": 0.0, "scale": scale, "flip": false})


## Forma desenhada pelo Godot (rastro 14.2, reação 14.3). `extra` vai junto (cor, destino...).
func add_shape(shape: String, cell: Vector2, delay: float, life: float, extra: Dictionary = {}) -> void:
	var f := {"id": "", "shape": shape, "cell": cell, "t": -delay, "life": life}
	f.merge(extra)
	effects.append(f)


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
	var spin := 0.0
	if punches.has(key):  # assinatura (14.2) ou reação (14.3)
		var pz := punch_pose(punches[key])
		var off: Vector2 = pz["off"]
		var mod: Color = pz["mod"]
		offset += off * cs
		stretch = pz["scale"]
		spin = pz["rot"]
		color = Color(mod.r, mod.g, mod.b, color.a * float(pz["a"]))
	elif catalog.has_art(id) and catalog.is_still(id):  # imagem parada respira por código
		var breath := sin(clock * BREATH_SPEED + float(look.get("phase", 0.0)) * 3.0)
		stretch = Vector2(1.0 - BREATH * 0.5 * breath, 1.0 + BREATH * breath)
	color *= look.get("tint", Color.WHITE)
	if cheer_t >= 0.0 and bool(look.get("cheer", false)):
		var hop := absf(sin(cheer_t * 8.0 + float(look.get("phase", 0.0))))
		offset.y -= cs * 0.2 * hop
		stretch = Vector2(1.0 - 0.05 * hop, 1.0 + 0.08 * hop)
	stretch.x *= float(catalog.width_scale(id))
	var mirrored: bool = bool(look.get("flip", false)) and not token  # texto nunca espelha
	var scale := Vector2(-stretch.x if mirrored else stretch.x, stretch.y)
	var half := Vector2(0, catalog.height_cells(id) * cs * 0.5)
	var xf := Transform2D(0.0, feet + offset - half) \
		* Transform2D(float(look.get("rot", 0.0)) + spin, Vector2.ZERO) * Transform2D(0.0, half) \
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
	if id == "caramelo":
		Looks.draw_glow(ci, Looks.coat, Vector2(0, -rect.size.y * 0.42), cs * 0.62, clock, color.a)
	if catalog.has_rim(id):  # cópias deslocadas por baixo formam o contorno
		var rim := Color(RIM_COLOR, RIM_COLOR.a * color.a)
		for k in 8:
			var shift := Vector2.from_angle(TAU * k / 8.0) * RIM_PX
			ci.draw_texture_rect_region(tex, Rect2(rect.position + shift, rect.size), region, rim)
	ci.draw_texture_rect_region(tex, rect, region, color)
	if id != "caramelo":
		return
	for part: Dictionary in Looks.overlays(str(frame["texture"]), Looks.coat, Looks.scarf):
		var over := texture(str(part["path"]))
		var tint: Color = part["color"]
		ci.draw_texture_rect_region(over, rect, Looks.region_on(over, tex, region), color * tint)
	Looks.draw_sparks(ci, Looks.coat, Vector2(0, -rect.size.y * 0.45), cs * 0.5, clock, color.a)


# ------------------------------------------------------------------ efeitos

## Efeito animado (folha) ou imagem parada que cresce rápido; os dois somem no fim.
## `o` = canto do grid, `cs` = casa.
func draw_effects(ci: CanvasItem, o: Vector2, cs: float) -> void:
	for f in effects:
		if float(f["t"]) < 0.0:  # rastro escalonado que ainda não começou
			continue
		if f.has("shape"):
			_draw_shape(ci, o, cs, f)
			continue
		var id: String = f["id"]
		var t: float = f["t"]
		if f.has("life"):  # rastro com vida própria: a animação inteira cabe nela
			t *= _effect_life(id) / maxf(0.001, float(f["life"]))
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


# ------------------------------------------------------------------ rastros e reações (P37)

const SHIELD_COLOR := Color(0.75, 0.88, 1.0)
const GRID_CELLS := 6  # Rules.SIZE (o pintor não carrega as regras)


## Formas do Godot dos rastros (ESTILO_ARTE 14.2) e das reações (14.3). `x` = 0..1 da vida.
func _draw_shape(ci: CanvasItem, o: Vector2, cs: float, f: Dictionary) -> void:
	var x := clampf(float(f["t"]) / maxf(0.001, float(f["life"])), 0.0, 1.0)
	var cell: Vector2 = f["cell"]
	var center := o + (cell + Vector2(0.5, 0.5)) * cs
	var col: Color = f.get("color", Color.WHITE)
	var hump := sin(PI * x)
	match str(f["shape"]):
		"water":  # água sobe na casa
			var h := lerpf(0.6, 1.0, x) * cs
			ci.draw_rect(Rect2(o + (cell + Vector2(0, 1)) * cs - Vector2(0, h), Vector2(cs, h)), Color(col, 0.35 * hump))
		"glow":
			ci.draw_rect(Rect2(o + cell * cs, Vector2(cs, cs)), Color(col, 0.3 * hump))
		"fire_in":
			ci.draw_rect(Rect2(o + cell * cs, Vector2(cs, cs)).grow(-2), Color(col, 0.6 * (1.0 - x)))
		"night":
			_draw_night(ci, o, cs, f)
		"heart":
			var to: Vector2 = f["to"]
			var p := o + (cell.lerp(to, x) + Vector2(0.5, 0.5 - 0.3 * hump)) * cs
			_draw_heart(ci, p, float(f["size"]) * cs, Color(col, 1.0 - maxf(0.0, x - 0.8) / 0.2))
		"spark":
			for k in int(f["count"]):
				var d := Vector2.from_angle(TAU * k / float(f["count"]) - PI / 2.0)
				ci.draw_circle(center + d * float(f["radius"]) * cs * x, cs * 0.045, Color(col, 1.0 - x))
		"flame":
			var r := cs * 0.28 * lerpf(0.7, 1.0, hump)
			ci.draw_circle(center + Vector2(0, cs * 0.1), r, Color(col, 0.85 * hump))
			ci.draw_colored_polygon(PackedVector2Array([center + Vector2(-r, cs * 0.1),
				center + Vector2(0, cs * 0.1 - r * 2.2), center + Vector2(r, cs * 0.1)]), Color(col, 0.85 * hump))
			ci.draw_circle(center + Vector2(0, cs * 0.12), r * 0.5, Color(f.get("core", Color.YELLOW), hump))
		"coin":
			var side := (float(f.get("k", 1)) - 1.0) * 0.15
			var p := center + Vector2(side * x, -float(f["arc"]) * hump - 0.1 * x) * cs
			var a := 1.0 - maxf(0.0, x - 0.6) / 0.4
			ci.draw_circle(p, float(f["size"]) * cs, Color(col, a))
			ci.draw_arc(p, float(f["size"]) * cs, 0, TAU, 16, Color(0.55, 0.35, 0.1, a), 2.0, true)
		"footprint":
			var s := lerpf(0.6, 1.0, x) * cs * 0.72
			var r := Rect2(center - Vector2(s, s) / 2.0, Vector2(s, s))
			if catalog == null or not draw_mark(ci, "pegada", r, Color(1, 1, 1, x)):
				ci.draw_circle(center, s * 0.3, Color(1, 0.62, 0.25, x))
		"smoke":
			var p := center + Vector2(0, -0.3 * x) * cs
			ci.draw_circle(p, cs * 0.15 * lerpf(0.6, 1.2, x), Color(col, 0.5 * (1.0 - x)))
		"ring_in":
			var k: float = Tween.interpolate_value(0.0, 1.0, x, 1.0, Tween.TRANS_BACK, Tween.EASE_OUT)
			ci.draw_arc(center, cs * 0.45 * k, 0, TAU, 40, SHIELD_COLOR, 4.0, true)
		"ring_pulse":
			ci.draw_arc(center, cs * 0.45 * (1.0 + 0.1 * hump), 0, TAU, 40, Color(SHIELD_COLOR, 1.0 - 0.4 * hump), 4.0, true)
		"ring_burst":
			var k: float = Tween.interpolate_value(0.0, 1.0, x, 1.0, Tween.TRANS_QUAD, Tween.EASE_OUT)
			ci.draw_arc(center, cs * 0.45 * (1.0 + 0.35 * k), 0, TAU, 40, Color(SHIELD_COLOR, 1.0 - x), 4.0, true)
			for i in int(f.get("count", 4)):
				var d := Vector2.from_angle(TAU * i / float(f.get("count", 4)) + PI / 4.0)
				var a := center + d * cs * (0.45 + float(f.get("radius", 0.25)) * k)
				ci.draw_line(a, a + d * cs * 0.1, Color(SHIELD_COLOR, 1.0 - x), 3.0, true)


## Tela escurece: sobe em `rise`, segura `hold`, volta no resto (Lobisomem, 14.2).
func _draw_night(ci: CanvasItem, o: Vector2, cs: float, f: Dictionary) -> void:
	var t: float = f["t"]
	var rise := float(f.get("rise", 0.05))
	var hold := float(f.get("hold", 0.1))
	var fall := maxf(0.001, float(f["life"]) - rise - hold)
	var k := 1.0
	if t < rise:
		k = t / rise
	elif t > rise + hold:
		k = 1.0 - (t - rise - hold) / fall
	var col: Color = f["color"]
	ci.draw_rect(Rect2(o, Vector2(cs, cs) * GRID_CELLS), Color(col, float(f.get("alpha", 0.25)) * clampf(k, 0.0, 1.0)))


static func _draw_heart(ci: CanvasItem, p: Vector2, s: float, col: Color) -> void:
	ci.draw_circle(p + Vector2(-s * 0.5, -s * 0.2), s * 0.55, col)
	ci.draw_circle(p + Vector2(s * 0.5, -s * 0.2), s * 0.55, col)
	ci.draw_colored_polygon(PackedVector2Array([p + Vector2(-s * 1.0, 0), p + Vector2(s * 1.0, 0), p + Vector2(0, s * 1.1)]), col)
