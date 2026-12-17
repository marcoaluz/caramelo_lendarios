extends SceneTree
## Torna transparente o miolo claro de um anel (flood fill a partir do centro), com feather de 1-2 px.
## Uso: bash tools/godot.sh raw --script res://tools/clear_center.gd -- <entrada.png> <saida.png> [tolerancia=0.06] [feather=2]
## Tolerância = distância máxima de cor (RGB, 0..1) até a cor do centro. O original nunca é alterado.


func _initialize() -> void:
	var args: PackedStringArray = OS.get_cmdline_user_args()
	if args.size() < 2:
		printerr("Uso: clear_center.gd -- <entrada.png> <saida.png> [tolerancia] [feather]")
		quit(2)
		return
	var tol: float = float(args[2]) if args.size() > 2 else 0.06
	var feather: int = int(args[3]) if args.size() > 3 else 2
	var img: Image = Image.load_from_file(_abs(args[0]))
	if img == null or img.is_empty():
		printerr("Não abriu: ", args[0])
		quit(1)
		return
	img.convert(Image.FORMAT_RGBA8)
	var w: int = img.get_width()
	var h: int = img.get_height()
	var seed_c: Color = img.get_pixel(w / 2, h / 2)
	print("seed ", seed_c, " a8=", seed_c.a8)
	# 1 = miolo (a remover), 0 = resto
	var mask := PackedByteArray()
	mask.resize(w * h)
	var stack: Array[int] = [(h / 2) * w + w / 2]
	while not stack.is_empty():
		var i: int = stack.pop_back()
		if mask[i] == 1:
			continue
		var x: int = i % w
		var y: int = i / w
		var c: Color = img.get_pixel(x, y)
		# pixel já transparente (recorte do miolo) também conta como miolo
		var is_core: bool = c.a < 0.1 or (c.a >= 0.1 and absf(c.r - seed_c.r) < tol and absf(c.g - seed_c.g) < tol and absf(c.b - seed_c.b) < tol)
		if not is_core:
			continue
		mask[i] = 1
		if x > 0: stack.append(i - 1)
		if x < w - 1: stack.append(i + 1)
		if y > 0: stack.append(i - w)
		if y < h - 1: stack.append(i + w)
	# alfa final: 0 no miolo; rampa de 'feather' px a partir da borda do miolo
	var dist := PackedInt32Array()
	dist.resize(w * h)
	for i in w * h:
		dist[i] = 0 if mask[i] == 1 else 9999
	# distância city-block até o miolo (limitada a feather)
	for step in feather:
		var nd := dist.duplicate()
		for y in h:
			for x in w:
				var i: int = y * w + x
				if dist[i] != 9999:
					continue
				var best: int = 9999
				if x > 0: best = mini(best, dist[i - 1])
				if x < w - 1: best = mini(best, dist[i + 1])
				if y > 0: best = mini(best, dist[i - w])
				if y < h - 1: best = mini(best, dist[i + w])
				if best != 9999:
					nd[i] = best + 1
		dist = nd
	var removed: int = 0
	for y in h:
		for x in w:
			var i: int = y * w + x
			var d: int = dist[i]
			if d == 9999:
				continue
			var c: Color = img.get_pixel(x, y)
			if d == 0:
				c.a = 0.0
				removed += 1
			else:
				c.a *= float(d) / float(feather + 1)
			img.set_pixel(x, y, c)
	var dst: String = _abs(args[1])
	DirAccess.make_dir_recursive_absolute(dst.get_base_dir())
	var err: int = img.save_png(dst)
	print("clear_center: %dx%d tol=%.3f feather=%d removidos=%d (%.1f%%) -> %s" % [w, h, tol, feather, removed, 100.0 * removed / (w * h), dst])
	quit(0 if err == OK else 1)


func _abs(p: String) -> String:
	if p.is_absolute_path():
		return p
	return ProjectSettings.globalize_path("res://").path_join(p)
