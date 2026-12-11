extends RefCounted
## Faixa de ícones do objetivo no topo da tela Jogo (CARTOES §7.1). Puro: só monta a lista
## de itens; quem desenha é a tela Jogo.

const MODE_CAMPAIGN := "campaign"
const MODE_INFINITE := "infinite"
const MODE_DAILY := "daily"


## Itens da faixa, na ordem: period, record (fora do Desafio), goal, guardians, power,
## tries (só no Desafio) e more.
static func parts(period: String, par: int, mode: String, record: int) -> Array:
	var out: Array = [{"kind": "period", "text": period}]
	if mode != MODE_DAILY:
		out.append({"kind": "record", "stars": clampi(record, 0, 3)})
	out.append({"kind": "goal", "text": "3★:"})
	out.append({"kind": "guardians", "count": par, "text": "×%d" % par})
	out.append({"kind": "power", "text": "Poder 1"})
	if mode == MODE_DAILY:
		out.append({"kind": "tries", "text": "1 tentativa"})
	out.append({"kind": "more", "text": "?"})
	return out


## CARTOES §7.1: um `·` entre vizinhos, exceto entre goal e guardians e antes de more.
static func dot_before(kind: String) -> bool:
	return kind != "guardians" and kind != "more"
