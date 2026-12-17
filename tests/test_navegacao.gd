extends "res://tests/base_test.gd"
## Fumaça da interface (P19): abre cada tela pela navegação real e volta, sem erro.
## Usa perfil e ajustes isolados (apagados no fim); nunca toca nos arquivos do jogador.

const EventFx = preload("res://scripts/ui/event_fx.gd")
const UiDriver = preload("res://tools/ui_driver.gd")
const Guardians = preload("res://scripts/data/guardians.gd")
const PROFILE := "user://teste_nav_perfil.cfg"
const SETTINGS := "user://teste_nav_ajustes.cfg"
const LEGACY := "user://teste_nav_sem_legado.cfg"
const DAY := "2027-01-04"
## Todos os `kind` da RULES 8.
const KINDS := ["pegadas", "dirty", "shield", "act", "hit", "drown", "bump", "tonto", "burn",
	"shield_block", "shield_lost", "move", "pull", "splash", "firm", "fire_trail", "blaze",
	"ricochet", "charm", "gold", "defeat"]


func _clean() -> void:
	for f in [PROFILE, SETTINGS]:
		if FileAccess.file_exists(f):
			DirAccess.remove_absolute(f)


func _app() -> Control:
	_clean()
	var app: Control = load("res://scenes/main.tscn").instantiate()
	app.profile_path = PROFILE
	app.legacy_path = LEGACY
	app.settings_path = SETTINGS
	app.today_override = DAY
	var tree: SceneTree = Engine.get_main_loop()
	tree.root.add_child(app)  # _ready monta as telas
	app.game.instant = true   # resolve sem esperar animação
	return app


func _close(app: Control) -> void:
	app.get_parent().remove_child(app)
	app.free()
	Engine.time_scale = 1.0
	_clean()


func _visible_screens(app: Control) -> Array:
	var out: Array = []
	for k in app.screens:
		var scr: Control = app.screens[k]
		if scr.visible:
			out.append(k)
	return out


func _at(app: Control, name: String, msg: String) -> void:
	eq(app.current, name, msg)
	eq(_visible_screens(app), [name], msg + " (só uma tela visível)")


func test_abre_cada_tela_e_volta() -> void:
	var app := _app()
	_at(app, "home", "começa no Início")
	app.open_chapters()
	_at(app, "trail", "Trilha")
	eq(app.trail.banner_labels.size(), 3, "3 capítulos na trilha")
	ok(app.trail.treino_btn != null, "o Treino fica no pé da trilha")
	ok(not app.trail.sandbox_btn.visible, "sem debug (sandbox escondido)")
	app.go_back()
	_at(app, "home", "Trilha -> Início")
	app.open_guardians()
	_at(app, "guardians", "Guardiões")
	app.guardians_screen.closed.emit()
	_at(app, "home", "Guardiões -> Início")
	app.open_settings()
	_at(app, "settings", "Configurações")
	app.go_back()
	_at(app, "home", "Configurações -> Início")
	app.open_chapters()
	app.open_levels(1)
	_at(app, "trail", "Capítulo 1: trilha")
	eq(app.trail.nodes.keys().filter(func(id): return str(id).begins_with("c1-")).size(), 20, "cap1 com 20 fases")
	app.open_levels(0)
	_at(app, "levels", "Lista de fases do Treino")
	eq(app.level_list.buttons.size(), 10, "Treino com 10 fases")
	app.go_back()
	_at(app, "trail", "Fases -> Trilha")
	app.go_back()
	_at(app, "home", "Trilha -> Início")
	_close(app)


func test_fase_bloqueada_na_progressao_e_liberada_no_teste_e_debug() -> void:
	var app := _app()
	app.open_chapters()
	ok(not app.trail.chapter_locked(1), "perfil novo: cap1 aberto")
	ok(app.trail.chapter_locked(2), "perfil novo: cap2 bloqueado")
	var locked: int = app.chapter_range(2)[0]
	app.play_level(locked)
	_at(app, "trail", "fase do cap. 2 não abre")
	app.open_levels(2)
	eq(app.trail.node_state("c2-01"), "bloqueada", "c2-01 bloqueada na trilha")
	app.open_levels(0)
	var first: Button = app.level_list.buttons[0]
	var second: Button = app.level_list.buttons[1]
	ok(not first.disabled, "p01 liberada")
	ok(second.disabled, "p02 bloqueada")
	app.play_level(1)
	_at(app, "levels", "fase bloqueada não abre")
	app.set_mode("teste")
	app.open_levels(2)
	eq(app.trail.node_state("c2-01"), "aberta", "Teste: c2-01 aberta")
	app.open_levels(0)
	ok(not (app.level_list.buttons[1] as Button).disabled, "Teste: tudo aberto")
	app.set_mode("progressao")
	app.settings.debug = true
	app.open_levels(2)
	eq(app.trail.node_state("c2-01"), "aberta", "Debug: c2-01 aberta")
	app.open_chapters()
	eq(app.trail.banner_labels.size(), 3, "debug: os 3 capítulos")
	ok(app.trail.sandbox_btn.visible, "debug mostra o sandbox")
	app.open_levels(4)
	ok(app.level_list.buttons.size() > 0, "sandbox tem fases")
	ok(not (app.level_list.buttons[0] as Button).disabled, "sandbox aberto no debug")
	_close(app)


func test_joga_uma_fase_e_volta() -> void:
	var app := _app()
	app.open_chapters()
	app.open_levels(0)
	app.play_level(0)
	_at(app, "game", "Jogo")
	var game: Control = app.game
	var sol: Array = Rules.solve(game.level, 1)["example"]
	UiDriver.place(game, sol)
	game.resolve()
	ok(not game.busy, "resolução instantânea terminou")
	ok(game.overlay.visible, "painel de Resultado aberto")
	ok(game.overlay_title.text.contains("★"), "venceu a p01")
	ok(app.profile.liberadas.has("p02"), "p02 liberada no perfil")
	ok(game.overlay_next.visible, "Próxima fase disponível")
	game.next_level()
	eq(game.level["id"], "p02", "foi para a p02")
	ok(not game.overlay.visible, "painel fechado na fase nova")
	app.go_back()
	_at(app, "levels", "Jogo -> Lista de fases")
	app.go_back()
	app.go_back()
	_at(app, "home", "volta ao Início")
	_close(app)


func test_dica_mostra_casa_e_gasta_so_na_progressao() -> void:
	var app := _app()
	app.play_level(0)
	var game: Control = app.game
	var before: int = app.profile.hints
	game.use_hint()
	ok(not game.board.hint.is_empty(), "dica marcou uma casa")
	ok(Rules.solve(game.level, 1)["example"].has(game.board.hint), "dica é uma casa da solução")
	eq(app.profile.hints, before - 1, "Progressão gasta 1 dica")
	app.set_mode("teste")
	app.play_level(3)
	game.use_hint()
	ok(not game.board.hint.is_empty(), "dica no Teste")
	eq(app.profile.hints, before - 1, "Teste não gasta dica")
	_close(app)


func test_desafio_do_dia_uma_tentativa() -> void:
	var app := _app()
	app.open_daily()
	_at(app, "game", "Desafio abre o Jogo")
	var game: Control = app.game
	ok(game.daily_mode, "modo desafio")
	ok(not game.hint_btn.visible, "sem dica no desafio")
	var sol: Array = Rules.solve(game.level, 1)["example"]
	UiDriver.place(game, sol)
	game.resolve()
	ok(game.overlay.visible, "resultado do desafio")
	ok(game.daily_row.visible and not game.campaign_box.visible, "botões do desafio")
	ok(app.profile.daily.has(DAY), "tentativa gravada")
	game.copy_daily()
	app.go_back()
	_at(app, "home", "Desafio -> Início")
	app.open_daily()
	_at(app, "game", "já jogado abre o painel")
	ok(game.daily_saved and game.overlay.visible, "painel já jogado")
	ok(game.overlay_title.text.contains("já jogado"), "título já jogado")
	app.go_back()
	_at(app, "home", "painel -> Início")
	_close(app)


func test_ajustes_salvam_em_arquivo_separado() -> void:
	var app := _app()
	app.open_settings()
	app.settings_screen._on_speed(2)
	app.settings_screen._on_reach()
	app.settings_screen._on_debug()
	var cf := ConfigFile.new()
	eq(cf.load(SETTINGS), OK, "ajustes.cfg gravado")
	eq(cf.get_value("ajustes", "velocidade", 0), 2, "velocidade")
	eq(cf.get_value("ajustes", "alcance", true), false, "alcance")
	eq(cf.get_value("ajustes", "debug", false), true, "debug")
	app.play_level(0)
	eq(app.game.speed, 2, "jogo começa na velocidade padrão")
	eq(app.game.board.show_reach, false, "alcance desligado no tabuleiro")
	_close(app)


func test_todo_kind_tem_texto_e_cor_proprios() -> void:
	var colors := {}
	for k in KINDS:
		ok(EventFx.FX.has(k), "kind sem efeito: " + k)
		var row: Dictionary = EventFx.of(k)
		ok(k == "act" or String(row["text"]) != "", "kind sem texto: " + k)
		var c: Color = row["color"]
		ok(not colors.has(c.to_html()), "cor repetida em " + k)
		colors[c.to_html()] = k


## Segue só as dicas (no Teste, grátis) até "Tudo no lugar" e vence.
func _follow_hints(app: Control, i: int) -> void:
	var game: Control = app.game
	app.play_level(i)
	var sol: Array = Rules.solve(game.level, 1)["example"]
	var guard := 0
	while guard <= sol.size():
		game.use_hint()
		var h: Dictionary = game.board.hint
		if h.is_empty():
			break
		ok(sol.has(h), "%s: dica fora da solução %s" % [game.level["id"], h])
		UiDriver.place(game, [h])
		ok(game.board.hint.is_empty(), "%s: marca some ao seguir a dica" % game.level["id"])
		guard += 1
	ok(game.msg_label.text.contains("Tudo no lugar"), "%s: dicas terminam em Tudo no lugar" % game.level["id"])
	game.resolve()
	ok(game.overlay_title.text.contains("★"), "%s: seguir as dicas vence" % game.level["id"])


func test_seguir_as_dicas_vence() -> void:
	var app := _app()
	app.set_mode("teste")
	for id in ["p01", "p10", "c1-20", "c2-14", "c3-20"]:
		var idx := -1
		for i in app.game_count:
			if app.levels[i]["id"] == id:
				idx = i
		ok(idx >= 0, "fase " + id)
		_follow_hints(app, idx)
	_close(app)


func test_dica_pede_para_tirar_guardiao_que_atrapalha() -> void:
	var app := _app()
	var game: Control = app.game
	var occupying := false  # guardião da solução na casa de outro
	var outside := false    # guardião fora do exemplo da dica
	for i in app.game_count:
		if occupying and outside:
			break
		app.set_mode("teste")
		app.play_level(i)
		var id: String = game.level["id"]
		var sol: Array = Rules.solve(game.level, 1, 99, 1)["example"]
		if sol.size() < 2:
			continue
		var q0: Dictionary = sol[0]
		var q1: Dictionary = sol[1]
		if not occupying and Rules.placement_error(game.level, [], q1["type"], q0["cell"]) == "":
			UiDriver.place(game, [{"type": q1["type"], "cell": q0["cell"], "dir": 0}])
			_expect_blocker(app, q1["type"], id + " ocupando")
			occupying = true
			continue
		if not outside:
			# todas as fases do jogo usam a mão inteira na solução: simula um exemplo só com
			# o primeiro guardião para conferir o caso "guardião fora da solução"
			var spot := _legal_spot(game.level, q1["type"], sol)
			if spot.is_empty():
				continue
			game.hint_cache[id] = [q0]
			UiDriver.place(game, [spot])
			_expect_blocker(app, q1["type"], id + " fora")
			game.hint_cache.erase(id)
			outside = true
	ok(occupying, "achou fase com guardião ocupando a casa de outro")
	ok(outside, "testou guardião fora da solução")
	# o mesmo guardião numa casa errada não atrapalha: a dica mostra a casa certa e gasta 1
	app.set_mode("progressao")
	app.play_level(0)
	var sol0: Array = Rules.solve(game.level, 1, 99, 1)["example"]
	var q: Dictionary = sol0[0]
	var wrong := _legal_spot(game.level, q["type"], sol0)
	ok(not wrong.is_empty(), "casa errada na p01")
	var before: int = app.profile.hints
	UiDriver.place(game, [wrong])
	game.use_hint()
	eq(game.board.hint, q, "dica corrige a casa")
	eq(app.profile.hints, before - 1, "gastou 1")
	_close(app)


## Na Progressão, com `gtype` atrapalhando: pede para tirar, não marca casa, não gasta.
func _expect_blocker(app: Control, gtype: String, msg: String) -> void:
	var game: Control = app.game
	app.profile.mode = "progressao"
	var before: int = app.profile.hints
	game.use_hint()
	app.profile.mode = "teste"
	ok(game.board.hint.is_empty(), msg + ": não marca casa")
	ok(game.msg_label.text.begins_with("Dica: tire"), "%s: pede para tirar (%s)" % [msg, game.msg_label.text])
	ok(game.msg_label.text.contains(Guardians.GUARDIANS[gtype]["name"]), msg + ": nomeia o guardião")
	eq(app.profile.hints, before, msg + ": não gasta dica")


## Uma casa livre e válida para `gtype` que não é casa de nenhum guardião da solução.
func _legal_spot(lv: Dictionary, gtype: String, sol: Array) -> Dictionary:
	var used := {}
	for q in sol:
		used[q["cell"]] = true
	for y in Rules.SIZE:
		for x in Rules.SIZE:
			var c := Vector2i(x, y)
			if not used.has(c) and Rules.placement_error(lv, [], gtype, c) == "":
				return {"type": gtype, "cell": c, "dir": 0}
	return {}


func test_debug_nao_grava_progresso_de_fase_bloqueada() -> void:
	var app := _app()
	app.settings.debug = true
	var idx: int = app.chapter_range(2)[0]  # c2-01: bloqueada num perfil novo
	var id: String = app.levels[idx]["id"]
	ok(not app.profile.liberadas.has(id), "fase bloqueada no perfil")
	var stars_before: Dictionary = app.profile.stars.duplicate(true)
	var coins_before: int = app.profile.coins
	var open_before: Array = app.profile.liberadas.duplicate()
	var frags_before: Dictionary = app.profile.guardians.duplicate(true)
	app.play_level(idx)
	_at(app, "game", "debug abre a fase bloqueada")
	var game: Control = app.game
	UiDriver.place(game, Rules.solve(game.level, 1)["example"])
	game.resolve()
	ok(game.overlay_title.text.contains("★"), "venceu")
	eq(app.profile.stars, stars_before, "estrelas inalteradas")
	eq(app.profile.coins, coins_before, "moedas inalteradas")
	eq(app.profile.liberadas, open_before, "liberadas inalteradas")
	eq(app.profile.guardians, frags_before, "fragmentos e desbloqueios inalterados")
	ok(game.overlay_text.text.contains("progresso não salvo"), "aviso no resultado")
	_close(app)


## Alvo provável do Boto = casa do `charm` de Rules.resolve só com o Boto.
func test_alvo_provavel_do_boto() -> void:
	var app := _app()
	app.set_mode("teste")
	var game: Control = app.game
	var found := false
	for i in app.game_count:
		var lv: Dictionary = app.levels[i]
		if not (lv["hand"] as Array).has("boto"):
			continue
		app.play_level(i)
		var board: Control = game.board
		var near := Vector2i(-1, -1)
		var far := Vector2i(-1, -1)
		for y in Rules.SIZE:
			for x in Rules.SIZE:
				var c := Vector2i(x, y)
				if Rules.placement_error(lv, [], "boto", c) != "":
					continue
				var charm: Array = []
				for ev in Rules.resolve(lv, [{"type": "boto", "cell": c, "dir": 0}], 1)["events"]:
					if ev["kind"] == "charm":
						charm.append(ev["pos"])
				board.placements = [{"type": "boto", "cell": c, "dir": 0}]
				eq(board.boto_targets(), charm, "%s %s: alvo = charm" % [lv["id"], c])
				if charm.is_empty() and far.x < 0:
					far = c
				elif not charm.is_empty() and near.x < 0:
					near = c
		ok(near.x >= 0, lv["id"] + ": tem casa com alvo")
		if far.x >= 0:
			board.placements = [{"type": "boto", "cell": far, "dir": 0}]
			eq(board.boto_targets(), [], lv["id"] + ": sem invasor a 3 casas -> sem alvo")
			found = true
	ok(found, "alguma fase com Boto tem casa sem alvo")
	_close(app)


## Depois de resolver, a pré-visualização some (invasores fora da posição inicial) e volta
## no Tentar de novo; as pegadas do Curupira aparecem na resolução mesmo sem alcance.
func test_previsualizacao_so_antes_de_resolver() -> void:
	var app := _app()
	app.set_mode("teste")
	app.play_level(0)
	var game: Control = app.game
	ok(game.board.previewing(), "pré-visualização antes de resolver")
	UiDriver.place(game, Rules.solve(game.level, 1)["example"])
	game.resolve()
	ok(not game.board.previewing(), "sem pré-visualização no resultado")
	ok(not game.board.resolving, "resolução terminou")
	game.retry()
	ok(game.board.previewing(), "Tentar de novo volta a pré-visualização")
	app.settings.show_reach = false
	app.play_level(0)
	ok(not game.board.previewing(), "alcance desligado")
	_close(app)
