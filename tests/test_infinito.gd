extends "res://tests/base_test.gd"
## Modo Infinito (P26): docs/INFINITO.md e docs/PROGRESSAO.md §9 e §16.
## Escrito antes do código (TDD): a API nova é acessada por load/get/set/has_method/call, nunca
## direto, para o arquivo carregar mesmo sem a implementação. Gerador, bloco_1.json e
## Rules.solve_work já existem (solver-engineer).
## As 300 fases no solucionador ficam com `bash tools/godot.sh validate` (infinite --check).
##
## Interface esperada
##   scripts/infinite/infinite.gd   class_name Infinite (INFINITO §1, §6, §7):
##       SEED, TOTAL, BAND_SIZE, COINS_PER_WIN, MAX_SOLS, MARGIN_CAP, MAX_TRIES, SOLVE_CAP_S, ROOT
##       static required_book(n) -> int
##       static lock_message(profile, n, last_ids: Array) -> String
##       static record_win(profile, n: int, stars: int, used := []) -> Dictionary
##           {"coins", "first", "fragments", "unlocked"}  (PROGRESSAO §22.5)
##   LevelLoader.load_infinite(n, seed := Infinite.SEED, root := Infinite.ROOT) -> Dictionary
##   Profile: inf_seed, inf_current, inf_best, inf_stars (to_dict, [infinito]); versão 4
##   Interface: botão "Modo Infinito" na Início; app.current == "game"; game.title_label,
##   game.level, game.overlay_*; botões do Resultado achados pelo texto.

const INF_PATH := "res://scripts/infinite/infinite.gd"
const PROFILE_PATH := "res://scripts/progress/profile.gd"
const ECON_PATH := "res://scripts/progress/economy.gd"
const LOADER_PATH := "res://scripts/level_loader.gd"
const GEN_SCRIPT := "res://tools/generate_infinite.gd"
const BLOCK := "res://data/infinite/bloco_1.json"
const UiDriver = preload("res://tools/ui_driver.gd")
const Guardians = preload("res://scripts/data/guardians.gd")

const ARQ := "user://teste_infinito_%s.cfg"
const GEN_DIR := "user://teste_infinito_gen_%s"
const LOADER_DIR := "user://teste_infinito_loader"
const NAV_PROFILE := "user://teste_infinito_perfil.cfg"
const NAV_SETTINGS := "user://teste_infinito_ajustes.cfg"
const NAV_LEGACY := "user://teste_infinito_sem_legado.cfg"
const GEN_N := 8

const MSG_LOCK_MATA := "Vença A Mata na campanha para abrir o Modo Infinito."
const MSG_LOCK_101 := "Fase 101 do Infinito: vença O Rio na campanha para seguir."
const MSG_LOCK_201 := "Fase 201 do Infinito: vença O Interior na campanha para seguir."
const MSG_EVOLVED := "Venceu com guardião evoluído. Desligue a evolução para mais estrelas."
const MSG_ALL_DONE := "Você venceu as 300 fases do Infinito!"

## INFINITO §2: [mão, par, invasores, conteúdo] das faixas 1..12.
const CURVE := [
	[1, 1, 2, 1], [1, 1, 3, 1], [2, 1, 3, 1], [2, 2, 3, 1],
	[2, 2, 3, 2], [3, 2, 3, 2], [3, 2, 4, 2], [3, 3, 4, 2],
	[3, 3, 4, 3], [4, 3, 4, 3], [4, 3, 5, 3], [4, 3, 6, 3],
]
## INFINITO §3.
const MATA := ["batatao", "boitata", "caramelo", "curupira", "iara", "saci"]
const RIO_NEW := ["boto", "cobra", "galafuz"]
const INTERIOR_NEW := ["lobisomem", "mae_de_ouro", "mula"]

static var _block: Dictionary = {}


# ---------------------------------------------------------------- helpers

func apagar(path: String) -> void:
	if FileAccess.file_exists(path):
		DirAccess.remove_absolute(path)


func bloco() -> Dictionary:
	if _block.is_empty():
		var v: Variant = JSON.parse_string(FileAccess.get_file_as_string(BLOCK))
		if v is Dictionary:
			_block = v
	return _block


func fases() -> Array:
	var out: Array = bloco().get("levels", [])
	eq(out.size(), 300, "bloco_1.json tem 300 fases")
	return out


## Fase n do bloco pronta para Rules, sem depender de load_infinite.
func fase_inf(n: int) -> Dictionary:
	var raw: Dictionary = bloco()["levels"][n - 1]
	return LevelLoader.normalize(raw, "%s#%d" % [BLOCK, n])


## meta.example no formato de posicionamento.
func exemplo(n: int) -> Array:
	var out: Array = []
	var raw: Dictionary = bloco()["levels"][n - 1]
	for p in raw["meta"]["example"]:
		out.append(g(str(p["type"]), int(p["x"]), int(p["y"]), int(p["dir"])))
	return out


## Script Infinite, ou null (com a falha registrada).
func inf():
	if not ResourceLoader.exists(INF_PATH):
		ok(false, "script %s não existe" % INF_PATH)
		return null
	return load(INF_PATH)


func novo():
	return load(PROFILE_PATH).fresh("p01")


## Perfil novo com os campos v4, ou null.
func perfil_v4():
	var p = novo()
	for campo in ["inf_seed", "inf_current", "inf_best", "inf_stars"]:
		if not (campo in p):
			ok(false, "Profile sem o campo v4 '%s'" % campo)
			return null
	return p


## Id da última fase de cada capítulo de GAME_CHAPTERS.
func ultimos() -> Array:
	var out := ["", "", "", ""]
	for lv in LevelLoader.load_game():
		out[int(lv["book"])] = str(lv["id"])
	return out


# ---------------------------------------------------------------- gerador: determinismo

## Roda o gerador pela linha de comando (sem teclado) e devolve o texto do arquivo.
func _gerar(semente: int, pasta: String) -> String:
	var arquivo := pasta.path_join("bloco_%d.json" % semente)
	apagar(arquivo)
	var out: Array = []
	var code := OS.execute(OS.get_executable_path(), [
		"--headless", "--path", ProjectSettings.globalize_path("res://"),
		"--script", GEN_SCRIPT, "--", str(semente), str(GEN_N), "--out", pasta,
	], out, true)
	eq(code, 0, "gerador da semente %d terminou com 0" % semente)
	var texto := FileAccess.get_file_as_string(arquivo)
	apagar(arquivo)
	if DirAccess.dir_exists_absolute(pasta):
		DirAccess.remove_absolute(pasta)
	return texto


## Linhas de fase do arquivo, sem a vírgula do fim.
func _linhas_de_fase(texto: String) -> Array:
	var out: Array = []
	for l in texto.split("\n"):
		var s := l.strip_edges().trim_suffix(",")
		if s.begins_with("{\""):
			out.append(s)
	return out


func test_mesma_semente_da_o_mesmo_arquivo_e_o_comeco_do_bloco_do_jogo() -> void:
	var a := _gerar(1, GEN_DIR % "a")
	var b := _gerar(1, GEN_DIR % "b")
	ok(a != "", "gravou o arquivo no --out")
	ok(a == b, "mesma semente = arquivo idêntico byte a byte")
	var novas := _linhas_de_fase(a)
	eq(novas.size(), GEN_N, "n fases geradas")
	var do_jogo := _linhas_de_fase(FileAccess.get_file_as_string(BLOCK))
	eq(novas, do_jogo.slice(0, GEN_N), "a fase k não depende de n: iguais às primeiras de bloco_1.json")


func test_semente_diferente_da_bloco_diferente() -> void:
	var texto := _gerar(2, GEN_DIR % "c")
	var outras := _linhas_de_fase(texto)
	eq(outras.size(), GEN_N, "n fases geradas")
	var v: Variant = JSON.parse_string(texto)
	if not v is Dictionary:
		ok(false, "arquivo gerado não é JSON")
		return
	eq(int(v["seed"]), 2, "semente no cabeçalho")
	var mapas_a: Array = []
	var mapas_b: Array = []
	for i in mini(GEN_N, outras.size()):
		mapas_a.append(bloco()["levels"][i]["map"])
		mapas_b.append(v["levels"][i]["map"])
	ok(mapas_a != mapas_b, "mapas diferentes entre as sementes 1 e 2")


# ---------------------------------------------------------------- bloco do jogo

func test_bloco_tem_300_fases_com_ids_em_sequencia() -> void:
	var b := bloco()
	eq(int(b.get("format", 0)), 1, "format")
	eq(int(b.get("seed", 0)), 1, "seed")
	eq(int(b.get("count", 0)), 300, "count")
	var ruins: Array = []
	var lista := fases()
	for i in lista.size():
		var lv: Dictionary = lista[i]
		var n := i + 1
		var faixa := floori((n - 1) / 25.0) + 1
		if lv.get("id") != "inf-%04d" % n or int(lv.get("n", 0)) != n or int(lv.get("band", 0)) != faixa \
				or lv.get("infinite") != true or lv.get("name") != "Fase %d" % n \
				or LevelLoader.validate(lv) != "":
			ruins.append(n)
	eq(ruins, [], "id, n, band, infinite, name e esquema em sequência")


func test_curva_exata_por_faixa_e_nunca_cai() -> void:
	var ruins: Array = []
	var medias_mao: Array = []
	var medias_inv: Array = []
	var lista := fases()
	for faixa in 12:
		var esperado: Array = CURVE[faixa]
		var soma_mao := 0
		var soma_inv := 0
		for lv in lista.slice(faixa * 25, (faixa + 1) * 25):
			var mao: int = (lv["hand"] as Array).size()
			var invs: int = (lv["enemies"] as Array).size()
			soma_mao += mao
			soma_inv += invs
			if mao != esperado[0] or int(lv["par"]) != esperado[1] or invs != esperado[2] \
					or int(lv["chapter"]) != esperado[3]:
				ruins.append(lv["id"])
		medias_mao.append(soma_mao / 25.0)
		medias_inv.append(soma_inv / 25.0)
	eq(ruins, [], "mão, par, invasores e conteúdo exatos por faixa")
	for i in range(1, 12):
		ok(medias_mao[i] >= medias_mao[i - 1], "média de mão caiu na faixa %d" % (i + 1))
		ok(medias_inv[i] >= medias_inv[i - 1], "média de invasores caiu na faixa %d" % (i + 1))


func test_mao_de_4_so_a_partir_da_fase_226() -> void:
	var primeira := 0
	for lv in fases():
		if (lv["hand"] as Array).size() >= 4:
			primeira = int(lv["n"])
			break
	eq(primeira, 226, "primeira mão de 4")


func test_nenhum_et_e_mao_sem_repetidos_dentro_do_conteudo() -> void:
	var ruins: Array = []
	for lv in fases():
		var pool: Array = MATA.duplicate()
		if int(lv["chapter"]) >= 2:
			pool.append_array(RIO_NEW)
		if int(lv["chapter"]) >= 3:
			pool.append_array(INTERIOR_NEW)
		var vistos := {}
		for gid in lv["hand"]:
			if gid == "et_varginha" or not pool.has(gid) or vistos.has(gid):
				ruins.append("%s:%s" % [lv["id"], gid])
			vistos[gid] = true
	eq(ruins, [], "sem ET, sem guardião fora do conteúdo, sem repetido")


## INFINITO §3 regra 4: a mão tem guardião novo do capítulo e ele age ("toda fase do Rio usa um
## guardião do Rio"). Basta uma solução em Poder 1 de tamanho par com um deles; o solucionador só
## roda nas poucas fases cujo meta.example não usa nenhum.
func test_ancora_do_conteudo_esta_na_mao_e_alguma_solucao_a_usa() -> void:
	var sem_na_mao: Array = []
	var nunca_age: Array = []
	for lv in fases():
		var cap := int(lv["chapter"])
		var novos: Array = MATA if cap == 1 else (RIO_NEW if cap == 2 else INTERIOR_NEW)
		if cap == 1 and int(lv["par"]) == 1:
			novos = novos.filter(func(x): return x != "curupira")
		if not (lv["hand"] as Array).any(func(x): return novos.has(x)):
			sem_na_mao.append(lv["id"])
		if cap == 1 or (lv["meta"]["example"] as Array).any(func(p): return novos.has(p["type"])):
			continue
		if not _alguma_solucao_usa(fase_inf(int(lv["n"])), novos):
			nunca_age.append(lv["id"])
	eq(sem_na_mao, [], "guardião novo do conteúdo na mão")
	eq(nunca_age, [], "fases em que nenhuma solução usa guardião novo do capítulo")


func _alguma_solucao_usa(lv: Dictionary, novos: Array) -> bool:
	var mao: Array = lv["hand"]
	for mascara in range(1, 1 << mao.size()):
		var sub: Array = []
		for i in mao.size():
			if mascara & (1 << i):
				sub.append(mao[i])
		if sub.size() != int(lv["par"]) or not sub.any(func(x): return novos.has(x)):
			continue
		var copia := lv.duplicate(true)
		copia["hand"] = sub
		if not Rules.solutions(copia, 1, 1).is_empty():
			return true
	return false


func test_sem_repetir_mapa_e_mao_no_bloco_na_campanha_nem_no_desafio() -> void:
	var vistos := {}
	for lv in LevelLoader.load_game():
		vistos[_chave(lv)] = lv["id"]
	for f in DirAccess.get_files_at("res://data/daily"):
		if f.ends_with(".json"):
			var v: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/daily/" + f))
			for lv in v["levels"]:
				vistos[_chave(lv)] = lv["id"]
	ok(vistos.size() > 100, "campanha e desafio lidos")
	var repetidas: Array = []
	for lv in fases():
		var k := _chave(lv)
		if vistos.has(k):
			repetidas.append("%s=%s" % [lv["id"], vistos[k]])
		vistos[k] = lv["id"]
	eq(repetidas, [], "mapa + mão repetidos")


func _chave(lv: Dictionary) -> String:
	var mao: Array = (lv["hand"] as Array).duplicate()
	mao.sort()
	return JSON.stringify([lv["map"], mao])


# ---------------------------------------------------------------- solucionador

## INFINITO §4.5: amostra fixa n = 15, 30, ..., 300. De quebra, a dica do arquivo (§5.1) vence.
func test_amostra_de_20_fases_resolve_em_ate_5_s_e_a_dica_vence() -> void:
	for n in range(15, 301, 15):
		var lv := fase_inf(n)
		var t0 := Time.get_ticks_msec()
		var r: Dictionary = Rules.solve(lv, 1)
		var ms := Time.get_ticks_msec() - t0
		ok(ms <= 5000, "inf-%04d: solve levou %d ms" % [n, ms])
		ok(r["complete"] and int(r["count"]) >= 1 and int(r["count"]) <= 3, "inf-%04d: 1 a 3 soluções" % n)
		ok(Rules.resolve(lv, exemplo(n), 1)["win"], "inf-%04d: meta.example vence em Poder 1" % n)


func test_solve_work_devolve_o_mesmo_que_solve() -> void:
	for n in [1, 101, 160]:
		var lv := fase_inf(n)
		for poder in [1, 2]:
			var a: Dictionary = Rules.solve(lv, poder)
			var b: Dictionary = Rules.solve_work(lv, poder)
			for k in ["par", "count", "example", "by_size", "complete"]:
				eq(str(b[k]), str(a[k]), "inf-%04d P%d: %s" % [n, poder, k])
			ok(int(b["work"]) > 0, "contou trabalho")
			eq(b["over_cap"], false, "sem teto")
			eq(Rules.solve_work(lv, poder)["work"], b["work"], "contador determinístico")


func test_solve_work_para_quando_passa_do_teto() -> void:
	var r: Dictionary = Rules.solve_work(fase_inf(160), 1, 1)
	eq(r["over_cap"], true, "passou do teto")
	eq(r["complete"], false, "busca incompleta")


# ---------------------------------------------------------------- constantes e carregador

func test_constantes_do_infinito() -> void:
	var I = inf()
	if I == null:
		return
	var esperado := {
		"SEED": 1, "TOTAL": 300, "BAND_SIZE": 25, "COINS_PER_WIN": 5, "MAX_SOLS": 3,
		"MARGIN_CAP": 25, "MAX_TRIES": 4000, "SOLVE_CAP_S": 5, "ROOT": "res://data/infinite",
	}
	for k in esperado:
		eq(I.get(k), esperado[k], "Infinite.%s" % k)


## LevelLoader.load_infinite, ou {} com a falha registrada.
func carregar(args: Array) -> Dictionary:
	var ll: Object = load(LOADER_PATH).new()
	if not ll.has_method("load_infinite"):
		ok(false, "falta LevelLoader.load_infinite")
		return {}
	return ll.callv("load_infinite", args)


func test_carregador_devolve_a_fase_normalizada_com_n_e_faixa() -> void:
	for n in [1, 300]:
		var lv := carregar([n])
		if lv.is_empty():
			return
		ok(not lv.has("error"), "sem erro: %s" % str(lv.get("error", "")))
		eq(lv.get("id"), "inf-%04d" % n, "id")
		eq(lv.get("n"), n, "n inteiro")
		eq(lv.get("band"), 1 if n == 1 else 12, "band inteiro")
		eq(typeof(lv.get("par")), TYPE_INT, "par normalizado")
		eq(lv.get("path"), "res://data/infinite/bloco_1.json#%d" % n, "path")
		ok(Rules.resolve(lv, exemplo(n), 1)["win"], "fase jogável")


func test_carregador_erros_com_as_mensagens_do_doc() -> void:
	DirAccess.make_dir_recursive_absolute(LOADER_DIR)
	var arq := LOADER_DIR + "/bloco_7.json"
	apagar(arq)
	var r := carregar([1, 7, LOADER_DIR])
	if r.is_empty():
		DirAccess.remove_absolute(LOADER_DIR)
		return
	eq(r.get("error"), "%s: bloco do Modo Infinito não existe." % arq, "arquivo ausente")
	_gravar(arq, "{\"fases\": []}")
	eq(carregar([1, 7, LOADER_DIR]).get("error"),
		"%s: JSON inválido (esperava {\"levels\": [...]})." % arq, "sem levels")
	apagar(arq)
	var arq8 := LOADER_DIR + "/bloco_8.json"  # outro nome: o carregador pode ter cache
	var ruim: Dictionary = bloco()["levels"][0].duplicate(true)
	ruim["par"] = 9
	_gravar(arq8, JSON.stringify({"levels": [ruim]}))
	for n in [0, 2]:
		eq(carregar([n, 8, LOADER_DIR]).get("error"), "%s: sem a fase %d." % [arq8, n], "sem a fase %d" % n)
	var e: Dictionary = carregar([1, 8, LOADER_DIR])
	eq(e.get("error"), "%s#1: %s" % [arq8, LevelLoader.validate(ruim)], "erro de esquema")
	ok(e.has("path"), "erro tem path")
	apagar(arq8)
	DirAccess.remove_absolute(LOADER_DIR)


func _gravar(path: String, texto: String) -> void:
	var f := FileAccess.open(path, FileAccess.WRITE)
	f.store_string(texto)
	f.close()


# ---------------------------------------------------------------- perfil v4

func test_perfil_novo_comeca_o_infinito_na_fase_1_no_formato_v4() -> void:
	eq(load(ECON_PATH).get("FORMAT_VERSION"), 6, "FORMAT_VERSION = 6")
	var p = perfil_v4()
	if p == null:
		return
	eq(p.get("inf_seed"), 1, "semente")
	eq(p.get("inf_current"), 1, "atual")
	eq(p.get("inf_best"), 0, "melhor")
	eq(p.get("inf_stars"), {}, "estrelas")
	var d: Dictionary = p.to_dict()
	for k in ["inf_seed", "inf_current", "inf_best", "inf_stars"]:
		ok(d.has(k), "to_dict sem %s" % k)


func test_salvar_e_carregar_guarda_a_secao_infinito() -> void:
	var p = perfil_v4()
	if p == null:
		return
	var path := ARQ % "ida_volta"
	apagar(path)
	p.set("inf_best", 12)
	p.set("inf_current", 13)
	p.set("inf_stars", {"inf-0001": 3, "inf-0002": 2})
	p.save_to(path)
	var cf := ConfigFile.new()
	eq(cf.load(path), OK, "ConfigFile lê")
	eq(cf.get_value("perfil", "versao", -1), 6, "versao=6")
	eq(cf.get_value("infinito", "semente", -1), 1, "[infinito] semente")
	eq(cf.get_value("infinito", "atual", -1), 13, "[infinito] atual")
	eq(cf.get_value("infinito", "melhor", -1), 12, "[infinito] melhor")
	eq(cf.get_value("infinito", "estrelas", {}), {"inf-0001": 3, "inf-0002": 2}, "[infinito] estrelas")
	var res: Dictionary = load(PROFILE_PATH).load_from(path, ["p01"])
	eq(res.get("ok"), true, "carregou")
	eq(res.get("profile").to_dict(), p.to_dict(), "ida e volta sem perda")
	apagar(path)


func test_migracao_v3_para_v4_e_silenciosa_e_so_soma_o_infinito() -> void:
	var p = perfil_v4()
	if p == null:
		return
	var path := ARQ % "v3"
	apagar(path)
	p.coins = 321
	p.liberadas = ["p01", "p02"]
	p.stars = {"p01": 3, "c1-20": 2}
	p.set("hints", 7)
	p.set("streak", 2)
	p.set("daily_last", "2027-01-05")
	p.set("best_streak", 4)
	p.save_to(path)
	var cf := ConfigFile.new()
	cf.load(path)
	if cf.has_section("infinito"):
		cf.erase_section("infinito")
	if cf.has_section("energia"):  # P42: um v3 de verdade também não tem [energia]
		cf.erase_section("energia")
	cf.set_value("perfil", "versao", 3)
	cf.save(path)
	var antes := FileAccess.get_file_as_string(path)
	var res: Dictionary = load(PROFILE_PATH).load_from(path, ["p01"])
	eq(res.get("ok"), true, "v3 carrega")
	eq(res.get("error"), "", "sem mensagem")
	eq(res.get("migrated"), false, "nada a avisar")
	var q = res.get("profile")
	eq(q.read_only, false, "gravável")
	eq(q.to_dict(), p.to_dict(), "só os campos novos (Infinito e energia), no padrão (nada retroativo)")
	eq(FileAccess.get_file_as_string(path), antes, "load_from não regrava")
	apagar(path)


## Grava um v4 válido, troca as chaves de [infinito] e devolve o perfil carregado (ou null).
func _carregar_infinito(valores: Dictionary):
	var path := ARQ % "ruim"
	apagar(path)
	var base = novo()
	base.save_to(path)
	var cf := ConfigFile.new()
	cf.load(path)
	cf.set_value("perfil", "versao", 4)
	if cf.has_section("infinito"):
		cf.erase_section("infinito")
	for k in valores:
		cf.set_value("infinito", k, valores[k])
	cf.save(path)
	var res: Dictionary = load(PROFILE_PATH).load_from(path, ["p01"])
	apagar(path)
	eq(res.get("ok"), true, "carregou %s" % str(valores))
	eq(res.get("error"), "", "sem aviso %s" % str(valores))
	var q = res.get("profile")
	if not ("inf_best" in q):
		ok(false, "Profile sem os campos v4")
		return null
	return q


func test_v4_com_valores_fora_da_faixa_e_saturado_e_atual_recalculado() -> void:
	var casos := [
		# [gravado, semente, melhor, atual]
		[{}, 1, 0, 1],
		[{"semente": "x", "melhor": "x", "atual": 40, "estrelas": 5}, 1, 0, 1],
		[{"semente": 1, "melhor": 999, "atual": 2}, 1, 300, 300],
		[{"semente": 1, "melhor": -5, "atual": -3}, 1, 0, 1],
		[{"semente": 1, "melhor": 12, "atual": 200}, 1, 12, 13],
	]
	for c in casos:
		var q = _carregar_infinito(c[0])
		if q == null:
			return
		eq(q.get("inf_seed"), c[1], "semente de %s" % str(c[0]))
		eq(q.get("inf_best"), c[2], "melhor de %s" % str(c[0]))
		eq(q.get("inf_current"), c[3], "atual de %s" % str(c[0]))
		eq(q.get("inf_stars"), {}, "estrelas de %s" % str(c[0]))


func test_v4_descarta_estrelas_invalidas() -> void:
	var q = _carregar_infinito({"semente": 1, "melhor": 5, "estrelas": {
		"inf-0001": 7, "inf-0002": 2, "inf-0003": 0, "inf-0004": -1, "inf-0005": "3",
		"inf-0000": 3, "inf-0301": 3, "inf-1": 3, "p01": 3,
	}})
	if q != null:
		eq(q.get("inf_stars"), {"inf-0001": 3, "inf-0002": 2}, "satura em 3, remove 0 e chaves ruins")


func test_troca_de_semente_zera_estrelas_e_mantem_a_posicao() -> void:
	var q = _carregar_infinito({"semente": 2, "melhor": 12, "atual": 13, "estrelas": {"inf-0001": 3}})
	if q == null:
		return
	eq(q.get("inf_seed"), 1, "passa para a semente do jogo")
	eq(q.get("inf_stars"), {}, "estrelas zeradas")
	eq(q.get("inf_best"), 12, "melhor fica")
	eq(q.get("inf_current"), 13, "atual fica")


# ---------------------------------------------------------------- record_win

func _record(I, p, n: int, estrelas: int) -> Dictionary:
	return I.call("record_win", p, n, estrelas)


func test_primeira_vitoria_paga_5_moedas_e_avanca_sem_mexer_no_resto() -> void:
	var I = inf()
	var p = perfil_v4()
	if I == null or p == null:
		return
	p.coins = 10
	var esperado: Dictionary = p.to_dict()
	eq(_record(I, p, 1, 1), {"coins": 5, "first": true, "fragments": {}, "unlocked": []},
		"retorno (qualquer número de estrelas)")
	esperado["coins"] = 15
	esperado["inf_best"] = 1
	esperado["inf_current"] = 2
	esperado["inf_stars"] = {"inf-0001": 1}
	eq(p.to_dict(), esperado, "sem `used`: sem fragmentos, dica, desbloqueio nem estrelas de campanha")


func test_rejogar_nao_paga_e_so_sobe_o_recorde_de_estrelas() -> void:
	var I = inf()
	var p = perfil_v4()
	if I == null or p == null:
		return
	_record(I, p, 1, 1)
	_record(I, p, 2, 3)
	eq(_record(I, p, 1, 3), {"coins": 0, "first": false, "fragments": {}, "unlocked": []}, "rejogada não paga")
	eq(p.get("inf_stars"), {"inf-0001": 3, "inf-0002": 3}, "recorde subiu")
	_record(I, p, 2, 1)
	eq(p.get("inf_stars")["inf-0002"], 3, "recorde nunca desce")
	eq(p.coins, 10, "10 moedas: só as duas primeiras vitórias")
	eq(p.get("inf_current"), 3, "posição não volta")


func test_record_win_invalido_ou_pulando_fase_nao_muda_nada() -> void:
	var I = inf()
	var p = perfil_v4()
	if I == null or p == null:
		return
	var antes: Dictionary = p.to_dict()
	for c in [[0, 3], [301, 3], [1, 0], [2, 3], [150, 3]]:
		eq(_record(I, p, c[0], c[1]), {"coins": 0, "first": false, "fragments": {}, "unlocked": []},
			"n=%d estrelas=%d" % c)
	eq(p.to_dict(), antes, "perfil intacto")


func test_fase_300_para_na_300_e_estrelas_param_em_3() -> void:
	var I = inf()
	var p = perfil_v4()
	if I == null or p == null:
		return
	p.set("inf_best", 299)
	p.set("inf_current", 300)
	eq(_record(I, p, 300, 9), {"coins": 5, "first": true, "fragments": {}, "unlocked": []}, "última fase paga")
	eq(p.get("inf_best"), 300, "melhor")
	eq(p.get("inf_current"), 300, "atual não passa de 300")
	eq(p.get("inf_stars"), {"inf-0300": 3}, "máximo 3 estrelas")


# ---------------------------------------------------------------- liberação

func test_capitulo_exigido_por_fase() -> void:
	var I = inf()
	if I == null:
		return
	for c in [[1, 1], [100, 1], [101, 2], [200, 2], [201, 3], [300, 3]]:
		eq(I.call("required_book", c[0]), c[1], "required_book(%d)" % c[0])


func test_mensagem_de_trancado_segue_os_capitulos_vencidos() -> void:
	var I = inf()
	if I == null:
		return
	var ids := ultimos()
	var p = novo()
	var m := func(n): return I.call("lock_message", p, n, ids)
	eq(m.call(1), MSG_LOCK_MATA, "nada vencido")
	eq(m.call(250), MSG_LOCK_MATA, "sem A Mata, a mensagem é a da Mata para qualquer fase")
	p.stars[ids[2]] = 3
	eq(m.call(101), MSG_LOCK_MATA, "O Rio vencido sem A Mata não abre")
	p.stars = {ids[1]: 1}
	eq(m.call(1), "", "A Mata vencida com 1 estrela abre")
	eq(m.call(100), "", "até a 100")
	eq(m.call(101), MSG_LOCK_101, "101 pede O Rio")
	p.stars[ids[2]] = 1
	eq(m.call(101), "", "O Rio vencido")
	eq(m.call(200), "", "até a 200")
	eq(m.call(201), MSG_LOCK_201, "201 pede O Interior")
	p.stars[ids[3]] = 1
	eq(m.call(300), "", "tudo aberto")


# ---------------------------------------------------------------- interface

func _clean() -> void:
	apagar(NAV_PROFILE)
	apagar(NAV_SETTINGS)


func _app(limpar := true) -> Control:
	if limpar:
		_clean()
	var app: Control = load("res://scenes/main.tscn").instantiate()
	app.profile_path = NAV_PROFILE
	app.legacy_path = NAV_LEGACY
	app.settings_path = NAV_SETTINGS
	app.today_override = "2027-01-04"
	var tree: SceneTree = Engine.get_main_loop()
	tree.root.add_child(app)
	app.game.instant = true
	return app


func _close(app: Control, limpar := true) -> void:
	app.get_parent().remove_child(app)
	app.free()
	Engine.time_scale = 1.0
	if limpar:
		_clean()


## Botões visíveis na tela (ignora os que serão apagados).
func _botoes(raiz: Node, out: Array = []) -> Array:
	if raiz.is_queued_for_deletion():
		return out
	if raiz is Button and (raiz as Button).is_visible_in_tree():
		out.append(raiz)
	for c in raiz.get_children():
		_botoes(c, out)
	return out


func _textos(raiz: Node) -> Array:
	return _botoes(raiz).map(func(b): return b.text)


func _tocar(raiz: Node, texto: String) -> bool:
	for b in _botoes(raiz):
		if b.text == texto:
			ok(not b.disabled, "botão %s ativo" % texto)
			b.pressed.emit()
			return true
	ok(false, "botão '%s' não achado (há %s)" % [texto, str(_textos(raiz))])
	return false


## Vence A Mata, O Rio e O Interior conforme `livros` e põe o Infinito depois de `melhor`.
func _preparar(app: Control, livros: Array, melhor := 0) -> bool:
	if not ("inf_best" in app.profile):
		ok(false, "Profile sem os campos v4")
		return false
	var ids := ultimos()
	for b in livros:
		app.profile.stars[ids[b]] = 3
	app.profile.set("inf_best", melhor)
	app.profile.set("inf_current", mini(melhor + 1, 300))
	return true


## Toca "Modo Infinito" na Início; true se a tela de jogo abriu.
func _abrir(app: Control) -> bool:
	if not _tocar(app.home, "Modo Infinito"):
		return false
	eq(app.current, "game", "abriu a tela de jogo")
	return app.current == "game"


## P42: o perfil esperado logo depois de entrar com a energia cheia: igual ao de antes, com 1
## de energia gasta e a recarga contando a partir da entrada (`t0` = relógio antes do toque).
func _depois_de_entrar(app: Control, antes: Dictionary, t0: int) -> Dictionary:
	var esperado := antes.duplicate(true)
	var ancora: int = int(app.profile.to_dict().get("energy_anchor", -1))
	ok(ancora >= t0 and ancora <= int(Time.get_unix_time_from_system()), "âncora = hora da entrada")
	esperado["energy"] = 4
	esperado["energy_anchor"] = ancora
	eq(app.profile.to_dict(), esperado, "entrar só gasta 1 de energia")
	return esperado


func _vencer(app: Control, n: int) -> void:
	UiDriver.place(app.game, exemplo(n))
	app.game.resolve()


## Um posicionamento válido de um só guardião que perde.
func _jogada_perdedora(lv: Dictionary) -> Array:
	for gid in lv["hand"]:
		for y in 6:
			for x in 6:
				if Rules.placement_error(lv, [], gid, Vector2i(x, y), -1) != "":
					continue
				var p := [g(gid, x, y, CIMA)]
				if not Rules.resolve(lv, p, 1)["win"]:
					return p
	return []


func test_botao_modo_infinito_fica_entre_desafio_e_guardioes() -> void:
	var app := _app()
	eq(_textos(app.home), ["", "Continuar", "Desafio do Dia", "Modo Infinito", "Missões (1)", "Convidados", "", "", "", "Configurações", "Sobre o jogo", "Sair", "Jogar", "Guardiões", "Loja", "Passe", ""], "botões da Início")
	_close(app)


func test_trancado_mostra_a_mensagem_e_fica_na_inicio() -> void:
	var app := _app()
	if _tocar(app.home, "Modo Infinito"):
		eq(app.current, "home", "perfil novo não entra")
		eq(app.home.msg_label.text, MSG_LOCK_MATA, "mensagem da Mata")
	if _preparar(app, [1], 100):
		app.open_home()
		if _tocar(app.home, "Modo Infinito"):
			eq(app.current, "home", "fase 101 sem O Rio não entra")
			eq(app.home.msg_label.text, MSG_LOCK_101, "mensagem do Rio")
	_close(app)


func test_abrir_mostra_a_fase_atual_e_voltar_vai_para_a_inicio() -> void:
	var app := _app()
	if not _preparar(app, [1]) or not _abrir(app):
		_close(app)
		return
	var game: Control = app.game
	eq(game.title_label.text, "Infinito · Fase 1", "título")
	eq(game.level.get("id"), "inf-0001", "fase atual")
	ok(not game.evo_row.visible and not game.power_row.visible, "P68: todos em Nível 1, sem a linha de Evolução e sem fileira de Nv (era: Evolução visível)")
	eq(game.hint_btn.text, "Dica (3)", "dica do saldo")
	ok(game.hint_btn.visible, "botão de dica")
	ok(game.band_label.text.contains("Recorde"), "faixa com o recorde")
	ok(not game.overlay.visible, "sem painel")
	app.go_back()
	eq(app.current, "home", "Voltar -> Início (nunca a lista de fases)")
	_close(app)


func test_vencer_paga_5_moedas_grava_a_proxima_e_nao_toca_na_campanha() -> void:
	var app := _app()
	if not _preparar(app, [1]):
		_close(app)
		return
	var antes: Dictionary = app.profile.to_dict()
	var t0 := int(Time.get_unix_time_from_system())
	if not _abrir(app):
		_close(app)
		return
	var entrou := _depois_de_entrar(app, antes, t0)
	var game: Control = app.game
	_vencer(app, 1)
	ok(game.overlay.visible, "painel de resultado")
	eq(game.overlay_title.text, "★★★", "3 estrelas")
	var tipos: Array = []  # PROGRESSAO §22.5: cada tipo posicionado ganha 1 fragmento
	for p in exemplo(1):
		if not tipos.has(p["type"]):
			tipos.append(p["type"])
	tipos.sort()
	var nomes := tipos.map(func(t): return Guardians.GUARDIANS[t]["name"])
	eq(game.overlay_text.text.strip_edges(),
		"Fase 1 vencida!\n+5 moedas · +1 fragmento (%s)" % ", ".join(nomes), "linhas da vitória")
	var botoes := _textos(game.overlay)
	botoes.sort()
	eq(botoes, ["Jogar de novo", "Próxima", "Voltar"], "botões da vitória")
	var esperado := entrou.duplicate(true)
	esperado["coins"] = int(antes["coins"]) + 5
	esperado["inf_best"] = 1
	esperado["inf_current"] = 2
	esperado["inf_stars"] = {"inf-0001": 3}
	for t in tipos:
		esperado["guardians"][t]["fragments"] += 1
	esperado["live"] = app.profile.live.to_dict()  # missões e passe andam: test_ao_vivo.gd
	eq(app.profile.to_dict(), esperado, "campanha intacta")
	var cf := ConfigFile.new()
	eq(cf.load(NAV_PROFILE), OK, "perfil salvo")
	eq(cf.get_value("infinito", "atual", -1), 2, "atual salvo")
	eq(cf.get_value("infinito", "melhor", -1), 1, "melhor salvo")
	if _tocar(game.overlay, "Próxima"):
		eq(game.title_label.text, "Infinito · Fase 2", "Próxima abre a 2")
		ok(not game.overlay.visible, "painel fechado")
	_close(app)


func test_jogar_de_novo_nao_paga_duas_vezes() -> void:
	var app := _app()
	if not _preparar(app, [1]) or not _abrir(app):
		_close(app)
		return
	var game: Control = app.game
	_vencer(app, 1)
	if _tocar(game.overlay, "Jogar de novo"):
		eq(game.title_label.text, "Infinito · Fase 1", "mesma fase")
		ok(not game.overlay.visible, "painel fechado")
		game._on_clear()
		var moedas: int = app.profile.coins
		_vencer(app, 1)
		eq(app.profile.coins, moedas, "não paga de novo")
		eq(game.overlay_text.text.strip_edges(), "Fase 1 vencida!", "sem a linha de moedas")
	if _tocar(game.overlay, "Voltar"):
		eq(app.current, "home", "Voltar -> Início")
	_close(app)


func test_fechar_e_abrir_volta_na_proxima_fase() -> void:
	var app := _app()
	if not _preparar(app, [1]) or not _abrir(app):
		_close(app)
		return
	app.save()
	_vencer(app, 1)
	_close(app, false)  # fecha sem apagar o perfil
	var de_novo := _app(false)
	if _abrir(de_novo):
		eq(de_novo.game.title_label.text, "Infinito · Fase 2", "volta na fase 2")
		eq(de_novo.game.level.get("id"), "inf-0002", "fase certa")
	_close(de_novo)


func test_derrota_nao_muda_o_perfil_e_oferece_tentar_de_novo() -> void:
	var app := _app()
	if not _preparar(app, [1]):
		_close(app)
		return
	app.save()
	var inicio: Dictionary = app.profile.to_dict()
	var t0 := int(Time.get_unix_time_from_system())
	if not _abrir(app):
		_close(app)
		return
	# P42: a entrada gasta e salva; a derrota é comparada com o estado de depois da entrada
	var antes := _depois_de_entrar(app, inicio, t0)
	var arquivo := FileAccess.get_file_as_string(NAV_PROFILE)
	var salvo := ConfigFile.new()
	eq(salvo.load(NAV_PROFILE), OK, "perfil salvo na entrada")
	eq(salvo.get_value("energia", "atual", -1), 4, "gasto salvo")
	var game: Control = app.game
	var ruim := _jogada_perdedora(game.level)
	ok(not ruim.is_empty(), "há jogada que perde")
	var vivos := 0
	for e in Rules.resolve(game.level, ruim, 1)["enemies"]:
		if e["alive"]:
			vivos += 1
	UiDriver.place(game, ruim)
	game.resolve()
	eq(game.overlay_title.text, "Invadiram a vila!", "título da derrota")
	var gs: GDScript = load("res://scripts/ui/game_screen.gd")
	var left_ok: bool = gs.get_script_method_list().any(func(m): return str(m["name"]) == "left_text")
	ok(left_ok, "game_screen.gd sem left_text (P68)")
	if left_ok:
		ok(game.overlay_text.text.contains(str(gs.call("left_text", vivos))), "quantos sobraram (left_text(%d), P68)" % vivos)
	var botoes := _textos(game.overlay)
	botoes.sort()
	eq(botoes, ["Tentar de novo", "Voltar"], "botões da derrota")
	eq(app.profile.to_dict(), antes, "perfil intacto")
	eq(FileAccess.get_file_as_string(NAV_PROFILE), arquivo, "nada salvo")
	if _tocar(game.overlay, "Tentar de novo"):
		ok(not game.overlay.visible, "painel fechado")
		eq(game.title_label.text, "Infinito · Fase 1", "mesma fase")
	_close(app)


func test_proxima_trancada_some_o_botao_e_explica() -> void:
	var app := _app()
	if not _preparar(app, [1], 99) or not _abrir(app):
		_close(app)
		return
	_vencer(app, 100)
	eq(app.game.overlay_text.text.strip_edges(), "Fase 100 vencida!\n+5 moedas · +1 fragmento (Caramelo, Saci)\n" + MSG_LOCK_101, "linhas")
	var botoes := _textos(app.game.overlay)
	botoes.sort()
	eq(botoes, ["Jogar de novo", "Voltar"], "sem Próxima")
	_close(app)


func test_vencer_a_300_encerra_o_bloco_e_reabre_a_300() -> void:
	var app := _app()
	if not _preparar(app, [1, 2, 3], 299) or not _abrir(app):
		_close(app)
		return
	_vencer(app, 300)
	eq(app.game.overlay_text.text.strip_edges(), "Fase 300 vencida!\n+5 moedas · +1 fragmento (Caramelo, Galafuz, Mula sem Cabeça)\n" + MSG_ALL_DONE, "linhas")
	ok(not _textos(app.game.overlay).has("Próxima"), "sem Próxima")
	app.go_back()
	if _abrir(app):
		eq(app.game.title_label.text, "Infinito · Fase 300", "só para rejogar")
		ok(app.game.band_label.text.contains("★★★"), "recorde de inf_stars na faixa")
	_close(app)


func test_dica_vem_do_arquivo_e_gasta_1_do_saldo_tambem_no_modo_teste() -> void:
	var app := _app()
	if not _preparar(app, [1]):
		_close(app)
		return
	app.set_mode("teste")
	if not _abrir(app):
		_close(app)
		return
	var game: Control = app.game
	ok(not game.evo_row.visible and not game.power_row.visible, "Teste não muda a tela do Infinito (P68: Nível 1 em todos, sem a linha de Evolução)")
	eq(game.hint_btn.text, "Dica (3)", "sem 'grátis' no Teste")
	game.use_hint()
	eq(game.board.hint, exemplo(1)[0], "marca o primeiro de meta.example")
	eq(app.profile.hints, 2, "gastou 1")
	var cf := ConfigFile.new()
	eq(cf.load(NAV_PROFILE), OK, "salvo")
	eq(cf.get_value("dicas", "saldo", -1), 2, "saldo salvo")
	_vencer(app, 1)
	eq(app.profile.get("inf_best"), 1, "no modo Teste o Infinito também grava")
	_close(app)


func test_dica_sem_saldo_abre_o_painel_sem_dicas() -> void:
	var app := _app()
	if not _preparar(app, [1]):
		_close(app)
		return
	app.profile.hints = 0
	if _abrir(app):
		app.game.use_hint()
		ok(app.game.hint_panel.visible, "painel Sem dicas")
		ok(app.game.board.hint.is_empty(), "nada marcado")
	_close(app)


func test_evolucao_ligada_usa_o_nivel_e_vale_1_estrela() -> void:
	var app := _app()
	if not _preparar(app, [1]):
		_close(app)
		return
	app.profile.evolution = true
	app.profile.guardians["caramelo"]["level"] = 20
	if _abrir(app):
		var power_text: String = app.game.hand_power_label.text
		ok(power_text.contains("Caramelo ") and not power_text.contains("Caramelo 1"),
			"Caramelo com Poder da evolução: %s" % power_text)
		_vencer(app, 1)
		eq(app.game.overlay_title.text, "★☆☆", "1 estrela")
		ok(app.game.overlay_text.text.contains(MSG_EVOLVED), "aviso da evolução")
	_close(app)


func test_curupira_emprestado_joga_em_poder_1_com_3_estrelas() -> void:
	var n := 0
	for lv in fases():
		if (lv["hand"] as Array).has("curupira"):
			n = int(lv["n"])
			break
	ok(n > 1, "há fase com Curupira no bloco")
	var app := _app()
	if not _preparar(app, [1, 2, 3], n - 1):
		_close(app)
		return
	app.profile.evolution = true
	app.profile.guardians["curupira"]["level"] = 20  # emprestado: o nível não conta
	if _abrir(app):
		ok(app.game.hand_buttons.has("curupira"), "Curupira na mão")
		ok(app.game.hand_power_label.text.contains("Curupira 1"),
			"Poder 1: %s" % app.game.hand_power_label.text)
		_vencer(app, n)
		eq(app.game.overlay_title.text, "★★★", "nenhuma fase exige pagamento")
		eq(app.profile.guardians["curupira"]["unlocked"], false, "continua emprestado")
	_close(app)


func test_campanha_volta_ao_normal_depois_do_infinito() -> void:
	var app := _app()
	if not _preparar(app, [1]) or not _abrir(app):
		_close(app)
		return
	_vencer(app, 1)
	app.go_back()
	app.play_level(0)
	var game: Control = app.game
	ok(not game.title_label.text.begins_with("Infinito"), "título da campanha")
	UiDriver.place(game, Rules.solve(game.level, 1, 99, 1)["example"])
	game.resolve()
	var botoes := _textos(game.overlay)
	botoes.sort()
	eq(botoes, ["Lista de fases", "Próxima fase", "Tentar de novo"], "botões da campanha")
	ok(app.profile.liberadas.has("p02"), "campanha grava de novo")
	eq(app.profile.get("inf_best"), 1, "campanha não mexe no Infinito")
	app.go_back()
	eq(app.current, "levels", "Voltar da campanha vai para a lista")
	_close(app)
