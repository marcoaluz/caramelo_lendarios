extends RefCounted
## Enfeites (MONETIZACAO §3): só aparência. As regras nunca leem nada daqui.
## Catálogo em data/enfeites.json: {id, slot, name, color?, coins?, source?, style?, image?}.
## `coins` = comprado com moedas do jogo; `source` = de onde vem o que não se compra com moedas.

const PATH := "res://data/enfeites.json"
const SLOTS := ["lenco", "moldura", "vitoria", "fundo"]
const SLOT_NAMES := {
	"lenco": "Lenço do Caramelo", "moldura": "Moldura do tabuleiro",
	"vitoria": "Festa da vitória", "fundo": "Fundo da tela inicial",
}
const SLOT_DEFAULT := {
	"lenco": "Lenço vermelho", "moldura": "Madeira", "vitoria": "Estrelinhas", "fundo": "Clareira",
}

static var _items: Array = []
static var _loaded := false


## Itens do catálogo, na ordem do arquivo; [] sem o arquivo (a demo não o leva).
static func items() -> Array:
	if not _loaded:
		_loaded = true
		_items = read_items(PATH)
	return _items


static func read_items(path: String) -> Array:
	if not FileAccess.file_exists(path):
		return []
	var data: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	if not data is Dictionary or not (data as Dictionary).get("itens") is Array:
		return []
	return ((data as Dictionary)["itens"] as Array).filter(func(r): return r is Dictionary and str(r.get("slot", "")) in SLOTS)


static func item(id: String) -> Dictionary:
	for r: Dictionary in items():
		if str(r["id"]) == id:
			return r
	return {}


static func of_slot(slot: String) -> Array:
	return items().filter(func(r): return str(r["slot"]) == slot)


static func name_of(id: String) -> String:
	return str(item(id).get("name", id))


## Preço em moedas; 0 = não se compra com moedas.
static func price(id: String) -> int:
	return int(item(id).get("coins", 0))


## Cor do enfeite; `fallback` sem enfeite ou sem cor própria.
static func color(id: String, fallback := Color.WHITE) -> Color:
	var hex := str(item(id).get("color", ""))
	return Color(hex) if hex != "" else fallback


## Folha cinza do lenço que acompanha a folha `path` do Caramelo ("" se não existe).
static func scarf_path(path: String) -> String:
	var out := path.get_basename() + "_lenco.png"
	return out if ResourceLoader.exists(out) else ""
