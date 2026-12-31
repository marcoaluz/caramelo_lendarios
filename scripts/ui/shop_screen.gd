extends Control
## Tela Loja (MONETIZACAO §4 e §5): produtos do catálogo e enfeites com moedas do jogo. Tudo diz
## antes o que entrega; compra com dinheiro passa pela porta dos responsáveis (main.buy_product).

const Kit = preload("res://scripts/ui/ui_kit.gd")
const L = preload("res://scripts/ui/live_kit.gd")
const Shop = preload("res://scripts/live/shop.gd")
const Cosmetics = preload("res://scripts/live/cosmetics.gd")
const Season = preload("res://scripts/live/season.gd")

const TEST_BANNER := "LOJA DE TESTE: nenhuma compra é cobrada."
const CLOSED_BANNER := "As compras ainda não estão ligadas nesta versão."
const TAB_SHOP := "loja"
const TAB_LOOKS := "enfeites"

var app: Control
var coins_label: Label
var banner: Label
var msg_label: Label
var list: VBoxContainer
var tab := TAB_SHOP
var tab_buttons: Dictionary = {}  # aba -> Button
var buttons: Dictionary = {}      # id do produto ou do enfeite -> Button
var restore_btn: Button


func setup(main: Control) -> void:
	app = main
	var col := Kit.frame(self, 12)
	var box := Kit.coins_box(24)
	coins_label = box[1]
	Kit.header(col, "Loja", app.go_back, box[0])
	var tabs := HBoxContainer.new()
	tabs.add_theme_constant_override("separation", 12)
	col.add_child(tabs)
	var group := ButtonGroup.new()
	for pair in [[TAB_SHOP, "Produtos"], [TAB_LOOKS, "Enfeites"]]:
		var id: String = pair[0]
		var b := Kit.button(pair[1], func(): show_tab(id), 26)
		b.toggle_mode = true
		b.button_group = group
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		tabs.add_child(b)
		tab_buttons[id] = b
	banner = Kit.label("", 22, Kit.WARN)
	col.add_child(banner)
	msg_label = Kit.label("", 24, "MsgLabel")
	msg_label.custom_minimum_size = Vector2(L.WIDTH, 0)
	msg_label.visible = false
	col.add_child(msg_label)
	list = L.scroll_list(col)


func refresh() -> void:
	_set_msg("")
	show_tab(TAB_SHOP)


func show_tab(id: String) -> void:
	tab = id
	for key in tab_buttons:
		(tab_buttons[key] as Button).set_pressed_no_signal(key == id)
	_fill()


func _fill() -> void:
	var p: Profile = app.profile
	coins_label.text = str(p.coins) if Kit.art_on() else "Moedas: %d" % p.coins
	var provider: PurchaseProvider = app.purchase_provider
	banner.text = CLOSED_BANNER if not provider.is_available() else TEST_BANNER
	banner.visible = tab == TAB_SHOP and (not provider.is_available() or provider.is_test())
	L.clear(list)
	buttons = {}
	if tab == TAB_SHOP:
		_fill_shop(p, provider)
	else:
		_fill_looks(p)


# ------------------------------------------------------------------ produtos

func _fill_shop(p: Profile, provider: PurchaseProvider) -> void:
	var season := Season.by_id(p.live.season_id)
	if not season.is_empty():
		_product_card(Shop.product(str(season["product"])), p, provider)
	for product: Dictionary in Shop.products():
		_product_card(product, p, provider)
	restore_btn = L.button("Restaurar compras", _on_restore, false, 300)
	restore_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	list.add_child(restore_btn)
	L.note(list, "Nada aqui muda como uma fase se resolve: toda fase tem 3 estrelas sem gastar.", 20)


func _product_card(product: Dictionary, p: Profile, provider: PurchaseProvider) -> void:
	if product.is_empty():
		return
	var id := str(product["id"])
	var row := L.card(list)
	row.add_child(_picture(product))
	var owned := LiveOps.owns_product(p, id)
	var info := L.texts(row, str(product["name"]), str(product["text"]))
	if str(product["kind"]) == "passe":
		var see := L.button("Ver recompensas", app.open_pass, false, 220)
		see.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
		info.add_child(see)
	var b := L.button("Já é seu" if owned else Shop.price_text(id, provider.price_label(id)),
		func(): app.buy_product(id, _on_bought), not owned)
	b.disabled = owned or not provider.is_available()
	row.add_child(b)
	buttons[id] = b


func _picture(product: Dictionary) -> Control:
	var gives: Dictionary = product["gives"]
	if gives.has("guardian"):
		return L.medal(str(gives["guardian"]))
	if gives.has("cosmetics"):
		return L.swatch(str((gives["cosmetics"] as Array)[0]))
	var icon := Kit.image("ui_estrela_cheia" if str(product["kind"]) == "passe" else "icone_dica", Vector2(84, 84))
	icon.custom_minimum_size = Vector2(96, 84)
	return icon


func _on_bought(done: bool, message: String) -> void:
	_fill()
	_set_msg(message, not done)


func _on_restore() -> void:
	app.restore_purchases(func(message: String):
		_fill()
		_set_msg(message))


# ------------------------------------------------------------------ enfeites

func _fill_looks(p: Profile) -> void:
	L.note(list, "Enfeite só muda a aparência. Os de moedas são comprados com o que você ganha jogando.", 20)
	for slot: String in Cosmetics.SLOTS:
		L.section(list, str(Cosmetics.SLOT_NAMES[slot]))
		_look_card(p, slot, "")
		for item: Dictionary in Cosmetics.of_slot(slot):
			_look_card(p, slot, str(item["id"]))


func _look_card(p: Profile, slot: String, id: String) -> void:
	var row := L.card(list)
	var name: String = Cosmetics.SLOT_DEFAULT[slot] if id == "" else Cosmetics.name_of(id)
	if id == "":
		var plain := L.swatch("")
		if slot in ["lenco", "pelo"]:
			plain.add_child(L.dog_portrait("", ""))
		elif slot == "borda":
			plain.add_child(L.border_card("", 96.0))
		row.add_child(plain)
	else:
		row.add_child(L.swatch(id))
	var owned := id == "" or p.live.owns(id)
	var price := Cosmetics.price(id)
	var note := ""
	if not owned and price <= 0:
		note = "Vem em: %s" % str(Cosmetics.item(id).get("source", ""))
	L.texts(row, name, note)
	var b: Button
	if p.live.using(slot) == id:
		b = L.button("Em uso", Callable(self, "_noop"))
		b.disabled = true
	elif owned:
		b = L.button("Usar", func(): _equip(slot, id), true)
	elif price > 0:
		b = L.button("%d moedas" % price, func(): _buy_look(id))
	else:
		b = L.button("Bloqueado", Callable(self, "_noop"))
		b.disabled = true
	row.add_child(b)
	buttons[slot + ":" + id] = b


func _noop() -> void:
	pass


func _equip(slot: String, id: String) -> void:
	if app.testing():
		_set_msg("Modo Teste: nada é salvo.", true)
		return
	LiveOps.equip(app.profile, slot, id)
	app.apply_looks()
	app.save()
	_fill()


func _buy_look(id: String) -> void:
	if app.testing():
		_set_msg("Modo Teste: nada é comprado.", true)
		return
	var error := LiveOps.buy_cosmetic(app.profile, id)
	if error == "":
		LiveOps.equip(app.profile, str(Cosmetics.item(id)["slot"]), id)
		app.apply_looks()
		app.save()
	_fill()
	_set_msg("%s comprado e em uso." % Cosmetics.name_of(id) if error == "" else error, error != "")


func _set_msg(text: String, warn := false) -> void:
	msg_label.text = text
	msg_label.theme_type_variation = Kit.WARN if warn else "MsgLabel"
	msg_label.visible = text != ""
