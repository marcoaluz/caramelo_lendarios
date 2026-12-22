extends "res://tests/base_test.gd"
## P54 — Sensação: vibração, transição entre telas e partículas de vitória (PROMPTS "## P54").
## Só interface: nenhuma regra, fase, golden ou hash muda.
##
## Contrato (API nova acessada por nome — load/get/call — para o arquivo carregar antes do código):
##   scripts/ui/haptics.gd (extends RefCounted, só static)
##     const DURATIONS := {"bump": 30, "defeat": 45, "win": 100}   ms; tetos 40 / 60 / 120
##     static var spy_log: Array    kinds que vibraram de verdade, em ordem (o teste limpa).
##                                  (Não se chama `log` para não sombrear a função global log().)
##     static func pulse(kind: String, settings) -> int
##         settings.vibrar ligado e kind em DURATIONS: Input.vibrate_handheld(ms), anexa o kind
##         em spy_log e devolve ms. Desligado ou kind desconhecido: 0, sem vibrar nem registrar.
##   scripts/ui/settings.gd: var vibrar: bool = true, chave "vibrar" em [ajustes]; arquivo antigo
##     sem a chave (ou com valor que não é bool) carrega true.
##   Tela Configurações: botão com o texto "Vibração: ligada" / "Vibração: desligada"; o toque
##     inverte app.settings.vibrar e salva (app.save_settings()).
##   Tela Jogo: Haptics.pulse("bump") em cada evento `bump`, pulse("defeat") em cada `defeat` e
##     pulse("win") uma vez na vitória (campanha, Desafio e Infinito). Nada com `skipping`
##     ("Pular animação") nem com `instant`; nada na derrota do jogador.
##   scripts/main.gd
##     const TRANSITION_TIME := 0.2 (> 0 e ≤ 0,25)
##     var fade: ColorRect     camada por cima de todas as telas, mouse_filter IGNORE (ela e os
##                             filhos); só visual
##     var transition_running: bool
##     func advance_transition(dt: float) -> void   avança o fade (o _process chama com delta)
##     _show(name): a tela nova fica visível e `current` muda NA HORA (nada espera o fade); o
##       fade começa com alfa > 0 e chega a 0 (e para) em TRANSITION_TIME segundos.
##   Tela Jogo (scripts/ui/game_screen.gd)
##     static func chapter_color(book: int) -> Color
##         0 Treino e 1 A Mata: Terrain "." (verde da mata); 2 O Rio: Terrain "~";
##         3 O Interior: Terrain "=" (trilha de terra); qualquer outro (sandbox, -1 = Infinito
##         e Desafio, que não têm "book"): DEFAULT_GOLD (dourado da barra de estrelas, chapter_art)
##     var win_particles: CPUParticles2D   criado na vitória, `one_shot`, `emitting`, dentro da
##         árvore, `color` = chapter_color(level.get("book", -1)). Só quando o Resultado da vitória
##         anima: arte ligada (Kit.art_on()), sem `instant`, sem "Pular animação" nesta resolução
##         (mesma condição de `_result_animates`). DECISÃO: sem arte, nada de partículas.
##         Nada na derrota. Ao sair (`leave`), tentar de novo (`retry`) ou abrir outra fase
##         (`_show_level`): liberado ou parado (null, inválido, na fila de liberar ou emitting false).
##
## Relógio: a resolução roda em tests/fixtures/sim_game.gd (relógio simulado), como no P37/P53.

const UiDriver = preload("res://tools/ui_driver.gd")
const SimGame = preload("res://tests/fixtures/sim_game.gd")
const Kit = preload("res://scripts/ui/ui_kit.gd")
const Econ = preload("res://scripts/progress/economy.gd")
const SettingsRes = preload("res://scripts/ui/settings.gd")
const GAME_SCREEN := "res://scripts/ui/game_screen.gd"
const BoardArt = preload("res://scripts/ui/board_art.gd")
const Terrain = preload("res://scripts/data/terrain.gd")
const HintExamples = preload("res://scripts/ui/hint_examples.gd")

const HAPTICS := "res://scripts/ui/haptics.gd"
const MAIN := "res://scripts/main.gd"
const PROFILE := "user://teste_sensacao_perfil.cfg"
const SETTINGS := "user://teste_sensacao_ajustes.cfg"
const LEGACY := "user://teste_sensacao_sem_legado.cfg"
const TELEMETRY := "user://teste_sensacao_ajustes_telemetria.cfg"
const TMP_CFG := "user://teste_sensacao_cfg.cfg"
const SCREEN := Vector2i(720, 1280)

const DURATIONS := {"bump": 30, "defeat": 45, "win": 100}
const MAX_MS := {"bump": 40, "defeat": 60, "win": 120}
const DEFAULT_GOLD := Color(1.0, 0.80, 0.22)
const VICTORY_MAX := 1.2  # ESTILO_ARTE §14.4 (P37)

## Mesmos hashes do P53 (tests/test_tabuleiro_limpo.gd, P53-15): o P54 não muda regra nenhuma.
const RESOLVE_SHA := "e16ab2e3c7f3635562108bfd24a78a76ce2a65af4134f7c714d69954ceabbd1d"  # P67: só a c1-03 trocada (DECISOES 2026-12-21); antes: 068275e44773e42354619bd8cd29b979f93f8fdb1b4198583cdfe9adc375cd20
const GOLDEN := "res://tests/golden/prototipo.json"
const GOLDEN_SHA := "04ca1692848e5f4c2f369987da0f2911dba050cb4ae0a0606f43469579763a46"  # sem \r

const EPS := 0.0001


# ================================================================ acesso à API nova

func _haptics() -> GDScript:
	if not ResourceLoader.exists(HAPTICS):
		ok(false, "scripts/ui/haptics.gd não existe")
		return null
	var s: GDScript = load(HAPTICS)
	ok(s != null, "haptics.gd carregou")
	return s


func _methods(s: GDScript) -> Dictionary:
	var out := {}
	for m in s.get_script_method_list():
		out[str(m["name"])] = m
	return out


func _has_method(s: GDScript, name: String, what: String) -> bool:
	if s == null or not _methods(s).has(name):
		ok(false, "%s sem a função '%s'" % [what, name])
		return false
	return true


func _hlog_reset() -> void:
	var s: GDScript = load(HAPTICS) if ResourceLoader.exists(HAPTICS) else null
	if s != null and "spy_log" in s:
		s.set("spy_log", [])


func _hlog() -> Array:
	var s: GDScript = load(HAPTICS) if ResourceLoader.exists(HAPTICS) else null
	if s == null or not ("spy_log" in s):
		return ["<sem Haptics.spy_log>"]
	var v: Variant = s.get("spy_log")
	return (v as Array).duplicate() if v is Array else ["<spy_log não é Array>"]


func _settings(vibrar: bool) -> RefCounted:
	var s: RefCounted = SettingsRes.new()
	if "vibrar" in s:
		s.set("vibrar", vibrar)
	return s


func _need(obj: Object, names: Array, what: String) -> bool:
	var all := true
	for n in names:
		if not (n in obj) and not obj.has_method(n):
			ok(false, "%s sem '%s'" % [what, n])
			all = false
	return all


# ================================================================ app e simulador

func _erase(path: String) -> void:
	if FileAccess.file_exists(path):
		DirAccess.remove_absolute(path)


func _clean() -> void:
	for f in [PROFILE, SETTINGS, TELEMETRY, TMP_CFG]:
		_erase(f)


func _tree() -> SceneTree:
	return Engine.get_main_loop()


var _old_size := Vector2i.ZERO


func _app(art: bool = true, mode: String = Econ.MODE_PROGRESSION) -> Control:
	_clean()
	_hlog_reset()
	_old_size = _tree().root.size
	_tree().root.size = SCREEN
	var app: Control = load("res://scenes/main.tscn").instantiate()
	app.profile_path = PROFILE
	app.legacy_path = LEGACY
	app.settings_path = SETTINGS
	app.today_override = "2027-01-04"
	_tree().root.add_child(app)
	app.game.instant = true
	app.settings.arte = art
	app.apply_art()
	app.set_mode(mode)
	app.profile.evolution = false
	return app


func _close(app: Control) -> void:
	app.get_parent().remove_child(app)
	app.free()
	Engine.time_scale = 1.0
	Kit.set_art(false)
	_hlog_reset()
	if _old_size != Vector2i.ZERO:
		_tree().root.size = _old_size
	_clean()


func _sim(app: Control) -> Control:
	var sim: Control = SimGame.new()
	app.add_child(sim)
	sim.setup(app)
	sim.instant = false
	return sim


## Fase 6x6 de Mata; `inimigos` = [[tipo, x, y], ...]; `casas` = {Vector2i: "~"|"#"}.
func _lv(inimigos: Array, mao: Array, casas: Dictionary = {}, book := 0) -> Dictionary:
	var mapa: Array = []
	for y in 6:
		var linha := ""
		for x in 6:
			linha += str(casas.get(Vector2i(x, y), "."))
		mapa.append(linha)
	var es: Array = []
	for e in inimigos:
		es.append({"type": e[0], "x": e[1], "y": e[2]})
	return {
		"id": "t-sensacao", "name": "teste", "hint": "teste", "book": book, "number": 1, "n": 1,
		"map": mapa, "enemies": es, "hand": mao, "par": mao.size(), "period": "dia",
	}


## Vitória: o lenhador (1 de vida) cai no latido.
func _vitoria(book := 0) -> Dictionary:
	return {"lv": _lv([["lenhador", 3, 2]], ["caramelo"], {}, book), "pl": [g("caramelo", 0, 2, DIREITA)]}


## Derrota do jogador: o grileiro (2 de vida) leva o latido e sobra.
func _derrota() -> Dictionary:
	return {"lv": _lv([["grileiro", 3, 2]], ["caramelo"]), "pl": [g("caramelo", 0, 2, DIREITA)]}


## Bateu: o grileiro é empurrado contra a pedra (latido + Bateu derrubam os 2 de vida).
func _bateu() -> Dictionary:
	return {"lv": _lv([["grileiro", 4, 2]], ["caramelo"], {Vector2i(5, 2): "#"}), "pl": [g("caramelo", 0, 2, DIREITA)]}


## Abre uma fase avulsa (índice 0: id fora de `liberadas`, nada grava) e posiciona.
func _open(game: Control, lv: Dictionary, pl: Array) -> void:
	game.level_index = 0
	game._show_level(lv)
	UiDriver.place(game, pl)
	eq(game.board.placements.size(), pl.size(), "todos posicionados")


## Vibrações esperadas para a lista de eventos: bump/defeat na ordem, e "win" no fim se venceu.
func _expected_pulses(r: Dictionary) -> Array:
	var out: Array = []
	for k in kinds(r):
		if k == "bump" or k == "defeat":
			out.append(k)
	if bool(r["win"]):
		out.append("win")
	return out


# ---------------------------------------------------------------- partículas

func _alive_particles(v: Variant) -> bool:
	if v == null or not is_instance_valid(v):
		return false
	if not (v is CPUParticles2D):
		return false
	var p: CPUParticles2D = v
	return not p.is_queued_for_deletion() and p.is_inside_tree() and p.emitting


func _gscr() -> GDScript:
	return load(GAME_SCREEN)


func _color_of(book: int) -> Color:
	if not _methods(_gscr()).has("chapter_color"):
		return Color(-1, -1, -1, -1)
	return _gscr().call("chapter_color", book)


# ---------------------------------------------------------------- layout e toque (P53)

func _layout(root: Node, passes: int = 8) -> void:
	for i in passes:
		_layout_pass(root)


func _layout_pass(n: Node) -> void:
	if n is Control and n.get_parent() is Control and not (n.get_parent() is Container):
		var c: Control = n
		if c.anchor_left == 0 and c.anchor_top == 0 and c.anchor_right == 1 and c.anchor_bottom == 1:
			c.set_offsets_preset(Control.PRESET_FULL_RECT)
	if n is Label:
		(n as Label).get_line_count()
		(n as Control).update_minimum_size()
	if n is Container:
		n.notification(Container.NOTIFICATION_SORT_CHILDREN)
	for ch in n.get_children():
		_layout_pass(ch)


func _click(pos: Vector2) -> void:
	var at: Vector2 = _tree().root.get_final_transform() * pos
	for down in [true, false]:
		var ev := InputEventMouseButton.new()
		ev.button_index = MOUSE_BUTTON_LEFT
		ev.button_mask = MOUSE_BUTTON_MASK_LEFT if down else 0
		ev.pressed = down
		ev.position = at
		ev.global_position = at
		_tree().root.push_input(ev, true)


func _buttons(root: Node, out: Array = []) -> Array:
	if root is Button:
		out.append(root)
	for c in root.get_children():
		_buttons(c, out)
	return out


func _button_with(root: Node, text: String) -> Button:
	for b in _buttons(root):
		if (b as Button).text == text:
			return b
	return null


func _all_ignore(root: Node, tag: String) -> void:
	if root is Control:
		eq((root as Control).mouse_filter, Control.MOUSE_FILTER_IGNORE, "%s: %s com mouse_filter IGNORE" % [tag, root.name])
	for c in root.get_children():
		_all_ignore(c, tag)


## Alfa efetivo do fade (modulate × cor do ColorRect; invisível = 0).
func _fade_alpha(f: CanvasItem) -> float:
	if not f.visible:
		return 0.0
	var a := f.modulate.a * f.self_modulate.a
	if f is ColorRect:
		a *= (f as ColorRect).color.a
	return a


# ================================================================ 1. vibração (Haptics puro)

func test_haptics_duracoes_curtas_e_api_estatica() -> void:
	var s := _haptics()
	if s == null:
		return
	eq(s.get_instance_base_type(), &"RefCounted", "haptics.gd estende RefCounted")
	var m: Dictionary = s.get_script_constant_map()
	ok(m.has("DURATIONS"), "Haptics.DURATIONS existe")
	if m.has("DURATIONS"):
		var d: Dictionary = m["DURATIONS"]
		eq(d.size(), 3, "só bump, defeat e win")
		for k in DURATIONS:
			eq(d.get(k), DURATIONS[k], "duração de '%s'" % k)
			ok(int(d.get(k, 0)) > 0 and int(d.get(k, 999)) <= int(MAX_MS[k]), "'%s' curta: ≤ %d ms" % [k, MAX_MS[k]])
	if _has_method(s, "pulse", "haptics.gd"):
		var pm: Dictionary = _methods(s)["pulse"]
		ok((int(pm["flags"]) & METHOD_FLAG_STATIC) != 0, "pulse é static")
	ok("spy_log" in s, "Haptics.spy_log (static) existe")


func test_haptics_pulse_devolve_os_ms_e_registra_o_kind() -> void:
	var s := _haptics()
	if s == null or not _has_method(s, "pulse", "haptics.gd"):
		return
	var on := _settings(true)
	ok("vibrar" in on, "Settings tem 'vibrar'")
	_hlog_reset()
	for k in ["bump", "defeat", "win", "bump"]:
		eq(s.call("pulse", k, on), DURATIONS[k], "pulse('%s') devolve os ms" % k)
	eq(_hlog(), ["bump", "defeat", "win", "bump"], "spy_log em ordem")
	_hlog_reset()


func test_haptics_desligado_ou_kind_desconhecido_devolve_zero() -> void:
	var s := _haptics()
	if s == null or not _has_method(s, "pulse", "haptics.gd"):
		return
	var off := _settings(false)
	ok("vibrar" in off, "Settings tem 'vibrar'")
	_hlog_reset()
	for k in ["bump", "defeat", "win"]:
		eq(s.call("pulse", k, off), 0, "vibrar desligado: pulse('%s') = 0" % k)
	eq(s.call("pulse", "hit", _settings(true)), 0, "kind fora da tabela (hit) = 0")
	eq(s.call("pulse", "", _settings(true)), 0, "kind vazio = 0")
	eq(_hlog(), [], "nada registrado")
	_hlog_reset()


# ================================================================ 1. ajuste "vibrar"

func test_ajuste_vibrar_ligado_por_padrao_salvo_e_lido() -> void:
	_clean()
	var s: RefCounted = SettingsRes.new()
	ok("vibrar" in s, "Settings.vibrar existe")
	if not ("vibrar" in s):
		return
	eq(s.get("vibrar"), true, "padrão: ligado")
	eq((SettingsRes.load_from(TMP_CFG) as Object).get("vibrar"), true, "sem arquivo: ligado")
	s.set("vibrar", false)
	eq(s.call("save_to", TMP_CFG), OK, "salvou")
	var cf := ConfigFile.new()
	cf.load(TMP_CFG)
	eq(cf.get_value("ajustes", "vibrar", null), false, "chave 'vibrar' em [ajustes]")
	eq((SettingsRes.load_from(TMP_CFG) as Object).get("vibrar"), false, "lido de volta: desligado")
	# ajustes antigos (antes do P54), sem a chave
	var old := ConfigFile.new()
	old.set_value("ajustes", "velocidade", 2)
	old.set_value("ajustes", "tremor", false)
	old.save(TMP_CFG)
	var loaded: Object = SettingsRes.load_from(TMP_CFG)
	eq(loaded.get("vibrar"), true, "arquivo antigo sem a chave: ligado")
	eq(loaded.get("speed"), 2, "o resto do arquivo antigo continua valendo")
	eq(loaded.get("tremor"), false, "tremor do arquivo antigo")
	old.set_value("ajustes", "vibrar", "sim")
	old.save(TMP_CFG)
	eq((SettingsRes.load_from(TMP_CFG) as Object).get("vibrar"), true, "valor que não é bool: ligado")
	_clean()


func test_botao_de_vibracao_na_tela_de_ajustes() -> void:
	var app := _app(false)
	ok("vibrar" in app.settings, "Settings.vibrar existe")
	if not ("vibrar" in app.settings):
		_close(app)
		return
	app.open_settings()
	var b := _button_with(app.settings_screen, "Vibração: ligada")
	ok(b != null, "botão 'Vibração: ligada' na tela de Ajustes")
	if b == null:
		_close(app)
		return
	b.pressed.emit()
	eq(app.settings.vibrar, false, "o toque desliga")
	eq(b.text, "Vibração: desligada", "texto atualizado")
	eq((SettingsRes.load_from(SETTINGS) as Object).get("vibrar"), false, "salvo em ajustes")
	b.pressed.emit()
	eq(app.settings.vibrar, true, "o segundo toque liga")
	eq(b.text, "Vibração: ligada", "texto de volta")
	eq((SettingsRes.load_from(SETTINGS) as Object).get("vibrar"), true, "salvo ligado")
	_close(app)


# ================================================================ 1. vibração na resolução

func test_resolucao_vibra_em_cada_bateu_derrota_e_na_vitoria() -> void:
	var app := _app(true)
	var sim := _sim(app)
	var c := _bateu()
	var r: Dictionary = Rules.resolve(c["lv"], c["pl"], 1)
	var want := _expected_pulses(r)
	ok(want.has("bump") and want.has("defeat") and want.has("win"), "pré-condição: Bateu, derrota e vitória (%s)" % str(kinds(r)))
	_open(sim, c["lv"], c["pl"])
	_hlog_reset()
	sim.resolve()
	sim.run_all()
	ok(sim.overlay.visible, "chegou ao Resultado")
	eq(_hlog(), want, "vibra em cada bump e defeat, na ordem, e uma vez na vitória")
	eq(_hlog().count("win"), 1, "vitória vibra uma vez só")
	_close(app)


func test_derrota_do_jogador_nao_vibra_a_vitoria() -> void:
	var app := _app(true)
	var sim := _sim(app)
	var c := _derrota()
	var r: Dictionary = Rules.resolve(c["lv"], c["pl"], 1)
	ok(not bool(r["win"]), "pré-condição: derrota")
	_open(sim, c["lv"], c["pl"])
	_hlog_reset()
	sim.resolve()
	sim.run_all()
	ok(sim.overlay.visible, "chegou ao Resultado")
	eq(_hlog(), _expected_pulses(r), "só os bump/defeat da cadeia, sem 'win'")
	ok(not _hlog().has("win"), "derrota do jogador: sem vibração de vitória")
	_close(app)


func test_vibracao_desligada_nao_vibra_na_resolucao() -> void:
	var app := _app(true)
	ok("vibrar" in app.settings, "Settings.vibrar existe")
	if not ("vibrar" in app.settings):
		_close(app)
		return
	app.settings.vibrar = false
	var sim := _sim(app)
	var c := _bateu()
	_open(sim, c["lv"], c["pl"])
	_hlog_reset()
	sim.resolve()
	sim.run_all()
	ok(sim.overlay.visible, "chegou ao Resultado")
	eq(_hlog(), [], "vibração desligada: nada")
	# e o mesmo caso ligado vibra (o teste acima não passa por acaso)
	app.settings.vibrar = true
	sim.retry()
	_hlog_reset()
	sim.resolve()
	sim.run_all()
	ok(not _hlog().is_empty(), "ligada de novo: vibra")
	_close(app)


func test_pular_animacao_e_instant_nao_vibram() -> void:
	var app := _app(true)
	var sim := _sim(app)
	var c := _bateu()
	_open(sim, c["lv"], c["pl"])
	sim.resolve()
	sim.advance()  # passa do 1º evento (o `act` do Caramelo)
	ok(sim.busy, "ainda resolvendo")
	sim.skip_animation()
	_hlog_reset()
	sim.run_all()
	ok(sim.overlay.visible, "pulou e chegou ao Resultado")
	eq(_hlog(), [], "depois de 'Pular animação': nenhuma vibração (nem a da vitória)")
	# instant (a tela Jogo de verdade nos testes)
	var game: Control = app.game
	ok(game.instant, "pré-condição: instant")
	_open(game, c["lv"], c["pl"])
	_hlog_reset()
	game.resolve()
	ok(not game.busy, "resolução instantânea terminou")
	eq(_hlog(), [], "instant: nenhuma vibração")
	_close(app)


# ================================================================ 2. transição entre telas

func test_transicao_curta_nao_atrasa_a_troca_nem_engole_toque() -> void:
	var m: Dictionary = (load(MAIN) as GDScript).get_script_constant_map()
	ok(m.has("TRANSITION_TIME"), "main.gd: const TRANSITION_TIME")
	var t := float(m.get("TRANSITION_TIME", 0.0))
	ok(t > 0.0 and t <= 0.25 + EPS, "0 < TRANSITION_TIME ≤ 0,25 s (veio %.3f)" % t)
	var app := _app(false)
	if not _need(app, ["fade", "transition_running", "advance_transition"], "main.gd"):
		_close(app)
		return
	var f: Variant = app.get("fade")
	ok(f is Control, "fade é um Control (ColorRect)")
	if not (f is Control):
		_close(app)
		return
	var fade: Control = f
	_all_ignore(fade, "fade")
	for k in app.screens:
		var scr: Control = app.screens[k]
		if scr.get_parent() == fade.get_parent():
			ok(fade.get_index() > scr.get_index(), "fade desenhado por cima da tela '%s'" % k)
	app.open_settings()
	# a troca é imediata: nada espera o fade
	eq(app.current, "settings", "current muda na hora")
	for k in app.screens:
		eq((app.screens[k] as Control).visible, k == "settings", "tela '%s' visível só se for a nova" % k)
	ok(app.transition_running, "fade começou")
	ok(_fade_alpha(fade) > 0.0, "fade com alfa > 0 logo depois do _show")
	# o toque já chega à tela nova durante o fade (Voltar volta ao Início)
	_layout(app)
	var back: Node = app.settings_screen.find_child("Voltar", true, false)
	ok(back is Button, "botão Voltar da tela de Ajustes")
	if back is Button:
		_click((back as Button).get_global_rect().get_center())
		eq(app.current, "home", "o toque no meio do fade passou para a tela nova")
	_close(app)


func test_transicao_some_em_transition_time() -> void:
	var t := float((load(MAIN) as GDScript).get_script_constant_map().get("TRANSITION_TIME", 0.0))
	var app := _app(false)
	if t <= 0.0 or not _need(app, ["fade", "transition_running", "advance_transition"], "main.gd"):
		ok(false, "sem TRANSITION_TIME ou sem a API do fade")
		_close(app)
		return
	var fade: CanvasItem = app.get("fade")
	app.open_chapters()
	var a0 := _fade_alpha(fade)
	ok(a0 > 0.0, "começa coberto (alfa %.2f)" % a0)
	app.advance_transition(t * 0.5)
	var a1 := _fade_alpha(fade)
	ok(a1 > 0.0 and a1 < a0, "na metade o alfa caiu (%.2f → %.2f)" % [a0, a1])
	ok(app.transition_running, "na metade ainda corre")
	app.advance_transition(t * 0.5 + 0.001)
	eq(_fade_alpha(fade), 0.0, "em TRANSITION_TIME o fade sumiu")
	ok(not app.transition_running, "e parou")
	eq(app.current, "trail", "a tela não mudou por causa do fade")
	ok(app.trail.visible, "Trilha visível")
	_close(app)


# ================================================================ 3. partículas de vitória

func test_cor_do_capitulo() -> void:
	ok(_methods(_gscr()).has("chapter_color"), "game_screen.gd: static func chapter_color(book)")
	if not _methods(_gscr()).has("chapter_color"):
		return
	ok((int(_methods(_gscr())["chapter_color"]["flags"]) & METHOD_FLAG_STATIC) != 0, "chapter_color é static")
	var mata: Color = Terrain.TERRAIN["."]["color"]
	var rio: Color = Terrain.TERRAIN["~"]["color"]
	var terra: Color = Terrain.TERRAIN["="]["color"]
	ok(_color_of(0).is_equal_approx(mata), "Treino: verde da mata")
	ok(_color_of(1).is_equal_approx(mata), "A Mata: verde da mata")
	ok(_color_of(2).is_equal_approx(rio), "O Rio: azul do rio")
	ok(_color_of(3).is_equal_approx(terra), "O Interior: terra da trilha")
	ok(_color_of(-1).is_equal_approx(DEFAULT_GOLD), "Infinito/Desafio (sem book): dourado")
	ok(_color_of(4).is_equal_approx(DEFAULT_GOLD), "sandbox: dourado")
	ok(_color_of(99).is_equal_approx(DEFAULT_GOLD), "fora da lista: dourado")


func test_particulas_de_vitoria_com_a_cor_do_capitulo() -> void:
	var app := _app(true)
	var sim := _sim(app)
	if not _need(sim, ["win_particles"], "tela Jogo"):
		_close(app)
		return
	var c := _vitoria(2)  # O Rio
	_open(sim, c["lv"], c["pl"])
	ok(not _alive_particles(sim.get("win_particles")), "antes de resolver: nada")
	sim.resolve()
	sim.run_all()
	ok(sim.overlay.visible, "chegou ao Resultado")
	var v: Variant = sim.get("win_particles")
	ok(_alive_particles(v), "vitória com arte: CPUParticles2D emitindo dentro da árvore")
	if _alive_particles(v):
		var p: CPUParticles2D = v
		ok(p.one_shot, "one_shot")
		ok(p.color.is_equal_approx(_color_of(2)), "cor do capítulo O Rio (veio %s)" % str(p.color))
		ok(p.amount > 0, "tem partículas")
	_close(app)


func test_particulas_param_ao_sair_tentar_de_novo_e_abrir_outra_fase() -> void:
	var app := _app(true)
	var sim := _sim(app)
	if not _need(sim, ["win_particles"], "tela Jogo"):
		_close(app)
		return
	var c := _vitoria(1)
	for how in ["leave", "retry", "_show_level"]:
		_open(sim, c["lv"], c["pl"])
		sim.resolve()
		sim.run_all()
		ok(_alive_particles(sim.get("win_particles")), "%s: venceu e emitiu" % how)
		match how:
			"leave":
				sim.leave()
			"retry":
				sim.retry()
			"_show_level":
				sim._show_level(_derrota()["lv"])
		ok(not _alive_particles(sim.get("win_particles")), "%s: partículas paradas/liberadas" % how)
	_close(app)


func test_sem_particulas_na_derrota_sem_arte_com_instant_e_ao_pular() -> void:
	var app := _app(true)
	var sim := _sim(app)
	if not _need(sim, ["win_particles"], "tela Jogo"):
		_close(app)
		return
	# derrota do jogador
	var d := _derrota()
	_open(sim, d["lv"], d["pl"])
	sim.resolve()
	sim.run_all()
	ok(sim.overlay.visible, "derrota: Resultado")
	ok(not _alive_particles(sim.get("win_particles")), "derrota: sem partículas")
	# Pular animação
	var c := _vitoria(1)
	_open(sim, c["lv"], c["pl"])
	sim.resolve()
	sim.advance()
	sim.skip_animation()
	sim.run_all()
	ok(sim.overlay.visible, "pulou: Resultado")
	ok(not _alive_particles(sim.get("win_particles")), "Pular animação: sem partículas")
	# instant (tela Jogo real dos testes)
	var game: Control = app.game
	_open(game, c["lv"], c["pl"])
	game.resolve()
	ok(game.overlay.visible, "instant: Resultado")
	ok(not _alive_particles(game.get("win_particles")), "instant: sem partículas")
	_close(app)
	# sem arte (decisão do P54: partículas só com a arte ligada)
	var app2 := _app(false)
	var sim2 := _sim(app2)
	_open(sim2, c["lv"], c["pl"])
	sim2.resolve()
	sim2.run_all()
	ok(sim2.overlay.visible, "sem arte: Resultado")
	ok(not _alive_particles(sim2.get("win_particles")), "arte desligada: sem partículas")
	_close(app2)


func test_infinito_vence_com_particulas_douradas_e_vibra_uma_vez() -> void:
	var app := _app(true)
	var sim := _sim(app)
	if not _need(sim, ["win_particles"], "tela Jogo"):
		_close(app)
		return
	var lv := LevelLoader.load_infinite(1)
	var sol: Array = Rules.solve(lv, 1)["example"]
	ok(not sol.is_empty(), "pré-condição: Infinito 1 tem solução")
	sim.start_infinite(lv)
	UiDriver.place(sim, sol)
	_hlog_reset()
	sim.resolve()
	sim.run_all()
	ok(sim.overlay.visible, "chegou ao Resultado")
	eq(_hlog().count("win"), 1, "Infinito: vitória vibra uma vez")
	var v: Variant = sim.get("win_particles")
	ok(_alive_particles(v), "Infinito: partículas emitindo")
	if _alive_particles(v):
		ok((v as CPUParticles2D).color.is_equal_approx(DEFAULT_GOLD), "Infinito: cor padrão (dourado)")
	_close(app)


# ================================================================ 4. invariantes

func test_teto_da_vitoria_do_p37_continua_com_particulas_e_vibracao() -> void:
	ok(BoardArt.CHEER_TIME <= VICTORY_MAX + EPS, "pulo da vitória ≤ 1,2 s")
	var app := _app(true)
	var sim := _sim(app)
	var c := _vitoria(1)
	_open(sim, c["lv"], c["pl"])
	ok(sim.board.uses_art(), "com arte")
	_hlog_reset()
	sim.resolve()
	sim.run_all()
	var done: bool = sim.marks.has("result") and sim.marks.has("animate_end")
	ok(done, "chegou ao Resultado")
	if done:
		var t: float = float(sim.marks["result"]) - float(sim.marks["animate_end"])
		ok(t <= VICTORY_MAX + EPS, "vitória: %.2f s do fim de _animate ao Resultado (teto 1,2)" % t)
	ok(_hlog().has("win"), "a vitória medida é a que vibra (código do P54 ativo)")
	ok(_alive_particles(sim.get("win_particles")), "e a que solta partículas")
	_close(app)


func test_resolve_das_70_fases_e_golden_iguais() -> void:
	var hints: Dictionary = HintExamples.load_all()
	var hasher := HashingContext.new()
	hasher.start(HashingContext.HASH_SHA256)
	var n := 0
	for lv in LevelLoader.load_all():
		if lv.has("error") or not hints.has(lv["id"]):
			continue
		n += 1
		for p in [1, 2, 3]:
			var r: Dictionary = Rules.resolve(lv, (hints[lv["id"]] as Array).duplicate(true), p)
			hasher.update(("## %s p%d\n%s\n" % [lv["id"], p, var_to_str(r)]).to_utf8_buffer())
	eq(n, 70, "as 70 fases do jogo")
	eq(hasher.finish().hex_encode(), RESOLVE_SHA, "Rules.resolve do exemplo de cada fase igual ao de antes do P54")
	var txt := FileAccess.get_file_as_string(GOLDEN).replace("\r", "")
	eq(txt.sha256_text(), GOLDEN_SHA, "golden do protótipo igual")
	# regras puras continuam sem relógio nem sorteio
	for path in ["res://scripts/rules.gd"]:
		var src := FileAccess.get_file_as_string(path)
		ok(not src.contains("vibrate") and not src.contains("Haptics"), "%s não vibra" % path)
