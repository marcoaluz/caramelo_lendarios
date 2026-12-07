extends SceneTree
## Recorta as folhas de UI (art/raw/ui_fase2) em PNGs transparentes.
## Uso: bash tools/godot.sh raw --script res://tools/slice_sheets.gd -- [--out <pasta>] [--force]
## --out grava numa pasta de prévia; sem --force nenhum arquivo existente é sobrescrito.

const RAW := "res://art/raw/ui_fase2/"
const MARGIN := 0.05  # margem de cada lado, em fração do lado final

# Fundo: quase branco e sem cor.
const BG_MIN := 0.9
const BG_SPREAD := 0.075
# Vão cercado pelo desenho: critério mais estrito, para não comer brilhos e partes claras.
const HOLE_MIN := 0.955
const HOLE_SPREAD := 0.035
const HOLE_AREA := 40

# Franja: manchas claras e acinzentadas da pintura encostadas no fundo, fora do contorno.
const FRINGE_MIN := 0.5
const FRINGE_SPREAD := 0.16
const FRINGE_DEPTH := 5

const EDGE_BAND := 2  # pixels de borda que recebem alfa suave
const SPECK_AREA := 60

# Peças na ordem de leitura da folha (esquerda->direita, cima->baixo): [destino, tamanho].
const SHEETS := [
	{
		"file": "folha_pecas_pequenas/folha_pecas_pequenas-v1.png", "cols": 2, "rows": 2,
		"pieces": [
			["assets/ui/botao_redondo.png", 192], ["assets/ui/slot_guardiao.png", 192],
			["assets/ui/badge_ordem.png", 96], ["assets/ui/cadeado.png", 128],
		],
	},
	{
		"file": "folha_icones_recursos/folha_icones_recursos-v2.png", "cols": 2, "rows": 2,
		"pieces": [
			["assets/ui/icones/fragmento.png", 128], ["assets/ui/icones/dica.png", 128],
			["assets/ui/icones/loja.png", 128], ["assets/ui/icones/video_anuncio.png", 128],
		],
	},
	{
		"file": "folha_icones_sistema/folha_icones_sistema-v1.png", "cols": 2, "rows": 2,
		"pieces": [
			["assets/ui/icones/config.png", 128], ["assets/ui/icones/som.png", 128],
			["assets/ui/icones/musica.png", 128], ["assets/ui/icones/compartilhar.png", 128],
		],
	},
	{
		"file": "folha_icones_navegacao/folha_icones_navegacao-v2.png", "cols": 3, "rows": 2,
		"pieces": [
			["assets/ui/icones/voltar.png", 128], ["assets/ui/icones/fechar.png", 128],
			["assets/ui/icones/check.png", 128], ["assets/ui/icones/tentar_de_novo.png", 128],
			["assets/ui/icones/velocidade.png", 128], ["assets/ui/icones/calendario.png", 128],
		],
	},
]

var _w := 0
var _h := 0


func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	var out_dir := ""
	var out_index := args.find("--out")
	if out_index >= 0 and out_index + 1 < args.size():
		out_dir = args[out_index + 1]
	var failures := 0
	for sheet: Dictionary in SHEETS:
		failures += _slice_sheet(sheet, out_dir, args.has("--force"))
	quit(0 if failures == 0 else 1)


func _slice_sheet(sheet: Dictionary, out_dir: String, force: bool) -> int:
	var path: String = RAW + String(sheet["file"])
	var source := Image.load_from_file(ProjectSettings.globalize_path(path))
	if source == null:
		printerr("Falha ao abrir ", path)
		return 1
	source.convert(Image.FORMAT_RGBA8)
	_w = source.get_width()
	_h = source.get_height()
	var background := _find_background(source)
	_peel_fringe(source, background)
	var cut := _soften_edges(source, background)
	var cols: int = sheet["cols"]
	var rows: int = sheet["rows"]
	var cells := _group_by_cell(cut, cols, rows)
	var pieces: Array = sheet["pieces"]
	var failures := 0
	for i in pieces.size():
		var destination: String = pieces[i][0]
		var size: int = pieces[i][1]
		var pixels: PackedInt32Array = cells[i]
		if pixels.is_empty():
			printerr("Célula vazia: ", destination)
			failures += 1
			continue
		failures += _save(_compose(cut, pixels, size), destination, out_dir, force)
	return failures


func _is_background_color(c: Color, min_value: float, spread: float) -> bool:
	var low := minf(c.r, minf(c.g, c.b))
	var high := maxf(c.r, maxf(c.g, c.b))
	return low >= min_value and high - low <= spread


## 1 = fundo. Inunda a partir das bordas e depois procura vãos internos.
func _find_background(image: Image) -> PackedByteArray:
	var loose := PackedByteArray()
	var strict := PackedByteArray()
	loose.resize(_w * _h)
	strict.resize(_w * _h)
	for y in _h:
		for x in _w:
			var c := image.get_pixel(x, y)
			loose[y * _w + x] = 1 if _is_background_color(c, BG_MIN, BG_SPREAD) else 0
			strict[y * _w + x] = 1 if _is_background_color(c, HOLE_MIN, HOLE_SPREAD) else 0
	var background := PackedByteArray()
	background.resize(_w * _h)
	var visited := PackedByteArray()
	visited.resize(_w * _h)
	for index in _border_indices():
		if loose[index] == 1 and visited[index] == 0:
			for p in _flood(loose, visited, index):
				background[p] = 1
	for index in _w * _h:
		if strict[index] == 1 and visited[index] == 0 and background[index] == 0:
			var hole := _flood(strict, visited, index)
			if hole.size() >= HOLE_AREA:
				print("  vão interno: %d px em (%d, %d)" % [hole.size(), index % _w, index / _w])
				for p in _grow_inside(hole, loose):
					background[p] = 1
	return background


func _border_indices() -> PackedInt32Array:
	var result := PackedInt32Array()
	for x in _w:
		result.append(x)
		result.append((_h - 1) * _w + x)
	for y in _h:
		result.append(y * _w)
		result.append(y * _w + _w - 1)
	return result


func _neighbors(index: int) -> PackedInt32Array:
	var result := PackedInt32Array()
	var x := index % _w
	if x > 0:
		result.append(index - 1)
	if x < _w - 1:
		result.append(index + 1)
	if index >= _w:
		result.append(index - _w)
	if index < _w * (_h - 1):
		result.append(index + _w)
	return result


func _flood(mask: PackedByteArray, visited: PackedByteArray, start: int) -> PackedInt32Array:
	var region := PackedInt32Array([start])
	visited[start] = 1
	var head := 0
	while head < region.size():
		for n in _neighbors(region[head]):
			if mask[n] == 1 and visited[n] == 0:
				visited[n] = 1
				region.append(n)
		head += 1
	return region


## Estende um vão estrito pelos pixels claros vizinhos (mesmo critério do fundo externo).
func _grow_inside(region: PackedInt32Array, loose: PackedByteArray) -> PackedInt32Array:
	var seen := {}
	for p in region:
		seen[p] = true
	var result := region.duplicate()
	var head := 0
	while head < result.size():
		for n in _neighbors(result[head]):
			if loose[n] == 1 and not seen.has(n):
				seen[n] = true
				result.append(n)
		head += 1
	return result


func _peel_fringe(source: Image, background: PackedByteArray) -> void:
	var frontier := PackedInt32Array()
	for index in _w * _h:
		if background[index] == 1:
			frontier.append(index)
	for step in FRINGE_DEPTH:
		var next := PackedInt32Array()
		for p in frontier:
			for n in _neighbors(p):
				if background[n] == 1:
					continue
				var c := source.get_pixel(n % _w, n / _w)
				if _is_background_color(c, FRINGE_MIN, FRINGE_SPREAD):
					background[n] = 1
					next.append(n)
		frontier = next


## Zera o fundo e, na faixa de borda, separa a mistura "contorno + branco" em alfa.
func _soften_edges(source: Image, background: PackedByteArray) -> Image:
	var distance := _distance_to_background(background)
	var result: Image = source.duplicate()
	var white := _background_color(source, background)
	for y in _h:
		for x in _w:
			var index := y * _w + x
			if background[index] == 1:
				result.set_pixel(x, y, Color(0, 0, 0, 0))
			elif distance[index] <= EDGE_BAND:
				result.set_pixel(x, y, _unmix(source, background, x, y, white))
	return result


func _distance_to_background(background: PackedByteArray) -> PackedByteArray:
	var distance := PackedByteArray()
	distance.resize(_w * _h)
	distance.fill(255)
	var frontier := PackedInt32Array()
	for index in _w * _h:
		if background[index] == 1:
			distance[index] = 0
			frontier.append(index)
	for step in range(1, EDGE_BAND + 1):
		var next := PackedInt32Array()
		for p in frontier:
			for n in _neighbors(p):
				if distance[n] == 255:
					distance[n] = step
					next.append(n)
		frontier = next
	return distance


func _background_color(source: Image, background: PackedByteArray) -> Color:
	var sum := Vector3.ZERO
	var count := 0
	for index in range(0, _w * _h, 7):
		if background[index] == 1:
			var c := source.get_pixel(index % _w, index / _w)
			sum += Vector3(c.r, c.g, c.b)
			count += 1
	sum /= maxi(count, 1)
	return Color(sum.x, sum.y, sum.z)


func _unmix(source: Image, background: PackedByteArray, x: int, y: int, white: Color) -> Color:
	var color := source.get_pixel(x, y)
	var ink := color
	for ny in range(maxi(y - 3, 0), mini(y + 4, _h)):
		for nx in range(maxi(x - 3, 0), mini(x + 4, _w)):
			if background[ny * _w + nx] == 0:
				var other := source.get_pixel(nx, ny)
				if other.get_luminance() < ink.get_luminance():
					ink = other
	var full := Vector3(white.r - ink.r, white.g - ink.g, white.b - ink.b)
	# Sem contorno escuro por perto não há mistura confiável: mantém o pixel.
	if full.length() < 0.5:
		return color
	var part := Vector3(white.r - color.r, white.g - color.g, white.b - color.b)
	var alpha := clampf(part.dot(full) / full.length_squared(), 0.0, 1.0)
	if alpha > 0.95:
		return color
	return Color(ink.r, ink.g, ink.b, alpha)


## Junta os componentes conexos de cada célula da grade (peças podem ter partes soltas).
func _group_by_cell(image: Image, cols: int, rows: int) -> Array:
	var solid := PackedByteArray()
	solid.resize(_w * _h)
	for index in _w * _h:
		solid[index] = 1 if image.get_pixel(index % _w, index / _w).a > 0.0 else 0
	var cells: Array = []
	for i in cols * rows:
		cells.append(PackedInt32Array())
	var visited := PackedByteArray()
	visited.resize(_w * _h)
	for index in _w * _h:
		if solid[index] == 0 or visited[index] == 1:
			continue
		var region := _flood(solid, visited, index)
		if region.size() < SPECK_AREA:
			continue
		var center := Vector2.ZERO
		for p in region:
			center += Vector2(p % _w, p / _w)
		center /= region.size()
		var cell := int(center.y * rows / _h) * cols + int(center.x * cols / _w)
		var pixels: PackedInt32Array = cells[cell]
		pixels.append_array(region)
		cells[cell] = pixels
	return cells


func _compose(image: Image, pixels: PackedInt32Array, size: int) -> Image:
	var bounds := Rect2i(pixels[0] % _w, pixels[0] / _w, 1, 1)
	for p in pixels:
		bounds = bounds.expand(Vector2i(p % _w, p / _w))
		bounds = bounds.expand(Vector2i(p % _w + 1, p / _w + 1))
	var side := ceili(maxi(bounds.size.x, bounds.size.y) / (1.0 - 2.0 * MARGIN))
	var canvas := Image.create_empty(side, side, false, Image.FORMAT_RGBA8)
	var offset := (Vector2i(side, side) - bounds.size) / 2 - bounds.position
	for p in pixels:
		var at := Vector2i(p % _w, p / _w)
		var c := image.get_pixelv(at)
		# Alfa pré-multiplicado: o Lanczos não puxa cor dos pixels transparentes.
		canvas.set_pixelv(at + offset, Color(c.r * c.a, c.g * c.a, c.b * c.a, c.a))
	canvas.resize(size, size, Image.INTERPOLATE_LANCZOS)
	_unpremultiply(canvas)
	canvas.fix_alpha_edges()
	return canvas


func _unpremultiply(image: Image) -> void:
	for y in image.get_height():
		for x in image.get_width():
			var c := image.get_pixel(x, y)
			if c.a < 0.02:
				image.set_pixel(x, y, Color(0, 0, 0, 0))
			else:
				image.set_pixel(x, y, Color(
						minf(c.r / c.a, 1.0), minf(c.g / c.a, 1.0), minf(c.b / c.a, 1.0), c.a))


func _save(image: Image, destination: String, out_dir: String, force: bool) -> int:
	var path := ProjectSettings.globalize_path("res://" + destination)
	if not out_dir.is_empty():
		path = out_dir.path_join(destination.get_file())
	if FileAccess.file_exists(path) and not force:
		print("já existe, mantido: ", path)
		return 0
	DirAccess.make_dir_recursive_absolute(path.get_base_dir())
	var error := image.save_png(path)
	if error != OK:
		printerr("Falha ao salvar ", path, " (erro ", error, ")")
		return 1
	print("salvo: ", path)
	return 0
