extends RefCounted
## Base dos testes de regras. Ver .claude/skills/testes-godot/SKILL.md.

const Rules = preload("res://scripts/rules.gd")

const CIMA := 0
const DIREITA := 1
const BAIXO := 2
const ESQUERDA := 3

## Letras de invasor aceitas no mapa (ficam sobre Mata).
const LETRAS := {
	"L": "lenhador", "G": "grileiro", "T": "turista", "R": "trator",
	"D": "garimpeiro", "V": "drone", "I": "influencer",
}

var erros: Array = []
var checks := 0


## Monta uma fase a partir de 6 linhas ASCII.
func fase(linhas: Array, mao: Array, extras: Dictionary = {}) -> Dictionary:
	var mapa := []
	var inimigos := []
	for y in linhas.size():
		var linha: String = linhas[y]
		var limpa := ""
		for x in linha.length():
			var ch := linha[x]
			if LETRAS.has(ch):
				inimigos.append({"type": LETRAS[ch], "x": x, "y": y})
				limpa += "."
			elif ch in [".", "~", "#", "="]:
				limpa += ch
			else:
				limpa += "."
		mapa.append(limpa)
	var extra_inimigos: Array = extras.get("enemies", [])
	inimigos.append_array(extra_inimigos)
	return {
		"name": "teste",
		"map": mapa,
		"enemies": inimigos,
		"hand": mao,
		"par": extras.get("par", mao.size()),
		"period": extras.get("period", "dia"),
	}


func g(tipo: String, x: int, y: int, dir: int = CIMA) -> Dictionary:
	return {"type": tipo, "cell": Vector2i(x, y), "dir": dir}


func resolver(lv: Dictionary, posicoes: Array, poder: int = 1) -> Dictionary:
	return Rules.resolve(lv, posicoes, poder)


## Vida do invasor vivo que terminou em (x, y); -1 se não houver.
func vida(r: Dictionary, x: int, y: int) -> int:
	for e in r["enemies"]:
		if e["alive"] and e["pos"] == Vector2i(x, y):
			return e["hp"]
	return -1


func kinds(r: Dictionary) -> Array:
	var out := []
	for ev in r["events"]:
		out.append(ev["kind"])
	return out


func ok(cond: bool, msg: String) -> void:
	checks += 1
	if not cond:
		erros.append(msg)


func eq(a, b, msg: String) -> void:
	checks += 1
	if typeof(a) != typeof(b) or a != b:
		erros.append("%s (esperado %s, veio %s)" % [msg, str(b), str(a)])


func tem_evento(r: Dictionary, kind: String, n: int = 1) -> void:
	var c := kinds(r).count(kind)
	checks += 1
	if c < n:
		erros.append("esperava ao menos %d evento(s) '%s', veio %d" % [n, kind, c])


func sem_evento(r: Dictionary, kind: String) -> void:
	checks += 1
	if kinds(r).has(kind):
		erros.append("não esperava evento '%s'" % kind)
