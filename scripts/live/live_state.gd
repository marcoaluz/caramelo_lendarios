class_name LiveState
extends RefCounted
## O que o perfil guarda da loja, do passe, das missões, do presente do dia e dos enfeites
## (PROGRESSAO §9.2, seções novas da v6). Só dados e arquivo; as ações estão em live_ops.gd.

const Calendar = preload("res://scripts/daily/calendar.gd")
const Cosmetics = preload("res://scripts/live/cosmetics.gd")
const Missions = preload("res://scripts/live/missions.gd")
const Season = preload("res://scripts/live/season.gd")

var products: Array = []      # ids de produtos únicos já comprados (guardião fica no próprio perfil)
var cosmetics: Array = []     # enfeites do jogador
var equipped: Dictionary = {} # slot -> id; ausente = o padrão do jogo
var gift: Dictionary = {"last": "", "count": 0}
var missions: Dictionary = {"date": "", "ids": [], "done": {}, "claimed": []}
var season_id: String = ""
var season_xp: int = 0
var claimed: Dictionary = {"free": [], "premium": []}  # níveis já recebidos
var bonus: Dictionary = {"free": 0, "premium": 0}      # prêmios extras já recebidos (depois do 30)
var wild: int = 0             # curingas: fragmento que serve para qualquer carta do jogador


func to_dict() -> Dictionary:
	return {
		"products": products.duplicate(), "cosmetics": cosmetics.duplicate(), "equipped": equipped.duplicate(),
		"gift": gift.duplicate(), "missions": missions.duplicate(true), "season_id": season_id,
		"season_xp": season_xp, "claimed": claimed.duplicate(true),
		"bonus": bonus.duplicate(), "wild": wild,
	}


func owns(cosmetic: String) -> bool:
	return cosmetics.has(cosmetic)


## Enfeite em uso no `slot`; "" = o padrão do jogo.
func using(slot: String) -> String:
	return str(equipped.get(slot, ""))


## Trilha paga da temporada em andamento.
func has_premium() -> bool:
	return season_id != "" and products.has(str(Season.by_id(season_id).get("product", "?")))


func write(cf: ConfigFile) -> void:
	cf.set_value("loja", "compras", products)
	cf.set_value("loja", "enfeites", cosmetics)
	cf.set_value("loja", "em_uso", equipped)
	cf.set_value("loja", "curingas", wild)
	cf.set_value("presente", "ultimo", str(gift["last"]))
	cf.set_value("presente", "recebidos", int(gift["count"]))
	cf.set_value("missoes", "data", str(missions["date"]))
	cf.set_value("missoes", "ids", missions["ids"])
	cf.set_value("missoes", "feito", missions["done"])
	cf.set_value("missoes", "recebidas", missions["claimed"])
	cf.set_value("passe", "temporada", season_id)
	cf.set_value("passe", "xp", season_xp)
	cf.set_value("passe", "gratis", claimed["free"])
	cf.set_value("passe", "premium", claimed["premium"])
	cf.set_value("passe", "extras", bonus)


## Lê saturando valores ruins; seção ausente = padrões.
static func read(cf: ConfigFile) -> LiveState:
	var s := LiveState.new()
	s.products = _strings(cf.get_value("loja", "compras", []))
	s.cosmetics = _strings(cf.get_value("loja", "enfeites", []))
	var on: Variant = cf.get_value("loja", "em_uso", {})
	if on is Dictionary:
		for slot in on:
			var id := str(on[slot])
			var row := Cosmetics.item(id)
			if s.cosmetics.has(id) and not row.is_empty() and str(row["slot"]) == str(slot):
				s.equipped[str(slot)] = id
	s.wild = _count(cf.get_value("loja", "curingas", 0))
	s.gift = {"last": _date(cf.get_value("presente", "ultimo", "")), "count": _count(cf.get_value("presente", "recebidos", 0))}
	s.missions = _read_missions(cf)
	s.season_id = str(cf.get_value("passe", "temporada", ""))
	s.season_xp = _count(cf.get_value("passe", "xp", 0))
	s.claimed = {"free": _levels(cf.get_value("passe", "gratis", [])), "premium": _levels(cf.get_value("passe", "premium", []))}
	var extra: Variant = cf.get_value("passe", "extras", {})
	if extra is Dictionary:
		for track: String in Season.TRACKS:
			s.bonus[track] = _count((extra as Dictionary).get(track, 0))
	return s


static func _read_missions(cf: ConfigFile) -> Dictionary:
	var out := {"date": _date(cf.get_value("missoes", "data", "")), "ids": [], "done": {}, "claimed": []}
	if out["date"] == "":
		return out
	var known := func(id): return Missions.LIST.has(id)
	out["ids"] = _strings(cf.get_value("missoes", "ids", [])).filter(known).slice(0, Missions.PER_DAY)
	var done: Variant = cf.get_value("missoes", "feito", {})
	if done is Dictionary:
		for id in done:
			if Missions.LIST.has(id):
				out["done"][str(id)] = clampi(_count(done[id]), 0, Missions.goal(str(id)))
	out["claimed"] = _strings(cf.get_value("missoes", "recebidas", [])).filter(known)
	return out


static func _strings(raw: Variant) -> Array:
	var out: Array = []
	if raw is Array:
		for v in raw:
			if v is String and v != "" and not out.has(v):
				out.append(v)
	return out


static func _levels(raw: Variant) -> Array:
	var out: Array = []
	if raw is Array:
		for v in raw:
			if v is int and v >= 1 and v <= Season.LEVELS and not out.has(v):
				out.append(v)
	return out


static func _count(raw: Variant) -> int:
	return maxi(0, int(raw)) if raw is int else 0


static func _date(raw: Variant) -> String:
	return str(raw) if raw is String and Calendar.is_valid(str(raw)) else ""
