extends RefCounted
## Guia da primeira partida (P67, CARTOES §12). Puro: decide quando e o que pulsa; quem desenha
## é a tela Jogo. Nenhuma regra, nenhum tempo, nenhum campo no perfil.

const Rules = preload("res://scripts/rules.gd")

const LEVEL_ID := "c1-01"
const GID := "caramelo"
const PERIOD := 1.4     # segundos de um pulso
const LOW := 0.2
const HIGH := 0.7       # ficha, Caramelo no tabuleiro, RESOLVER
const CELL_HIGH := 0.45 # casas: mais fraco, porque são muitas


## Soma das estrelas das fases da campanha (o Treino não entra).
static func campaign_stars(stars: Dictionary, campaign_ids: Array) -> int:
	var total := 0
	for id in campaign_ids:
		total += int(stars.get(id, 0))
	return total


## §12.2. `context`: campaign, treino, sandbox, infinite, daily ou daily_saved.
static func active(level_id: String, context: String, testing: bool, stars: Dictionary,
		campaign_ids: Array) -> bool:
	return level_id == LEVEL_ID and context == "campaign" and not testing \
		and campaign_stars(stars, campaign_ids) == 0


## §12.3: "" (desligado), "board" (posicionado), "cells" (tocou a ficha) ou "hand".
static func step(on: bool, placed: bool, touched: bool) -> String:
	if not on:
		return ""
	if placed:
		return "board"
	return "cells" if touched else "hand"


## Todas as casas onde o Caramelo pode ficar, em ordem de leitura. Nunca aponta a solução.
static func cells(level: Dictionary, placements: Array) -> Array:
	var idx := -1
	for i in placements.size():
		if str((placements[i] as Dictionary)["type"]) == GID:
			idx = i
	var out: Array = []
	for y in Rules.SIZE:
		for x in Rules.SIZE:
			var c := Vector2i(x, y)
			if Rules.placement_error(level, placements, GID, c, idx) == "":
				out.append(c)
	return out


## Alfa do contorno `t` segundos depois da troca de passo: começa em LOW, pico em PERIOD/2.
static func alpha(t: float, high: float) -> float:
	return LOW + (high - LOW) * (0.5 - 0.5 * cos(TAU * t / PERIOD))
