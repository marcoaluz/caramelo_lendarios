extends SceneTree
## Corta o ícone aprovado em quadrado e gera 512 px (uso: godot.sh raw tools/make_icon.gd -- entrada saida)
func _initialize() -> void:
	var a := OS.get_cmdline_user_args()
	var img := Image.load_from_file(a[0])
	if img == null:
		quit(1)
		return
	img.convert(Image.FORMAT_RGBA8)
	var s := mini(img.get_width(), img.get_height())
	var x := int((img.get_width() - s) * 0.5)
	var sq := img.get_region(Rect2i(x, 0, s, s))
	sq.resize(512, 512, Image.INTERPOLATE_LANCZOS)
	quit(0 if sq.save_png(a[1]) == OK else 2)
