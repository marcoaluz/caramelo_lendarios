extends RefCounted
## Exemplos de solução para o botão Dica (P19), pré-calculados por tools/make_hints.gd com
## Rules.solve(level, 1, 99, 1) para não travar a tela no toque. tests/test_dicas.gd confere
## que o arquivo bate com o solucionador em todas as fases do jogo.

const PATH := "res://data/hint_examples.json"

static var _cache: Dictionary = {}
static var _loaded := false


## id da fase -> Array de {type, cell: Vector2i, dir} (e `target: Vector2i` no ET, RULES 2.7).
## Arquivo ausente/ilegível = {}.
static func load_all() -> Dictionary:
	if not _loaded:
		_loaded = true
		_cache = parse(FileAccess.get_file_as_string(PATH))
	return _cache


static func parse(text: String) -> Dictionary:
	var out := {}
	var data: Variant = JSON.parse_string(text)
	if not (data is Dictionary):
		return out
	var raw: Dictionary = data
	for id in raw:
		var items: Array = raw[id]
		out[str(id)] = parse_list(items)
	return out


## Um exemplo no formato do arquivo (também o `meta.example` do Infinito, INFINITO §5.1).
static func parse_list(items: Array) -> Array:
	var list: Array = []
	for item in items:
		var d: Dictionary = item
		var p := {"type": str(d["type"]), "cell": Vector2i(int(d["x"]), int(d["y"])), "dir": int(d["dir"])}
		if d.has("tx") and d.has("ty"):  # alvo do ET (RULES 2.7)
			p["target"] = Vector2i(int(d["tx"]), int(d["ty"]))
		list.append(p)
	return list


## Formato do arquivo: {"p01": [{"type": "caramelo", "x": 1, "y": 0, "dir": 2}], ...}; o ET leva
## também "tx" e "ty" (o alvo).
static func to_json(examples: Dictionary) -> String:
	var raw := {}
	var ids: Array = examples.keys()
	ids.sort()
	for id in ids:
		var items: Array = []
		var list: Array = examples[id]
		for p in list:
			var c: Vector2i = p["cell"]
			var item := {"type": p["type"], "x": c.x, "y": c.y, "dir": int(p.get("dir", 0))}
			if p.has("target"):
				var t: Vector2i = p["target"]
				item["tx"] = t.x
				item["ty"] = t.y
			items.append(item)
		raw[id] = items
	return JSON.stringify(raw, "\t", false)
