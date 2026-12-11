class_name LevelLoader
extends RefCounted
## Carregador de fases em JSON (RULES 9). Sem estado e sem regras de jogo.
## Fase inválida vira um Dictionary com a chave "error" (mensagem em português),
## além de "path". Fase válida nunca tem a chave "error".

const Terrain = preload("res://scripts/data/terrain.gd")
const Enemies = preload("res://scripts/data/enemies.gd")
const Guardians = preload("res://scripts/data/guardians.gd")

const DailyCalendar = preload("res://scripts/daily/calendar.gd")
const InfiniteData = preload("res://scripts/infinite/infinite.gd")

const ROOT := "res://data/levels"
const DAILY_ROOT := "res://data/daily"  # P18: um arquivo por ano, <AAAA>.json
const SIZE := 6
const REQUIRED := ["id", "chapter", "name", "hint", "map", "enemies", "hand", "par"]
const PERIODS := ["dia", "noite"]
const DEFAULT_MARGIN_CAP := 25
const MIN_STARS_PATH := "res://data/capitulos.json"  # PROGRESSAO §17.1
const LAUNCH_CHAPTERS := 3  # PROGRESSAO §18.2: o lançamento não tem O Interior (índice 3)
## Capítulos do jogo normal, em ordem (sandbox fica de fora). Lista única: jogo, teste e playtest usam esta.
## O cap0 vem primeiro: o progresso salvo é um índice (fases 0-9).
const GAME_CHAPTERS := [
	{"dir": "res://data/levels/cap0_prototipo", "name": "Treino", "win": "A mata está a salvo!"},
	{"dir": "res://data/levels/cap1_mata", "name": "A Mata", "win": "A mata está a salvo!"},
	{"dir": "res://data/levels/cap2_rio", "name": "O Rio", "win": "O rio está a salvo!"},
	{"dir": "res://data/levels/cap3_interior", "name": "O Interior", "win": "O interior está a salvo!"},
]

static var launch_override := -1  # só testes e playtest: -1 = ler o projeto, 0/1 = forçar
static var _block_file := ""
static var _block_levels: Array = []


## PROGRESSAO §18.1: único lugar que lê a opção do projeto e a feature tag do lançamento.
static func is_launch() -> bool:
	if launch_override >= 0:
		return launch_override == 1
	return bool(ProjectSettings.get_setting("caramelo/launch_chapters", false)) or OS.has_feature("lancamento")


## Capítulos deste build, na ordem de GAME_CHAPTERS (PROGRESSAO §18.2).
static func game_chapters() -> Array:
	return GAME_CHAPTERS.slice(0, LAUNCH_CHAPTERS) if is_launch() else GAME_CHAPTERS


## PROGRESSAO §17.1: estrelas mínimas por capítulo (índice = book; o primeiro é sempre 0).
## Leniente: qualquer problema no arquivo vale 0 (o jogo nunca trava por ele).
static func load_min_stars(chapter_list: Array, path := MIN_STARS_PATH) -> Array:
	var out: Array = []
	out.resize(chapter_list.size())
	out.fill(0)
	var json := JSON.new()  # parse sem imprimir erro, ao contrário de parse_string
	if not FileAccess.file_exists(path) or json.parse(FileAccess.get_file_as_string(path)) != OK:
		return out
	if not json.data is Dictionary:
		return out
	var data: Dictionary = json.data
	var format: Variant = data.get("format")
	if not _is_number(format) or float(format) != 1.0 or not data.get("min_stars") is Dictionary:
		return out
	var mins: Dictionary = data["min_stars"]
	for b in range(1, chapter_list.size()):
		var chapter: Dictionary = chapter_list[b]
		var v: Variant = mins.get(str(chapter["dir"]).get_file(), 0)
		if _is_int(v) and v >= 0:
			out[b] = int(v)
	return out


## Lê e valida uma fase. `path` pode ser caminho (res://..., user://... ou relativo) ou id (`p05`).
static func load_file(path: String) -> Dictionary:
	var real := resolve_path(path)
	if real == "":
		return {"error": "Fase '%s' não encontrada." % path, "path": path}
	if not FileAccess.file_exists(real):
		return {"error": "%s: arquivo não existe." % real, "path": real}
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(real))
	if not parsed is Dictionary:
		return {"error": "%s: JSON inválido (esperava um objeto)." % real, "path": real}
	var data: Dictionary = parsed
	var err := validate(data)
	if err != "":
		return {"error": "%s: %s" % [real, err], "path": real}
	return normalize(data, real)


## Desafio do Dia (P18): a fase da data "AAAA-MM-DD", lida de `<root>/<AAAA>.json`
## (no lançamento, `<AAAA>_lancamento.json`, DESAFIO §8)
## (formato no cabeçalho de tools/generate_daily.gd: {"format": 1, "year", "epoch",
## "levels": [...]} com uma fase por dia, ordenadas por "date"). Procura a entrada com
## "date" == date_str, valida o esquema (RULES 9) e normaliza como load_file; "path" fica
## "<arquivo>#<data>". Sem `Time`: a data entra como parâmetro. Data inválida, ano sem
## arquivo ou dia não gerado: {"error", "path"}. A fase normalizada mantém "date",
## "weekday" (1 = segunda ... 7 = domingo) e "n" (nº do desafio) do arquivo.
static func load_daily(date_str: String, root := DAILY_ROOT) -> Dictionary:
	if not DailyCalendar.is_valid(date_str):
		return {"error": "Data inválida '%s' (use AAAA-MM-DD)." % date_str, "path": root}
	var suffix := "_lancamento" if is_launch() else ""
	var file: String = root.path_join(date_str.substr(0, 4) + suffix + ".json")
	if not FileAccess.file_exists(file):
		return {"error": "%s: arquivo do Desafio do Dia não existe." % file, "path": file}
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(file))
	if not parsed is Dictionary or not (parsed as Dictionary).get("levels") is Array:
		return {"error": "%s: JSON inválido (esperava {\"levels\": [...]})." % file, "path": file}
	var levels: Array = (parsed as Dictionary)["levels"]
	var path := "%s#%s" % [file, date_str]
	for entry in levels:
		if entry is Dictionary and str((entry as Dictionary).get("date", "")) == date_str:
			var data: Dictionary = entry
			var err := validate(data)
			if err != "":
				return {"error": "%s: %s" % [path, err], "path": path}
			var lv := normalize(data, path)
			lv["weekday"] = int(data.get("weekday", 0))
			lv["n"] = int(data.get("n", 0))
			return lv
	return {"error": "%s: sem fase para %s." % [file, date_str], "path": path}


## Modo Infinito (P26, INFINITO §5.2): a fase `n` de `<root>/bloco_<block_seed>.json`,
## validada e normalizada como load_file, com "n" e "band" inteiros e "path"
## "<arquivo>#<n>". Erro: {"error", "path"}.
static func load_infinite(n: int, block_seed := InfiniteData.SEED, root := InfiniteData.ROOT) -> Dictionary:
	var file: String = root.path_join("bloco_%d.json" % block_seed)
	if not FileAccess.file_exists(file):
		return {"error": "%s: bloco do Modo Infinito não existe." % file, "path": file}
	var levels: Variant = _read_block(file)
	if not levels is Array:
		return {"error": "%s: JSON inválido (esperava {\"levels\": [...]})." % file, "path": file}
	var path := "%s#%d" % [file, n]
	for entry in levels:
		if n >= 1 and entry is Dictionary and int((entry as Dictionary).get("n", 0)) == n:
			var data: Dictionary = entry
			var err := validate(data)
			if err != "":
				return {"error": "%s: %s" % [path, err], "path": path}
			var lv := normalize(data, path)
			lv["n"] = n
			lv["band"] = int(data.get("band", 0))
			return lv
	return {"error": "%s: sem a fase %d." % [file, n], "path": path}


## Lista "levels" do bloco (null se inválido). Guarda o último bloco de res:// lido.
static func _read_block(file: String) -> Variant:
	if file == _block_file:
		return _block_levels
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(file))
	if not parsed is Dictionary or not (parsed as Dictionary).get("levels") is Array:
		return null
	var levels: Array = (parsed as Dictionary)["levels"]
	if file.begins_with("res://"):
		_block_file = file
		_block_levels = levels
	return levels


## Fases de uma pasta, ordenadas por id. Fases inválidas entram como {"error", "path"};
## id repetido na pasta marca a segunda ocorrência como erro.
static func load_chapter(dir: String) -> Array:
	var files: Array = []
	for f in DirAccess.get_files_at(dir):
		if f.ends_with(".json"):
			files.append(f)
	files.sort()
	var out: Array = []
	var seen: Dictionary = {}
	for f in files:
		var lv := load_file(dir.path_join(f))
		if not lv.has("error"):
			var id: String = lv["id"]
			if seen.has(id):
				lv = {"error": "%s: id '%s' repetido no capítulo (já usado em %s)." % [lv["path"], id, seen[id]], "path": lv["path"]}
			else:
				seen[id] = lv["path"]
		out.append(lv)
	out.sort_custom(func(a, b): return _sort_key(a) < _sort_key(b))
	return out


## Pastas de data/levels/ (caminhos res://), sem as que começam com "_".
static func chapters(root := ROOT) -> Array:
	var dirs: Array = []
	for d in DirAccess.get_directories_at(root):
		if not d.begins_with("_"):
			dirs.append(root.path_join(d))
	dirs.sort()
	return dirs


## Só as fases válidas de um capítulo (para o jogo).
static func valid_only(levels: Array) -> Array:
	var out: Array = []
	for lv in levels:
		if not lv.has("error"):
			out.append(lv)
	return out


## Fases válidas do jogo, na ordem de game_chapters(). Cada fase ganha "book" (índice em
## GAME_CHAPTERS) e "number" (posição 1-based dentro do capítulo).
static func load_game() -> Array:
	var out: Array = []
	var list := game_chapters()
	for b in list.size():
		var ch: Dictionary = list[b]
		var n := 0
		for lv in valid_only(load_chapter(ch["dir"])):
			n += 1
			lv["book"] = b
			lv["number"] = n
			out.append(lv)
	return out


## Todas as fases de todos os capítulos (inclui as inválidas como {"error"}).
static func load_all(root := ROOT) -> Array:
	var out: Array = []
	for d in chapters(root):
		out.append_array(load_chapter(d))
	return out


## Alvo de ferramenta: "all" (todas as fases dos capítulos), id (`p05`) ou caminho.
static func load_target(arg: String) -> Array:
	if arg == "all":
		return load_all()
	return [load_file(arg)]


## Aceita id (`p05`) ou caminho e devolve o caminho real do arquivo ("" se não achar).
static func resolve_path(id_or_path: String) -> String:
	if id_or_path.ends_with(".json"):
		return id_or_path
	if id_or_path.is_valid_int():  # atalho: "5" vira "p05"
		id_or_path = "p%02d" % int(id_or_path)
	for d in chapters():
		var p: String = d.path_join(id_or_path + ".json")
		if FileAccess.file_exists(p):
			return p
	for d in DirAccess.get_directories_at(ROOT):  # inclui _candidatas
		var p2: String = ROOT.path_join(d).path_join(id_or_path + ".json")
		if FileAccess.file_exists(p2):
			return p2
	return ""


## Devolve "" se o esquema está certo, ou a mensagem do primeiro problema.
static func validate(d: Dictionary) -> String:
	for k in REQUIRED:
		if not d.has(k):
			return "falta a chave obrigatória '%s'." % k
	if not d["id"] is String or String(d["id"]) == "":
		return "'id' precisa ser um texto não vazio."
	if not d["name"] is String or not d["hint"] is String:
		return "'name' e 'hint' precisam ser texto."
	if not _is_int(d["chapter"]):
		return "'chapter' precisa ser um número inteiro."
	# RULES 6.1: opcional; ausente = "dia".
	if d.has("period") and (not d["period"] is String or not PERIODS.has(d["period"])):
		return "período inválido '%s' (use dia ou noite)." % str(d["period"])
	var err := _check_map(d["map"])
	if err != "":
		return err
	err = _check_enemies(d["map"], d["enemies"])
	if err != "":
		return err
	err = _check_hand(d["hand"])
	if err != "":
		return err
	if not _is_int(d["par"]):
		return "'par' precisa ser um número inteiro."
	var hand: Array = d["hand"]
	if int(d["par"]) < 1 or int(d["par"]) > hand.size():
		return "par %d fora do intervalo 1 a %d (tamanho da mão)." % [int(d["par"]), hand.size()]
	if d.has("margin_cap") and (not _is_number(d["margin_cap"]) or float(d["margin_cap"]) <= 0.0):
		return "'margin_cap' precisa ser um número maior que zero."
	# RULES 9/10: lesson opcional; se existir, é um guardião da mão que não é o Caramelo.
	if d.has("lesson") and (not d["lesson"] is String or not hand.has(d["lesson"]) or d["lesson"] == "caramelo"):
		return "'lesson' precisa ser um guardião da mão, sem ser o Caramelo."
	return ""


## Converte números do JSON (float) em int e preenche padrões.
static func normalize(d: Dictionary, path: String) -> Dictionary:
	var lv: Dictionary = d.duplicate(true)
	lv["chapter"] = int(d["chapter"])
	lv["par"] = int(d["par"])
	lv["period"] = str(d.get("period", "dia"))
	var enemies: Array = []
	var src: Array = d["enemies"]
	for e in src:
		enemies.append({"type": e["type"], "x": int(e["x"]), "y": int(e["y"])})
	lv["enemies"] = enemies
	lv["margin_cap"] = float(d.get("margin_cap", DEFAULT_MARGIN_CAP))
	lv["tutorial"] = bool(d.get("tutorial", false))
	if not lv.has("meta") or not lv["meta"] is Dictionary:
		lv["meta"] = {}
	lv["path"] = path
	return lv


static func _check_map(map: Variant) -> String:
	if not map is Array:
		return "'map' precisa ser uma lista de %d linhas." % SIZE
	var rows: Array = map
	if rows.size() != SIZE:
		return "mapa com %d linhas (esperado %d, mapa 6x6)." % [rows.size(), SIZE]
	for y in rows.size():
		if not rows[y] is String:
			return "linha %d do mapa não é texto." % (y + 1)
		var row: String = rows[y]
		if row.length() != SIZE:
			return "linha %d do mapa tem %d colunas (esperado %d, mapa 6x6)." % [y + 1, row.length(), SIZE]
		for x in row.length():
			if not Terrain.TERRAIN.has(row[x]):
				return "símbolo inválido '%s' no mapa (linha %d, coluna %d). Use . ~ # =" % [row[x], y + 1, x + 1]
	return ""


static func _check_enemies(map: Array, enemies: Variant) -> String:
	if not enemies is Array:
		return "'enemies' precisa ser uma lista."
	var used: Dictionary = {}
	var list: Array = enemies
	for i in list.size():
		var e: Variant = list[i]
		if not e is Dictionary:
			return "invasor %d não é um objeto." % (i + 1)
		var ed: Dictionary = e
		for k in ["type", "x", "y"]:
			if not ed.has(k):
				return "invasor %d sem a chave '%s'." % [i + 1, k]
		var t := str(ed["type"])
		if not Enemies.ENEMIES.has(t):
			return "tipo de invasor desconhecido '%s'." % t
		if not Enemies.ENEMIES[t]["enabled"]:
			return "invasor '%s' ainda não está habilitado." % t
		if not _is_int(ed["x"]) or not _is_int(ed["y"]):
			return "posição do invasor %d precisa ser inteira." % (i + 1)
		var x := int(ed["x"])
		var y := int(ed["y"])
		if x < 0 or x >= SIZE or y < 0 or y >= SIZE:
			return "invasor '%s' fora do mapa (%d,%d)." % [t, x, y]
		var sym: String = String(map[y])[x]
		if not Terrain.TERRAIN[sym]["enemy"]:
			return "invasor '%s' em casa não permitida (%d,%d é '%s')." % [t, x, y, sym]
		if used.has(Vector2i(x, y)):
			return "dois invasores na mesma casa (%d,%d)." % [x, y]
		used[Vector2i(x, y)] = true
	return ""


static func _check_hand(hand: Variant) -> String:
	if not hand is Array:
		return "'hand' precisa ser uma lista."
	var list: Array = hand
	if list.is_empty():
		return "a mão está vazia."
	for g in list:
		if not Guardians.GUARDIANS.has(str(g)):
			return "guardião desconhecido '%s'." % str(g)
		if not Guardians.GUARDIANS[str(g)]["enabled"]:
			return "guardião '%s' ainda não está habilitado." % str(g)
	return ""


static func _is_number(v: Variant) -> bool:
	return v is int or v is float


static func _is_int(v: Variant) -> bool:
	return v is int or (v is float and v == floorf(v))


static func _sort_key(lv: Dictionary) -> String:
	return str(lv.get("id", lv.get("path", "~")))
