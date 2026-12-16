extends RefCounted
## Linha do tempo da cerimônia de categoria da carta (CARTOES §8.4). Pura e determinística:
## a tela Guardiões soma o tempo e pergunta aqui o que desenhar em cada instante.

const Econ = preload("res://scripts/progress/economy.gd")

const FLIP_OUT := 0.35  # a carta fecha (escala x 1 -> 0), ainda na categoria antiga
const FLIP_IN := 0.35  # abre (0 -> 1) já na nova: a moldura troca na virada
const FLASH_AT := 0.70  # clarão começa
const FLASH_RISE := 0.10
const FLASH_FALL := 0.40
const FLASH_ALPHA := 0.85
const BURST_AT := 0.70  # partículas: um estouro
const BURST_LIFE := 1.0
const BURST_AMOUNT := 24
const HOLD_END := 2.30  # fim da pose parada = total
const CEREMONY_MAX := 2.5


## Só há cerimônia quando a categoria muda (8.4).
static func should_play(before_stars: int, after_stars: int) -> bool:
	return Econ.card_tier(before_stars) != Econ.card_tier(after_stars)


static func total() -> float:
	return HOLD_END


## Escala horizontal da carta: fecha e abre de novo (a carta vira).
static func flip_scale(t: float) -> float:
	if t < 0.0:
		return 1.0
	if t < FLIP_OUT:
		return cos(t / FLIP_OUT * PI * 0.5)
	if t < FLIP_OUT + FLIP_IN:
		return sin((t - FLIP_OUT) / FLIP_IN * PI * 0.5)
	return 1.0


## A partir daqui a carta mostra a categoria nova.
static func swapped(t: float) -> bool:
	return t >= FLIP_OUT


static func flash_alpha(t: float) -> float:
	if t < FLASH_AT or t >= FLASH_AT + FLASH_RISE + FLASH_FALL:
		return 0.0
	var k := t - FLASH_AT
	if k < FLASH_RISE:
		return FLASH_ALPHA * k / FLASH_RISE
	return FLASH_ALPHA * (1.0 - (k - FLASH_RISE) / FLASH_FALL)


static func burst_on(t: float) -> bool:
	return t >= BURST_AT and t < BURST_AT + BURST_LIFE
