extends RefCounted
## Textos da derrota e do passo a passo (CARTOES §5.1–5.3). Funções puras: só leem o
## `result` que `Rules.resolve` já devolveu; nenhuma regra mora aqui.

const Guardians = preload("res://scripts/data/guardians.gd")
const Enemies = preload("res://scripts/data/enemies.gd")

const DAMAGE_KINDS := ["hit", "drown", "bump", "tonto", "burn"]
const MAX_DIAGNOSES := 3
const END_LINE := "Mude onde os guardiões ficam."

## Texto de cada kind com invasor; `%s` = nome do invasor (CARTOES §5.3).
const ENEMY_STEP := {
	"dirty": "%s sujou o rio.",
	"shield": "%s ganhou escudo.",
	"bump": "%s bateu: levou 1.",
	"tonto": "%s ficou tonto: levou 1.",
	"burn": "%s queimou: levou 1.",
	"shield_block": "%s: o escudo segurou 1.",
	"shield_lost": "%s perdeu o escudo.",
	"move": "%s andou.",
	"pull": "A Cobra puxou o %s.",
	"splash": "%s caiu no rio.",
	"firm": "%s nem se mexeu.",
	"charm": "O Boto encantou o %s.",
	"abduct": "O ET pegou o %s.",
	"drop": "O ET soltou o %s.",
	"defeat": "%s foi derrotado!",
	"frog": "O %s virou sapo.",
}

## Texto fixo dos kinds sem invasor (CARTOES §5.3).
const PLAIN_STEP := {
	"fire_trail": "A Mula deixou fogo.",
	"blaze": "O Boitatá incendiou a trilha.",
	"ricochet": "A bola do Batatão girou.",
	"gold": "A Mãe-de-Ouro achou ouro.",
}


## Invasores vivos no fim, em ordem de leitura da casa final: y, depois x (CARTOES §5.1).
static func survivors(result: Dictionary) -> Array:
	var out: Array = []
	for e in result["enemies"]:
		if bool(e.get("alive", true)):
			out.append(e)
	out.sort_custom(func(a, b):
		var pa: Vector2i = a["pos"]
		var pb: Vector2i = b["pos"]
		return pa.y < pb.y or (pa.y == pb.y and pa.x < pb.x))
	return out


## Soma do `dmg` dos eventos de dano no invasor `id` (o ponto do escudo não entra; §5.2).
static func damage_taken(events: Array, id: int) -> int:
	var total := 0
	for ev: Dictionary in events:
		if str(ev["kind"]) in DAMAGE_KINDS and int(ev.get("id", -1)) == id:
			total += int(ev.get("dmg", 0))
	return total


## Linha de diagnóstico de um sobrevivente (CARTOES §5.2).
static func diagnosis(events: Array, enemy: Dictionary) -> String:
	var id := int(enemy["id"])
	var name := enemy_name(str(enemy["type"]))
	var d := damage_taken(events, id)
	if d >= 1:
		return "%s: levou %d de %d." % [name, d, _start_hp(str(enemy["type"]))]
	for ev: Dictionary in events:
		if str(ev["kind"]) == "shield_block" and int(ev.get("id", -1)) == id:
			return "%s: o escudo segurou." % name
	return "%s: ninguém acertou." % name


## "Faltou derrubar: <Nome> (<vida> de vida)", com o 1º sobrevivente (CARTOES §5.1).
static func title(result: Dictionary) -> String:
	var left := survivors(result)
	if left.is_empty():
		return ""
	var first: Dictionary = left[0]
	return "Faltou derrubar: %s (%d de vida)" % [enemy_name(str(first["type"])), int(first["hp"])]


## Linhas do texto do painel de derrota, separadas por "\n" (CARTOES §5.1).
static func body(result: Dictionary) -> String:
	var left := survivors(result)
	var events: Array = result["events"]
	var total := 0
	for e: Dictionary in left:
		total += int(e["hp"])
	var lines: Array = ["Faltou %d de vida no total." % total]
	for i in mini(left.size(), MAX_DIAGNOSES):
		lines.append(diagnosis(events, left[i]))
	var extra := left.size() - MAX_DIAGNOSES
	if extra == 1:
		lines.append("E mais 1 invasor de pé.")
	elif extra >= 2:
		lines.append("E mais %d invasores de pé." % extra)
	lines.append("")
	lines.append(END_LINE)
	return "\n".join(lines)


## Texto de um evento no passo a passo. `names` = {id do invasor: nome exibido} (CARTOES §5.3).
static func step_text(ev: Dictionary, names: Dictionary = {}) -> String:
	var kind := str(ev.get("kind", ""))
	match kind:
		"pegadas":
			return _footprints_text((ev.get("cells", []) as Array).size())
		"mark":
			var who := _named(ev, names)
			if int(ev.get("id", -1)) < 0:
				return "Caipora: ninguém marcado."
			return "?" if who == "" else "A Caipora marcou o %s." % who
		"dance":
			var n := (ev.get("cells", []) as Array).size()
			return "Boi-bumbá: ninguém na roda." if n == 0 else "O Boi-bumbá chamou %d pra roda." % n
		"act":
			var of := _of_guardian(str(ev.get("guardian", "")))
			return "?" if of == "" else "Vez %s." % of
		"hit":
			var who := _named(ev, names)
			var src := _of_guardian(str(ev.get("source", "")))
			if who == "" or src == "":
				return "?"
			return "%s levou %d %s." % [who, int(ev.get("dmg", 0)), src]
		"drown":
			var who := _named(ev, names)
			return "?" if who == "" else "%s levou %d da Iara: afogou." % [who, int(ev.get("dmg", 0))]
	if PLAIN_STEP.has(kind):
		var plain: String = PLAIN_STEP[kind]
		return plain
	if ENEMY_STEP.has(kind):
		var who := _named(ev, names)
		var model: String = ENEMY_STEP[kind]
		return "?" if who == "" else model % who
	return "?"


## Nomes dos invasores por id, montado da fase (id = posição em `level["enemies"]`, §5.3).
static func enemy_names(level: Dictionary) -> Dictionary:
	var out := {}
	var i := 0
	for e: Dictionary in level["enemies"]:
		out[i] = enemy_name(str(e["type"]))
		i += 1
	return out


static func enemy_name(etype: String) -> String:
	if not Enemies.ENEMIES.has(etype):
		return "?"
	var row: Dictionary = Enemies.ENEMIES[etype]
	return row["name"]


static func _start_hp(etype: String) -> int:
	var row: Dictionary = Enemies.ENEMIES[etype]
	return int(row["hp"])


static func _footprints_text(n: int) -> String:
	if n == 0:
		return "Curupira: sem pegadas."
	if n == 1:
		return "Curupira marcou 1 pegada."
	return "Curupira marcou %d pegadas." % n


## "do Caramelo" / "da Iara"; "" se o guardião não existe.
static func _of_guardian(gid: String) -> String:
	if not Guardians.GUARDIANS.has(gid):
		return ""
	var row: Dictionary = Guardians.GUARDIANS[gid]
	return "d%s %s" % [row["article"], row["name"]]


static func _named(ev: Dictionary, names: Dictionary) -> String:
	var id := int(ev.get("id", -1))
	if not names.has(id):
		return ""
	var n: String = names[id]
	return n
