extends "res://tests/base_test.gd"
## Mapa em trilha (P52): docs/PROGRESSAO.md §23, casos P52-01..P52-13 (§23.14); textos em CARTOES §10.
## Escrito antes do código (TDD): trail_map.gd e trail_art.gd são carregados por `load()`, as funções
## novas de trail_state.gd são chamadas por nome (`_call`) e a API da tela (`app.trail`, `open_trail`,
## `trail_walk_from`) é verificada por `_api`, para o arquivo carregar e cada caso falhar com
## mensagem clara enquanto a implementação não existe.
##
## Fora deste arquivo (P52-12, revisor): `profile.gd`, `economy.gd`, `scripts/rules*.gd` sem diferença
## no diff; goldens e hash de `determinism` iguais. O caso "validador com um x mudado numa cópia" e
## "gen_mapa --check sai 1" precisam de um arquivo alterado em res://: ficam para o qa-runner (aqui só
## se confere o código-fonte do validador e `--check` com o arquivo certo, saída 0).

const Econ = preload("res://scripts/progress/economy.gd")
const Kit = preload("res://scripts/ui/ui_kit.gd")
const SettingsScript = preload("res://scripts/ui/settings.gd")
const UiDriver = preload("res://tools/ui_driver.gd")

const STATE_PATH := "res://scripts/map/trail_state.gd"
const MAP_PATH := "res://scripts/map/trail_map.gd"
const ART_PATH := "res://scripts/map/trail_art.gd"
const SCREEN_PATH := "res://scripts/ui/trail_screen.gd"
const MAP_JSON := "res://data/mapa.json"
const MANIFEST := "res://art/manifesto.json"

const PROFILE := "user://teste_trilha_perfil.cfg"
const SETTINGS := "user://teste_trilha_ajustes.cfg"
const LEGACY := "user://teste_trilha_sem_legado.cfg"
const TMP_MAP := "user://teste_trilha_mapa.json"
const DAY := "2027-01-04"
const UNFINISHED := "o teste não chegou ao fim (erro de execução)"

const SCREEN := Vector2i(720, 1280)
const TALL := Vector2i(720, 1600)

const MSG_BLOCKED := "Vença as fases anteriores para abrir."
const MSG_KEY := "Faltam 10 ★ em A Mata para abrir O Rio."

const TRAIL_PROPS := ["scroll", "world", "nodes", "banner_labels", "portals", "treino_btn",
	"sandbox_btn", "current_btn", "msg_label", "token", "token_id", "focus_id", "states",
	"portal_info", "map", "content_h", "walk", "walk_t", "walking", "trail_t"]
const TRAIL_METHODS := ["setup", "refresh", "apply_focus", "advance_trail", "skip_walk",
	"press_node", "press_portal", "go_current", "set_msg", "node_state", "chapter_locked",
	"node_center", "token_position"]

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
	for f in [PROFILE, SETTINGS, TMP_MAP]:
		_erase(f)


func _script(path: String) -> GDScript:
	if not ResourceLoader.exists(path):
		ok(false, "falta %s" % path)
		return null
	return load(path)


func _state() -> GDScript:
	return _script(STATE_PATH)


func _map() -> GDScript:
	return _script(MAP_PATH)


func _art() -> GDScript:
	return _script(ART_PATH)


## Chama uma função estática por nome; registra UMA falha clara se ela não existe.
func _call(s: GDScript, fname: String, args: Array) -> Variant:
	if s == null:
		return null
	var names: Array = s.get_script_method_list().map(func(m): return m["name"])
	if not names.has(fname):
		ok(false, "falta %s.%s()" % [s.resource_path.get_file(), fname])
		return null
	return s.callv(fname, args)


func _ns(levels: Array, p: Profile, launch := false, all_open := false) -> Dictionary:
	var r: Variant = _call(_state(), "node_states", [levels, p, launch, all_open])
	return r if r is Dictionary else {}


func _ps(levels: Array, p: Profile, launch := false, mins := [0, 0, 0, 0], all_open := false) -> Dictionary:
	var r: Variant = _call(_state(), "portal_states", [levels, p, launch, mins, all_open])
	return r if r is Dictionary else {}


func _tok(levels: Array, p: Profile, launch := false) -> String:
	return str(_call(_state(), "token_id", [levels, p, launch]))


func _fs(up: int, content: int, view: float, ratio := 0.62) -> int:
	var r: Variant = _call(_state(), "focus_scroll", [up, content, view, ratio])
	return int(r) if r != null else -1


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


func _nd(state: String, stars: int) -> Dictionary:
	return {"state": state, "stars": stars}


## P52-02(a): meio da Mata. c1-07 é a fase atual.
func _meio(levels: Array) -> Profile:
	var L := ["p01"]
	L.append_array(_ids(levels, 10, 17))
	var S := {"c1-01": 3, "c1-02": 1, "c1-03": 2, "c1-04": 3, "c1-05": 3, "c1-06": 2}
	return _prof(L, S)


## P52-03: A Mata inteira com 2 estrelas por fase (40 de 60).
func _portao(levels: Array, with_last := true) -> Profile:
	var L := ["p01"]
	L.append_array(_ids(levels, 10, 30))
	var mata := _ids(levels, 10, 30)
	if not with_last:
		mata.erase("c1-20")
	return _prof(L, _stars(mata, 2))


func _app(art := true, size := SCREEN, debug := false) -> Control:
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
	app.feature_check = func(_f): return false
	_tree().root.add_child(app)
	app.game.instant = true
	app.settings.arte = art
	app.settings.debug = debug
	app.apply_art()
	app.set_mode("progressao")
	return app


func _close(app: Control) -> void:
	app.get_parent().remove_child(app)
	app.free()
	Engine.time_scale = 1.0
	Kit.set_art(false)
	LevelLoader.launch_override = -1
	if _old_size != Vector2i.ZERO:
		_tree().root.size = _old_size
	_clean()


## API nova (main + trilha); registra UMA falha com tudo o que falta.
func _api(app: Control) -> bool:
	var missing: Array = []
	if not ("trail_walk_from" in app):
		missing.append("main.trail_walk_from")
	if not app.has_method("open_trail"):
		missing.append("main.open_trail()")
	if not ("trail" in app) or app.get("trail") == null:
		missing.append("main.trail")
	else:
		var t: Control = app.trail
		for p in TRAIL_PROPS:
			if not (p in t):
				missing.append("trail." + p)
		for m in TRAIL_METHODS:
			if not t.has_method(m):
				missing.append("trail." + m + "()")
	if not missing.is_empty():
		ok(false, "API do P52 ausente: %s" % ", ".join(missing))
		return false
	ok(true, "API do P52 presente")
	return true


func _set_profile(app: Control, L: Array, S: Dictionary) -> void:
	app.profile.liberadas = L.duplicate()
	app.profile.stars = S.duplicate()


## Mostra a trilha no tamanho `size`, com layout resolvido e foco aplicado.
func _show_trail(app: Control, size := SCREEN, focus := "") -> void:
	app.open_trail(focus)
	app.size = Vector2(size)
	app.trail.size = Vector2(size)
	_layout(app.trail, 14)
	app.trail.apply_focus()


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


func _nodes(root: Node, out: Array = []) -> Array:
	if root == null or root.is_queued_for_deletion():
		return out
	out.append(root)
	for c in root.get_children():
		_nodes(c, out)
	return out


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


func _all_texts(root: Node) -> Array:
	var out: Array = []
	for n in _shown(root):
		if n is Label:
			out.append((n as Label).text)
		elif n is Button:
			out.append((n as Button).text)
	return out


func _near(a: float, b: float, msg: String, tol := 0.001) -> void:
	checks += 1
	if absf(a - b) > tol:
		erros.append("%s (esperado %s, veio %s)" % [msg, str(b), str(a)])


func _bytes(path: String) -> PackedByteArray:
	return FileAccess.get_file_as_bytes(path)


func _write(path: String, text: String) -> void:
	var f := FileAccess.open(path, FileAccess.WRITE)
	f.store_string(text)
	f.close()


func _idx(app: Control, id: String) -> int:
	for i in app.levels.size():
		if str(app.levels[i]["id"]) == id:
			return i
	return -1


## Joga a fase pela interface e vence com a solução-exemplo (Poder 1). Devolve true se o
## resultado abriu.
func _win(app: Control, id: String) -> bool:
	app.play_level(_idx(app, id))
	if app.current != "game" or str(app.game.level.get("id", "")) != id:
		ok(false, "não abriu o jogo de %s (tela: %s)" % [id, app.current])
		return false
	UiDriver.place(app.game, Rules.solve(app.game.level, 1, 99, 1)["example"])
	app.game.resolve()
	ok(app.game.overlay.visible, "resultado aberto em %s" % id)
	return app.game.overlay.visible


## Derrota: resolve sem posicionar nada.
func _lose(app: Control, id: String) -> void:
	app.play_level(_idx(app, id))
	app.game.resolve()


# ---------------------------------------------------------------- P52-01

func test_p52_01_perfil_novo_estado_de_cada_no() -> void:
	_begin()
	LevelLoader.launch_override = 0
	var lv: Array = LevelLoader.load_game()
	eq(lv.size(), 70, "fases carregadas")
	var p := _prof(["p01", "c1-01"], {})
	var ns := _ns(lv, p)
	eq(ns.size(), 60, "60 nós (sem o Treino)")
	for id in ns:
		ok(not str(id).begins_with("p"), "nó do Treino na trilha: %s" % id)
	eq(ns.get("c1-01"), _nd("atual", 0), "c1-01 atual")
	for id in _ids(lv, 11, 70):
		eq(ns.get(id), _nd("bloqueada", 0), "%s bloqueada" % id)
	eq(_tok(lv, p), "c1-01", "token em c1-01")
	var ps := _ps(lv, p)
	eq(str((ps.get(1, {}) as Dictionary).get("state", "")), "fechado", "portal 1 fechado")
	eq(str((ps.get(2, {}) as Dictionary).get("state", "")), "fechado", "portal 2 fechado")
	var p3: Dictionary = ps.get(3, {})
	eq(str(p3.get("state", "")), "fim", "portal 3 é o fim")
	eq(p3.get("done"), false, "portal 3 sem vitória")
	# lançamento
	var nl := _ns(lv, p, true)
	eq(nl.size(), 40, "lançamento: 40 nós")
	for id in nl:
		ok(not str(id).begins_with("c3-"), "O Interior no lançamento: %s" % id)
	eq(str((_ps(lv, p, true).get(2, {}) as Dictionary).get("state", "")), "em_breve", "portal 2 em_breve")
	eq(_ns(lv, p), _ns(lv, p), "determinístico")
	for path in [STATE_PATH, MAP_PATH]:
		if not ResourceLoader.exists(path):
			ok(false, "falta %s" % path)
			continue
		var src := FileAccess.get_file_as_string(path)
		for banned in ["Time.", "randi", "randf"]:
			ok(not src.contains(banned), "%s usa '%s'" % [path, banned])
	LevelLoader.launch_override = -1
	_end()


# ---------------------------------------------------------------- P52-02

func test_p52_02_meio_do_capitulo_estrelas_e_aberta() -> void:
	_begin()
	LevelLoader.launch_override = 0
	var lv: Array = LevelLoader.load_game()
	var ns := _ns(lv, _meio(lv))
	var S := {"c1-01": 3, "c1-02": 1, "c1-03": 2, "c1-04": 3, "c1-05": 3, "c1-06": 2}
	for id in S:
		eq(ns.get(id), _nd("vencida", S[id]), "(a) %s vencida" % id)
	eq(ns.get("c1-07"), _nd("atual", 0), "(a) c1-07 atual")
	eq(ns.get("c1-08"), _nd("bloqueada", 0), "(a) c1-08 bloqueada")
	eq(_call(_state(), "marco_stars", [lv, _meio(lv), "c1-05"]), [12, 15], "(a) marco c1-05")
	# (b)
	var L_b := ["p01"]
	L_b.append_array(_ids(lv, 10, 15))
	var nb := _ns(lv, _prof(L_b, {"c1-01": 3, "c1-02": 3, "c1-04": 2}))
	eq(nb.get("c1-03"), _nd("atual", 0), "(b) c1-03 atual")
	eq(nb.get("c1-04"), _nd("vencida", 2), "(b) c1-04 vencida 2")
	eq(nb.get("c1-05"), _nd("aberta", 0), "(b) c1-05 aberta")
	# (c) all_open
	var nc := _ns(lv, _meio(lv), false, true)
	for id in _ids(lv, 17, 70):
		eq(nc.get(id), _nd("aberta", 0), "(c) %s aberta" % id)
	eq(nc.get("c1-07"), _nd("atual", 0), "(c) c1-07 ainda atual")
	eq(_tok(lv, _meio(lv)), "c1-07", "(c) token")
	# (d) o Treino não muda nada
	var pd := _meio(lv)
	_stars(_ids(lv, 0, 10), 3, pd.stars)
	eq(_ns(lv, pd), ns, "(d) 3 estrelas no Treino: idêntico")
	LevelLoader.launch_override = -1
	_end()


# ---------------------------------------------------------------- P52-03

func test_p52_03_portao_da_chave_de_estrelas() -> void:
	_begin()
	LevelLoader.launch_override = 0
	var lv: Array = LevelLoader.load_game()
	var mins := [0, 0, 50, 0]
	var p := _portao(lv)
	var ps := _ps(lv, p, false, mins)
	eq(ps.get(1), {"state": "chave", "have": 40, "need": 50, "done": true}, "portal 1 preso pela chave")
	eq(_tok(lv, p), "c1-20", "token ao pé do portal")
	var ns := _ns(lv, p)
	for id in ns:
		ok(str((ns[id] as Dictionary)["state"]) != "atual", "nenhum nó atual (%s)" % id)
	eq(str((ns.get("c2-01", {}) as Dictionary).get("state", "")), "bloqueada", "c2-01 bloqueada")
	# Teste/Debug: nada fechado
	eq(str((_ps(lv, p, false, mins, true).get(1, {}) as Dictionary).get("state", "")), "aberto", "all_open: portal aberto")
	eq(str((_ns(lv, p, false, true).get("c2-01", {}) as Dictionary).get("state", "")), "aberta", "all_open: c2-01 aberta")
	# 19 fases: portal fechado
	var p19 := _portao(lv, false)
	eq(str((_ps(lv, p19, false, mins).get(1, {}) as Dictionary).get("state", "")), "fechado", "19 fases: portal fechado")
	# tela
	var app := _app()
	if not _api(app):
		_close(app)
		_end()
		return
	app.min_stars = mins
	_set_profile(app, p.liberadas, p.stars)
	_show_trail(app)
	var t: Control = app.trail
	eq(t.banner_labels[2].text, "Cap. 2 · O Rio\n★ 40/50 para abrir", "faixa do capítulo 2")
	ok(t.chapter_locked(2), "capítulo 2 fechado")
	ok(_all_texts(t.portals[1]).has("★ 40/50"), "placa do portal 1: %s" % str(_all_texts(t.portals[1])))
	t.press_portal(1)
	eq(t.msg_label.text, MSG_KEY, "toque no portal")
	t.set_msg("")
	t.press_node("c2-05")
	eq(t.msg_label.text, MSG_KEY, "toque em c2-05")
	eq(app.current, "trail", "fica na trilha")
	ok(not app.profile.liberadas.has("c2-01"), "c2-01 não abriu")
	# 19 fases
	_set_profile(app, p19.liberadas, p19.stars)
	_show_trail(app)
	app.trail.press_portal(1)
	eq(app.trail.msg_label.text, MSG_BLOCKED, "portal fechado: vença as anteriores")
	# chave zerada: abre
	_set_profile(app, p.liberadas, p.stars)
	app.min_stars = [0, 0, 0, 0]
	app.open_due_chapters()
	_show_trail(app)
	eq(str((app.trail.portal_info[1] as Dictionary).get("state", "")), "aberto", "portal aberto com chave 0")
	ok(_all_texts(app.trail.portals[1]).has("A mata está a salvo!"), "placa: A mata está a salvo!")
	eq(app.trail.node_state("c2-01"), "atual", "c2-01 atual")
	# Teste com o perfil do portão
	app.min_stars = mins
	_set_profile(app, p.liberadas, p.stars)
	app.set_mode("teste")
	_show_trail(app)
	eq(str((app.trail.portal_info[1] as Dictionary).get("state", "")), "aberto", "Teste: portal aberto")
	eq(app.trail.node_state("c2-01"), "aberta", "Teste: c2-01 aberta")
	_close(app)
	_end()


# ---------------------------------------------------------------- P52-04

func test_p52_04_o_token_anda_depois_de_vitoria_nova() -> void:
	_begin()
	LevelLoader.launch_override = 0
	var app := _app()
	if not _api(app):
		_close(app)
		_end()
		return
	var p := _meio(app.levels)
	_set_profile(app, p.liberadas, p.stars)
	_show_trail(app)
	var t: Control = app.trail
	t.nodes["c1-07"].pressed.emit()
	eq(app.current, "game", "tocar o nó atual abre o jogo")
	eq(str(app.game.level.get("id", "")), "c1-07", "fase c1-07")
	ok(_win(app, "c1-07"), "venceu")
	eq(app.trail_walk_from, "c1-07", "marca da caminhada")
	app.go_back()
	eq(app.current, "trail", "Voltar do jogo vai para a trilha")
	t = app.trail
	ok(t.walking, "caminhando")
	eq(t.walk, {"walk": true, "from": "c1-07", "to": "c1-08", "portal": false}, "plano")
	eq(app.trail_walk_from, "", "marca consumida")
	t.advance_trail(0.4)
	var a: Vector2 = t.node_center("c1-07")
	var b: Vector2 = t.node_center("c1-08")
	var pos: Vector2 = t.token_position()
	ok(pos.y < a.y - 24.0 + 1.0 and pos.y > b.y - 24.0 - 14.0 - 1.0 and pos != a and pos != b,
		"token entre os dois nós (%s entre %s e %s)" % [str(pos), str(a), str(b)])
	t.advance_trail(0.5)
	ok(not t.walking, "terminou")
	eq(t.token_id, "c1-08", "token em c1-08")
	eq(t.node_state("c1-08"), "atual", "c1-08 atual")
	app.open_home()
	app.open_trail()
	ok(not app.trail.walking, "reabrir não repete a caminhada")
	# caminhada pendente: qualquer toque pula
	app.trail_walk_from = "c1-07"
	app.open_trail()
	ok(app.trail.walking, "caminhada de novo (marca posta à mão)")
	app.trail.press_node("c1-01")
	ok(not app.trail.walking, "o toque pulou a caminhada")
	eq(app.trail.token_id, "c1-08", "token no fim")
	eq(app.current, "trail", "o toque só pulou")
	_close(app)
	_end()


# ---------------------------------------------------------------- P52-05

func test_p52_05_o_token_nao_anda_ao_rejogar_nem_fora_da_campanha() -> void:
	_begin()
	LevelLoader.launch_override = 0
	var lv: Array = LevelLoader.load_game()
	var wp := func(from: String, to: String) -> Dictionary:
		var r: Variant = _call(_state(), "walk_plan", [lv, false, from, to])
		return r if r is Dictionary else {}
	eq(wp.call("c1-07", "c1-08"), {"walk": true, "from": "c1-07", "to": "c1-08", "portal": false}, "puro: vitória nova")
	eq(wp.call("c1-05", "c1-08").get("walk"), false, "puro: pulo de fases")
	eq(wp.call("", "c1-08").get("walk"), false, "puro: sem marca")
	eq(wp.call("p10", "c1-01").get("walk"), false, "puro: Treino")
	eq(wp.call("c1-20", "c2-01"), {"walk": true, "from": "c1-20", "to": "c2-01", "portal": true}, "puro: portal")
	var app := _app()
	if not _api(app):
		_close(app)
		_end()
		return
	var meio := _meio(app.levels)
	# rejogar c1-03 (vence com a solução mínima: 3 estrelas)
	_set_profile(app, meio.liberadas, meio.stars)
	ok(_win(app, "c1-03"), "rejogou c1-03")
	eq(app.trail_walk_from, "", "rejogar não marca")
	eq(int(app.profile.stars.get("c1-03", 0)), 3, "c1-03 com 3 estrelas")
	app.go_back()
	ok(not app.trail.walking, "rejogar: sem caminhada")
	eq(app.trail.token_id, "c1-07", "rejogar: token em c1-07")
	# derrota em c1-07
	_set_profile(app, meio.liberadas, meio.stars)
	_lose(app, "c1-07")
	eq(app.trail_walk_from, "", "derrota não marca")
	# vitória nova em c1-07 no Teste
	app.go_back()
	_set_profile(app, meio.liberadas, meio.stars)
	app.set_mode("teste")
	_win(app, "c1-07")
	eq(app.trail_walk_from, "", "Teste não marca")
	app.set_mode("progressao")
	# vitória nova no Treino
	var L := meio.liberadas.duplicate()
	L.append("p02")
	_set_profile(app, L, meio.stars)
	_win(app, "p02")
	eq(app.trail_walk_from, "", "Treino não marca")
	# Desafio do Dia
	app.open_daily()
	if app.current == "game":
		UiDriver.place(app.game, Rules.solve(app.game.level, 1, 99, 1)["example"])
		app.game.resolve()
	else:
		ok(false, "o Desafio não abriu (tela: %s)" % app.current)
	eq(app.trail_walk_from, "", "Desafio não marca")
	# Infinito
	app.open_home()
	_set_profile(app, _ids(app.levels, 0, 70), _stars(_ids(app.levels, 0, 70), 1))
	app.open_infinite()
	if app.current == "game":
		UiDriver.place(app.game, Rules.solve(app.game.level, 1, 99, 1)["example"])
		app.game.resolve()
	else:
		ok(false, "o Infinito não abriu (tela: %s)" % app.current)
	eq(app.trail_walk_from, "", "Infinito não marca")
	_close(app)
	_end()


# ---------------------------------------------------------------- P52-06

func _fim_da_mata(app: Control) -> void:
	var L := ["p01"]
	L.append_array(_ids(app.levels, 10, 30))
	var S := _stars(_ids(app.levels, 10, 29), 1)
	_set_profile(app, L, S)


func test_p52_06_transicao_de_capitulo() -> void:
	_begin()
	LevelLoader.launch_override = 0
	var app := _app()
	if not _api(app):
		_close(app)
		_end()
		return
	_fim_da_mata(app)
	_show_trail(app)
	ok(_win(app, "c1-20"), "venceu c1-20")
	ok(app.profile.liberadas.has("c2-01"), "c2-01 aberta")
	eq(app.trail_walk_from, "c1-20", "marca")
	app.go_back()
	var t: Control = app.trail
	t.size = Vector2(SCREEN)
	_layout(t, 14)
	t.apply_focus()
	ok(t.walking, "caminhando")
	eq(t.walk.get("portal"), true, "passa pelo portal")
	var esperado := _fs((3280 + 3850) / 2, int(t.content_h), t.scroll.size.y, 0.5)
	_near(float(t.scroll.scroll_vertical), float(esperado), "foco no meio da caminhada", 2.0)
	t.advance_trail(0.6)
	var pos: Vector2 = t.token_position()
	var centro := Vector2(360.0 * t.world.size.x / 720.0, float(t.content_h) - 3480.0)
	_near(pos.x, centro.x, "token no centro do portal (x)", 1.0)
	# em T/2 o pulinho está no máximo (HOP_H = 14): o y fica até 14 acima do centro
	ok(pos.y <= centro.y + 1.0 and pos.y >= centro.y - 14.0 - 1.0, "token no portal (y %s ~ %s)" % [str(pos.y), str(centro.y)])
	t.advance_trail(0.6)
	ok(not t.walking, "terminou")
	eq(t.token_id, "c2-01", "token em c2-01")
	t.advance_trail(0.15)
	ok(t.nodes["c2-01"].scale.x > 1.0, "pop em c2-01")
	ok(t.banner_labels[2].scale.x > 1.0, "pop na faixa 2")
	t.advance_trail(0.2)
	_near(t.nodes["c2-01"].scale.x, 1.0, "escala volta a 1")
	ok(_all_texts(t.portals[1]).has("A mata está a salvo!"), "placa do portal 1")
	eq(t.banner_labels[2].text, "Cap. 2 · O Rio\n0/20 fases · 0/60 ★", "faixa 2")
	# de novo, pulando
	var L2 := ["p01"]
	L2.append_array(_ids(app.levels, 10, 31))   # c1-01..c1-20 + c2-01
	_set_profile(app, L2, _stars(_ids(app.levels, 10, 30), 1))   # 1★ em c1-01..c1-20
	app.trail_walk_from = "c1-20"
	app.open_trail()
	ok(app.trail.walking, "caminhada outra vez")
	eq(app.trail.walk, {"walk": true, "from": "c1-20", "to": "c2-01", "portal": true}, "caminhada outra vez: plano")
	app.trail.press_node("c1-01")
	eq(app.trail.token_id, "c2-01", "pulou: token em c2-01")
	_near(app.trail.nodes["c2-01"].scale.x, 1.0, "pulou: sem pop")
	ok(not app.trail.walking, "pulou: não está caminhando")
	eq(app.current, "trail", "pulou: não abriu fase")
	_near(app.trail.banner_labels[2].scale.x, 1.0, "pulou: faixa sem pop")
	_close(app)
	_end()


# ---------------------------------------------------------------- P52-07

func test_p52_07_rolagem_inicial_pura() -> void:
	_begin()
	eq(_fs(430, 10540, 1100.0), 9428, "c1-01 em vista de 1100")
	eq(_fs(10120, 10540, 1100.0), 0, "topo: 0")
	eq(_fs(430, 10540, 1000.0), 9490, "vista de 1000")
	eq(_fs(430, 900, 1100.0), 0, "mundo menor que a vista")
	var fa: Variant = _call(_state(), "far_from_view", [430, 10540, 0.0, 1100.0])
	eq(fa, true, "far_from_view: longe")
	eq(_call(_state(), "far_from_view", [430, 10540, 9428.0, 1100.0]), false, "far_from_view: perto")
	_end()


func _scroll_checks(app: Control, id: String, tag: String) -> void:
	var t: Control = app.trail
	var vh: float = t.scroll.size.y
	var up := {"c1-01": 430, "c1-07": 430 + 150 * 6 + 0}
	if up.has(id):
		eq(t.scroll.scroll_vertical, _fs(int(up[id]), int(t.content_h), vh), "%s: scroll_vertical" % tag)
	var y: float = t.node_center(id).y - float(t.scroll.scroll_vertical)
	if up.has(id):
		_near(y, maxf(0.62 * vh, vh - float(up[id])), "%s: %s a 62%% da vista (ou a up px do pé, na ponta de baixo)" % [tag, id], 2.0)


func test_p52_07_rolagem_inicial_e_fase_atual_na_tela() -> void:
	_begin()
	LevelLoader.launch_override = 0
	for size in [SCREEN, TALL]:
		var tag := "%dx%d" % [size.x, size.y]
		var app := _app(true, size)
		if not _api(app):
			_close(app)
			_end()
			return
		# perfil novo
		_show_trail(app, size)
		var t: Control = app.trail
		_scroll_checks(app, "c1-01", tag + " novo")
		ok(t.scroll.get_global_rect().intersects(t.treino_btn.get_global_rect()), "%s: Treino na vista" % tag)
		ok(not t.current_btn.visible, "%s: Fase atual invisível no começo" % tag)
		# meio da Mata
		var p := _meio(app.levels)
		_set_profile(app, p.liberadas, p.stars)
		_show_trail(app, size)
		t = app.trail
		_scroll_checks(app, "c1-07", tag + " meio")
		ok(not t.current_btn.visible, "%s: Fase atual invisível perto" % tag)
		t.scroll.scroll_vertical = 0
		ok(t.current_btn.visible, "%s: Fase atual visível longe" % tag)
		t.go_current()
		ok(not t.current_btn.visible, "%s: Fase atual some" % tag)
		_scroll_checks(app, "c1-07", tag + " go_current")
		# tudo vencido
		var todas := _ids(app.levels, 0, 70)
		_set_profile(app, todas, _stars(todas, 1))
		_show_trail(app, size)
		eq(app.trail.token_id, "c3-20", "%s: token em c3-20" % tag)
		eq(app.trail.scroll.scroll_vertical, 0, "%s: rolagem 0 no topo" % tag)
		# voltar do jogo de c1-03
		_set_profile(app, p.liberadas, p.stars)
		_show_trail(app, size)
		app.play_level(_idx(app, "c1-03"))
		app.go_back()
		eq(app.current, "trail", "%s: Voltar do jogo" % tag)
		eq(app.trail.focus_id, "c1-03", "%s: foco em c1-03" % tag)
		_close(app)
	_end()


# ---------------------------------------------------------------- P52-08

func test_p52_08_mapa_json_cobre_todas_as_fases() -> void:
	_begin()
	LevelLoader.launch_override = 0
	var lv: Array = LevelLoader.load_game()
	var m := _map()
	if m == null:
		LevelLoader.launch_override = -1
		_end()
		return
	var data: Variant = _call(m, "build", [lv])
	if not (data is Dictionary):
		LevelLoader.launch_override = -1
		_end()
		return
	var texto := str(_call(m, "to_text", [data]))
	ok(FileAccess.file_exists(MAP_JSON), "data/mapa.json existe")
	var arquivo := FileAccess.get_file_as_string(MAP_JSON)
	eq(arquivo, texto, "arquivo igual a to_text(build(load_game()))")
	eq(str(_call(m, "to_text", [_call(m, "build", [lv])])), texto, "gerar duas vezes: mesmos bytes")
	var parsed: Variant = JSON.parse_string(arquivo)
	ok(parsed is Dictionary and int((parsed as Dictionary).get("format", 0)) == 1, "format 1")
	eq(int((data as Dictionary).get("top_pad", 0)), 220, "top_pad")
	_cobre(data, _ids(lv, 0, 70), "70 fases")
	_geometria(data)
	eq(_call(m, "content_height", [data, 3]), 10540, "content_height completo")
	eq(_call(m, "content_height", [data, 2]), 7120, "content_height do lançamento")
	# build do lançamento: 50 fases
	LevelLoader.launch_override = 1
	var lv50: Array = LevelLoader.load_game()
	eq(lv50.size(), 50, "lançamento: 50 fases")
	var d50: Variant = _call(m, "build", [lv50])
	if d50 is Dictionary:
		_cobre(d50, _ids(lv50, 0, 50), "50 fases")
	LevelLoader.launch_override = 0
	# load_map nunca trava e cai para build(levels)
	var esperado: Variant = _call(m, "build", [lv])
	_write(TMP_MAP, "{")
	eq(_call(m, "load_map", [TMP_MAP, lv]), esperado, "JSON quebrado: build")
	eq(_call(m, "load_map", ["user://nao_existe_trilha.json", lv]), esperado, "ausente: build")
	var f2: Variant = JSON.parse_string(arquivo)
	if f2 is Dictionary:
		(f2 as Dictionary)["format"] = 2
		_write(TMP_MAP, JSON.stringify(f2))
		eq(_call(m, "load_map", [TMP_MAP, lv]), esperado, "format 2: build")
		(f2 as Dictionary)["format"] = 1
		var chs: Array = (f2 as Dictionary)["chapters"]
		var nodes: Array = (chs[0] as Dictionary)["nodes"]
		(nodes[0] as Dictionary)["id"] = "c9-99"
		_write(TMP_MAP, JSON.stringify(f2))
		eq(_call(m, "load_map", [TMP_MAP, lv]), esperado, "id trocado: build")
	# ferramentas
	var gen := FileAccess.get_file_as_string("res://tools/godot.sh")
	ok(gen.contains("mapa) ") and gen.contains("gen_mapa.gd"), "godot.sh tem o comando mapa")
	ok(FileAccess.file_exists("res://tools/gen_mapa.gd"), "falta tools/gen_mapa.gd")
	var val := FileAccess.get_file_as_string("res://tools/validate_levels.gd")
	ok(val.contains("data/mapa.json: desatualizado; rode bash tools/godot.sh mapa"), "validador: mensagem desatualizado")
	ok(val.contains("data/mapa.json: não existe; rode bash tools/godot.sh mapa"), "validador: mensagem ausente")
	if FileAccess.file_exists("res://tools/gen_mapa.gd"):
		var out: Array = []
		var code := OS.execute(OS.get_executable_path(), ["--headless", "--path",
			ProjectSettings.globalize_path("res://"), "--script", "res://tools/gen_mapa.gd", "--", "--check"], out)
		eq(code, 0, "gen_mapa --check com o arquivo certo sai 0")
	LevelLoader.launch_override = -1
	_end()


## Cada id de `levels` aparece uma vez (p* no Treino, os outros nos nós) e nada além.
func _cobre(data: Dictionary, ids: Array, tag: String) -> void:
	var visto: Array = []
	var tr: Dictionary = data.get("training", {})
	visto.append_array(tr.get("ids", []))
	for ch in data.get("chapters", []):
		for n in (ch as Dictionary).get("nodes", []):
			visto.append(str((n as Dictionary)["id"]))
	var a := visto.duplicate()
	var b := ids.duplicate()
	a.sort()
	b.sort()
	eq(a, b, "%s: cada id uma vez e nada além" % tag)
	eq(visto.size(), ids.size(), "%s: sem repetição" % tag)


func _geometria(data: Dictionary) -> void:
	var chs: Array = data.get("chapters", [])
	if chs.size() != 3:
		ok(false, "3 capítulos no mapa (veio %d)" % chs.size())
		return
	var n1: Array = (chs[0] as Dictionary)["nodes"]
	eq((n1[0] as Dictionary)["x"], 360, "c1-01 x")
	eq((n1[0] as Dictionary)["up"], 430, "c1-01 up")
	eq((n1[2] as Dictionary)["x"], 530, "c1-03 x")
	eq((n1[2] as Dictionary)["up"], 730, "c1-03 up")
	eq((n1[4] as Dictionary)["kind"], "marco", "c1-05 marco")
	eq((n1[19] as Dictionary)["kind"], "prova", "c1-20 prova")
	eq((n1[19] as Dictionary)["x"], 480, "c1-20 x")
	eq((n1[19] as Dictionary)["up"], 3280, "c1-20 up")
	eq(((chs[0] as Dictionary)["portal"] as Dictionary)["up"], 3480, "portal 1")
	var n2: Array = (chs[1] as Dictionary)["nodes"]
	eq((n2[0] as Dictionary)["x"], 360, "c2-01 x")
	eq((n2[0] as Dictionary)["up"], 3850, "c2-01 up")
	var n3: Array = (chs[2] as Dictionary)["nodes"]
	eq((n3[19] as Dictionary)["up"], 10120, "c3-20 up")
	var todos: Array = []
	for ch in chs:
		todos.append_array((ch as Dictionary)["nodes"])
	for i in todos.size():
		var x := int((todos[i] as Dictionary)["x"])
		ok(x >= 190 and x <= 530, "x fora de 190-530: %d" % x)
		if i > 0:
			var a := Vector2(float((todos[i - 1] as Dictionary)["x"]), float((todos[i - 1] as Dictionary)["up"]))
			var b := Vector2(float((todos[i] as Dictionary)["x"]), float((todos[i] as Dictionary)["up"]))
			ok(a.distance_to(b) >= 150.0, "nós seguidos a menos de 150 px (%d)" % i)


# ---------------------------------------------------------------- P52-09

func test_p52_09_lancamento_esconde_o_interior() -> void:
	_begin()
	LevelLoader.launch_override = 1
	var lv: Array = LevelLoader.load_game()
	var L := _ids(lv, 10, 50)
	L.append("c3-01")
	var S := _stars(_ids(lv, 10, 50), 2)
	var p := _prof(L, S)
	var ns := _ns(lv, p, true)
	eq(ns.size(), 40, "40 nós")
	eq(_tok(lv, p, true), "c2-20", "token em c2-20")
	var p2: Dictionary = _ps(lv, p, true).get(2, {})
	eq(str(p2.get("state", "")), "em_breve", "portal 2 em_breve")
	eq(p2.get("done"), true, "portal 2 com done")
	var app := _app()
	if not _api(app):
		_close(app)
		_end()
		return
	_set_profile(app, L, S)
	_show_trail(app)
	var t: Control = app.trail
	ok(_all_texts(t.portals[2]).has("O rio está a salvo!\nEm breve."), "placa: %s" % str(_all_texts(t.portals[2])))
	t.set_msg("")
	t.press_portal(2)
	eq(t.msg_label.text, "", "toque no portal em breve não faz nada")
	eq(int(t.content_h), 7120, "content_h do lançamento")
	for txt in _all_texts(t):
		ok(not str(txt).contains("Interior"), "texto cita O Interior: '%s'" % txt)
	for id in t.nodes:
		ok(not str(id).begins_with("c3-"), "nó de O Interior: %s" % id)
	# sem c2-20 vencida
	var S2 := S.duplicate()
	S2.erase("c2-20")
	_set_profile(app, L, S2)
	_show_trail(app)
	ok(_all_texts(app.trail.portals[2]).has("Em breve."), "placa sem vitória: %s" % str(_all_texts(app.trail.portals[2])))
	_close(app)
	_end()


# ---------------------------------------------------------------- P52-10

func test_p52_10_treino_fora_da_trilha() -> void:
	_begin()
	LevelLoader.launch_override = 0
	var app := _app()
	if not _api(app):
		_close(app)
		_end()
		return
	_show_trail(app)
	var t: Control = app.trail
	eq(t.treino_btn.text, "Treino\n0/10 fases · 0/30 ★", "texto do Treino")
	ok(not t.treino_btn.disabled, "Treino ativo")
	t.treino_btn.pressed.emit()
	eq(app.current, "levels", "tocar abre a lista")
	eq(app.level_list.title_label.text, "Treino", "título")
	app.play_level(0)
	eq(app.current, "game", "jogando p01")
	app.go_back()
	eq(app.current, "levels", "Voltar do jogo do Treino: lista")
	app.go_back()
	eq(app.current, "trail", "Voltar da lista: trilha")
	# resultado do Treino
	_win(app, "p01")
	eq(app.game.list_btn.text, "Lista de fases", "resultado do Treino")
	# Treino em 3 estrelas não muda nada
	var meio := _meio(app.levels)
	_set_profile(app, meio.liberadas, meio.stars)
	_show_trail(app)
	var antes_estados: Dictionary = app.trail.states.duplicate(true)
	var antes_token: String = app.trail.token_id
	var antes_fase_atual: bool = app.trail.current_btn.visible
	var L := meio.liberadas.duplicate()
	L.append_array(_ids(app.levels, 0, 10))
	_set_profile(app, L, _stars(_ids(app.levels, 0, 10), 3, meio.stars.duplicate()))
	_show_trail(app)
	eq(app.trail.treino_btn.text, "Treino\n10/10 fases · 30/30 ★", "Treino completo")
	eq(app.trail.states, antes_estados, "estados iguais")
	eq(app.trail.token_id, antes_token, "token igual")
	eq(app.trail.current_btn.visible, antes_fase_atual, "Fase atual igual")
	_close(app)
	_end()


# ---------------------------------------------------------------- P52-11

func test_p52_11_navegacao_e_textos() -> void:
	_begin()
	LevelLoader.launch_override = 0
	var app := _app()
	if not _api(app):
		_close(app)
		_end()
		return
	app.home.play_btn.pressed.emit()
	eq(app.current, "trail", "Jogar abre a trilha")
	app.go_back()
	eq(app.current, "home", "Voltar da trilha: Início")
	app.open_chapters()
	eq(app.current, "trail", "open_chapters() abre a trilha")
	app.trail.nodes["c1-01"].pressed.emit()
	eq(app.current, "game", "tocar o nó atual")
	eq(str(app.game.level.get("id", "")), "c1-01", "c1-01")
	_win(app, "c1-01")
	eq(app.game.list_btn.text, "Trilha", "botão do resultado")
	app.go_back()
	eq(app.current, "trail", "Voltar do resultado: trilha")
	app.trail.press_node("c1-05")
	eq(app.current, "trail", "nó bloqueado fica na trilha")
	eq(app.trail.msg_label.text, MSG_BLOCKED, "mensagem do nó bloqueado")
	app.open_levels(2)
	eq(app.current, "trail", "open_levels(2) cai na trilha")
	eq(app.trail.focus_id, "c2-01", "foco em c2-01")
	# sandbox
	_show_trail(app)
	ok(not app.trail.sandbox_btn.visible, "sem Debug: Sandbox invisível")
	app.settings.debug = true
	_show_trail(app)
	ok(app.trail.sandbox_btn.visible, "Debug: Sandbox visível")
	app.trail.sandbox_btn.pressed.emit()
	eq(app.current, "levels", "Sandbox abre a lista")
	app.go_back()
	eq(app.current, "trail", "Voltar da lista do Sandbox: trilha")
	app.settings.debug = false
	# Teste
	app.set_mode("teste")
	_show_trail(app)
	app.trail.nodes["c2-05"].pressed.emit()
	eq(app.current, "game", "Teste: c2-05 abre")
	eq(str(app.game.level.get("id", "")), "c2-05", "c2-05")
	app.set_mode("progressao")
	_close(app)
	# alvos de toque
	for size in [SCREEN, TALL]:
		var a2 := _app(true, size)
		if not _api(a2):
			_close(a2)
			_end()
			return
		_show_trail(a2, size)
		for b in _buttons(a2.trail):
			var m: Vector2 = (b as Button).get_combined_minimum_size()
			ok(m.x >= 72 and m.y >= 72, "%s: botão '%s' com %s (>= 72x72)" % [str(size), (b as Button).text, str(m)])
		for id in a2.trail.nodes:
			var nm: Vector2 = (a2.trail.nodes[id] as Button).get_combined_minimum_size()
			ok(nm.x >= 104 and nm.y >= 104, "%s: nó %s com %s (>= 104x104)" % [str(size), id, str(nm)])
		_close(a2)
	_end()


# ---------------------------------------------------------------- P52-12

func test_p52_12_perfil_intacto() -> void:
	_begin()
	LevelLoader.launch_override = 0
	eq(Econ.FORMAT_VERSION, 5, "FORMAT_VERSION igual")
	var src := FileAccess.get_file_as_string(SCREEN_PATH)
	ok(ResourceLoader.exists(SCREEN_PATH), "falta %s" % SCREEN_PATH)
	for banned in ["record_result", "ensure_open", "open_chapters(", "spend_", ".save("]:
		ok(not src.contains(banned), "trail_screen.gd usa '%s' (a trilha só lê)" % banned)
	for mode in ["progressao", "teste", "debug"]:
		var app := _app(true, SCREEN, mode == "debug")
		if not _api(app):
			_close(app)
			_end()
			return
		app.set_mode("teste" if mode == "teste" else "progressao")
		app.settings.debug = mode == "debug"
		var meio := _meio(app.levels)
		_set_profile(app, meio.liberadas, meio.stars)
		app.save()
		var dict_antes: Dictionary = app.profile.to_dict()
		var bytes_antes := _bytes(PROFILE)
		var cfg := ConfigFile.new()
		cfg.load(PROFILE)
		var chaves_antes: Array = []
		for s in cfg.get_sections():
			for k in cfg.get_section_keys(s):
				chaves_antes.append("%s/%s" % [s, k])
		app.open_trail()
		app.trail_walk_from = "c1-07"
		app.trail.refresh()
		app.trail.advance_trail(2.0)
		app.trail.go_current()
		app.trail.press_node("c1-20")
		app.trail.press_portal(1)
		app.trail.refresh()
		eq(app.profile.to_dict(), dict_antes, "%s: to_dict igual" % mode)
		eq(_bytes(PROFILE), bytes_antes, "%s: perfil.cfg igual" % mode)
		var cfg2 := ConfigFile.new()
		cfg2.load(PROFILE)
		var chaves_depois: Array = []
		for s in cfg2.get_sections():
			for k in cfg2.get_section_keys(s):
				chaves_depois.append("%s/%s" % [s, k])
		eq(chaves_depois, chaves_antes, "%s: nenhuma chave nova" % mode)
		_close(app)
	_end()


# ---------------------------------------------------------------- P52-13

func _find_entry(node: Variant, id: String) -> Dictionary:
	if node is Dictionary:
		if str((node as Dictionary).get("id", "")) == id and (node as Dictionary).has("status"):
			return node
		for k in node:
			var r := _find_entry(node[k], id)
			if not r.is_empty():
				return r
	elif node is Array:
		for e in node:
			var r2 := _find_entry(e, id)
			if not r2.is_empty():
				return r2
	return {}


func _textures(root: Node) -> Array:
	var out: Array = []
	for n in _nodes(root):
		var tex: Texture2D = null
		var entry := {"node": n, "path": "", "flip": false}
		if n is TextureRect:
			tex = (n as TextureRect).texture
			entry["flip"] = (n as TextureRect).flip_h
		elif n is Line2D:
			tex = (n as Line2D).texture
		if tex == null:
			continue
		if tex is AtlasTexture and (tex as AtlasTexture).atlas != null:
			entry["path"] = (tex as AtlasTexture).atlas.resource_path
		else:
			entry["path"] = tex.resource_path
		out.append(entry)
	return out


func test_p52_13_so_arte_aprovada() -> void:
	_begin()
	LevelLoader.launch_override = 0
	var ta := _art()
	if ta == null:
		LevelLoader.launch_override = -1
		_end()
		return
	var slots: Dictionary = ta.get("SLOTS") if "SLOTS" in ta else {}
	ok(not slots.is_empty(), "TrailArt.SLOTS existe")
	var aprovadas: Array = []
	var proibidos: Array = []
	var manifesto: Variant = JSON.parse_string(FileAccess.get_file_as_string(MANIFEST))
	for slot in slots:
		var row: Dictionary = slots[slot]
		var status := ""
		if str(row.get("manifest", "")) != "":
			status = str(_find_entry(manifesto, str(row["manifest"])).get("status", ""))
		if row.get("approved", false):
			aprovadas.append(slot)
			eq(status, "aprovado", "vaga %s aprovada precisa de manifesto aprovado" % slot)
		else:
			proibidos.append(str(row.get("path", "")))
	aprovadas.sort()
	# 2026-12-16: o Marco aprovou mais 7 peças; 2026-12-17: mais 5 (portais, cipó, pegada, lanterna) (DECISOES).
	eq(aprovadas, ["caminho", "cipo_fechado", "fundo_mata_f1", "fundo_mata_f2", "fundo_rio_f1", "fundo_rio_f2", "fundo_rio_f3", "lanterna", "marco", "no_musgo", "no_pedra", "no_prova", "pegada", "portal_mata", "portal_rio"], "só 15 vagas aprovadas")
	for slot in ["fundo_mata_f2", "fundo_rio_f1", "fundo_rio_f3", "no_pedra", "no_musgo", "no_prova", "marco"]:
		ok(ResourceLoader.exists(str(slots[slot]["path"])), "arquivo aprovado existe: %s" % slot)
	for slot in slots:
		var r2: Dictionary = slots[slot]
		var st := ""
		if str(r2.get("manifest", "")) != "":
			st = str(_find_entry(manifesto, str(r2["manifest"])).get("status", ""))
		if st != "aprovado":
			eq(r2.get("approved"), false, "vaga %s sem aprovação do Marco" % slot)
	# arte ligada
	var app := _app(true)
	if not _api(app):
		_close(app)
		_end()
		return
	_show_trail(app)
	var tex := _textures(app.trail)
	var mata := 0
	var mata_flip := 0
	var mata_f2 := 0
	var rio := 0
	var rio_f1 := 0
	var rio_f3 := 0
	var marcos := 0
	for e in tex:
		var path: String = e["path"]
		ok(not proibidos.has(path), "textura não aprovada na trilha: %s" % path)
		if path.ends_with("mata_manha_v3.png"):
			mata += 1
			if e["flip"]:
				mata_flip += 1
		if path.ends_with("rio_tarde_v3.png"):
			rio += 1
		if path.ends_with("trilha_mata_f2_v3.png"):
			mata_f2 += 1
		if path.ends_with("trilha_rio_f1_v3.png"):
			rio_f1 += 1
		if path.ends_with("trilha_rio_f3_v3.png"):
			rio_f3 += 1
		if path.ends_with("marco_v3.png"):
			marcos += 1
		ok(not path.contains("interior"), "textura de O Interior: %s" % path)
	# f2 da Mata, f1 e f3 do Rio têm arte própria; o resto usa a vaga aprovada do capítulo
	eq(mata, 2, "bandas f1 e f3 da Mata com mata_manha_v3")
	eq(mata_flip, 0, "sem flip_h: a f2 da Mata tem arte própria")
	eq(mata_f2, 1, "banda f2 da Mata com trilha_mata_f2_v3")
	eq(rio, 1, "banda f2 do Rio com rio_tarde_v3")
	eq(rio_f1, 1, "banda f1 do Rio com arte própria")
	eq(rio_f3, 1, "banda f3 do Rio com arte própria")
	ok(marcos >= 1, "marcos com a arte marco_v3")
	var tok := _textures(app.trail.token)
	ok(tok.any(func(e): return str(e["path"]).ends_with("caramelo_idle_v3.png")), "token com caramelo_idle_v3")
	_close(app)
	# arte desligada
	var app2 := _app(false)
	if _api(app2):
		var p := _meio(app2.levels)
		_set_profile(app2, p.liberadas, p.stars)
		_show_trail(app2)
		for e in _textures(app2.trail):
			ok(not str(e["path"]).begins_with("res://assets/"), "sem arte: textura %s" % e["path"])
		var letras := _nodes(app2.trail.token).filter(func(n): return n is Label and n.text == "C")
		ok(letras.size() >= 1, "sem arte: token com a letra C")
		app2.trail.scroll.scroll_vertical = 0
		if app2.trail.current_btn.visible:
			eq(app2.trail.current_btn.text, "Fase atual", "sem arte: texto do botão")
		else:
			ok(false, "Fase atual deveria estar visível longe do token")
	_close(app2)
	_end()
