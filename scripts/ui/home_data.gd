extends RefCounted
## Dados da tela Início (CARTOES 9): textos e listas calculados sem tocar em nó nem em relógio.
## Tudo é função pura da entrada; só `shop_enabled` lê a configuração do projeto.

const Econ = preload("res://scripts/progress/economy.gd")
const Calendar = preload("res://scripts/daily/calendar.gd")

const SHOP_SETTING := "caramelo/loja_ligada"
const DAY_SECONDS := 86400
const DAILY_START := "2027-01-01"
const NEWS_MAX := 80
const TOP_COUNT := 3

## Só testes e playtest mudam (e voltam para -1): -1 = ler o projeto, 0 = desligada, 1 = ligada.
static var shop_override := -1


## CARTOES 9.10: Loja, Passe, Missões e Convidados. Ligados no jogo completo (opção do projeto);
## na versão de lançamento nunca aparecem, seja qual for a opção.
static func shop_enabled() -> bool:
	if shop_override >= 0:
		return shop_override == 1
	return not LevelLoader.is_launch() and bool(ProjectSettings.get_setting(SHOP_SETTING, false))


# ------------------------------------------------------------------ cartas e fragmentos

## CARTOES 9.7: até 3 guardiões. Donos por estrela decrescente (empate: ordem de `ids`); se faltar,
## completa com os bloqueados não pagos. O emprestado e o que está fora de `ids` nunca entram.
static func top_cards(guardians: Dictionary, ids: Array) -> Array:
	var owners: Array = []
	for pos in ids.size():
		var gid := str(ids[pos])
		if guardians.has(gid) and bool(guardians[gid]["unlocked"]):
			owners.append({"gid": gid, "stars": clampi(int(guardians[gid]["stars"]), 1, 5), "pos": pos})
	owners.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		if a["stars"] != b["stars"]:
			return int(a["stars"]) > int(b["stars"])
		return int(a["pos"]) < int(b["pos"]))
	var out: Array = []
	for o: Dictionary in owners:
		if out.size() < TOP_COUNT:
			out.append(o["gid"])
	for id in ids:
		var gid := str(id)
		if out.size() >= TOP_COUNT:
			break
		if guardians.has(gid) and not bool(guardians[gid]["unlocked"]) and not Econ.is_paid(gid):
			out.append(gid)
	return out


## CARTOES 9.8: soma dos fragmentos dos guardiões de `ids` (ausente conta 0).
static func fragment_total(guardians: Dictionary, ids: Array) -> int:
	var total := 0
	for id in ids:
		var gid := str(id)
		if guardians.has(gid):
			var gd: Dictionary = guardians[gid]
			total += int(gd.get("fragments", 0))
	return total


## CARTOES 9.8: plaqueta de modo; "" = escondida.
static func mode_text(testing: bool, debug: bool) -> String:
	if testing:
		return "Modo Teste: tudo aberto, nada é salvo." + (" · debug" if debug else "")
	return "Modo: Progressão · debug" if debug else ""


# ------------------------------------------------------------------ Continuar

## CARTOES 9.3: [título do botão, linha de estado]. `missing_stars` só vale no portão.
static func continue_lines(target: Dictionary, chapter_names: Array, missing_stars: int) -> Array:
	var kind := str(target.get("kind", "none"))
	if kind == "none":
		return ["Jogar", ""]
	var line := "%s · Fase %d" % [_chapter(chapter_names, int(target["book"])), int(target["number"])]
	if kind == "continue":
		return ["Continuar", line]
	if kind == "gate" and missing_stars > 0:
		line += " · faltam %d ★ para %s" % [missing_stars, _chapter(chapter_names, int(target["gate_book"]))]
	return ["Rejogar", line]


static func _chapter(names: Array, book: int) -> String:
	return str(names[book]) if book >= 0 and book < names.size() else ""


# ------------------------------------------------------------------ Desafio do Dia

## CARTOES 9.4: tempo até a meia-noite, `s` = segundos desde a meia-noite local.
@warning_ignore("integer_division")
static func wait_text(seconds_of_day: int) -> String:
	var s := clampi(seconds_of_day, 0, DAY_SECONDS - 1)
	var minutes := (DAY_SECONDS - s + 59) / 60  # arredonda para cima: 1 a 1.440
	var h := minutes / 60
	var m := minutes % 60
	if h > 0 and m > 0:
		return "%d h %d min" % [h, m]
	if m == 0:
		return "%d h" % h
	return "%d min" % m


## CARTOES 9.4: {state: "novo" | "feito" | "fora", line}.
static func daily_strip(date: String, level_error: String, saved: Dictionary, seconds_of_day: int) -> Dictionary:
	var wait := wait_text(seconds_of_day)
	if not saved.is_empty():
		var stars := clampi(int(saved.get("stars", 0)), 0, 3)
		return {"state": "feito", "line": "Feito %s%s · próximo em %s" % ["★".repeat(stars), "☆".repeat(3 - stars), wait]}
	if level_error != "":
		if date < DAILY_START:
			return {"state": "fora", "line": "Começa em 01/01/2027"}
		return {"state": "fora", "line": "Sem desafio hoje · atualize o jogo"}
	return {"state": "novo", "line": "Novo desafio · acaba em %s" % wait}


# ------------------------------------------------------------------ Novidades

## CARTOES 9.9: os `texto` ativos de `raw` (data/novidades.json) em `today` (AAAA-MM-DD).
static func news_items(raw: String, today: String) -> Array:
	var out: Array = []
	if raw.strip_edges() == "":
		return out
	var json := JSON.new()
	if json.parse(raw) != OK or not (json.data is Dictionary):
		return out
	var data: Dictionary = json.data
	var format: Variant = data.get("format")
	if not (format is int or format is float) or int(format) != 1:
		return out
	var items: Variant = data.get("itens")
	if not (items is Array):
		return out
	for item: Variant in items:
		var text := _news_text(item, today)
		if text != "":
			out.append(text)
	return out


## Texto do item se ele vale e está ativo hoje; "" se não.
static func _news_text(item: Variant, today: String) -> String:
	if not (item is Dictionary):
		return ""
	var entry: Dictionary = item
	var raw: Variant = entry.get("texto")
	if not (raw is String):
		return ""
	var text := (raw as String).strip_edges()
	if text.length() < 1 or text.length() > NEWS_MAX or text.contains("\n"):
		return ""
	for key in ["de", "ate"]:
		if entry.has(key):
			var day: Variant = entry[key]
			if not (day is String) or not Calendar.is_valid(day):
				return ""
	if entry.has("de") and str(entry["de"]) > today:
		return ""
	if entry.has("ate") and today > str(entry["ate"]):
		return ""
	return text
