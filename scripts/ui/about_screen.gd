extends Control
## Tela "Sobre o jogo" (P29): nome, versão de project.godot, créditos, privacidade e licenças.

const Kit = preload("res://scripts/ui/ui_kit.gd")

const Legal = preload("res://scripts/ui/legal_texts.gd")

const CREDITS := "GameDev.M Game Development Studio\nArte feita com Ludo.ai\nSons feitos com ElevenLabs\nFeito com Godot Engine"

var app: Control
var version_label: Label
var privacy_btn: Button
var licenses_btn: Button
var reader: Control          # texto longo por cima da tela; o Voltar fecha primeiro
var reader_title: Label
var reader_text: RichTextLabel


func setup(main: Control) -> void:
	app = main
	var col := Kit.frame(self, 18)
	Kit.header(col, "Sobre o jogo", app.go_back)
	var center := CenterContainer.new()
	center.size_flags_vertical = Control.SIZE_EXPAND_FILL
	col.add_child(center)
	var stack := VBoxContainer.new()
	stack.add_theme_constant_override("separation", 22)
	center.add_child(stack)
	var logo := Kit.image("logo_titulo_v3", Vector2(560, 290))
	logo.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	stack.add_child(logo)
	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(640, 0)
	stack.add_child(panel)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 18)
	panel.add_child(box)
	box.add_child(Kit.label("Caramelo e os Lendários", 36, "PanelTitle"))
	version_label = Kit.label("", 26, "PanelText")
	box.add_child(version_label)
	box.add_child(Kit.label("Um puzzle tático com o folclore brasileiro.", 26, "PanelText"))
	box.add_child(Kit.label("Créditos", 30, "PanelTitle"))
	box.add_child(Kit.label(CREDITS, 26, "PanelText"))
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	privacy_btn = Kit.button("Privacidade", func(): open_text("Privacidade", Legal.PRIVACY), 24)
	licenses_btn = Kit.button("Licenças", func(): open_text("Licenças", Legal.licenses()), 24)
	for b: Button in [privacy_btn, licenses_btn]:
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(b)
	box.add_child(row)
	_build_reader()


func _build_reader() -> void:
	reader = Control.new()
	reader.visible = false
	add_child(reader)
	var col := Kit.frame(reader, 14)
	reader_title = Kit.header(col, "", app.go_back)
	var panel := Kit.panel("CardPanel")
	panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	col.add_child(panel)
	reader_text = RichTextLabel.new()
	reader_text.bbcode_enabled = false
	reader_text.threaded = true  # as licenças são longas: sem travar a tela
	reader_text.add_theme_font_size_override("normal_font_size", 24)
	reader_text.add_theme_color_override("default_color", Color(0.23, 0.16, 0.10))
	reader_text.size_flags_vertical = Control.SIZE_EXPAND_FILL
	panel.add_child(reader_text)


func open_text(title: String, text: String) -> void:
	reader_title.text = title
	reader_text.text = text
	reader_text.scroll_to_line(0)
	reader.visible = true


## true = o Voltar só fechou o texto.
func handle_back() -> bool:
	if not reader.visible:
		return false
	reader.visible = false
	reader_text.text = ""
	return true


func refresh() -> void:
	reader.visible = false
	version_label.text = "Versão %s" % str(ProjectSettings.get_setting("application/config/version", ""))
