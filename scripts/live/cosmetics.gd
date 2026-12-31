extends RefCounted
## Enfeites (MONETIZACAO §3): só aparência. As regras nunca leem nada daqui.
## Catálogo em data/enfeites.json: {id, slot, name, color?, coins?, source?, style?, image?,
## coat? (3 cores: corpo, manchas, peito), glow? (brilho em volta), colors? (borda das cartas)}.
## `coins` = comprado com moedas do jogo; `source` = de onde vem o que não se compra com moedas.

const PATH := "res://data/enfeites.json"
const SLOTS := ["pelo", "lenco", "borda", "moldura", "vitoria", "fundo"]
const SLOT_NAMES := {
	"pelo": "Visual do Caramelo", "lenco": "Lenço do Caramelo", "borda": "Borda das cartas", "moldura": "Moldura do tabuleiro",
	"vitoria": "Festa da vitória", "fundo": "Fundo da tela inicial",
}
const SLOT_DEFAULT := {
	"pelo": "Caramelo de sempre", "lenco": "Lenço vermelho", "borda": "Só o metal", "moldura": "Madeira", "vitoria": "Estrelinhas", "fundo": "Clareira",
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


## Cores do pelo (corpo, manchas, peito); [] = o Caramelo de sempre.
static func coat_colors(id: String) -> Array:
	return (item(id).get("coat", []) as Array).map(func(hex): return Color(str(hex)))


## Brilho em volta do Caramelo; transparente = sem brilho.
static func glow(id: String) -> Color:
	var hex := str(item(id).get("glow", ""))
	return Color(hex) if hex != "" else Color.TRANSPARENT
