extends SceneTree
## Apaga a linha/sombra pintada sob os pés das folhas "parado" (o jogo já desenha a sombra).
## Uso: bash tools/godot.sh raw --script res://tools/clean_ground_line.gd [-- --force]
## Grava em art/raw/<id>/limpo/; o original nunca é alterado.

# Cada corte é uma linha quebrada [x, última linha mantida], em pixels da célula:
# nas colunas que ela cobre, tudo abaixo é apagado. Medido sobre cada folha, não é genérico.
# lenhador_parado_v3 não tem linha e por isso não está na tabela.
const SHEETS := [
	{
		# Folha 6x5 (células 464x562). Linha solta em y 545-548, vão transparente em 539-544 em todos os 30 quadros; pé termina em 538.
		"id": "saci_acao_v3", "source": "ajuste", "cols": 6, "rows": 5,
		"cuts": [[[0, 538], [463, 538]]],
	},
	{
		# Linha solta, separada do pé por um vão transparente.
		"id": "saci_parado_v3", "source": "ajuste", "cols": 5, "rows": 2,
		"cuts": [[[0, 632], [475, 632]]],
	},
	{
		# Linha laranja à direita da sandália.
		"id": "turista_parado_v3", "source": "ajuste", "cols": 6, "rows": 2,
		"cuts": [[[273, 757], [274, 757], [278, 753], [353, 753]]],
	},
	{
		# Elipse preta encostada na sola: o corte do meio segue o contorno do sapato.
		"id": "grileiro_parado_v3", "source": "12q", "cols": 6, "rows": 2,
		"cuts": [
			[[0, 760], [81, 760]],
			[[82, 764], [111, 764], [125, 765], [140, 766], [160, 766], [174, 765],
					[182, 763], [191, 761]],
			[[192, 760], [277, 760]],
		],
	},
	{
		# Só as pontas da sombra que sobram dos dois lados da esteira.
		"id": "trator_parado_v3", "source": "ajuste", "cols": 6, "rows": 2,
		"cuts": [
			[[8, 401], [30, 401], [33, 402], [42, 406], [46, 407], [47, 408]],
			[[296, 411], [300, 409], [307, 406], [309, 404], [338, 403]],
		],
	},
	{
		# Fase B (ajuste): folha 6x6 (células 396x552). Linha solta em y 540-543 em todos os 36 quadros; pés terminam em 538.
		"id": "saci_comemora_v3", "source": "ajuste", "cols": 6, "rows": 6,
		"cuts": [[[0, 538], [395, 538]]],
	},
	{
		# Fase B (ajuste): folha 6x6 (células 504x728). Sombra preta sob a sola em y 717-723; sola termina em 716 nos quadros medidos.
		"id": "grileiro_afogando_v3", "source": "ajuste", "cols": 6, "rows": 6,
		"cuts": [[[0, 716], [503, 716]]],
	},
]

# Onde o corte atravessa o desenho, a primeira linha apagada fica meio transparente (sem serrilhado).
const EDGE_ALPHA := 0.5


func _initialize() -> void:
	var force := OS.get_cmdline_user_args().has("--force")
	var failures := 0
	for sheet: Dictionary in SHEETS:
		failures += _clean_sheet(sheet, force)
	quit(0 if failures == 0 else 1)


func _clean_sheet(sheet: Dictionary, force: bool) -> int:
	var id: String = sheet["id"]
	var folder := ProjectSettings.globalize_path("res://art/raw/" + id)
	var file := id + "-1.png"
	var destination := folder.path_join("limpo").path_join(file)
	if FileAccess.file_exists(destination) and not force:
		print("já existe, mantido: ", destination)
		return 0
	var source: String = sheet["source"]
	var image := Image.load_from_file(folder.path_join(source).path_join(file))
	if image == null:
		printerr("Falha ao abrir a folha de ", id)
		return 1
	image.convert(Image.FORMAT_RGBA8)
	var removed := _clean_cells(image, sheet)
	DirAccess.make_dir_recursive_absolute(destination.get_base_dir())
	var error := image.save_png(destination)
	if error != OK:
		printerr("Falha ao salvar ", destination, " (erro ", error, ")")
		return 1
	print("salvo: ", destination, " (", removed, " pixels alterados)")
	return 0


func _clean_cells(image: Image, sheet: Dictionary) -> int:
	var cols: int = sheet["cols"]
	var rows: int = sheet["rows"]
	var cell := Vector2i(image.get_width() / cols, image.get_height() / rows)
	var cuts: Array = sheet["cuts"]
	var removed := 0
	for i in cols * rows:
		var origin := Vector2i(i % cols, i / cols) * cell
		for cut: Array in cuts:
			removed += _apply_cut(image, origin, cell, cut)
	return removed


func _apply_cut(image: Image, origin: Vector2i, cell: Vector2i, cut: Array) -> int:
	var removed := 0
	var first: int = cut[0][0]
	var last: int = cut[cut.size() - 1][0]
	for x in range(first, last + 1):
		var limit := _limit_at(cut, x)
		var on_drawing := image.get_pixelv(origin + Vector2i(x, limit)).a > 0.5
		for y in range(limit + 1, cell.y):
			var at := origin + Vector2i(x, y)
			var color := image.get_pixelv(at)
			if color.a == 0.0:
				continue
			color.a = color.a * EDGE_ALPHA if on_drawing and y == limit + 1 else 0.0
			image.set_pixelv(at, color)
			removed += 1
	return removed


func _limit_at(cut: Array, x: int) -> int:
	for i in range(1, cut.size()):
		var a: Array = cut[i - 1]
		var b: Array = cut[i]
		if x <= int(b[0]):
			return roundi(remap(x, a[0], b[0], a[1], b[1]))
	return int(cut[cut.size() - 1][1])
