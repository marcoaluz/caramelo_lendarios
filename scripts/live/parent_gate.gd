extends RefCounted
## Porta dos responsáveis (MONETIZACAO §5): uma conta escrita por extenso antes de toda compra com
## dinheiro. Não verifica idade: só evita o toque sem querer de uma criança pequena.

const WORDS := ["zero", "um", "dois", "três", "quatro", "cinco", "seis", "sete", "oito", "nove"]


## Conta nova; `a` e `b` de 3 a 9 (a tela sorteia, os testes fixam).
static func question(a: int, b: int) -> String:
	return "Quanto é %s vezes %s?" % [WORDS[clampi(a, 3, 9)], WORDS[clampi(b, 3, 9)]]


static func is_right(a: int, b: int, answer: String) -> bool:
	return answer.is_valid_int() and int(answer) == clampi(a, 3, 9) * clampi(b, 3, 9)
