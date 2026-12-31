class_name GooglePlayProvider
extends PurchaseProvider
## Compra pela Google Play (MONETIZACAO §6), sobre o plugin GodotGooglePlayBilling. O plugin não vem
## no repositório: sem ele, ou sem a feature `loja_google` no preset, o jogo nunca cria esta classe.
## NUNCA rodou contra a Google: os testes usam um cliente falso com a API publicada do plugin.
##
## Ordem de cada compra: a Google confirma → o jogo entrega e salva → só então `confirm(id)` avisa a
## Google (reconhece o produto único, consome a dica). Se o jogo fechar no meio, a compra volta na
## próxima `restore`.

const CLIENT_PATH := "res://addons/GodotGooglePlayBilling/BillingClient.gd"
const OK_CODE := 0            # BillingResponseCode.OK
const NO_PRICE := "Preço na Google Play"
const IN_APP := 0             # valores usados quando o plugin não informa os enums dele
const PURCHASED := 1

var client: Object
var once_ids: Array = []      # produtos únicos
var use_up_ids: Array = []    # produtos que podem ser comprados de novo (dicas)

var _in_app := IN_APP
var _purchased := PURCHASED
var _ready_to_sell := false
var _prices: Dictionary = {}  # id -> texto da loja
var _tokens: Dictionary = {}  # id -> compra entregue pela Google e ainda não confirmada por nós
var _buying := ""
var _on_done := Callable()
var _on_restored := Callable()


static func installed() -> bool:
	return ResourceLoader.exists(CLIENT_PATH)


## `billing` = cliente do plugin (os testes passam um falso).
func start(billing: Object, once: Array, use_up: Array) -> void:
	client = billing
	once_ids = once
	use_up_ids = use_up
	_read_enums()
	client.connect("connected", _on_connected)
	client.connect("disconnected", _on_closed)
	client.connect("connect_error", _on_connect_error)
	client.connect("query_product_details_response", _on_details)
	client.connect("query_purchases_response", _on_purchases)
	client.connect("on_purchase_updated", _on_updated)
	client.call("start_connection")


func is_available() -> bool:
	return _ready_to_sell


func is_test() -> bool:
	return false


func price_label(id: String) -> String:
	return str(_prices.get(id, NO_PRICE))


func purchase(id: String, on_done: Callable) -> void:
	if not _ready_to_sell or not _prices.has(id) or _buying != "":
		on_done.call(false)
		return
	_buying = id
	_on_done = on_done
	waiting = false
	var res: Variant = client.call("purchase", id)
	if res is Dictionary and int((res as Dictionary).get("response_code", OK_CODE)) != OK_CODE:
		_finish(false)


## Sem conexão, espera ela chegar; a resposta vazia nunca tira nada do jogador.
func restore(on_done: Callable) -> void:
	_on_restored = on_done
	if _ready_to_sell:
		client.call("query_purchases", _in_app)


## O jogo entregou e salvou `id`: agora a Google pode fechar a compra.
func confirm(id: String) -> void:
	if not _tokens.has(id):
		return
	var bought: Dictionary = _tokens[id]
	_tokens.erase(id)
	if use_up_ids.has(id):
		client.call("consume_purchase", str(bought["purchase_token"]))
	elif not bool(bought.get("is_acknowledged", false)):
		client.call("acknowledge_purchase", str(bought["purchase_token"]))


# ------------------------------------------------------------------ respostas da Google

func _on_connected() -> void:
	client.call("query_product_details", PackedStringArray(once_ids + use_up_ids), _in_app)


func _on_closed() -> void:
	_ready_to_sell = false
	_finish(false)


func _on_connect_error(_code: int, _message: String) -> void:
	_on_closed()


func _on_details(response: Dictionary) -> void:
	if int(response.get("response_code", -1)) != OK_CODE:
		return
	for row: Variant in response.get("product_details", []):
		if row is Dictionary:
			var price := find_price(row)
			_prices[str((row as Dictionary).get("product_id", ""))] = price if price != "" else NO_PRICE
	_ready_to_sell = true
	client.call("query_purchases", _in_app)  # compra que ficou no meio do caminho


func _on_purchases(response: Dictionary) -> void:
	if int(response.get("response_code", -1)) != OK_CODE:
		return
	var restored: Array = []
	for id: String in _paid(response):
		if use_up_ids.has(id):
			_late(id)  # paga e ainda não entregue
		else:
			restored.append(id)
	var answer := _on_restored
	_on_restored = Callable()
	if answer.is_valid():
		answer.call(restored)
	else:
		for id: String in restored:
			_late(id)


func _on_updated(response: Dictionary) -> void:
	if int(response.get("response_code", -1)) != OK_CODE:
		_finish(false)
		return
	for id: String in _paid(response):
		if id == _buying:
			_finish(true)
		else:
			_late(id)
	waiting = _buying != ""  # Pix ou boleto ainda não pago: chega depois, por on_late
	_finish(false)


## Ids pagos da resposta. Pendente não conta: a Google avisa de novo quando o pagamento cair.
func _paid(response: Dictionary) -> Array:
	var out: Array = []
	for row: Variant in response.get("purchases", []):
		if not row is Dictionary or int((row as Dictionary).get("purchase_state", 0)) != _purchased:
			continue
		for id: String in (row as Dictionary).get("product_ids", []):
			if once_ids.has(id) or use_up_ids.has(id):
				_tokens[id] = row
				out.append(id)
	return out


func _finish(done: bool) -> void:
	var answer := _on_done
	_buying = ""
	_on_done = Callable()
	if answer.is_valid():
		answer.call(done)


func _late(id: String) -> void:
	if on_late.is_valid():
		on_late.call(id)


## O texto do preço, onde quer que o plugin o ponha ("formatted_price" dentro da oferta).
static func find_price(row: Variant) -> String:
	if row is Dictionary:
		for key in ["formatted_price", "formattedPrice"]:
			if (row as Dictionary).has(key):
				return str(row[key])
		for value: Variant in (row as Dictionary).values():
			var found := find_price(value)
			if found != "":
				return found
	elif row is Array:
		for value: Variant in row:
			var found := find_price(value)
			if found != "":
				return found
	return ""


func _read_enums() -> void:
	var script: Script = client.get_script()
	var map: Dictionary = script.get_script_constant_map() if script != null else {}
	if map.get("ProductType") is Dictionary:
		_in_app = int((map["ProductType"] as Dictionary).get("INAPP", IN_APP))
	if map.get("PurchaseState") is Dictionary:
		_purchased = int((map["PurchaseState"] as Dictionary).get("PURCHASED", PURCHASED))
