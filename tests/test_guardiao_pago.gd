extends "res://tests/base_test.gd"
## Guardião pago (Curupira) e compra falsa (docs/PROGRESSAO.md §15, DECISOES 2026-12-07).
## Escrito antes do código (TDD): a API nova é acessada por get/set/has_method/load, nunca
## direto, para o arquivo carregar mesmo sem a implementação.
##
## Interface esperada
##   Economy: PAID_GUARDIANS = ["curupira"] · PRICE_LABELS = {"curupira": "R$ 4,90"}
##            static is_paid(gid) -> bool
##   Profile: buy_guardian(gid) -> String
##   scripts/purchases/purchase_provider.gd      class_name PurchaseProvider (RefCounted):
##            is_available() -> bool (false) · purchase(gid: String, on_done: Callable)
##   scripts/purchases/fake_purchase_provider.gd class_name FakePurchaseProvider: var debug
##   main.gd: var purchase_provider: PurchaseProvider (FakePurchaseProvider)
##   Os testes de interface abrem a carta (`app.guardians_screen.open_card(gid)`, P48) e leem
##   `card_info` (textos) e `card_actions` (botões).

const PROFILE_PATH := "res://scripts/progress/profile.gd"
const ECON_PATH := "res://scripts/progress/economy.gd"
const BASE_PATH := "res://scripts/purchases/purchase_provider.gd"
const FAKE_PATH := "res://scripts/purchases/fake_purchase_provider.gd"
const UiDriver = preload("res://tools/ui_driver.gd")
const Guardians = preload("res://scripts/data/guardians.gd")
const ARQ := "user://test_guardiao_pago_%s.cfg"
const NAV_PROFILE := "user://teste_pago_perfil.cfg"
const NAV_SETTINGS := "user://teste_pago_ajustes.cfg"
const NAV_LEGACY := "user://teste_pago_sem_legado.cfg"
const DAY := "2027-01-04"

const MSG_NOT_FOR_SALE := "Este guardião não está à venda."
const MSG_OWNED := "O Curupira já é seu."
const MSG_BOUGHT := "O Curupira agora é seu! Já pode evoluir."
const MSG_NOT_DONE := "Compra não concluída: nada mudou."
const TXT_LENT := "Emprestado nas fases"
const TXT_OFFER := "Emprestado nas fases · R$ 4,90 (compra de teste)"


# ---------------------------------------------------------------- helpers

func apagar(path: String) -> void:
	if FileAccess.file_exists(path):
		DirAccess.remove_absolute(path)


func novo():
	return load(PROFILE_PATH).fresh("p01")


## Chama buy_guardian; sem o método, registra a falha e devolve null.
func comprar(p, gid: String):
	if not p.has_method("buy_guardian"):
		ok(false, "falta Profile.buy_guardian")
		return null
	return p.call("buy_guardian", gid)


func resultado(id: String, used: Array) -> Dictionary:
	return {
		"id": id, "mode": "progressao", "win": true, "stars": 3, "best_stars": 0,
		"used": used, "gold": 0, "best_gold": 0,
	}


func _ids_do_jogo() -> Array:
	var ids := []
	for lv in LevelLoader.load_game():
		ids.append(lv["id"])
	return ids


# ---------------------------------------------------------------- constantes

func test_curupira_e_cuca_sao_os_guardioes_pagos_e_tem_preco_de_exibicao() -> void:
	var E = load(ECON_PATH)
	eq(E.get("PAID_GUARDIANS"), ["curupira", "cuca"], "PAID_GUARDIANS")
	eq(E.get("PRICE_LABELS"), {"curupira": "R$ 4,90", "cuca": "R$ 14,90"}, "preço só de exibição")
	if not E.has_method("is_paid"):
		ok(false, "falta Economy.is_paid")
		return
	eq(E.call("is_paid", "curupira"), true, "Curupira é pago")
	eq(E.call("is_paid", "saci"), false, "Saci não é pago")
	eq(E.call("is_paid", "cuca"), true, "Cuca é paga")
	eq(E.call("is_paid", "et_varginha"), false, "convidado não é pago")


# ---------------------------------------------------------------- desbloqueio

func test_vencer_c1_20_desbloqueia_so_os_gratuitos_saci_batatao_e_boitata() -> void:
	var p = novo()
	var ret: Dictionary = p.record_result(resultado("c1-20", ["caramelo"]), "c2-01", 1)
	eq(ret.get("unlocked"), ["saci", "batatao", "boitata"], "só os três gratuitos do capítulo")
	eq(p.guardians["curupira"]["unlocked"], false, "Curupira continua emprestado")


func test_dez_fragmentos_nao_desbloqueiam_o_guardiao_pago() -> void:
	var p = novo()
	p.guardians["curupira"]["fragments"] = 9
	var ret: Dictionary = p.record_result(resultado("p01", ["curupira"]), "p02", -1)
	eq(p.guardians["curupira"]["fragments"], 12, "emprestado rende fragmentos")
	eq(p.guardians["curupira"]["unlocked"], false, "fragmentos nunca desbloqueiam o pago")
	eq(ret.get("unlocked"), [], "nada anunciado")


# ---------------------------------------------------------------- emprestado
# Regressão: o empréstimo em Poder 1 já valia para todo bloqueado (P17).

func test_curupira_emprestado_fica_em_poder_1_mesmo_com_nivel_forcado() -> void:
	var p = novo()
	p.guardians["curupira"]["level"] = 20
	eq(p.power_dict(["curupira"]), {"curupira": 1}, "não comprado = Poder 1")


func test_evoluir_curupira_sem_comprar_e_recusado_sem_gastar() -> void:
	var p = novo()
	p.coins = 1000
	eq(p.evolve("curupira"), "O Curupira ainda está bloqueado.", "mensagem do §6")
	eq(p.coins, 1000, "não gastou")
	eq(p.guardians["curupira"]["level"], 1, "não subiu")


# ---------------------------------------------------------------- buy_guardian

func test_comprar_guardiao_que_nao_e_pago_e_recusado() -> void:
	var p = novo()
	var antes: Dictionary = p.to_dict()
	eq(comprar(p, "saci"), MSG_NOT_FOR_SALE, "bloqueado gratuito não se vende")
	eq(comprar(p, "caramelo"), MSG_NOT_FOR_SALE, "'não está à venda' vem antes de 'já é seu'")
	eq(p.to_dict(), antes, "perfil intacto")


func test_comprar_id_desconhecido_e_recusado() -> void:
	var p = novo()
	var antes: Dictionary = p.to_dict()
	eq(comprar(p, "caipora"), MSG_NOT_FOR_SALE, "convidado não se vende")
	eq(comprar(p, "chupacabra"), MSG_NOT_FOR_SALE, "id desconhecido")
	eq(p.to_dict(), antes, "perfil intacto")


func test_comprar_curupira_so_desbloqueia_e_nao_muda_o_resto() -> void:
	var p = novo()
	p.coins = 77
	p.guardians["curupira"]["fragments"] = 14
	var esperado: Dictionary = p.to_dict()
	esperado["guardians"]["curupira"]["unlocked"] = true
	eq(comprar(p, "curupira"), "", "compra ok = texto vazio")
	eq(p.guardians["curupira"]["unlocked"], true, "agora é dono")
	eq(p.guardians["curupira"]["level"], 1, "nível intacto")
	eq(p.guardians["curupira"]["fragments"], 14, "fragmentos intactos")
	eq(p.coins, 77, "moedas intactas")
	eq(p.to_dict(), esperado, "só `unlocked` mudou")


func test_comprar_curupira_de_novo_diz_que_ja_e_seu() -> void:
	var p = novo()
	comprar(p, "curupira")
	var antes: Dictionary = p.to_dict()
	eq(comprar(p, "curupira"), MSG_OWNED, "repetir")
	eq(p.to_dict(), antes, "perfil intacto")


func test_depois_de_comprar_o_curupira_evolui() -> void:
	var p = novo()
	p.coins = 100
	comprar(p, "curupira")
	eq(p.evolve("curupira"), "", "evoluiu")
	eq(p.coins, 75, "custo do Nv1 -> Nv2")
	eq(p.guardians["curupira"]["level"], 2, "Nv2")


# ---------------------------------------------------------------- provedor de compra

func test_provedor_base_nunca_esta_disponivel_nem_responde() -> void:
	if not ResourceLoader.exists(BASE_PATH):
		ok(false, "script %s não existe" % BASE_PATH)
		return
	var b = load(BASE_PATH).new()
	eq(b.call("is_available"), false, "base indisponível")
	var got := []
	b.call("purchase", "curupira", func(v): got.append(v))
	eq(got, [], "base não chama on_done")


func test_provedor_falso_so_funciona_no_debug_e_responde_na_hora() -> void:
	if not ResourceLoader.exists(FAKE_PATH):
		ok(false, "script %s não existe" % FAKE_PATH)
		return
	var f = load(FAKE_PATH).new()
	ok(is_instance_of(f, load(BASE_PATH)), "FakePurchaseProvider estende PurchaseProvider")
	eq(f.get("debug"), false, "debug desligado por padrão")
	eq(f.call("is_available"), false, "fora do debug: indisponível")
	var got := []
	f.call("purchase", "curupira", func(v): got.append(v))
	eq(got, [], "fora do debug não chama on_done")
	f.set("debug", true)
	eq(f.call("is_available"), true, "no debug: disponível")
	f.call("purchase", "curupira", func(v): got.append(v))
	eq(got, [true], "on_done(true) na hora")


func test_varredura_sem_rede_inclui_as_compras() -> void:
	var dir := "res://scripts/purchases"
	ok(DirAccess.dir_exists_absolute(dir), "scripts/purchases existe")
	if not DirAccess.dir_exists_absolute(dir):
		return
	var proibidos := ["HTTPRequest", "HTTPClient", "StreamPeerTCP", "JavaClassWrapper",
		"WebSocketPeer", "PacketPeerUDP", "TCPServer", "shell_open", "Engine.get_singleton"]
	var arquivos := 0
	for f in DirAccess.get_files_at(dir):
		if not f.ends_with(".gd"):
			continue
		arquivos += 1
		var txt := FileAccess.get_file_as_string(dir + "/" + f)
		for t in proibidos:
			ok(not txt.contains(t), "%s usa %s" % [f, t])
	ok(arquivos >= 2, "base e falso varridos")


# ---------------------------------------------------------------- perfil e simulação
# Regressão: quem já era dono continua dono, sem formato novo.

func test_perfil_v3_com_curupira_dono_continua_dono() -> void:
	var path := ARQ % "dono"
	apagar(path)
	var p = novo()
	p.guardians["curupira"] = {"unlocked": true, "level": 12, "fragments": 14, "stars": 1}
	p.save_to(path)
	var cf := ConfigFile.new()
	eq(cf.load(path), OK, "ConfigFile lê")
	eq(cf.get_value("perfil", "versao", -1), 6, "versao=6 (P42)")
	var res: Dictionary = load(PROFILE_PATH).load_from(path, ["p01"])
	eq(res.get("ok"), true, "carregou")
	eq(res.get("error"), "", "sem aviso")
	var q = res.get("profile")
	eq(q.guardians["curupira"], {"unlocked": true, "level": 12, "fragments": 14, "stars": 1}, "intacto")
	eq(q.power_dict(["curupira"]), {"curupira": 2}, "usa o nível dele")
	apagar(path)


func test_legado_com_c1_20_vencido_nao_recebe_o_curupira() -> void:
	var path := ARQ % "mig"
	var leg := ARQ % "mig_legado"
	apagar(path)
	apagar(leg)
	var ids := _ids_do_jogo()
	var ultimo := ids.find("c1-20")
	ok(ultimo > 0, "c1-20 existe")
	var cf := ConfigFile.new()
	cf.set_value("progresso", "liberada", ultimo + 1)
	for i in ultimo + 1:
		cf.set_value("estrelas", str(i), 1)
	cf.save(leg)
	var res: Dictionary = load(PROFILE_PATH).load_from(path, ids, leg)
	eq(res.get("migrated"), true, "migrado")
	var q = res.get("profile")
	eq(q.guardians["batatao"]["unlocked"], true, "Batatão vem pelo capítulo")
	eq(q.guardians["boitata"]["unlocked"], true, "Boitatá vem pelo capítulo")
	eq(q.guardians["curupira"]["unlocked"], false, "Curupira não vem: é pago")
	apagar(path)
	apagar(leg)


func test_jogador_sem_gastar_nunca_fica_com_o_curupira() -> void:
	var E = load(ECON_PATH)
	var ents := []
	for i in 6:  # 6 vitórias usando o Curupira (18 fragmentos) e o cap. 1 fechado na 5ª
		ents.append({
			"id": "f%d" % i, "book": 1, "last_of_book": i == 4,
			"hand": ["curupira"], "par": 1, "example": [g("curupira", 0, 0)], "gold": 0,
		})
	var linhas: Array = E.simulate_free_player(ents)
	var depois: Array = linhas[5]["unlocked"]
	ok(depois.has("saci") and depois.has("batatao") and depois.has("boitata"), "o capítulo foi fechado")
	for l in linhas:
		ok(not (l["unlocked"] as Array).has("curupira"), "sem compra em " + str(l["id"]))
		eq(l["power"], {"curupira": 1}, "emprestado em Poder 1 em " + str(l["id"]))
		eq(l["three_stars"], true, "3 estrelas em " + str(l["id"]))


# ---------------------------------------------------------------- interface

func _clean() -> void:
	for f in [NAV_PROFILE, NAV_SETTINGS]:
		apagar(f)


func _app(debug: bool) -> Control:
	_clean()
	var app: Control = load("res://scenes/main.tscn").instantiate()
	app.profile_path = NAV_PROFILE
	app.legacy_path = NAV_LEGACY
	app.settings_path = NAV_SETTINGS
	app.today_override = DAY
	var tree: SceneTree = Engine.get_main_loop()
	tree.root.add_child(app)
	app.game.instant = true
	app.settings.debug = debug
	return app


## Responde à porta dos responsáveis (MONETIZACAO §5) e confirma.
func _pass_gate(app: Control) -> void:
	var gate: Control = app.purchase_gate
	ok(gate.visible, "a porta dos responsáveis abriu")
	for digit in str(gate.a * gate.b):
		gate.press(digit)
	gate.confirm()


func _close(app: Control) -> void:
	app.get_parent().remove_child(app)
	app.free()
	Engine.time_scale = 1.0
	_clean()


## Nós da subárvore, ignorando os que o `refresh` já mandou apagar.
func _walk(n: Node, out: Array) -> void:
	if n.is_queued_for_deletion():
		return
	out.append(n)
	for c in n.get_children():
		_walk(c, out)


## P48 (CARTOES §8.8): a linha virou a página da carta grande. `_row` abre a carta do guardião
## e devolve o `card_info` (dados, categoria e linha de empréstimo); os botões vêm de `card_actions`.
func _gid_of(name: String) -> String:
	for gid in Guardians.GUARDIANS:
		if Guardians.GUARDIANS[gid]["name"] == name:
			return gid
	return ""


func _open_card(app: Control, name: String) -> bool:
	var scr: Control = app.guardians_screen
	if not scr.has_method("open_card") or not ("card_info" in scr):
		ok(false, "falta a página da carta (open_card/card_info) na tela Guardiões")
		return false
	var gid := _gid_of(name)
	if scr.get("card_gid") != gid:
		scr.call("open_card", gid)
	if scr.get("card_gid") != gid:
		ok(false, "carta de %s não abriu" % name)
		return false
	return true


func _row(app: Control, name: String) -> Node:
	if not _open_card(app, name):
		return null
	return app.guardians_screen.card_info


func _labels(root: Node) -> Array:
	var all: Array = []
	_walk(root, all)
	var out: Array = []
	for n in all:
		if n is Label and (n as Label).visible:
			out.append((n as Label).text)
	return out


func _row_button(app: Control, name: String) -> Button:
	if not _open_card(app, name):
		return null
	var all: Array = []
	_walk(app.guardians_screen.card_actions, all)
	for n in all:
		if n is Button:
			return n
	ok(false, "carta de %s sem botão" % name)
	return null


func _check_button(app: Control, text: String, disabled: bool, msg: String) -> void:
	var b := _row_button(app, "Curupira")
	if b == null:
		return
	eq(b.text, text, msg + ": texto do botão")
	eq(b.disabled, disabled, msg + ": botão desativado?")


## Nenhuma menção a dinheiro ou compra em toda a tela.
func _check_no_money(app: Control, msg: String) -> void:
	var all: Array = []
	_walk(app.guardians_screen, all)
	for n in all:
		if n is Label or n is Button:
			var t: String = n.text
			ok(not t.contains("R$") and not t.contains("Comprar") and not t.contains("compra"),
				"%s: menção a compra (%s)" % [msg, t])


## Provedor espião: disponível, conta as chamadas e responde `answer`. null se a base não existe.
func _spy(answer: bool):
	if not ResourceLoader.exists(BASE_PATH):
		ok(false, "script %s não existe" % BASE_PATH)
		return null
	var s := GDScript.new()
	s.source_code = "\n".join([
		"extends \"%s\"" % BASE_PATH,
		"var calls: Array = []",
		"var answer := false",
		"func is_available() -> bool:",
		"\treturn true",
		"func purchase(gid: String, on_done: Callable) -> void:",
		"\tcalls.append(gid)",
		"\ton_done.call(answer)",
		"",
	])
	s.reload()
	var p = s.new()
	p.set("answer", answer)
	return p


func _inject(app: Control, provider) -> bool:
	if provider == null:
		return false
	if not ("purchase_provider" in app):
		ok(false, "falta main.purchase_provider")
		return false
	app.set("purchase_provider", provider)
	return true


func test_tela_guardioes_sem_debug_mostra_emprestado_sem_preco() -> void:
	var app := _app(false)
	app.profile.guardians["curupira"]["level"] = 12
	app.profile.guardians["curupira"]["fragments"] = 4
	app.open_guardians()
	var row := _row(app, "Curupira")
	if row != null:
		var t := _labels(row)
		ok(t.has("Nv 12 · Poder 1 · Fragmentos 4"), "Poder 1 e fragmentos sem /10: %s" % str(t))
		ok(t.has(TXT_LENT), "linha extra: %s" % str(t))
	_check_button(app, "Emprestado", true, "sem provedor")
	_check_no_money(app, "debug desligado")
	var saci := _row(app, "Saci")
	if saci != null:
		ok(_labels(saci).has("Nv 1 · Poder 1 · Fragmentos 0/10"), "outras linhas não mudam")
		ok(not _labels(saci).has(TXT_LENT), "Saci não é 'emprestado nas fases'")
	_close(app)


func test_tela_guardioes_com_debug_oferece_comprar() -> void:
	var app := _app(true)
	app.profile.guardians["curupira"]["fragments"] = 4
	app.open_guardians()
	var provider = app.get("purchase_provider")
	ok(provider != null, "main.purchase_provider existe")
	if provider != null:
		eq(provider.get("debug"), true, "a tela liga o debug no provedor falso")
	var row := _row(app, "Curupira")
	if row != null:
		var t := _labels(row)
		ok(t.has("Nv 1 · Poder 1 · Fragmentos 4"), "dados: %s" % str(t))
		ok(t.has(TXT_OFFER), "oferta com preço: %s" % str(t))
	_check_button(app, "Comprar", false, "debug ligado")
	# desligar o Debug e reabrir tira a oferta
	app.settings.debug = false
	app.open_guardians()
	if provider != null:
		eq(provider.get("debug"), false, "provedor falso desligado")
	_check_button(app, "Emprestado", true, "debug desligado depois")
	_close(app)


func test_tela_guardioes_comprar_deixa_o_curupira_seu_e_salva() -> void:
	var app := _app(true)
	app.profile.coins = 100
	app.profile.guardians["curupira"]["fragments"] = 4
	app.open_guardians()
	var b := _row_button(app, "Curupira")
	if b == null or b.text != "Comprar":
		ok(false, "sem botão Comprar")
		_close(app)
		return
	b.pressed.emit()
	eq(app.profile.guardians["curupira"]["unlocked"], false, "a porta dos responsáveis vem antes")
	_pass_gate(app)
	eq(app.profile.guardians["curupira"]["unlocked"], true, "comprado")
	eq(app.profile.coins, 100, "nenhuma moeda gasta")
	eq(app.guardians_screen.msg_label.text, MSG_BOUGHT, "mensagem")
	var row := _row(app, "Curupira")
	if row != null:
		var t := _labels(row)
		ok(t.has("Nv 1 · Poder 1 · Fragmentos 4"), "linha de comprado: %s" % str(t))
		ok(not t.has(TXT_LENT) and not t.has(TXT_OFFER), "sem linha extra: %s" % str(t))
	_check_button(app, "Evoluir (25)", false, "comprado")
	var cf := ConfigFile.new()
	eq(cf.load(NAV_PROFILE), OK, "perfil salvo")
	var gd: Dictionary = cf.get_value("guardioes", "curupira", {})
	eq(gd.get("desbloqueado"), true, "gravado como desbloqueado")
	eq(cf.get_value("perfil", "versao", -1), 6, "versao=6")
	_close(app)


func test_tela_guardioes_compra_nao_concluida_nao_muda_nada() -> void:
	var app := _app(true)
	var spy = _spy(false)
	if not _inject(app, spy):
		_close(app)
		return
	app.open_guardians()
	var antes: Dictionary = app.profile.to_dict()
	var b := _row_button(app, "Curupira")
	if b == null or b.text != "Comprar":
		ok(false, "sem botão Comprar")
		_close(app)
		return
	b.pressed.emit()
	_pass_gate(app)
	eq(spy.get("calls"), ["curupira"], "chamou o provedor uma vez")
	eq(app.guardians_screen.msg_label.text, MSG_NOT_DONE, "mensagem")
	eq(app.profile.to_dict(), antes, "perfil intacto")
	_check_button(app, "Comprar", false, "continua à venda")
	_close(app)


func test_tela_guardioes_perfil_somente_leitura_compra_so_em_memoria() -> void:
	var app := _app(true)
	app.profile.read_only = true
	apagar(NAV_PROFILE)
	app.open_guardians()
	var b := _row_button(app, "Curupira")
	if b == null or b.text != "Comprar":
		ok(false, "sem botão Comprar")
		_close(app)
		return
	b.pressed.emit()
	_pass_gate(app)
	eq(app.profile.guardians["curupira"]["unlocked"], true, "vale em memória")
	ok(not FileAccess.file_exists(NAV_PROFILE), "nada gravado")
	_close(app)


func test_tela_guardioes_no_modo_teste_nao_compra() -> void:
	var app := _app(true)
	var spy = _spy(true)
	var injected := _inject(app, spy)
	app.set_mode("teste")
	app.open_guardians()
	_check_button(app, "Comprar", true, "Teste com provedor")
	var antes: Dictionary = app.profile.to_dict()
	var b := _row_button(app, "Curupira")
	if b != null:
		b.pressed.emit()
	if injected:
		eq(spy.get("calls"), [], "Teste não chama a compra")
	eq(app.profile.to_dict(), antes, "nada mudou")
	_close(app)


func test_tela_guardioes_no_modo_teste_sem_debug_mostra_emprestado() -> void:
	var app := _app(false)
	app.set_mode("teste")
	app.open_guardians()
	var row := _row(app, "Curupira")
	if row != null:
		ok(_labels(row).has(TXT_LENT), "mesmos textos no Teste")
	_check_button(app, "Emprestado", true, "Teste sem provedor")
	_check_no_money(app, "Teste sem debug")
	_close(app)


func test_resultado_de_c1_20_anuncia_so_saci_batatao_e_boitata() -> void:
	var app := _app(false)
	var ids := _ids_do_jogo()
	app.profile.liberadas.append("c1-20")
	app.play_level(ids.find("c1-20"))
	var game: Control = app.game
	eq(game.level["id"], "c1-20", "abriu a c1-20")
	var sol: Array = Rules.solve(game.level, 1, 99, 1)["example"]
	UiDriver.place(game, sol)
	game.resolve()
	ok(game.overlay_title.text.contains("★"), "venceu a c1-20")
	var linhas: Array = []
	for l in game.overlay_text.text.split("\n"):
		if l.ends_with("desbloqueado!") or l.ends_with("desbloqueada!"):
			linhas.append(l)
	eq(linhas, ["Saci desbloqueado!", "Batatão desbloqueado!", "Boitatá desbloqueado!"], "três linhas de desbloqueio")
	eq(app.profile.guardians["curupira"]["unlocked"], false, "Curupira segue emprestado")
	_close(app)
