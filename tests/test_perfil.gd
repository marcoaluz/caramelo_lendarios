extends "res://tests/base_test.gd"
## Perfil do jogador (P17, docs/PROGRESSAO.md §5-7, §9). Só usa arquivos
## user://test_perfil_*.cfg, apagados no fim de cada teste; nunca o perfil.cfg real.
## O script é carregado em tempo de execução: enquanto não existir, cada teste falha sozinho.

const PROFILE_PATH := "res://scripts/progress/profile.gd"
const ARQ := "user://test_perfil_%s.cfg"

const IDS := [
	"p01", "p02", "p03", "p04", "p05", "p06", "p07", "p08", "p09", "p10",
	"c1-01", "c1-02", "c1-03",
]


func prof():
	if not ResourceLoader.exists(PROFILE_PATH):
		ok(false, "script %s não existe" % PROFILE_PATH)
		return null
	return load(PROFILE_PATH)


func apagar(path: String) -> void:
	if FileAccess.file_exists(path):
		DirAccess.remove_absolute(path)


func escrever_texto(path: String, texto: String) -> void:
	var f := FileAccess.open(path, FileAccess.WRITE)
	f.store_string(texto)
	f.close()


func resultado(id: String, used: Array, extra: Dictionary = {}) -> Dictionary:
	var r := {
		"id": id, "mode": "progressao", "win": true, "stars": 3, "best_stars": 0,
		"used": used, "gold": 0, "best_gold": 0,
	}
	r.merge(extra, true)
	return r


# --- Perfil novo ---------------------------------------------------------------

func test_perfil_novo_so_caramelo_desbloqueado() -> void:
	var P = prof()
	if P == null:
		return
	var p = P.fresh("p01")
	eq(p.coins, 0, "0 moedas")
	eq(p.mode, "progressao", "modo padrão")
	eq(p.test_power, 1, "Nv de teste padrão")
	eq(p.evolution, false, "evolução desligada")
	eq(p.liberadas, ["p01"], "só a primeira fase liberada")
	eq(p.stars, {}, "sem estrelas")
	eq(p.gold, {}, "sem ouro")
	eq(p.read_only, false, "gravável")
	var gs: Dictionary = p.guardians
	eq(gs.size(), 12, "os 12 guardiões")
	for gid in gs:
		var gd: Dictionary = gs[gid]
		eq(gd.get("unlocked"), gid == "caramelo", "desbloqueio inicial de " + gid)
		eq(gd.get("level"), 1, "Nv1 em " + gid)
		eq(gd.get("fragments"), 0, "0 fragmentos em " + gid)
		eq(gd.get("stars"), 1, "1 estrela de guardião em " + gid)


# --- Caso 10: desbloqueio por fragmentos ----------------------------------------

func test_dez_fragmentos_desbloqueiam_o_saci() -> void:
	var P = prof()
	if P == null:
		return
	var p = P.fresh("p01")
	p.guardians["saci"]["fragments"] = 8
	var ret: Dictionary = p.record_result(resultado("p01", ["saci"]), "p02", -1)
	eq(p.guardians["saci"]["fragments"], 11, "8 + 3 = 11 fragmentos")
	eq(p.guardians["saci"]["unlocked"], true, "Saci desbloqueado")
	eq(ret.get("unlocked"), ["saci"], "anunciado no retorno")
	eq(ret.get("coins"), 30, "moedas no retorno")
	eq(ret.get("fragments"), {"saci": 3}, "fragmentos no retorno")


func test_fragmentos_continuam_acumulando_depois_do_desbloqueio() -> void:
	var P = prof()
	if P == null:
		return
	var p = P.fresh("p01")
	p.guardians["saci"]["fragments"] = 8
	p.record_result(resultado("p01", ["saci"]), "p02", -1)
	var ret: Dictionary = p.record_result(resultado("p02", ["saci"]), "p03", -1)
	eq(p.guardians["saci"]["fragments"], 14, "não são gastos e seguem somando")
	eq(ret.get("unlocked"), [], "não anuncia de novo")


func test_vitoria_grava_moedas_estrelas_e_libera_proxima() -> void:
	var P = prof()
	if P == null:
		return
	var p = P.fresh("p01")
	p.record_result(resultado("p01", ["caramelo"], {"stars": 2}), "p02", -1)
	eq(p.coins, 20, "2 estrelas = 20 moedas")
	eq(p.stars.get("p01"), 2, "recorde gravado")
	eq(p.liberadas, ["p01", "p02"], "próxima liberada")
	eq(p.guardians["caramelo"]["fragments"], 2, "fragmentos do Caramelo")


func test_derrota_nao_grava_estrela_nem_libera() -> void:
	var P = prof()
	if P == null:
		return
	var p = P.fresh("p01")
	var ret: Dictionary = p.record_result(resultado("p01", ["caramelo"], {"win": false, "stars": 0}), "p02", -1)
	eq(p.coins, 0, "sem moedas")
	ok(not p.stars.has("p01"), "estrela 0 não é gravada")
	eq(p.liberadas, ["p01"], "nada liberado")
	eq(ret.get("unlocked"), [], "nada desbloqueado")


func test_ouro_gravado_so_se_maior_que_zero() -> void:
	var P = prof()
	if P == null:
		return
	var p = P.fresh("p01")
	p.record_result(resultado("c3-01", ["caramelo"]), "c3-02", -1)
	ok(not p.gold.has("c3-01"), "ouro 0 não é gravado")
	p.record_result(resultado("c3-02", ["mae_de_ouro"], {"gold": 2}), "c3-03", -1)
	eq(p.gold.get("c3-02"), 2, "ouro gravado")
	eq(p.coins, 70, "30 + 30 + 2 x 5")


# --- Caso 11: desbloqueio por capítulo -----------------------------------------

func test_vencer_ultima_fase_da_mata_desbloqueia_saci_batatao_e_boitata() -> void:
	var P = prof()
	if P == null:
		return
	var p = P.fresh("p01")
	var ret: Dictionary = p.record_result(resultado("c1-20", ["caramelo"], {"stars": 1}), "c2-01", 1)
	eq(ret.get("unlocked"), ["saci", "batatao", "boitata"], "anunciados na ordem da tabela")
	for gid in ["saci", "batatao", "boitata"]:
		eq(p.guardians[gid]["unlocked"], true, gid + " desbloqueado")
	eq(p.guardians["curupira"]["unlocked"], false, "Curupira é pago: continua bloqueado (§15)")
	eq(p.guardians["iara"]["unlocked"], false, "Iara continua bloqueada (vem no Treino ou no cap. 2)")


func test_vencer_fase_que_nao_e_a_ultima_nao_desbloqueia() -> void:
	var P = prof()
	if P == null:
		return
	var p = P.fresh("p01")
	var ret: Dictionary = p.record_result(resultado("c1-19", ["caramelo"]), "c1-20", -1)
	eq(ret.get("unlocked"), [], "nada desbloqueado")
	for gid in ["saci", "curupira", "batatao", "boitata"]:
		eq(p.guardians[gid]["unlocked"], false, gid + " bloqueado")


func test_derrota_na_ultima_fase_nao_desbloqueia_capitulo() -> void:
	var P = prof()
	if P == null:
		return
	var p = P.fresh("p01")
	var ret: Dictionary = p.record_result(resultado("c1-20", ["caramelo"], {"win": false, "stars": 0}), "c2-01", 1)
	eq(ret.get("unlocked"), [], "derrota não desbloqueia")
	eq(p.guardians["curupira"]["unlocked"], false, "Curupira bloqueado")


# --- Caso 12: salvar e carregar ------------------------------------------------

func test_salvar_e_carregar_devolve_o_mesmo_perfil() -> void:
	var P = prof()
	if P == null:
		return
	var path := ARQ % "ida_volta"
	apagar(path)
	var p = P.fresh("p01")
	p.coins = 137
	p.mode = "teste"
	p.test_power = 2
	p.evolution = true
	p.guardians["caramelo"]["level"] = 12
	p.guardians["saci"]["unlocked"] = true
	p.guardians["saci"]["level"] = 3
	p.guardians["saci"]["fragments"] = 14
	p.stars = {"p01": 3, "c1-05": 1}
	p.gold = {"c3-12": 2}
	p.liberadas = ["p01", "p02", "p03"]
	eq(p.save_to(path), OK, "salvou")
	var res: Dictionary = P.load_from(path, IDS)
	eq(res.get("ok"), true, "carregou")
	eq(res.get("error"), "", "sem erro")
	eq(res.get("migrated"), false, "não é migração")
	var q = res.get("profile")
	ok(q != null, "perfil não nulo")
	if q != null:
		eq(q.to_dict(), p.to_dict(), "ida e volta sem perda")
	apagar(path)


func test_arquivo_salvo_tem_versao_3() -> void:
	var P = prof()
	if P == null:
		return
	var path := ARQ % "versao"
	apagar(path)
	var p = P.fresh("p01")
	p.save_to(path)
	var cf := ConfigFile.new()
	eq(cf.load(path), OK, "ConfigFile lê o arquivo")
	eq(cf.get_value("perfil", "versao", -1), 5, "versao=5 (P42: MUDANÇA DE REGRA, DECISOES)")
	eq(cf.get_value("guardioes", "caramelo", {}).get("desbloqueado"), true, "Caramelo gravado em [guardioes]")
	apagar(path)


# --- Caso 14: falhas ao carregar ----------------------------------------------

func test_versao_mais_nova_fica_somente_leitura() -> void:
	var P = prof()
	if P == null:
		return
	var path := ARQ % "v6"
	apagar(path)
	var cf := ConfigFile.new()
	cf.set_value("perfil", "versao", 6)
	cf.set_value("perfil", "moedas", 999)
	cf.save(path)
	var antes := FileAccess.get_file_as_string(path)
	var res: Dictionary = P.load_from(path, IDS)
	eq(res.get("ok"), false, "falhou")
	eq(res.get("error"), "Perfil de versão mais nova (v6); atualize o jogo. Nada será salvo nesta sessão.", "mensagem exata")
	var q = res.get("profile")
	ok(q != null, "perfil não nulo")
	if q != null:
		eq(q.read_only, true, "somente leitura")
		eq(q.coins, 0, "perfil novo")
		eq(q.save_to(path), ERR_UNAUTHORIZED, "não salva")
	eq(FileAccess.get_file_as_string(path), antes, "arquivo intacto")
	apagar(path)


func test_sem_versao_comeca_perfil_novo() -> void:
	var P = prof()
	if P == null:
		return
	var path := ARQ % "sem_versao"
	apagar(path)
	var cf := ConfigFile.new()
	cf.set_value("perfil", "moedas", 50)
	cf.save(path)
	var res: Dictionary = P.load_from(path, IDS)
	eq(res.get("ok"), false, "falhou")
	eq(res.get("error"), "Perfil sem versão válida: começando um perfil novo.", "mensagem exata")
	var q = res.get("profile")
	ok(q != null, "perfil não nulo")
	if q != null:
		eq(q.coins, 0, "perfil novo")
		eq(q.read_only, false, "o novo pode ser salvo")
	apagar(path)


func test_versao_nao_inteira_ou_zero_e_invalida() -> void:
	var P = prof()
	if P == null:
		return
	var path := ARQ % "versao_ruim"
	for v in ["1", 0, -1, 1.5]:
		apagar(path)
		var cf := ConfigFile.new()
		cf.set_value("perfil", "versao", v)
		cf.save(path)
		var res: Dictionary = P.load_from(path, IDS)
		eq(res.get("ok"), false, "versao %s falha" % str(v))
		eq(res.get("error"), "Perfil sem versão válida: começando um perfil novo.", "versao %s: mensagem" % str(v))
	apagar(path)


func test_arquivo_ilegivel_comeca_perfil_novo() -> void:
	var P = prof()
	if P == null:
		return
	var path := ARQ % "lixo"
	apagar(path)
	escrever_texto(path, "isto não é um perfil {{{ [[[\n= = =\n")
	var cf := ConfigFile.new()
	ok(cf.load(path) != OK, "o lixo é mesmo ilegível para o ConfigFile")
	var res: Dictionary = P.load_from(path, IDS)
	eq(res.get("ok"), false, "falhou")
	eq(res.get("error"), "Perfil ilegível: começando um perfil novo.", "mensagem exata")
	var q = res.get("profile")
	ok(q != null, "perfil não nulo")
	if q != null:
		eq(q.coins, 0, "perfil novo")
		eq(q.liberadas, ["p01"], "primeira fase liberada")
	apagar(path)


# --- Caso 15: saturação ao carregar v1 -----------------------------------------

func _v1_basico(cf: ConfigFile) -> void:
	cf.set_value("perfil", "versao", 1)
	cf.set_value("perfil", "moedas", 10)
	cf.set_value("perfil", "modo", "progressao")
	cf.set_value("perfil", "nivel_teste", 1)
	cf.set_value("perfil", "evolucao", false)
	cf.set_value("fases", "liberadas", ["p01"])
	cf.set_value("fases", "estrelas", {})
	cf.set_value("fases", "ouro", {})


func test_carregar_v1_satura_valores_fora_da_faixa() -> void:
	var P = prof()
	if P == null:
		return
	var path := ARQ % "satura"
	apagar(path)
	var cf := ConfigFile.new()
	_v1_basico(cf)
	cf.set_value("perfil", "moedas", -3)
	cf.set_value("perfil", "modo", "x")
	cf.set_value("perfil", "nivel_teste", 7)
	cf.set_value("fases", "estrelas", {"p01": 5, "p02": 0})
	cf.set_value("guardioes", "caramelo", {"desbloqueado": false, "nivel": 45, "fragmentos": -2, "estrelas": 0})
	cf.set_value("guardioes", "saci", {"desbloqueado": false, "nivel": 0, "fragmentos": 4, "estrelas": 9})
	cf.save(path)
	var res: Dictionary = P.load_from(path, IDS)
	eq(res.get("ok"), true, "v1 com valores ruins ainda carrega")
	var q = res.get("profile")
	if q == null:
		ok(false, "perfil nulo")
		apagar(path)
		return
	eq(q.coins, 0, "moedas -3 -> 0")
	eq(q.mode, "progressao", "modo desconhecido -> progressao")
	eq(q.test_power, 3, "nivel_teste 7 -> 3")
	eq(q.stars, {"p01": 3}, "estrela de fase 5 -> 3 e 0 é removido")
	var c: Dictionary = q.guardians["caramelo"]
	eq(c.get("level"), 30, "nível 45 -> 30")
	eq(c.get("stars"), 1, "estrelas de guardião 0 -> 1")
	eq(c.get("fragments"), 0, "fragmentos -2 -> 0")
	eq(c.get("unlocked"), true, "Caramelo sempre desbloqueado")
	var s: Dictionary = q.guardians["saci"]
	eq(s.get("level"), 1, "nível 0 -> 1")
	eq(s.get("stars"), 5, "estrelas de guardião 9 -> 5")
	eq(s.get("fragments"), 4, "fragmentos válidos mantidos")
	apagar(path)


func test_carregar_v1_completa_guardiao_ausente_e_descarta_desconhecido() -> void:
	var P = prof()
	if P == null:
		return
	var path := ARQ % "guardioes"
	apagar(path)
	var cf := ConfigFile.new()
	_v1_basico(cf)
	cf.set_value("guardioes", "caramelo", {"desbloqueado": true, "nivel": 5, "fragmentos": 0, "estrelas": 1})
	cf.set_value("guardioes", "chupacabra", {"desbloqueado": true, "nivel": 9, "fragmentos": 0, "estrelas": 1})
	cf.save(path)
	var res: Dictionary = P.load_from(path, IDS)
	var q = res.get("profile")
	if q == null:
		ok(false, "perfil nulo")
		apagar(path)
		return
	eq(q.guardians.size(), 12, "os 12, sem o desconhecido")
	ok(not q.guardians.has("chupacabra"), "id desconhecido descartado")
	eq(q.guardians["caramelo"]["level"], 5, "Caramelo lido")
	eq(q.guardians["iara"], {"unlocked": false, "level": 1, "fragments": 0, "stars": 1}, "ausente = padrão")
	apagar(path)


func test_carregar_v1_tipo_errado_vira_padrao_e_primeira_fase_liberada() -> void:
	var P = prof()
	if P == null:
		return
	var path := ARQ % "tipos"
	apagar(path)
	var cf := ConfigFile.new()
	_v1_basico(cf)
	cf.set_value("perfil", "moedas", "muitas")
	cf.set_value("perfil", "evolucao", "sim")
	cf.set_value("fases", "liberadas", ["p02", "xx-99"])
	cf.save(path)
	var res: Dictionary = P.load_from(path, IDS)
	var q = res.get("profile")
	if q == null:
		ok(false, "perfil nulo")
		apagar(path)
		return
	eq(q.coins, 0, "moedas de tipo errado -> 0")
	eq(q.evolution, false, "evolucao de tipo errado -> false")
	ok(q.liberadas.has("p01"), "primeira fase sempre liberada")
	ok(q.liberadas.has("p02"), "fase lida mantida")
	ok(q.liberadas.has("xx-99"), "id desconhecido mantido")
	apagar(path)


# --- P18 caso 17: perfil v2 (seção [desafio], PROGRESSAO §9.1-9.3) ---------------

## true se o Profile já tem os 4 campos do desafio; senão registra a falha.
func tem_v2(p) -> bool:
	for campo in ["daily", "streak", "best_streak", "daily_last"]:
		if not (campo in p):
			ok(false, "Profile sem o campo v2 '%s'" % campo)
			return false
	return true


func test_perfil_novo_tem_campos_do_desafio_no_padrao() -> void:
	var P = prof()
	if P == null:
		return
	var p = P.fresh("p01")
	if not tem_v2(p):
		return
	eq(p.daily, {}, "daily vazio")
	eq(p.streak, 0, "streak 0")
	eq(p.best_streak, 0, "best_streak 0")
	eq(p.daily_last, "", "daily_last vazio")


func test_v2_salvar_e_carregar_mantem_o_desafio() -> void:
	var P = prof()
	if P == null:
		return
	var path := ARQ % "v2_desafio"
	apagar(path)
	var p = P.fresh("p01")
	if not tem_v2(p):
		return
	p.coins = 40
	p.daily = {
		"2027-01-04": {"won": true, "stars": 3, "combo": 2, "text": "Caramelo #4  ★★★  2 guardiões\n🧜🐺"},
		"2027-01-05": {"won": false, "stars": 0, "combo": 1, "text": "x"},
	}
	p.streak = 2
	p.best_streak = 5
	p.daily_last = "2027-01-05"
	eq(p.save_to(path), OK, "salvou")
	var cf := ConfigFile.new()
	eq(cf.load(path), OK, "ConfigFile lê o arquivo")
	eq(cf.get_value("desafio", "sequencia", -1), 2, "[desafio] sequencia")
	eq(cf.get_value("desafio", "melhor_sequencia", -1), 5, "[desafio] melhor_sequencia")
	eq(cf.get_value("desafio", "ultimo_dia", "?"), "2027-01-05", "[desafio] ultimo_dia")
	var dias: Variant = cf.get_value("desafio", "dias", null)
	ok(dias is Dictionary and (dias as Dictionary).has("2027-01-04"), "[desafio] dias com a data")
	if dias is Dictionary and (dias as Dictionary).has("2027-01-04"):
		eq((dias as Dictionary)["2027-01-04"], {"venceu": true, "estrelas": 3, "combo": 2, "texto": "Caramelo #4  ★★★  2 guardiões\n🧜🐺"}, "nomes das chaves no arquivo")
	var res: Dictionary = P.load_from(path, IDS)
	eq(res.get("ok"), true, "carregou")
	eq(res.get("migrated"), false, "não é migração")
	var q = res.get("profile")
	ok(q != null, "perfil não nulo")
	if q != null:
		eq(q.to_dict(), p.to_dict(), "ida e volta sem perda")
		eq(q.daily, p.daily, "daily")
		eq(q.streak, 2, "streak")
		eq(q.best_streak, 5, "best_streak")
		eq(q.daily_last, "2027-01-05", "daily_last")
	apagar(path)


func test_v1_carrega_com_desafio_no_padrao() -> void:
	var P = prof()
	if P == null:
		return
	var path := ARQ % "v1_para_v2"
	apagar(path)
	var cf := ConfigFile.new()
	_v1_basico(cf)
	cf.save(path)
	var antes := FileAccess.get_file_as_string(path)
	var res: Dictionary = P.load_from(path, IDS)
	eq(res.get("ok"), true, "v1 carrega")
	eq(res.get("error"), "", "sem erro")
	eq(res.get("migrated"), false, "migração v1 -> v2 é silenciosa")
	var q = res.get("profile")
	if q == null:
		ok(false, "perfil nulo")
		apagar(path)
		return
	if not tem_v2(q):
		apagar(path)
		return
	eq(q.coins, 10, "seções comuns lidas")
	eq(q.daily, {}, "daily padrão")
	eq(q.streak, 0, "streak padrão")
	eq(q.best_streak, 0, "best_streak padrão")
	eq(q.daily_last, "", "daily_last padrão")
	eq(FileAccess.get_file_as_string(path), antes, "load_from não regrava o arquivo")
	apagar(path)


func test_v2_satura_valores_ruins_do_desafio() -> void:
	var P = prof()
	if P == null:
		return
	var path := ARQ % "v2_ruim"
	apagar(path)
	var cf := ConfigFile.new()
	_v1_basico(cf)
	cf.set_value("perfil", "versao", 2)
	cf.set_value("desafio", "sequencia", 4)
	cf.set_value("desafio", "melhor_sequencia", 6)
	cf.set_value("desafio", "ultimo_dia", "x")
	cf.set_value("desafio", "dias", {
		"2027-01-04": {"venceu": true, "estrelas": 7, "combo": 2, "texto": "t"},
		"2027-02-30": {"venceu": true, "estrelas": 3, "combo": 1, "texto": "t"},
	})
	cf.save(path)
	var res: Dictionary = P.load_from(path, IDS)
	eq(res.get("ok"), true, "v2 com valores ruins ainda carrega")
	var q = res.get("profile")
	if q == null:
		ok(false, "perfil nulo")
		apagar(path)
		return
	if not tem_v2(q):
		apagar(path)
		return
	eq(q.daily.size(), 1, "data inválida descartada")
	ok(not q.daily.has("2027-02-30"), "chave 2027-02-30 descartada")
	var e: Dictionary = q.daily.get("2027-01-04", {})
	eq(e.get("stars"), 3, "estrelas 7 -> 3")
	eq(e.get("won"), true, "venceu lido")
	eq(e.get("combo"), 2, "combo lido")
	eq(q.daily_last, "", "ultimo_dia 'x' -> \"\"")
	eq(q.streak, 0, "ultimo_dia inválido zera a sequência")
	eq(q.best_streak, 6, "melhor_sequencia mantida")
	apagar(path)


# --- Caso 18: Poder da mão -------------------------------------------------------

func test_poder_da_mao_bloqueado_e_emprestado_em_poder_1() -> void:
	var P = prof()
	if P == null:
		return
	var p = P.fresh("p01")
	p.guardians["caramelo"]["level"] = 12
	p.guardians["saci"]["level"] = 15
	eq(p.power_dict(["caramelo", "saci"]), {"caramelo": 2, "saci": 1}, "Caramelo Nv12 = 2; Saci bloqueado = 1")


func test_poder_da_mao_desbloqueado_usa_o_nivel() -> void:
	var P = prof()
	if P == null:
		return
	var p = P.fresh("p01")
	p.guardians["saci"]["unlocked"] = true
	p.guardians["saci"]["level"] = 20
	eq(p.power_dict(["saci", "caramelo", "saci"]), {"saci": 3, "caramelo": 1}, "uma chave por tipo")


# --- Caso 19: evoluir -------------------------------------------------------------

func test_evoluir_gasta_moedas_e_sobe_nivel() -> void:
	var P = prof()
	if P == null:
		return
	var p = P.fresh("p01")
	p.coins = 30
	eq(p.evolve("caramelo"), "", "deu certo")
	eq(p.coins, 5, "30 - 25")
	eq(p.guardians["caramelo"]["level"], 2, "Nv2")


func test_evoluir_sem_moedas_diz_quanto_falta() -> void:
	var P = prof()
	if P == null:
		return
	var p = P.fresh("p01")
	p.coins = 30
	p.evolve("caramelo")
	eq(p.evolve("caramelo"), "Faltam 45 moedas.", "custo 50, tem 5")
	eq(p.coins, 5, "não gastou")
	eq(p.guardians["caramelo"]["level"], 2, "não subiu")


func test_evoluir_bloqueado_recusa() -> void:
	var P = prof()
	if P == null:
		return
	var p = P.fresh("p01")
	p.coins = 1000
	eq(p.evolve("saci"), "O Saci ainda está bloqueado.", "mensagem exata")
	eq(p.coins, 1000, "não gastou")
	eq(p.guardians["saci"]["level"], 1, "não subiu")


func test_evoluir_no_nivel_maximo_recusa() -> void:
	var P = prof()
	if P == null:
		return
	var p = P.fresh("p01")
	p.coins = 100000
	p.guardians["caramelo"]["level"] = 30
	eq(p.evolve("caramelo"), "Nível máximo.", "mensagem exata")
	eq(p.coins, 100000, "não gastou")
	eq(p.guardians["caramelo"]["level"], 30, "continua 30")


func test_evoluir_bloqueado_concorda_no_feminino() -> void:
	var P = prof()
	if P == null:
		return
	var p = P.fresh("p01")
	p.coins = 1000
	eq(p.evolve("iara"), "A Iara ainda está bloqueada.", "article 'a' -> bloqueada")
	eq(p.evolve("mula"), "A Mula sem Cabeça ainda está bloqueada.", "article 'a' -> bloqueada")
	eq(p.coins, 1000, "não gastou")


# --- §5.4: ordem da lista unlocked ------------------------------------------------

func test_desbloqueio_por_fragmentos_vem_antes_do_capitulo() -> void:
	var P = prof()
	if P == null:
		return
	var p = P.fresh("p01")
	p.guardians["cobra"]["fragments"] = 9
	var ret: Dictionary = p.record_result(resultado("c1-20", ["cobra"], {"stars": 1}), "c2-01", 1)
	eq(ret.get("unlocked"), ["cobra", "saci", "batatao", "boitata"], "fragmentos primeiro, depois capítulo")
	var dono = P.fresh("p01")
	dono.guardians["saci"]["unlocked"] = true
	dono.guardians["cobra"]["fragments"] = 9
	var ret2: Dictionary = dono.record_result(resultado("c1-20", ["cobra"], {"stars": 1}), "c2-01", 1)
	eq(ret2.get("unlocked"), ["cobra", "batatao", "boitata"], "Saci já era seu: não é anunciado")


func test_desbloqueio_por_fragmentos_e_capitulo_entra_so_nos_fragmentos() -> void:
	var P = prof()
	if P == null:
		return
	var p = P.fresh("p01")
	p.guardians["boitata"]["fragments"] = 9
	p.guardians["cobra"]["fragments"] = 9
	var ret: Dictionary = p.record_result(resultado("c1-20", ["cobra", "boitata"], {"stars": 1}), "c2-01", 1)
	eq(ret.get("unlocked"), ["boitata", "cobra", "saci", "batatao"],
		"grupo dos fragmentos na ordem fixa; Boitatá não se repete no grupo do capítulo")


# --- Caso 13: migração v0 e perfil novo (legacy_path próprio) ----------------------

func _ids_do_jogo() -> Array:
	var ids := []
	for lv in LevelLoader.load_game():
		ids.append(lv["id"])
	return ids


func _legado(path: String, liberada: int, estrelas: Dictionary) -> void:
	var cf := ConfigFile.new()
	cf.set_value("progresso", "liberada", liberada)
	for k in estrelas:
		cf.set_value("estrelas", str(k), estrelas[k])
	cf.save(path)


func test_sem_perfil_e_sem_legado_comeca_perfil_novo() -> void:
	var P = prof()
	if P == null:
		return
	var path := ARQ % "novo"
	var leg := ARQ % "novo_legado"
	apagar(path)
	apagar(leg)
	var ids := _ids_do_jogo()
	var res: Dictionary = P.load_from(path, ids, leg)
	eq(res.get("ok"), true, "ok")
	eq(res.get("error"), "", "sem erro")
	eq(res.get("migrated"), false, "nada migrado")
	var q = res.get("profile")
	ok(q != null, "perfil não nulo")
	if q != null:
		eq(q.to_dict(), P.fresh(ids[0]).to_dict(), "igual ao perfil novo")
	ok(not FileAccess.file_exists(path), "load_from só lê: não cria o perfil")
	apagar(path)
	apagar(leg)


func test_migracao_v0_liberadas_estrelas_e_moedas() -> void:
	var P = prof()
	if P == null:
		return
	var path := ARQ % "mig"
	var leg := ARQ % "mig_legado"
	apagar(path)
	apagar(leg)
	_legado(leg, 5, {"0": 3, "1": 2, "4": 1, "7": 5, "99": 3, "x": 2})
	var antes := FileAccess.get_file_as_string(leg)
	var res: Dictionary = P.load_from(path, _ids_do_jogo(), leg)
	eq(res.get("ok"), true, "ok")
	eq(res.get("error"), "", "sem erro")
	eq(res.get("migrated"), true, "migrado")
	var q = res.get("profile")
	if q == null:
		ok(false, "perfil nulo")
	else:
		eq(q.liberadas, ["p01", "p02", "p03", "p04", "p05", "p06"], "liberada=5 -> p01..p06")
		eq(q.stars, {"p01": 3, "p02": 2, "p05": 1}, "estrelas migradas; inválidas descartadas")
		eq(q.coins, 60, "10 x (3 + 2 + 1)")
		eq(q.gold, {}, "sem ouro")
		for gid in q.guardians:
			eq(q.guardians[gid]["unlocked"], gid == "caramelo", "só o Caramelo desbloqueado: " + gid)
			eq(q.guardians[gid]["fragments"], 0, "0 fragmentos: " + gid)
	eq(FileAccess.get_file_as_string(leg), antes, "legado intacto")
	ok(not FileAccess.file_exists(path), "load_from só lê: não cria o perfil")
	apagar(path)
	apagar(leg)


func test_migracao_v0_prototipo_completo_desbloqueia_saci_e_iara() -> void:
	var P = prof()
	if P == null:
		return
	var path := ARQ % "mig10"
	var leg := ARQ % "mig10_legado"
	apagar(path)
	apagar(leg)
	var est := {}
	for i in 10:
		est[str(i)] = 1
	_legado(leg, 10, est)
	var ids := _ids_do_jogo()
	var res: Dictionary = P.load_from(path, ids, leg)
	eq(res.get("migrated"), true, "migrado")
	var q = res.get("profile")
	if q == null:
		ok(false, "perfil nulo")
	else:
		eq(q.liberadas, ids.slice(0, 11), "liberada=10 -> p01..c1-01")
		eq(q.coins, 100, "10 estrelas = 100 moedas")
		for gid in q.guardians:
			eq(q.guardians[gid]["unlocked"], gid in ["caramelo", "saci", "iara"], "desbloqueio do cap. 0: " + gid)
	apagar(path)
	apagar(leg)


func test_perfil_existente_ignora_o_legado() -> void:
	var P = prof()
	if P == null:
		return
	var path := ARQ % "com_legado"
	var leg := ARQ % "com_legado_legado"
	apagar(path)
	apagar(leg)
	var p = P.fresh("p01")
	p.coins = 7
	p.save_to(path)
	_legado(leg, 5, {"0": 3})
	var res: Dictionary = P.load_from(path, _ids_do_jogo(), leg)
	eq(res.get("migrated"), false, "perfil v1 existe: legado não é lido")
	var q = res.get("profile")
	if q != null:
		eq(q.coins, 7, "moedas do perfil v1")
	apagar(path)
	apagar(leg)


func test_legado_ilegivel_comeca_perfil_novo_e_nao_mexe_no_legado() -> void:
	var P = prof()
	if P == null:
		return
	var path := ARQ % "leg_ruim"
	var leg := ARQ % "leg_ruim_legado"
	apagar(path)
	apagar(leg)
	escrever_texto(leg, "isto não é um progresso {{{ [[[\n= = =\n")
	var antes := FileAccess.get_file_as_string(leg)
	var ids := _ids_do_jogo()
	var res: Dictionary = P.load_from(path, ids, leg)
	eq(res.get("ok"), false, "falhou")
	eq(res.get("migrated"), false, "nada migrado")
	eq(res.get("error"), "Progresso antigo ilegível: começando um perfil novo.", "mensagem exata")
	var q = res.get("profile")
	ok(q != null, "perfil não nulo")
	if q != null:
		eq(q.to_dict(), P.fresh(ids[0]).to_dict(), "perfil novo")
		eq(q.read_only, false, "o novo pode ser salvo")
	eq(FileAccess.get_file_as_string(leg), antes, "legado intacto")
	ok(not FileAccess.file_exists(path), "load_from só lê: não cria o perfil")
	apagar(path)
	apagar(leg)
