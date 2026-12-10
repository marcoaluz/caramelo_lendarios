extends "res://tests/base_test.gd"
## Energia no Modo Infinito (P42): docs/PROGRESSAO.md §19 (casos de teste no §19.13).
## Escrito antes do código (TDD): a API nova é acessada por load/get/set/has_method/call, nunca
## direto, para o arquivo carregar mesmo sem a implementação.
##
## Interface esperada
##   scripts/progress/energy.gd   class_name Energy (puro: sem Time, randi ou rede)
##     ENERGY_MAX, ENERGY_REGEN_SECONDS, ENERGY_COST_INFINITE, ENERGY_COST_DAILY,
##     ENERGY_ADS_PER_DAY, ENERGY_PER_AD
##     static refresh(energy: int, anchor: int, now: int) -> Dictionary {"energy", "anchor"}
##     static seconds_to_next(energy: int, anchor: int, now: int) -> int
##     static can_watch_ad(profile, date_str: String, now: int) -> bool   (não muda o perfil)
##   Profile: energy, energy_anchor, energy_ad_date, energy_ad_count (também no to_dict)
##     energy_now(now) -> int · spend_energy(now, cost) -> bool
##     reward_energy_ad(date_str, now) -> String
##     arquivo v5: [energia] atual, ancora, anuncio_data, anuncio_qtd
##   Interface (o relógio é Time.get_unix_time_from_system(); a data é app.today()):
##     Início: um Label "Energia N/5[ · +1 em M min]" entre os botões "Modo Infinito" e
##     "Guardiões", escondido com o Infinito trancado; um Timer de 30 s atualiza a linha.
##     app.open_infinite() gasta 1 (app.play_infinite(n), usado por "Próxima", não gasta).
##     Painel "Sem energia" dentro de app.home: Labels e Buttons com os textos do §19.7, num
##     mesmo contêiner, na ordem do doc. A mensagem de anúncio ganho vai em app.home.msg_label.

const ENERGY_PATH := "res://scripts/progress/energy.gd"
const PROFILE_PATH := "res://scripts/progress/profile.gd"
const ECON_PATH := "res://scripts/progress/economy.gd"
const LOADER_PATH := "res://scripts/level_loader.gd"
const BLOCK := "res://data/infinite/bloco_1.json"
const UiDriver = preload("res://tools/ui_driver.gd")

const ARQ := "user://teste_energia_%s.cfg"
const NAV_PROFILE := "user://teste_energia_perfil.cfg"
const NAV_SETTINGS := "user://teste_energia_ajustes.cfg"
const NAV_LEGACY := "user://teste_energia_sem_legado.cfg"

const R := 1800
const DAY := "2027-01-04"
const NEXT_DAY := "2027-01-05"
const PREV_DAY := "2027-01-03"
const CAMPOS := ["energy", "energy_anchor", "energy_ad_date", "energy_ad_count"]

const MSG_FULL := "Energia cheia."
const MSG_AD_LIMIT := "Anúncios de energia de hoje acabaram."
const MSG_AD_UNFINISHED := "Anúncio não terminou: sem energia."
const MSG_GOT := "Você ganhou 1 energia. Toque em Modo Infinito para jogar."
const TXT_TITLE := "Sem energia"
const TXT_FREE := "A campanha e o Desafio do Dia não gastam energia."
const TXT_AD := "Ver anúncio: +1 energia"
const TXT_AD_LIMIT := "Anúncios de energia de hoje acabaram"
const MSG_LOCK_MATA := "Vença A Mata na campanha para abrir o Modo Infinito."
const MSG_LOCK_101 := "Fase 101 do Infinito: vença O Rio na campanha para seguir."
const MSG_UNAVAILABLE := "Modo Infinito indisponível. Atualize o jogo."


## Provedor de anúncio controlado pelo teste.
class SpyAd extends AdProvider:
	var finishes := false
	var shown := 0

	func is_available() -> bool:
		return true

	func show_rewarded(on_done: Callable) -> void:
		shown += 1
		on_done.call(finishes)


# ---------------------------------------------------------------- helpers de unidade

func apagar(path: String) -> void:
	if FileAccess.file_exists(path):
		DirAccess.remove_absolute(path)


## Script Energy, ou null (com a falha registrada).
func en():
	if not ResourceLoader.exists(ENERGY_PATH):
		ok(false, "script %s não existe" % ENERGY_PATH)
		return null
	return load(ENERGY_PATH)


## Perfil novo com os campos de energia, ou null.
func novo():
	var p = load(PROFILE_PATH).fresh("p01")
	for campo in CAMPOS:
		if not (campo in p):
			ok(false, "Profile sem o campo '%s'" % campo)
			return null
	for metodo in ["energy_now", "spend_energy", "reward_energy_ad"]:
		if not p.has_method(metodo):
			ok(false, "Profile sem o método '%s'" % metodo)
			return null
	return p


## Perfil novo com (energia, âncora), ou null.
func com(energia: int, ancora: int):
	var p = novo()
	if p != null:
		p.set("energy", energia)
		p.set("energy_anchor", ancora)
	return p


func estado(p) -> Dictionary:
	return {"energy": p.get("energy"), "anchor": p.get("energy_anchor")}


func par(energia: int, ancora: int) -> Dictionary:
	return {"energy": energia, "anchor": ancora}


func refresh(E, energia: int, ancora: int, now: int) -> Dictionary:
	return E.call("refresh", energia, ancora, now)


# ---------------------------------------------------------------- constantes e recarga

func test_constantes_da_energia() -> void:
	var E = en()
	if E == null:
		return
	var esperado := {
		"ENERGY_MAX": 5, "ENERGY_REGEN_SECONDS": 1800, "ENERGY_COST_INFINITE": 1,
		"ENERGY_COST_DAILY": 0, "ENERGY_ADS_PER_DAY": 2, "ENERGY_PER_AD": 1,
	}
	var consts: Dictionary = E.get_script_constant_map()
	for k in esperado:
		eq(consts.get(k), esperado[k], "Energy.%s" % k)


func test_recarga_soma_1_a_cada_30_min_e_guarda_a_fracao() -> void:
	var E = en()
	if E == null:
		return
	eq(refresh(E, 2, 1000, 4600), par(4, 4600), "duas recargas completas")
	eq(refresh(E, 2, 1000, 4599), par(3, 2800), "1 s antes da segunda: âncora guarda a fração")
	eq(refresh(E, 2, 1000, 2799), par(2, 1000), "antes da primeira nada muda")


func test_recarga_enche_e_para_em_5() -> void:
	var E = en()
	if E == null:
		return
	eq(refresh(E, 3, 1000, 1000 + 10 * R), par(5, 1000 + 10 * R), "satura em 5")
	eq(refresh(E, 9, 1000, 2000), par(5, 2000), "acima do teto vira 5")


func test_energia_cheia_reinicia_a_ancora_e_o_gasto_comeca_a_contar_dali() -> void:
	var E = en()
	var p = com(5, 50)
	if E == null or p == null:
		return
	eq(refresh(E, 5, 50, 9000), par(5, 9000), "cheia: âncora = agora")
	eq(p.call("spend_energy", 9000, 1), true, "gastou 1")
	eq(estado(p), par(4, 9000), "recarga conta a partir do gasto")
	eq(p.call("energy_now", 10799), 4, "1 s antes dos 30 min")
	eq(p.call("energy_now", 10800), 5, "30 min depois")


func test_relogio_atrasado_nao_da_nem_tira_energia() -> void:
	var E = en()
	if E == null:
		return
	eq(refresh(E, 1, 10000, 5000), par(1, 5000), "âncora volta para agora")
	eq(refresh(E, 1, 5000, 6800), par(2, 6800), "30 min depois da correção soma 1")


func test_relogio_adiantado_enche_ate_5() -> void:
	var E = en()
	if E == null:
		return
	eq(refresh(E, 0, 10000, 96400), par(5, 96400), "um dia à frente: cheia, nunca mais que 5")


func test_recarga_e_idempotente_e_chamadas_no_meio_nao_mudam_o_resultado() -> void:
	var E = en()
	if E == null:
		return
	var casos := [
		[2, 1000, 4600], [2, 1000, 4599], [3, 1000, 1000 + 10 * R], [5, 50, 9000],
		[1, 10000, 5000], [0, 10000, 96400],
	]
	for c in casos:
		var uma := refresh(E, c[0], c[1], c[2])
		eq(refresh(E, uma["energy"], uma["anchor"], c[2]), uma, "duas vezes = uma: %s" % str(c))
	var x := par(0, 1000)
	for t in [2000, 3700, 5000]:
		x = refresh(E, x["energy"], x["anchor"], t)
	eq(x, refresh(E, 0, 1000, 5000), "passo a passo = direto")
	eq(x, par(2, 4600), "valor esperado")


func test_ancora_zero_comeca_a_contar_agora_sem_dar_energia() -> void:
	var E = en()
	if E == null:
		return
	eq(refresh(E, 5, 0, 7000), par(5, 7000), "cheia")
	eq(refresh(E, 3, 0, 7000), par(3, 7000), "3 continua 3")


func test_relogio_invalido_nao_muda_nada_e_o_gasto_usa_o_gravado() -> void:
	var E = en()
	var p = com(2, 1000)
	if E == null or p == null:
		return
	eq(refresh(E, 2, 1000, 0), par(2, 1000), "now = 0")
	eq(refresh(E, 2, 1000, -50), par(2, 1000), "now negativo")
	eq(p.call("spend_energy", 0, 1), true, "gasta o que está gravado")
	eq(estado(p), par(1, 1000), "só a energia desce")


func test_segundos_ate_a_proxima_energia() -> void:
	var E = en()
	if E == null:
		return
	eq(E.call("seconds_to_next", 3, 1000, 1060), 1740, "faltam 29 min")
	eq(E.call("seconds_to_next", 3, 1000, 2799), 1, "falta 1 s")
	eq(E.call("seconds_to_next", 3, 1000, 2800), 1800, "acabou de recarregar: 4/5, mais 30 min")
	eq(E.call("seconds_to_next", 5, 1000, 1060), 0, "cheia")
	eq(E.call("seconds_to_next", 4, 1000, 2800), 0, "encheu na própria leitura")


# ---------------------------------------------------------------- gastar

func test_perfil_novo_comeca_com_energia_cheia() -> void:
	var p = novo()
	if p == null:
		return
	eq(p.get("energy"), 5, "energia")
	eq(p.get("energy_anchor"), 0, "sem relógio ainda")
	eq(p.get("energy_ad_date"), "", "nenhum anúncio")
	eq(p.get("energy_ad_count"), 0, "contador")
	var d: Dictionary = p.to_dict()
	for k in CAMPOS:
		ok(d.has(k), "to_dict sem %s" % k)


func test_gastar_tira_a_energia_e_aplica_a_recarga_antes() -> void:
	var p = com(0, 1000)
	if p == null:
		return
	eq(p.call("spend_energy", 1000 + R, 1), true, "a recarga vencida já pode ser gasta")
	eq(estado(p), par(0, 1000 + R), "0 de novo, âncora avançou")


func test_gastar_sem_energia_recusa_e_nao_muda_nada() -> void:
	var t := 50000
	var p = com(0, t - 100)
	if p == null:
		return
	eq(p.call("spend_energy", t, 1), false, "sem energia")
	eq(estado(p), par(0, t - 100), "energia 0 e âncora intacta")


func test_custo_zero_sempre_passa_e_nao_gasta() -> void:
	var t := 50000
	var p = com(0, t - 100)
	if p == null:
		return
	eq(p.call("spend_energy", t, 0), true, "custo 0 com energia 0")
	eq(p.call("spend_energy", t, -3), true, "custo negativo")
	eq(estado(p), par(0, t - 100), "nada ganha, nada perde")


func test_nada_alem_do_relogio_e_do_anuncio_da_energia() -> void:
	var t := 50000
	var p = com(2, t)
	if p == null:
		return
	p.coins = 10000
	eq(p.call("buy_hint"), "", "comprou dica")
	eq(p.call("buy_guardian", "curupira"), "", "comprou guardião")
	p.record_result({
		"id": "c1-20", "mode": "progressao", "win": true, "stars": 3, "best_stars": 0,
		"used": ["caramelo"], "gold": 0, "best_gold": 0,
	}, "c2-01", 1)
	eq(Infinite.record_win(p, 1, 3)["first"], true, "venceu a fase 1 do Infinito")
	eq(estado(p), par(2, t), "compras e vitórias não mexem na energia")


# ---------------------------------------------------------------- anúncio

func test_anuncio_da_1_energia_ate_2_vezes_por_data() -> void:
	var E = en()
	var t := 50000
	var p = com(0, t)
	if E == null or p == null:
		return
	eq(E.call("can_watch_ad", p, DAY, t), true, "pode ver")
	eq(p.call("reward_energy_ad", DAY, t), "", "1º anúncio")
	eq(p.get("energy"), 1, "energia 1")
	eq(p.get("energy_ad_date"), DAY, "data gravada")
	eq(p.get("energy_ad_count"), 1, "contador 1")
	eq(p.call("reward_energy_ad", DAY, t), "", "2º anúncio")
	eq(p.get("energy"), 2, "energia 2")
	eq(p.get("energy_ad_count"), 2, "contador 2")
	eq(E.call("can_watch_ad", p, DAY, t), false, "3º não pode")
	eq(p.call("reward_energy_ad", DAY, t), MSG_AD_LIMIT, "3º recusado")
	eq(estado(p), par(2, t), "energia intacta")
	eq(p.get("energy_ad_count"), 2, "contador intacto")


func test_limite_do_anuncio_libera_no_dia_seguinte_e_nao_zera_se_a_data_voltar() -> void:
	var E = en()
	var t := 50000
	var p = com(0, t)
	if E == null or p == null:
		return
	p.set("energy_ad_date", DAY)
	p.set("energy_ad_count", 2)
	eq(E.call("can_watch_ad", p, PREV_DAY, t), false, "data anterior")
	eq(p.call("reward_energy_ad", PREV_DAY, t), MSG_AD_LIMIT, "recusado")
	eq(p.get("energy_ad_date"), DAY, "data gravada intacta")
	eq(p.get("energy"), 0, "sem energia")
	eq(E.call("can_watch_ad", p, NEXT_DAY, t), true, "data seguinte")
	eq(p.call("reward_energy_ad", NEXT_DAY, t), "", "aceito")
	eq(p.get("energy_ad_date"), NEXT_DAY, "data nova")
	eq(p.get("energy_ad_count"), 1, "contador recomeça")
	eq(p.get("energy"), 1, "energia 1")


func test_anuncio_com_data_invalida_ou_energia_cheia_nao_vale() -> void:
	var E = en()
	var t := 50000
	var p = com(0, t)
	if E == null or p == null:
		return
	for ruim in ["", "lixo", "2027-02-30"]:
		eq(E.call("can_watch_ad", p, ruim, t), false, "data '%s'" % ruim)
	var q = com(5, t)
	eq(E.call("can_watch_ad", q, DAY, t), false, "cheia")
	eq(q.call("reward_energy_ad", DAY, t), MSG_FULL, "mensagem de cheia")
	eq(q.get("energy"), 5, "continua 5")
	eq(q.get("energy_ad_count"), 0, "não conta anúncio")
	eq(q.get("energy_ad_date"), "", "não grava data")
	# 4 gravada, mas a recarga já completou: está cheia
	var s = com(4, t - R)
	eq(E.call("can_watch_ad", s, DAY, t), false, "cheia depois da recarga")
	eq(s.call("reward_energy_ad", DAY, t), MSG_FULL, "cheia depois da recarga")
	eq(s.get("energy_ad_count"), 0, "não conta")


func test_perguntar_se_pode_ver_anuncio_nao_muda_o_perfil() -> void:
	var E = en()
	var p = com(1, 1000)
	if E == null or p == null:
		return
	var antes: Dictionary = p.to_dict()
	eq(E.call("can_watch_ad", p, DAY, 1000 + R), true, "pode")
	eq(p.to_dict(), antes, "consulta pura")


func test_anuncio_nao_perde_a_fracao_ja_passada_e_nao_mexe_no_limite_das_dicas() -> void:
	var t := 50000
	var p = com(3, t - 1000)
	if p == null:
		return
	p.set("ad_date", DAY)
	p.set("ad_count", 1)
	var dicas: int = p.hints
	eq(p.call("reward_energy_ad", DAY, t), "", "aceito")
	eq(estado(p), par(4, t - 1000), "âncora fica")
	eq(p.get("ad_count"), 1, "contador das dicas intacto")
	eq(p.get("ad_date"), DAY, "data das dicas intacta")
	eq(p.hints, dicas, "saldo de dicas intacto")
	eq(p.call("reward_energy_ad", DAY, t), "", "segundo anúncio chega a 5")
	eq(estado(p), par(5, t), "cheia: âncora = agora")


# ---------------------------------------------------------------- perfil v5

func test_salvar_e_carregar_guarda_a_secao_energia() -> void:
	var p = com(2, 123456)
	if p == null:
		return
	var path := ARQ % "ida_volta"
	apagar(path)
	p.set("energy_ad_date", DAY)
	p.set("energy_ad_count", 1)
	eq(p.save_to(path), OK, "salvou")
	var cf := ConfigFile.new()
	eq(cf.load(path), OK, "ConfigFile lê")
	eq(load(ECON_PATH).get("FORMAT_VERSION"), 5, "FORMAT_VERSION = 5")
	eq(cf.get_value("perfil", "versao", -1), 5, "versao=5")
	eq(cf.get_value("energia", "atual", -1), 2, "[energia] atual")
	eq(cf.get_value("energia", "ancora", -1), 123456, "[energia] ancora")
	eq(cf.get_value("energia", "anuncio_data", ""), DAY, "[energia] anuncio_data")
	eq(cf.get_value("energia", "anuncio_qtd", -1), 1, "[energia] anuncio_qtd")
	var res: Dictionary = load(PROFILE_PATH).load_from(path, ["p01"])
	eq(res.get("ok"), true, "carregou")
	eq(res.get("profile").to_dict(), p.to_dict(), "ida e volta sem perda (a carga não recarrega)")
	apagar(path)


func test_migracao_v4_para_v5_e_silenciosa_e_comeca_com_energia_cheia() -> void:
	var p = novo()
	if p == null:
		return
	var path := ARQ % "v4"
	apagar(path)
	p.coins = 321
	p.liberadas = ["p01", "p02"]
	p.stars = {"p01": 3, "c1-20": 2}
	p.hints = 7
	p.ad_date = DAY
	p.ad_count = 2
	p.inf_best = 12
	p.inf_current = 13
	p.inf_stars = {"inf-0001": 3}
	p.save_to(path)
	var cf := ConfigFile.new()
	cf.load(path)
	if cf.has_section("energia"):
		cf.erase_section("energia")
	cf.set_value("perfil", "versao", 4)
	cf.save(path)
	var antes := FileAccess.get_file_as_string(path)
	var res: Dictionary = load(PROFILE_PATH).load_from(path, ["p01"])
	eq(res.get("ok"), true, "v4 carrega")
	eq(res.get("error"), "", "sem mensagem")
	eq(res.get("migrated"), false, "nada a avisar")
	var q = res.get("profile")
	eq(q.read_only, false, "gravável")
	eq(q.get("energy"), 5, "cheia")
	eq(q.get("energy_anchor"), 0, "âncora 0")
	eq(q.get("energy_ad_date"), "", "sem anúncio")
	eq(q.get("energy_ad_count"), 0, "contador 0")
	eq(q.to_dict(), p.to_dict(), "nenhum outro campo muda")
	var outra = load(PROFILE_PATH).load_from(path, ["p01"]).get("profile")
	eq(outra.to_dict(), q.to_dict(), "mesma entrada, mesmo perfil")
	eq(FileAccess.get_file_as_string(path), antes, "load_from não regrava")
	apagar(path)


## Grava um perfil válido, troca a seção [energia] e devolve o perfil carregado.
func _carregar_energia(valores: Dictionary):
	var path := ARQ % "ruim"
	apagar(path)
	load(PROFILE_PATH).fresh("p01").save_to(path)
	var cf := ConfigFile.new()
	cf.load(path)
	cf.set_value("perfil", "versao", 5)
	if cf.has_section("energia"):
		cf.erase_section("energia")
	for k in valores:
		cf.set_value("energia", k, valores[k])
	cf.save(path)
	var res: Dictionary = load(PROFILE_PATH).load_from(path, ["p01"])
	apagar(path)
	eq(res.get("ok"), true, "carregou %s" % str(valores))
	eq(res.get("error"), "", "sem aviso %s" % str(valores))
	return res.get("profile")


func test_carga_com_valores_ruins_e_saturada() -> void:
	if novo() == null:
		return
	var casos := [
		# [gravado, atual, ancora, data, qtd]
		[{}, 5, 0, "", 0],
		[{"atual": 9}, 5, 0, "", 0],
		[{"atual": "x"}, 5, 0, "", 0],
		[{"atual": -2}, 0, 0, "", 0],
		[{"atual": 1, "ancora": -3}, 1, 0, "", 0],
		[{"atual": 1, "ancora": "x"}, 1, 0, "", 0],
		[{"anuncio_data": DAY, "anuncio_qtd": 7}, 5, 0, DAY, 2],
		[{"anuncio_data": DAY, "anuncio_qtd": -1}, 5, 0, DAY, 0],
		[{"anuncio_data": DAY, "anuncio_qtd": "x"}, 5, 0, DAY, 0],
		[{"anuncio_data": "2027-13-40", "anuncio_qtd": 2}, 5, 0, "", 0],
		[{"anuncio_data": 20270104, "anuncio_qtd": 2}, 5, 0, "", 0],
	]
	for c in casos:
		var q = _carregar_energia(c[0])
		eq(q.get("energy"), c[1], "atual de %s" % str(c[0]))
		eq(q.get("energy_anchor"), c[2], "ancora de %s" % str(c[0]))
		eq(q.get("energy_ad_date"), c[3], "anuncio_data de %s" % str(c[0]))
		eq(q.get("energy_ad_count"), c[4], "anuncio_qtd de %s" % str(c[0]))


func test_carregar_nao_aplica_a_recarga() -> void:
	if novo() == null:
		return
	var q = _carregar_energia({"atual": 0, "ancora": 1})
	eq(estado(q), par(0, 1), "a primeira leitura da interface é que recarrega")


func test_perfil_somente_leitura_gasta_e_ganha_so_em_memoria() -> void:
	var t := 50000
	var p = com(3, t)
	if p == null:
		return
	var path := ARQ % "somente_leitura"
	apagar(path)
	p.save_to(path)
	var antes := FileAccess.get_file_as_string(path)
	p.read_only = true
	eq(p.call("spend_energy", t, 1), true, "gasta")
	eq(p.get("energy"), 2, "em memória")
	eq(p.call("reward_energy_ad", DAY, t), "", "ganha")
	eq(p.get("energy"), 3, "em memória")
	eq(p.save_to(path), ERR_UNAUTHORIZED, "não salva")
	eq(FileAccess.get_file_as_string(path), antes, "arquivo intacto")
	apagar(path)


# ---------------------------------------------------------------- varredura

## Código sem as linhas de comentário.
func _codigo(path: String) -> String:
	var out: Array = []
	for l in FileAccess.get_file_as_string(path).split("\n"):
		if not l.strip_edges().begins_with("#"):
			out.append(l)
	return "\n".join(out)


func test_varredura_energia_e_pura_e_fica_fora_das_regras_e_das_compras() -> void:
	ok(FileAccess.file_exists(ENERGY_PATH), "scripts/progress/energy.gd existe")
	if FileAccess.file_exists(ENERGY_PATH):
		var txt := _codigo(ENERGY_PATH)
		var relogio := RegEx.create_from_string("\\bTime\\b")
		ok(relogio.search(txt) == null, "energy.gd não lê Time")
		for t in ["randi", "randf", "randomize", "HTTPRequest", "HTTPClient", "StreamPeerTCP",
				"WebSocketPeer", "PacketPeerUDP", "TCPServer"]:
			ok(not txt.contains(t), "energy.gd usa %s" % t)
	var regras: Array = [
		"res://scripts/rules.gd", LOADER_PATH, "res://tools/validate_levels.gd",
		"res://tools/generate_levels.gd", "res://tools/generate_infinite.gd",
		"res://tools/generate_daily.gd",
	]
	for f in DirAccess.get_files_at("res://scripts/rules"):
		if f.ends_with(".gd"):
			regras.append("res://scripts/rules/" + f)
	for a in regras:
		var txt := FileAccess.get_file_as_string(a).to_lower()
		ok(txt != "", "leu %s" % a)
		ok(not txt.contains("energy") and not txt.contains("energia"), "%s fala de energia" % a)
	var compras: Array = ["res://scripts/guardians_screen.gd"]
	for f in DirAccess.get_files_at("res://scripts/purchases"):
		if f.ends_with(".gd"):
			compras.append("res://scripts/purchases/" + f)
	var escrita := RegEx.create_from_string("\\benergy\\w*\\s*[-+*]?=[^=]")
	for a in compras:
		var txt := FileAccess.get_file_as_string(a)
		ok(not txt.contains("spend_energy") and not txt.contains("reward_energy_ad"),
			"%s mexe na energia" % a)
		ok(escrita.search(txt) == null, "%s escreve na energia" % a)


# ---------------------------------------------------------------- helpers de interface

func agora() -> int:
	return int(Time.get_unix_time_from_system())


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
	app.today_override = DAY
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


## App com os campos de energia, ou null (com a falha registrada).
func _app_energia() -> Control:
	var app := _app()
	for campo in CAMPOS:
		if not (campo in app.profile):
			ok(false, "Profile sem o campo '%s'" % campo)
			_close(app)
			return null
	return app


func _ultimos() -> Array:
	var out := ["", "", "", ""]
	for lv in LevelLoader.load_game():
		out[int(lv["book"])] = str(lv["id"])
	return out


## Vence os capítulos de `livros` e atualiza a Início.
func _liberar(app: Control, livros: Array = [1]) -> void:
	var ids := _ultimos()
	for b in livros:
		app.profile.stars[ids[b]] = 3
	app.open_home()


## `n` de energia, com a recarga começada há `atras` segundos; atualiza a Início.
func _energia(app: Control, n: int, atras := 70) -> void:
	app.profile.set("energy", n)
	app.profile.set("energy_anchor", agora() - atras)
	app.open_home()


func _walk(n: Node, out: Array) -> Array:
	if not n.is_queued_for_deletion():
		out.append(n)
		for c in n.get_children():
			_walk(c, out)
	return out


func _botao(raiz: Node, texto: String) -> Button:
	for n in _walk(raiz, []):
		if n is Button and (n as Button).is_visible_in_tree() and (n as Button).text == texto:
			return n
	return null


func _rotulo(raiz: Node, texto: String) -> Label:
	for n in _walk(raiz, []):
		if n is Label and (n as Label).is_visible_in_tree() and (n as Label).text == texto:
			return n
	return null


func _tocar(raiz: Node, texto: String) -> bool:
	var b := _botao(raiz, texto)
	if b == null:
		ok(false, "botão '%s' não achado" % texto)
		return false
	ok(not b.disabled, "botão %s ativo" % texto)
	b.pressed.emit()
	return true


## Textos "Energia N/5..." visíveis na Início (com o painel fechado, só a linha).
func _linhas_energia(app: Control) -> Array:
	var out: Array = []
	for n in _walk(app.home, []):
		if n is Label and (n as Label).is_visible_in_tree() and (n as Label).text.begins_with("Energia "):
			out.append((n as Label).text)
	return out


func _painel_aberto(app: Control) -> bool:
	return _rotulo(app.home, TXT_TITLE) != null


## O contêiner do painel: o menor ancestral do título que tem o botão Voltar.
func _painel(app: Control) -> Node:
	var n: Node = _rotulo(app.home, TXT_TITLE)
	while n != null and n != app.home:
		if _botao(n, "Voltar") != null:
			return n
		n = n.get_parent()
	return null


## Textos visíveis do painel (Labels e Buttons), de cima para baixo.
func _textos_painel(app: Control) -> Array:
	var p := _painel(app)
	if p == null:
		return []
	var out: Array = []
	for n in _walk(p, []):
		if (n is Label or n is Button) and (n as Control).is_visible_in_tree() and str(n.get("text")) != "":
			out.append(str(n.get("text")))
	return out


func _salvo(chave: String) -> int:
	var cf := ConfigFile.new()
	if cf.load(NAV_PROFILE) != OK:
		return -1
	return int(cf.get_value("energia", chave, -1))


func _exemplo(n: int) -> Array:
	var bloco: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(BLOCK))
	var out: Array = []
	for p in bloco["levels"][n - 1]["meta"]["example"]:
		out.append(g(str(p["type"]), int(p["x"]), int(p["y"]), int(p["dir"])))
	return out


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


# ---------------------------------------------------------------- linha da Início

func test_inicio_mostra_a_energia_entre_modo_infinito_e_guardioes() -> void:
	var app := _app_energia()
	if app == null:
		return
	_liberar(app)
	eq(_linhas_energia(app), ["Energia 5/5"], "cheia, sem contagem")
	var nos := _walk(app.home, [])
	var linha := nos.find(_rotulo(app.home, "Energia 5/5"))
	ok(linha > nos.find(_botao(app.home, "Modo Infinito")), "abaixo do Modo Infinito")
	ok(linha < nos.find(_botao(app.home, "Guardiões")), "antes de Guardiões")
	_close(app)


func test_inicio_mostra_os_minutos_que_faltam_arredondados_para_cima() -> void:
	var app := _app_energia()
	if app == null:
		return
	_liberar(app)
	_energia(app, 3, 70)
	eq(_linhas_energia(app), ["Energia 3/5 · +1 em 29 min"], "faltam 1730 s")
	_energia(app, 3, R - 30)
	eq(_linhas_energia(app), ["Energia 3/5 · +1 em 1 min"], "faltam 30 s")
	_energia(app, 3, R + 70)
	eq(_linhas_energia(app), ["Energia 4/5 · +1 em 29 min"], "a Início aplica a recarga")
	_close(app)


func test_linha_de_energia_some_com_o_infinito_trancado() -> void:
	var app := _app_energia()
	if app == null:
		return
	eq(_linhas_energia(app), [], "perfil novo: trancado, sem linha")
	_liberar(app)
	eq(_linhas_energia(app), ["Energia 5/5"], "liberou: aparece")
	app.profile.inf_best = 100
	app.profile.inf_current = 101
	app.open_home()
	eq(_linhas_energia(app), [], "fase 101 sem O Rio: trancado de novo")
	_close(app)


func test_linha_de_energia_atualiza_a_cada_30_s() -> void:
	var app := _app_energia()
	if app == null:
		return
	_liberar(app)
	var timers := _walk(app, []).filter(func(n): return n is Timer and is_equal_approx(n.wait_time, 30.0))
	eq(timers.size(), 1, "um Timer de 30 s na interface")
	if timers.size() == 1:
		var t: Timer = timers[0]
		ok(not t.one_shot and not t.is_stopped(), "repetindo")
		app.profile.set("energy", 2)
		app.profile.set("energy_anchor", agora() - 70)
		t.timeout.emit()
		eq(_linhas_energia(app), ["Energia 2/5 · +1 em 29 min"], "atualizou sozinha")
	_close(app)


# ---------------------------------------------------------------- entrar e sessão

func test_cinco_entradas_gastam_1_cada_e_a_sexta_abre_sem_energia() -> void:
	var app := _app_energia()
	if app == null:
		return
	_liberar(app)
	for i in 5:
		if not _tocar(app.home, "Modo Infinito"):
			break
		eq(app.current, "game", "entrada %d abre a fase" % (i + 1))
		eq(app.profile.get("energy"), 4 - i, "energia depois da entrada %d" % (i + 1))
		eq(_salvo("atual"), 4 - i, "salvo logo depois de gastar")
		app.go_back()
	_tocar(app.home, "Modo Infinito")
	eq(app.current, "home", "6ª não abre o tabuleiro")
	ok(_painel_aberto(app), "painel Sem energia")
	eq(app.profile.get("energy"), 0, "continua 0")
	_close(app)


func test_proxima_jogar_de_novo_e_tentar_de_novo_nao_gastam() -> void:
	var app := _app_energia()
	if app == null:
		return
	_liberar(app)
	_energia(app, 1)
	_tocar(app.home, "Modo Infinito")
	eq(app.current, "game", "entrou com a última energia")
	eq(app.profile.get("energy"), 0, "gastou na entrada")
	var game: Control = app.game
	UiDriver.place(game, _exemplo(1))
	game.resolve()
	if _tocar(game.overlay, "Jogar de novo"):
		eq(game.title_label.text, "Infinito · Fase 1", "mesma fase")
		game._on_clear()
		UiDriver.place(game, _exemplo(1))
		game.resolve()
	if _tocar(game.overlay, "Próxima"):
		eq(game.title_label.text, "Infinito · Fase 2", "fase 2 com energia 0")
		var ruim := _jogada_perdedora(game.level)
		ok(not ruim.is_empty(), "há jogada que perde")
		UiDriver.place(game, ruim)
		game.resolve()
		if _tocar(game.overlay, "Tentar de novo"):
			eq(game.title_label.text, "Infinito · Fase 2", "tenta de novo")
	app.notification(Node.NOTIFICATION_APPLICATION_PAUSED)
	app.notification(Node.NOTIFICATION_APPLICATION_RESUMED)
	eq(app.current, "game", "segundo plano não encerra a sessão")
	eq(app.profile.get("energy"), 0, "derrota não devolve, vitória não dá, sessão não gasta")
	ok(not _painel_aberto(app), "nunca corta a partida")
	_close(app)


func test_voltar_para_a_inicio_encerra_a_sessao() -> void:
	var app := _app_energia()
	if app == null:
		return
	_liberar(app)
	_energia(app, 5, 0)
	_tocar(app.home, "Modo Infinito")
	app.go_back()
	eq(app.current, "home", "voltou")
	eq(_linhas_energia(app), ["Energia 4/5 · +1 em 30 min"], "a Início mostra o gasto")
	_tocar(app.home, "Modo Infinito")
	eq(app.profile.get("energy"), 3, "entrar de novo gasta de novo")
	UiDriver.place(app.game, _exemplo(1))
	app.game.resolve()
	_tocar(app.game.overlay, "Voltar")
	_tocar(app.home, "Modo Infinito")
	eq(app.profile.get("energy"), 2, "Voltar do resultado também encerra")
	_close(app)


func test_fechar_o_app_encerra_a_sessao_com_o_gasto_ja_salvo() -> void:
	var app := _app_energia()
	if app == null:
		return
	_liberar(app)
	app.save()
	_tocar(app.home, "Modo Infinito")
	_close(app, false)
	var de_novo := _app(false)
	eq(de_novo.profile.get("energy"), 4, "gasto gravado")
	_tocar(de_novo.home, "Modo Infinito")
	eq(de_novo.profile.get("energy"), 3, "reabrir é uma entrada nova")
	_close(de_novo)


func test_infinito_no_modo_teste_tambem_gasta_1() -> void:
	var app := _app_energia()
	if app == null:
		return
	_liberar(app)
	app.set_mode("teste")
	app.open_home()
	_tocar(app.home, "Modo Infinito")
	eq(app.current, "game", "abriu")
	eq(app.profile.get("energy"), 4, "o Infinito é igual em qualquer modo")
	_close(app)


func test_perfil_somente_leitura_entra_no_infinito_gastando_so_em_memoria() -> void:
	var app := _app_energia()
	if app == null:
		return
	_liberar(app)
	app.profile.read_only = true
	apagar(NAV_PROFILE)
	_tocar(app.home, "Modo Infinito")
	eq(app.current, "game", "entrou")
	eq(app.profile.get("energy"), 4, "gastou em memória")
	ok(not FileAccess.file_exists(NAV_PROFILE), "nada gravado")
	_close(app)


## Joga a fase aberta até o resultado, com uma solução do solucionador.
func _resolver_a_fase(app: Control, onde: String) -> void:
	eq(app.current, "game", onde + ": abriu")
	UiDriver.place(app.game, Rules.solve(app.game.level, 1, 99, 1)["example"])
	app.game.resolve()
	ok(app.game.overlay.visible, onde + ": resolveu")


func test_campanha_treino_e_desafio_nunca_gastam_nem_com_energia_zero() -> void:
	var app := _app_energia()
	if app == null:
		return
	_liberar(app)
	_energia(app, 0)
	var ancora: int = app.profile.get("energy_anchor")
	_tocar(app.home, "Jogar")
	eq(app.current, "chapters", "Jogar abre os capítulos")
	var i: int = app.chapter_range(1)[0]
	app.profile.liberadas.append(str(app.levels[i]["id"]))
	app.play_level(i)
	_resolver_a_fase(app, "campanha")
	app.open_home()
	app.play_level(0)
	_resolver_a_fase(app, "Treino (Protótipo)")
	app.open_home()
	_tocar(app.home, "Desafio do Dia")
	_resolver_a_fase(app, "Desafio do Dia")
	ok(app.profile.daily.has(DAY), "a tentativa do dia foi registrada")
	eq(app.profile.get("energy"), 0, "energia continua 0")
	eq(app.profile.get("energy_anchor"), ancora, "âncora intacta")
	_close(app)


func test_campanha_e_desafio_nao_descontam_energia_cheia() -> void:
	var app := _app_energia()
	if app == null:
		return
	app.play_level(0)
	_resolver_a_fase(app, "Treino (Protótipo)")
	app.open_home()
	app.open_daily()
	_resolver_a_fase(app, "Desafio do Dia")
	eq(app.profile.get("energy"), 5, "nada descontado")
	_close(app)


func test_infinito_trancado_nao_gasta_nem_abre_o_painel() -> void:
	var app := _app_energia()
	if app == null:
		return
	_energia(app, 3)
	_tocar(app.home, "Modo Infinito")
	eq(app.home.msg_label.text, MSG_LOCK_MATA, "mensagem de hoje")
	eq(app.profile.get("energy"), 3, "não gastou")
	_liberar(app)
	app.profile.inf_best = 100
	app.profile.inf_current = 101
	_energia(app, 0)
	_tocar(app.home, "Modo Infinito")
	eq(app.current, "home", "fica na Início")
	eq(app.home.msg_label.text, MSG_LOCK_101, "mensagem do Rio, antes da energia")
	ok(not _painel_aberto(app), "sem painel")
	eq(app.profile.get("energy"), 0, "energia igual")
	_close(app)


func test_infinito_com_erro_de_carga_nao_gasta() -> void:
	var app := _app_energia()
	if app == null:
		return
	_liberar(app, [1, 2, 3])
	app.profile.inf_current = 301  # não existe no bloco: load_infinite devolve erro
	for n in [3, 0]:
		_energia(app, n)
		_tocar(app.home, "Modo Infinito")
		eq(app.current, "home", "fica na Início")
		eq(app.home.msg_label.text, MSG_UNAVAILABLE, "mensagem de hoje (energia %d)" % n)
		ok(not _painel_aberto(app), "sem painel")
		eq(app.profile.get("energy"), n, "não gastou")
	_close(app)


# ---------------------------------------------------------------- painel Sem energia

func _abrir_painel(app: Control) -> bool:
	_tocar(app.home, "Modo Infinito")
	eq(app.current, "home", "não abre o tabuleiro")
	ok(_painel_aberto(app), "painel Sem energia aberto")
	return _painel_aberto(app)


func test_painel_sem_anuncio_mostra_contagem_campanha_e_voltar() -> void:
	var app := _app_energia()
	if app == null:
		return
	app.settings.debug = false
	_liberar(app)
	ok(not _painel_aberto(app), "fechado antes")
	_energia(app, 0)
	if _abrir_painel(app):
		eq(_textos_painel(app), [TXT_TITLE, "Energia 0/5 · +1 em 29 min", TXT_FREE, "Voltar"],
			"textos do painel, em ordem")
		_tocar(_painel(app), "Voltar")
		ok(not _painel_aberto(app), "Voltar fecha")
		eq(app.current, "home", "na Início")
		eq(app.profile.get("energy"), 0, "nada mudou")
	_close(app)


func test_lancamento_sem_provedor_de_anuncio_so_tem_a_recarga() -> void:
	var loader: Script = load(LOADER_PATH)
	loader.set("launch_override", 1)
	_corpo_lancamento()
	loader.set("launch_override", -1)


func _corpo_lancamento() -> void:
	var app := _app_energia()
	if app == null:
		return
	app.ad_provider = AdProvider.new()  # a base não oferece anúncio nenhum
	app.settings.debug = true
	_liberar(app)
	_energia(app, 0)
	if _abrir_painel(app):
		eq(_textos_painel(app), [TXT_TITLE, "Energia 0/5 · +1 em 29 min", TXT_FREE, "Voltar"],
			"só contagem, linha da campanha e Voltar")
	_close(app)


func test_anuncio_do_painel_da_1_energia_fecha_e_nao_entra_sozinho() -> void:
	var app := _app_energia()
	if app == null:
		return
	app.settings.debug = true
	_liberar(app)
	_energia(app, 0)
	if _abrir_painel(app):
		eq(_textos_painel(app), [TXT_TITLE, "Energia 0/5 · +1 em 29 min", TXT_FREE, TXT_AD, "Voltar"],
			"com anúncio no debug")
		_tocar(_painel(app), TXT_AD)
		ok(not _painel_aberto(app), "painel fechou")
		eq(app.current, "home", "não entra sozinho")
		eq(app.home.msg_label.text, MSG_GOT, "mensagem de ganho")
		eq(app.profile.get("energy"), 1, "+1")
		eq(app.profile.get("energy_ad_date"), DAY, "data de app.today()")
		eq(app.profile.get("energy_ad_count"), 1, "contador")
		eq(app.profile.ad_count, 0, "limite das dicas intacto")
		eq(_salvo("atual"), 1, "perfil salvo")
		eq(_linhas_energia(app), ["Energia 1/5 · +1 em 29 min"], "linha atualizada")
		_tocar(app.home, "Modo Infinito")
		eq(app.current, "game", "agora entra")
		eq(app.profile.get("energy"), 0, "gastou a energia ganha")
	_close(app)


func test_anuncio_no_limite_do_dia_fica_desativado_e_volta_no_dia_seguinte() -> void:
	var app := _app_energia()
	if app == null:
		return
	app.settings.debug = true
	_liberar(app)
	app.profile.set("energy_ad_date", DAY)
	app.profile.set("energy_ad_count", 2)
	_energia(app, 0)
	if _abrir_painel(app):
		var b := _botao(_painel(app), TXT_AD_LIMIT)
		ok(b != null, "botão com o texto do limite")
		if b != null:
			ok(b.disabled, "desativado")
		_tocar(_painel(app), "Voltar")
		app.today_override = NEXT_DAY
		if _abrir_painel(app):
			var c := _botao(_painel(app), TXT_AD)
			ok(c != null, "data seguinte: botão de volta")
			if c != null:
				ok(not c.disabled, "ativo")
	_close(app)


func test_anuncio_nao_terminado_nao_da_energia() -> void:
	var app := _app_energia()
	if app == null:
		return
	var spy := SpyAd.new()
	app.ad_provider = spy
	_liberar(app)
	_energia(app, 0)
	if _abrir_painel(app):
		_tocar(_painel(app), TXT_AD)
		eq(spy.shown, 1, "usou o ad_provider injetado")
		ok(_rotulo(app.home, MSG_AD_UNFINISHED) != null, "avisa que não terminou")
		eq(app.profile.get("energy"), 0, "sem energia")
		eq(app.profile.get("energy_ad_count"), 0, "não conta no limite")
	_close(app)
