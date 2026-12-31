extends RefCounted
## Passe da temporada (PROGRESSAO §26): dados em data/temporadas.json, 30 níveis de XP e duas
## trilhas. Nada é sorteado e nada pago muda como uma fase se resolve: a trilha premium só tem
## enfeites, dicas e curingas (fragmento de carta, que é só coleção). Funções puras: a data entra como parâmetro.

const Calendar = preload("res://scripts/daily/calendar.gd")
const Rewards = preload("res://scripts/live/rewards.gd")

const PATH := "res://data/temporadas.json"
const LEVELS := 30
const DEFAULT_XP_PER_LEVEL := 100
## XP por origem. Missão: Missions.XP.
const XP_NEW_STAGE := 20
const XP_DAILY_WIN := 30
const TRACKS := ["free", "premium"]
## O que a trilha paga pode dar: moedas compram Poder, então ficam de fora; curinga só sobe a estrela
## da carta, que nunca muda uma fase (PROGRESSAO §22.2, MONETIZACAO §1).
const PREMIUM_KEYS := ["hints", "wild", "cosmetics"]
## Depois do nível 30: um prêmio a cada BONUS_XP, sem fim.
const BONUS_XP := 200
const BONUS := {"free": {"coins": 10}, "premium": {"wild": 5}}

static var _seasons: Array = []
static var _xp := DEFAULT_XP_PER_LEVEL
static var _loaded := false


static func seasons() -> Array:
	if not _loaded:
		_loaded = true
		var data := read(PATH)
		_seasons = data["temporadas"]
		_xp = int(data["xp_por_nivel"])
	return _seasons


## Leniente: sem arquivo (a demo não o leva) ou com ele ruim, não há temporada.
static func read(path: String) -> Dictionary:
	var out := {"temporadas": [], "xp_por_nivel": DEFAULT_XP_PER_LEVEL}
	if not FileAccess.file_exists(path):
		return out
	var data: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	if not data is Dictionary or not (data as Dictionary).get("temporadas") is Array:
		return out
	var list: Array = data["temporadas"]
	var usable := func(s): return s is Dictionary and error_of(s) == ""
	out["temporadas"] = list.filter(usable)
	out["xp_por_nivel"] = maxi(1, int(data.get("xp_por_nivel", DEFAULT_XP_PER_LEVEL)))
	return out


## "" se a temporada é válida; senão o problema.
static func error_of(s: Dictionary) -> String:
	for key in ["id", "name", "start", "end", "guest", "product", "free", "premium"]:
		if not s.has(key):
			return "falta '%s'" % key
	if not Calendar.is_valid(str(s["start"])) or not Calendar.is_valid(str(s["end"])) or str(s["start"]) > str(s["end"]):
		return "datas inválidas"
	for track in TRACKS:
		var list: Array = s[track]
		if list.size() != LEVELS:
			return "%s precisa de %d níveis" % [track, LEVELS]
		for i in list.size():
			var r: Dictionary = list[i]
			var err := Rewards.error_of(r)
			if err != "":
				return "%s nível %d: %s" % [track, i + 1, err]
			if track == "premium":
				for key in r:
					if not key in PREMIUM_KEYS:
						return "premium nível %d não pode dar '%s'" % [i + 1, key]
	return ""


static func by_id(id: String) -> Dictionary:
	for s: Dictionary in seasons():
		if str(s["id"]) == id:
			return s
	return {}


## Temporada aberta em `date`: a última que já começou (a última do arquivo fica aberta até
## existir outra); {} antes da primeira.
static func current(date: String) -> Dictionary:
	var out := {}
	for s: Dictionary in seasons():
		if str(s["start"]) <= date and (out.is_empty() or str(s["start"]) > str(out["start"])):
			out = s
	return out


## Dias que faltam, contando hoje; -1 = sem data para acabar (não há próxima temporada).
static func days_left(s: Dictionary, date: String) -> int:
	if s.is_empty() or date > str(s["end"]):
		return -1
	return Calendar.to_days(str(s["end"])) - Calendar.to_days(date) + 1


static func xp_per_level() -> int:
	seasons()
	return _xp


## Nível alcançado (0 a 30).
static func level_of(xp: int) -> int:
	@warning_ignore("integer_division")
	return clampi(xp / xp_per_level(), 0, LEVELS)


## Prêmios extras alcançados depois do nível 30.
static func bonus_count(xp: int) -> int:
	@warning_ignore("integer_division")
	return maxi(0, xp - LEVELS * xp_per_level()) / BONUS_XP


## XP dentro do nível em andamento (cheio no 30).
static func xp_in_level(xp: int) -> int:
	return xp_per_level() if level_of(xp) >= LEVELS else xp % xp_per_level()


## Recompensa do nível `n` (1 a 30) na trilha.
static func reward(s: Dictionary, track: String, n: int) -> Dictionary:
	if s.is_empty() or n < 1 or n > LEVELS:
		return {}
	var r: Dictionary = (s[track] as Array)[n - 1]
	return r


## Enfeites da vitrine da premium: os visuais do Caramelo e a borda das cartas, na ordem dos níveis.
static func highlights(s: Dictionary) -> Array:
	var out: Array = []
	for r: Dictionary in s.get("premium", []):
		for id: String in r.get("cosmetics", []):
			if str(Rewards.Cosmetics.item(id).get("slot", "")) in ["pelo", "borda"]:
				out.append(id)
	return out


## Soma de um campo numérico ("wild", "hints", "coins") numa trilha.
static func total(s: Dictionary, track: String, key: String) -> int:
	var n := 0
	for r: Dictionary in s.get(track, []):
		n += int(r.get(key, 0))
	return n


## XP de um resultado de fase (só vitória nova; rejogar não rende).
static func xp_for(result: Dictionary) -> int:
	if not bool(result.get("win", false)):
		return 0
	if str(result.get("kind", "")) == "desafio":
		return XP_DAILY_WIN
	return XP_NEW_STAGE if bool(result.get("first_win", false)) else 0
