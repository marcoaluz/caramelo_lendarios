extends Node2D
## Borda das cartas (MONETIZACAO §3, slot "borda"): um enfeite em volta da carta inteira, por cima do
## metal da categoria, que continua à vista. Desenhada por código; parada na miniatura.

const STEP := 46.0

var area := Rect2()       # contorno da carta
var style := ""
var colors: Array = []    # [principal, segunda, brilho]
var moving := false
var _t := 0.0


func setup(rect: Rect2, item: Dictionary, animated: bool) -> void:
	area = rect
	style = str(item.get("style", ""))
	colors = (item.get("colors", ["#FFFFFF", "#FFFFFF", "#FFFFFF"]) as Array).map(func(h): return Color(str(h)))
	moving = animated
	set_process(animated)
	queue_redraw()


func _process(delta: float) -> void:
	_t += delta
	queue_redraw()


## Pontos do contorno a cada `step`, com a direção para fora: [[ponto, normal]...].
## `shift` (0 a 1) desloca dentro do passo: 0,5 deixa os cantos livres.
static func outline(rect: Rect2, step: float, shift := 0.0) -> Array:
	var out: Array = []
	var corners := [rect.position, Vector2(rect.end.x, rect.position.y), rect.end, Vector2(rect.position.x, rect.end.y)]
	for k in 4:
		var a: Vector2 = corners[k]
		var b: Vector2 = corners[(k + 1) % 4]
		var n := maxi(1, roundi(a.distance_to(b) / step))
		var normal := (b - a).normalized().rotated(-PI / 2.0)
		for i in n:
			out.append([a.lerp(b, (i + shift) / n), normal])
	return out


func _draw() -> void:
	if colors.is_empty():
		return
	match style:
		"luzes":
			_rope(colors[1], 15.0)
			_lights()
		"bandeirinhas":
			_rope(colors[0], 9.0)
			_flags()
		"folhas":
			_rope(colors[1], 12.0)
			_leaves()
		"corda":
			_rope(colors[1], 17.0)
			_twist()


func _rope(color: Color, width: float) -> void:
	draw_rect(area, color.darkened(0.55), false, width + 6.0)
	draw_rect(area, color, false, width)


## Lâmpadas de disco voador, acesas em roda.
func _lights() -> void:
	var pts := outline(area, STEP)
	for i in pts.size():
		var on := 0.45 + 0.55 * maxf(0.0, sin(_t * 3.0 - i * 0.7)) if moving else (1.0 if i % 2 == 0 else 0.55)
		var c: Color = (colors[0] as Color) if i % 3 else (colors[2] as Color)
		draw_circle(pts[i][0], 21.0, Color(c, 0.22 * on))
		draw_circle(pts[i][0], 11.0, c.darkened(0.55))
		draw_circle(pts[i][0], 9.0, c.darkened(0.35 * (1.0 - on)))
		draw_circle((pts[i][0] as Vector2) + Vector2(-2.5, -3.0), 3.0, Color(1, 1, 1, 0.75 * on))


## Bandeirinhas de festa, penduradas para dentro e balançando.
func _flags() -> void:
	var pts := outline(area, STEP, 0.5)
	for i in pts.size():
		var inward: Vector2 = -(pts[i][1] as Vector2)
		var along := inward.rotated(PI / 2.0)
		var sway := 4.0 * sin(_t * 2.4 + i * 0.8) if moving else 0.0
		var at: Vector2 = pts[i][0]
		var c: Color = colors[i % colors.size()]
		var tip := at + inward * 34.0 + along * sway
		var shape := PackedVector2Array([at - along * 17.0, at + along * 17.0, tip + along * 15.0,
			tip - inward * 12.0, tip - along * 15.0])
		draw_colored_polygon(shape, c)
		shape.append(shape[0])
		draw_polyline(shape, c.darkened(0.5), 2.5, true)


## Folhas aos pares sobre o cipó, com gotas de luz.
func _leaves() -> void:
	var pts := outline(area, STEP * 0.8)
	for i in pts.size():
		var normal: Vector2 = pts[i][1]
		var way := 1.0 if i % 2 == 0 else -1.0
		var sway := 0.08 * sin(_t * 1.8 + i) if moving else 0.0
		var dir := (normal * way).rotated(0.7 * way + sway)
		var c: Color = colors[0] if i % 3 else (colors[0] as Color).lightened(0.22)
		_leaf(pts[i][0], dir, 33.0, c)
		if i % 6 == 0:
			var glow := 0.55 + 0.45 * sin(_t * 2.6 + i) if moving else 0.8
			draw_circle(pts[i][0], 13.0, Color(colors[2], 0.28 * glow))
			draw_circle(pts[i][0], 6.0, Color(colors[2], glow))


func _leaf(at: Vector2, dir: Vector2, size: float, c: Color) -> void:
	var side := dir.rotated(PI / 2.0)
	var pts := PackedVector2Array()
	for k in 7:
		var x := k / 6.0
		pts.append(at + dir * size * x + side * size * 0.30 * sin(PI * pow(x, 0.8)))
	for k in range(5, 0, -1):
		var x := k / 6.0
		pts.append(at + dir * size * x - side * size * 0.30 * sin(PI * pow(x, 0.8)))
	draw_colored_polygon(pts, c)
	pts.append(pts[0])
	draw_polyline(pts, c.darkened(0.55), 2.5, true)
	draw_line(at, at + dir * size * 0.8, c.darkened(0.35), 2.0, true)


## Corda trançada de sisal.
func _twist() -> void:
	for p in outline(area, 17.0):
		var along := (p[1] as Vector2).rotated(PI / 2.0)
		var lean := (p[1] as Vector2) * 8.0 + along * 6.0
		draw_line((p[0] as Vector2) - lean, (p[0] as Vector2) + lean, colors[0], 4.0, true)
