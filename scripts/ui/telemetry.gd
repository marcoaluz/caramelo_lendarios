extends RefCounted
## P27: telemetria local do teste com pessoas. Interface, não regra: nada sai do aparelho
## (docs/TESTE_HUMANO.md, "Telemetria local: formato exato", T1-T9). Arquivo único em ConfigFile.

const DEFAULT_PATH := "user://telemetria.cfg"
const SECTION := "telemetria"
const VERSION := 1
const MAX_SESSIONS := 100   # T3
const MAX_PHASES := 400
const MAX_SOBRAS := 20
const MAX_VISIT_S := 1800   # T5: teto por trecho
const STUCK_LIMIT := 5

const PHASE_INTS := ["tentativas", "derrotas", "vitorias", "estrelas", "segundos", "dicas",
	"tentar_de_novo", "apos_vencer", "subiu", "pulou"]

var enabled: bool = true

var _path := DEFAULT_PATH
var _now: Callable = func() -> float: return Time.get_ticks_msec() / 1000.0
var _today: Callable = func() -> String: return Time.get_date_string_from_system()
var _total := 0
var _sessions: Array = []
var _phases: Array = []
var _by_id := {}            # id -> Dictionary (a mesma entrada de _phases)
var _session_start := 0.0
var _session_idx := -1      # índice em _sessions da sessão atual (-1 = além do limite)
var _visit := ""
var _visit_start := 0.0
var _paused := false
var _skipped := false


# ------------------------------------------------------------------ início e ajuste

func setup(path: String, now_s: Callable, today: Callable) -> void:
	_path = path
	_now = now_s
	_today = today
	_load()
	if enabled:
		_start_session()
		_save()


func set_enabled(on: bool) -> void:
	if on == enabled:
		return
	enabled = on
	_visit = ""
	_paused = false
	_skipped = false
	if on:
		_start_session()
		_save()


## T2 Apagar: remove o arquivo, zera a memória e (se ligado) abre sessão nova sem gravar ainda.
func clear() -> void:
	if FileAccess.file_exists(_path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(_path))
	_reset_memory()
	_visit = ""
	_paused = false
	_skipped = false
	if enabled:
		_start_session()


func _reset_memory() -> void:
	_total = 0
	_sessions = []
	_phases = []
	_by_id = {}
	_session_idx = -1


func _start_session() -> void:
	_total += 1
	_session_idx = -1
	if _sessions.size() < MAX_SESSIONS:
		_sessions.append({"data": str(_today.call()), "primeiro_resolver": -1})
		_session_idx = _sessions.size() - 1
	_session_start = _now.call()


# ------------------------------------------------------------------ ganchos

func open_level(id: String) -> void:
	if not enabled:
		return
	_close_visit()
	_skipped = false
	if not _by_id.has(id):
		if _phases.size() >= MAX_PHASES:
			_save()
			return
		var f := _new_phase(id)
		_phases.append(f)
		_by_id[id] = f
	_visit = id
	_visit_start = _now.call()
	_paused = false
	_save()


func on_resolve() -> void:
	var f := _cur()
	if f.is_empty():
		return
	if _session_idx >= 0:
		var s: Dictionary = _sessions[_session_idx]
		if int(s["primeiro_resolver"]) == -1:
			s["primeiro_resolver"] = int(floorf(float(_now.call()) - _session_start))
	f["tentativas"] += 1
	if int(f["estrelas"]) >= 1:
		f["apos_vencer"] += 1
	_skipped = false
	_save()


func on_skip() -> void:
	if enabled and _visit != "":
		_skipped = true


## Derrota: stars = 0. `enemies` é o estado final de Rules.resolve (T6).
func on_result(win: bool, stars: int, enemies: Array) -> void:
	var f := _cur()
	if f.is_empty():
		return
	if win:
		f["vitorias"] += 1
		if int(f["estrelas"]) >= 1 and stars > int(f["estrelas"]):
			f["subiu"] += 1
		f["estrelas"] = maxi(int(f["estrelas"]), stars)
	else:
		f["derrotas"] += 1
		var sobras: Array = f["sobras"]
		sobras.append(_sobra_line(int(f["tentativas"]), enemies))
		while sobras.size() > MAX_SOBRAS:
			sobras.pop_front()
	if _skipped:
		f["pulou"] += 1
	_skipped = false
	_save()


func on_hint() -> void:
	var f := _cur()
	if f.is_empty():
		return
	f["dicas"] += 1
	_save()


func on_retry() -> void:
	var f := _cur()
	if f.is_empty():
		return
	f["tentar_de_novo"] += 1
	_save()


func leave() -> void:
	if not enabled or _visit == "":
		return
	_close_visit()
	_save()


func pause() -> void:
	if not enabled or _visit == "" or _paused:
		return
	_add_time()
	_paused = true
	_save()


func resume() -> void:
	if not enabled or _visit == "" or not _paused:
		return
	_paused = false
	_visit_start = _now.call()


# ------------------------------------------------------------------ visita e tempo

func _cur() -> Dictionary:
	if not enabled or _visit == "":
		return {}
	var f: Dictionary = _by_id[_visit]
	return f


func _add_time() -> void:
	if _paused or _visit == "":
		return
	var f: Dictionary = _by_id[_visit]
	f["segundos"] += clampi(floori(float(_now.call()) - _visit_start), 0, MAX_VISIT_S)


func _close_visit() -> void:
	_add_time()
	_visit = ""
	_paused = false


func _new_phase(id: String) -> Dictionary:
	var f := {"id": id, "sobras": []}
	for k in PHASE_INTS:
		f[k] = 0
	return f


## T6: sobreviventes por y, x, id; "<tipo> <vida> (<x>,<y>)".
func _sobra_line(attempt: int, enemies: Array) -> String:
	var alive: Array = []
	for e in enemies:
		if bool(e["alive"]):
			alive.append(e)
	alive.sort_custom(_before)
	var parts: Array = []
	for e in alive:
		var p: Vector2i = e["pos"]
		parts.append("%s %d (%d,%d)" % [e["type"], int(e["hp"]), p.x, p.y])
	return "derrota na tentativa %d: %s" % [attempt, "; ".join(parts) if not parts.is_empty() else "-"]


static func _before(a: Dictionary, b: Dictionary) -> bool:
	var pa: Vector2i = a["pos"]
	var pb: Vector2i = b["pos"]
	if pa.y != pb.y:
		return pa.y < pb.y
	if pa.x != pb.x:
		return pa.x < pb.x
	return int(a["id"]) < int(b["id"])


# ------------------------------------------------------------------ arquivo

func _save() -> void:
	if not enabled:
		return
	var cf := ConfigFile.new()
	cf.set_value(SECTION, "versao", VERSION)
	cf.set_value(SECTION, "sessoes_total", _total)
	cf.set_value(SECTION, "sessoes", _sessions)
	cf.set_value(SECTION, "fases", _phases)
	cf.save(_path)  # falha ignorada em silêncio (T3)


## T4: ausente = vazio; ilegível, versão diferente ou listas que não são Array = recomeça do zero.
func _load() -> void:
	_reset_memory()
	var cf := ConfigFile.new()
	if cf.load(_path) != OK:
		return
	var ver: Variant = cf.get_value(SECTION, "versao", null)
	var ss: Variant = cf.get_value(SECTION, "sessoes", null)
	var fs: Variant = cf.get_value(SECTION, "fases", null)
	if typeof(ver) != TYPE_INT or ver != VERSION or not (ss is Array) or not (fs is Array):
		return
	for s in (ss as Array):
		if _sessions.size() < MAX_SESSIONS and _valid_session(s):
			_sessions.append({"data": s["data"], "primeiro_resolver": s["primeiro_resolver"]})
	for f in (fs as Array):
		if _phases.size() < MAX_PHASES and _valid_phase(f) and not _by_id.has(f["id"]):
			var clean := _clean_phase(f)
			_phases.append(clean)
			_by_id[clean["id"]] = clean
	var tot: Variant = cf.get_value(SECTION, "sessoes_total", null)
	_total = tot if typeof(tot) == TYPE_INT and tot >= _sessions.size() else _sessions.size()


func _valid_session(s: Variant) -> bool:
	if not (s is Dictionary):
		return false
	var d: Dictionary = s
	return d.get("data") is String and typeof(d.get("primeiro_resolver")) == TYPE_INT \
		and int(d["primeiro_resolver"]) >= -1


func _valid_phase(f: Variant) -> bool:
	if not (f is Dictionary):
		return false
	var d: Dictionary = f
	if not (d.get("id") is String) or str(d["id"]) == "" or not (d.get("sobras") is Array):
		return false
	for k in PHASE_INTS:
		if typeof(d.get(k)) != TYPE_INT or int(d[k]) < 0:
			return false
	if int(d["estrelas"]) > 3:
		return false
	var sobras: Array = d["sobras"]
	for x in sobras:
		if not (x is String):
			return false
	return true


func _clean_phase(d: Dictionary) -> Dictionary:
	var f := _new_phase(str(d["id"]))
	for k in PHASE_INTS:
		f[k] = int(d[k])
	var sobras: Array = d["sobras"]
	var keep: Array = []
	for x in sobras:
		keep.append(str(x))
	while keep.size() > MAX_SOBRAS:
		keep.pop_front()
	f["sobras"] = keep
	return f


# ------------------------------------------------------------------ exportação (T7)

func export_text() -> String:
	var L: Array = ["Caramelo e os Lendários · dados do teste", "formato: %d" % VERSION,
		"sessões: %d" % _total]
	for i in _sessions.size():
		var s: Dictionary = _sessions[i]
		L.append("sessão %d: %s, 1º RESOLVER: %s" % [i + 1, s["data"], _secs(int(s["primeiro_resolver"]))])
	var first := -1
	if not _sessions.is_empty():
		var s0: Dictionary = _sessions[0]
		first = int(s0["primeiro_resolver"])
	L.append("tempo até o 1º RESOLVER: " + _secs(first))
	_summary_lines(L)
	L.append("fim")
	return "\n".join(L)


func _summary_lines(L: Array) -> void:
	var worst := ""
	var worst_n := 0
	var stuck: Array = []
	var rose: Array = []
	var hints := 0
	var skips := 0
	var played := 0
	for f in _phases:
		var id: String = f["id"]
		if int(f["derrotas"]) > worst_n:
			worst_n = int(f["derrotas"])
			worst = id
		if int(f["derrotas"]) > STUCK_LIMIT:
			stuck.append(id)
		if int(f["subiu"]) > 0:
			rose.append(id)
		hints += int(f["dicas"])
		skips += int(f["pulou"])
		if int(f["tentativas"]) >= 1:
			played += 1
	L.append("onde travou: %s" % ("%s, derrotas %d" % [worst, worst_n] if worst_n > 0 else "-"))
	L.append("travou (mais de 5 derrotas): %s" % (", ".join(stuck) if not stuck.is_empty() else "-"))
	L.append("repetiu por estrelas: %s" % ("sim, " + ", ".join(rose) if not rose.is_empty() else "não"))
	L.append("dicas usadas: %d" % hints)
	L.append("pular animação: %d" % skips)
	L.append("fases jogadas: %d" % played)
	for f in _phases:
		L.append(_phase_line(f))
		var sobras: Array = f["sobras"]
		for x in sobras:
			L.append("  " + str(x))


func _phase_line(f: Dictionary) -> String:
	return ("fase %s: tentativas %d, derrotas %d, vitórias %d, estrelas %d, segundos %d, dicas %d, "
		+ "tentar de novo %d, após vencer %d, subiu estrelas %d, pular animação %d") % [f["id"],
		f["tentativas"], f["derrotas"], f["vitorias"], f["estrelas"], f["segundos"], f["dicas"],
		f["tentar_de_novo"], f["apos_vencer"], f["subiu"], f["pulou"]]


static func _secs(n: int) -> String:
	return "-" if n < 0 else "%d s" % n
