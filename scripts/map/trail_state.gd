extends RefCounted
## Estado da trilha (CARTOES 9.3): hoje só o alvo do botão Continuar. O P52 acrescenta as
## funções da trilha neste mesmo arquivo. Puro: lê as fases e o perfil, não muda nada.


## A fase que o Continuar abre. `mode` não muda o alvo (Teste e Debug usam o mesmo progresso
## salvo); `launch` tira O Interior. Devolve {index, id, book, number, kind, gate_book} com
## kind = "continue" | "gate" | "replay" | "none".
static func continue_target(levels: Array, profile: Profile, _mode: String, launch: bool) -> Dictionary:
	var chapters: int = LevelLoader.LAUNCH_CHAPTERS if launch else LevelLoader.GAME_CHAPTERS.size()
	var picks: Array = []  # índices em `levels` das candidatas (book 1 .. chapters-1)
	for i in levels.size():
		var book := int(levels[i]["book"])
		if book >= 1 and book < chapters:
			picks.append(i)
	for i: int in picks:  # 2. a primeira aberta ainda sem estrela
		var id := str(levels[i]["id"])
		if profile.liberadas.has(id) and int(profile.stars.get(id, 0)) == 0:
			return _target(levels, i, "continue", -1)
	for b in range(2, chapters):  # 3. só a chave de estrelas segura o capítulo b (PROGRESSAO 17.2)
		var gate := _gate_target(levels, picks, profile, b)
		if gate >= 0:
			return _target(levels, gate, "gate", b)
	for k in range(picks.size() - 1, -1, -1):  # 4. tudo vencido: rejogar a última
		var i: int = picks[k]
		if int(profile.stars.get(str(levels[i]["id"]), 0)) >= 1:
			return _target(levels, i, "replay", -1)
	return {"index": -1, "id": "", "book": -1, "number": 0, "kind": "none", "gate_book": -1}


## Índice da 1ª fase do capítulo b-1 com menos de 3 estrelas, se o capítulo b está fechado só
## pela chave de estrelas; -1 se não é o caso.
static func _gate_target(levels: Array, picks: Array, profile: Profile, b: int) -> int:
	var first := -1
	var last_prev := -1
	for i: int in picks:
		var book := int(levels[i]["book"])
		if book == b and first < 0:
			first = i
		if book == b - 1:
			last_prev = i
	if first < 0 or last_prev < 0:
		return -1
	if profile.liberadas.has(str(levels[first]["id"])):
		return -1
	if int(profile.stars.get(str(levels[last_prev]["id"]), 0)) < 1:
		return -1
	for i: int in picks:
		if int(levels[i]["book"]) == b - 1 and int(profile.stars.get(str(levels[i]["id"]), 0)) < 3:
			return i
	return -1


static func _target(levels: Array, i: int, kind: String, gate_book: int) -> Dictionary:
	var lv: Dictionary = levels[i]
	return {"index": i, "id": str(lv["id"]), "book": int(lv["book"]), "number": int(lv["number"]),
		"kind": kind, "gate_book": gate_book}
