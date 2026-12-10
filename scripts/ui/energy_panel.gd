extends Control
## Painel "Sem energia" (PROGRESSAO §19.7): contagem da recarga e o anúncio falso.
## Quem abre é o app, pela Início; aqui só se fala com o perfil e o provedor de anúncio.

signal gained  # +1 energia gravada: o painel já fechou

const Kit = preload("res://scripts/ui/ui_kit.gd")

const FREE_TEXT := "A campanha e o Desafio do Dia não gastam energia."
const AD_TEXT := "Ver anúncio: +1 energia"
const AD_LIMIT_TEXT := "Anúncios de energia de hoje acabaram"
const AD_UNFINISHED := "Anúncio não terminou: sem energia."

var app: Control
var count_label: Label
var error_label: Label
var ad_btn: Button


## Texto da linha da Início e do painel; aplica a recarga no perfil.
static func energy_text(profile: Profile, now: int) -> String:
	var amount := profile.energy
	if amount < Energy.ENERGY_MAX:  # cheia não tem recarga: só olhar não muda o perfil
		amount = profile.energy_now(now)
	var text := "Energia %d/%d" % [amount, Energy.ENERGY_MAX]
	if amount >= Energy.ENERGY_MAX:
		return text
	var seconds := Energy.seconds_to_next(amount, profile.energy_anchor, now)
	return text + " · +1 em %d min" % ceili(seconds / 60.0)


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
	_build_content(panel)


func _build_content(panel: PanelContainer) -> void:
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 18)
	panel.add_child(box)
	box.add_child(Kit.label("Sem energia", 44, "PanelTitle"))
	count_label = Kit.label("", 26, "PanelText")
	box.add_child(count_label)
	box.add_child(Kit.label(FREE_TEXT, 24, "PanelText"))
	ad_btn = Kit.icon(Kit.button(AD_TEXT, _on_ad, 26), "icone_video_anuncio")
	box.add_child(ad_btn)
	error_label = Kit.label("", 24, "PanelWarn")
	box.add_child(error_label)
	box.add_child(Kit.icon(Kit.button("Voltar", close, 26), "icone_voltar"))


func open() -> void:
	var fake := app.ad_provider as FakeAdProvider
	if fake != null:  # §13.4: no build de lançamento o anúncio falso nunca aparece
		fake.debug = app.settings.debug and OS.is_debug_build()
	var provider: AdProvider = app.ad_provider
	var can_watch := Energy.can_watch_ad(app.profile, app.today(), app.now())
	update_count()
	_set_error("")
	ad_btn.visible = provider.is_available()
	ad_btn.disabled = not can_watch
	ad_btn.text = AD_TEXT if can_watch else AD_LIMIT_TEXT
	visible = true


func close() -> void:
	visible = false


func update_count() -> void:
	count_label.text = energy_text(app.profile, app.now())


func _on_ad() -> void:
	var provider: AdProvider = app.ad_provider
	provider.show_rewarded(_on_ad_done)


func _on_ad_done(watched: bool) -> void:
	if not watched:
		_set_error(AD_UNFINISHED)
		return
	var profile: Profile = app.profile
	var error := profile.reward_energy_ad(app.today(), app.now())
	if error != "":
		_set_error(error)
		return
	app.save()
	close()
	gained.emit()


func _set_error(t: String) -> void:
	error_label.text = t
	error_label.visible = t != ""
