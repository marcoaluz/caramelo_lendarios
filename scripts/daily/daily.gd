extends RefCounted
## Desafio do Dia (P18, docs/DESAFIO.md). Funções puras e determinísticas: sem `Time`,
## sem randi. A data entra sempre como texto "AAAA-MM-DD"; só scripts/main.gd lê o relógio.

const Rules = preload("res://scripts/rules.gd")
const Calendar = preload("res://scripts/daily/calendar.gd")
const Econ = preload("res://scripts/progress/economy.gd")

# DESAFIO 1
const POWER := 1
const COINS_PER_STAR := Econ.COINS_PER_STAR
const DAILY_FRAGMENTS_PER_STAR := 1  # PROGRESSAO §22.5
const SITE := "caramelo.app"

# DESAFIO 3.1: um code point cada, sem U+FE0F e sem ZWJ.
const GUARDIAN_EMOJI := {
	"caramelo": "\U01F415", "saci": "\U01F300", "iara": "\U01F9DC", "curupira": "\U01F463",
	"batatao": "\U01F525", "boitata": "\U01F409", "cobra": "\U01F40D", "boto": "\U01F42C",
	"galafuz": "✨", "mula": "\U01F434", "lobisomem": "\U01F43A", "mae_de_ouro": "\U01F4B0",
}

# DESAFIO 3.3: casas da grade.
const CELL_ALIVE := "\U01F7E5"
const CELL_ROCK := "⬛"
const CELL_RIVER := "\U01F7E6"
const CELL_GREEN := "\U01F7E9"
const STAR_FULL := "★"
const STAR_EMPTY := "☆"

const ERR_INVALID := "Data inválida."
const ERR_BEFORE := "O Desafio do Dia começa em 01/01/2027."
const ERR_MISSING := "Ainda não há desafio para %s. Atualize o jogo."


## "AAAA-MM-DD" -> "DD/MM/AAAA" (data já validada).
static func br_date(date_str: String) -> String:
	return "%s/%s/%s" % [date_str.substr(8, 2), date_str.substr(5, 2), date_str.substr(0, 4)]


## DESAFIO 2: fase do dia, ou {"error"} (+ "detail" quando o carregador falha).
static func level_for(date_str: String) -> Dictionary:
	if not Calendar.is_valid(date_str):
		return {"error": ERR_INVALID}
	if date_str < Calendar.EPOCH:
		return {"error": ERR_BEFORE}
	var lv: Dictionary = LevelLoader.load_daily(date_str)
	if lv.has("error"):
		return {"error": ERR_MISSING % br_date(date_str), "detail": str(lv["error"])}
	return lv


## DESAFIO 3.2: resolve sempre em POWER; não lê o perfil e não altera as entradas.
static func make_result(level: Dictionary, placements: Array) -> Dictionary:
	var r: Dictionary = Rules.resolve(level, placements, POWER)
	var map: Array = level["map"]
	var alive: Array = []
	var enemies: Array = r["enemies"]
	for e in enemies:
		if bool(e["alive"]):
			alive.append(e["pos"])
	alive.sort_custom(_reading_order)
	var win := bool(r["win"])
	return {
		"map": map.duplicate(),
		"placements": placements.duplicate(true),
		"win": win,
		"stars": Rules.stars(win, POWER, placements.size(), int(level["par"])),
		"combo": int(r["combo"]),
		"alive": alive,
		"events": r["events"],
		"enemies": enemies,  # P27: sobras da derrota na telemetria; fora do texto de compartilhamento
	}


static func _reading_order(a: Vector2i, b: Vector2i) -> bool:
	return a.y < b.y or (a.y == b.y and a.x < b.x)


## DESAFIO 3.3: 9 linhas, sem "\n" no fim; "" se a data é inválida.
static func share_text(result: Dictionary, date_str: String) -> String:
	if not Calendar.is_valid(date_str):
		return ""
	var placements: Array = result["placements"]
	var k := placements.size()
	var stars := int(result["stars"])
	var lines: Array = []
	lines.append("Caramelo #%d  %s  %d %s" % [Calendar.challenge_number(date_str),
		STAR_FULL.repeat(stars) + STAR_EMPTY.repeat(3 - stars), k,
		"guardião" if k == 1 else "guardiões"])
	lines.append(_emoji_line(placements))
	lines.append_array(_grid_lines(result))
	lines.append("Combo x%d · jogue em %s" % [int(result["combo"]), SITE])
	return "\n".join(PackedStringArray(lines))


## Emojis na ordem de ação (Rules.order_index); empate pela ordem de leitura da casa.
static func _emoji_line(placements: Array) -> String:
	var sorted: Array = placements.duplicate()
	sorted.sort_custom(_action_order)
	var out := ""
	for p in sorted:
		out += str(GUARDIAN_EMOJI.get(str(p["type"]), ""))
	return out


static func _action_order(a: Dictionary, b: Dictionary) -> bool:
	var oa := Rules.order_index(str(a["type"]))
	var ob := Rules.order_index(str(b["type"]))
	if oa != ob:
		return oa < ob
	return _reading_order(a["cell"], b["cell"])


## Estado final: invasor vivo > pedra > rio > mata/trilha. Guardiões não aparecem.
static func _grid_lines(result: Dictionary) -> Array:
	var map: Array = result["map"]
	var alive_list: Array = result["alive"]
	var alive := {}
	for c in alive_list:
		alive[c] = true
	var out: Array = []
	for y in map.size():
		var row: String = map[y]
		var line := ""
		for x in row.length():
			line += _cell_emoji(row[x], alive.has(Vector2i(x, y)))
		out.append(line)
	return out


static func _cell_emoji(ch: String, has_alive: bool) -> String:
	if has_alive:
		return CELL_ALIVE
	if ch == Rules.PEDRA:
		return CELL_ROCK
	if ch == Rules.RIO:
		return CELL_RIVER
	return CELL_GREEN


## DESAFIO 4: sequência de dias seguidos vencendo.
static func update_streak(profile, date_str: String, won: bool) -> Dictionary:
	var last: String = profile.daily_last
	if not Calendar.is_valid(date_str) or (last != "" and date_str <= last):
		return _streak_result(profile, false)
	if won:
		var follows := last != "" and Calendar.add_days(last, 1) == date_str
		profile.streak = int(profile.streak) + 1 if follows else 1
	else:
		profile.streak = 0
	profile.best_streak = maxi(int(profile.best_streak), int(profile.streak))
	profile.daily_last = date_str
	return _streak_result(profile, true)


static func _streak_result(profile, counted: bool) -> Dictionary:
	return {"counted": counted, "streak": int(profile.streak), "best": int(profile.best_streak)}


## DESAFIO 4: o que a tela mostra (pulo zera na exibição).
static func current_streak(profile, today: String) -> int:
	var last: String = profile.daily_last
	if last == "" or not Calendar.is_valid(today):
		return 0
	if last == today or last == Calendar.add_days(today, -1):
		return int(profile.streak)
	return 0


## DESAFIO 5: uma tentativa por data; moedas e fragmentos por estrela, uma vez.
static func record_attempt(profile, date_str: String, result: Dictionary) -> Dictionary:
	var days: Dictionary = profile.daily
	if not Calendar.is_valid(date_str) or days.has(date_str):
		return {"recorded": false, "coins": 0, "counted": false,
			"streak": int(profile.streak), "best": int(profile.best_streak),
			"fragments": {}, "unlocked": []}
	var win := bool(result["win"])
	var stars := int(result["stars"])
	days[date_str] = {"won": win, "stars": stars, "combo": int(result["combo"]),
		"text": share_text(result, date_str)}
	var coins := COINS_PER_STAR * stars
	profile.coins = int(profile.coins) + coins
	var fragments := _fragments_of(result) if win else {}
	Econ.add_fragments(profile.guardians, fragments)
	var unlocked := Econ.apply_unlocks(profile.guardians, -1)
	var s := update_streak(profile, date_str, win)
	return {"recorded": true, "coins": coins, "counted": s["counted"],
		"streak": s["streak"], "best": s["best"], "fragments": fragments, "unlocked": unlocked}


## PROGRESSAO §22.5: cada tipo distinto posicionado ganha 1 por estrela da tentativa.
static func _fragments_of(result: Dictionary) -> Dictionary:
	var placements: Array = result["placements"]
	var used := placements.map(func(p): return p["type"])
	return Econ.fragments_for(used, DAILY_FRAGMENTS_PER_STAR * int(result["stars"]))
