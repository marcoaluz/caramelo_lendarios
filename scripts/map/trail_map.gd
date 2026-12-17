extends RefCounted
## Geometria da trilha (PROGRESSAO §23.9): posição de cada nó, faixa de capítulo e portal em
## px lógicos (`x` de 0 a 720, `up` de baixo para cima). Sem aleatório, sem semente, sem seno:
## mesma entrada, mesmos bytes. `data/mapa.json` é a saída de `build` gravada por tools/gen_mapa.gd.

const WIDTH := 720
const CENTER_X := 360
const X_CYCLE := [360, 480, 530, 480, 360, 240, 190, 240]
const TRAINING_UP := 110
const BASE_FIRST := 200
const BANNER_OFF := 80
const FIRST_OFF := 230
const STEP := 150
const PORTAL_OFF := 200
const NEXT_BASE_OFF := 140
const TOP_PAD := 220
const MARCOS := [5, 10, 15]
const FORMAT := 1
const GENERATOR := "tools/gen_mapa.gd"
const PATH := "res://data/mapa.json"

static var _warned := false


## Mapa de todas as fases de capítulo (book >= 1) e do Treino (book 0) presentes em `levels`.
static func build(levels: Array) -> Dictionary:
	var training: Array = []
	var books: Array = []
	for lv: Dictionary in levels:
		var b := int(lv["book"])
		if b == 0:
			training.append(str(lv["id"]))
		elif b >= 1 and b < LevelLoader.GAME_CHAPTERS.size() and not books.has(b):
			books.append(b)
	books.sort()
	var chapters: Array = []
	var base := BASE_FIRST
	for b: int in books:
		var chapter := _chapter(levels, b, base)
		chapters.append(chapter)
		var portal: Dictionary = chapter["portal"]
		base = int(portal["up"]) + NEXT_BASE_OFF
	return {
		"format": FORMAT, "generator": GENERATOR, "width": WIDTH, "top_pad": TOP_PAD,
		"training": {"book": 0, "x": CENTER_X, "up": TRAINING_UP, "ids": training},
		"chapters": chapters,
	}


static func _chapter(levels: Array, book: int, base: int) -> Dictionary:
	var nodes: Array = []
	var last_number := 0
	for lv: Dictionary in levels:
		if int(lv["book"]) == book:
			last_number = maxi(last_number, int(lv["number"]))
	var last_up := base + FIRST_OFF
	for lv: Dictionary in levels:
		if int(lv["book"]) != book:
			continue
		var k := int(lv["number"])
		var up := base + FIRST_OFF + STEP * (k - 1)
		last_up = up
		var kind := "comum"
		if k == last_number:
			kind = "prova"
		elif MARCOS.has(k):
			kind = "marco"
		nodes.append({"id": str(lv["id"]), "number": k, "x": X_CYCLE[(k - 1) % X_CYCLE.size()],
			"up": up, "kind": kind})
	var dir := str(LevelLoader.GAME_CHAPTERS[book]["dir"]).get_file()
	return {
		"book": book, "dir": dir, "base": base,
		"banner": {"x": CENTER_X, "up": base + BANNER_OFF},
		"nodes": nodes,
		"portal": {"x": CENTER_X, "up": last_up + PORTAL_OFF},
	}


## O arquivo gravado: JSON indentado, chaves na ordem de `build`, terminado em nova linha.
static func to_text(data: Dictionary) -> String:
	return JSON.stringify(data, "  ", false) + "\n"


## Altura do mundo com os `chapters` primeiros capítulos da trilha visíveis (3 no completo, 2 no lançamento).
static func content_height(data: Dictionary, chapters: int) -> int:
	var list: Array = data["chapters"]
	var shown := mini(maxi(chapters, 0), list.size())
	var top_pad := int(data.get("top_pad", TOP_PAD))
	if shown == 0:
		return top_pad + BASE_FIRST
	var chapter: Dictionary = list[shown - 1]
	var portal: Dictionary = chapter["portal"]
	return int(portal["up"]) + top_pad


## Lê `path`; vale o arquivo só se bate com `levels` (leniente, nunca trava). Senão devolve `build`.
static func load_map(path: String, levels: Array) -> Dictionary:
	var fallback := build(levels)
	if not FileAccess.file_exists(path):
		return _reject(fallback, "arquivo ausente")
	var json := JSON.new()  # sem o erro impresso pelo parse_string: arquivo ruim só cai no calculado
	if json.parse(FileAccess.get_file_as_string(path)) != OK or not json.data is Dictionary:
		return _reject(fallback, "JSON inválido")
	var data: Dictionary = _ints(json.data)
	if not data.get("format") is int or int(data["format"]) != FORMAT:
		return _reject(fallback, "format diferente de 1")
	var training: Variant = data.get("training")
	if not training is Dictionary or not _same_ids((training as Dictionary).get("ids"), _ids(levels, 0)):
		return _reject(fallback, "Treino diferente")
	var chapters: Variant = data.get("chapters")
	if not chapters is Array:
		return _reject(fallback, "sem capítulos")
	for b in range(1, LevelLoader.GAME_CHAPTERS.size()):
		var want := _ids(levels, b)
		if want.is_empty():
			continue
		if b > (chapters as Array).size() or not _chapter_ok((chapters as Array)[b - 1], want):
			return _reject(fallback, "capítulo %d diferente" % b)
	return data


static func _chapter_ok(chapter: Variant, want: Array) -> bool:
	if not chapter is Dictionary or not (chapter as Dictionary).get("nodes") is Array:
		return false
	var nodes: Array = (chapter as Dictionary)["nodes"]
	var got: Array = []
	for n: Variant in nodes:
		if not n is Dictionary or not (n as Dictionary).get("x") is int or not (n as Dictionary).get("up") is int:
			return false
		got.append(str((n as Dictionary).get("id", "")))
	return got == want


static func _same_ids(a: Variant, b: Array) -> bool:
	return a is Array and (a as Array).map(func(v: Variant) -> String: return str(v)) == b


static func _ids(levels: Array, book: int) -> Array:
	var out: Array = []
	for lv: Dictionary in levels:
		if int(lv["book"]) == book:
			out.append(str(lv["id"]))
	return out


static func _reject(fallback: Dictionary, why: String) -> Dictionary:
	if not _warned:
		_warned = true
		push_warning("data/mapa.json ignorado (%s); usando o mapa calculado." % why)
	return fallback


## JSON lê todo número como float; devolve inteiros onde o valor é inteiro.
static func _ints(v: Variant) -> Variant:
	if v is Dictionary:
		var d := {}
		for k: Variant in v:
			d[k] = _ints(v[k])
		return d
	if v is Array:
		var a: Array = []
		for x: Variant in v:
			a.append(_ints(x))
		return a
	if v is float and v == floorf(v):
		return int(v)
	return v
