extends RefCounted
## Recompensa genérica (MONETIZACAO §2): {"coins", "hints", "wild", "fragments": {gid: n},
## "cosmetics": [id], "guardian": gid}, todos opcionais. Presente do dia, missões, passe e loja falam esta língua.
## Funções puras; quem aplica no perfil é `Profile.grant`.

const Guardians = preload("res://scripts/data/guardians.gd")
const Cosmetics = preload("res://scripts/live/cosmetics.gd")

const KEYS := ["coins", "hints", "wild", "fragments", "cosmetics", "guardian"]
## Guardião que o jogador já tem vira fragmentos dele (nada de recompensa vazia).
const OWNED_GUARDIAN_FRAGMENTS := 20


## "10 moedas + 1 dica" (na ordem de KEYS); "" se vazia.
static func text(reward: Dictionary) -> String:
	var parts: Array = []
	var coins := int(reward.get("coins", 0))
	if coins > 0:
		parts.append(plural(coins, "moeda", "moedas"))
	var hints := int(reward.get("hints", 0))
	if hints > 0:
		parts.append(plural(hints, "dica", "dicas"))
	var wild := int(reward.get("wild", 0))  # fragmento que serve para qualquer carta
	if wild > 0:
		parts.append(plural(wild, "curinga", "curingas"))
	var frags: Dictionary = reward.get("fragments", {})
	for gid in frags:
		parts.append("%s %s" % [plural(int(frags[gid]), "fragmento", "fragmentos"), of_guardian(str(gid))])
	for id in reward.get("cosmetics", []):
		parts.append(Cosmetics.name_of(str(id)))
	if reward.has("guardian"):
		parts.append("%s no time" % guardian_name(str(reward["guardian"])))
	return " + ".join(parts)


static func plural(n: int, one: String, many: String) -> String:
	return "%d %s" % [n, one if n == 1 else many]


## "do Saci", "da Iara".
static func of_guardian(gid: String) -> String:
	var row: Dictionary = Guardians.GUARDIANS.get(gid, {})
	return "d%s %s" % [str(row.get("article", "e")), guardian_name(gid)]


static func guardian_name(gid: String) -> String:
	var row: Dictionary = Guardians.GUARDIANS.get(gid, {})
	return str(row.get("name", gid))


## Ícone do kit que representa a recompensa (a mais rara primeiro).
static func icon_id(reward: Dictionary) -> String:
	if reward.has("guardian") or reward.has("fragments") or reward.has("wild"):
		return "icone_fragmento"
	if reward.has("cosmetics"):
		return "ui_estrela_cheia"
	return "icone_moeda" if reward.has("coins") else "icone_dica"


## "" se a recompensa é válida; senão o problema (validador dos arquivos de dados).
static func error_of(reward: Dictionary) -> String:
	if reward.is_empty():
		return "recompensa vazia"
	for key in reward:
		if not key in KEYS:
			return "campo desconhecido '%s'" % key
	for key in ["coins", "hints", "wild"]:
		if reward.has(key) and int(reward[key]) < 1:
			return "%s precisa ser positivo" % key
	for gid in reward.get("fragments", {}):
		if not Guardians.GUARDIANS.has(gid):
			return "guardião desconhecido '%s'" % gid
	for id in reward.get("cosmetics", []):
		if Cosmetics.item(str(id)).is_empty():
			return "enfeite desconhecido '%s'" % id
	if reward.has("guardian") and not Guardians.GUARDIANS.has(reward["guardian"]):
		return "guardião desconhecido '%s'" % reward["guardian"]
	return ""
