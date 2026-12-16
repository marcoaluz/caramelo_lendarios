extends SceneTree
## Cria uma cópia do PNG numa tela transparente maior, com o personagem centrado.
## Uso: bash tools/godot.sh raw --script res://tools/pad_image.gd -- <entrada.png> <saida.png> [folga_x] [folga_y]
## folga_x / folga_y = fração da largura / altura original somada em CADA lado (padrão 0.5 e 0.15).
## O original nunca é alterado. Caminhos relativos à raiz do projeto ou absolutos.


func _initialize() -> void:
	var args: PackedStringArray = OS.get_cmdline_user_args()
	if args.size() < 2:
		printerr("Uso: pad_image.gd -- <entrada.png> <saida.png> [folga_x] [folga_y]")
		quit(2)
		return
	var fx: float = float(args[2]) if args.size() > 2 else 0.5
	var fy: float = float(args[3]) if args.size() > 3 else 0.15
	var src: Image = Image.load_from_file(_abs(args[0]))
	if src == null or src.is_empty():
		printerr("Não abriu: ", args[0])
		quit(1)
		return
	src.convert(Image.FORMAT_RGBA8)
	var px: int = int(round(src.get_width() * fx))
	var py: int = int(round(src.get_height() * fy))
	var out := Image.create(src.get_width() + 2 * px, src.get_height() + 2 * py, false, Image.FORMAT_RGBA8)
	out.fill(Color(0, 0, 0, 0))
	out.blit_rect(src, Rect2i(0, 0, src.get_width(), src.get_height()), Vector2i(px, py))
	var dst: String = _abs(args[1])
	DirAccess.make_dir_recursive_absolute(dst.get_base_dir())
	var err: int = out.save_png(dst)
	print("pad_image: %dx%d -> %dx%d  (+%d px por lado em x, +%d em y)  %s" % [
		src.get_width(), src.get_height(), out.get_width(), out.get_height(), px, py, dst])
	quit(0 if err == OK else 1)


func _abs(p: String) -> String:
	if p.is_absolute_path():
		return p
	return ProjectSettings.globalize_path("res://").path_join(p)
