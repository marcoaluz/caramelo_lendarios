extends RefCounted
## Estado da trilha (CARTOES 9.3 e PROGRESSAO §23): alvo do Continuar, estado de cada nó, portais,
## token e rolagem. Puro: lê as fases e o perfil, não muda nada (sem Time, sem aleatório, sem arquivo).

const Econ = preload("res://scripts/progress/economy.gd")

const FOCUS_RATIO := 0.62  # §23.6: o nó fica a 62% da altura da vista, contando do topo
const FAR_RATIO := 0.6     # §23.6: "Fase atual" aparece além de 60% da vista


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


# ------------------------------------------------------------------ P52 (PROGRESSAO §23)

## Capítulos visíveis na trilha: 1 .. n-1 (n = capítulos do build).
static func chapter_limit(launch: bool) -> int:
	return LevelLoader.LAUNCH_CHAPTERS if launch else LevelLoader.GAME_CHAPTERS.size()


## §23.2: ids dos nós da trilha, na ordem de `levels` (sem Treino, sem Sandbox, sem O Interior no lançamento).
static func trail_ids(levels: Array, launch: bool) -> Array:
	var n := chapter_limit(launch)
	var out: Array = []
	for lv: Dictionary in levels:
		var book := int(lv["book"])
		if book >= 1 and book < n:
			out.append(str(lv["id"]))
	return out


## §23.2: id -> {"state": vencida | atual | aberta | bloqueada, "stars": 0-3}.
static func node_states(levels: Array, profile: Profile, launch: bool, all_open: bool) -> Dictionary:
	var target := continue_target(levels, profile, "progressao", launch)
	var current := str(target["id"]) if str(target["kind"]) == "continue" else ""
	var out := {}
	for id: String in trail_ids(levels, launch):
		var stars := clampi(int(profile.stars.get(id, 0)), 0, 3)
		var state := "bloqueada"
		if stars >= 1:
			state = "vencida"
		elif id == current:
			state = "atual"
		elif all_open or profile.liberadas.has(id):
			state = "aberta"
		out[id] = {"state": state, "stars": stars}
	return out


## §23.4: onde o token do Caramelo fica ("" = sem token).
static func token_id(levels: Array, profile: Profile, launch: bool) -> String:
	var t := continue_target(levels, profile, "progressao", launch)
	match str(t["kind"]):
		"continue", "replay":
			return str(t["id"])
		"gate":
			var last := ""
			for id: String in chapter_ids(levels, int(t["gate_book"]) - 1):
				last = id
			return last
	return ""


## Ids do capítulo `book` na ordem de `levels`.
static func chapter_ids(levels: Array, book: int) -> Array:
	var out: Array = []
	for lv: Dictionary in levels:
		if int(lv["book"]) == book:
			out.append(str(lv["id"]))
	return out


## §23.3: book -> {"state", "have", "need", "done"} do portal que fecha cada capítulo da trilha.
static func portal_states(levels: Array, profile: Profile, launch: bool, min_stars: Array, all_open: bool) -> Dictionary:
	var n := chapter_limit(launch)
	var out := {}
	for b in range(1, n):
		var ids := chapter_ids(levels, b)
		if ids.is_empty():
			continue
		var done := int(profile.stars.get(ids.back(), 0)) >= 1
		var last := b == n - 1  # no último capítulo visível: need = have = 0
		var have := 0 if last else Econ.chapter_stars(profile.stars, ids)
		var need := 0
		if not last and b + 1 < min_stars.size():
			need = clampi(int(min_stars[b + 1]), 0, 3 * ids.size())
		var state := "fechado"
		if last and launch:
			state = "em_breve"
		elif last:
			state = "fim"
		elif all_open or _first_open(levels, profile, b + 1):
			state = "aberto"
		elif done:
			state = "chave"
		out[b] = {"state": state, "have": have, "need": need, "done": done}
	return out


static func _first_open(levels: Array, profile: Profile, book: int) -> bool:
	var ids := chapter_ids(levels, book)
	return not ids.is_empty() and profile.liberadas.has(ids[0])


## §23.5: a caminhada do token depois de uma vitória nova (from_id = marca de `main`).
static func walk_plan(levels: Array, launch: bool, from_id: String, to_id: String) -> Dictionary:
	var none := {"walk": false, "from": from_id, "to": to_id, "portal": false}
	var order := trail_ids(levels, launch)
	var a := order.find(from_id)
	var b := order.find(to_id)
	if from_id == "" or a < 0 or b < 0 or b != a + 1:
		return none
	return {"walk": true, "from": from_id, "to": to_id,
		"portal": _book_of(levels, from_id) != _book_of(levels, to_id)}


static func _book_of(levels: Array, id: String) -> int:
	for lv: Dictionary in levels:
		if str(lv["id"]) == id:
			return int(lv["book"])
	return -1


## §23.6: rolagem que põe o ponto `up` (medido de baixo para cima) a `ratio` da vista, contando do topo.
static func focus_scroll(up: int, content_h: int, view_h: float, ratio := FOCUS_RATIO) -> int:
	return clampi(roundi(content_h - up - ratio * view_h), 0, maxi(0, content_h - roundi(view_h)))


## §23.6: o token está além de FAR_RATIO da vista (mostra o botão "Fase atual").
static func far_from_view(up: int, content_h: int, scroll: float, view_h: float) -> bool:
	return absf((float(content_h) - float(up) - scroll) - view_h / 2.0) > FAR_RATIO * view_h


## §23.8: [S, M] do marco `id`: estrelas das fases do capítulo até o número dele e o máximo.
static func marco_stars(levels: Array, profile: Profile, id: String) -> Array:
	var book := -1
	var number := 0
	for lv: Dictionary in levels:
		if str(lv["id"]) == id:
			book = int(lv["book"])
			number = int(lv["number"])
	var total := 0
	for lv: Dictionary in levels:
		if int(lv["book"]) == book and int(lv["number"]) <= number:
			total += clampi(int(profile.stars.get(str(lv["id"]), 0)), 0, 3)
	return [total, 3 * number]
