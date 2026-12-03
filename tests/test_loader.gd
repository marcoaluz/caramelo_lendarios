extends "res://tests/base_test.gd"
## Carregador de fases (RULES 9). Arquivos inválidos ficam em user://test_loader_tmp e são apagados.

const Loader = preload("res://scripts/level_loader.gd")
const TMP := "user://test_loader_tmp"


func _base() -> Dictionary:
	return {
		"id": "t01", "chapter": 0, "name": "Teste", "hint": "dica", "period": "dia",
		"map": ["......", "......", "......", "......", "......", "......"],
		"enemies": [{"type": "lenhador", "x": 3, "y": 1}],
		"hand": ["caramelo"], "par": 1,
	}


func _escreve(nome: String, d: Dictionary, sub := "") -> String:
	var dir := TMP if sub == "" else TMP.path_join(sub)
	DirAccess.make_dir_recursive_absolute(dir)
	var p := dir.path_join(nome + ".json")
	var f := FileAccess.open(p, FileAccess.WRITE)
	f.store_string(JSON.stringify(d))
	f.close()
	return p


func _limpa(dir := TMP) -> void:
	for f in DirAccess.get_files_at(dir):
		DirAccess.remove_absolute(dir.path_join(f))
	for d in DirAccess.get_directories_at(dir):
		_limpa(dir.path_join(d))
	DirAccess.remove_absolute(dir)


func _erro(d: Dictionary, trecho: String, msg: String) -> void:
	var lv := Loader.load_file(_escreve("x", d))
	ok(lv.has("error"), msg + ": deveria dar erro")
	if lv.has("error"):
		ok(String(lv["error"]).contains(trecho), "%s: mensagem '%s' sem '%s'" % [msg, lv["error"], trecho])
		ok(lv.has("path"), msg + ": erro sem path")
	_limpa()


func test_arquivo_valido_p01_carrega_sem_erro() -> void:
	var lv := Loader.load_file("res://data/levels/cap0_prototipo/p01.json")
	ok(not lv.has("error"), "p01 deveria ser válida")
	eq(lv["id"], "p01", "id")
	eq(lv["chapter"], 0, "chapter inteiro")
	eq(lv["par"], 1, "par inteiro")
	eq(lv["enemies"].size(), 2, "dois invasores")
	eq(lv["enemies"][0]["x"], 3, "x inteiro")


func test_fase_valida_temporaria_recebe_padroes() -> void:
	var lv := Loader.load_file(_escreve("x", _base()))
	_limpa()
	ok(not lv.has("error"), "fase válida")
	eq(lv["margin_cap"], 25.0, "margin_cap padrão")
	eq(lv["tutorial"], false, "tutorial padrão")
	ok(lv["meta"] is Dictionary, "meta padrão")


func test_carrega_por_id_p01() -> void:
	var lv := Loader.load_file("p01")
	ok(not lv.has("error"), "id p01 resolve")
	eq(lv["id"], "p01", "id")


func test_mapa_com_5_linhas_e_rejeitado() -> void:
	var d := _base()
	d["map"] = ["......", "......", "......", "......", "......"]
	_erro(d, "mapa com 5 linhas", "mapa 5 linhas")


func test_mapa_com_linha_de_5_colunas_e_rejeitado() -> void:
	var d := _base()
	d["map"] = ["......", ".....", "......", "......", "......", "......"]
	_erro(d, "linha 2 do mapa tem 5 colunas", "mapa 5 colunas")


func test_simbolo_x_no_mapa_e_rejeitado() -> void:
	var d := _base()
	d["map"] = ["......", "..X...", "......", "......", "......", "......"]
	_erro(d, "símbolo inválido 'X'", "símbolo X")


func test_invasor_na_pedra_e_rejeitado() -> void:
	var d := _base()
	d["map"] = ["......", "...#..", "......", "......", "......", "......"]
	_erro(d, "casa não permitida", "invasor na pedra")


func test_tipo_de_invasor_desconhecido_e_rejeitado() -> void:
	var d := _base()
	d["enemies"] = [{"type": "dragao", "x": 3, "y": 1}]
	_erro(d, "tipo de invasor desconhecido 'dragao'", "tipo desconhecido")


func test_par_zero_e_rejeitado() -> void:
	var d := _base()
	d["par"] = 0
	_erro(d, "par 0 fora do intervalo", "par 0")


func test_par_maior_que_a_mao_e_rejeitado() -> void:
	var d := _base()
	d["par"] = 2
	_erro(d, "par 2 fora do intervalo 1 a 1", "par > mão")


func test_periodo_invalido_e_rejeitado() -> void:
	var d := _base()
	d["period"] = "tarde"
	_erro(d, "período inválido 'tarde'", "período")


## P13 (RULES 6.1-6.2): só "dia" ou "noite" exatos; maiúscula, número e null são recusados
func test_periodo_fora_de_dia_ou_noite_e_rejeitado() -> void:
	for v in ["tarde", "Noite", 1, null]:
		var d := _base()
		d["period"] = v
		_erro(d, "período inválido", "período %s" % str(v))


## P13 (RULES 6.1): a chave é opcional; ausente vira "dia" na fase normalizada
func test_periodo_ausente_vira_dia() -> void:
	var d := _base()
	d.erase("period")
	var lv := Loader.load_file(_escreve("x", d))
	_limpa()
	ok(not lv.has("error"), "fase sem period carrega (%s)" % str(lv.get("error", "")))
	eq(lv.get("period"), "dia", "period preenchido com dia")


func test_periodo_noite_carrega_e_fica_noite() -> void:
	var d := _base()
	d["period"] = "noite"
	var lv := Loader.load_file(_escreve("x", d))
	_limpa()
	ok(not lv.has("error"), "fase de noite carrega")
	eq(lv.get("period"), "noite", "period noite")


func test_chave_obrigatoria_ausente_e_rejeitada() -> void:
	var d := _base()
	d.erase("hint")
	_erro(d, "falta a chave obrigatória 'hint'", "sem hint")


func test_arquivo_inexistente_devolve_erro() -> void:
	var lv := Loader.load_file("user://test_loader_tmp/nao_existe.json")
	ok(lv.has("error"), "erro")
	ok(String(lv["error"]).contains("arquivo não existe"), "mensagem")


func test_id_duplicado_no_capitulo_marca_segunda_como_erro() -> void:
	_escreve("a", _base(), "cap")
	_escreve("b", _base(), "cap")
	var lista := Loader.load_chapter(TMP.path_join("cap"))
	var validas := Loader.valid_only(lista)
	_limpa()
	eq(lista.size(), 2, "as duas entradas aparecem")
	eq(validas.size(), 1, "só uma válida")
	var erros_n := 0
	for lv in lista:
		if lv.has("error"):
			erros_n += 1
			ok(String(lv["error"]).contains("id 't01' repetido no capítulo"), "mensagem de id repetido: " + lv["error"])
	eq(erros_n, 1, "uma entrada de erro")


func test_capitulo_inclui_fase_invalida_como_erro() -> void:
	var ruim := _base()
	ruim["id"] = "t02"
	ruim["par"] = 0
	_escreve("a", _base(), "cap")
	_escreve("b", ruim, "cap")
	var lista := Loader.load_chapter(TMP.path_join("cap"))
	_limpa()
	eq(lista.size(), 2, "inclui a inválida")
	eq(Loader.valid_only(lista).size(), 1, "valid_only filtra")


func test_chapters_ignora_pastas_com_underscore() -> void:
	DirAccess.make_dir_recursive_absolute(TMP.path_join("cap1"))
	DirAccess.make_dir_recursive_absolute(TMP.path_join("_rascunho"))
	var dirs := Loader.chapters(TMP)
	_limpa()
	eq(dirs.size(), 1, "só uma pasta")
	ok(dirs.has(TMP.path_join("cap1")), "cap1 listado")
	ok(not dirs.has(TMP.path_join("_rascunho")), "_rascunho ignorado")


func test_chapters_real_nao_lista_candidatas() -> void:
	for d in Loader.chapters():
		ok(not String(d).get_file().begins_with("_"), "pasta com _ listada: " + d)
