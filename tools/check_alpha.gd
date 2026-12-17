extends SceneTree
## Leitura de alfa de PNGs (nao altera nada).
## Uso: bash tools/godot.sh raw --script res://tools/check_alpha.gd -- <a.png> [<b.png> ...]
## Imprime: tamanho, % alfa 0, % alfa 1..254, alfa medio na janela central 40% (x e y 30..70%),
## alfa medio no terco superior central (x 30..70%, y 0..66%), alfa medio das bordas (anel de 2%)
## e % de pixels quase-brancos opacos (rgb > 0.94, a > 0.9).


func _initialize() -> void:
	var args: PackedStringArray = OS.get_cmdline_user_args()
	if args.is_empty():
		printerr("Uso: check_alpha.gd -- <png> ...")
		quit(2)
		return
	var bad: int = 0
	for a in args:
		var p: String = a if a.is_absolute_path() else ProjectSettings.globalize_path("res://").path_join(a)
		var img: Image = Image.load_from_file(p)
		if img == null or img.is_empty():
			print("ERRO ao abrir ", p)
			bad += 1
			continue
		img.convert(Image.FORMAT_RGBA8)
		var w: int = img.get_width()
		var h: int = img.get_height()
		var n0: int = 0
		var nmid: int = 0
		var white: int = 0
		var cs: float = 0.0
		var cn: int = 0
		var ts: float = 0.0
		var tn: int = 0
		var bs: float = 0.0
		var bn: int = 0
		var bx: int = maxi(1, int(w * 0.02))
		var by: int = maxi(1, int(h * 0.02))
		for y in h:
			for x in w:
				var c: Color = img.get_pixel(x, y)
				var a8: int = c.a8
				if a8 == 0:
					n0 += 1
				elif a8 < 255:
					nmid += 1
				if c.a > 0.9 and c.r > 0.94 and c.g > 0.94 and c.b > 0.94:
					white += 1
				var inx: bool = x >= int(w * 0.3) and x < int(w * 0.7)
				if inx and y >= int(h * 0.3) and y < int(h * 0.7):
					cs += c.a
					cn += 1
				if inx and y < int(h * 0.66):
					ts += c.a
					tn += 1
				if x < bx or x >= w - bx or y < by or y >= h - by:
					bs += c.a
					bn += 1
		var t: float = float(w * h)
		print("%s | %dx%d | a0=%.1f%% | a1-254=%.1f%% | centro40=%.3f | topo-centro=%.3f | borda=%.3f | quase-branco=%.2f%%" % [
			p.get_file(), w, h, 100.0 * n0 / t, 100.0 * nmid / t, cs / cn, ts / tn, bs / bn, 100.0 * white / t])
	quit(1 if bad > 0 else 0)
