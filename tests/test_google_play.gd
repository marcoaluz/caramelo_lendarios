extends "res://tests/base_test.gd"
## GooglePlayProvider (MONETIZACAO §6) com um cliente falso que imita a API publicada do plugin
## GodotGooglePlayBilling. Prova a ordem entregar → salvar → confirmar; não prova nada da Google.

const HomeData = preload("res://scripts/ui/home_data.gd")
const Shop = preload("res://scripts/live/shop.gd")

const PROFILE := "user://teste_google_perfil.cfg"
const SETTINGS := "user://teste_google_ajustes.cfg"
const LEGACY := "user://teste_google_legado.cfg"


## Cliente falso. `script` do harness lê os enums daqui, como leria do plugin.
class FakeBilling extends RefCounted:
	signal connected
	signal disconnected
	signal connect_error(code: int, message: String)
	signal query_product_details_response(response: Dictionary)
	signal query_purchases_response(response: Dictionary)
	signal on_purchase_updated(response: Dictionary)

	enum ProductType { SUBS = 4, INAPP = 7 }
	enum PurchaseState { UNSPECIFIED_STATE = 0, PURCHASED = 5, PENDING = 6 }

	var log: Array = []
	var stored: Array = []      # compras que query_purchases devolve
	var details := true

	func start_connection() -> void:
		connected.emit()

	func query_product_details(ids: PackedStringArray, type: int) -> void:
		log.append(["details", ids.size(), type])
		if not details:
			query_product_details_response.emit({"response_code": 6, "product_details": []})
			return
		var rows: Array = []
		for id in ids:
			rows.append({"product_id": id, "one_time_purchase_offer_details": {"formatted_price": "R$ 1,23"}})
		query_product_details_response.emit({"response_code": 0, "product_details": rows})

	func query_purchases(_type: int) -> void:
		query_purchases_response.emit({"response_code": 0, "purchases": stored})

	func purchase(id: String) -> Dictionary:
		log.append(["purchase", id])
		return {"response_code": 0}

	func acknowledge_purchase(token: String) -> void:
		log.append(["ack", token])

	func consume_purchase(token: String) -> void:
		log.append(["consume", token])

	func pay(id: String, state: int = PurchaseState.PURCHASED) -> void:
		on_purchase_updated.emit({"response_code": 0, "purchases": [bought(id, state)]})

	static func bought(id: String, state: int = PurchaseState.PURCHASED, ack := false) -> Dictionary:
		return {"product_ids": PackedStringArray([id]), "purchase_state": state,
			"purchase_token": "tk_" + id, "is_acknowledged": ack}


func _clean() -> void:
	for path in [PROFILE, SETTINGS, LEGACY]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


func _app(billing: FakeBilling) -> Control:
	_clean()
	var app: Control = load("res://scenes/main.tscn").instantiate()
	app.profile_path = PROFILE
	app.settings_path = SETTINGS
	app.legacy_path = LEGACY
	app.today_override = "2027-01-04"
	app.feature_check = func(_t: String) -> bool: return false
	(Engine.get_main_loop() as SceneTree).root.add_child(app)
	var google := GooglePlayProvider.new()
	google.on_late = app._on_late_purchase
	app.purchase_provider = google
	var ids := Shop.all_ids()
	google.start(billing, ids.filter(Shop.is_once), ids.filter(func(id): return not Shop.is_once(id)))
	return app


func _close(app: Control) -> void:
	app.free()
	_clean()


func _buy(app: Control, id: String) -> Array:
	var got := []
	app.buy_product(id, func(done: bool, msg: String): got.append_array([done, msg]))
	if app.purchase_gate.visible:
		for digit in str(app.purchase_gate.a * app.purchase_gate.b):
			app.purchase_gate.press(digit)
		app.purchase_gate.confirm()
	return got


func _saved() -> Profile:
	var q: Profile = Profile.load_from(PROFILE, [])["profile"]
	return q


func test_sem_plugin_ou_sem_feature_a_google_nao_entra() -> void:
	ok(not GooglePlayProvider.installed(), "o plugin não vem no repositório")
	_clean()
	var app: Control = load("res://scenes/main.tscn").instantiate()
	app.profile_path = PROFILE
	app.settings_path = SETTINGS
	app.legacy_path = LEGACY
	app.feature_check = func(t: String) -> bool: return t == "loja_google"
	(Engine.get_main_loop() as SceneTree).root.add_child(app)
	ok(app.purchase_provider is FakePurchaseProvider, "fica no provedor falso")
	ok(not app.purchase_provider.is_available(), "que não vende nada")
	_close(app)


func test_preco_vem_da_loja_e_nao_ha_aviso_de_teste() -> void:
	var billing := FakeBilling.new()
	var app := _app(billing)
	eq(billing.log[0], ["details", Shop.all_ids().size(), 7], "pergunta todos, com o enum do plugin")
	app.open_shop()
	eq((app.shop_screen.buttons["curupira"] as Button).text, "R$ 1,23", "preço da Google, não o do arquivo")
	app.buy_product("curupira", func(_d, _m): pass)
	ok(not app.purchase_gate.note_label.visible, "sem o aviso de teste")
	eq(app.purchase_gate.ok_btn.text, "Comprar", "botão sem '(teste)'")
	_close(app)


func test_entrega_salva_e_so_entao_reconhece() -> void:
	var billing := FakeBilling.new()
	var app := _app(billing)
	var got := _buy(app, "cuca")
	eq(got, [], "espera a Google")
	ok(not bool(app.profile.guardians["cuca"]["unlocked"]), "nada entregue antes do pagamento")
	billing.pay("cuca")
	eq(got[0], true, "comprou")
	ok(bool(_saved().guardians["cuca"]["unlocked"]), "salvo")
	eq(billing.log.back(), ["ack", "tk_cuca"], "reconhecida no fim")
	got = _buy(app, "dicas_10")
	billing.pay("dicas_10")
	eq(billing.log.back(), ["consume", "tk_dicas_10"], "dica é consumida, para poder comprar de novo")
	_close(app)


func test_cancelar_nao_muda_nada() -> void:
	var billing := FakeBilling.new()
	var app := _app(billing)
	var before: Dictionary = app.profile.to_dict()
	var got := _buy(app, "cuca")
	billing.on_purchase_updated.emit({"response_code": 1, "purchases": []})
	eq(got, [false, "Compra não concluída: nada mudou."], "cancelou")
	eq(app.profile.to_dict(), before, "perfil igual")
	_close(app)


func test_pix_pendente_chega_depois() -> void:
	var billing := FakeBilling.new()
	var app := _app(billing)
	var hints: int = app.profile.hints
	var got := _buy(app, "dicas_10")
	billing.pay("dicas_10", FakeBilling.PurchaseState.PENDING)
	eq(got, [false, "Pagamento pendente: o item chega assim que ele cair."], "avisa")
	eq(app.profile.hints, hints, "nada entregue")
	billing.pay("dicas_10")
	eq(app.profile.hints, hints + 10, "caiu: entregue")
	eq(app.home.msg_label.text, "Sua compra chegou: 10 dicas.", "e avisado")
	eq(billing.log.back(), ["consume", "tk_dicas_10"], "consumida")
	_close(app)


func test_reinstalar_devolve_os_unicos_e_a_dica_que_faltou_entregar() -> void:
	var billing := FakeBilling.new()
	billing.stored = [FakeBilling.bought("curupira", FakeBilling.PurchaseState.PURCHASED, true),
		FakeBilling.bought("passe_s1"), FakeBilling.bought("dicas_10")]
	var app := _app(billing)
	ok(bool(_saved().guardians["curupira"]["unlocked"]), "Curupira de volta")
	ok(_saved().live.has_premium(), "passe de volta")
	eq(_saved().hints, Profile.fresh("p01").hints + 10, "dica paga e não entregue")
	ok(not billing.log.has(["ack", "tk_curupira"]), "já estava reconhecido")
	ok(billing.log.has(["ack", "tk_passe_s1"]) and billing.log.has(["consume", "tk_dicas_10"]), "os outros foram fechados")
	billing.stored.pop_back()
	var msgs := []
	app.restore_purchases(func(m: String): msgs.append(m))
	eq(msgs, ["Nenhuma compra nova para restaurar."], "de novo: nada")
	_close(app)


func test_sem_salvar_nao_confirma_nem_vende() -> void:
	var billing := FakeBilling.new()
	var app := _app(billing)
	app.profile.read_only = true
	eq(_buy(app, "cuca")[0], false, "não vende o que se perderia")
	billing.pay("cuca")
	ok(not billing.log.has(["ack", "tk_cuca"]), "nem fecha compra que não pôde guardar")
	_close(app)


func test_sem_conexao_ou_sem_catalogo_a_loja_fica_fechada() -> void:
	var billing := FakeBilling.new()
	billing.details = false
	var app := _app(billing)
	ok(not app.purchase_provider.is_available(), "sem os preços não vende")
	eq(_buy(app, "cuca"), [false, "A loja não está disponível agora."], "recusa")
	billing.details = true
	billing.connected.emit()
	ok(app.purchase_provider.is_available(), "voltou")
	billing.disconnected.emit()
	ok(not app.purchase_provider.is_available(), "caiu")
	_close(app)
