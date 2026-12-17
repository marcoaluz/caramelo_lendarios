extends SceneTree
## Limpa ilhotas e alfa residual de PNGs com fundo transparente. O original nunca e alterado.
## Uso:
##   bash tools/godot.sh raw --script res://tools/clean_stray.gd -- <in.png> <out.png> [min_px=60] [feather=1] [acut=0.0] [rx0,ry0,rx1,ry1]
##     min_px  : componentes conectados (alfa>0.05, 8-vizinhos) com menos pixels que isso sao apagados
##     feather : px de rampa de alfa na borda dos componentes mantidos (0..2)
##     acut    : alfa abaixo disso vira 0 (e acima, fica) - tira nevoa fraca
##     r...    : regiao (fracoes 0..1) onde so se aplica a limpeza (padrao: imagem toda); fora dela nada muda
##   bash tools/godot.sh raw --script res://tools/clean_stray.gd -- --preview <in.png> <out_preview.png>
##     compoe sobre magenta (para conferir visualmente)


func _initialize() -> void:
	var args: PackedStringArray = OS.get_cmdline_user_args()
	if args.size() >= 3 and args[0] == "--preview":
		_preview(args[1], args[2])
		return
	if args.size() < 2:
		printerr("Uso: clean_stray.gd -- <in> <out> [min_px] [feather] [acut] [x0,y0,x1,y1]")
		quit(2)
		return
	var min_px: int = int(args[2]) if args.size() > 2 else 60
	var feather: int = int(args[3]) if args.size() > 3 else 1
	var acut: float = float(args[4]) if args.size() > 4 else 0.0
	var reg: PackedStringArray = args[5].split(",") if args.size() > 5 else PackedStringArray(["0", "0", "1", "1"])
	var img: Image = Image.load_from_file(_abs(args[0]))
	if img == null or img.is_empty():
		printerr("Nao abriu: ", args[0])
		quit(1)
		return
	img.convert(Image.FORMAT_RGBA8)
	var w: int = img.get_width()
	var h: int = img.get_height()
	var rx0: int = int(float(reg[0]) * w)
	var ry0: int = int(float(reg[1]) * h)
	var rx1: int = int(float(reg[2]) * w)
	var ry1: int = int(float(reg[3]) * h)
	# 1) corte de alfa fraco (so na regiao)
	var cut: int = 0
	if acut > 0.0:
		for y in range(ry0, ry1):
			for x in range(rx0, rx1):
				var c: Color = img.get_pixel(x, y)
				if c.a > 0.0 and c.a < acut:
					c.a = 0.0
					img.set_pixel(x, y, c)
					cut += 1
	# 1b) franja laranja/pessego: pixels de borda (alfa < 0.98) com matiz quente -> transparentes (arg 7 = "defringe")
	if args.size() > 6 and args[6] == "defringe":
		var fr: int = 0
		for y in range(ry0, ry1):
			for x in range(rx0, rx1):
				var c: Color = img.get_pixel(x, y)
				if c.a > 0.0 and c.a < 0.98 and c.r > 0.45 and c.r > c.g * 1.2 and c.g >= c.b * 0.9:
					c.a = 0.0
					img.set_pixel(x, y, c)
					fr += 1
		print("defringe: ", fr, " px")
	# 2) componentes conectados
	var label := PackedInt32Array()
	label.resize(w * h)
	var removed_comp: int = 0
	var removed_px: int = 0
	var comps: Array = []
	for y0 in range(ry0, ry1):
		for x0 in range(rx0, rx1):
			var i0: int = y0 * w + x0
			if label[i0] != 0 or img.get_pixel(x0, y0).a <= 0.05:
				continue
			var id: int = comps.size() + 1
			var members: Array[int] = []
			var stack: Array[int] = [i0]
			label[i0] = id
			var touches_edge: bool = false
			while not stack.is_empty():
				var i: int = stack.pop_back()
				members.append(i)
				var x: int = i % w
				var y: int = i / w
				for dy in range(-1, 2):
					for dx in range(-1, 2):
						if dx == 0 and dy == 0:
							continue
						var nx: int = x + dx
						var ny: int = y + dy
						if nx < 0 or ny < 0 or nx >= w or ny >= h:
							continue
						var ni: int = ny * w + nx
						if label[ni] == 0 and img.get_pixel(nx, ny).a > 0.05:
							label[ni] = id
							stack.append(ni)
			comps.append(members)
	var kept := PackedByteArray()
	kept.resize(w * h)
	for m in comps:
		var members: Array = m
		if members.size() < min_px:
			removed_comp += 1
			removed_px += members.size()
			for i in members:
				var c: Color = img.get_pixel(i % w, i / w)
				c.a = 0.0
				img.set_pixel(i % w, i / w, c)
	# 3) feather: reduz alfa de pixels opacos adjacentes a transparentes (rampa curta)
	if feather > 0:
		var src: Image = img.duplicate()
		for y in range(1, h - 1):
			for x in range(1, w - 1):
				var c: Color = src.get_pixel(x, y)
				if c.a <= 0.0:
					continue
				var minn: float = 1.0
				for dy in range(-feather, feather + 1):
					for dx in range(-feather, feather + 1):
						var yy: int = clampi(y + dy, 0, h - 1)
						var xx: int = clampi(x + dx, 0, w - 1)
						if src.get_pixel(xx, yy).a <= 0.0:
							var d: float = maxf(absf(dx), absf(dy))
							minn = minf(minn, d / float(feather + 1))
				if minn < 1.0:
					c.a *= maxf(minn, 0.35)
					img.set_pixel(x, y, c)
	var dst: String = _abs(args[1])
	DirAccess.make_dir_recursive_absolute(dst.get_base_dir())
	var err: int = img.save_png(dst)
	print("clean_stray: %dx%d comps=%d removidos=%d (%d px) corte_alfa=%d px -> %s" % [w, h, comps.size(), removed_comp, removed_px, cut, dst])
	quit(0 if err == OK else 1)


func _preview(src: String, dst: String) -> void:
	var img: Image = Image.load_from_file(_abs(src))
	if img == null or img.is_empty():
		printerr("Nao abriu: ", src)
		quit(1)
		return
	img.convert(Image.FORMAT_RGBA8)
	var out: Image = Image.create(img.get_width(), img.get_height(), false, Image.FORMAT_RGBA8)
	var bg := Color(1, 0, 1, 1)
	for y in img.get_height():
		for x in img.get_width():
			var c: Color = img.get_pixel(x, y)
			out.set_pixel(x, y, bg.lerp(Color(c.r, c.g, c.b, 1.0), c.a))
	DirAccess.make_dir_recursive_absolute(_abs(dst).get_base_dir())
	quit(0 if out.save_png(_abs(dst)) == OK else 1)


func _abs(p: String) -> String:
	if p.is_absolute_path():
		return p
	return ProjectSettings.globalize_path("res://").path_join(p)
