class_name Economy
extends RefCounted
## Economia do meta-jogo (docs/PROGRESSAO.md §1-5, §8, §10, §11.4, §13). Funções puras e
## determinísticas: sem randi, sem Time, sem estado global e sem depender de Rules.

const Calendar = preload("res://scripts/daily/calendar.gd")

const MAX_LEVEL := 30
const COST_PER_LEVEL := 25
const COINS_PER_STAR := 10
const COINS_PER_GOLD := 5
const FRAGMENTS_TO_UNLOCK := 10
const GUARDIAN_STARS_MIN := 1
const GUARDIAN_STARS_MAX := 5
## PROGRESSAO §22.1: custo para subir da estrela `índice + 1` para a seguinte.
const STAR_COSTS := [10, 30, 80, 200]
const TIER_IDS := ["bronze", "prata", "ouro", "platina", "ultimate"]
const TIER_NAMES := ["Bronze", "Prata", "Ouro", "Platina", "Ultimate"]
const FORMAT_VERSION := 6  # v2 [desafio] (P18), v3 [dicas] (P25), v4 [infinito] (P26), v5 P42 (§9.2, §19.10), v6 loja e passe (§9.2)
# PROGRESSAO §13: dicas
const HINTS_START := 3
const HINTS_MAX := 99
const HINT_PRICE := 60
const ADS_PER_DAY := 3
const MODE_PROGRESSION := "progressao"
const MODE_TEST := "teste"

## PROGRESSAO §5.4: ordem fixa (tela, arquivo e anúncio de desbloqueio).
const GUARDIAN_ORDER := [
	"caramelo", "saci", "iara", "curupira", "batatao", "boitata",
	"cobra", "boto", "galafuz", "mula", "lobisomem", "mae_de_ouro",
]

## Convidados (RULES 4.13 a 4.16): fora dos capítulos e do lançamento, com fases próprias. A Cuca é
## paga; os de temporada vêm no passe ou com 10 fragmentos das Fases dos Convidados.
const GUEST_GUARDIANS := ["cuca", "et_varginha", "caipora", "boi_bumba"]

## Todos os que o perfil guarda e o jogo completo mostra: a campanha e depois os convidados.
const ROSTER := [
	"caramelo", "saci", "iara", "curupira", "batatao", "boitata",
	"cobra", "boto", "galafuz", "mula", "lobisomem", "mae_de_ouro",
	"cuca", "et_varginha", "caipora", "boi_bumba",
]

## PROGRESSAO §18.2: não existem na versão de lançamento.
const LAUNCH_HIDDEN := ["mula", "lobisomem", "mae_de_ouro"]

## PROGRESSAO §15.1: só ficam do jogador por compra. Preço só de exibição, nunca cobrado.
const PAID_GUARDIANS := ["curupira", "cuca"]
const PRICE_LABELS := {"curupira": "R$ 4,90", "cuca": "R$ 14,90"}

## PROGRESSAO §5.2: índice em LevelLoader.GAME_CHAPTERS -> desbloqueios.
const CHAPTER_UNLOCKS := [
	["saci", "iara"],
	["saci", "batatao", "boitata"],  # PROGRESSAO §21.5: o Treino é opcional
	["iara", "cobra", "boto", "galafuz"],
	["mula", "lobisomem", "mae_de_ouro"],
]

const TAG_NO_THREE_STARS := "SEM 3 ESTRELAS NO PODER 1"
const TAG_POWER_ABOVE := "PODER ACIMA DE QUEM NAO GASTA (recomendado %d, sem gastar %d)"


## Guardiões deste build, na ordem fixa (PROGRESSAO §18.2).
static func visible_guardians() -> Array:
	if not LevelLoader.is_launch():
		return ROSTER
	return GUARDIAN_ORDER.filter(func(gid): return not LAUNCH_HIDDEN.has(gid))


## PROGRESSAO §17.3: estrelas somadas nas fases `ids` (cada uma de 0 a 3).
static func chapter_stars(stars: Dictionary, ids: Array) -> int:
	var total := 0
	for id in ids:
		total += clampi(int(stars.get(id, 0)), 0, 3)
	return total


## PROGRESSAO §17.2: última fase do capítulo anterior vencida e soma de estrelas suficiente.
static func chapter_key_ok(stars: Dictionary, prev_ids: Array, min_stars: int) -> bool:
	if prev_ids.is_empty() or int(stars.get(prev_ids.back(), 0)) < 1:
		return false
	return chapter_stars(stars, prev_ids) >= clampi(min_stars, 0, 3 * prev_ids.size())


static func is_paid(gid: String) -> bool:
	return gid in PAID_GUARDIANS


## PROGRESSAO §2 (satura fora de 1-30).
static func power_for_level(level: int) -> int:
	if level >= 20:
		return 3
	if level >= 10:
		return 2
	return 1


## PROGRESSAO §3: moedas de n para n+1; -1 se não dá para evoluir.
static func level_cost(n: int) -> int:
	if n < 1 or n >= MAX_LEVEL:
		return -1
	return COST_PER_LEVEL * n


## Soma de level_cost(n) para a <= n < b; -1 se algum termo é -1.
static func total_cost(a: int, b: int) -> int:
	var total := 0
	for n in range(a, b):
		var c := level_cost(n)
		if c < 0:
			return -1
		total += c
	return total


## PROGRESSAO §22.1: categoria da carta (satura fora de 1-5).
static func card_tier(stars: int) -> String:
	return TIER_IDS[clampi(stars, GUARDIAN_STARS_MIN, GUARDIAN_STARS_MAX) - 1]


static func tier_name(stars: int) -> String:
	return TIER_NAMES[clampi(stars, GUARDIAN_STARS_MIN, GUARDIAN_STARS_MAX) - 1]


## PROGRESSAO §22.1: fragmentos para a próxima estrela; -1 se não dá para subir.
static func star_cost(stars: int) -> int:
	if stars < GUARDIAN_STARS_MIN or stars >= GUARDIAN_STARS_MAX:
		return -1
	return STAR_COSTS[stars - 1]


## PROGRESSAO §22.5: `amount` para cada guardião distinto de `used`, em ordem alfabética.
static func fragments_for(used: Array, amount: int) -> Dictionary:
	var out := {}
	if amount <= 0:
		return out
	var kinds: Array = []
	for t in used:
		var gid := str(t)
		if GUARDIAN_ORDER.has(gid) and not kinds.has(gid):
			kinds.append(gid)
	kinds.sort()
	for k in kinds:
		out[k] = amount
	return out


## PROGRESSAO §4: só o que é novo paga. Não altera a entrada.
static func rewards_for(level_result: Dictionary) -> Dictionary:
	var stars := int(level_result.get("stars", 0))
	var best_stars := int(level_result.get("best_stars", 0))
	var gold := int(level_result.get("gold", 0))
	var best_gold := int(level_result.get("best_gold", 0))
	var paid: bool = str(level_result.get("mode", "")) == MODE_PROGRESSION and bool(level_result.get("win", false))
	if not paid:
		return {"coins": 0, "fragments": {}, "best_stars": best_stars, "best_gold": best_gold}
	var new_stars := maxi(0, stars - best_stars)
	var new_gold := maxi(0, gold - best_gold)
	var fragments := {}
	if new_stars > 0:
		var used: Array = level_result.get("used", [])
		var kinds: Array = []
		for t in used:
			if not kinds.has(str(t)):
				kinds.append(str(t))
		kinds.sort()
		for k in kinds:
			fragments[k] = new_stars
	return {
		"coins": COINS_PER_STAR * new_stars + COINS_PER_GOLD * new_gold,
		"fragments": fragments,
		"best_stars": maxi(stars, best_stars),
		"best_gold": maxi(gold, best_gold),
	}


## PROGRESSAO §13.1: soma que satura em 0-99.
static func add_hints(current: int, amount: int) -> int:
	return clampi(current + amount, 0, HINTS_MAX)


## PROGRESSAO §13.3: "" se dá para comprar; senão o motivo (o teto vem antes das moedas).
static func buy_hint_error(coins: int, hints: int) -> String:
	if hints >= HINTS_MAX:
		return "Limite de %d dicas." % HINTS_MAX
	if coins < HINT_PRICE:
		return "Faltam %d moedas." % (HINT_PRICE - coins)
	return ""


## PROGRESSAO §13.2: 1 na primeira vitória da última fase de um capítulo, na Progressão.
static func chapter_hint(level_result: Dictionary, chapter_done: int) -> int:
	var won: bool = str(level_result.get("mode", "")) == MODE_PROGRESSION \
			and bool(level_result.get("win", false)) and int(level_result.get("stars", 0)) >= 1
	return 1 if won and chapter_done >= 0 and int(level_result.get("best_stars", 0)) == 0 else 0


## PROGRESSAO §13.4: data por parâmetro; data anterior à gravada não zera o limite.
static func can_watch_ad(profile: Profile, date_str: String) -> bool:
	if not Calendar.is_valid(date_str) or profile.hints >= HINTS_MAX:
		return false
	if date_str > profile.ad_date:
		return true
	return date_str == profile.ad_date and profile.ad_count < ADS_PER_DAY


## PROGRESSAO §5.2 (cópia).
static func unlocks_after(chapter: int) -> Array:
	if chapter < 0 or chapter >= CHAPTER_UNLOCKS.size():
		return []
	var list: Array = CHAPTER_UNLOCKS[chapter]
	return list.duplicate()


## PROGRESSAO §8: Poder para Rules.stars, só com os tipos posicionados.
static func power_in_use(power: Variant, placements: Array) -> Variant:
	if not power is Dictionary:
		return power
	var all: Dictionary = power
	var out := {}
	for p in placements:
		var t := str(p["type"])
		if all.has(t):
			out[t] = all[t]
	return out


## Quantos eventos têm kind == "gold" (RULES 4.11.6).
static func gold_count(events: Array) -> int:
	var n := 0
	for ev in events:
		if str(ev.get("kind", "")) == "gold":
			n += 1
	return n


## Guardiões no estado inicial: só o Caramelo desbloqueado, Nv1, 0 fragmentos, 1 estrela.
static func fresh_guardians() -> Dictionary:
	var out := {}
	for gid in ROSTER:
		out[gid] = {"unlocked": gid == "caramelo", "level": 1, "fragments": 0, "stars": 1}
	return out


## Poder de cada tipo distinto da mão: desbloqueado -> nível; bloqueado -> 1 (PROGRESSAO §8).
static func hand_power(guardians: Dictionary, hand: Array) -> Dictionary:
	var out := {}
	for t in hand:
		var gid := str(t)
		var gd: Dictionary = guardians.get(gid, {})
		if bool(gd.get("unlocked", false)):
			out[gid] = power_for_level(int(gd.get("level", 1)))
		else:
			out[gid] = 1
	return out


## PROGRESSAO §5.3-5.4: aplica desbloqueios (fragmentos, depois capítulo) em `guardians`
## e devolve os novos na ordem do anúncio. chapter_done < 0 = sem capítulo.
static func apply_unlocks(guardians: Dictionary, chapter_done: int) -> Array:
	var out: Array = []
	var visible := visible_guardians()  # §18.2: escondido nunca desbloqueia
	for gid in visible:
		var gd: Dictionary = guardians.get(gid, {})
		if is_paid(gid):  # PROGRESSAO §15.2: fragmentos nunca desbloqueiam o pago
			continue
		if not gd.is_empty() and not bool(gd["unlocked"]) and int(gd["fragments"]) >= FRAGMENTS_TO_UNLOCK:
			gd["unlocked"] = true
			out.append(gid)
	var by_chapter: Array = unlocks_after(chapter_done)
	for gid in visible:
		if not by_chapter.has(gid):
			continue
		var gd: Dictionary = guardians.get(gid, {})
		if not gd.is_empty() and not bool(gd["unlocked"]):
			gd["unlocked"] = true
			out.append(gid)
	return out


## Soma fragmentos de uma recompensa em `guardians` (ids desconhecidos são ignorados).
static func add_fragments(guardians: Dictionary, fragments: Dictionary) -> void:
	for gid in fragments:
		if guardians.has(gid):
			var gd: Dictionary = guardians[gid]
			gd["fragments"] = int(gd["fragments"]) + int(fragments[gid])


## PROGRESSAO §10: jogador sem gastar. Uma linha por entrada, estado antes de jogar.
static func simulate_free_player(entries: Array) -> Array:
	var guardians := fresh_guardians()
	var coins := 0
	var rows: Array = []
	for e in entries:
		var entry: Dictionary = e
		var hand: Array = entry.get("hand", [])
		var example: Array = entry.get("example", [])
		rows.append(_row(entry, guardians, coins, hand))
		var stars := _example_stars(example, int(entry.get("par", 0)))
		rows[-1]["stars"] = stars
		rows[-1]["three_stars"] = stars == 3
		if not example.is_empty():
			var used: Array = []
			for p in example:
				used.append(str(p["type"]))
			var r := rewards_for({
				"id": str(entry.get("id", "")), "mode": MODE_PROGRESSION, "win": true,
				"stars": stars, "best_stars": 0, "used": used,
				"gold": int(entry.get("gold", 0)), "best_gold": 0,
			})
			coins += int(r["coins"])
			var frags: Dictionary = r["fragments"]
			add_fragments(guardians, frags)
			var chapter := int(entry.get("book", -1)) if bool(entry.get("last_of_book", false)) else -1
			apply_unlocks(guardians, chapter)
		coins = _spend_on_caramelo(guardians, coins)
	return rows


## Estrelas de uma vitória em Poder 1 (RULES 7); exemplo vazio = sem vitória.
static func _example_stars(example: Array, par: int) -> int:
	if example.is_empty():
		return 0
	return 3 if example.size() <= par else 2


static func _row(entry: Dictionary, guardians: Dictionary, coins: int, hand: Array) -> Dictionary:
	var power := hand_power(guardians, hand)
	var min_power := 1
	if not power.is_empty():
		min_power = 3
		for gid in power:
			min_power = mini(min_power, int(power[gid]))
	var levels := {}
	var unlocked: Array = []
	for gid in GUARDIAN_ORDER:
		var gd: Dictionary = guardians[gid]
		levels[gid] = int(gd["level"])
		if bool(gd["unlocked"]):
			unlocked.append(gid)
	return {
		"id": str(entry.get("id", "")), "coins": coins, "levels": levels, "power": power,
		"min_power": min_power, "unlocked": unlocked, "stars": 0, "three_stars": false,
	}


## PROGRESSAO §10.4: gasta tudo evoluindo só o Caramelo. Devolve as moedas restantes.
static func _spend_on_caramelo(guardians: Dictionary, coins: int) -> int:
	var c: Dictionary = guardians["caramelo"]
	while int(c["level"]) < MAX_LEVEL and coins >= level_cost(int(c["level"])):
		coins -= level_cost(int(c["level"]))
		c["level"] = int(c["level"]) + 1
	return coins


## PROGRESSAO §11.6 (só informa): ids, na ordem de rows, com boost[id] > min_power
## (id ausente em boost vale 1).
static func boost_above_free(rows: Array, boost: Dictionary) -> Array:
	var out: Array = []
	for r in rows:
		var row: Dictionary = r
		var id := str(row.get("id", ""))
		if int(boost.get(id, 1)) > int(row.get("min_power", 1)):
			out.append(id)
	return out


## PROGRESSAO §11.4 / RULES 10.6: reprovas do jogador sem gastar, na ordem de rows.
static func free_player_failures(rows: Array, recommended: Dictionary) -> Array:
	var out: Array = []
	for r in rows:
		var row: Dictionary = r
		var id := str(row.get("id", ""))
		if not bool(row.get("three_stars", false)):
			out.append({"id": id, "tag": TAG_NO_THREE_STARS})
		var rec := int(recommended.get(id, 1))
		var min_power := int(row.get("min_power", 1))
		if rec > min_power:
			out.append({"id": id, "tag": TAG_POWER_ABOVE % [rec, min_power]})
	return out
