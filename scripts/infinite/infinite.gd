class_name Infinite
extends RefCounted
## Modo Infinito (P26): constantes, liberação e recompensa (docs/INFINITO.md §1, §6, §7).
## Puro e determinístico. O aparelho só lê o bloco pronto: nunca gera nem resolve.

const SEED := 1
const TOTAL := 300           # tamanho do bloco
const LAUNCH_TOTAL := 200    # INFINITO §9: o lançamento joga só as fases 1..200
const BAND_SIZE := 25
const COINS_PER_WIN := 5
const FRAGMENTS_PER_WIN := 1  # PROGRESSAO §22.5
const MAX_SOLS := 3
const MARGIN_CAP := 25
const MAX_TRIES := 4000
const SOLVE_CAP_S := 5
const ROOT := "res://data/infinite"

const LOCK_FIRST := "Vença A Mata na campanha para abrir o Modo Infinito."
const LOCK_NEXT := "Fase %d do Infinito: vença %s na campanha para seguir."


## INFINITO §9: quantas fases o jogador tem neste build.
static func total() -> int:
	return LAUNCH_TOTAL if LevelLoader.is_launch() else TOTAL


## INFINITO §6: índice em LevelLoader.GAME_CHAPTERS do capítulo que libera a fase n.
static func required_book(n: int) -> int:
	if n <= 100:
		return 1
	return 2 if n <= 200 else 3


## INFINITO §6: "" se a fase n é jogável. `last_ids[b]` = última fase do capítulo b.
static func lock_message(profile: Profile, n: int, last_ids: Array) -> String:
	if not profile.stars.has(last_ids[1]):
		return LOCK_FIRST
	var book := required_book(n)
	if not profile.stars.has(last_ids[book]):
		var chapter: Dictionary = LevelLoader.GAME_CHAPTERS[book]
		return LOCK_NEXT % [n, chapter["name"]]
	return ""


static func level_id(n: int) -> String:
	return "inf-%04d" % n


## INFINITO §7: aplica uma vitória no perfil. `used` = tipos posicionados (PROGRESSAO §22.5).
## Devolve {"coins", "first", "fragments", "unlocked"}.
static func record_win(profile: Profile, n: int, stars: int, used: Array = []) -> Dictionary:
	if n < 1 or n > total() or stars < 1 or n > profile.inf_best + 1:
		return _no_reward()
	var id := level_id(n)
	profile.inf_stars[id] = maxi(int(profile.inf_stars.get(id, 0)), mini(stars, 3))
	if n != profile.inf_best + 1:
		return _no_reward()
	profile.coins += COINS_PER_WIN
	profile.inf_best = n
	profile.inf_current = mini(n + 1, total())
	var fragments := Economy.fragments_for(used, FRAGMENTS_PER_WIN)
	Economy.add_fragments(profile.guardians, fragments)
	var unlocked: Array = Economy.apply_unlocks(profile.guardians, -1) if not fragments.is_empty() else []
	return {"coins": COINS_PER_WIN, "first": true, "fragments": fragments, "unlocked": unlocked}


static func _no_reward() -> Dictionary:
	return {"coins": 0, "first": false, "fragments": {}, "unlocked": []}
