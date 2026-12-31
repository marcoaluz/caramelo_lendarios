extends RefCounted
## Missões do dia (PROGRESSAO §25): três por data, da lista fechada abaixo, iguais para todos que
## têm os mesmos modos abertos. Funções puras: a data e o que aconteceu entram como parâmetro.
##
## Resultado de fase que move as missões (`result`): {"kind": "fase" | "infinito" | "desafio",
## "win", "stars", "used": [tipos], "defeated": n, "chains": n, "hint": bool}.

const Calendar = preload("res://scripts/daily/calendar.gd")

const PER_DAY := 3
const XP := 20
const REWARD := {"coins": 10}

## id -> {text, goal, needs?}. `needs` = modo que precisa estar aberto.
const LIST := {
	"vencer": {"text": "Vença 3 fases", "goal": 3},
	"tres_estrelas": {"text": "Vença 2 fases com 3 estrelas", "goal": 2},
	"derrotar": {"text": "Derrote 10 invasores", "goal": 10},
	"cadeia": {"text": "Faça 3 Cadeias", "goal": 3},
	"sem_dica": {"text": "Vença 2 fases sem usar dica", "goal": 2},
	"com_caramelo": {"text": "Vença 2 fases com o Caramelo em campo", "goal": 2},
	"com_saci": {"text": "Vença 1 fase com o Saci em campo", "goal": 1},
	"desafio": {"text": "Jogue o Desafio do Dia", "goal": 1, "needs": "desafio"},
	"infinito": {"text": "Vença 2 fases do Modo Infinito", "goal": 2, "needs": "infinito"},
}


## Os ids do dia, sempre na ordem de LIST. `open_modes` = subconjunto de ["desafio", "infinito"].
static func ids_for(date: String, open_modes: Array) -> Array:
	if not Calendar.is_valid(date):
		return []
	var pool: Array = LIST.keys().filter(func(id): return not LIST[id].has("needs") or open_modes.has(LIST[id]["needs"]))
	var n := Calendar.to_days(date)
	var picked: Array = []
	while picked.size() < mini(PER_DAY, LIST.size()) and not pool.is_empty():
		n = (n * 1103515245 + 12345) & 0x7fffffff  # gerador próprio: igual em todo aparelho
		picked.append(pool.pop_at((n >> 8) % pool.size()))
	return LIST.keys().filter(func(id): return picked.has(id))


## Dia novo: {"date", "ids", "done": {id: n}, "claimed": [ids]}.
static func fresh(date: String, open_modes: Array) -> Dictionary:
	return {"date": date, "ids": ids_for(date, open_modes), "done": {}, "claimed": []}


static func goal(id: String) -> int:
	return int(LIST[id]["goal"]) if LIST.has(id) else 0


static func progress(state: Dictionary, id: String) -> int:
	return clampi(int((state.get("done", {}) as Dictionary).get(id, 0)), 0, goal(id))


static func is_done(state: Dictionary, id: String) -> bool:
	return LIST.has(id) and progress(state, id) >= goal(id)


static func is_claimed(state: Dictionary, id: String) -> bool:
	return (state.get("claimed", []) as Array).has(id)


## Prontas e ainda não recebidas.
static func ready(state: Dictionary) -> Array:
	return (state.get("ids", []) as Array).filter(func(id): return is_done(state, id) and not is_claimed(state, id))


## Quanto `result` soma na missão `id`.
static func gain(id: String, result: Dictionary) -> int:
	var win := bool(result.get("win", false))
	var used: Array = result.get("used", [])
	match id:
		"vencer":
			return int(win)
		"tres_estrelas":
			return int(win and int(result.get("stars", 0)) >= 3)
		"derrotar":
			return int(result.get("defeated", 0))
		"cadeia":
			return int(result.get("chains", 0))
		"sem_dica":
			return int(win and not bool(result.get("hint", false)))
		"com_caramelo":
			return int(win and used.has("caramelo"))
		"com_saci":
			return int(win and used.has("saci"))
		"desafio":
			return int(str(result.get("kind", "")) == "desafio")
		"infinito":
			return int(win and str(result.get("kind", "")) == "infinito")
	return 0


## Estado depois de `result` (não altera a entrada). Só conta nas missões do dia.
static func after(state: Dictionary, result: Dictionary) -> Dictionary:
	var out := state.duplicate(true)
	var done: Dictionary = out["done"]
	for id: String in out["ids"]:
		var g := gain(id, result)
		if g > 0:
			done[id] = mini(goal(id), int(done.get(id, 0)) + g)
	return out
