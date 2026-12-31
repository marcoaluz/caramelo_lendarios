extends RefCounted
## Presente do dia (PROGRESSAO §24): 7 presentes em roda. Pular dias pausa, nunca zera; um por
## data; voltar o relógio não paga de novo. Funções puras: a data entra como parâmetro.

const Calendar = preload("res://scripts/daily/calendar.gd")

const GIFTS := [
	{"coins": 10}, {"coins": 15}, {"hints": 1}, {"coins": 20},
	{"fragments": {"caramelo": 2}}, {"coins": 25}, {"coins": 30, "hints": 1},
]


## `state` = {"last": última data paga, "count": quantos já recebeu}.
static func can_claim(state: Dictionary, date: String) -> bool:
	return Calendar.is_valid(date) and date > str(state.get("last", ""))


## Posição (0 a 6) do próximo presente.
static func next_index(state: Dictionary) -> int:
	return maxi(0, int(state.get("count", 0))) % GIFTS.size()


static func gift(index: int) -> Dictionary:
	var g: Dictionary = GIFTS[posmod(index, GIFTS.size())]
	return g


## Estado depois de receber (não altera a entrada).
static func claimed(state: Dictionary, date: String) -> Dictionary:
	return {"last": date, "count": maxi(0, int(state.get("count", 0))) + 1}
