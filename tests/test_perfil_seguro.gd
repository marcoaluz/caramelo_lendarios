extends "res://tests/base_test.gd"
## PROGRESSAO §9.4: a gravação do perfil nunca perde o progresso. Só usa user://test_seguro_*.

const PATH := "user://test_seguro.cfg"
const SETTINGS := "user://test_seguro_ajustes.cfg"
const IDS := ["c1-01", "c1-02"]
const RUIM := "[perfil]\n\nversao=5\nmoedas=12"  # cortado no meio de "123" ou sem o resto


func _limpar() -> void:
	for p in [PATH, PATH + ".tmp", PATH + ".bak", SETTINGS, Profile.BACKUP_PATH]:
		if FileAccess.file_exists(p):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(p))


func _gravar(path: String, texto: String) -> void:
	var f := FileAccess.open(path, FileAccess.WRITE)
	f.store_string(texto)
	f.close()


func _perfil(moedas: int) -> Profile:
	var p := Profile.fresh("c1-01")
	p.coins = moedas
	return p


func _app() -> Control:
	var app: Control = load("res://scenes/main.tscn").instantiate()
	app.profile_path = PATH
	app.settings_path = SETTINGS
	app.legacy_path = "user://test_seguro_sem_legado.cfg"
	(Engine.get_main_loop() as SceneTree).root.add_child(app)
	return app


func test_salvar_guarda_a_versao_anterior_e_nao_deixa_temporario() -> void:
	_limpar()
	eq(_perfil(10).save_to(PATH), OK, "1ª gravação")
	ok(not FileAccess.file_exists(PATH + ".bak"), "sem anterior, sem cópia")
	eq(_perfil(20).save_to(PATH), OK, "2ª gravação")
	eq(int(Profile.load_from(PATH, IDS, "")["profile"].coins), 20, "o principal é o novo")
	eq(int(Profile.recover_from(PATH, IDS)["profile"].coins), 10, "a cópia é a anterior")
	ok(not FileAccess.file_exists(PATH + ".tmp"), "sem temporário")
	_limpar()


func test_gravacao_que_falha_nao_toca_no_principal() -> void:
	_limpar()
	_perfil(10).save_to(PATH)
	var antes := FileAccess.get_file_as_string(PATH)
	DirAccess.make_dir_absolute(ProjectSettings.globalize_path(PATH + ".tmp"))  # impede o temporário
	ok(_perfil(99).save_to(PATH) != OK, "devolve erro")
	eq(FileAccess.get_file_as_string(PATH), antes, "principal intacto")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(PATH + ".tmp"))
	_limpar()


func test_arquivo_estragado_nao_vira_a_copia_boa() -> void:
	_limpar()
	_perfil(10).save_to(PATH)
	_perfil(20).save_to(PATH)
	_gravar(PATH, "")
	_perfil(30).save_to(PATH)
	eq(int(Profile.recover_from(PATH, IDS)["profile"].coins), 10, "a cópia boa continua")
	_limpar()


func test_sem_copia_boa_nao_ha_o_que_recuperar() -> void:
	_limpar()
	eq(Profile.recover_from(PATH, IDS), {}, "sem arquivo")
	_gravar(PATH + ".bak", "lixo {{{")
	eq(Profile.recover_from(PATH, IDS), {}, "cópia ilegível")
	_limpar()


func test_troca_interrompida_termina_ao_abrir() -> void:
	_limpar()
	_perfil(40).save_to(PATH + ".tmp")
	Profile.finish_swap(PATH)
	eq(int(Profile.load_from(PATH, IDS, "")["profile"].coins), 40, "o temporário virou o principal")
	_perfil(50).save_to(PATH + ".tmp")
	Profile.finish_swap(PATH)
	eq(int(Profile.load_from(PATH, IDS, "")["profile"].coins), 40, "com o principal, o temporário não vale")
	for sobra in [PATH + ".tmp.bak", PATH + ".tmp.tmp"]:
		if FileAccess.file_exists(sobra):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(sobra))
	_limpar()


func test_jogo_abre_com_o_progresso_da_ultima_copia_boa() -> void:
	for estrago in ["", "isto não é um perfil {{{", RUIM.substr(0, 9)]:
		_limpar()
		_perfil(70).save_to(PATH)
		_perfil(80).save_to(PATH)
		_gravar(PATH, estrago)
		var app := _app()
		eq(int(app.profile.coins), 70, "voltou da cópia (%s)" % estrago.left(12))
		eq(app.home.msg_label.text, app.MSG_RECOVERED, "avisa o jogador")
		eq(int(Profile.load_from(PATH, IDS, "")["profile"].coins), 70, "o principal foi refeito")
		eq(FileAccess.get_file_as_string(Profile.BACKUP_PATH), estrago, "o arquivo ruim foi guardado")
		app.free()
	_limpar()


func test_inicio_avisa_quando_nao_consegue_salvar() -> void:
	_limpar()
	var app := _app()
	DirAccess.make_dir_absolute(ProjectSettings.globalize_path(PATH + ".tmp"))
	app.save()
	app.open_home()
	eq(app.home.msg_label.text, app.MSG_SAVE_FAILED, "avisa")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(PATH + ".tmp"))
	app.save()
	app.home.set_msg("")
	app.open_home()
	eq(app.home.msg_label.text, "", "salvou: sem aviso")
	app.free()
	_limpar()
