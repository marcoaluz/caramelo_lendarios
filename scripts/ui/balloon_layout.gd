extends RefCounted
## CARTOES §7.7 (P68): onde os balões do objetivo e do guardião abrem. Puro: só contas.
## Nunca em cima das casas do tabuleiro, da mão, da placa da mensagem nem das ações.

const GAP := 6.0     # folga entre o balão e o que ele não pode cobrir
const PAD_Y := 10.0  # margem interna de cima e de baixo dos dois balões


## Primeira linha que couber (empate cabe): 1 embaixo inteiro, 2 em cima inteiro, 3 embaixo
## compacto, 4 em cima compacto. `cells` = as 36 casas; `msg_top` = topo da placa da mensagem;
## `top_min` = o mais alto que um balão pode chegar. Devolve {side, compact, y} (y = topo global).
static func place(full_h: float, compact_h: float, cells: Rect2, msg_top: float, top_min: float) -> Dictionary:
	var lower_space := (msg_top - GAP) - (cells.end.y + GAP)
	var upper_space := (cells.position.y - GAP) - top_min
	if full_h <= lower_space:
		return {"side": "lower", "compact": false, "y": msg_top - GAP - full_h}
	if full_h <= upper_space:
		return {"side": "upper", "compact": false, "y": cells.position.y - GAP - full_h}
	if compact_h <= lower_space:
		return {"side": "lower", "compact": true, "y": msg_top - GAP - compact_h}
	return {"side": "upper", "compact": true, "y": cells.position.y - GAP - compact_h}
