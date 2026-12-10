extends SceneTree
## P32: mede as fases e grava CSV + resumo em reports/auditoria/ (especificação: docs/AUDITORIA.md;
## as seções citadas aqui são de lá). Só mede: não muda regra nem fase e fica fora do gate.
## Uso: bash tools/godot.sh audit [filtro] [--equipes]

const Rules = preload("res://scripts/rules.gd")
const Loader = preload("res://scripts/level_loader.gd")
const Guardians = preload("res://scripts/data/guardians.gd")
const Enemies = preload("res://scripts/data/enemies.gd")

const OUT_DIR := "res://reports/auditoria"
const DOC := "res://docs/AUDITORIA.md"
const CHAPTER_DIRS := [
	"res://data/levels/cap0_prototipo", "res://data/levels/cap1_mata",
	"res://data/levels/cap2_rio", "res://data/levels/cap3_interior",
]
const FILTERS := ["cap0", "cap1", "cap2", "cap3"]
const TYPES := ["D", "R", "E", "X", "-"]
const SAMPLES := 3000
const SEED_BASE := 424200
const DIR_CHARS := "^>v<"
const DAMAGE_KINDS := ["hit", "drown", "bump", "tonto", "burn"]
const EVENT_KINDS := ["bump", "tonto", "burn", "splash", "move", "pull", "charm", "drown", "firm",
	"shield_block", "shield_lost", "ricochet", "blaze", "fire_trail", "dirty", "gold"]
const COLUMNS := ["id", "capitulo", "numero", "nome", "tutorial", "tipo", "periodo", "mao",
	"tam_mao", "par", "invasores", "n_invasores", "vida_total", "posicionamentos", "solucoes",
	"conjuntos_de_casas", "chute_pct", "um_em", "soma_sols", "soma", "soma_exemplo", "gulosa_a",
	"gulosa_b", "gulosa_a_pct", "gulosa_b_pct", "caramelo_na_mao", "empurrao_muda_sols",
	"empurrao_muda", "empurrao_exemplo", "empurrao_necessario_sols", "ev_bump", "ev_tonto",
	"ev_burn", "ev_splash", "ev_move", "ev_pull", "ev_charm", "ev_drown", "ev_firm",
	"ev_shield_block", "ev_shield_lost", "ev_ricochet", "ev_blaze", "ev_fire_trail", "ev_dirty",
	"ev_gold", "repete", "avisos"]
## §8: os 11 da campanha além do Caramelo, em ordem de ação.
const OTHERS := ["curupira", "mula", "cobra", "boto", "saci", "batatao", "boitata", "galafuz",
	"iara", "lobisomem", "mae_de_ouro"]
const TEAM_COLUMNS := ["id", "tam", "mao_original", "equipes_testadas", "resolvem", "alternativas",
	"com_menos_guardioes", "estouradas", "original_tem_caramelo", "lista"]
const WORK_CAP := 3000000

## Cache por conteúdo da fase: {"options": {guardião: Array}, "solo": {}, "solutions": Array,
## "with": {}, "without": {}}. Tudo aqui é função pura da fase (Poder 1).
static var _cache: Dictionary = {}


func _initialize() -> void:
	quit(run(OS.get_cmdline_user_args(), OUT_DIR))


# ---------------------------------------------------------------- comando (§1)

static func run(args: PackedStringArray, out_dir: String) -> int:
	var filtro := ""
	var teams := false
	for a in args:
		if a == "--equipes":
			teams = true
		elif a.begins_with("-") or filtro != "":
			printerr("ERRO: argumento desconhecido '%s'." % a)
			return 2
		else:
			filtro = a
	var sel := select_levels(filtro)
	if not sel["ok"]:
		printerr(sel["erro"])
		return sel["code"]
	if not FileAccess.file_exists(DOC):
		printerr("ERRO: %s não existe." % DOC)
		return 1
	var tipos := parse_tipos(FileAccess.get_file_as_string(DOC))
	if not tipos["ok"]:
		printerr(tipos["erro"])
		return 1
	var entries: Array = sel["entries"]
	var all_entries: Array = select_levels("all")["entries"]
	var rows := []
	var warned := 0
	for entry in entries:
		var row := audit_row(entry, all_entries, tipos["tipos"])
		rows.append(row)
		warned += int(row["avisos"] != "")
		print("%s soluções=%s chute=%s%% %s" % [row["id"], row["solucoes"], row["chute_pct"], row["avisos"]])
	var base := "audit" if filtro == "" or filtro == "all" else "audit_" + filtro
	var summary := summary_text(rows, filtro)
	var files := {base + ".csv": csv_text(rows)}
	if teams:
		var t := _teams(entries)
		files[base + "_equipes.csv"] = t["csv"]
		summary = summary.trim_suffix("fim\n") + t["line"] + "\nfim\n"
	files["audit_resumo.txt" if base == "audit" else base + "_resumo.txt"] = summary
	DirAccess.make_dir_recursive_absolute(out_dir)
	for name in files:
		var f := FileAccess.open(out_dir.path_join(name), FileAccess.WRITE)
		if f == null:
			printerr("ERRO: não gravou %s." % out_dir.path_join(name))
			return 1
		f.store_string(files[name])
		f.close()
	print("AUDIT: %d fases, %d com aviso." % [rows.size(), warned])
	return 0


# ---------------------------------------------------------------- entrada (§2, §7)

## "code" = código de saída quando ok é false (1 leitura, 2 uso).
static func select_levels(filtro: String) -> Dictionary:
	var all := []
	for dir in CHAPTER_DIRS:
		var chapter := int(String(dir).get_file().substr(3, 1))
		var levels: Array = Loader.load_chapter(dir)
		for i in levels.size():
			var lv: Dictionary = levels[i]
			if lv.has("error"):
				return {"ok": false, "erro": "ERRO: %s" % lv["error"], "entries": [], "code": 1}
			all.append({"level": lv, "index": all.size(), "capitulo": chapter, "numero": i + 1})
	if filtro == "" or filtro == "all":
		return {"ok": true, "erro": "", "entries": all, "code": 0}
	var chosen := all.filter(func(e: Dictionary) -> bool:
		if FILTERS.has(filtro):
			return e["capitulo"] == int(filtro.substr(3))
		return e["level"]["id"] == filtro)
	if chosen.is_empty():
		var msg := "ERRO: filtro desconhecido '%s' (use all, cap0..cap3 ou um id)." % filtro
		return {"ok": false, "erro": msg, "entries": [], "code": 2}
	return {"ok": true, "erro": "", "entries": chosen, "code": 0}


static func parse_tipos(md_text: String) -> Dictionary:
	var tipos := {}
	var inside := false
	for raw in md_text.split("\n"):
		var line := raw.trim_suffix("\r")
		if not inside:
			inside = line == "```tipos"
			continue
		if line == "```":
			return {"ok": true, "erro": "", "tipos": tipos}
		if line.strip_edges() == "":
			continue
		var parts := line.split(" ", false)
		if parts.size() != 2 or not TYPES.has(parts[1]):
			return _tipos_error("linha inválida no bloco de tipos: '%s'" % line)
		if tipos.has(parts[0]):
			return _tipos_error("id repetido no bloco de tipos: '%s'" % parts[0])
		tipos[parts[0]] = parts[1]
	return _tipos_error("bloco ```tipos ausente ou sem fim")


static func _tipos_error(msg: String) -> Dictionary:
	return {"ok": false, "erro": "ERRO: %s." % msg, "tipos": {}}


# ---------------------------------------------------------------- termos comuns (§3)

static func _data(lv: Dictionary) -> Dictionary:
	var key := var_to_str([lv["map"], lv["enemies"], lv["hand"], lv.get("period", "dia")])
	if not _cache.has(key):
		_cache[key] = {"options": {}, "solo": {}, "with": {}, "without": {}}
	return _cache[key]


static func _sorted_hand(lv: Dictionary) -> Array:
	var hand: Array = lv["hand"].duplicate()
	hand.sort_custom(func(a, b): return Rules.order_index(a) < Rules.order_index(b))
	return hand


static func _start_hp(lv: Dictionary) -> Array:
	return lv["enemies"].map(func(e): return int(Enemies.ENEMIES[e["type"]]["hp"]))


## Vida tirada de cada invasor por um posicionamento sozinho.
static func _solo(lv: Dictionary, p: Dictionary) -> Array:
	var cache: Dictionary = _data(lv)["solo"]
	var cell: Vector2i = p["cell"]
	var key := "%s|%d|%d|%d" % [p["type"], cell.x, cell.y, int(p.get("dir", 0))]
	if not cache.has(key):
		var res: Dictionary = Rules.resolve(lv, [p], 1)
		var hp := _start_hp(lv)
		var dmg := []
		for i in hp.size():
			dmg.append(int(hp[i]) - maxi(int(res["enemies"][i]["hp"]), 0))
		cache[key] = dmg
	return cache[key]


## Opções de um guardião, em ordem de leitura e direção 0..3: [{p, dmg}].
static func _options(lv: Dictionary, gtype: String) -> Array:
	var cache: Dictionary = _data(lv)["options"]
	if not cache.has(gtype):
		var out := []
		var dirs: Array = [0, 1, 2, 3] if Guardians.GUARDIANS[gtype]["directional"] else [0]
		for y in Rules.SIZE:
			for x in Rules.SIZE:
				var cell := Vector2i(x, y)
				if Rules.placement_error(lv, [], gtype, cell) != "":
					continue
				for d in dirs:
					var p := {"type": gtype, "cell": cell, "dir": d}
					out.append({"p": p, "dmg": _solo(lv, p)})
		cache[gtype] = out
	return cache[gtype]


static func _solutions(lv: Dictionary) -> Array:
	var data := _data(lv)
	if not data.has("solutions"):
		data["solutions"] = Rules.solutions(lv, 1)
	return data["solutions"]


static func _resolved(lv: Dictionary, solution: Array) -> Dictionary:
	var cache: Dictionary = _data(lv)["with"]
	var key := var_to_str(solution)
	if not cache.has(key):
		cache[key] = Rules.resolve(lv, solution, 1)
	return cache[key]


static func _resolved_without_push(lv: Dictionary, solution: Array) -> Dictionary:
	var cache: Dictionary = _data(lv)["without"]
	var key := var_to_str(solution)
	if not cache.has(key):
		cache[key] = resolve_without_push(lv, solution)
	return cache[key]


static func fmt_solution(solution: Array) -> String:
	var sorted := solution.duplicate()
	sorted.sort_custom(func(a, b): return _placement_key(a) < _placement_key(b))
	var parts := PackedStringArray()
	for p in sorted:
		var cell: Vector2i = p["cell"]
		var text := "%s(%d,%d)" % [p["type"], cell.x, cell.y]
		if Guardians.GUARDIANS[p["type"]]["directional"]:
			text += DIR_CHARS[int(p.get("dir", 0))]
		parts.append(text)
	return " ".join(parts)


static func _placement_key(p: Dictionary) -> int:
	var cell: Vector2i = p["cell"]
	return Rules.order_index(p["type"]) * 100 + cell.y * 10 + cell.x


# ---------------------------------------------------------------- métricas (§4)

static func count_placements(lv: Dictionary) -> int:
	return _count(lv, _sorted_hand(lv), 0, 0, 0, {})


static func _count(lv: Dictionary, hand: Array, k: int, rows: int, cols: int, memo: Dictionary) -> int:
	if k == hand.size():
		return 1
	var key := Vector3i(k, rows, cols)
	if memo.has(key):
		return memo[key]
	var total := 0
	for o in _options(lv, hand[k]):
		var c: Vector2i = o["p"]["cell"]
		if rows & (1 << c.y) or cols & (1 << c.x):
			continue
		total += _count(lv, hand, k + 1, rows | (1 << c.y), cols | (1 << c.x), memo)
	memo[key] = total
	return total


## §4.4: os solos somados já derrubam todo mundo.
static func is_soma(lv: Dictionary, solution: Array) -> bool:
	var hp := _start_hp(lv)
	var sum := []
	sum.resize(hp.size())
	sum.fill(0)
	for p in solution:
		var dmg := _solo(lv, p)
		for i in hp.size():
			sum[i] += dmg[i]
	for i in hp.size():
		if sum[i] < hp[i]:
			return false
	return true


## §4.5. Nó da árvore de escolhas gulosas: guardiões já postos e a vida que ainda falta.
static func _greedy_root(lv: Dictionary) -> Dictionary:
	return {"placed": [], "rows": 0, "cols": 0, "missing": _start_hp(lv), "next": {}}


## Opções livres de maior valor para o próximo guardião, na ordem das opções.
static func _greedy_ties(lv: Dictionary, gtype: String, node: Dictionary, marginal: bool) -> Array:
	if node.has("ties"):
		return node["ties"]
	var options := _options(lv, gtype)
	var missing: Array = node["missing"]
	var best := -1
	var ties := []
	for i in options.size():
		var c: Vector2i = options[i]["p"]["cell"]
		if node["rows"] & (1 << c.y) or node["cols"] & (1 << c.x):
			continue
		var dmg: Array = options[i]["dmg"]
		var value := 0
		for e in dmg.size():
			value += mini(missing[e], dmg[e]) if marginal else int(dmg[e])
		if value > best:
			best = value
			ties = [i]
		elif value == best:
			ties.append(i)
	node["ties"] = ties
	return ties


static func _greedy_child(lv: Dictionary, gtype: String, node: Dictionary, i: int) -> Dictionary:
	var children: Dictionary = node["next"]
	if not children.has(i):
		var option: Dictionary = _options(lv, gtype)[i]
		var c: Vector2i = option["p"]["cell"]
		var dmg: Array = option["dmg"]
		var missing: Array = node["missing"].duplicate()
		for e in missing.size():
			missing[e] = maxi(0, missing[e] - dmg[e])
		var placed: Array = node["placed"].duplicate()
		placed.append(option["p"])
		children[i] = {"placed": placed, "rows": node["rows"] | (1 << c.y),
			"cols": node["cols"] | (1 << c.x), "missing": missing, "next": {}}
	return children[i]


static func greedy(lv: Dictionary, marginal: bool) -> Array:
	var node := _greedy_root(lv)
	for gtype in _sorted_hand(lv):
		var ties := _greedy_ties(lv, gtype, node, marginal)
		if ties.is_empty():
			return []
		node = _greedy_child(lv, gtype, node, ties[0])
	return node["placed"].duplicate(true)


## Porcentagem de vitórias da gulosa com empate sorteado (semente fixa por fase e variante).
static func _greedy_rate(lv: Dictionary, index: int, marginal: bool) -> float:
	var rng := RandomNumberGenerator.new()
	rng.seed = SEED_BASE + 2 * index + int(marginal)
	var hand := _sorted_hand(lv)
	var root := _greedy_root(lv)
	var wins := 0
	for n in SAMPLES:
		var node := root
		var complete := true
		for gtype in hand:
			var ties := _greedy_ties(lv, gtype, node, marginal)
			if ties.is_empty():
				complete = false
				break
			node = _greedy_child(lv, gtype, node, ties[rng.randi() % ties.size()])
		if not complete:
			continue
		if not node.has("win"):
			node["win"] = Rules.resolve(lv, node["placed"], 1)["win"]
		wins += int(node["win"])
	return 100.0 * wins / SAMPLES


## §4.6, passo 2: o latido da RULES 4.1 sem o empurrão.
static func _bark_without_push(st: ResolveState, _p: Dictionary, cells: Array) -> void:
	var power := st.power_of("caramelo")
	var targets := []
	for k in range(cells.size() - 1, -1, -1):
		var e := st.enemy_at(cells[k])
		if not e.is_empty():
			targets.append(e)
	for e in targets:
		if not Enemies.ENEMIES[e["type"]]["flying"]:
			st.damage(e, power, "hit", "caramelo")


## R' (§4.6). Troca o latido só durante esta chamada.
static func resolve_without_push(lv: Dictionary, solution: Array) -> Dictionary:
	var original: Callable = Rules._act["caramelo"]
	Rules._act["caramelo"] = _bark_without_push
	var result: Dictionary = Rules.resolve(lv, solution, 1)
	Rules._act["caramelo"] = original
	return result


## §4.6, passo 3: vida tirada por guardião e por invasor ({guardião: {id: vida}}).
static func _ledger(lv: Dictionary, result: Dictionary) -> Dictionary:
	var hp := _start_hp(lv)
	var book := {}
	var acting := ""
	for ev in result["events"]:
		var kind: String = ev["kind"]
		if kind == "act":
			acting = ev["guardian"]
		if not DAMAGE_KINDS.has(kind):
			continue
		var id: int = ev["id"]
		var lost: int = hp[id] - int(ev["hp"])
		hp[id] = int(ev["hp"])
		var owner: String = {"tonto": "curupira", "burn": "mula"}.get(kind, acting)
		if owner == "":
			continue
		if not book.has(owner):
			book[owner] = {}
		book[owner][id] = book[owner].get(id, 0) + lost
	return book


static func push_change(lv: Dictionary, solution: Array) -> String:
	var with_push := _ledger(lv, _resolved(lv, solution))
	var without := _ledger(lv, _resolved_without_push(lv, solution))
	var others := with_push.keys().filter(func(g): return g != "caramelo")
	others.sort_custom(func(a, b): return Rules.order_index(a) < Rules.order_index(b))
	for g in others:
		var before: Dictionary = without.get(g, {})
		var best := -1
		for id in with_push[g]:
			if with_push[g][id] > before.get(id, 0) and (best < 0 or _reads_before(lv, id, best)):
				best = id
		if best >= 0:
			var e: Dictionary = lv["enemies"][best]
			return "%s: %s (%d,%d)" % [g, e["type"], e["x"], e["y"]]
	return ""


## Invasor `a` vem antes de `b` na ordem de leitura da casa inicial (empate: menor id).
static func _reads_before(lv: Dictionary, a: int, b: int) -> bool:
	var ea: Dictionary = lv["enemies"][a]
	var eb: Dictionary = lv["enemies"][b]
	return Vector3i(ea["y"], ea["x"], a) < Vector3i(eb["y"], eb["x"], b)


static func needs_push(lv: Dictionary, solution: Array) -> bool:
	return not _resolved_without_push(lv, solution)["win"]


static func _yes(value: bool) -> String:
	return "sim" if value else "não"


static func _share(count: int, total: int) -> String:
	if count == total:
		return "sim"
	return "parcial" if count > 0 else "não"


static func audit_row(entry: Dictionary, all_entries: Array, tipos: Dictionary) -> Dictionary:
	var lv: Dictionary = entry["level"]
	var hand := _sorted_hand(lv)
	var sols := _solutions(lv)
	var n := sols.size()
	var total := count_placements(lv)
	var tutorial: bool = lv.get("tutorial", false)
	var hp_total := 0
	for v in _start_hp(lv):
		hp_total += v
	var row := {
		"id": str(lv["id"]), "capitulo": str(entry["capitulo"]), "numero": str(entry["numero"]),
		"nome": str(lv["name"]), "tutorial": _yes(tutorial), "tipo": str(tipos.get(lv["id"], "-")),
		"periodo": str(lv.get("period", "dia")), "mao": " ".join(hand), "tam_mao": str(hand.size()),
		"par": str(int(lv["par"])), "invasores": _enemy_summary(lv),
		"n_invasores": str(lv["enemies"].size()), "vida_total": str(hp_total),
		"posicionamentos": str(total), "solucoes": str(n),
		"conjuntos_de_casas": str(_cell_sets(sols)),
		"chute_pct": "%.4f" % (100.0 * n / total if total > 0 else 0.0),
		"um_em": str((total + n / 2) / n if n > 0 else 0),
	}
	_add_soma(row, lv, sols)
	for marginal in [false, true]:
		var suffix := "b" if marginal else "a"
		var picks := greedy(lv, marginal)
		row["gulosa_" + suffix] = _yes(not picks.is_empty() and Rules.resolve(lv, picks, 1)["win"])
		row["gulosa_%s_pct" % suffix] = "%.1f" % _greedy_rate(lv, entry["index"], marginal)
	row["caramelo_na_mao"] = _yes(hand.has("caramelo"))
	_add_push(row, lv, sols)
	_add_events(row, lv, sols)
	row["repete"] = _repeats(lv, all_entries)
	row["avisos"] = _warnings(row, tutorial, n, total)
	return row


static func _enemy_summary(lv: Dictionary) -> String:
	var count := {}
	for e in lv["enemies"]:
		count[e["type"]] = count.get(e["type"], 0) + 1
	var types := count.keys()
	types.sort()
	return " ".join(PackedStringArray(types.map(func(t): return "%s:%d" % [t, count[t]])))


## §4.2: conjuntos distintos de (tipo, casa) entre as soluções.
static func _cell_sets(sols: Array) -> int:
	var seen := {}
	for s in sols:
		var keys: Array = s.map(func(p): return "%s%s" % [p["type"], p["cell"]])
		keys.sort()
		seen[";".join(PackedStringArray(keys))] = true
	return seen.size()


static func _add_soma(row: Dictionary, lv: Dictionary, sols: Array) -> void:
	if lv["hand"].size() < 2 or sols.is_empty():
		# §4.4 (mão de 1: exemplo vazio) e §5 (sem solução: soma* = "-").
		row.merge({"soma_sols": "-", "soma": "-", "soma_exemplo": "-" if sols.is_empty() else ""})
		return
	var count := 0
	var example := ""
	for s in sols:
		if is_soma(lv, s):
			count += 1
			if example == "":
				example = fmt_solution(s)
	row.merge({"soma_sols": str(count), "soma": _share(count, sols.size()), "soma_exemplo": example})


## §4.6 e §4.7.
static func _add_push(row: Dictionary, lv: Dictionary, sols: Array) -> void:
	if not lv["hand"].has("caramelo") or lv["hand"].size() < 2 or sols.is_empty():
		row.merge({"empurrao_muda_sols": "-", "empurrao_muda": "-", "empurrao_exemplo": "-",
			"empurrao_necessario_sols": "-"})
		return
	var changes := 0
	var needed := 0
	var example := ""
	for s in sols:
		var change := push_change(lv, s)
		if change != "":
			changes += 1
			if example == "":
				example = "%s | %s" % [fmt_solution(s), change]
		needed += int(needs_push(lv, s))
	row.merge({"empurrao_muda_sols": str(changes), "empurrao_muda": _share(changes, sols.size()),
		"empurrao_exemplo": example, "empurrao_necessario_sols": str(needed)})


## §4.8: em quantas soluções cada kind aparece.
static func _add_events(row: Dictionary, lv: Dictionary, sols: Array) -> void:
	var count := {}
	for s in sols:
		var seen := {}
		for ev in _resolved(lv, s)["events"]:
			seen[ev["kind"]] = true
		for k in seen:
			count[k] = count.get(k, 0) + 1
	for k in EVENT_KINDS:
		row["ev_" + k] = str(count.get(k, 0))


## §4.9: outras fases com a mesma mão e os mesmos tipos de invasor.
static func _repeats(lv: Dictionary, all_entries: Array) -> String:
	var mine := [_sorted_hand(lv), _enemy_summary(lv)]
	var ids := PackedStringArray()
	for e in all_entries:
		var other: Dictionary = e["level"]
		if other["id"] != lv["id"] and [_sorted_hand(other), _enemy_summary(other)] == mine:
			ids.append(other["id"])
	return " ".join(ids)


## §4.10: avisos, nunca reprovação.
static func _warnings(row: Dictionary, tutorial: bool, n: int, total: int) -> String:
	var out := PackedStringArray()
	if n == 0:
		out.append("sem solução")
	if row["par"] != row["tam_mao"]:
		out.append("par diferente da mão")
	if not tutorial and (row["soma"] == "sim" or row["soma"] == "parcial") and row["tipo"] != "R":
		out.append("soma")
	if not tutorial and n >= 1 and 100 * n >= total:
		out.append("chute")
	return "; ".join(out)


# ---------------------------------------------------------------- saída (§5, §6)

static func csv_text(rows: Array) -> String:
	return _csv(COLUMNS, rows)


static func _csv(columns: Array, rows: Array) -> String:
	var text := ",".join(PackedStringArray(columns)) + "\n"
	for row in rows:
		var fields := PackedStringArray()
		for column in columns:
			var v: String = row[column]
			if v.contains(",") or v.contains("\"") or v.contains("\n"):
				v = "\"%s\"" % v.replace("\"", "\"\"")
			fields.append(v)
		text += ",".join(fields) + "\n"
	return text


static func _ids(rows: Array) -> String:
	if rows.is_empty():
		return "-"
	return " ".join(PackedStringArray(rows.map(func(r): return r["id"])))


static func _with(rows: Array, column: String, value: String) -> Array:
	return rows.filter(func(r): return r[column] == value)


static func _warned(rows: Array, warning: String) -> Array:
	return rows.filter(func(r): return String(r["avisos"]).split("; ").has(warning))


static func _median(values: Array) -> float:
	values.sort()
	var mid := values.size() / 2
	if values.size() % 2 == 1:
		return values[mid]
	return (values[mid - 1] + values[mid]) / 2.0


static func summary_text(rows: Array, filtro: String) -> String:
	var real := _with(rows, "tutorial", "não")
	var soma := real.filter(func(r): return r["soma"] != "-")
	var push := real.filter(func(r): return r["empurrao_muda"] != "-")
	var solvable := real.filter(func(r): return r["solucoes"] != "0")
	var warn_soma := _warned(rows, "soma")
	var warn_chute := _warned(rows, "chute")
	var yes := _with(push, "empurrao_muda", "sim").size()
	var percent := "%d%%" % (100 * yes / push.size()) if not push.is_empty() else "-"
	var lines := PackedStringArray([
		"Caramelo e os Lendários · audit",
		"formato: 1",
		"filtro: %s" % ("todas" if filtro == "" or filtro == "all" else filtro),
		"fases: %d (tutoriais: %d)" % [rows.size(), rows.size() - real.size()],
		"aviso soma: %d (%s)" % [warn_soma.size(), _ids(warn_soma)],
		"aviso chute: %d (%s)" % [warn_chute.size(), _ids(warn_chute)],
		"soma: sim %d, parcial %d, não %d (mão >= 2, não tutorial)" % [_with(soma, "soma", "sim").size(),
			_with(soma, "soma", "parcial").size(), _with(soma, "soma", "não").size()],
		"empurrão muda outro guardião: sim %d, parcial %d, não %d (%s sim; meta 75%%)" % [yes,
			_with(push, "empurrao_muda", "parcial").size(), _with(push, "empurrao_muda", "não").size(), percent],
		"empurrão parcial: %s" % _ids(_with(push, "empurrao_muda", "parcial")),
		"empurrão não: %s" % _ids(_with(push, "empurrao_muda", "não")),
		"gulosa vence: A %d, B %d (de %d não tutoriais)" % [_with(solvable, "gulosa_a", "sim").size(),
			_with(solvable, "gulosa_b", "sim").size(), solvable.size()],
	])
	var chapters := {}
	for r in rows:
		chapters[int(r["capitulo"])] = true
	var numbers := chapters.keys()
	numbers.sort()
	for number in numbers:
		lines.append(_chapter_line(number, _with(rows, "capitulo", str(number))))
	lines.append("fim")
	return "\n".join(lines) + "\n"


static func _chapter_line(number: int, rows: Array) -> String:
	var sols: Array = rows.map(func(r): return float(r["solucoes"]))
	var odds: Array = rows.map(func(r):
		var total := float(r["posicionamentos"])
		return 100.0 * float(r["solucoes"]) / total if total > 0 else 0.0)
	var push := _with(rows, "tutorial", "não").filter(func(r): return r["empurrao_muda"] != "-")
	return "capítulo %d: fases %d, soluções (mediana) %.1f, chute (mediana) %.4f%%, aviso soma %d, aviso chute %d, empurrão sim %d de %d" % [
		number, rows.size(), _median(sols), _median(odds), _warned(rows, "soma").size(),
		_warned(rows, "chute").size(), _with(push, "empurrao_muda", "sim").size(), push.size()]


# ---------------------------------------------------------------- equipes (§8)

static func _team_list(size: int) -> Array:
	var teams := []
	for i in OTHERS.size():
		if size == 2:
			teams.append(["caramelo", OTHERS[i]])
		else:
			for j in range(i + 1, OTHERS.size()):
				teams.append(["caramelo", OTHERS[i], OTHERS[j]])
	return teams


## Mesmos guardiões, em qualquer ordem (as equipes começam sempre pelo Caramelo).
static func _same_team(a: Array, b: Array) -> bool:
	var x := a.duplicate()
	var y := b.duplicate()
	x.sort()
	y.sort()
	return x == y


## {"csv": texto do arquivo, "line": linha do resumo}.
static func _teams(entries: Array) -> Dictionary:
	var rows := []
	var runs := 0
	var over_total := 0
	for entry in entries:
		var lv: Dictionary = entry["level"]
		var size: int = lv["hand"].size()
		if size != 2 and size != 3:
			continue
		var row := _team_row(lv)
		rows.append(row)
		runs += int(row["equipes_testadas"])
		over_total += int(row["estouradas"])
		print("equipes %s: %s resolvem de %s" % [row["id"], row["resolvem"], row["equipes_testadas"]])
	return {"csv": _csv(TEAM_COLUMNS, rows),
		"line": "equipes: %d fases, %d equipes, %d estouradas" % [rows.size(), runs, over_total]}


static func _team_row(lv: Dictionary) -> Dictionary:
	var hand := _sorted_hand(lv)
	var teams := _team_list(hand.size())
	var solved := PackedStringArray()
	var fewer := 0
	var over := 0
	var original_solves := false
	for team in teams:
		var copy: Dictionary = lv.duplicate(true)
		copy["hand"] = team
		var r: Dictionary = Rules._solve(copy, 1, 99, 1, Rules.SEARCH_FAST, WORK_CAP, true)
		if int(r["par"]) == -1:
			over += int(r["over_cap"])
			continue
		solved.append("+".join(PackedStringArray(team)))
		fewer += int(int(r["par"]) < team.size())
		original_solves = original_solves or _same_team(team, hand)
	return {
		"id": str(lv["id"]), "tam": str(hand.size()), "mao_original": " ".join(PackedStringArray(hand)),
		"equipes_testadas": str(teams.size()), "resolvem": str(solved.size()),
		"alternativas": str(solved.size() - int(original_solves)), "com_menos_guardioes": str(fewer),
		"estouradas": str(over), "original_tem_caramelo": _yes(hand.has("caramelo")),
		"lista": " ".join(solved),
	}
