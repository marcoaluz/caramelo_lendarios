extends Control
## Tela "Sobre o jogo" (P29): nome, versão de project.godot e créditos provisórios.

const Kit = preload("res://scripts/ui/ui_kit.gd")

const CREDITS := "Arte gerada com Ludo.ai\nSons gerados com ElevenLabs\nFeito com Godot Engine"

var app: Control
var version_label: Label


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
	box.add_child(Kit.label("Créditos (provisórios)", 30, "PanelTitle"))
	box.add_child(Kit.label(CREDITS, 26, "PanelText"))


func refresh() -> void:
	version_label.text = "Versão %s" % str(ProjectSettings.get_setting("application/config/version", ""))
