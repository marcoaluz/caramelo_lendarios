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
	box.add_child(Kit.label("Sem dicas", 44, "PanelTitle"))
	coins_label = Kit.label("", 26, "PanelText")
	box.add_child(coins_label)
	var buy := Kit.button("Comprar 1 dica (%d moedas)" % Econ.HINT_PRICE, _on_buy, 26)
	buy.theme_type_variation = Kit.PRIMARY
	box.add_child(Kit.icon(buy, "icone_moeda"))
	ad_btn = Kit.icon(Kit.button(AD_TEXT, _on_ad, 26), "icone_video_anuncio")
	box.add_child(ad_btn)
	error_label = Kit.label("", 24, "PanelWarn")
	error_label.visible = false  # sem aviso, sem buraco no painel
	box.add_child(error_label)
	box.add_child(Kit.icon(Kit.button("Voltar", close, 26), "icone_voltar"))


func open() -> void:
	var fake := app.ad_provider as FakeAdProvider
	if fake != null:  # §13.4: no build de lançamento o anúncio falso nunca aparece
		fake.debug = app.settings.debug and OS.is_debug_build()
	var provider: AdProvider = app.ad_provider
	var profile: Profile = app.profile
	var can_watch := Econ.can_watch_ad(profile, app.today())
	coins_label.text = "Moedas: %d" % profile.coins
	_set_error("")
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
		_set_error(AD_UNFINISHED)
		return
	var profile: Profile = app.profile
	_finish(profile.reward_ad(app.today()))


func _set_error(t: String) -> void:
	error_label.text = t
	error_label.visible = t != ""


## `error` vazio = ganhou a dica: salva, fecha e avisa; senão mostra o motivo no painel.
func _finish(error: String) -> void:
	if error != "":
		_set_error(error)
		return
	app.save()
	close()
	gained.emit()
