extends "res://tests/base_test.gd"
## Versão da loja (PROGRESSAO §9.4 e §19.14, DESAFIO §3.4, CARTOES §13): energia desligada, sem
## telemetria, recorte da câmera, compartilhar, textos legais e exportação.

const Kit = preload("res://scripts/ui/ui_kit.gd")
const Legal = preload("res://scripts/ui/legal_texts.gd")
const Card = preload("res://scripts/ui/guardian_card.gd")
const CardData = preload("res://scripts/ui/guardian_card_data.gd")
const PROFILE := "user://test_loja_perfil.cfg"
const SETTINGS := "user://test_loja_ajustes.cfg"
const TELEMETRY := "user://test_loja_ajustes_telemetria.cfg"


func _limpar() -> void:
	for p in [PROFILE, PROFILE + ".bak", PROFILE + ".tmp", SETTINGS, TELEMETRY]:
		if FileAccess.file_exists(p):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(p))

## Folhas dos visuais e do lenço do Caramelo (só o jogo completo usa).
static func coat_files() -> Array:
	var out: Array = []
	for dir in ["assets/sprites/caramelo/", "assets/ui/cartas/caramelo/"]:
		for f in DirAccess.get_files_at("res://" + dir):
			if f.ends_with(".png") and f.get_basename().get_slice("_", f.get_basename().get_slice_count("_") - 1) in ["pelo", "mancha", "claro", "lenco"]:
				out.append(dir + f)
	return out


func _app(tags: Array) -> Control:
	_limpar()
	var app: Control = load("res://scenes/main.tscn").instantiate()
	app.profile_path = PROFILE
	app.settings_path = SETTINGS
	app.legacy_path = "user://test_loja_sem_legado.cfg"
	app.today_override = "2027-01-04"
	app.feature_check = func(t: String) -> bool: return tags.has(t)
	if tags.has("lancamento"):
		LevelLoader.launch_override = 1  # no aparelho, a feature vale para o app e para as fases
	(Engine.get_main_loop() as SceneTree).root.add_child(app)
	app.game.instant = true
	return app


func _fechar(app: Control) -> void:
	app.free()
	LevelLoader.launch_override = -1
	Kit.safe_insets = Vector4.ZERO
	_limpar()


# ------------------------------------------------------------------ energia (PROGRESSAO §19.14)

func test_modo_infinito_e_livre_na_versao_da_loja() -> void:
	var app := _app(["lancamento"])
	app.profile.stars[app.chapter_last_ids()[1]] = 3
	app.profile.energy = 0
	app.profile.energy_anchor = app.now()
	app.home.refresh()
	eq(app.home.infinite_label.text, "Fase 1 de %d" % Infinite.total(), "a linha diz a fase, não a energia")
	app.open_infinite()
	eq(app.current, "game", "entra com energia 0")
	ok(not app.home.energy_panel.visible, "sem o painel de energia")
	eq(app.profile.energy, 0, "nada gasto")
	_fechar(app)


func test_fora_da_loja_a_energia_continua() -> void:
	var app := _app([])
	app.profile.stars[app.chapter_last_ids()[1]] = 3
	app.profile.energy = 0
	app.profile.energy_anchor = app.now()
	app.home.refresh()
	ok(app.home.infinite_label.text.begins_with("Energia 0/5"), "linha de energia")
	app.open_infinite()
	ok(app.home.energy_panel.visible, "painel Sem energia")
	_fechar(app)


# ------------------------------------------------------------------ dados do teste

func test_versao_da_loja_nao_registra_telemetria() -> void:
	for caso in [[["lancamento"], false], [["lancamento", "teste_humano"], true], [[], true]]:
		var app := _app(caso[0])
		eq(app.telemetry_visible(), caso[1], "cartão com %s" % str(caso[0]))
		eq(app.telemetry.enabled, caso[1], "registro com %s" % str(caso[0]))
		app.play_level(app.chapter_range(1)[0])
		eq(FileAccess.file_exists(TELEMETRY), caso[1], "arquivo com %s" % str(caso[0]))
		_fechar(app)


# ------------------------------------------------------------------ compartilhar (DESAFIO §3.4)

func test_compartilhar_abre_a_folha_com_o_texto_salvo() -> void:
	var app := _app(["android", "lancamento"])
	var got: Array = []
	app.share_handler = func(t: String) -> bool:
		got.append(t)
		return true
	eq(app.game.copy_btn.text, "Compartilhar", "botão no Android")
	app.profile.daily["2027-01-04"] = {"won": true, "stars": 3, "combo": 2, "text": "texto do dia"}
	app.open_daily()
	var antes: String = app.game.overlay_text.text
	app.game.copy_daily()
	eq(got, ["texto do dia"], "manda o texto salvo")
	eq(app.game.overlay_text.text, antes, "a folha abriu: sem o aviso de copiado")
	app.share_handler = func(_t: String) -> bool: return false
	app.game.copy_daily()
	ok(app.game.overlay_text.text.ends_with("Resultado copiado!"), "sem folha, avisa que copiou")
	_fechar(app)


func test_fora_do_android_so_copia() -> void:
	var app := _app([])
	eq(app.game.copy_btn.text, "Copiar resultado", "botão no PC")
	eq(Share.send("x"), false, "sem a ponte do Android não faz nada")
	_fechar(app)


func test_compartilhar_nao_usa_rede_nem_endereco() -> void:
	var txt := FileAccess.get_file_as_string("res://scripts/ui/share.gd")
	for t in ["http", "URL", "Uri", "Socket", "openConnection", "EMAIL"]:
		ok(not txt.contains(t), "share.gd não usa %s" % t)
	ok(txt.contains("android.intent.action.SEND"), "só a folha de compartilhar")


# ------------------------------------------------------------------ recorte da câmera (CARTOES §13)

func test_recorte_em_px_logicos_e_com_teto() -> void:
	var win := Vector2(1080, 2400)
	var logical := Vector2(720, 1600)
	eq(Kit.insets_from(win, Rect2(0, 90, 1080, 2250), logical), Vector4(0, 60, 0, 40), "câmera em cima e barra embaixo")
	eq(Kit.insets_from(win, Rect2(0, 0, 1080, 2400), logical), Vector4.ZERO, "sem recorte")
	eq(Kit.insets_from(win, Rect2(), logical), Vector4.ZERO, "sem resposta do sistema")
	eq(Kit.insets_from(Vector2.ZERO, Rect2(0, 0, 10, 10), logical), Vector4.ZERO, "janela ainda não existe")
	eq(Kit.insets_from(win, Rect2(0, 1200, 1080, 1200), logical).y, 128.0, "valor absurdo é cortado em 8%")


func test_telas_descem_com_o_recorte_e_voltam() -> void:
	var app := _app([])
	var margins: Array = app.find_children("*", "MarginContainer", true, false).filter(func(n): return n.has_meta("safe_frame"))
	ok(margins.size() >= 7, "todas as telas usam a margem segura (%d)" % margins.size())
	var som: float = app.home.sound_btn.offset_top
	Kit.safe_insets = Vector4(0, 60, 0, 40)
	Kit.apply_safe(app)
	for m: Control in margins:
		eq(m.get_theme_constant("margin_top"), 60 + Kit.SAFE_GAP, "cima")
		eq(m.get_theme_constant("margin_bottom"), 40 + Kit.SAFE_GAP, "baixo")
		eq(m.get_theme_constant("margin_left"), Kit.MARGIN, "lado sem recorte fica igual")
	eq(app.home.sound_btn.offset_top, som + 60 + Kit.SAFE_GAP - Kit.MARGIN, "botão de som desce junto")
	eq(app.home.sound_btn.offset_bottom - app.home.sound_btn.offset_top, 88.0, "mesma altura")
	Kit.safe_insets = Vector4.ZERO
	Kit.apply_safe(app)
	for m: Control in margins:
		eq(m.get_theme_constant("margin_top"), Kit.MARGIN, "volta ao normal")
	eq(app.home.sound_btn.offset_top, som, "som volta")
	_fechar(app)


# ------------------------------------------------------------------ Sobre o jogo

func test_sobre_tem_privacidade_e_licencas_e_o_voltar_fecha_o_texto_primeiro() -> void:
	var app := _app(["lancamento"])
	app.open_about()
	var about: Control = app.about_screen
	eq(about.version_label.text, "Versão 1.0.0", "versão")
	for par in [[about.privacy_btn, "não usa a internet"], [about.licenses_btn, "Godot Engine"]]:
		(par[0] as Button).pressed.emit()
		ok(about.reader.visible, "abriu")
		ok(about.reader_text.text.contains(par[1]), "texto certo: %s" % par[1])
		app.go_back()
		ok(not about.reader.visible and app.current == "about", "Voltar fecha o texto e fica na tela")
	app.go_back()
	eq(app.current, "home", "o segundo Voltar sai")
	for t in ["Baloo 2", "Nunito", "DejaVu", "FreeType"]:
		ok(Legal.licenses().contains(t), "licença de %s" % t)
	_fechar(app)


func test_politica_publicada_diz_o_mesmo_que_a_do_jogo() -> void:
	var html := FileAccess.get_file_as_string("res://docs/loja/politica_privacidade.html")
	for linha in Legal.PRIVACY.split("\n", false):
		ok(html.contains(linha), "falta na página: %s" % linha.left(60))


# ------------------------------------------------------------------ cartas prontas

func test_mascaras_e_medidas_das_cartas_estao_em_dia() -> void:
	var rects := CardData.baked_rects()
	for gid: String in ["caramelo", "boto", "curupira"]:
		var layers := CardData.resolve_layers(gid, CardData.entry_of(gid))
		var alpha := int(preload("res://scripts/ui/guardian_card_guardians.gd").geometry(gid)["pose_alpha"])
		var pose := str(layers["pose_carta"])
		var img := Image.load_from_file(ProjectSettings.globalize_path(pose))
		eq(rects.get("%s:%d" % [pose, alpha]), Card.compute_used_rect(img, alpha), "medida de %s" % gid)
		var frame := str(layers["moldura"])
		var baked := Image.load_from_file(ProjectSettings.globalize_path(Card.mask_path(frame)))
		baked.convert(Image.FORMAT_RGBA8)
		var fresh := Card.compute_mask(Image.load_from_file(ProjectSettings.globalize_path(frame)))
		ok(baked.get_data() == fresh.get_data(), "máscara de %s igual à calculada" % gid)


# ------------------------------------------------------------------ compras (PROGRESSAO §15.8)

class LojaFalsa extends PurchaseProvider:
	var ids: Array = []

	func is_available() -> bool:
		return true

	func restore(on_done: Callable) -> void:
		on_done.call(ids)

	func price_label(_gid: String) -> String:
		return "US$ 0.99"

	func is_test() -> bool:
		return false


func test_compra_ja_feita_volta_ao_reinstalar_e_nunca_e_tirada() -> void:
	var app := _app([])
	ok(not bool(app.profile.guardians["curupira"]["unlocked"]), "perfil novo: emprestado")
	var loja := LojaFalsa.new()
	app.purchase_provider = loja
	app.open_guardians()
	app.guardians_screen.open_card("curupira")
	eq(app.guardians_screen._lent_text("curupira"), "Emprestado nas fases · US$ 0.99", "preço da loja, sem 'teste'")
	app._on_purchases_restored(["curupira", "saci", "nao_existe"])
	ok(bool(app.profile.guardians["curupira"]["unlocked"]), "Curupira devolvido")
	ok(not bool(app.profile.guardians["saci"]["unlocked"]), "guardião que não se vende não é liberado")
	eq(Profile.load_from(PROFILE, [], "")["profile"].guardians["curupira"]["unlocked"], true, "salvo")
	app._on_purchases_restored([])
	ok(bool(app.profile.guardians["curupira"]["unlocked"]), "resposta vazia não tira")
	_fechar(app)


func test_versao_da_loja_nao_vende_nada() -> void:
	var app := _app(["lancamento", "android"])
	ok(not app.purchase_provider.is_available() and not app.ad_provider.is_available(), "sem compra e sem anúncio")
	ok(not app.home.shop_btn.visible and not app.home.pass_btn.visible, "sem os botões Loja e Passe")
	app.open_guardians()
	app.guardians_screen.open_card("curupira")
	eq(app.guardians_screen._lent_text("curupira"), "Emprestado nas fases", "sem preço")
	for b: Button in app.guardians_screen.card_actions.get_children():
		ok(b.disabled, "nenhum botão de comprar")
	_fechar(app)


# ------------------------------------------------------------------ exportação

func test_presets_de_teste_e_da_loja() -> void:
	var cf := ConfigFile.new()
	eq(cf.load("res://export_presets.cfg"), OK, "lê os presets")
	eq(cf.get_value("preset.0", "custom_features"), "lancamento,teste_humano", "teste")
	eq(cf.get_value("preset.1", "name"), "Play Store", "loja")
	eq(cf.get_value("preset.1", "custom_features"), "lancamento", "a loja não leva teste_humano")
	var o := "preset.1.options"
	eq(cf.get_value(o, "package/unique_name"), "com.gamedevm.caramelo", "identificador")
	eq(cf.get_value(o, "user_data_backup/allow"), true, "backup do Android ligado")
	eq(cf.get_value(o, "permissions/internet"), false, "sem internet")
	eq(cf.get_value(o, "architectures/arm64-v8a"), true, "64 bits")
	eq(cf.get_value(o, "version/name"), ProjectSettings.get_setting("application/config/version"), "mesma versão do jogo")
	for k in ["launcher_icons/main_192x192", "launcher_icons/adaptive_foreground_432x432", "launcher_icons/adaptive_background_432x432"]:
		ok(FileAccess.file_exists(cf.get_value(o, k)), k)
	for p in ["preset.0", "preset.1"]:
		for item in str(cf.get_value(p, "exclude_filter")).split(","):
			for gid in Economy.GUARDIAN_ORDER:
				if not Economy.LAUNCH_HIDDEN.has(gid):
					ok(not item.contains("/%s/*" % gid), "%s não tira a arte de %s" % [p, gid])
		for item in ["data/levels/convidados/*", "data/loja.json", "data/temporadas.json", "data/enfeites.json"] + coat_files():
			ok(str(cf.get_value(p, "exclude_filter")).split(",").has(item), "%s: a demo não leva %s" % [p, item])
	eq(cf.get_value("preset.2", "name"), "Completo", "jogo completo")
	eq(cf.get_value("preset.2", "custom_features"), "completo,compra_teste", "completo sem 'lancamento' e com compra de teste")
	eq(cf.get_value("preset.2.options", "package/unique_name"), "com.gamedevm.caramelo.completo", "instala ao lado da demo")
	for item in str(cf.get_value("preset.2", "exclude_filter")).split(","):
		ok(not item.begins_with("data/l") or item.contains("_candidatas"), "o completo leva as fases e a loja: %s" % item)
		for gid in Economy.ROSTER:
			ok(not item.contains("/%s/*" % gid), "o completo não tira a arte de %s" % gid)
	var txt := FileAccess.get_file_as_string("res://export_presets.cfg")
	ok(not txt.contains("keystore/release_password=\"") or txt.contains("keystore/release_password=\"\""), "sem senha no arquivo")
