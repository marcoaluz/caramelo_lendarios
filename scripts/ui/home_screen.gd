extends Control
## Tela Início (P19): Jogar, Desafio do Dia, Modo Infinito, Guardiões, Ajustes.

const Kit = preload("res://scripts/ui/ui_kit.gd")
const Econ = preload("res://scripts/progress/economy.gd")

var app: Control
var coins_label: Label
var mode_label: Label
var msg_label: Label


func setup(main: Control) -> void:
	app = main
	var col := Kit.frame(self, 22)
	var top := Control.new()
	top.size_flags_vertical = Control.SIZE_EXPAND_FILL
	col.add_child(top)
	col.add_child(Kit.label("Caramelo\ne os Lendários", 56, Kit.GOLD))
	coins_label = Kit.label("", 28, Kit.GOLD)
	col.add_child(coins_label)
	mode_label = Kit.label("", 24, Kit.SOFT)
	col.add_child(mode_label)
	var gap := Control.new()
	gap.custom_minimum_size = Vector2(0, 30)
	col.add_child(gap)
	for item in [["Jogar", app.open_chapters], ["Desafio do Dia", app.open_daily],
			["Modo Infinito", app.open_infinite], ["Guardiões", app.open_guardians], ["Ajustes", app.open_settings]]:
		var b := Kit.button(item[0], item[1], 36)
		b.name = String(item[0])
		b.custom_minimum_size = Vector2(440, 96)
		b.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		col.add_child(b)
	msg_label = Kit.label("", 24, Kit.WARN)
	col.add_child(msg_label)
	var bottom := Control.new()
	bottom.size_flags_vertical = Control.SIZE_EXPAND_FILL
	col.add_child(bottom)


func refresh() -> void:
	coins_label.text = "Moedas: %d" % app.profile.coins
	var mode := "Teste (tudo aberto, nada é salvo)" if app.testing() else "Progressão"
	mode_label.text = "Modo: " + mode + (" · debug" if app.settings.debug else "")


func set_msg(t: String) -> void:
	msg_label.text = t
