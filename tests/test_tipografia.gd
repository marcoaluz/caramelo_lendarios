extends "res://tests/base_test.gd"
## P50 — Tipografia e textos do jogo (docs/ESTILO_ARTE.md §15; PROMPTS "## P50", Testes
## exigidos). Só estilo: nenhum texto, arte nova ou regra muda.
##
## Fontes: só as versões VARIÁVEIS estão em assets/fonts/ (Baloo2-Variable.ttf,
## Nunito-Variable.ttf) + o fallback DejaVuSans-Bold.ttf, então vale o plano B da §15.1
## (FontVariation com `wght`). O teste identifica cada fonte por família + peso (`_desc`), e
## aceita também os estáticos, se um dia entrarem.
##
## API nova acessada por nome (load/call) para o arquivo carregar antes do código existir:
##   scripts/ui/fonts.gd: title_font(), bold_font(), medium_font(), body_font(), note_font()
##     (static func; static var com o mesmo nome também é aceito)
##   scripts/ui/text_styles.gd: STYLES, GRADIENT_ON, apply(control, id), sync_gradient(label)
##   assets/shaders/title_gradient.gdshader
##   scripts/ui/event_fx.gd: FLOATER_LIGHTEN, floater_color(kind, gid), floater_size(kind, dmg)
##   scripts/board.gd: FLOATER_ENTER, FLOATER_LIFE, FLOATER_POP_FROM, FLOATER_HOP,
##     FLOATER_OUTLINE, static floater_scale(t) -> float
##   game_screen.gd: ficha da mão com arte tem `Placa` (PanelContainer) > `Nome` (Label)
##
## Medidas de tela: a janela raiz headless é redimensionada (720×1280 e 1080×2400 → lógico
## 720×1600) e o layout é forçado sem quadros (`_layout`: NOTIFICATION_SORT_CHILDREN de cima
## para baixo, várias passadas, reshaping dos Labels entre elas).

const UiDriver = preload("res://tools/ui_driver.gd")
const Guardians = preload("res://scripts/data/guardians.gd")
const EventFx = preload("res://scripts/ui/event_fx.gd")
const Kit = preload("res://scripts/ui/ui_kit.gd")
const UiTheme = preload("res://scripts/ui/ui_theme.gd")
const SimGame = preload("res://tests/fixtures/sim_game.gd")

const FONTS := "res://scripts/ui/fonts.gd"
const STYLES := "res://scripts/ui/text_styles.gd"
const BOARD := "res://scripts/board.gd"
const SHADER := "res://assets/shaders/title_gradient.gdshader"
const PROFILE := "user://teste_tipo_perfil.cfg"
const SETTINGS := "user://teste_tipo_ajustes.cfg"
const LEGACY := "user://teste_tipo_sem_legado.cfg"
const TELEMETRY := "user://teste_tipo_ajustes_telemetria.cfg"

const SEPIA := Color("#3A2A20")
const CREAM := Color(1.0, 0.97, 0.89)
const GOLD := Color(1.0, 0.86, 0.30)
const TOL := 0.01

## id do peso (§15.1) -> família:peso
const WEIGHTS := {
	"title_font": "Baloo2:800", "bold_font": "Baloo2:700", "medium_font": "Baloo2:500",
	"body_font": "Nunito:700", "note_font": "Nunito:400",
}
## Estáticos da §15.1 (se entrarem no lugar das variáveis).
const STATIC_FILES := {
	"Baloo2-ExtraBold.ttf": "Baloo2:800", "Baloo2-Bold.ttf": "Baloo2:700",
	"Baloo2-Medium.ttf": "Baloo2:500", "Nunito-Regular.ttf": "Nunito:400",
	"Nunito-Bold.ttf": "Nunito:700",
}
## Tabela 15.2: variação do tema -> [tipo base, família:peso]
const VARIATIONS := {
	"TitleLabel": ["Label", "Baloo2:800"], "GoldLabel": ["Label", "Baloo2:800"],
	"PanelTitle": ["Label", "Baloo2:800"], "CardTitle": ["Label", "Baloo2:800"],
	"Button": ["Button", "Baloo2:700"], "ChoiceButton": ["Button", "Baloo2:700"],
	"PrimaryButton": ["Button", "Baloo2:700"], "DangerButton": ["Button", "Baloo2:700"],
	"RoundButton": ["Button", "Baloo2:700"], "SlotButton": ["Button", "Baloo2:700"],
	"Label": ["Label", "Baloo2:500"], "MsgLabel": ["Label", "Baloo2:500"],
	"SoftLabel": ["Label", "Baloo2:500"], "WarnLabel": ["Label", "Baloo2:500"],
	"PanelText": ["Label", "Nunito:700"], "CardText": ["Label", "Nunito:700"],
	"PanelWarn": ["Label", "Nunito:700"], "CardNote": ["Label", "Nunito:400"],
}
const STYLE_IDS := ["title", "heading", "button", "plaque", "caption", "body", "body_warn",
	"note", "badge", "floater", "chain"]
## Tabela 15.4 (hex arredondado; o teste compara com lightened(0.35), tolerância 0,01).
const FLOATER_HEX := {
	"curupira": "#DE8B6A", "mula": "#EE9C6A", "caramelo": "#E6B47A", "cobra": "#6AB493",
	"et_varginha": "#DE7795", "boto": "#FFDAEB", "saci": "#E67777", "batatao": "#FFA46A",
	"boitata": "#FFC56A", "galafuz": "#A4DEF7", "iara": "#72D6D6", "lobisomem": "#A493B4",
	"mae_de_ouro": "#F7DE7A", "cuca": "#948BD5", "caipora": "#A4CE72", "boi_bumba": "#EB83C1",
}
const ACCENTS := ["Mãe-de-Ouro", "Batatão", "Caçador", "Iara: Lá-lá-lá!", "áàâãéêíóôõúç"]
const SYMBOLS := ["★", "☆", "✓", "↶"]

## Maiores casos reais da CARTOES §5.7.
const LONG_TITLE := "Faltou derrubar: Caçador de Drone (1 de vida)"
const LONG_BODY := ["Faltou 3 de vida no total.", "Caçador de Drone: o escudo segurou.",
	"Garimpeiro: levou 1 de 3.", "Grileiro: levou 0 de 2.", "", "Mude onde os guardiões ficam."]
const LONG_STEP := "12/34 · Garimpeiro levou 3 da Mula sem Cabeça."
const LONG_TURN := "Agora: 1 · Mula sem Cabeça"
const WARN := "Com evoluído: vale no máximo ★."
const SCREENS := [Vector2i(720, 1280), Vector2i(1080, 2400)]

## Mesmos hashes do P36/P37 (tests/test_derrota_clara.gd, tests/test_assinaturas.gd).
const DETERMINISM_SHA := "d84f1e26971ae7a5fb8405076281832064e5ab63af8e466d483c3d5593b7e41d"  # P67: só a c1-03 trocada (DECISOES 2026-12-21); antes: 82e0d953c21e8b8afcb6bcdb9336d8f1e271943585dade0b4421c1dbf5618c39
const GOLDEN := "res://tests/golden/prototipo.json"
const GOLDEN_SHA := "04ca1692848e5f4c2f369987da0f2911dba050cb4ae0a0606f43469579763a46"  # sem \r


# ---------------------------------------------------------------- helpers

func _script(path: String, what: String) -> GDScript:
	if not ResourceLoader.exists(path):
		ok(false, "%s não existe" % what)
		return null
	var s: GDScript = load(path)
	if s == null:
		ok(false, "%s não carregou" % what)
	return s


func _has_method(s: GDScript, name: String) -> bool:
	for m in s.get_script_method_list():
		if str(m["name"]) == name:
			return true
	return false


func _const(s: GDScript, name: String, what: String) -> Variant:
	var m: Dictionary = s.get_script_constant_map()
	if not m.has(name):
		ok(false, "%s sem a constante %s" % [what, name])
		return null
	return m[name]


## Fonte do peso `id` (§15.1): static func ou static var de fonts.gd.
func _font(id: String) -> Font:
	var s := _script(FONTS, "scripts/ui/fonts.gd")
	if s == null:
		return null
	var v: Variant = s.call(id) if _has_method(s, id) else s.get(id)
	if not (v is Font):
		ok(false, "fonts.gd: %s não devolve uma Font" % id)
		return null
	return v


func _family(f: Font) -> String:
	var n := f.get_font_name()
	if n.begins_with("Baloo"):
		return "Baloo2"
	if n.begins_with("Nunito"):
		return "Nunito"
	if n.begins_with("DejaVu"):
		return "DejaVu"
	return "outra(%s)" % n


## "Família:peso" de uma fonte (FontVariation com `wght` ou estático).
func _desc(f: Font) -> String:
	if f == null:
		return "<null>"
	if f is FontVariation:
		var fv: FontVariation = f
		var base: Font = fv.base_font
		if base == null:
			return "<FontVariation sem base>"
		var tag := TextServerManager.get_primary_interface().name_to_tag("wght")
		if fv.variation_opentype.has(tag):
			return "%s:%d" % [_desc(base).split(":")[0], int(fv.variation_opentype[tag])]
		return _desc(base)
	if f is FontFile:
		var file := f.resource_path.get_file()
		if STATIC_FILES.has(file):
			return STATIC_FILES[file]
		return "%s:%d" % [_family(f), f.get_font_weight()]
	return "outra(%s)" % f.get_class()


## true se a fonte é a padrão do Godot ou uma FontVariation sobre ela (em qualquer nível).
func _is_default(f: Font) -> bool:
	var cur: Font = f
	while cur != null:
		if cur == ThemeDB.fallback_font:
			return true
		if cur is FontVariation:
			cur = (cur as FontVariation).base_font
		else:
			return false
	return false


## A DejaVu Sans Bold está na cadeia de fallback (na fonte ou na base dela).
func _chain_has_dejavu(f: Font) -> bool:
	var cur: Font = f
	while cur != null:
		for fb in cur.fallbacks:
			if fb is Font and _family(fb as Font) == "DejaVu":
				return true
		if cur is FontVariation:
			cur = (cur as FontVariation).base_font
		else:
			return false
	return false


## event_fx.gd sem tipo estático: as funções novas são chamadas por nome.
func _fx() -> Variant:
	return load("res://scripts/ui/event_fx.gd")


func _near_color(a: Color, b: Color, msg: String) -> void:
	checks += 1
	if absf(a.r - b.r) > TOL or absf(a.g - b.g) > TOL or absf(a.b - b.b) > TOL or absf(a.a - b.a) > TOL:
		erros.append("%s (esperado %s, veio %s)" % [msg, str(b), str(a)])


func _clean() -> void:
	for f in [PROFILE, SETTINGS, TELEMETRY]:
		if FileAccess.file_exists(f):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(f))


func _app(art: bool, mode: String = "teste") -> Control:
	_clean()
	var app: Control = load("res://scenes/main.tscn").instantiate()
	app.profile_path = PROFILE
	app.legacy_path = LEGACY
	app.settings_path = SETTINGS
	var tree: SceneTree = Engine.get_main_loop()
	tree.root.add_child(app)
	app.game.instant = true
	app.settings.arte = art
	app.apply_art()
	app.set_mode(mode)
	return app


func _close(app: Control) -> void:
	app.get_parent().remove_child(app)
	app.free()
	Engine.time_scale = 1.0
	Kit.set_art(false)
	_clean()


func _sim(app: Control) -> Control:
	var sim: Control = SimGame.new()
	app.add_child(sim)
	sim.setup(app)
	sim.instant = false
	return sim


## Fase 6x6 de Mata; `inimigos` = [[tipo, x, y], ...]; `casas` = {Vector2i: "~"|"#"}.
func _lv(inimigos: Array, mao: Array, casas: Dictionary = {}) -> Dictionary:
	var mapa: Array = []
	for y in 6:
		var linha := ""
		for x in 6:
			linha += str(casas.get(Vector2i(x, y), "."))
		mapa.append(linha)
	var es: Array = []
	for e in inimigos:
		es.append({"type": e[0], "x": e[1], "y": e[2]})
	return {
		"id": "t-tipografia", "name": "teste", "hint": "teste", "book": 0, "number": 1, "n": 1,
		"map": mapa, "enemies": es, "hand": mao, "par": mao.size(), "period": "dia",
	}


## Derrota: o grileiro (2 de vida) leva o latido e sobra.
func _derrota() -> Dictionary:
	return {"lv": _lv([["grileiro", 3, 2]], ["caramelo"]), "pl": [g("caramelo", 0, 2, DIREITA)]}


## Vitória: o lenhador (1 de vida) cai no latido.
func _vitoria() -> Dictionary:
	return {"lv": _lv([["lenhador", 3, 2]], ["caramelo"]), "pl": [g("caramelo", 0, 2, DIREITA)]}


## Bateu: o grileiro leva o latido e é empurrado contra a pedra.
func _bateu() -> Dictionary:
	return {"lv": _lv([["grileiro", 4, 2]], ["caramelo"], {Vector2i(5, 2): "#"}), "pl": [g("caramelo", 0, 2, DIREITA)]}


## Fase 0 com escudo: o Influencer dá escudo ao grileiro antes de qualquer guardião.
func _escudo() -> Dictionary:
	return {"lv": _lv([["grileiro", 1, 1], ["influencer", 1, 0]], ["saci"]), "pl": [g("saci", 2, 2)]}


func _play(app: Control, c: Dictionary) -> Control:
	var game: Control = app.game
	game.level_index = 0
	game._show_level(c["lv"])
	app.call("_show", "game")
	UiDriver.place(game, c["pl"])
	eq(game.board.placements.size(), (c["pl"] as Array).size(), "todos posicionados")
	game.resolve()
	return game


## Layout sem quadros: reshaping dos Labels + NOTIFICATION_SORT_CHILDREN de cima para baixo.
func _layout(root: Node, passes: int = 8) -> void:
	for i in passes:
		_layout_pass(root)


func _layout_pass(n: Node) -> void:
	if n is Label:
		(n as Label).get_line_count()
		(n as Control).update_minimum_size()
	if n is Container:
		n.notification(Container.NOTIFICATION_SORT_CHILDREN)
	for c in n.get_children():
		_layout_pass(c)


func _set_screen(size: Vector2i) -> void:
	var tree: SceneTree = Engine.get_main_loop()
	tree.root.size = size


func _screen_h() -> float:
	var tree: SceneTree = Engine.get_main_loop()
	return tree.root.get_visible_rect().size.y


## Texto de uma linha só, sem corte nem reticências e dentro da largura lógica de 720.
func _one_line(lab: Label, text: String, tag: String) -> void:
	lab.text = text
	_layout(lab.get_tree().root, 4)
	eq(lab.get_line_count(), 1, "%s: '%s' em 1 linha" % [tag, text])
	eq(lab.get_visible_line_count(), lab.get_line_count(), "%s: todas as linhas visíveis" % tag)
	var f := lab.get_theme_font("font")
	var w := f.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, lab.get_theme_font_size("font_size")).x
	ok(w <= lab.size.x + 1.0, "%s: largura %.0f cabe em %.0f" % [tag, w, lab.size.x])
	var r := lab.get_global_rect()
	ok(r.position.x >= -0.5 and r.end.x <= 720.5, "%s: dentro dos 720 (%s)" % [tag, str(r)])
	ok(not lab.clip_text, "%s: sem clip_text" % tag)
	eq(lab.text_overrun_behavior, TextServer.OVERRUN_NO_TRIMMING, "%s: sem reticências" % tag)


func _panel_of(n: Node) -> Control:
	var cur := n.get_parent()
	while cur != null and not (cur is PanelContainer):
		cur = cur.get_parent()
	return cur


func _visible_buttons(root: Node, out: Array = []) -> Array:
	if root is Button and (root as Button).is_visible_in_tree():
		out.append(root)
	for ch in root.get_children():
		_visible_buttons(ch, out)
	return out


# ================================================================ 1. fontes (§15.1)

func test_fontes_carregam_e_nao_sao_a_padrao_do_godot() -> void:
	for id in WEIGHTS:
		var f := _font(id)
		if f == null:
			continue
		ok(not _is_default(f), "%s não é ThemeDB.fallback_font (nem FontVariation sobre ela)" % id)
		eq(_desc(f), WEIGHTS[id], "%s: família e peso da §15.1" % id)


func test_arquivos_das_fontes_licencas_e_creditos() -> void:
	for f in ["Baloo2-Variable.ttf", "Nunito-Variable.ttf", "DejaVuSans-Bold.ttf",
			"OFL-Baloo2.txt", "OFL-Nunito.txt", "LICENSE-DejaVu.txt"]:
		ok(FileAccess.file_exists("res://assets/fonts/" + f), "assets/fonts/%s existe" % f)
	for f in ["Baloo2-Variable.ttf", "Nunito-Variable.ttf", "DejaVuSans-Bold.ttf"]:
		var ff: FontFile = load("res://assets/fonts/" + f)
		ok(ff != null, "%s importada" % f)
		if ff != null:
			ok(not ff.multichannel_signed_distance_field, "%s: MSDF desligado" % f)
			ok(ff.allow_system_fallback, "%s: allow_system_fallback" % f)
	var cred := FileAccess.get_file_as_string("res://art/creditos.csv")
	for nome in ["Baloo 2", "Nunito", "DejaVu"]:
		ok(cred.contains(nome), "art/creditos.csv tem a linha da fonte %s" % nome)


func test_tabuleiro_tema_e_fichas_nao_usam_mais_a_fonte_padrao_engrossada() -> void:
	for path in ["res://scripts/ui/ui_theme.gd", "res://scripts/ui/token.gd",
			"res://scripts/ui/guardian_card_face.gd", "res://scripts/board.gd"]:
		var txt := FileAccess.get_file_as_string(path)
		ok(not txt.contains("variation_embolden"), "%s sem variation_embolden" % path)
		ok(not txt.contains("ThemeDB.fallback_font"), "%s sem ThemeDB.fallback_font" % path)
	var app := _app(true)
	eq(_desc(app.game.board.get("_font")), "Baloo2:800", "board._font = title_font")
	_close(app)


# ================================================================ 3. acentos e símbolos

func test_acentos_e_simbolos_renderizam_na_cadeia_de_fallback() -> void:
	for id in WEIGHTS:
		var f := _font(id)
		if f == null:
			continue
		ok(_chain_has_dejavu(f), "%s: DejaVuSans-Bold na cadeia de fallback" % id)
		for word in ACCENTS:
			for ch in word:
				ok(f.has_char(ch.unicode_at(0)), "%s: has_char('%s')" % [id, ch])
			ok(f.get_string_size(word, HORIZONTAL_ALIGNMENT_LEFT, -1, 24).x > 0.0, "%s: '%s' com largura" % [id, word])
		for sym in SYMBOLS:
			ok(f.has_char(sym.unicode_at(0)), "%s: has_char('%s') (com o fallback)" % [id, sym])
			ok(f.get_string_size(sym, HORIZONTAL_ALIGNMENT_LEFT, -1, 24).x > 0.0, "%s: '%s' com largura" % [id, sym])
		ok(f.get_string_size("12 de 30 ★", HORIZONTAL_ALIGNMENT_LEFT, -1, 24).x > 0.0, "%s: '12 de 30 ★'" % id)


# ================================================================ 2. estilos no tema (§15.2)

func _check_variations(art: bool) -> void:
	Kit.set_art(art)
	var th: Theme = UiTheme.build()
	var tag := "com arte" if art else "sem arte"
	for type in VARIATIONS:
		var row: Array = VARIATIONS[type]
		var c: Control = Button.new() if row[0] == "Button" else Label.new()
		c.theme = th
		if type != row[0]:
			if art:  # sem arte o tema liso não declara todas (a fonte vem do tipo base)
				ok(th.get_type_variation_base(type) != &"", "%s: variação %s existe no tema" % [tag, type])
			c.theme_type_variation = type
		c.notification(Control.NOTIFICATION_THEME_CHANGED)  # fora da árvore o cache não se renova sozinho
		eq(_desc(c.get_theme_font("font")), row[1], "%s: fonte de %s" % [tag, type])
		c.free()
	Kit.set_art(false)


func test_estilos_existem_no_tema_e_apontam_para_a_fonte_da_tabela() -> void:
	var s := _script(STYLES, "scripts/ui/text_styles.gd")
	if s != null:
		var st: Variant = _const(s, "STYLES", "text_styles.gd")
		if st != null:
			for id in STYLE_IDS:
				ok((st as Dictionary).has(id), "TextStyles.STYLES tem '%s'" % id)
		ok(_has_method(s, "apply"), "TextStyles.apply(control, id)")
		ok(_has_method(s, "sync_gradient"), "TextStyles.sync_gradient(label)")
	_near_color(UiTheme.OUTLINE, SEPIA, "UiTheme.OUTLINE = #3A2A20")
	_check_variations(true)
	_check_variations(false)


func test_contorno_e_sombra_do_tema_com_arte() -> void:
	Kit.set_art(true)
	var th: Theme = UiTheme.build()
	for type in ["Label", "TitleLabel", "GoldLabel", "MsgLabel", "SoftLabel", "WarnLabel"]:
		var l := Label.new()
		l.theme = th
		if type != "Label":
			l.theme_type_variation = type
		l.notification(Control.NOTIFICATION_THEME_CHANGED)
		_near_color(l.get_theme_color("font_outline_color"), SEPIA, "%s: contorno #3A2A20" % type)
		l.free()
	for type in ["TitleLabel", "GoldLabel"]:
		var l := Label.new()
		l.theme = th
		l.theme_type_variation = type
		l.notification(Control.NOTIFICATION_THEME_CHANGED)
		_near_color(l.get_theme_color("font_shadow_color"), Color(SEPIA, 0.55), "%s: sombra #3A2A20 a 0,55" % type)
		eq(l.get_theme_constant("shadow_offset_x"), 0, "%s: sombra x 0" % type)
		eq(l.get_theme_constant("shadow_offset_y"), 4, "%s: sombra y 4" % type)
		l.free()
	Kit.set_art(false)


# ================================================================ 4. título dourado (§15.3)

func _title_label(fsize: int) -> Label:
	var l := Label.new()
	l.text = "Vitória!"
	l.add_theme_font_size_override("font_size", fsize)
	return l


func test_titulo_com_arte_usa_o_shader_dourado_contorno_e_sombra() -> void:
	var s := _script(STYLES, "scripts/ui/text_styles.gd")
	if s == null:
		return
	ok(ResourceLoader.exists(SHADER), "title_gradient.gdshader existe")
	var sh: Shader = load(SHADER) if ResourceLoader.exists(SHADER) else null
	if sh != null:
		var names: Array = sh.get_shader_uniform_list().map(func(u): return str(u["name"]))
		for u in ["top", "mid", "bottom", "line_px", "top_px"]:
			ok(names.has(u), "shader tem o uniform %s" % u)
		ok(sh.code.contains("shader_type canvas_item"), "shader canvas_item")
	Kit.set_art(true)
	var big := _title_label(52)
	var small := _title_label(24)
	for pair in [[big, 8], [small, 6]]:
		var l: Label = pair[0]
		var outline: int = pair[1]
		s.call("apply", l, "title")
		var tag := "título %d" % l.get_theme_font_size("font_size")
		ok(l.material is ShaderMaterial, tag + ": material ShaderMaterial")
		if l.material is ShaderMaterial:
			var mat: ShaderMaterial = l.material
			eq(mat.shader.resource_path if mat.shader != null else "", SHADER, tag + ": shader do degradê")
			s.call("sync_gradient", l)
			ok(float(mat.get_shader_parameter("line_px")) > 0.0, tag + ": sync_gradient acerta line_px")
		_near_color(l.get_theme_color("font_color"), Color.WHITE, tag + ": font_color branco (o shader pinta)")
		_near_color(l.get_theme_color("font_outline_color"), SEPIA, tag + ": contorno #3A2A20")
		eq(l.get_theme_constant("outline_size"), outline, tag + ": contorno %d" % outline)
		_near_color(l.get_theme_color("font_shadow_color"), Color(SEPIA, 0.55), tag + ": sombra #3A2A20 a 0,55")
		eq(l.get_theme_constant("shadow_offset_x"), 0, tag + ": sombra x 0")
		eq(l.get_theme_constant("shadow_offset_y"), 4, tag + ": sombra y 4")
		eq(l.get_theme_constant("shadow_outline_size"), outline, tag + ": shadow_outline_size = contorno")
		eq(_desc(l.get_theme_font("font")), "Baloo2:800", tag + ": Baloo 2 ExtraBold")
	ok(big.material != small.material, "um material por rótulo (uniforms por rótulo)")
	big.free()
	small.free()
	Kit.set_art(false)


func test_titulo_sem_arte_fica_sem_degrade() -> void:
	var s := _script(STYLES, "scripts/ui/text_styles.gd")
	if s == null:
		return
	Kit.set_art(true)
	var l := _title_label(52)
	s.call("apply", l, "title")
	ok(l.material != null, "com arte: material")
	Kit.set_art(false)
	s.call("apply", l, "title")  # o mesmo rótulo: o override de antes não pode vazar
	ok(l.material == null, "sem arte: material == null")
	ok(not l.get_theme_color("font_color").is_equal_approx(Color.WHITE), "sem arte: font_color não fica branco")
	eq(_desc(l.get_theme_font("font")), "Baloo2:800", "sem arte: a fonte vale igual (identidade)")
	l.free()
	# §15.2 "Sem arte": a cor de hoje da variação (UiTheme.LABELS[variação][0]), sem degradê
	for variation in ["TitleLabel", "GoldLabel", "PanelTitle", "PanelWarn"]:
		var v := _title_label(40)
		v.theme_type_variation = variation
		Kit.set_art(true)
		s.call("apply", v, "title")
		Kit.set_art(false)
		s.call("apply", v, "title")
		ok(v.material == null, "%s sem arte: material == null" % variation)
		var row: Array = UiTheme.LABELS[variation]
		_near_color(v.get_theme_color("font_color"), row[0], "%s sem arte: cor de hoje (LABELS[0])" % variation)
		v.free()


## §15.3: os dois caminhos com arte, pelo `apply_title(c, gradient)`.
func test_titulo_com_arte_com_e_sem_degrade_pelo_apply_title() -> void:
	var s := _script(STYLES, "scripts/ui/text_styles.gd")
	if s == null:
		return
	if not _has_method(s, "apply_title"):
		ok(false, "TextStyles.apply_title(c, gradient) não existe")
		return
	Kit.set_art(true)
	for fs in [52, 24]:
		var outline := 8 if fs >= 32 else 6
		var l := _title_label(fs)
		s.call("apply_title", l, true)
		ok(l.material is ShaderMaterial, "%d gradient=true: ShaderMaterial" % fs)
		if l.material is ShaderMaterial:
			var sh: Shader = (l.material as ShaderMaterial).shader
			eq(sh.resource_path if sh != null else "", SHADER, "%d gradient=true: shader do degradê" % fs)
		_near_color(l.get_theme_color("font_color"), Color.WHITE, "%d gradient=true: branco" % fs)
		s.call("apply_title", l, false)  # o mesmo rótulo troca de caminho
		for c: Label in [l, _title_label(fs)]:
			if c != l:
				s.call("apply_title", c, false)
			var tag := "%d gradient=false%s" % [fs, "" if c == l else " (novo)"]
			ok(c.material == null, tag + ": material == null")
			_near_color(c.get_theme_color("font_color"), GOLD, tag + ": GOLD chapado")
			_near_color(c.get_theme_color("font_outline_color"), SEPIA, tag + ": contorno #3A2A20")
			eq(c.get_theme_constant("outline_size"), outline, tag + ": contorno %d" % outline)
			_near_color(c.get_theme_color("font_shadow_color"), Color(SEPIA, 0.55), tag + ": sombra")
			eq(c.get_theme_constant("shadow_offset_x"), 0, tag + ": sombra x 0")
			eq(c.get_theme_constant("shadow_offset_y"), 4, tag + ": sombra y 4")
			eq(c.get_theme_constant("shadow_outline_size"), outline, tag + ": shadow_outline_size")
			eq(_desc(c.get_theme_font("font")), "Baloo2:800", tag + ": Baloo 2 ExtraBold")
			if c != l:
				c.free()
		s.call("apply_title", l, true)
		ok(l.material is ShaderMaterial, "%d: volta ao degradê" % fs)
		l.free()
	Kit.set_art(false)


## §15.2: o título das telas (`Kit.header`) e o reaplicar ao ligar/desligar a arte.
func test_titulo_das_telas_tem_degrade_e_segue_a_arte() -> void:
	Kit.set_art(true)
	var col := VBoxContainer.new()
	var t: Label = Kit.header(col, "Guardiões", func(): pass)
	eq(str(t.get_meta("text_style", "")), "title", "header guarda meta text_style = title")
	ok(t.material is ShaderMaterial, "header com arte: ShaderMaterial")
	if t.material is ShaderMaterial:
		var sh: Shader = (t.material as ShaderMaterial).shader
		eq(sh.resource_path if sh != null else "", SHADER, "header: shader do degradê")
	eq(t.get_theme_constant("outline_size"), 8, "header (32): contorno 8")
	eq(_desc(t.get_theme_font("font")), "Baloo2:800", "header: Baloo 2 ExtraBold")
	Kit.set_art(false)
	Kit.apply_art(col)
	ok(t.material == null, "arte desligada + apply_art: sem degradê")
	_near_color(t.get_theme_color("font_color"), UiTheme.LABELS["TitleLabel"][0], "arte desligada: cor de hoje")
	Kit.set_art(true)
	Kit.apply_art(col)
	ok(t.material is ShaderMaterial, "arte religada + apply_art: degradê de volta")
	eq(t.get_theme_constant("outline_size"), 8, "arte religada: contorno 8")
	col.free()
	Kit.set_art(false)


func _find_label(root: Node, text: String) -> Label:
	if root is Label and (root as Label).text == text:
		return root
	for c in root.get_children():
		var f := _find_label(c, text)
		if f != null:
			return f
	return null


func test_nome_do_jogo_no_menu_usa_baloo_800() -> void:
	for art in [false, true]:
		var app := _app(art)
		var t := _find_label(app.home, "Caramelo\ne os Lendários")
		ok(t != null, "nome do jogo no menu")
		if t != null:
			eq(_desc(t.get_theme_font("font")), "Baloo2:800", "menu (%s): Baloo 2 ExtraBold" % ("arte" if art else "sem arte"))
			eq(str(t.get_meta("text_style", "")), "title", "menu: estilo title")
			if not art:
				ok(t.material == null, "menu sem arte: sem degradê")
		_close(app)


func test_nome_na_face_da_carta_tem_o_degrade() -> void:
	Kit.set_art(true)
	var face: Node2D = load("res://scripts/ui/guardian_card_face.gd").new()
	var nome := face.get_node_or_null("Nome")
	ok(nome is Node2D, "face da carta: filho Nome (Node2D)")
	if nome is Node2D:
		var m: Material = (nome as Node2D).material
		ok(m is ShaderMaterial, "Nome: ShaderMaterial")
		if m is ShaderMaterial:
			var sh: Shader = (m as ShaderMaterial).shader
			eq(sh.resource_path if sh != null else "", SHADER, "Nome: shader title_gradient")
	face.free()
	Kit.set_art(false)


## Oráculo da §15.3: [line_px, top_px] do texto atual do rótulo.
func _gradient_now(l: Label) -> Array:
	var fs := l.get_theme_font_size("font_size")
	var spacing := l.get_theme_constant("line_spacing")
	var line_px := maxf(1.0, l.get_theme_font("font").get_height(fs) + spacing)
	l.get_line_count()  # força o shaping: logo depois de `text =` a contagem visível ainda é a velha
	var lines := maxi(1, l.get_visible_line_count())
	var total := lines * line_px - spacing
	var sb := l.get_theme_stylebox("normal")
	var top := sb.get_margin(SIDE_TOP) if sb != null else 0.0
	var bottom := sb.get_margin(SIDE_BOTTOM) if sb != null else 0.0
	var free := l.size.y - top - bottom - total
	var top_px := top
	if l.vertical_alignment == VERTICAL_ALIGNMENT_CENTER:
		top_px += floorf(free / 2.0)
	elif l.vertical_alignment == VERTICAL_ALIGNMENT_BOTTOM:
		top_px += free
	return [line_px, top_px]


func _check_gradient(l: Label, tag: String) -> float:
	ok(l.material is ShaderMaterial, tag + ": título da fase com o degradê")
	if not (l.material is ShaderMaterial):
		return 0.0
	var mat: ShaderMaterial = l.material
	var want := _gradient_now(l)
	_near(float(mat.get_shader_parameter("line_px")), float(want[0]), tag + ": line_px do texto atual")
	_near(float(mat.get_shader_parameter("top_px")), float(want[1]), tag + ": top_px do texto atual")
	return float(mat.get_shader_parameter("top_px"))


func test_degrade_do_titulo_da_fase_acompanha_o_texto() -> void:
	var app := _app(true)
	var game: Control = app.game
	app.call("_show", "game")
	game.start_level(0)
	_layout(app)
	var l: Label = game.title_label
	eq(l.get_line_count(), 2, "fase: título em 2 linhas")
	var top2 := _check_gradient(l, "start_level (2 linhas)")
	var inf: Dictionary = (app.levels[0] as Dictionary).duplicate(true)
	inf["n"] = 7
	game.start_infinite(inf)  # sem layout: só o sync logo depois do `text =` acerta
	var top1 := _check_gradient(l, "start_infinite (1 linha)")  # o oráculo força o shaping; o sync tem de ver o texto novo
	eq(l.get_line_count(), 1, "infinito: título em 1 linha")
	ok(absf(top1 - top2) > 0.5, "top_px mudou de 2 para 1 linha (%.1f -> %.1f)" % [top2, top1])
	game.start_level(0)
	_check_gradient(l, "start_level de novo (2 linhas)")
	_close(app)


func test_fonte_da_plaquinha_vem_do_cache() -> void:
	var s := _script(STYLES, "scripts/ui/text_styles.gd")
	if s == null:
		return
	var a: Variant = s.call("font_of", "plaque")
	var b: Variant = s.call("font_of", "plaque")
	ok(a is Font, "font_of('plaque') é uma Font")
	ok(is_same(a, b), "font_of('plaque') devolve o mesmo objeto nas duas chamadas")
	if a is Font:
		eq(_desc(a), "Baloo2:700", "plaquinha em Baloo 2 Bold")
	var fonts := _script(FONTS, "fonts.gd")
	if fonts != null and _has_method(fonts, "tight_font"):
		ok(is_same(fonts.call("tight_font", "bold", -4, -4), fonts.call("tight_font", "bold", -4, -4)), "Fonts.tight_font em cache")


func test_titulos_do_jogo_usam_o_degrade_e_a_derrota_segue_panelwarn_40() -> void:
	var app := _app(true)
	var game := _play(app, _derrota())
	ok(game.overlay.visible, "painel aberto")
	eq(str(game.overlay_title.theme_type_variation), "PanelWarn", "derrota: variação PanelWarn")
	eq(game.overlay_title.get_theme_font_size("font_size"), 40, "derrota: título em 40")
	ok(game.overlay_title.material is ShaderMaterial, "derrota: título com o degradê")
	_near_color(game.overlay_title.get_theme_color("font_color"), Color.WHITE, "derrota: font_color branco")
	eq(_desc(game.overlay_title.get_theme_font("font")), "Baloo2:800", "derrota: título em Baloo 2 ExtraBold")
	eq(_desc(game.overlay_text.get_theme_font("font")), "Nunito:700", "derrota: corpo em Nunito Bold")
	ok(game.title_label.material is ShaderMaterial, "nome da fase com o degradê")
	eq(game.title_label.get_theme_constant("outline_size"), 6, "nome da fase (24): contorno 6")
	game.retry()
	game = _play(app, _vitoria())
	ok(game.overlay.visible, "vitória: painel aberto")
	ok(game.overlay_title.material is ShaderMaterial, "vitória: título com o degradê (apply de novo)")
	ok(game.overlay_title.get_theme_font_size("font_size") != 40, "vitória: o 40 da derrota não vaza")
	_close(app)


# ================================================================ 5/6. cor e tamanho do flutuante (§15.4)

func test_flutuante_usa_a_cor_do_guardiao_da_vez() -> void:
	if not _has_method(EventFx, "floater_color"):
		ok(false, "EventFx.floater_color(kind, gid) não existe")
		return
	var lighten: Variant = _const(EventFx, "FLOATER_LIGHTEN", "event_fx.gd")
	if lighten != null:
		_near(float(lighten), 0.35, "FLOATER_LIGHTEN")
	eq(FLOATER_HEX.size(), Guardians.GUARDIANS.size(), "tabela 15.4 cobre os 16 guardiões")
	for gid in Guardians.GUARDIANS:
		var base: Color = Guardians.GUARDIANS[gid]["color"]
		for kind in ["hit", "drown", "bump", "tonto", "burn", "move", "defeat"]:
			var c: Color = _fx().call("floater_color", kind, gid)
			_near_color(c, base.lightened(0.35), "%s/%s: cor do guardião clareada 0,35" % [gid, kind])
		if FLOATER_HEX.has(gid):
			_near_color(_fx().call("floater_color", "hit", gid), Color(FLOATER_HEX[gid]), gid + ": hex da tabela 15.4")


func test_flutuante_sem_guardiao_da_vez_fica_com_a_cor_do_evento() -> void:
	if not _has_method(EventFx, "floater_color"):
		ok(false, "EventFx.floater_color(kind, gid) não existe")
		return
	for kind in ["dirty", "shield", "hit", "drown", "bump", "splash"]:
		var c: Color = _fx().call("floater_color", kind, "")
		_near_color(c, EventFx.of(kind)["color"], kind + " com gid vazio: cor de hoje")


func test_tamanho_do_flutuante_por_faixa_de_dano() -> void:
	if not _has_method(EventFx, "floater_size"):
		ok(false, "EventFx.floater_size(kind, dmg) não existe")
		return
	var casos := [
		["hit", 1, 34], ["hit", 2, 42], ["hit", 3, 50], ["hit", 5, 50],
		["drown", 1, 30], ["drown", 2, 36], ["drown", 3, 42], ["drown", 4, 42],
		["bump", 1, 30], ["tonto", 1, 30], ["burn", 1, 30],
	]
	for c in casos:
		eq(int(_fx().call("floater_size", c[0], c[1])), int(c[2]), "%s com dano %d" % [c[0], c[1]])
	for kind in ["splash", "pull", "move", "shield", "defeat", "charm", "gold"]:
		eq(int(_fx().call("floater_size", kind, 1)), int(EventFx.of(kind)["size"]), kind + ": tamanho de hoje")


func _near(a: float, b: float, msg: String) -> void:
	checks += 1
	if absf(a - b) > 0.0001:
		erros.append("%s (esperado %.4f, veio %.4f)" % [msg, b, a])


func _floater(board: Control, text: String) -> Dictionary:
	for f: Dictionary in board.floaters:
		if str(f["text"]) == text:
			return f
	return {}


func test_flutuantes_da_resolucao_usam_cor_e_tamanho_novos() -> void:
	if not _has_method(EventFx, "floater_color") or not _has_method(EventFx, "floater_size"):
		ok(false, "EventFx.floater_color/floater_size não existem")
		return
	var app := _app(false)
	var sim := _sim(app)
	var c := _bateu()
	sim.level_index = 0
	sim._show_level(c["lv"])
	UiDriver.place(sim, c["pl"])
	sim.resolve()
	sim.run_all()
	var esperado := {
		"-1": ["hit", 1], "Bateu! -1": ["bump", 1], "Derrotado!": ["defeat", 0],
	}
	for text in esperado:
		var f := _floater(sim.board, text)
		ok(not f.is_empty(), "flutuante '%s' criado" % text)
		if f.is_empty():
			continue
		var kind: String = esperado[text][0]
		_near_color(f["color"], _fx().call("floater_color", kind, "caramelo"), "'%s': cor do Caramelo (vez dele)" % text)
		if kind in ["hit", "bump"]:
			eq(int(f["size"]), int(_fx().call("floater_size", kind, esperado[text][1])), "'%s': tamanho da faixa" % text)
	var grito := _floater(sim.board, str(Guardians.GUARDIANS["caramelo"]["shout"]))
	if not grito.is_empty():  # o grito do act fica como hoje
		_near_color(grito["color"], (Guardians.GUARDIANS["caramelo"]["color"] as Color).lightened(0.5), "grito: cor de hoje")
		eq(int(grito["size"]), 34, "grito: 34")
	# Poder 2: "-2" no tamanho 42
	app.profile.test_power = 2
	var v := _vitoria()
	sim.level_index = 0
	sim._show_level(v["lv"])
	UiDriver.place(sim, v["pl"])
	sim.resolve()
	sim.run_all()
	var f2 := _floater(sim.board, "-2")
	ok(not f2.is_empty(), "flutuante '-2' no Poder 2")
	if not f2.is_empty():
		eq(int(f2["size"]), 42, "'-2': 42")
	app.profile.test_power = 1
	# fase 0 (sem guardião da vez): cor de hoje
	var e := _escudo()
	sim.level_index = 0
	sim._show_level(e["lv"])
	UiDriver.place(sim, e["pl"])
	sim.resolve()
	sim.run_all()
	var fe := _floater(sim.board, "Escudo!")
	ok(not fe.is_empty(), "flutuante 'Escudo!' da fase 0")
	if not fe.is_empty():
		_near_color(fe["color"], EventFx.of("shield")["color"], "'Escudo!' sem vez: cor de hoje")
	_close(app)


# ================================================================ 7/8. entrada e Pular (§15.4)

func test_entrada_do_flutuante_cabe_em_0_4_s_e_escala_de_0_5_a_1() -> void:
	var b := _script(BOARD, "board.gd")
	if b == null:
		return
	var enter: Variant = _const(b, "FLOATER_ENTER", "board.gd")
	var life: Variant = _const(b, "FLOATER_LIFE", "board.gd")
	var pop: Variant = _const(b, "FLOATER_POP_FROM", "board.gd")
	var hop: Variant = _const(b, "FLOATER_HOP", "board.gd")
	var outline: Variant = _const(b, "FLOATER_OUTLINE", "board.gd")
	if enter == null:
		return
	ok(float(enter) > 0.0 and float(enter) <= 0.4, "FLOATER_ENTER ≤ 0,4 s em 1× (veio %s)" % str(enter))
	if life != null:
		_near(float(life), 1.1, "FLOATER_LIFE como hoje")
	if pop != null:
		_near(float(pop), 0.5, "FLOATER_POP_FROM")
	if hop != null:
		ok(float(hop) > 0.0 and float(hop) <= 0.2, "FLOATER_HOP em fração da casa")
	if outline != null:
		eq(int(outline), 8, "FLOATER_OUTLINE 8")
	if not _has_method(b, "floater_scale"):
		ok(false, "board.gd sem static func floater_scale(t)")
		return
	var e := float(enter)
	_near(float(b.call("floater_scale", 0.0)), 0.5, "escala em t = 0")
	_near(float(b.call("floater_scale", e)), 1.0, "escala em t = ENTER")
	_near(float(b.call("floater_scale", e + 0.3)), 1.0, "escala depois da entrada")
	_near(float(b.call("floater_scale", 1.0)), 1.0, "escala em t = 1,0")
	var pico := 0.0
	for i in 101:
		pico = maxf(pico, float(b.call("floater_scale", e * i / 100.0)))
	ok(pico <= 1.10, "pico da escala ≤ 1,10 (veio %.3f)" % pico)
	ok(pico >= 1.0, "a escala chega a 1,0")


func test_pular_e_instant_nao_criam_flutuante() -> void:
	var app := _app(false)
	var sim := _sim(app)
	var c := _bateu()
	sim.level_index = 0
	sim._show_level(c["lv"])
	UiDriver.place(sim, c["pl"])
	sim.resolve()  # para na espera do 1º evento
	ok(sim.busy, "resolvendo")
	sim.skip_animation()
	var n0: int = sim.board.floaters.size()
	var cresceu := false
	for i in 1000:
		if not sim.advance():
			break
		if sim.board.floaters.size() > n0:
			cresceu = true
	ok(not cresceu, "depois de Pular nenhum flutuante novo")
	ok(sim.marks.has("result"), "pulou e chegou ao Resultado")
	eq(sim.board.floaters.size(), 0, "Pular: lista de flutuantes vazia no fim")
	# instant (testes): nenhum
	var game: Control = app.game
	game.level_index = 0
	game._show_level(c["lv"])
	UiDriver.place(game, c["pl"])
	game.resolve()
	eq(game.board.floaters.size(), 0, "instant: nenhum flutuante")
	_close(app)


# ================================================================ 9. textos cabem (§15.6, CARTOES §5.7)

func _check_screen(app: Control, size: Vector2i, art: bool) -> void:
	_set_screen(size)
	var tag := "%dx%d %s" % [size.x, size.y, "com arte" if art else "sem arte"]
	var game := _play(app, _derrota())
	ok(game.overlay.visible, tag + ": painel de derrota aberto")
	game.overlay_title.text = LONG_TITLE
	game.overlay_text.text = "\n".join(LONG_BODY)
	_layout(app)
	var h := _screen_h()
	_near(h, 1280.0 if size.y == 1280 else 1600.0, tag + ": altura lógica")
	var t: Label = game.overlay_title
	ok(t.get_line_count() <= 2, "%s: título da derrota em ≤ 2 linhas (veio %d)" % [tag, t.get_line_count()])
	eq(t.get_visible_line_count(), t.get_line_count(), tag + ": título todo visível")
	var b: Label = game.overlay_text
	eq(b.get_line_count(), LONG_BODY.size(), tag + ": cada linha do painel em 1 linha")
	eq(b.get_visible_line_count(), b.get_line_count(), tag + ": corpo todo visível")
	var panel := _panel_of(t)
	ok(panel != null, tag + ": painel do resultado")
	if panel != null:
		var r := panel.get_global_rect()
		ok(r.position.y >= -0.5 and r.end.y <= h + 0.5, "%s: painel mais alto cabe na altura (%s)" % [tag, str(r)])
		ok(r.position.x >= -0.5 and r.end.x <= 720.5, "%s: painel cabe na largura (%s)" % [tag, str(r)])
	for btn in _visible_buttons(game.overlay):
		var bt: Button = btn
		ok(bt.get_minimum_size().x <= bt.size.x + 0.5, "%s: botão '%s' sem corte" % [tag, bt.text])
		var br := bt.get_global_rect()
		ok(br.position.x >= -0.5 and br.end.x <= 720.5, "%s: botão '%s' dentro dos 720" % [tag, bt.text])
	_one_line(game.msg_label, LONG_STEP, tag + " passo a passo")
	_one_line(game.msg_label, LONG_TURN, tag + " guardião da vez")
	var evo_vis: bool = game.evo_row.visible  # no modo Teste a linha fica escondida
	game.evo_row.visible = true
	_one_line(game.power_warn_label, WARN, tag + " aviso de Poder")
	game.evo_row.visible = evo_vis
	game.retry()


func test_textos_cabem_em_720x1280_e_1080x2400() -> void:
	var tree: SceneTree = Engine.get_main_loop()
	var old := tree.root.size
	for art in [true, false]:
		var app := _app(art)
		for size in SCREENS:
			_check_screen(app, size, art)
		_close(app)
	tree.root.size = old


func _hand_batches() -> Array:
	var out: Array = []
	var cur: Array = []
	for gid in Guardians.GUARDIANS:
		cur.append(gid)
		if cur.size() == 4:
			out.append(cur)
			cur = []
	if not cur.is_empty():
		out.append(cur)
	return out


func test_botoes_da_mao_e_da_resolucao_sem_corte() -> void:
	var tree: SceneTree = Engine.get_main_loop()
	var old := tree.root.size
	for art in [true, false]:
		var app := _app(art)
		var game: Control = app.game
		app.call("_show", "game")
		for size in SCREENS:
			_set_screen(size)
			var tag := "%dx%d %s" % [size.x, size.y, "com arte" if art else "sem arte"]
			for hand in _hand_batches():
				game.level_index = 0
				game._show_level(_lv([["grileiro", 3, 3]], hand))
				_layout(app)
				for gid in game.hand_buttons:
					var bt: Button = game.hand_buttons[gid]
					ok(not bt.clip_text, "%s: ficha %s sem clip_text" % [tag, gid])
					eq(bt.text_overrun_behavior, TextServer.OVERRUN_NO_TRIMMING, "%s: ficha %s sem reticências" % [tag, gid])
					if art:  # com arte o nome vai para a plaquinha: a ficha não alarga nem cresce
						var ms := bt.get_minimum_size()
						ok(ms.x <= 140.5, "%s: ficha %s não alarga (min %.0f)" % [tag, gid, ms.x])
						ok(ms.y <= bt.custom_minimum_size.y + 0.5, "%s: ficha %s não cresce (min %.0f)" % [tag, gid, ms.y])
				for btn in _visible_buttons(game):
					var b: Button = btn
					if game.hand_buttons.values().has(b):
						continue
					ok(b.get_minimum_size().x <= b.size.x + 0.5, "%s: botão '%s' sem corte" % [tag, b.text])
					var br := b.get_global_rect()
					ok(br.position.x >= -0.5 and br.end.x <= 720.5, "%s: botão '%s' dentro dos 720 (%s)" % [tag, b.text, str(br)])
		_close(app)
	tree.root.size = old


# ================================================================ plaquinha (§15.5)

func test_plaquinha_do_nome_na_mao_com_arte() -> void:
	var app := _app(true)
	var game: Control = app.game
	app.call("_show", "game")
	for hand in _hand_batches():
		game.level_index = 0
		game._show_level(_lv([["grileiro", 3, 3]], hand))
		for gid in game.hand_buttons:
			var bt: Button = game.hand_buttons[gid]
			eq(bt.text, "", "%s: com arte o botão fica sem texto" % gid)
			var placa := bt.get_node_or_null("Placa")
			ok(placa is PanelContainer, "%s: Placa (PanelContainer) na ficha" % gid)
			if not (placa is PanelContainer):
				continue
			var pc: PanelContainer = placa
			eq(pc.position, Vector2(6, 84), gid + ": placa em (6, 84)")
			eq(pc.size, Vector2(128, 30), gid + ": placa 128 × 30")
			eq(pc.mouse_filter, Control.MOUSE_FILTER_IGNORE, gid + ": placa não pega o toque")
			var sb := pc.get_theme_stylebox("panel")
			ok(sb is StyleBoxFlat, gid + ": StyleBoxFlat")
			if sb is StyleBoxFlat:
				var f: StyleBoxFlat = sb
				_near_color(f.bg_color, Color("#7E5536"), gid + ": madeira #7E5536")
				_near_color(f.border_color, SEPIA, gid + ": borda #3A2A20")
				eq(f.border_width_left, 2, gid + ": borda 2")
				eq(f.corner_radius_top_left, 10, gid + ": canto 10")
				_near_color(f.shadow_color, Color(Color("#1E2A1E"), 0.30), gid + ": sombra #1E2A1E a 0,30")
				eq(f.shadow_size, 3, gid + ": sombra 3")
				eq(f.shadow_offset, Vector2(0, 2), gid + ": sombra (0, 2)")
				_near(f.content_margin_left, 8.0, gid + ": margem 8")
				_near(f.content_margin_top, 1.0, gid + ": margem 1")
			var nome := pc.get_node_or_null("Nome")
			ok(nome is Label, "%s: Label Nome na placa" % gid)
			if not (nome is Label):
				continue
			var l: Label = nome
			eq(l.text, game._short_name(gid), gid + ": nome curto na placa")
			eq(_desc(l.get_theme_font("font")), "Baloo2:700", gid + ": Baloo 2 Bold")
			var fs := l.get_theme_font_size("font_size")
			ok(fs >= 18 and fs <= 22, "%s: tamanho entre 18 e 22 (veio %d)" % [gid, fs])
			_near_color(l.get_theme_color("font_color"), CREAM, gid + ": CREAM")
			_near_color(l.get_theme_color("font_outline_color"), SEPIA, gid + ": contorno #3A2A20")
			eq(l.get_theme_constant("outline_size"), 5, gid + ": contorno 5")
			var w := l.get_theme_font("font").get_string_size(l.text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
			ok(w <= 128.0 - 16.0 + 0.5, "%s: '%s' cabe em uma linha (%.0f ≤ 112)" % [gid, l.text, w])
			var ordem := bt.get_node_or_null("Selo/Ordem")
			if ordem is Label:
				eq(_desc((ordem as Label).get_theme_font("font")), "Baloo2:800", gid + ": número de ordem em Baloo 2 ExtraBold")
				eq((ordem as Label).get_theme_font_size("font_size"), 20, gid + ": ordem 20")
	_close(app)


func test_sem_arte_a_ficha_continua_com_o_texto_de_hoje() -> void:
	var app := _app(false)
	var game: Control = app.game
	app.call("_show", "game")
	game.level_index = 0
	game._show_level(_lv([["grileiro", 3, 3]], ["caramelo", "saci"]))
	for gid in game.hand_buttons:
		var bt: Button = game.hand_buttons[gid]
		ok(bt.get_node_or_null("Placa") == null, gid + ": sem placa sem arte")
		ok(bt.text.ends_with("\n" + game._short_name(gid)), "%s: texto de hoje ('%s')" % [gid, bt.text])
		eq(_desc(bt.get_theme_font("font")), "Baloo2:700", gid + ": botão em Baloo 2 Bold")
	_close(app)


# ================================================================ 10. regras intactas

func test_golden_do_prototipo_nao_mudou_no_p50() -> void:
	ok(FileAccess.file_exists(GOLDEN), "golden existe")
	var txt := FileAccess.get_file_as_string(GOLDEN).replace("\r", "")
	eq(txt.sha256_text(), GOLDEN_SHA, "arquivo do golden igual ao de antes do P50")


func _fmt(ex: Array) -> String:
	var parts: Array = []
	for p in ex:
		var c: Vector2i = p["cell"]
		var part := "%s(%d,%d)d%d" % [p["type"], c.x, c.y, int(p.get("dir", 0))]
		if p.has("target"):
			part += "t(%d,%d)" % [p["target"].x, p["target"].y]
		parts.append(part)
	return " ".join(parts)


func test_hash_do_determinismo_nao_mudou_no_p50() -> void:  # mesma conta da passada A de tools/determinism_check.gd
	var hasher := HashingContext.new()
	hasher.start(HashingContext.HASH_SHA256)
	var n := 0
	for lv in LevelLoader.load_all():
		if lv.has("error") or lv.has("guest"):  # as fases dos Convidados vieram depois deste golden
			continue
		n += 1
		var sol: Dictionary = Rules.solve(lv, 1)
		var ex: Array = sol["example"]
		var out := {
			"par": int(sol["par"]), "count": int(sol["count"]), "complete": bool(sol["complete"]),
			"by_size": var_to_str(sol["by_size"]), "example": _fmt(ex),
		}
		for p in [1, 2, 3]:
			var r: Dictionary = Rules.resolve(lv, ex.duplicate(true), p)
			out["resolve_p%d" % p] = var_to_str(r)
			if p == 1:
				out["win_p1"] = bool(r["win"])
				var evs: Array = r["events"]
				out["n_events"] = evs.size()
		var block := "## %s\n" % lv["id"]
		for key in out:
			block += "%s = %s\n" % [key, str(out[key])]
		hasher.update(block.to_utf8_buffer())
	ok(n > 0, "fases carregadas")
	eq(hasher.finish().hex_encode(), DETERMINISM_SHA, "hash do determinism igual ao de antes do P50")


func test_regras_nao_falam_de_fonte_nem_de_tipografia() -> void:
	for path in ["res://scripts/rules.gd"]:
		var txt := FileAccess.get_file_as_string(path)
		for word in ["Font", "TextStyles", "Fonts", "floater"]:
			ok(not txt.contains(word), "%s não fala em %s" % [path, word])
