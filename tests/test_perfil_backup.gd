extends "res://tests/base_test.gd"
## Cópia do perfil ruim antes de começar um novo (PROGRESSAO §9.3). A interface só salva o
## perfil novo se Profile.backup devolver OK. Só usa user://test_backup_*.cfg.

const ORIG := "user://test_backup_ruim.cfg"
const DEST := "user://test_backup_antigo.cfg"


func apagar(path: String) -> void:
	if FileAccess.file_exists(path):
		DirAccess.remove_absolute(path)


func test_backup_copia_o_arquivo_ruim_e_sobrescreve() -> void:
	apagar(ORIG)
	apagar(DEST)
	var f := FileAccess.open(DEST, FileAccess.WRITE)
	f.store_string("velho")
	f.close()
	f = FileAccess.open(ORIG, FileAccess.WRITE)
	f.store_string("isto não é um perfil {{{")
	f.close()
	eq(Profile.backup(ORIG, DEST), OK, "cópia OK")
	eq(FileAccess.get_file_as_string(DEST), "isto não é um perfil {{{", "conteúdo copiado, sobrescrevendo")
	eq(FileAccess.get_file_as_string(ORIG), "isto não é um perfil {{{", "original intacto")
	apagar(ORIG)
	apagar(DEST)


func test_backup_sem_arquivo_falha() -> void:
	apagar(ORIG)
	apagar(DEST)
	ok(Profile.backup(ORIG, DEST) != OK, "sem arquivo: não é OK")
	ok(not FileAccess.file_exists(DEST), "nada criado")


func test_backup_para_destino_invalido_falha() -> void:
	apagar(ORIG)
	var f := FileAccess.open(ORIG, FileAccess.WRITE)
	f.store_string("x")
	f.close()
	ok(Profile.backup(ORIG, "user://pasta_que_nao_existe_p17/antigo.cfg") != OK, "destino inválido: não é OK")
	eq(FileAccess.get_file_as_string(ORIG), "x", "original intacto")
	apagar(ORIG)
