extends RefCounted
## Cartões de guardião (docs/CARTOES.md): uma frase por guardião, lida de data/cartoes.json.
## Arquivo ausente ou id sem cartão: texto vazio, sem erro na tela (CARTOES §4).

const PATH := "res://data/cartoes.json"

static var _cards := {}
static var _loaded := false


static func text_of(gid: String) -> String:
	if not _loaded:
		_load()
	return str(_cards.get(gid, ""))


static func _load() -> void:
	_loaded = true
	var json := JSON.new()
	if not FileAccess.file_exists(PATH) or json.parse(FileAccess.get_file_as_string(PATH)) != OK:
		return
	if json.data is Dictionary and (json.data as Dictionary).get("cards") is Dictionary:
		_cards = (json.data as Dictionary)["cards"]
