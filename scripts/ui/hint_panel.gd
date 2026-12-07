extends Control
## Painel "Sem dicas" (PROGRESSAO §13.6): comprar com moedas ou ver o anúncio falso.
## Quem abre é a tela de jogo; aqui só se fala com o perfil e o provedor de anúncio.

signal gained  # +1 dica gravada: o painel já fechou

const Kit = preload("res://scripts/ui/ui_kit.gd")
const Econ = preload("res://scripts/progress/economy.gd")

const AD_TEXT := "Ver anúncio: +1 dica"
const AD_LIMIT_TEXT := "Anúncios de hoje acabaram"
const AD_UNFINISHED := "Anúncio não terminou: sem dica."

var app: Control
var coins_label: Label
var error_label: Label
var ad_btn: Button


func setup(main: Control) -> void:
	app = main
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	visible = false
	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.6)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(dim)
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)
	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(640, 0)
	center.add_child(panel)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 18)
	panel.add_child(box)
	box.add_child(Kit.label("Sem dicas", 44, Kit.GOLD))
	coins_label = Kit.label("", 26)
	box.add_child(coins_label)
	box.add_child(Kit.button("Comprar 1 dica (%d moedas)" % Econ.HINT_PRICE, _on_buy, 26))
	ad_btn = Kit.button(AD_TEXT, _on_ad, 26)
	box.add_child(ad_btn)
	error_label = Kit.label("", 24, Kit.WARN)
	box.add_child(error_label)
	box.add_child(Kit.button("Voltar", close, 26))


func open() -> void:
	var fake := app.ad_provider as FakeAdProvider
	if fake != null:  # §13.4: no build de lançamento o anúncio falso nunca aparece
		fake.debug = app.settings.debug and OS.is_debug_build()
	var provider: AdProvider = app.ad_provider
	var profile: Profile = app.profile
	var can_watch := Econ.can_watch_ad(profile, app.today())
	coins_label.text = "Moedas: %d" % profile.coins
	error_label.text = ""
	ad_btn.visible = provider.is_available()
	ad_btn.disabled = not can_watch
	ad_btn.text = AD_TEXT if can_watch else AD_LIMIT_TEXT
	visible = true


func close() -> void:
	visible = false


func _on_buy() -> void:
	var profile: Profile = app.profile
	_finish(profile.buy_hint())


func _on_ad() -> void:
	var provider: AdProvider = app.ad_provider
	provider.show_rewarded(_on_ad_done)


func _on_ad_done(watched: bool) -> void:
	if not watched:
		error_label.text = AD_UNFINISHED
		return
	var profile: Profile = app.profile
	_finish(profile.reward_ad(app.today()))


## `error` vazio = ganhou a dica: salva, fecha e avisa; senão mostra o motivo no painel.
func _finish(error: String) -> void:
	if error != "":
		error_label.text = error
		return
	app.save()
	close()
	gained.emit()
