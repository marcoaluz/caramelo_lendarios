extends "res://tests/base_test.gd"
## Dicas no perfil e ponto de anúncio (P25, docs/PROGRESSAO.md §13, DECISOES "MUDANÇA DE REGRA").
## Escrito antes do código (TDD): enquanto a API não existe, cada teste falha por isso
## (propriedade/método acessado via get/set/call/has_method, nunca direto).
##
## Interface esperada
##   Economy (scripts/progress/economy.gd)
##     FORMAT_VERSION = 3 · ADS_PER_DAY = 3
##     static can_watch_ad(profile, date_str: String) -> bool          (§13.4; sem Time)
##   Profile (scripts/progress/profile.gd)
##     hints: int (0-99; perfil novo e migrado = 3) · hints_used: int
##     ad_date: String ("" = nunca) · ad_count: int
##     spend_hint() -> bool            §13.5 (hints -= 1, hints_used += 1; false sem saldo)
##     buy_hint() -> String            §13.3 ("" ok · "Limite de 99 dicas." · "Faltam N moedas.")
##     reward_ad(date_str) -> String   §13.4 ("" ok · "Anúncios de hoje acabaram.")
##     record_result(...): última fase de capítulo vencida pela 1ª vez (modo Progressão) = +1 dica
##     arquivo v3: [dicas] saldo, usadas, anuncio_data, anuncio_qtd; v2 migra com saldo 3;
##     versão 4 = somente leitura ("Perfil de versão mais nova (v4); ...")
##   scripts/ads/ad_provider.gd      class_name AdProvider: is_available() -> bool,
##                                    show_rewarded(on_done: Callable)
##   scripts/ads/fake_ad_provider.gd class_name FakeAdProvider extends AdProvider: sem rede;
##                                    propriedade `debug: bool` (padrão false); is_available() == debug;
##                                    no debug show_rewarded chama on_done(true) na hora
##   main.gd: `app.ad_provider` (FakeAdProvider); a interface liga `ad_provider.debug` a
##            `app.settings.debug` ao abrir o painel; `hints_left`/HINTS_PER_SESSION saem.
##   game_screen: `hint_btn.text` = "Dica (N)" (Progressão, N = app.profile.hints), "Dica (grátis)"
##     (Teste), escondido no Desafio. Saldo 0 na Progressão: use_hint não marca casa e abre o painel
##     com um Label "Sem dicas", Label "Moedas: N", Buttons "Comprar 1 dica (60 moedas)",
##     "Ver anúncio: +1 dica" (só se is_available(); se can_watch_ad é falso fica disabled com texto
##     "Anúncios de hoje acabaram") e "Voltar". Compra/anúncio ok: salva, fecha o painel, mensagem
##     "Você ganhou 1 dica. Toque em Dica para usar." e NÃO gasta. Compra que falha: mostra o texto
##     de buy_hint no painel (painel segue aberto). Os testes acham o painel e os botões varrendo
##     a árvore de `app.game` por texto, então os nomes dos nós internos são livres.

const PROFILE_PATH := "res://scripts/progress/profile.gd"
const ECON_PATH := "res://scripts/progress/economy.gd"
const AD_PATH := "res://scripts/ads/ad_provider.gd"
const FAKE_AD_PATH := "res://scripts/ads/fake_ad_provider.gd"
const ARQ := "user://test_dicas_perfil_%s.cfg"
const NAV_PROFILE := "user://teste_dicas_perfil.cfg"
const NAV_SETTINGS := "user://teste_dicas_ajustes.cfg"
const NAV_LEGACY := "user://teste_dicas_sem_legado.cfg"
const DAY := "2027-01-04"
const NEXT_DAY := "2027-01-05"
const PREV_DAY := "2027-01-03"
const IDS := ["p01", "p02", "p03"]
const UiDriver = preload("res://tools/ui_driver.gd")

const MSG_GOT := "Você ganhou 1 dica. Toque em Dica para usar."
const MSG_AD_LIMIT := "Anúncios de hoje acabaram."


# ---------------------------------------------------------------- helpers de unidade

func prof():
	if not ResourceLoader.exists(PROFILE_PATH):
		ok(false, "script %s não existe" % PROFILE_PATH)
		return null
	return load(PROFILE_PATH)


func econ():
	if not ResourceLoader.exists(ECON_PATH):
		ok(false, "script %s não existe" % ECON_PATH)
		return null
	return load(ECON_PATH)


func apagar(path: String) -> void:
	if FileAccess.file_exists(path):
		DirAccess.remove_absolute(path)


## Perfil novo; null (e falha registrada) se o script não carrega.
func novo():
	var P = prof()
	if P == null:
		return null
	return P.fresh("p01")


## Lê um campo; se não existe, registra a falha e devolve null.
func campo(o, nome: String):
	if o == null:
		return null
	if not (nome in o):
		ok(false, "falta o campo '%s'" % nome)
		return null
	return o.get(nome)


## Chama um método; se não existe, registra a falha e devolve null.
func chama(o, nome: String, args: Array = []):
	if o == null:
		return null
	if not o.has_method(nome):
		ok(false, "falta o método '%s'" % nome)
		return null
	return o.callv(nome, args)


## Chama uma função estática do script.
func chama_estatica(script, nome: String, args: Array):
	if script == null:
		return null
	if not script.has_method(nome):
		ok(false, "falta a função estática '%s'" % nome)
		return null
	return script.callv(nome, args)


func resultado(id: String, extra: Dictionary = {}) -> Dictionary:
	var r := {
		"id": id, "mode": "progressao", "win": true, "stars": 3, "best_stars": 0,
		"used": ["caramelo"], "gold": 0, "best_gold": 0,
	}
	r.merge(extra, true)
	return r


# ---------------------------------------------------------------- saldo e gasto

func test_perfil_novo_comeca_com_3_dicas_e_formato_v3() -> void:
	var E = econ()
	var p = novo()
	eq(campo(p, "hints"), 3, "saldo inicial 3")
	eq(campo(p, "hints_used"), 0, "nenhuma dica usada")
	eq(campo(p, "ad_date"), "", "nenhum anúncio visto")
	eq(campo(p, "ad_count"), 0, "contador de anúncio zerado")
	if E != null:
		eq(E.get("FORMAT_VERSION"), 5, "Economy.FORMAT_VERSION = 5")
		eq(E.get("ADS_PER_DAY"), 3, "Economy.ADS_PER_DAY = 3")


func test_gastar_dica_tira_1_e_conta_uso() -> void:
	var p = novo()
	eq(chama(p, "spend_hint"), true, "gastou")
	eq(campo(p, "hints"), 2, "saldo 3 -> 2")
	eq(campo(p, "hints_used"), 1, "usadas 0 -> 1")


func test_gastar_sem_saldo_nao_muda_nada() -> void:
	var p = novo()
	if p == null:
		return
	p.set("hints", 0)
	eq(chama(p, "spend_hint"), false, "sem saldo: false")
	eq(campo(p, "hints"), 0, "saldo continua 0 (nunca negativo)")
	eq(campo(p, "hints_used"), 0, "usadas continua 0")


# ---------------------------------------------------------------- comprar com moedas

func test_comprar_dica_com_moedas_suficientes() -> void:
	var p = novo()
	if p == null:
		return
	p.coins = 100
	eq(chama(p, "buy_hint"), "", "compra ok = texto vazio")
	eq(p.coins, 40, "custa 60 moedas")
	eq(campo(p, "hints"), 4, "3 -> 4")
	eq(campo(p, "hints_used"), 0, "comprar não conta como usar")


func test_comprar_dica_sem_moedas_diz_quantas_faltam() -> void:
	var p = novo()
	if p == null:
		return
	p.coins = 45
	eq(chama(p, "buy_hint"), "Faltam 15 moedas.", "60 - 45 = 15")
	eq(p.coins, 45, "moedas intactas")
	eq(campo(p, "hints"), 3, "saldo intacto")


func test_comprar_no_teto_de_99_recusa_antes_de_olhar_moedas() -> void:
	var p = novo()
	if p == null:
		return
	p.set("hints", 99)
	p.coins = 0  # sem moedas também: o limite vem primeiro (§13.3 ordem 1, 2)
	eq(chama(p, "buy_hint"), "Limite de 99 dicas.", "teto")
	p.coins = 500
	eq(chama(p, "buy_hint"), "Limite de 99 dicas.", "teto com moedas")
	eq(p.coins, 500, "moedas intactas")
	eq(campo(p, "hints"), 99, "saldo intacto")


# ---------------------------------------------------------------- anúncio com recompensa

func test_anuncio_soma_1_dica_e_grava_data_e_contador() -> void:
	var p = novo()
	eq(chama(p, "reward_ad", [DAY]), "", "anúncio ok = texto vazio")
	eq(campo(p, "hints"), 4, "3 -> 4")
	eq(campo(p, "ad_date"), DAY, "data gravada")
	eq(campo(p, "ad_count"), 1, "contador 1")


func test_limite_diario_de_3_anuncios_e_libera_na_data_seguinte() -> void:
	var E = econ()
	var p = novo()
	if p == null or E == null:
		return
	eq(chama_estatica(E, "can_watch_ad", [p, DAY]), true, "perfil novo pode ver")
	for i in 3:
		eq(chama(p, "reward_ad", [DAY]), "", "anúncio %d do dia" % (i + 1))
	eq(campo(p, "hints"), 6, "3 + 3")
	eq(chama_estatica(E, "can_watch_ad", [p, DAY]), false, "4º do mesmo dia: não pode")
	eq(chama(p, "reward_ad", [DAY]), MSG_AD_LIMIT, "4º recusado com a mensagem")
	eq(campo(p, "hints"), 6, "saldo intacto")
	eq(campo(p, "ad_count"), 3, "contador intacto")
	eq(chama_estatica(E, "can_watch_ad", [p, NEXT_DAY]), true, "data seguinte libera")
	eq(chama(p, "reward_ad", [NEXT_DAY]), "", "anúncio na data seguinte")
	eq(campo(p, "ad_date"), NEXT_DAY, "data atualizada")
	eq(campo(p, "ad_count"), 1, "contador recomeça em 1")
	eq(campo(p, "hints"), 7, "saldo 7")


func test_relogio_voltou_nao_zera_o_limite_do_anuncio() -> void:
	var E = econ()
	var p = novo()
	if p == null or E == null:
		return
	p.set("ad_date", DAY)
	p.set("ad_count", 3)
	eq(chama_estatica(E, "can_watch_ad", [p, PREV_DAY]), false, "data anterior à gravada: não")
	eq(chama(p, "reward_ad", [PREV_DAY]), MSG_AD_LIMIT, "recusado")
	eq(campo(p, "ad_date"), DAY, "data gravada intacta")


func test_anuncio_com_data_invalida_ou_no_teto_nao_vale() -> void:
	var E = econ()
	var p = novo()
	if p == null or E == null:
		return
	eq(chama_estatica(E, "can_watch_ad", [p, "2027-02-30"]), false, "data inexistente")
	eq(chama_estatica(E, "can_watch_ad", [p, "lixo"]), false, "texto que não é data")
	p.set("hints", 99)
	eq(chama_estatica(E, "can_watch_ad", [p, DAY]), false, "saldo 99: não pode")
	eq(chama(p, "reward_ad", [DAY]), MSG_AD_LIMIT, "recusado no teto")
	eq(campo(p, "hints"), 99, "satura em 99")


# ---------------------------------------------------------------- dica de fim de capítulo

func test_ultima_fase_de_capitulo_vencida_da_1_dica_so_uma_vez() -> void:
	var p = novo()
	if p == null:
		return
	p.record_result(resultado("p10"), "c1-01", 0)
	eq(campo(p, "hints"), 4, "1ª vitória da última fase do capítulo: +1")
	p.record_result(resultado("p10", {"best_stars": 3}), "c1-01", 0)
	eq(campo(p, "hints"), 4, "rejogar não dá de novo")
	p.record_result(resultado("p05"), "p06", -1)
	eq(campo(p, "hints"), 4, "fase comum não dá")
	p.record_result(resultado("c1-20", {"win": false, "stars": 0}), "c2-01", 1)
	eq(campo(p, "hints"), 4, "derrota não dá")
	p.record_result(resultado("c1-20"), "c2-01", 1)
	eq(campo(p, "hints"), 5, "outro capítulo dá o seu +1")


func test_teste_e_dica_de_capitulo_nao_se_misturam_e_teto_satura() -> void:
	var p = novo()
	if p == null:
		return
	p.record_result(resultado("p10", {"mode": "teste"}), "c1-01", 0)
	eq(campo(p, "hints"), 3, "modo Teste nunca dá dica")
	p.set("hints", 99)
	p.record_result(resultado("p10"), "c1-01", 0)
	eq(campo(p, "hints"), 99, "teto satura em 99, sem erro")


# ---------------------------------------------------------------- arquivo e migração

func test_salvar_e_carregar_guarda_dicas_na_secao_dicas() -> void:
	var P = prof()
	var p = novo()
	if p == null:
		return
	var path := ARQ % "ida_volta"
	apagar(path)
	p.set("hints", 7)
	p.set("hints_used", 2)
	p.set("ad_date", DAY)
	p.set("ad_count", 2)
	p.save_to(path)
	var cf := ConfigFile.new()
	eq(cf.load(path), OK, "ConfigFile lê")
	eq(cf.get_value("perfil", "versao", -1), 5, "versao=5")
	eq(cf.get_value("dicas", "saldo", -1), 7, "[dicas] saldo")
	eq(cf.get_value("dicas", "usadas", -1), 2, "[dicas] usadas")
	eq(cf.get_value("dicas", "anuncio_data", ""), DAY, "[dicas] anuncio_data")
	eq(cf.get_value("dicas", "anuncio_qtd", -1), 2, "[dicas] anuncio_qtd")
	var res: Dictionary = P.load_from(path, IDS)
	eq(res.get("ok"), true, "carregou")
	var q = res.get("profile")
	eq(campo(q, "hints"), 7, "saldo volta")
	eq(campo(q, "hints_used"), 2, "usadas voltam")
	eq(campo(q, "ad_date"), DAY, "data volta")
	eq(campo(q, "ad_count"), 2, "contador volta")
	if q != null:
		eq(q.to_dict(), p.to_dict(), "ida e volta sem perda")
	apagar(path)


func test_migracao_v2_para_v3_so_o_saldo_muda() -> void:
	var P = prof()
	var p = novo()
	if p == null:
		return
	var path := ARQ % "v2"
	apagar(path)
	p.coins = 123
	p.liberadas = ["p01", "p02"]
	p.stars = {"p01": 3}
	p.save_to(path)
	# rebaixa o arquivo para v2: sem [dicas] e com versao=2
	var cf := ConfigFile.new()
	cf.load(path)
	if cf.has_section("dicas"):
		cf.erase_section("dicas")
	cf.set_value("perfil", "versao", 2)
	cf.save(path)
	var antes := FileAccess.get_file_as_string(path)
	var res: Dictionary = P.load_from(path, IDS)
	eq(res.get("ok"), true, "v2 carrega sem erro")
	eq(res.get("error"), "", "sem mensagem")
	var q = res.get("profile")
	eq(campo(q, "hints"), 3, "v2 recebe o saldo inicial 3")
	eq(campo(q, "hints_used"), 0, "usadas 0")
	eq(campo(q, "ad_date"), "", "anúncio zerado")
	if q != null:
		eq(q.coins, 123, "moedas intactas")
		eq(q.liberadas, ["p01", "p02"], "fases liberadas intactas")
		eq(q.stars, {"p01": 3}, "estrelas intactas")
		eq(q.read_only, false, "gravável")
	eq(FileAccess.get_file_as_string(path), antes, "load_from não regrava o arquivo")
	apagar(path)


func test_v3_satura_saldo_fora_da_faixa() -> void:
	var P = prof()
	var p = novo()
	if p == null:
		return
	var path := ARQ % "v3_ruim"
	apagar(path)
	p.save_to(path)
	var cf := ConfigFile.new()
	cf.load(path)
	cf.set_value("dicas", "saldo", 500)
	cf.save(path)
	var q = P.load_from(path, IDS).get("profile")
	eq(campo(q, "hints"), 99, "saldo 500 -> 99")
	cf.set_value("dicas", "saldo", -5)
	cf.save(path)
	q = P.load_from(path, IDS).get("profile")
	eq(campo(q, "hints"), 0, "saldo -5 -> 0")
	apagar(path)


func test_perfil_v4_fica_somente_leitura() -> void:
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
	if q != null:
		eq(q.read_only, true, "somente leitura")
		eq(q.save_to(path), ERR_UNAUTHORIZED, "não salva")
	eq(FileAccess.get_file_as_string(path), antes, "arquivo intacto")
	apagar(path)


# ---------------------------------------------------------------- provedor de anúncio falso

func test_provedor_falso_so_esta_disponivel_no_debug_e_responde_na_hora() -> void:
	if not ResourceLoader.exists(AD_PATH):
		ok(false, "script %s não existe" % AD_PATH)
	if not ResourceLoader.exists(FAKE_AD_PATH):
		ok(false, "script %s não existe" % FAKE_AD_PATH)
		return
	var f = load(FAKE_AD_PATH).new()
	eq(chama(f, "is_available"), false, "fora do debug: indisponível")
	var got := []
	chama(f, "show_rewarded", [func(v): got.append(v)])
	eq(got, [], "fora do debug não chama on_done")
	f.set("debug", true)
	eq(chama(f, "is_available"), true, "no debug: disponível")
	chama(f, "show_rewarded", [func(v): got.append(v)])
	eq(got, [true], "no debug chama on_done(true) na hora")


func test_varredura_sem_rede_no_projeto() -> void:
	ok(ResourceLoader.exists(FAKE_AD_PATH), "o ponto de anúncio existe (scripts/ads)")
	var proibidos := ["HTTPRequest", "HTTPClient", "StreamPeerTCP", "JavaClassWrapper",
		"WebSocketPeer", "PacketPeerUDP", "TCPServer"]
	var arquivos: Array = []
	_listar("res://scripts", arquivos)
	_listar("res://scenes", arquivos)
	ok(arquivos.size() > 10, "varreu os arquivos do jogo")
	for a in arquivos:
		var txt := FileAccess.get_file_as_string(a)
		for t in proibidos:
			if t == "JavaClassWrapper" and a == "res://scripts/ui/share.gd":
				continue  # DESAFIO §3.4: folha de compartilhar; conferida em test_versao_loja.gd
			ok(not txt.contains(t), "%s usa %s" % [a, t])
	var proj := FileAccess.get_file_as_string("res://project.godot")
	ok(not proj.to_lower().contains("admob") and not proj.to_lower().contains("ads_singleton"), "project.godot sem SDK de anúncio")
	if FileAccess.file_exists("res://export_presets.cfg"):
		ok(not FileAccess.get_file_as_string("res://export_presets.cfg").contains("permissions/internet=true"), "sem permissão de internet")


func _listar(dir: String, out: Array) -> void:
	for f in DirAccess.get_files_at(dir):
		if f.ends_with(".gd") or f.ends_with(".tscn"):
			out.append(dir + "/" + f)
	for d in DirAccess.get_directories_at(dir):
		_listar(dir + "/" + d, out)


# ---------------------------------------------------------------- interface

func _clean() -> void:
	for f in [NAV_PROFILE, NAV_SETTINGS]:
		apagar(f)


func _app() -> Control:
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


func _close(app: Control) -> void:
	app.get_parent().remove_child(app)
	app.free()
	Engine.time_scale = 1.0
	_clean()


func _walk(n: Node, out: Array) -> void:
	out.append(n)
	for c in n.get_children():
		_walk(c, out)


## Botão visível da tela de jogo cujo texto começa com `prefix` (null se não há).
func _button(app: Control, prefix: String) -> Button:
	var all: Array = []
	_walk(app.game, all)
	for n in all:
		if n is Button and (n as Button).is_visible_in_tree() and (n as Button).text.begins_with(prefix):
			return n
	return null


func _label_visible(app: Control, text: String) -> bool:
	var all: Array = []
	_walk(app.game, all)
	for n in all:
		if n is Label and (n as Label).is_visible_in_tree() and (n as Label).text == text:
			return true
	return false


func _panel_open(app: Control) -> bool:
	return _label_visible(app, "Sem dicas")


func _saved_hints() -> int:
	var cf := ConfigFile.new()
	if cf.load(NAV_PROFILE) != OK:
		return -1
	return int(cf.get_value("dicas", "saldo", -1))


func test_interface_botao_mostra_saldo_do_perfil_e_gastar_grava() -> void:
	var app := _app()
	eq(campo(app.profile, "hints"), 3, "perfil do app começa com 3")
	app.play_level(0)
	var game: Control = app.game
	eq(game.hint_btn.text, "Dica (3)", "botão mostra o saldo")
	game.use_hint()
	ok(not game.board.hint.is_empty(), "dica marcou uma casa")
	eq(campo(app.profile, "hints"), 2, "gastou 1 do perfil")
	eq(game.hint_btn.text, "Dica (2)", "botão atualizou")
	eq(_saved_hints(), 2, "perfil salvo em seguida")
	_close(app)


func test_interface_repetir_a_mesma_marca_nao_gasta() -> void:
	var app := _app()
	app.play_level(0)
	app.game.use_hint()
	app.game.use_hint()
	eq(campo(app.profile, "hints"), 2, "segunda dica com a mesma marca não gasta")
	_close(app)


func test_interface_sem_saldo_nao_marca_casa_e_abre_o_painel() -> void:
	var app := _app()
	app.play_level(0)
	var game: Control = app.game
	app.profile.set("hints", 0)
	ok(not _panel_open(app), "painel fechado antes")
	game.use_hint()
	ok(game.board.hint.is_empty(), "a casa não aparece sem saldo")
	ok(_panel_open(app), "painel 'Sem dicas' aberto")
	ok(_label_visible(app, "Moedas: 0"), "mostra as moedas")
	ok(_button(app, "Comprar 1 dica (60 moedas)") != null, "botão de compra")
	ok(_button(app, "Voltar") != null, "botão Voltar")
	eq(campo(app.profile, "hints"), 0, "saldo continua 0")
	_button(app, "Voltar").pressed.emit()
	ok(not _panel_open(app), "Voltar fecha o painel")
	eq(campo(app.profile, "hints"), 0, "nada mudou")
	_close(app)


func test_interface_teste_nao_gasta_e_mostra_gratis() -> void:
	var app := _app()
	app.set_mode("teste")
	app.play_level(0)
	var game: Control = app.game
	app.profile.set("hints", 0)
	eq(game.hint_btn.text, "Dica (grátis)", "texto no Teste")
	game.use_hint()
	ok(not game.board.hint.is_empty(), "Teste marca a casa mesmo com saldo 0")
	ok(not _panel_open(app), "Teste não abre o painel")
	eq(campo(app.profile, "hints"), 0, "saldo intacto")
	_close(app)


func test_interface_desafio_do_dia_sem_botao_e_sem_gasto() -> void:
	var app := _app()
	app.open_daily()
	ok(not app.game.hint_btn.visible, "sem botão de dica no Desafio")
	app.game.use_hint()
	ok(app.game.board.hint.is_empty(), "sem marca")
	eq(campo(app.profile, "hints"), 3, "saldo intacto")
	ok(not _panel_open(app), "sem painel")
	_close(app)


func test_interface_dica_so_para_tirar_guardiao_nao_gasta() -> void:
	var app := _app()
	app.play_level(0)
	var game: Control = app.game
	var sol: Array = Rules.solve(game.level, 1, 99, 1)["example"]
	var q: Dictionary = sol[0]
	# o Caramelo posicionado fica fora de um exemplo que usa outro tipo: "tire o Caramelo"
	game.hint_cache["p01"] = [{"type": "saci", "cell": Vector2i(0, 0), "dir": 0}]
	UiDriver.place(game, [q])
	game.use_hint()
	ok(game.msg_label.text.begins_with("Dica: tire"), "pede para tirar (%s)" % game.msg_label.text)
	ok(game.board.hint.is_empty(), "não marca casa")
	eq(campo(app.profile, "hints"), 3, "não gasta")
	ok(not _panel_open(app), "não abre o painel")
	_close(app)


func test_interface_comprar_dica_no_painel_fecha_e_nao_gasta() -> void:
	var app := _app()
	app.play_level(0)
	var game: Control = app.game
	app.profile.set("hints", 0)
	app.profile.coins = 100
	game.use_hint()
	var b := _button(app, "Comprar 1 dica (60 moedas)")
	ok(b != null, "botão de compra")
	if b == null:
		_close(app)
		return
	b.pressed.emit()
	eq(campo(app.profile, "hints"), 1, "comprou 1")
	eq(app.profile.coins, 40, "pagou 60")
	ok(not _panel_open(app), "painel fechou")
	ok(game.board.hint.is_empty(), "não gastou a dica sozinho")
	eq(game.msg_label.text, MSG_GOT, "mensagem de ganho")
	eq(game.hint_btn.text, "Dica (1)", "botão atualizado")
	eq(_saved_hints(), 1, "perfil salvo")
	_close(app)


func test_interface_comprar_sem_moedas_mostra_faltam_no_painel() -> void:
	var app := _app()
	app.play_level(0)
	var game: Control = app.game
	app.profile.set("hints", 0)
	app.profile.coins = 10
	game.use_hint()
	var b := _button(app, "Comprar 1 dica (60 moedas)")
	ok(b != null, "botão de compra sempre ativo")
	if b == null:
		_close(app)
		return
	ok(not b.disabled, "ativo mesmo sem moedas")
	b.pressed.emit()
	ok(_panel_open(app), "painel continua aberto")
	ok(_label_visible(app, "Faltam 50 moedas."), "mostra 'Faltam 50 moedas.'")
	eq(campo(app.profile, "hints"), 0, "saldo intacto")
	eq(app.profile.coins, 10, "moedas intactas")
	_close(app)


func test_interface_anuncio_so_aparece_no_debug_e_soma_1() -> void:
	var app := _app()
	app.play_level(0)
	var game: Control = app.game
	app.profile.set("hints", 0)
	app.settings.debug = false
	game.use_hint()
	ok(_panel_open(app), "painel aberto")
	ok(_button(app, "Ver anúncio") == null, "fora do debug o botão de anúncio não aparece")
	_button(app, "Voltar").pressed.emit()
	app.settings.debug = true
	game.use_hint()
	var b := _button(app, "Ver anúncio: +1 dica")
	ok(b != null, "no debug o botão aparece")
	if b == null:
		_close(app)
		return
	ok(not b.disabled, "ativo")
	b.pressed.emit()
	eq(campo(app.profile, "hints"), 1, "anúncio falso soma 1")
	eq(campo(app.profile, "ad_date"), DAY, "data gravada")
	eq(campo(app.profile, "ad_count"), 1, "contador 1")
	ok(not _panel_open(app), "painel fechou")
	eq(game.msg_label.text, MSG_GOT, "mensagem de ganho")
	eq(_saved_hints(), 1, "perfil salvo")
	_close(app)


func test_interface_anuncio_desativado_no_limite_diario_e_volta_no_dia_seguinte() -> void:
	var app := _app()
	app.play_level(0)
	var game: Control = app.game
	app.settings.debug = true
	app.profile.set("hints", 0)
	app.profile.set("ad_date", DAY)
	app.profile.set("ad_count", 3)
	game.use_hint()
	var b := _button(app, "Anúncios de hoje acabaram")
	ok(b != null, "botão com o texto do limite")
	if b != null:
		ok(b.disabled, "desativado no limite")
	_button(app, "Voltar").pressed.emit()
	app.today_override = NEXT_DAY
	game.use_hint()
	var c := _button(app, "Ver anúncio: +1 dica")
	ok(c != null, "data seguinte: botão de volta")
	if c != null:
		ok(not c.disabled, "ativo na data seguinte")
	_close(app)


func test_interface_perfil_somente_leitura_gasta_so_em_memoria() -> void:
	var app := _app()
	app.play_level(0)
	app.profile.read_only = true
	apagar(NAV_PROFILE)
	app.game.use_hint()
	eq(campo(app.profile, "hints"), 2, "gasta em memória")
	eq(_saved_hints(), -1, "nada gravado em disco (perfil somente leitura)")
	_close(app)
