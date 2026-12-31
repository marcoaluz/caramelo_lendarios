extends "res://tests/base_test.gd"
## P29: tela inicial nova e interface com o kit de arte (docs/PROMPTS.md "P29").
## Só interface. Os testes não olham cor, margem nem posição: o visual ainda será revisado.
##
## ====================================================================================
## CONTRATO PARA O DEV
##
## 1) data/arte.json ganha a seção "ui": {id do art/manifesto.json: {"arquivo": "res://..."}}
##    com exatamente os ids de PACK_IDS (a moldura usa uma variação aprovada).
##
## 2) scripts/ui/art_catalog.gd
##    func has_ui_pack() -> bool        // todos os ids de PACK_IDS presentes E arquivos existem
##    func ui_path(id: String) -> String   // "" se o id não existe OU o pacote está incompleto
##
## 3) scripts/ui/ui_kit.gd (estado estático; main chama set_art ao subir e ao mudar o ajuste)
##    static func set_art(on: bool, catalog_path := "res://data/arte.json") -> void
##    static func art_on() -> bool      // on E has_ui_pack()
##    static func stylebox(kind: String) -> StyleBoxTexture   // null sem arte; kind:
##        "primario", "pressionado", "secundario", "perigo", "redondo", "painel",
##        "barra_mao", "slot"
##    static func texture(id: String) -> Texture2D            // null sem arte; id do manifesto
##    Com arte: todo Button das telas tem StyleBoxTexture em "normal"; PanelContainer do
##    resultado também; ícones vão em Button.icon.
##
## 4) scripts/main.gd (trocáveis antes de entrar na árvore, como profile_path)
##    var art_catalog_path: String          // padrão "res://data/arte.json"
##    var feature_check: Callable           // padrão OS.has_feature
##    var quit_handler: Callable            // padrão: fecha o jogo (get_tree().quit)
##    var about_screen: Control; func open_about()   // tela "about"; go_back -> "home"
##    Ligar/desligar "Arte" em Configurações vale na hora, sem reiniciar.
##
## 5) scripts/ui/home_screen.gd
##    Botões, nesta ordem na árvore: Jogar, Desafio do Dia, Modo Infinito, Guardiões,
##    Configurações, Sobre o jogo, Sair e, por último, o de som (8º).
##    var sound_btn: Button   // com arte: text "" e icon icone_som; sem arte: tem texto
##    var quit_btn: Button    // "Sair"; invisível se feature_check("ios") ou ("web")
##    Com arte: TextureRect com fundo_menu e outro com logo_titulo_v3.
##
## 6) project.godot: application/config/version (usada pela tela Sobre o jogo).
## ====================================================================================

const CATALOG_SCRIPT := "res://scripts/ui/art_catalog.gd"
const KIT_SCRIPT := "res://scripts/ui/ui_kit.gd"
const CATALOG := "res://data/arte.json"
const MANIFEST := "res://art/manifesto.json"
const SettingsScript = preload("res://scripts/ui/settings.gd")
const UiDriver = preload("res://tools/ui_driver.gd")
const ChapterArt = preload("res://scripts/ui/chapter_art.gd")

const PROFILE := "user://teste_interface_perfil.cfg"
const SETTINGS := "user://teste_interface_ajustes.cfg"
const LEGACY := "user://teste_interface_sem_legado.cfg"
const TEMP_CATALOG := "user://teste_interface_catalogo.json"
const DAY := "2027-01-04"
const UNFINISHED := "o teste não chegou ao fim (erro de execução)"

const PACK_IDS := [
	"fundo_menu", "logo_titulo_v3", "moldura_tabuleiro_v3",
	"ui_botao_primario", "ui_botao_secundario", "ui_botao_perigo", "ui_botao_redondo",
	"ui_painel", "ui_barra_mao", "ui_slot_guardiao", "ui_badge_ordem",
	"ui_estrela_cheia", "ui_estrela_vazia", "ui_cadeado",
	"icone_moeda", "icone_fragmento", "icone_dica", "icone_config", "icone_som",
	"icone_musica", "icone_voltar", "icone_fechar", "icone_compartilhar",
	"icone_calendario", "icone_video_anuncio", "icone_check", "icone_tentar_de_novo",
	"icone_velocidade",
]
## P51 (CARTOES 9.14, P51-12): perfil novo, desktop, loja desligada. O Caramelo, as 3 cartas e o
## som não têm texto; o último é o som (texto só sem arte).
const HOME_TEXTS := ["", "Continuar", "Desafio do Dia", "Modo Infinito", "Missões (1)", "Convidados", "", "", "",
	"Configurações", "Sobre o jogo", "Sair", "Jogar", "Guardiões", "Loja", "Passe", ""]


# ------------------------------------------------------------------ apoio
# `_begin`/`_end` impedem que um erro de execução no meio do teste conte como "ok".

func _begin() -> void:
	erros.append(UNFINISHED)


func _end() -> void:
	erros.erase(UNFINISHED)


func _clean() -> void:
	for f in [PROFILE, SETTINGS, TEMP_CATALOG]:
		if FileAccess.file_exists(f):
			DirAccess.remove_absolute(f)


## `art`: valor do ajuste "Arte" gravado antes de o jogo subir. `props`: variáveis do main.
func _app(art: bool = true, props: Dictionary = {}) -> Control:
	for f in [PROFILE, SETTINGS]:
		if FileAccess.file_exists(f):
			DirAccess.remove_absolute(f)
	var s: RefCounted = SettingsScript.new()
	s.set("arte", art)
	s.call("save_to", SETTINGS)
	var app: Control = load("res://scenes/main.tscn").instantiate()
	app.profile_path = PROFILE
	app.legacy_path = LEGACY
	app.settings_path = SETTINGS
	app.today_override = DAY
	for k in props:
		ok(k in app, "main.gd sem a variável " + k)
		if k in app:
			app.set(k, props[k])
	var tree: SceneTree = Engine.get_main_loop()
	tree.root.add_child(app)
	app.game.instant = true
	return app


func _close(app: Control) -> void:
	app.get_parent().remove_child(app)
	app.free()
	Engine.time_scale = 1.0
	var sfx := _sfx()
	if sfx != null:
		sfx.set("muted", false)
	_clean()


func _sfx() -> Node:
	var tree: SceneTree = Engine.get_main_loop()
	return tree.root.get_node_or_null("Sfx")


func _kit() -> GDScript:
	var s: GDScript = load(KIT_SCRIPT)
	var probe: RefCounted = s.new()
	for m in ["set_art", "art_on", "stylebox", "texture"]:
		if not probe.has_method(m):
			ok(false, "ui_kit.gd sem " + m + "()")
			return null
	return s


func _catalog(path: String = CATALOG) -> RefCounted:
	var s: GDScript = load(CATALOG_SCRIPT)
	var c: RefCounted = s.call("load_from", path)
	if not c.has_method("has_ui_pack") or not c.has_method("ui_path"):
		ok(false, "art_catalog.gd sem has_ui_pack()/ui_path()")
		return null
	return c


func _raw_ui() -> Dictionary:
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(CATALOG))
	var d: Dictionary = parsed
	var ui: Dictionary = d.get("ui", {})
	ok(not ui.is_empty(), "data/arte.json sem a seção \"ui\"")
	return ui


## Cópia do catálogo com um item do pacote trocado ("" = item removido).
func _broken_catalog(id: String, new_path: String) -> String:
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(CATALOG))
	var d: Dictionary = parsed
	var ui: Dictionary = d.get("ui", {})
	if new_path == "":
		ui.erase(id)
	else:
		ui[id] = {"arquivo": new_path}
	d["ui"] = ui
	var f := FileAccess.open(TEMP_CATALOG, FileAccess.WRITE)
	f.store_string(JSON.stringify(d))
	f.close()
	return TEMP_CATALOG


func _manifest_items(node: Variant, out: Dictionary) -> void:
	if node is Dictionary:
		var d: Dictionary = node
		if d.has("id") and d.has("destino"):
			out[str(d["id"])] = d
		for k in d:
			_manifest_items(d[k], out)
	elif node is Array:
		for v in node:
			_manifest_items(v, out)


## Todos os nós abaixo de `root` (inclusive), ignorando os que serão apagados.
func _nodes(root: Node, out: Array = []) -> Array:
	if root.is_queued_for_deletion():
		return out
	out.append(root)
	for c in root.get_children():
		_nodes(c, out)
	return out


func _buttons(root: Node) -> Array:
	return _nodes(root).filter(func(n): return n is Button and (n as Button).is_visible_in_tree())


func _button(root: Node, text: String) -> Button:
	for b in _buttons(root):
		if b.text == text:
			return b
	ok(false, "botão '%s' não achado (há %s)" % [text, str(_buttons(root).map(func(x): return x.text))])
	return null


func _texts(root: Node) -> String:
	var out := PackedStringArray()
	for n in _nodes(root):
		if n is Label:
			out.append((n as Label).text)
		elif n is RichTextLabel:
			out.append((n as RichTextLabel).get_parsed_text())
		elif n is Button:
			out.append((n as Button).text)
	return "\n".join(out)


func _texture_paths(root: Node) -> Array:
	return _nodes(root).filter(func(n): return n is TextureRect and n.texture != null) \
		.map(func(n): return n.texture.resource_path)


func _icon_path(b: Button) -> String:
	return b.icon.resource_path if b != null and b.icon != null else ""


func _pack_file(id: String) -> String:
	var ui := _raw_ui()
	var e: Dictionary = ui.get(id, {})
	return str(e.get("arquivo", "falta:" + id))


## Visual de hoje: nenhum botão ou painel com textura, nenhum ícone, nada do kit na tela.
func _expect_plain(app: Control, where: String) -> void:
	var scr: Control = app.screens[app.current]
	for b in _buttons(scr):
		ok(not b.get_theme_stylebox("normal") is StyleBoxTexture, "%s: botão '%s' com textura" % [where, b.text])
		ok(b.icon == null, "%s: botão '%s' com ícone" % [where, b.text])
	for n in _nodes(scr):
		if n is PanelContainer:
			ok(not (n as PanelContainer).get_theme_stylebox("panel") is StyleBoxTexture, where + ": painel com textura")
	for p in _texture_paths(scr):
		ok(not (p.begins_with("res://assets/ui/") or p.ends_with("fundo_menu.png")), "%s: imagem do kit %s" % [where, p])


## Todo botão visível com textura e alvo de toque de pelo menos 72 px.
func _expect_textured(app: Control, where: String) -> void:
	var scr: Control = app.screens[app.current]
	var list := _buttons(scr)
	ok(not list.is_empty(), where + ": sem botões")
	for b in list:
		ok(b.get_theme_stylebox("normal") is StyleBoxTexture, "%s: botão '%s' sem textura" % [where, b.text])
		var min_size: Vector2 = b.get_combined_minimum_size()
		ok(min_size.x >= 72.0 and min_size.y >= 72.0, "%s: botão '%s' com alvo %s" % [where, b.text, str(min_size)])


## Abre cada tela pela navegação real, chama `check` nela e volta.
func _tour(app: Control, check: Callable) -> void:
	app.set_mode("teste")
	app.open_home()
	check.call(app, "Início")
	app.open_chapters()
	eq(app.current, "trail", "Trilha")
	check.call(app, "Trilha")
	app.open_levels(0)
	eq(app.current, "levels", "Fases")
	check.call(app, "Fases")
	app.play_level(0)
	eq(app.current, "game", "Jogo")
	check.call(app, "Jogo")
	app.go_back()
	eq(app.current, "levels", "Jogo -> Fases")
	app.go_back()
	eq(app.current, "trail", "Fases -> Trilha")
	app.go_back()
	eq(app.current, "home", "Trilha -> Início")
	app.open_guardians()
	eq(app.current, "guardians", "Guardiões")
	check.call(app, "Guardiões")
	app.go_back()
	eq(app.current, "home", "Guardiões -> Início")
	app.open_settings()
	eq(app.current, "settings", "Configurações")
	check.call(app, "Configurações")
	app.go_back()
	eq(app.current, "home", "Configurações -> Início")
	if app.has_method("open_about"):
		app.call("open_about")
		eq(app.current, "about", "Sobre o jogo")
		if app.current == "about":
			check.call(app, "Sobre o jogo")
		app.go_back()
		eq(app.current, "home", "Sobre -> Início")
	else:
		ok(false, "main.gd sem open_about()")
	app.open_daily()
	eq(app.current, "game", "Desafio")
	check.call(app, "Desafio")
	app.go_back()
	eq(app.current, "home", "Desafio -> Início")


# ------------------------------------------------------------------ catálogo

func test_catalogo_ui_tem_o_pacote_inteiro_com_ids_do_manifesto() -> void:
	_begin()
	var ui := _raw_ui()
	var ids: Array = ui.keys()
	ids.sort()
	var expected: Array = PACK_IDS.duplicate()
	expected.sort()
	eq(ids, expected, "ids do pacote ui")
	var items := {}
	_manifest_items(JSON.parse_string(FileAccess.get_file_as_string(MANIFEST)), items)
	for id in ui:
		ok(items.has(id), "id fora do manifesto: " + str(id))
		if not items.has(id):
			continue
		var item: Dictionary = items[id]
		var path: String = str(ui[id].get("arquivo", ""))
		ok(ResourceLoader.exists(path), "%s: arquivo não existe: %s" % [id, path])
		eq(str(item.get("status", "")), "aprovado", str(id) + ": aprovado no manifesto")
		var approved: Array = item.get("variacoes_aprovadas", [])
		ok(path == "res://" + str(item["destino"]) or approved.has(path.trim_prefix("res://")),
			"%s: %s não é o destino nem uma variação aprovada" % [id, path])
	_end()


func test_pacote_completo_responde_o_caminho_de_cada_item() -> void:
	_begin()
	var cat := _catalog()
	if cat != null:
		eq(cat.call("has_ui_pack"), true, "pacote completo")
		for id in PACK_IDS:
			eq(str(cat.call("ui_path", id)), _pack_file(id), id + ": caminho")
		eq(str(cat.call("ui_path", "nada")), "", "id desconhecido")
	_end()


func test_um_arquivo_faltando_derruba_o_pacote_inteiro() -> void:
	_begin()
	for missing in [["icone_velocidade", "res://assets/ui/icones/nao_existe.png"], ["ui_cadeado", ""]]:
		var cat := _catalog(_broken_catalog(missing[0], missing[1]))
		if cat != null:
			eq(cat.call("has_ui_pack"), false, "sem " + str(missing[0]))
			eq(str(cat.call("ui_path", "ui_botao_primario")), "", "os outros itens também saem")
			eq(str(cat.call("ui_path", "fundo_menu")), "", "fundo do menu também sai")
	_clean()
	_end()


func test_icone_da_loja_nao_e_referenciado() -> void:
	_begin()
	var files: Array = [CATALOG, "res://project.godot"]
	var dirs: Array = ["res://scripts", "res://scenes"]
	while not dirs.is_empty():
		var dir: String = dirs.pop_back()
		for f in DirAccess.get_files_at(dir):
			if f.ends_with(".gd") or f.ends_with(".tscn") or f.ends_with(".tres"):
				files.append(dir.path_join(f))
		for d in DirAccess.get_directories_at(dir):
			dirs.append(dir.path_join(d))
	for path in files:
		var src := FileAccess.get_file_as_string(path)
		ok(not src.contains("icone_loja") and not src.contains("icones/loja"), path + " cita a loja")
	ok(not _raw_ui().is_empty(), "o pacote ui precisa existir para o teste valer")
	_end()


func test_icone_do_app_e_o_v3_e_existe() -> void:
	_begin()
	var path: String = str(ProjectSettings.get_setting("application/config/icon", ""))
	eq(path, "res://assets/ui/icone_app_v3.png", "ícone do app")
	ok(ResourceLoader.exists(path), "arquivo do ícone existe")
	_end()


# ------------------------------------------------------------------ ui_kit

func test_kit_com_arte_da_9_slice_e_texturas_do_pacote() -> void:
	_begin()
	var kit := _kit()
	if kit != null:
		kit.call("set_art", true)
		eq(kit.call("art_on"), true, "arte ligada com pacote completo")
		var files := {"primario": "ui_botao_primario", "secundario": "ui_botao_secundario",
			"perigo": "ui_botao_perigo", "redondo": "ui_botao_redondo", "painel": "ui_painel",
			"barra_mao": "ui_barra_mao", "slot": "ui_slot_guardiao"}
		for kind in files:
			var sb: Variant = kit.call("stylebox", kind)
			ok(sb is StyleBoxTexture and sb.texture != null, str(kind) + ": StyleBoxTexture")
			if sb is StyleBoxTexture and sb.texture != null:
				eq(sb.texture.resource_path, _pack_file(files[kind]), str(kind) + ": textura")
		for kind in ["primario", "secundario", "perigo", "painel", "barra_mao"]:
			var sb: Variant = kit.call("stylebox", kind)
			if sb is StyleBoxTexture:
				for side in [SIDE_LEFT, SIDE_TOP, SIDE_RIGHT, SIDE_BOTTOM]:
					ok(sb.get_texture_margin(side) > 0.0, "%s: sem 9-slice no lado %d" % [kind, side])
		ok(kit.call("stylebox", "pressionado") is StyleBoxTexture, "pressionado")
		for id in PACK_IDS:
			if not (id.begins_with("icone_") or id in ["ui_badge_ordem", "ui_estrela_cheia", "ui_estrela_vazia", "ui_cadeado"]):
				continue
			var tex: Variant = kit.call("texture", id)
			ok(tex is Texture2D, id + ": textura")
			if tex is Texture2D:
				eq(tex.resource_path, _pack_file(id), id + ": arquivo")
	_end()


func test_kit_sem_arte_ou_pacote_incompleto_nao_entrega_nada() -> void:
	_begin()
	var kit := _kit()
	if kit != null:
		for mode in ["desligada", "incompleto"]:
			if mode == "desligada":
				kit.call("set_art", false)
			else:
				kit.call("set_art", true, _broken_catalog("icone_check", "res://assets/ui/icones/nao_existe.png"))
			eq(kit.call("art_on"), false, mode + ": art_on")
			for kind in ["primario", "pressionado", "secundario", "perigo", "redondo", "painel", "barra_mao", "slot"]:
				ok(kit.call("stylebox", kind) == null, "%s: stylebox %s" % [mode, kind])
			for id in ["icone_dica", "ui_cadeado", "ui_estrela_cheia"]:
				ok(kit.call("texture", id) == null, "%s: textura %s" % [mode, id])
		kit.call("set_art", true)
	_clean()
	_end()


# ------------------------------------------------------------------ tela inicial

func test_inicio_tem_os_8_botoes_na_ordem_nos_dois_modos() -> void:
	_begin()
	for art in [true, false]:
		var app := _app(art)
		var list := _buttons(app.home)
		var n := HOME_TEXTS.size()
		eq(list.size(), n, "arte=%s: %d botões" % [art, n])
		eq(list.slice(0, n - 1).map(func(b): return b.text), HOME_TEXTS.slice(0, n - 1), "arte=%s: ordem" % art)
		var snd: Variant = app.home.get("sound_btn")
		ok(snd is Button and list.size() == n and list[n - 1] == snd, "arte=%s: o último é o de som" % art)
		if snd is Button:
			eq((snd as Button).text == "", art, "arte=%s: som é ícone com arte, texto sem arte" % art)
		_close(app)
	_end()


func test_configuracoes_e_o_unico_nome_no_botao_e_no_titulo() -> void:
	_begin()
	var app := _app()
	ok(not _texts(app.home).contains("Ajustes"), "Início ainda diz Ajustes")
	var b := _button(app.home, "Configurações")
	if b != null:
		b.pressed.emit()
		eq(app.current, "settings", "Configurações abre a tela")
		var titles := _nodes(app.settings_screen).filter(func(n): return n is Label and n.text == "Configurações")
		eq(titles.size(), 1, "título Configurações")
		ok(not _texts(app.settings_screen).contains("Ajustes"), "a tela ainda diz Ajustes")
	_close(app)
	_end()


func test_sair_aparece_no_desktop_e_fecha_o_jogo() -> void:
	_begin()
	var calls: Array = []
	var app := _app(true, {"quit_handler": func(): calls.append(true),
		"feature_check": func(_f: String) -> bool: return false})
	var quit: Variant = app.home.get("quit_btn")
	ok(quit is Button and (quit as Button).visible, "Sair visível")
	if quit is Button and "quit_handler" in app:
		eq((quit as Button).text, "Sair", "texto")
		(quit as Button).pressed.emit()
		eq(calls.size(), 1, "Sair pede para fechar o jogo")
	_close(app)
	_end()


func test_sair_fica_escondido_em_ios_e_web() -> void:
	_begin()
	for feature in ["ios", "web"]:
		for art in [true, false]:
			var app := _app(art, {"feature_check": func(f: String) -> bool: return f == feature})
			var quit: Variant = app.home.get("quit_btn")
			ok(quit is Button, "%s: quit_btn" % feature)
			if quit is Button:
				ok(not (quit as Button).visible, "%s (arte=%s): Sair escondido" % [feature, art])
				ok(_buttons(app.home).all(func(b): return b.text != "Sair"), feature + ": nenhum Sair na tela")
			_close(app)
	_end()


func test_sobre_o_jogo_mostra_nome_versao_do_projeto_e_creditos() -> void:
	_begin()
	var key := "application/config/version"
	var real: String = str(ProjectSettings.get_setting(key, ""))
	ok(real != "", "project.godot sem " + key)
	ProjectSettings.set_setting(key, "9.8.7-teste")
	var app := _app()
	var b := _button(app.home, "Sobre o jogo")
	if b != null:
		b.pressed.emit()
		eq(app.current, "about", "abre Sobre o jogo")
		if app.current == "about":
			var text := _texts(app.screens["about"])
			ok(text.contains("9.8.7-teste"), "mostra a versão do projeto")
			ok(text.replace("\n", " ").contains("Caramelo e os Lendários"), "mostra o nome")
			ok(text.to_lower().contains("crédito"), "mostra os créditos")
			var back := _button(app.screens["about"], "Voltar")
			if back != null:
				back.pressed.emit()
				eq(app.current, "home", "Voltar -> Início")
	_close(app)
	ProjectSettings.set_setting(key, real if real != "" else null)
	_end()


func test_botao_de_som_alterna_o_mudo_e_salva() -> void:
	_begin()
	for art in [true, false]:
		var app := _app(art)
		var snd: Variant = app.home.get("sound_btn")
		ok(snd is Button, "arte=%s: sound_btn" % art)
		if snd is Button:
			for muted in [true, false]:
				(app.home.get("sound_btn") as Button).pressed.emit()
				eq(app.settings.mudo, muted, "arte=%s: ajuste mudo" % art)
				eq(SettingsScript.load_from(SETTINGS).get("mudo"), muted, "arte=%s: mudo salvo" % art)
				var sfx := _sfx()
				if sfx != null:
					eq(sfx.get("muted"), muted, "arte=%s: Sfx" % art)
				eq(app.current, "home", "continua no Início")
		_close(app)
	_end()


# ------------------------------------------------------------------ os dois modos

func test_arte_ligada_navega_por_todas_as_telas_com_botoes_de_72px() -> void:
	_begin()
	var app := _app(true)
	_tour(app, _expect_textured)
	_close(app)
	_end()


func test_arte_ligada_poe_fundo_logo_e_pressionado_na_inicio() -> void:
	_begin()
	var app := _app(true)
	var paths := _texture_paths(app.home)
	ok(paths.has(_pack_file("fundo_menu")), "fundo do menu")
	ok(paths.has(_pack_file("logo_titulo_v3")), "logo")
	for b in _buttons(app.home):
		ok(b.get_theme_stylebox("pressed") is StyleBoxTexture, "'%s': pressionado" % b.text)
	_close(app)
	_end()


func test_arte_desligada_mantem_as_telas_de_hoje_e_navega() -> void:
	_begin()
	var app := _app(false)
	ok(_texts(app.home).contains("Caramelo\ne os Lendários"), "título em texto, como hoje")
	_tour(app, _expect_plain)
	_close(app)
	_end()


func test_pacote_incompleto_volta_a_interface_atual_inteira() -> void:
	_begin()
	var path := _broken_catalog("icone_musica", "res://assets/ui/icones/nao_existe.png")
	var app := _app(true, {"art_catalog_path": path})
	ok(app.settings.arte, "o ajuste continua ligado; quem manda é o pacote")
	ok(_texts(app.home).contains("Caramelo\ne os Lendários"), "título em texto")
	_tour(app, _expect_plain)
	_close(app)
	_end()


func test_ligar_e_desligar_a_arte_vale_na_hora() -> void:
	_begin()
	var app := _app(true)
	for on in [false, true]:
		app.open_settings()
		var art_btn: Button = app.settings_screen.get("art_btn")
		art_btn.pressed.emit()
		eq(app.settings.arte, on, "ajuste")
		var check: Callable = _expect_textured if on else _expect_plain
		check.call(app, "Configurações arte=%s" % on)
		app.go_back()
		check.call(app, "Início arte=%s" % on)
		app.open_chapters()
		check.call(app, "Trilha arte=%s" % on)
		app.go_back()
	_close(app)
	_end()


## PROGRESSAO §21.2 e §23: o Treino fica no pé da trilha (depois dos capítulos); a vinheta de cada
## `book` continua com o personagem dele e agora só aparece na lista do Treino.
func test_capitulos_poe_o_treino_depois_dos_capitulos_com_e_sem_arte() -> void:
	_begin()
	for art in [true, false]:
		var app := _app(art)
		app.open_chapters()
		var shown: Array = app.trail.banner_labels.values()
		shown.append(app.trail.treino_btn)
		shown.sort_custom(func(a, b): return a.position.y > b.position.y)  # de baixo para cima
		var b: Dictionary = app.trail.banner_labels
		eq(shown, [app.trail.treino_btn, b[1], b[2], b[3]], "arte=%s: ordem na trilha" % art)
		eq((app.trail.treino_btn as Button).text.get_slice("\n", 0), "Treino", "arte=%s: o botão do pé é o Treino" % art)
		if art:
			var cat := _catalog()
			if cat != null:
				app.open_levels(0)
				var treino_actors: Array = _nodes(app.level_list.summary_box).filter(
					func(n): return n is TextureRect and n.texture is AtlasTexture) \
					.map(func(n): return n.texture.atlas.resource_path)
				eq(treino_actors, [str(cat.call("texture_path", "caramelo"))], "vinheta na lista do Treino")
				for pair in [[0, "caramelo"], [1, "saci"]]:
					var vignette: Control = ChapterArt.vignette(pair[0], 148.0)
					var actors: Array = _nodes(vignette).filter(
						func(n): return n is TextureRect and n.texture is AtlasTexture) \
						.map(func(n): return n.texture.atlas.resource_path)
					eq(actors, [str(cat.call("texture_path", pair[1]))], "vinheta do book %d" % pair[0])
					vignette.free()
		_close(app)
	_end()


func test_icones_nos_botoes_com_arte() -> void:
	_begin()
	var app := _app(true)
	app.set_mode("teste")
	eq(_icon_path(_button(app.home, "Configurações")), _pack_file("icone_config"), "Configurações")
	eq(_icon_path(_button(app.home, "Desafio do Dia")), _pack_file("icone_calendario"), "Desafio do Dia")
	eq(_icon_path(app.home.get("sound_btn") as Button), _pack_file("icone_som"), "som")
	app.open_settings()
	eq(_icon_path(_button(app.settings_screen, "Voltar")), _pack_file("icone_voltar"), "Voltar")
	app.play_level(0)
	var game: Control = app.game
	eq(_icon_path(game.hint_btn), _pack_file("icone_dica"), "Dica")
	eq(_icon_path(game.speed_btn), _pack_file("icone_velocidade"), "velocidade")
	eq(_icon_path(game.retry_btn), _pack_file("icone_tentar_de_novo"), "Tentar de novo")
	UiDriver.place(game, Rules.solve(game.level, 1)["example"])
	game.resolve()
	var panels := _nodes(game.overlay).filter(func(n): return n is PanelContainer)
	ok(not panels.is_empty(), "resultado tem painel")
	for p in panels:
		ok(p.get_theme_stylebox("panel") is StyleBoxTexture, "painel do resultado com textura")
	_expect_textured(app, "Resultado")
	app.open_daily()
	UiDriver.place(game, Rules.solve(game.level, 1)["example"])
	game.resolve()
	eq(_icon_path(_button(game.overlay, "Copiar resultado")), _pack_file("icone_compartilhar"), "compartilhar")
	_close(app)
	_end()
