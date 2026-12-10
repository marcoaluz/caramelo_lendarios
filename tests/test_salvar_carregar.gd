extends "res://tests/base_test.gd"
## P20 tarefa 4 — Salvar/carregar pela interface real: joga 5 fases no modo Progressão,
## "fecha" o jogo (libera a cena), "abre" de novo com o mesmo arquivo e confere estrelas,
## moedas, fases liberadas e guardiões (PROGRESSAO §7 e §9).
## Usa só user://teste_salvar_*.cfg (apagados no começo e no fim); nunca o perfil real.

const UiDriver = preload("res://tools/ui_driver.gd")
const PROFILE := "user://teste_salvar_perfil.cfg"
const SETTINGS := "user://teste_salvar_ajustes.cfg"
const LEGACY := "user://teste_salvar_sem_legado.cfg"  # nunca existe: sem migração
const REAL_PROFILE := "user://perfil.cfg"
const IDS := ["p01", "p02", "p03", "p04", "p05"]


func _clean() -> void:
	for f in [PROFILE, SETTINGS, LEGACY]:
		if FileAccess.file_exists(f):
			DirAccess.remove_absolute(f)


## Abre o jogo com os caminhos isolados (não apaga nada: o perfil salvo continua).
func _open() -> Control:
	var app: Control = load("res://scenes/main.tscn").instantiate()
	app.profile_path = PROFILE
	app.legacy_path = LEGACY
	app.settings_path = SETTINGS
	var tree: SceneTree = Engine.get_main_loop()
	tree.root.add_child(app)  # _ready carrega fases, ajustes e perfil
	app.game.instant = true   # resolve sem esperar animação
	return app


## Fecha o jogo (tira da árvore e libera), como sair do app.
func _shut(app: Control) -> void:
	app.get_parent().remove_child(app)
	app.free()
	Engine.time_scale = 1.0


func _index(app: Control, id: String) -> int:
	for i in app.game_count:
		if app.levels[i]["id"] == id:
			return i
	return -1


## Joga a fase pela interface com a solução do solucionador; true se venceu.
func _play(app: Control, id: String, sol_override: Array = []) -> bool:
	var i := _index(app, id)
	ok(i >= 0, "fase %s existe" % id)
	app.open_chapters()
	app.open_levels(int(app.levels[i]["book"]))
	app.play_level(i)
	eq(app.current, "game", "%s abriu (liberada pela Progressão)" % id)
	var game: Control = app.game
	var sol: Array = sol_override if not sol_override.is_empty() else Rules.solve(game.level, 1)["example"]
	UiDriver.place(game, sol)
	game.resolve()
	ok(not game.busy and game.overlay.visible, "%s: painel de Resultado aberto" % id)
	var won: bool = game.overlay_title.text.contains("★")
	app.go_back()
	return won


## Posicionamento legal que perde (para testar que derrota não grava nada).
func _losing(lv: Dictionary) -> Array:
	var right: Dictionary = Rules.solve(lv, 1)["example"][0]
	for y in 6:
		for x in 6:
			var c := Vector2i(x, y)
			if c == right["cell"] or Rules.placement_error(lv, [], right["type"], c) != "":
				continue
			var p := {"type": right["type"], "cell": c, "dir": 0}
			if not Rules.resolve(lv, [p], 1)["win"]:
				return [p]
	return []


func test_jogar_cinco_fases_fechar_abrir_mantem_estrelas_e_moedas() -> void:
	_clean()
	var real_existed := FileAccess.file_exists(REAL_PROFILE)
	var real_mtime := FileAccess.get_modified_time(REAL_PROFILE) if real_existed else 0
	var real_text := FileAccess.get_file_as_string(REAL_PROFILE) if real_existed else ""

	# --- sessão 1: perfil novo, 5 fases, uma derrota, um replay e uma evolução
	var app := _open()
	eq(app.profile.mode, "progressao", "perfil novo no modo Progressão")
	eq(app.profile.coins, 0, "perfil novo sem moedas")
	eq(app.profile.liberadas, ["p01", "c1-01"], "só a p01 e a c1-01 liberadas (PROGRESSAO §21.3)")
	var lose := _losing(app.levels[_index(app, "p03")])
	for id in IDS:
		if id == "p03":
			ok(not lose.is_empty(), "achou um posicionamento que perde na p03")
			ok(not _play(app, id, lose), "p03: derrota de propósito")
			ok(not app.profile.stars.has("p03"), "derrota não grava estrela")
			eq(app.profile.coins, 60, "derrota não paga moedas")
		ok(_play(app, id), "%s: vitória" % id)
	ok(_play(app, "p01"), "p01 de novo: vitória")
	# PROGRESSAO §4: só estrela nova paga; 5 fases x 3★ x 10 = 150 e o replay paga 0.
	var expected_stars := {"p01": 3, "p02": 3, "p03": 3, "p04": 3, "p05": 3}
	eq(app.profile.stars, expected_stars, "3★ nas 5 fases (par usado)")
	eq(app.profile.coins, 150, "5 x 3★ x 10 moedas; replay não paga")
	app.open_guardians()
	app.guardians_screen.evolve("caramelo")  # PROGRESSAO §6: Nv1 -> Nv2 custa 25
	eq(app.profile.coins, 125, "evoluir o Caramelo gastou 25")
	eq(int(app.profile.guardians["caramelo"]["level"]), 2, "Caramelo Nv2")
	app.go_back()
	ok(app.profile.liberadas.has("p06"), "vencer a p05 liberou a p06")
	ok(not app.profile.liberadas.has("p07"), "p07 continua bloqueada")
	var before: Dictionary = app.profile.to_dict()
	_shut(app)

	# --- o arquivo no disco
	ok(FileAccess.file_exists(PROFILE), "perfil gravado em disco")
	var cf := ConfigFile.new()
	eq(cf.load(PROFILE), OK, "ConfigFile lê o perfil")
	eq(cf.get_value("perfil", "moedas", -1), 125, "[perfil] moedas no arquivo")
	eq(cf.get_value("fases", "estrelas", {}), expected_stars, "[fases] estrelas no arquivo")
	eq(int(cf.get_value("guardioes", "caramelo", {}).get("nivel", 0)), 2, "[guardioes] Caramelo Nv2 no arquivo")

	# --- sessão 2: abre o jogo de novo com o mesmo arquivo
	var app2 := _open()
	eq(app2.home.msg_label.text, "", "abriu sem mensagem de erro de perfil")
	eq(app2.profile.stars, expected_stars, "estrelas recarregadas")
	eq(app2.profile.coins, 125, "moedas recarregadas")
	eq(int(app2.profile.guardians["caramelo"]["level"]), 2, "nível do Caramelo recarregado")
	eq(app2.profile.to_dict(), before, "perfil inteiro igual ao de antes de fechar")
	ok(app2.is_open(_index(app2, "p06")), "p06 liberada depois de reabrir")
	ok(not app2.is_open(_index(app2, "p07")), "p07 bloqueada depois de reabrir")
	ok(_play(app2, "p06"), "continua jogando: p06 vence")
	eq(app2.profile.coins, 155, "p06 paga 30 em cima das 125 recarregadas")
	_shut(app2)

	# --- o perfil real do jogador não foi tocado
	eq(FileAccess.file_exists(REAL_PROFILE), real_existed, "user://perfil.cfg: existência intacta")
	if real_existed:
		eq(FileAccess.get_modified_time(REAL_PROFILE), real_mtime, "user://perfil.cfg: data intacta")
		eq(FileAccess.get_file_as_string(REAL_PROFILE), real_text, "user://perfil.cfg: conteúdo intacto")
	_clean()
