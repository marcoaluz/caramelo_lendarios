extends "res://tests/base_test.gd"
## Toque no guardião recém-posicionado (CARTOES §4.1) e botão Voltar do Android (§7.10).

const Econ = preload("res://scripts/progress/economy.gd")
const Kit = preload("res://scripts/ui/ui_kit.gd")

const PROFILE := "user://teste_toque_perfil.cfg"
const SETTINGS := "user://teste_toque_ajustes.cfg"
const LEGACY := "user://teste_toque_sem_legado.cfg"
const TELEMETRY := "user://teste_toque_ajustes_telemetria.cfg"


func _app() -> Control:
	_clean()
	var app: Control = load("res://scenes/main.tscn").instantiate()
	app.profile_path = PROFILE
	app.legacy_path = LEGACY
	app.settings_path = SETTINGS
	Engine.get_main_loop().root.add_child(app)
	app.game.instant = true
	app.set_mode(Econ.MODE_TEST)
	return app


func _close(app: Control) -> void:
	app.get_parent().remove_child(app)
	app.free()
	Engine.time_scale = 1.0
	Kit.set_art(false)
	_clean()


func _clean() -> void:
	for p in [PROFILE, SETTINGS, LEGACY, TELEMETRY]:
		if FileAccess.file_exists(p):
			DirAccess.remove_absolute(p)


## c1 com Caramelo e mais guardiões; o Caramelo posicionado numa casa livre.
func _placed_in_big_hand(app: Control) -> Vector2i:
	for i in app.game_count:
		var h: Array = app.levels[i]["hand"]
		if h.has("caramelo") and h.size() >= 2:
			app.play_level(i)
			break
	var game: Control = app.game
	game.select("caramelo")
	for y in Rules.SIZE:
		for x in Rules.SIZE:
			var c := Vector2i(x, y)
			if Rules.placement_error(game.level, [], "caramelo", c, -1) == "":
				game.tap_cell(c)
				return c
	return Vector2i(-1, -1)


func test_toque_no_recem_posicionado_gira_como_a_mensagem_diz() -> void:
	var app := _app()
	var c := _placed_in_big_hand(app)
	var game: Control = app.game
	ok(game.selected != "caramelo", "a seleção passou para o próximo da mão")
	ok(game.msg_label.text.ends_with("Toque nele para girar."), "mensagem: " + game.msg_label.text)
	var dir := int(game.board.placements[0]["dir"])
	for n in 2:
		game.tap_cell(c)
		eq(game.placement_index("caramelo"), 0, "continua no tabuleiro (toque %d)" % (n + 1))
		eq(int(game.board.placements[0]["dir"]), (dir + n + 1) % 4, "gira (toque %d)" % (n + 1))
	_close(app)


func test_depois_de_escolher_outro_na_mao_o_toque_devolve() -> void:
	var app := _app()
	var c := _placed_in_big_hand(app)
	var game: Control = app.game
	game.select(game.selected)
	game.tap_cell(c)
	eq(game.placement_index("caramelo"), -1, "voltou para a mão")
	_close(app)


func _free_cell(game: Control, gid: String) -> Vector2i:
	for y in Rules.SIZE:
		for x in Rules.SIZE:
			var c := Vector2i(x, y)
			if Rules.placement_error(game.level, game.board.placements, gid, c, game.placement_index(gid)) == "":
				return c
	return Vector2i(-1, -1)


func test_arrastado_tambem_gira_com_outro_selecionado() -> void:
	var app := _app()
	var c := _placed_in_big_hand(app)
	var game: Control = app.game
	app.settings.arrastar = true
	game.select(game.selected)  # acaba o estado do posicionamento
	var to := Vector2i(-1, -1)
	for y in Rules.SIZE:
		for x in Rules.SIZE:
			if to.x < 0 and Vector2i(x, y) != c and Rules.placement_error(game.level, game.board.placements, "caramelo", Vector2i(x, y), 0) == "":
				to = Vector2i(x, y)
	game.drag_placed(c, to)
	ok(game.selected != "caramelo", "outro selecionado")
	eq(game.board.placements[0]["cell"], to, "arrastou")
	var dir := int(game.board.placements[0]["dir"])
	game.tap_cell(to)
	eq(game.placement_index("caramelo"), 0, "continua no tabuleiro")
	eq(int(game.board.placements[0]["dir"]), (dir + 1) % 4, "gira")
	_close(app)


func test_arrastado_da_mao_gira() -> void:
	var app := _app()
	_placed_in_big_hand(app)
	var game: Control = app.game
	app.settings.arrastar = true
	game._on_clear()
	var c := _free_cell(game, "caramelo")
	game.drag_from_hand("caramelo", c)
	var dir := int(game.board.placements[0]["dir"])
	game.tap_cell(c)
	eq(game.placement_index("caramelo"), 0, "continua no tabuleiro")
	eq(int(game.board.placements[0]["dir"]), (dir + 1) % 4, "gira")
	_close(app)


## `chosen` = o Caramelo está escolhido na mão (sem isso, a seleção já passou ao próximo).
func _hint_out_case(id: String, chosen: bool) -> void:
	var app := _app()
	for i in app.game_count:
		if app.levels[i]["id"] == id:
			app.play_level(i)
	var game: Control = app.game
	game.select("caramelo")
	game.tap_cell(_free_cell(game, "caramelo"))
	if chosen:
		game.select("caramelo")
	var tag := "%s (escolhido: %s)" % [id, chosen]
	eq(game.selected == "caramelo", chosen, tag + ": seleção")
	game.use_hint()
	eq(game.msg_label.text, "Dica: tire o Caramelo do tabuleiro.", tag)
	var at: Vector2i = game.board.placements[game.placement_index("caramelo")]["cell"]
	game.tap_cell(at)
	eq(game.placement_index("caramelo"), -1, tag + ": o toque tira")
	# reposicionado: acabou a ordem de tirar, o toque gira de novo
	game.tap_cell(at)
	game.tap_cell(at)
	eq(game.placement_index("caramelo") >= 0, true, tag + ": reposicionado, o toque gira")
	ok(game.msg_label.text.begins_with("Caramelo virou para"), tag + ": " + game.msg_label.text)
	_close(app)


func test_dica_que_manda_tirar_faz_o_toque_devolver() -> void:
	for id in ["c2-15", "c2-17"]:
		_hint_out_case(id, false)
		_hint_out_case(id, true)


func test_android_nao_fecha_o_app_sozinho_no_voltar() -> void:
	eq(ProjectSettings.get_setting("application/config/quit_on_go_back"), false, "quit_on_go_back desligado")


func test_voltar_na_inicial_sai_so_no_android() -> void:
	var app := _app()
	var quits := [0]
	app.quit_handler = func(): quits[0] += 1
	app.feature_check = func(_f): return false
	app.open_home()
	app.go_back()
	eq(quits[0], 0, "fora do Android o Voltar na inicial não sai")
	app.feature_check = func(f): return f == "android"
	app.open_settings()
	app.go_back()
	eq(app.current, "home", "de Configurações volta à inicial")
	eq(quits[0], 0, "sem sair")
	app.home.energy_panel.open()
	app.go_back()
	eq(app.home.energy_panel.visible, false, "primeiro fecha o painel de energia")
	eq(quits[0], 0, "sem sair com painel aberto")
	app.go_back()
	eq(quits[0], 1, "na inicial sem painel, sai")
	_close(app)
