extends "res://tests/base_test.gd"
## Tela inicial (P51): docs/CARTOES.md §9, casos P51-01..P51-16.
## Escrito antes do código (TDD): os scripts novos (trail_state.gd, home_data.gd, card_tile.gd) são
## carregados por `load()` e a API nova da Início/main é verificada por `_api`, para o arquivo
## carregar e cada caso falhar com mensagem clara enquanto a implementação não existe.
##
## Verificações de processo, fora deste arquivo (P51-16): `profile.gd`, `economy.gd`, `daily.gd`,
## `infinite.gd`, `energy.gd`, `scripts/rules*.gd`, `game_screen.gd`, `settings_screen.gd` sem
## diferença no diff; goldens e hash de `determinism` iguais. Quem confere é o revisor.

const Econ = preload("res://scripts/progress/economy.gd")
const Guardians = preload("res://scripts/data/guardians.gd")
const Kit = preload("res://scripts/ui/ui_kit.gd")
const SettingsScript = preload("res://scripts/ui/settings.gd")

const TRAIL_PATH := "res://scripts/map/trail_state.gd"
const HOME_DATA_PATH := "res://scripts/ui/home_data.gd"
const CARD_TILE_PATH := "res://scripts/ui/card_tile.gd"
const NEWS_GAME_PATH := "res://data/novidades.json"

const PROFILE := "user://teste_inicial_perfil.cfg"
const SETTINGS := "user://teste_inicial_ajustes.cfg"
const LEGACY := "user://teste_inicial_sem_legado.cfg"
const NEWS_FILE := "user://teste_inicial_novidades.json"
const DAY := "2027-01-04"
const CLOCK_1848 := 67680  # 18:48:00
const UNFINISHED := "o teste não chegou ao fim (erro de execução)"

const SCREEN := Vector2i(720, 1280)
const TALL := Vector2i(720, 1600)

const HOME_PROPS := ["hints_label", "frags_label", "mode_plate", "hero_row", "caramelo_btn",
	"caramelo_view", "caramelo_plain", "caramelo_reacting", "caramelo_t", "caramelo_react_t",
	"continue_btn", "continue_label", "continue_target", "daily_btn", "daily_label", "daily_state",
	"infinite_btn", "infinite_label", "top_cards", "top_ids", "top_tiles", "news_strip",
	"news_label", "settings_btn", "about_btn", "bottom_bar", "play_btn", "guardians_btn",
	"shop_btn", "pass_btn", "msg_label", "coins_label", "mode_label", "quit_btn", "sound_btn"]
const HOME_METHODS := ["poke_caramelo", "advance_caramelo", "update_daily", "update_energy",
	"refresh", "set_msg"]
const MAIN_PROPS := ["clock_override", "news_path"]
const MAIN_METHODS := ["seconds_of_day", "continue_game", "open_gallery"]

const MSG_LOCK_MATA := "Vença A Mata na campanha para abrir o Modo Infinito."
const MSG_101 := "Fase 101 do Infinito: vença O Rio na campanha para seguir."
const TXT_TESTE := "Modo Teste: tudo aberto, nada é salvo."

var _old_size := Vector2i.ZERO


# ---------------------------------------------------------------- apoio

func _begin() -> void:
	erros.append(UNFINISHED)


func _end() -> void:
	erros.erase(UNFINISHED)


func _tree() -> SceneTree:
	return Engine.get_main_loop()


func _erase(path: String) -> void:
	if FileAccess.file_exists(path):
		DirAccess.remove_absolute(path)


func _clean() -> void:
	for f in [PROFILE, SETTINGS, NEWS_FILE]:
		_erase(f)


func _sfx() -> Node:
	return _tree().root.get_node_or_null("Sfx")


func _spy_on() -> void:
	var s := _sfx()
	if s != null:
		s.set("spy", true)
		s.set("spy_log", [])


func _voices() -> int:
	var s := _sfx()
	if s == null:
		return -1
	return (s.get("spy_log") as Array).count("voz_caramelo")


## Script novo carregado por caminho; registra UMA falha clara se o arquivo não existe.
func _script(path: String) -> GDScript:
	if not ResourceLoader.exists(path):
		ok(false, "falta %s" % path)
		return null
	return load(path)


func _trail() -> GDScript:
	return _script(TRAIL_PATH)


func _hd() -> GDScript:
	return _script(HOME_DATA_PATH)


func _app(art := true, size := SCREEN, debug := false, props := {}) -> Control:
	_clean()
	_old_size = _tree().root.size
	_tree().root.size = size
	var s: RefCounted = SettingsScript.new()
	s.set("arte", art)
	s.set("debug", debug)
	s.call("save_to", SETTINGS)
	var app: Control = load("res://scenes/main.tscn").instantiate()
	app.profile_path = PROFILE
	app.legacy_path = LEGACY
	app.settings_path = SETTINGS
	app.today_override = DAY
	app.feature_check = func(_f): return false  # desktop: Sair visível
	app.set("clock_override", CLOCK_1848)  # sem a propriedade nova isto é no-op; _api acusa
	app.set("news_path", "user://nao_existe_teste_inicial.json")
	for k in props:
		app.set(k, props[k])
	_tree().root.add_child(app)
	app.game.instant = true
	app.settings.arte = art
	app.settings.debug = debug
	app.apply_art()
	app.set_mode("progressao")
	_spy_on()
	return app


func _close(app: Control) -> void:
	app.get_parent().remove_child(app)
	app.free()
	Engine.time_scale = 1.0
	Kit.set_art(false)
	LevelLoader.launch_override = -1
	var hd: GDScript = load(HOME_DATA_PATH) if ResourceLoader.exists(HOME_DATA_PATH) else null
	if hd != null:
		hd.set("shop_override", -1)
	var s := _sfx()
	if s != null:
		s.set("spy", false)
		s.set("spy_log", [])
	if _old_size != Vector2i.ZERO:
		_tree().root.size = _old_size
	_clean()


## Verifica a API nova (Início + main); registra UMA falha com tudo o que falta.
func _api(app: Control) -> bool:
	var missing: Array = []
	for p in MAIN_PROPS:
		if not (p in app):
			missing.append("main." + p)
	for m in MAIN_METHODS:
		if not app.has_method(m):
			missing.append("main." + m + "()")
	var h: Control = app.home
	for p in HOME_PROPS:
		if not (p in h):
			missing.append("home." + p)
	for m in HOME_METHODS:
		if not h.has_method(m):
			missing.append("home." + m + "()")
	if not missing.is_empty():
		ok(false, "API do P51 ausente: %s" % ", ".join(missing))
		return false
	ok(true, "API do P51 presente")
	return true


func _nodes(root: Node, out: Array = []) -> Array:
	if root == null or root.is_queued_for_deletion():
		return out
	out.append(root)
	for c in root.get_children():
		_nodes(c, out)
	return out


## Só a parte visível da subárvore (um nó invisível esconde os filhos).
func _shown(root: Node, out: Array = []) -> Array:
	if root == null or root.is_queued_for_deletion():
		return out
	if root is CanvasItem and not (root as CanvasItem).visible:
		return out
	out.append(root)
	for c in root.get_children():
		_shown(c, out)
	return out


func _buttons(root: Node) -> Array:
	return _shown(root).filter(func(n): return n is Button)


func _btn_texts(root: Node) -> Array:
	return _buttons(root).map(func(b): return (b as Button).text)


func _all_texts(root: Node) -> Array:
	var out: Array = []
	for n in _shown(root):
		if n is Label:
			out.append((n as Label).text)
		elif n is Button:
			out.append((n as Button).text)
	return out


func _btn(root: Node, text: String) -> Button:
	for b in _buttons(root):
		if (b as Button).text == text:
			return b
	ok(false, "sem o botão '%s' (há %s)" % [text, str(_btn_texts(root))])
	return null


func _layout(root: Node, passes: int = 10) -> void:
	for i in passes:
		_layout_pass(root)


func _layout_pass(n: Node) -> void:
	if n is Label:
		(n as Label).get_line_count()
		(n as Control).update_minimum_size()
	if n is Container:
		n.notification(Container.NOTIFICATION_SORT_CHILDREN)
	for c in n.get_children():
		_layout_pass(c)


func _near(a: float, b: float, msg: String, tol := 0.001) -> void:
	checks += 1
	if absf(a - b) > tol:
		erros.append("%s (esperado %s, veio %s)" % [msg, str(b), str(a)])


func _timer30(root: Node) -> Timer:
	for n in _nodes(root):
		if n is Timer and is_equal_approx((n as Timer).wait_time, 30.0):
			return n
	ok(false, "sem o Timer de 30 s na Início")
	return null


func _bytes(path: String) -> PackedByteArray:
	return FileAccess.get_file_as_bytes(path)


func _write(path: String, text: String) -> void:
	var f := FileAccess.open(path, FileAccess.WRITE)
	f.store_string(text)
	f.close()


## Ids das fases do jogo (índice de `levels` -> id).
func _ids(levels: Array, from: int, to: int) -> Array:
	var out: Array = []
	for i in range(from, mini(to, levels.size())):
		out.append(str(levels[i]["id"]))
	return out


func _prof(L: Array, S: Dictionary) -> Profile:
	var p := Profile.fresh("p01")
	p.liberadas = L.duplicate()
	p.stars = S.duplicate()
	return p


func _stars(ids: Array, n: int, into: Dictionary = {}) -> Dictionary:
	for id in ids:
		into[id] = n
	return into


func _ct(levels: Array, p: Profile, mode := "progressao", launch := false) -> Dictionary:
	var t := _trail()
	if t == null:
		return {}
	var r: Variant = t.call("continue_target", levels, p, mode, launch)
	if not (r is Dictionary):
		ok(false, "continue_target não devolveu Dictionary")
		return {}
	return r


func _target(index: int, id: String, book: int, number: int, kind: String, gate := -1) -> Dictionary:
	return {"index": index, "id": id, "book": book, "number": number, "kind": kind, "gate_book": gate}


func _names() -> Array:
	return LevelLoader.game_chapters().map(func(c): return str(c["name"]))


func _lines(target: Dictionary, missing := 0) -> Array:
	var hd := _hd()
	if hd == null:
		return []
	var r: Variant = hd.call("continue_lines", target, _names(), missing)
	return r if r is Array else []


## Perfil no estado do P51-02(a): meio da Mata.
func _meio_da_mata(levels: Array) -> Profile:
	var L := ["p01"]
	L.append_array(_ids(levels, 10, 17))
	var S := {"p01": 2}
	_stars(_ids(levels, 10, 16), 3, S)
	return _prof(L, S)


func _set_profile(app: Control, L: Array, S: Dictionary) -> void:
	app.profile.liberadas = L.duplicate()
	app.profile.stars = S.duplicate()
	app.open_home()


func _guardians_with(owned: Dictionary, locked: Dictionary = {}) -> Dictionary:
	var g: Dictionary = Econ.fresh_guardians()
	for gid in owned:
		g[gid] = {"unlocked": true, "level": 1, "fragments": 0, "stars": owned[gid]}
	for gid in locked:
		g[gid] = {"unlocked": false, "level": 1, "fragments": 0, "stars": locked[gid]}
	return g


func _top(g: Dictionary, ids: Array) -> Array:
	var hd := _hd()
	if hd == null:
		return []
	var r: Variant = hd.call("top_cards", g, ids)
	return r if r is Array else []


func _strip(date: String, err: String, saved: Dictionary, s: int) -> Dictionary:
	var hd := _hd()
	if hd == null:
		return {}
	var r: Variant = hd.call("daily_strip", date, err, saved, s)
	return r if r is Dictionary else {}


func _wait(s: int) -> String:
	var hd := _hd()
	if hd == null:
		return ""
	return str(hd.call("wait_text", s))


func _news(raw: String, today: String) -> Array:
	var hd := _hd()
	if hd == null:
		return []
	var r: Variant = hd.call("news_items", raw, today)
	return r if r is Array else []


func _shop(v: int) -> void:
	var hd := _hd()
	if hd != null:
		hd.set("shop_override", v)


# ---------------------------------------------------------------- P51-01

func test_p51_01_continuar_no_perfil_novo() -> void:
	_begin()
	_clean()
	LevelLoader.launch_override = 0
	var app := _app()
	eq(app.profile.liberadas, ["p01", "c1-01"], "perfil novo: p01 e c1-01 abertas")
	eq(_ct(app.levels, app.profile), _target(10, "c1-01", 1, 1, "continue"), "alvo do perfil novo")
	if not _api(app):
		_close(app)
		_end()
		return
	var antes: Dictionary = app.profile.to_dict()
	var bytes := _bytes(PROFILE)
	app.open_home()
	eq(app.profile.to_dict(), antes, "open_home não muda o perfil")
	eq(_bytes(PROFILE), bytes, "open_home não regrava o arquivo do perfil")
	eq(app.home.continue_btn.text, "Continuar", "título do botão")
	eq(app.home.continue_label.text, "A Mata · Fase 1", "linha do botão")
	app.home.continue_btn.pressed.emit()
	eq(app.current, "game", "Continuar abre o jogo direto")
	eq(str(app.game.level.get("id", "")), "c1-01", "fase c1-01")
	app.go_back()
	eq(app.current, "trail", "Voltar do jogo vai para a trilha")
	eq(app.trail.focus_id, "c1-01", "com a fase que acabou de jogar em foco")
	_close(app)
	_end()


# ---------------------------------------------------------------- P51-02

func test_p51_02_meio_do_capitulo_e_o_treino_nao_conta() -> void:
	_begin()
	LevelLoader.launch_override = 0
	var lv: Array = LevelLoader.load_game()
	eq(lv.size(), 70, "fases carregadas")
	# (a)
	eq(_ct(lv, _meio_da_mata(lv)), _target(16, "c1-07", 1, 7, "continue"), "(a) meio da Mata")
	eq(_lines(_ct(lv, _meio_da_mata(lv))), ["Continuar", "A Mata · Fase 7"], "(a) textos")
	# (b) o Treino no meio não muda
	var L_b := _ids(lv, 0, 5)
	L_b.append("c1-01")
	var S_b := _stars(_ids(lv, 0, 4), 3)
	eq(_ct(lv, _prof(L_b, S_b)), _target(10, "c1-01", 1, 1, "continue"), "(b) Treino fora")
	# (c) primeira aberta sem estrela
	var L_c := ["p01"]
	L_c.append_array(_ids(lv, 10, 15))
	var S_c := {"c1-01": 3, "c1-02": 3, "c1-04": 2}
	eq(_ct(lv, _prof(L_c, S_c)), _target(12, "c1-03", 1, 3, "continue"), "(c) primeira aberta sem estrela")
	# (d) Mata inteira vencida e c2-01 aberta
	var L_d := ["p01"]
	L_d.append_array(_ids(lv, 10, 31))
	var S_d := _stars(_ids(lv, 10, 30), 1)
	var alvo_d := _ct(lv, _prof(L_d, S_d))
	eq(alvo_d, _target(30, "c2-01", 2, 1, "continue"), "(d) vai para O Rio")
	eq(_lines(alvo_d), ["Continuar", "O Rio · Fase 1"], "(d) textos")
	LevelLoader.launch_override = -1
	_end()


# ---------------------------------------------------------------- P51-03

func test_p51_03_fim_do_jogo_rejoga_a_ultima_e_nunca_o_sandbox() -> void:
	_begin()
	LevelLoader.launch_override = 0
	var app := _app()
	var L: Array = _ids(app.levels, 0, 70)
	var S := _stars(L, 1)
	eq(L.size(), 70, "70 fases do jogo")
	var esperado := _target(69, "c3-20", 3, 20, "replay")
	eq(_ct(app.levels, _prof(L, S)), esperado, "puro: replay da última")
	if not _api(app):
		_close(app)
		_end()
		return
	_set_profile(app, L, S)
	eq(app.home.continue_btn.text, "Rejogar", "título")
	eq(app.home.continue_label.text, "O Interior · Fase 20", "linha")
	app.home.continue_btn.pressed.emit()
	eq(app.current, "game", "abre o jogo")
	eq(str(app.game.level.get("id", "")), "c3-20", "abre c3-20")
	app.go_back()
	# Debug: sandbox aberto e sem estrela nunca é o alvo
	var L2 := L.duplicate()
	L2.append_array(_ids(app.levels, 70, app.levels.size()))
	eq(app.levels.size() > 70, true, "há sandbox em levels")
	eq(_ct(app.levels, _prof(L2, S)), esperado, "puro com sandbox aberto: igual")
	app.settings.debug = true
	_set_profile(app, L2, S)
	eq(app.home.continue_label.text, "O Interior · Fase 20", "Debug: mesmo alvo")
	_close(app)
	_end()


# ---------------------------------------------------------------- P51-04

func test_p51_04_versao_de_lancamento_ignora_o_interior() -> void:
	_begin()
	LevelLoader.launch_override = 0
	var lv: Array = LevelLoader.load_game()
	eq(lv.size(), 70, "build completo: 70 fases")
	var L := _ids(lv, 10, 51)  # c1-* e c2-* e c3-01
	var S := _stars(_ids(lv, 10, 50), 2)
	var p := _prof(L, S)
	eq(_ct(lv, p, "progressao", true), _target(49, "c2-20", 2, 20, "replay"), "launch=true: replay c2-20")
	eq(_ct(lv, p, "progressao", false), _target(50, "c3-01", 3, 1, "continue"), "launch=false: continue c3-01")
	# tela
	LevelLoader.launch_override = 1
	var app := _app()
	if not _api(app):
		_close(app)
		_end()
		return
	_set_profile(app, L, S)
	eq(app.home.continue_btn.text, "Rejogar", "lançamento: título")
	eq(app.home.continue_label.text, "O Rio · Fase 20", "lançamento: linha")
	for t in _all_texts(app.home):
		ok(not str(t).contains("O Interior"), "texto da Início cita O Interior: '%s'" % t)
	_close(app)
	_end()


# ---------------------------------------------------------------- P51-05

func test_p51_05_portao_de_estrelas() -> void:
	_begin()
	LevelLoader.launch_override = 0
	var app := _app()
	if not _api(app):
		_close(app)
		_end()
		return
	app.min_stars = [0, 0, 50, 0]
	var mata := _ids(app.levels, 10, 30)
	var L := ["p01"]
	L.append_array(mata)
	var S := _stars(mata, 2)
	var p := _prof(L, S)
	var alvo := _ct(app.levels, p)
	eq(alvo, _target(10, "c1-01", 1, 1, "gate", 2), "portão: rejoga c1-01")
	eq(_lines(alvo, 10), ["Rejogar", "A Mata · Fase 1 · faltam 10 ★ para O Rio"], "textos do portão")
	eq(_lines(alvo, 0), ["Rejogar", "A Mata · Fase 1"], "N <= 0: sem o trecho de faltam")
	eq(p.liberadas.has("c2-01"), false, "a função não abre c2-01")
	S["c1-01"] = 3
	var alvo2 := _ct(app.levels, _prof(L, S))
	eq(alvo2, _target(11, "c1-02", 1, 2, "gate", 2), "com c1-01 em 3 estrelas: c1-02")
	eq(_lines(alvo2, 9), ["Rejogar", "A Mata · Fase 2 · faltam 9 ★ para O Rio"], "textos faltam 9")
	# tela: o portão aparece e depois abre
	_set_profile(app, L, _stars(mata, 2))
	eq(app.home.continue_btn.text, "Rejogar", "tela: Rejogar")
	eq(app.home.continue_label.text, "A Mata · Fase 1 · faltam 10 ★ para O Rio", "tela: linha do portão")
	app.min_stars = [0, 0, 0, 0]
	app.open_due_chapters()
	app.open_home()
	eq(app.profile.liberadas.has("c2-01"), true, "c2-01 entrou em liberadas")
	eq(_ct(app.levels, app.profile), _target(30, "c2-01", 2, 1, "continue"), "alvo vira c2-01")
	_close(app)
	_end()


# ---------------------------------------------------------------- P51-06

func test_p51_06_teste_e_debug_so_consultam() -> void:
	_begin()
	LevelLoader.launch_override = 0
	var app := _app()
	if not _api(app):
		_close(app)
		_end()
		return
	var p := _meio_da_mata(app.levels)
	app.profile.liberadas = p.liberadas
	app.profile.stars = p.stars
	var alvo := _target(16, "c1-07", 1, 7, "continue")
	for mode in ["teste", "progressao", "xyz"]:
		eq(_ct(app.levels, app.profile, mode), alvo, "modo '%s' dá o mesmo alvo" % mode)
	app.set_mode("teste")
	ok(app.is_open(17), "no Teste a fase seguinte está aberta")
	eq(_ct(app.levels, app.profile, "teste"), alvo, "Teste: ainda c1-07")
	var antes: Dictionary = app.profile.to_dict()
	var bytes := _bytes(PROFILE)
	app.open_home()
	var t := _timer30(app.home)
	if t != null:
		t.timeout.emit()
	app.home.poke_caramelo()
	app.home.advance_caramelo(1.0)
	eq(app.profile.to_dict(), antes, "Teste: perfil igual")
	eq(_bytes(PROFILE), bytes, "Teste: arquivo igual")
	eq(app.home.mode_label.text, TXT_TESTE, "texto do modo Teste")
	ok(app.home.mode_plate.visible, "mode_plate visível no Teste")
	# 1ª miniatura abre a carta, só para consulta
	var first: String = app.home.top_ids[0] if app.home.top_ids.size() > 0 else ""
	eq(first, "caramelo", "1ª carta é o Caramelo")
	if app.home.top_tiles.has(first):
		app.home.top_tiles[first].pressed.emit()
		eq(app.current, "guardians", "tocar a miniatura abre Guardiões")
		eq(app.guardians_screen.card_gid, "caramelo", "com a carta do Caramelo")
		ok(app.guardians_screen.test_label.visible, "aviso de Teste visível")
		for txt in ["Evoluir (25)", "Subir estrela (10)"]:
			var b := _btn(app.guardians_screen, txt)
			if b != null:
				ok(b.disabled, "%s desativado no Teste" % txt)
	else:
		ok(false, "sem top_tiles['caramelo']")
	app.open_home()
	# Progressão sem Debug: nada de "Modo:" nem "Progressão"
	app.set_mode("progressao")
	app.open_home()
	ok(not app.home.mode_plate.visible, "Progressão sem Debug: mode_plate invisível")
	for txt in _all_texts(app.home):
		ok(not str(txt).contains("Modo:") and not str(txt).contains("Progressão"), "texto proibido na Início: '%s'" % txt)
	app.settings.debug = true
	app.open_home()
	eq(app.home.mode_label.text, "Modo: Progressão · debug", "Progressão com Debug")
	ok(app.home.mode_plate.visible, "mode_plate visível com Debug")
	_close(app)
	# Perfil novo no Teste: alvo c1-01
	LevelLoader.launch_override = 0
	var lv: Array = LevelLoader.load_game()
	eq(_ct(lv, _prof(["p01", "c1-01"], {}), "teste").get("id", ""), "c1-01", "perfil novo no Teste: c1-01")
	_end()


# ---------------------------------------------------------------- P51-07

func test_p51_07_faixa_do_desafio_e_tempo_puros() -> void:
	_begin()
	var s := CLOCK_1848
	eq(_strip(DAY, "", {}, s), {"state": "novo", "line": "Novo desafio · acaba em 5 h 12 min"}, "novo")
	var won := {"won": true, "stars": 2, "combo": 3, "text": "x"}
	eq(_strip(DAY, "", won, s), {"state": "feito", "line": "Feito ★★☆ · próximo em 5 h 12 min"}, "feito 2 estrelas")
	var lost := {"won": false, "stars": 0, "combo": 0, "text": "x"}
	eq(_strip(DAY, "", lost, s)["line"] if _strip(DAY, "", lost, s).has("line") else "", "Feito ☆☆☆ · próximo em 5 h 12 min", "derrota")
	eq(_strip("2026-12-16", "O Desafio do Dia começa em 01/01/2027.", {}, s),
		{"state": "fora", "line": "Começa em 01/01/2027"}, "fora: antes de 2027")
	eq(_strip("2027-04-01", "Ainda não há desafio para 01/04/2027. Atualize o jogo.", {}, s),
		{"state": "fora", "line": "Sem desafio hoje · atualize o jogo"}, "fora: sem desafio")
	eq(_strip(DAY, "erro qualquer", won, s)["state"] if _strip(DAY, "erro qualquer", won, s).has("state") else "", "feito", "salvo e erro: feito")
	var casos := {0: "24 h", 43201: "12 h", 82800: "1 h", 86339: "2 min", 86370: "1 min",
		86399: "1 min", -5: "24 h", 90000: "1 min", CLOCK_1848: "5 h 12 min"}
	for k in casos:
		eq(_wait(int(k)), casos[k], "wait_text(%d)" % int(k))
	eq(_strip(DAY, "", {}, s), _strip(DAY, "", {}, s), "determinístico")
	for path in [HOME_DATA_PATH, TRAIL_PATH]:
		if not ResourceLoader.exists(path):
			ok(false, "falta %s" % path)
			continue
		var src := FileAccess.get_file_as_string(path)
		for banned in ["Time.", "randi", "randf"]:
			ok(not src.contains(banned), "%s usa '%s'" % [path, banned])
	_end()


# ---------------------------------------------------------------- P51-08

func test_p51_08_faixa_do_desafio_na_tela() -> void:
	_begin()
	var app := _app()
	if not _api(app):
		_close(app)
		_end()
		return
	var h: Control = app.home
	eq(h.daily_label.text, "Novo desafio · acaba em 5 h 12 min", "perfil novo: linha")
	eq(h.daily_state, "novo", "estado novo")
	eq(h.daily_btn.disabled, false, "botão ativo")
	h.daily_btn.pressed.emit()
	eq(app.current, "game", "tocar abre o desafio")
	ok(app.game.daily_mode, "em modo desafio")
	# vence com 2 estrelas
	app.profile.daily[DAY] = {"won": true, "stars": 2, "combo": 3, "text": "x"}
	app.go_back()
	eq(app.current, "home", "Voltar do desafio vai para a Início")
	eq(h.daily_label.text, "Feito ★★☆ · próximo em 5 h 12 min", "depois de vencer")
	eq(h.daily_state, "feito", "estado feito")
	h.daily_btn.pressed.emit()
	eq(app.current, "game", "tocar abre o painel de já jogado")
	ok(app.game.daily_saved, "painel de já jogado")
	app.go_back()
	# o tique do Timer vira a faixa
	app.set("clock_override", 86370)
	var t := _timer30(h)
	if t != null:
		t.timeout.emit()
	eq(h.daily_label.text, "Feito ★★☆ · próximo em 1 min", "tique perto da meia-noite")
	app.today_override = "2027-01-05"
	app.set("clock_override", 0)
	if t != null:
		t.timeout.emit()
	eq(h.daily_label.text, "Novo desafio · acaba em 24 h", "virou o dia")
	eq(h.daily_state, "novo", "estado novo no dia seguinte")
	app.today_override = "2026-12-16"
	app.open_home()
	eq(h.daily_label.text, "Começa em 01/01/2027", "antes do período")
	eq(h.daily_state, "fora", "estado fora")
	eq(h.daily_btn.disabled, true, "botão desativado")
	eq(h.daily_btn.text, "Desafio do Dia", "texto do botão não muda")
	_close(app)
	_end()


# ---------------------------------------------------------------- P51-09

func test_p51_09_tres_cartas_na_ordem_certa() -> void:
	_begin()
	var ids: Array = Econ.GUARDIAN_ORDER
	eq(_top(Econ.fresh_guardians(), ids), ["caramelo", "saci", "iara"], "perfil novo")
	var g2 := _guardians_with({"caramelo": 1, "saci": 3, "iara": 2, "boto": 3}, {"cobra": 5})
	eq(_top(g2, ids), ["saci", "boto", "iara"], "donos por estrela, empate pela ordem; bloqueado não conta")
	var todos := {}
	for gid in ids:
		todos[gid] = 5
	eq(_top(_guardians_with(todos), ids), ["caramelo", "saci", "iara"], "12 donos em 5 estrelas")
	eq(_top(_guardians_with({"caramelo": 1}, {"curupira": 1}), ids), ["caramelo", "saci", "iara"], "Curupira emprestado não entra")
	eq(_top(_guardians_with({"caramelo": 1, "curupira": 4}), ids), ["curupira", "caramelo", "saci"], "Curupira comprado entra")
	LevelLoader.launch_override = 1
	var visiveis: Array = Econ.visible_guardians()
	eq(_top(_guardians_with({"caramelo": 1, "mula": 5}), visiveis), ["caramelo", "saci", "iara"], "lançamento: a Mula não entra")
	LevelLoader.launch_override = 0
	# tela
	var app := _app()
	if not _api(app):
		_close(app)
		_end()
		return
	var h: Control = app.home
	eq(h.top_ids, ["caramelo", "saci", "iara"], "tela: top_ids do perfil novo")
	var filhos: Array = h.top_cards.get_children().filter(func(c): return not c.is_queued_for_deletion())
	eq(filhos.size(), 3, "3 filhos em top_cards")
	for i in mini(filhos.size(), 3):
		eq(filhos[i], h.top_tiles.get(h.top_ids[i]), "filho %d é a miniatura de %s" % [i, h.top_ids[i]])
	_layout(h)
	for gid in ["saci", "iara"]:
		var t: Control = h.top_tiles.get(gid)
		if t == null:
			ok(false, "sem miniatura de %s" % gid)
			continue
		var cad := t.get_node_or_null("Cadeado")
		ok(cad != null and (cad as CanvasItem).visible, "%s com Cadeado visível" % gid)
		ok(t.get_node_or_null("Etiqueta") == null, "%s sem Etiqueta" % gid)
	for gid in h.top_ids:
		var m: Vector2 = (h.top_tiles[gid] as Control).get_combined_minimum_size()
		ok(m.x >= 140 and m.y >= 198, "%s com alvo %s (>= 140x198)" % [gid, str(m)])
	if h.top_tiles.has("saci"):
		h.top_tiles["saci"].pressed.emit()
		eq(app.current, "guardians", "tocar abre Guardiões")
		eq(app.guardians_screen.card_gid, "saci", "com a carta do Saci")
		app.go_back()
		eq(app.current, "guardians", "Voltar fecha a carta")
		eq(app.guardians_screen.card_gid, "", "sem carta aberta")
		app.go_back()
		eq(app.current, "home", "outro Voltar vai para a Início")
	_close(app)
	_end()


# ---------------------------------------------------------------- P51-10

func test_p51_10_novidades() -> void:
	_begin()
	for raw in ["", "{", "[]", JSON.stringify({"format": 2, "itens": []}),
			JSON.stringify({"format": 1, "itens": {}}), JSON.stringify({"format": 1, "itens": []})]:
		eq(_news(raw, DAY), [], "vazio para '%s'" % raw)
	var itens: Array = [{"texto": "Oi"}, {"texto": "Fim", "ate": "2027-01-01"},
		{"texto": "Depois", "de": "2027-02-01"}, {"texto": ""}, {"texto": 5}, {"texto": "a\nb"},
		{"texto": "a".repeat(81)}, {"texto": "Data ruim", "de": "2027-13-01"}, 7]
	var raw := JSON.stringify({"format": 1, "itens": itens})
	eq(_news(raw, "2027-01-04"), ["Oi"], "2027-01-04")
	eq(_news(raw, "2026-12-20"), ["Oi", "Fim"], "2026-12-20")
	eq(_news(raw, "2027-02-01"), ["Oi", "Depois"], "2027-02-01")
	# tela
	var app := _app()
	if not _api(app):
		_close(app)
		_end()
		return
	var h: Control = app.home
	app.set("news_path", "user://arquivo_que_nao_existe_p51.json")
	app.open_home()
	eq(h.news_strip.visible, false, "arquivo ausente: faixa invisível")
	_write(NEWS_FILE, JSON.stringify({"format": 1, "itens": [{"texto": "Oi"}, {"texto": "Tchau"}]}))
	app.set("news_path", NEWS_FILE)
	app.open_home()
	eq(h.news_strip.visible, true, "arquivo bom: faixa visível")
	eq(h.news_label.text, "Oi", "só o primeiro ativo")
	_write(NEWS_FILE, "{ isto não é json")
	app.open_home()
	eq(h.news_strip.visible, false, "arquivo inválido: faixa invisível")
	_close(app)
	# arquivo do jogo
	ok(FileAccess.file_exists(NEWS_GAME_PATH), "data/novidades.json existe")
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(NEWS_GAME_PATH))
	ok(parsed is Dictionary and (parsed as Dictionary).get("format", 0) == 1, "data/novidades.json com format 1")
	_end()


# ---------------------------------------------------------------- P51-11

func test_p51_11_loja_e_passe() -> void:
	_begin()
	for v in [-1, 0]:  # -1 = a demo (versão de lançamento), 0 = loja desligada à mão
		_shop(v)
		LevelLoader.launch_override = 1 if v == -1 else -1
		var app := _app()
		if not _api(app):
			_close(app)
			_end()
			return
		var h: Control = app.home
		ok(h.shop_btn != null and h.pass_btn != null, "shop_override=%d: shop_btn e pass_btn existem" % v)
		ok(not h.shop_btn.visible and not h.pass_btn.visible, "shop_override=%d: invisíveis" % v)
		eq(_btn_texts(h.bottom_bar), ["Jogar", "Guardiões"], "shop_override=%d: barra" % v)
		for txt in _all_texts(h):
			for banned in ["Loja", "Passe", "R$", "compra"]:
				ok(not str(txt).contains(banned), "shop_override=%d: texto '%s' contém '%s'" % [v, txt, banned])
		_close(app)
	LevelLoader.launch_override = -1
	for size in [SCREEN, TALL]:
		_shop(1)
		var app := _app(true, size)
		if not _api(app):
			_close(app)
			_end()
			return
		var h: Control = app.home
		app.open_home()
		app.size = Vector2(size)
		h.size = Vector2(size)
		_layout(h)
		eq(_btn_texts(h.bottom_bar), ["Jogar", "Guardiões", "Loja", "Passe"], "%s: barra com 4" % str(size))
		for b in _buttons(h.bottom_bar):
			var m: Vector2 = (b as Button).get_combined_minimum_size()
			ok(m.x >= 72 and m.y >= 72, "%s: '%s' com %s (>= 72x72)" % [str(size), (b as Button).text, str(m)])
		if size == SCREEN:
			var antes: Dictionary = app.profile.to_dict()
			for txt in ["Loja", "Passe"]:
				h.set_msg("")
				var b := _btn(h.bottom_bar, txt)
				if b != null:
					b.pressed.emit()
					eq(app.current, {"Loja": "shop", "Passe": "pass"}[txt], "%s: abre a tela" % txt)
					app.go_back()
					eq(app.current, "home", "%s: Voltar volta à Início" % txt)
					eq(app.profile.to_dict(), antes, "%s: só olhar não muda o perfil" % txt)
		_close(app)
	_end()


# ---------------------------------------------------------------- P51-12

func test_p51_12_navegacao_de_cada_botao() -> void:
	_begin()
	LevelLoader.launch_override = 0
	_shop(0)
	var app := _app()
	if not _api(app):
		_close(app)
		_end()
		return
	var h: Control = app.home
	var esperado := ["", "Continuar", "Desafio do Dia", "Modo Infinito", "", "", "", "Configurações",
		"Sobre o jogo", "Sair", "Jogar", "Guardiões", ""]
	var lista := _buttons(h)
	eq(_btn_texts(h), esperado, "botões visíveis na ordem da árvore")
	ok(lista.size() > 0 and lista[lista.size() - 1] == h.sound_btn, "o último é o de som")
	var quits := [0]
	app.quit_handler = func(): quits[0] += 1
	# Caramelo
	h.caramelo_btn.pressed.emit()
	eq(app.current, "home", "Caramelo fica na Início")
	ok(h.caramelo_reacting, "Caramelo reage")
	h.advance_caramelo(5.0)
	# Continuar -> game -> trilha -> home (P52: a lista de fases dos caps. 1-3 saiu)
	h.continue_btn.pressed.emit()
	eq(app.current, "game", "Continuar abre o jogo")
	eq(str(app.game.level.get("id", "")), "c1-01", "Continuar: c1-01")
	app.go_back()
	eq(app.current, "trail", "jogo -> trilha")
	eq(app.trail.focus_id, "c1-01", "a trilha foca a fase que acabou de jogar")
	app.go_back()
	eq(app.current, "home", "trilha -> Início")
	# Desafio
	h.daily_btn.pressed.emit()
	eq(app.current, "game", "Desafio abre o jogo")
	app.go_back()
	eq(app.current, "home", "Desafio -> Início")
	# Infinito trancado
	h.infinite_btn.pressed.emit()
	eq(app.current, "home", "Infinito trancado fica na Início")
	eq(h.msg_label.text, MSG_LOCK_MATA, "mensagem em msg_label")
	eq(h.infinite_label.text, MSG_LOCK_MATA, "mensagem em infinite_label")
	# carta
	if h.top_ids.size() > 0 and h.top_tiles.has(h.top_ids[0]):
		h.top_tiles[h.top_ids[0]].pressed.emit()
		eq(app.current, "guardians", "carta abre Guardiões")
		ok(app.guardians_screen.card_gid != "", "com carta aberta")
		app.go_back()
		app.go_back()
		eq(app.current, "home", "carta -> Início")
	else:
		ok(false, "sem carta para tocar")
	# Configurações e Sobre
	h.settings_btn.pressed.emit()
	eq(app.current, "settings", "Configurações")
	app.go_back()
	eq(app.current, "home", "Configurações -> Início")
	h.about_btn.pressed.emit()
	eq(app.current, "about", "Sobre o jogo")
	app.go_back()
	eq(app.current, "home", "Sobre -> Início")
	# Sair
	h.quit_btn.pressed.emit()
	eq(quits[0], 1, "Sair chama quit_handler 1 vez")
	# barra
	h.play_btn.pressed.emit()
	eq(app.current, "trail", "Jogar abre a trilha")
	app.go_back()
	eq(app.current, "home", "trilha -> Início")
	h.guardians_btn.pressed.emit()
	eq(app.current, "guardians", "Guardiões abre a grade")
	eq(app.guardians_screen.card_gid, "", "sem carta aberta")
	app.go_back()
	eq(app.current, "home", "Guardiões -> Início")
	# som
	var antes: bool = app.settings.mudo
	h.sound_btn.pressed.emit()
	eq(app.settings.mudo, not antes, "som alterna")
	var salvo: RefCounted = SettingsScript.load_from(SETTINGS)
	eq(salvo.get("mudo"), not antes, "som salvo no arquivo")
	_close(app)
	# sem arte: o último é "Som: ligado"
	var app2 := _app(false)
	if _api(app2):
		var t: Array = _btn_texts(app2.home)
		eq(t[t.size() - 1] if t.size() > 0 else "", "Som: ligado", "sem arte: o último é Som: ligado")
		eq(t.size(), 17, "sem arte: 17 botões, com Missões, Convidados, Loja e Passe")
	_close(app2)
	_end()


# ---------------------------------------------------------------- P51-13

func test_p51_13_topo() -> void:
	_begin()
	var g: Dictionary = Econ.fresh_guardians()
	g["saci"]["fragments"] = 7
	g["iara"]["fragments"] = 3
	g["mula"]["fragments"] = 5
	var hd := _hd()
	if hd != null:
		eq(hd.call("fragment_total", g, Econ.GUARDIAN_ORDER), 15, "fragment_total dos 12")
		eq(hd.call("fragment_total", g, Econ.GUARDIAN_ORDER.filter(func(x): return not Econ.LAUNCH_HIDDEN.has(x))), 10, "sem os escondidos")
		eq(hd.call("fragment_total", {}, Econ.GUARDIAN_ORDER), 0, "sem guardiões")
	for art in [true, false]:
		var app := _app(art)
		if not _api(app):
			_close(app)
			_end()
			return
		app.profile.coins = 125
		app.profile.hints = 4
		app.profile.guardians["saci"]["fragments"] = 7
		app.profile.guardians["iara"]["fragments"] = 3
		app.profile.guardians["mula"]["fragments"] = 5
		app.open_home()
		var h: Control = app.home
		eq(h.coins_label.text, "125" if art else "Moedas: 125", "arte=%s: moedas" % art)
		eq(h.hints_label.text, "4" if art else "Dicas: 4", "arte=%s: dicas" % art)
		eq(h.frags_label.text, "15" if art else "Fragmentos: 15", "arte=%s: fragmentos" % art)
		_close(app)
	LevelLoader.launch_override = 1
	var app3 := _app()
	if _api(app3):
		app3.profile.guardians["saci"]["fragments"] = 7
		app3.profile.guardians["iara"]["fragments"] = 3
		app3.profile.guardians["mula"]["fragments"] = 5
		app3.open_home()
		eq(app3.home.frags_label.text, "10", "lançamento: 10")
	_close(app3)
	_end()


# ---------------------------------------------------------------- P51-14

func test_p51_14_caramelo_e_reacao_ao_toque() -> void:
	_begin()
	# com arte
	var app := _app(true)
	if not _api(app):
		_close(app)
		_end()
		return
	var h: Control = app.home
	var cat: RefCounted = Kit.catalog()
	var idle: String = cat.call("texture_path", "caramelo")
	var dur: float = cat.call("anim_duration", "caramelo", "comemora")
	ok(h.caramelo_view != null, "com arte: caramelo_view existe")
	ok(h.caramelo_plain == null, "com arte: caramelo_plain nulo")
	if h.caramelo_view != null:
		var tex: AtlasTexture = h.caramelo_view.texture
		eq(tex.atlas.resource_path, idle, "atlas parado = caramelo_idle")
		var r0: Rect2 = tex.region
		h.advance_caramelo(0.125)
		ok((h.caramelo_view.texture as AtlasTexture).region != r0, "o quadro avança (8 fps)")
		h.poke_caramelo()
		ok(h.caramelo_reacting, "tocar faz reagir")
		eq(_voices(), 1, "1 voz")
		h.poke_caramelo()
		eq(_voices(), 1, "tocar reagindo não repete a voz")
		var steps := int((maxf(dur, 0.6) + 0.5) / 0.05) + 2
		for i in steps:
			h.advance_caramelo(0.05)
		ok(not h.caramelo_reacting, "a reação termina")
		eq((h.caramelo_view.texture as AtlasTexture).atlas.resource_path, idle, "volta ao parado")
	_close(app)
	# sem arte
	var app2 := _app(false)
	if _api(app2):
		var h2: Control = app2.home
		var d2: float = dur if dur > 0.0 else 0.6  # a mesma regra da 9.6
		for n in _shown(h2):
			if n is TextureRect:
				var t: Texture2D = (n as TextureRect).texture
				var path := ""
				if t is AtlasTexture and (t as AtlasTexture).atlas != null:
					path = (t as AtlasTexture).atlas.resource_path
				elif t != null:
					path = t.resource_path
				ok(not path.begins_with("res://assets/sprites/"), "sem arte: TextureRect com '%s'" % path)
		ok(h2.caramelo_view == null, "sem arte: caramelo_view nulo")
		ok(h2.caramelo_plain != null and h2.caramelo_plain.visible, "sem arte: caramelo_plain visível")
		if h2.caramelo_plain != null:
			var letras := _nodes(h2.caramelo_plain).filter(func(n): return n is Label and n.text == "C")
			ok(letras.size() >= 1, "caramelo_plain com a letra C")
			h2.poke_caramelo()
			h2.advance_caramelo(d2 / 2.0)
			_near(h2.caramelo_plain.scale.x, 1.12, "escala no meio da reação", 0.01)
			h2.advance_caramelo(d2 / 2.0 + 0.1)
			_near(h2.caramelo_plain.scale.x, 1.0, "escala volta a 1")
			ok(not h2.caramelo_reacting, "não reagindo")
			eq(_voices(), 1, "1 voz sem arte")
		# mudo: 0 vozes
		_spy_on()
		app2.settings.mudo = true
		h2.poke_caramelo()
		eq(_voices(), 0, "mudo: nenhuma voz")
		h2.advance_caramelo(5.0)
		# ligar a arte troca os nós
		app2.settings.arte = true
		app2.apply_art()
		ok(h2.caramelo_view != null, "arte ligada: caramelo_view existe")
		ok(h2.caramelo_plain == null, "arte ligada: caramelo_plain nulo")
	_close(app2)
	_end()


# ---------------------------------------------------------------- P51-15

func test_p51_15_tamanhos() -> void:
	_begin()
	var hero: Array = []
	for size in [SCREEN, TALL]:
		_shop(1)
		_write(NEWS_FILE, JSON.stringify({"format": 1, "itens": [{"texto": "n".repeat(80)}]}))
		var app := _app(true, size, true, {"news_path": NEWS_FILE})
		if not _api(app):
			_close(app)
			_end()
			return
		var tag := "%dx%d" % [size.x, size.y]
		var p := _meio_da_mata(app.levels)
		app.profile.liberadas = p.liberadas
		app.profile.stars = p.stars
		app.set_mode("teste")
		app.open_home()
		var h: Control = app.home
		h.set_msg(MSG_101)
		app.size = Vector2(size)
		h.size = Vector2(size)
		_layout(h, 14)
		for b in _buttons(h):
			var m: Vector2 = (b as Button).get_combined_minimum_size()
			ok(m.x >= 72 and m.y >= 72, "%s: botão '%s' com %s (>= 72x72)" % [tag, (b as Button).text, str(m)])
		var frame: Node = null
		for c in _nodes(h):  # a coluna do Kit.frame fica dentro do MarginContainer
			if c is VBoxContainer:
				frame = c
				break
		if frame == null:
			ok(false, "%s: sem a coluna do Kit.frame" % tag)
		else:
			for c in frame.get_children():
				if c is Control and (c as Control).visible:
					var r: Rect2 = (c as Control).get_global_rect()
					if r.size.y <= 0.0:
						continue
					ok(r.position.x >= 17.5 and r.end.x <= 702.5 and r.end.y <= size.y - 17.5,
						"%s: '%s' fora da área segura %s" % [tag, c.name, str(r)])
		eq(h.continue_label.get_line_count(), 1, "%s: continue_label 1 linha" % tag)
		eq(h.daily_label.get_line_count(), 1, "%s: daily_label 1 linha" % tag)
		eq(h.infinite_label.get_line_count(), 1, "%s: infinite_label 1 linha" % tag)
		ok(h.news_label.get_line_count() <= 2, "%s: news_label <= 2 linhas" % tag)
		ok(h.msg_label.get_line_count() <= 2, "%s: msg_label <= 2 linhas" % tag)
		var hy: float = h.hero_row.size.y
		ok(hy >= 200.0, "%s: hero_row >= 200 (%s)" % [tag, str(hy)])
		hero.append(hy)
		_close(app)
	if hero.size() == 2:
		ok(hero[1] > hero[0], "hero_row maior em 720x1600 (%s > %s)" % [str(hero[1]), str(hero[0])])
	_end()


# ---------------------------------------------------------------- P51-16

func test_p51_16_nada_muda_fora_da_interface() -> void:
	_begin()
	# A parte de diff/goldens/hash é do revisor (ver cabeçalho). Aqui: o que dá para checar em código.
	ok(ResourceLoader.exists(CARD_TILE_PATH), "falta %s" % CARD_TILE_PATH)
	var gs := FileAccess.get_file_as_string("res://scripts/guardians_screen.gd")
	ok(gs.contains("CardTile"), "a Galeria passa a chamar CardTile.make")
	for gone in ["func _miniature(", "func _plain_portrait(", "func _silhouette("]:
		ok(not gs.contains(gone), "guardians_screen.gd ainda define %s" % gone)
	var home_src := FileAccess.get_file_as_string("res://scripts/ui/home_screen.gd")
	for banned in ["record_result", "ensure_open", "open_due_chapters", "profile.open_chapters", "spend_"]:
		ok(not home_src.contains(banned), "home_screen.gd usa '%s' (a Início só lê)" % banned)
	ok(home_src.contains("HomeData"), "home_screen.gd usa HomeData")
	ok(home_src.contains("TrailState") or FileAccess.get_file_as_string("res://scripts/main.gd").contains("TrailState"),
		"alguém chama TrailState.continue_target")
	_end()
