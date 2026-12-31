extends RefCounted
## Catálogo da loja (MONETIZACAO §4) em data/loja.json. Os preços do arquivo são só exibição: na
## loja de verdade o texto vem do provedor. Todo produto diz antes o que entrega; nada é sorteado.

const Rewards = preload("res://scripts/live/rewards.gd")
const Season = preload("res://scripts/live/season.gd")

const PATH := "res://data/loja.json"
const PRICE_UNSET := "Preço a definir"
const KINDS := ["guardiao", "pacote", "dicas", "passe"]
## O que dinheiro pode dar: nunca moedas nem fragmentos, que viram Poder ou estrela de carta.
const GIVE_KEYS := ["guardian", "hints", "cosmetics"]
const PASS_PREFIX := "passe_"

static var _data: Dictionary = {}
static var _loaded := false


static func data() -> Dictionary:
	if not _loaded:
		_loaded = true
		_data = read(PATH)
	return _data


static func read(path: String) -> Dictionary:
	var out := {"itens": [], "passe": {}}
	if not FileAccess.file_exists(path):
		return out
	var raw: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	if not raw is Dictionary or not (raw as Dictionary).get("itens") is Array:
		return out
	out["itens"] = (raw["itens"] as Array).filter(func(p): return p is Dictionary and error_of(p) == "")
	if raw.get("passe") is Dictionary:
		out["passe"] = raw["passe"]
	return out


static func error_of(p: Dictionary) -> String:
	for key in ["id", "kind", "once", "name", "text", "price", "gives"]:
		if not p.has(key):
			return "falta '%s'" % key
	if not str(p["kind"]) in KINDS:
		return "tipo desconhecido '%s'" % p["kind"]
	var gives: Dictionary = p["gives"]
	for key in gives:
		if not key in GIVE_KEYS:
			return "dinheiro não pode dar '%s'" % key
	return Rewards.error_of(gives)


static func products() -> Array:
	return data()["itens"]


## Produto por id, incluindo o passe de cada temporada (`passe_s1`...); {} se não existe.
static func product(id: String) -> Dictionary:
	for p: Dictionary in products():
		if str(p["id"]) == id:
			return p
	if id.begins_with(PASS_PREFIX):
		var s := Season.by_id(id.trim_prefix(PASS_PREFIX))
		var info: Dictionary = data()["passe"]
		if not s.is_empty() and not info.is_empty():
			return {"id": id, "kind": "passe", "once": true, "name": "Passe: %s" % s["name"],
				"text": str(info.get("text", "")), "price": str(info.get("price", "")), "gives": {}}
	return {}


## Ids que a loja precisa conhecer: os produtos e o passe de cada temporada.
static func all_ids() -> Array:
	var out: Array = products().map(func(p): return str(p["id"]))
	for s: Dictionary in Season.seasons():
		out.append(str(s["product"]))
	return out


static func is_once(id: String) -> bool:
	return bool(product(id).get("once", true))


## Preço na tela: o da loja, senão o do catálogo, senão "Preço a definir".
static func price_text(id: String, from_store: String) -> String:
	if from_store != "":
		return from_store
	var own := str(product(id).get("price", ""))
	return own if own != "" else PRICE_UNSET
