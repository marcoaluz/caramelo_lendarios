extends SceneTree
## P-ARTE: leva os pisos e o fundo aprovados de art/raw para assets/, sem gastar créditos.
## Pisos: reduz ao tamanho do tabuleiro. Fundo: corta faixas laterais transparentes, se houver.
## Uso: bash tools/godot.sh raw --script res://tools/prepare_art.gd [-- --force]
## O original nunca é alterado; sem --force nenhum destino existente é sobrescrito.

## Mata e Rio: 512 px cobrem um bloco de 2×2 casas (256 por casa); Pedra é uma casa só.
const TILES := [
	["art/raw/tile_mata_v3/mata.png", "assets/tiles/mata/mata_1_v3.png", 512],
	["art/raw/tile_rio_v3/rio.png", "assets/tiles/rio/rio_1_v3.png", 512],
	["art/raw/tile_pedra_v3/pedra.png", "assets/tiles/pedra/pedra_1_v3.png", 256],
]
const BACKGROUND := ["art/raw/fundo_cap1_v3/estilo_v3_cenario.png", "assets/backgrounds/mata/mata_manha_v3.png"]
const OPAQUE := 0.98
const COLUMN_FILL := 0.98  # coluna "cheia": quase toda opaca


func _initialize() -> void:
	var force := OS.get_cmdline_user_args().has("--force")
	var failures := 0
	for t in TILES:
		var img := _open(str(t[0]))
		if img == null:
			failures += 1
			continue
		var side: int = t[2]
		img.resize(side, side, Image.INTERPOLATE_LANCZOS)
		failures += _save(img, str(t[1]), force)
	var bg := _open(str(BACKGROUND[0]))
	if bg == null:
		failures += 1
	else:
		failures += _save(_trim_sides(bg), str(BACKGROUND[1]), force)
	quit(0 if failures == 0 else 1)


func _open(path: String) -> Image:
	var img := Image.load_from_file(ProjectSettings.globalize_path("res://" + path))
	if img == null:
		printerr("Falha ao abrir ", path)
		return null
	img.convert(Image.FORMAT_RGBA8)
	return img


func _trim_sides(img: Image) -> Image:
	var left := 0
	var right := img.get_width() - 1
	while left < right and not _column_full(img, left):
		left += 1
	while right > left and not _column_full(img, right):
		right -= 1
	print("fundo: corte de %d px à esquerda e %d px à direita" % [left, img.get_width() - 1 - right])
	return img.get_region(Rect2i(left, 0, right - left + 1, img.get_height()))


func _column_full(img: Image, x: int) -> bool:
	var solid := 0
	for y in img.get_height():
		if img.get_pixel(x, y).a >= OPAQUE:
			solid += 1
	return float(solid) / img.get_height() >= COLUMN_FILL


func _save(img: Image, destination: String, force: bool) -> int:
	var path := ProjectSettings.globalize_path("res://" + destination)
	if FileAccess.file_exists(path) and not force:
		print("já existe, mantido: ", destination)
		return 0
	DirAccess.make_dir_recursive_absolute(path.get_base_dir())
	var error := img.save_png(path)
	if error != OK:
		printerr("Falha ao salvar ", destination, " (erro ", error, ")")
		return 1
	print("salvo: ", destination, " ", img.get_size())
	return 0
