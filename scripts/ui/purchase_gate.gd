extends Control
## Porta dos responsáveis (MONETIZACAO §5): mostra o produto, o preço e o que ele entrega, pede uma
## conta por extenso e só então chama o provedor. Fica por cima de qualquer tela; Voltar fecha.

const Kit = preload("res://scripts/ui/ui_kit.gd")
const Gate = preload("res://scripts/live/parent_gate.gd")
const Rewards = preload("res://scripts/live/rewards.gd")

const TEST_NOTE := "COMPRA DE TESTE: nada é cobrado de verdade."
const ASK := "Chame um adulto para responder:"
const WRONG := "Não é isso. Tente outra vez."
const MAX_DIGITS := 3

var app: Control
var title_label: Label
var text_label: Label
var price_label: Label
var note_label: Label
var question_label: Label
var answer_label: Label
var error_label: Label
var ok_btn: Button
var keys: Dictionary = {}  # dígito -> Button

var a := 3
var b := 3
var typed := ""
var _on_ok: Callable


func setup(main: Control) -> void:
	app = main
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	visible = false
	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.72)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(dim)
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)
	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(640, 0)
	center.add_child(panel)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 12)
	panel.add_child(box)
	title_label = _line(box, 38, "PanelTitle")
	text_label = _line(box, 24, "PanelText")
	price_label = _line(box, 30, "PanelTitle")
	note_label = _line(box, 22, "PanelWarn")
	box.add_child(Kit.label(ASK, 24, "PanelText"))
	question_label = _line(box, 30, "PanelTitle")
	answer_label = _line(box, 40, "PanelTitle")
	_build_keys(box)
	error_label = _line(box, 24, "PanelWarn")
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	box.add_child(row)
	var back := Kit.icon(Kit.button("Voltar", close, 26), "icone_voltar")
	ok_btn = Kit.button("Comprar", confirm, 26)
	ok_btn.theme_type_variation = Kit.PRIMARY
	for btn: Button in [back, ok_btn]:
		btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(btn)


func _line(box: VBoxContainer, font: int, variation: String) -> Label:
	var l := Kit.label("", font, variation)
	l.custom_minimum_size.x = 560
	box.add_child(l)
	return l


func _build_keys(box: VBoxContainer) -> void:
	var grid := GridContainer.new()
	grid.columns = 6
	grid.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	grid.add_theme_constant_override("h_separation", 8)
	grid.add_theme_constant_override("v_separation", 8)
	box.add_child(grid)
	for k in ["1", "2", "3", "4", "5", "apagar", "6", "7", "8", "9", "0"]:
		var key: String = k
		var btn := Kit.button("<" if key == "apagar" else key, func(): press(key), 28, 84)
		grid.add_child(btn)
		keys[key] = btn


func open(product: Dictionary, price: String, is_test: bool, on_ok: Callable) -> void:
	_on_ok = on_ok
	title_label.text = str(product["name"])
	text_label.text = str(product["text"])
	price_label.text = price
	note_label.text = TEST_NOTE
	note_label.visible = is_test
	ok_btn.text = "Comprar (teste)" if is_test else "Comprar"
	new_question(randi_range(3, 9), randi_range(3, 9))
	error_label.visible = false
	visible = true
	move_to_front()


func new_question(x: int, y: int) -> void:
	a = x
	b = y
	typed = ""
	question_label.text = Gate.question(a, b)
	_show_typed()


func press(key: String) -> void:
	if key == "apagar":
		typed = typed.left(-1) if typed != "" else ""
	elif typed.length() < MAX_DIGITS:
		typed += key
	error_label.visible = false
	_show_typed()


func _show_typed() -> void:
	answer_label.text = typed if typed != "" else "?"
	ok_btn.disabled = typed == ""


func confirm() -> void:
	if not Gate.is_right(a, b, typed):
		new_question(randi_range(3, 9), randi_range(3, 9))
		error_label.text = WRONG
		error_label.visible = true
		return
	var go := _on_ok
	close()
	if go.is_valid():
		go.call()


func close() -> void:
	visible = false
	_on_ok = Callable()
