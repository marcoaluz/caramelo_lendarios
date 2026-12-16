extends "res://tests/base_test.gd"
## P29, ajustes pedidos pelo Marco (DECISOES 2026-12-07 "Tabuleiro pintado em todas as fases";
## MIGRACAO_ARTE §5). Só interface. Os testes não olham cor, margem nem pixel.
##
## ====================================================================================
## CONTRATO PARA O DEV
##
## 1) Retratos. data/arte.json ganha "retratos": {id: {"arquivo": "res://..."}} com todo
##    guardião menos o ET (as bases v3 aprovadas, <pasta>_base_v3.png; "cobra" usa cobra_grande).
##    art_catalog.gd: func portrait_path(id) -> String   // "" se não há entrada ou arquivo
##    Com arte, tela Guardiões e barra da mão mostram o retrato (TextureRect ou Button.icon,
##    direto ou em AtlasTexture). Sem retrato (ET) fica na ficha do kit.
##
## 2) board.gd: func piece_look(id: String) -> String     // id de guardião ou invasor
##      "sprite" = uses_art() e art.has_art(id); "token" = uses_art() sem arte da peça
##      (ficha no estilo do kit); "plain" = sem uses_art() (desenho provisório).
##    can_use_art: ver o contrato em test_arte.gd.
##
## 3) game_screen.gd
##    static func enemy_summary(enemies: Array) -> String  // level["enemies"]; usado no msg_label
##    band_label: "... · Para 3★: vença com 1 guardião no Poder 1" (plural: "2 guardiões");
##      no Desafio, onde "Poder 1 para todos" já aparece, o " no Poder 1" final é opcional.
##    hand_power_label: "Poder: Caramelo 1 · Saci 2" (primeira palavra do nome, ordem da mão).
##
## 4) data/arte.json "efeitos": "latido", "splash" e "redemoinho" ganham "spriteframes"
##    (assets/fx/<id>/<id>_v3.tres); "arquivo" continua sendo a imagem parada (reserva).
##    art_catalog.gd
##      func effect_frames(id) -> SpriteFrames             // null se não há animação
##      func effect_duration(id) -> float                  // quadros / fps; 0.0 sem animação
##      func effect_region(id, t: float) -> Rect2          // quadro int(t*fps), sem laço: para
##                                                         // no último; Rect2() sem animação
##    board_art.gd
##      static func effect_alpha(t: float, duration: float) -> float  // 1 e, no fim, some até 0
##      O efeito animado vive a duração da animação (a parada continua com EFFECT_TIME).
## ====================================================================================

const CATALOG_SCRIPT := "res://scripts/ui/art_catalog.gd"
const CATALOG := "res://data/arte.json"
const GAME_SCRIPT := "res://scripts/ui/game_screen.gd"
const BoardArtScript = preload("res://scripts/ui/board_art.gd")
const SettingsScript = preload("res://scripts/ui/settings.gd")
const Guardians = preload("res://scripts/data/guardians.gd")
const CardData = preload("res://scripts/ui/guardian_card_data.gd")

const PROFILE := "user://teste_p29_perfil.cfg"
const SETTINGS := "user://teste_p29_ajustes.cfg"
const LEGACY := "user://teste_p29_sem_legado.cfg"
const TEMP_CATALOG := "user://teste_p29_catalogo.json"
const DAY := "2027-01-04"
const UNFINISHED := "o teste não chegou ao fim (erro de execução)"

const PORTRAITS := ["caramelo", "saci", "iara", "curupira", "batatao", "boitata", "boto",
	"galafuz", "cobra", "mula", "lobisomem", "mae_de_ouro"]
const ANIMATED := ["latido", "splash", "redemoinho"]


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


func _app(art: bool = true) -> Control:
	_clean()
	var s: RefCounted = SettingsScript.new()
	s.set("arte", art)
	s.call("save_to", SETTINGS)
	var app: Control = load("res://scenes/main.tscn").instantiate()
	app.profile_path = PROFILE
	app.legacy_path = LEGACY
	app.settings_path = SETTINGS
	app.today_override = DAY
	var tree: SceneTree = Engine.get_main_loop()
	tree.root.add_child(app)
	app.game.instant = true
	app.set_mode("teste")
	return app


func _close(app: Control) -> void:
	app.get_parent().remove_child(app)
	app.free()
	Engine.time_scale = 1.0
	_clean()


func _catalog(methods: Array, path: String = CATALOG) -> RefCounted:
	var s: GDScript = load(CATALOG_SCRIPT)
	var c: RefCounted = s.call("load_from", path)
	for m in methods:
		if not c.has_method(m):
			ok(false, "art_catalog.gd sem %s()" % m)
			return null
	return c


func _raw() -> Dictionary:
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(CATALOG))
	var d: Dictionary = parsed
	return d


func _temp(data: Dictionary) -> String:
	var f := FileAccess.open(TEMP_CATALOG, FileAccess.WRITE)
	f.store_string(JSON.stringify(data))
	f.close()
	return TEMP_CATALOG


func _nodes(root: Node, out: Array = []) -> Array:
	if root.is_queued_for_deletion():
		return out
	out.append(root)
	for c in root.get_children():
		_nodes(c, out)
	return out


## Arquivos de imagem mostrados abaixo de `root` (TextureRect e ícone de botão).
func _images(root: Node) -> Array:
	var out: Array = []
	for n in _nodes(root):
		var tex: Texture2D = null
		if n is TextureRect:
			tex = n.texture
		elif n is Button:
			tex = n.icon
		if tex is AtlasTexture:
			tex = tex.atlas
		if tex != null:
			out.append(tex.resource_path)
	return out


func _sprite_images(root: Node) -> Array:
	return _images(root).filter(func(p): return str(p).begins_with("res://assets/sprites/"))


func _portrait_file(id: String) -> String:
	var dir: String = "cobra_grande" if id == "cobra" else id
	return "res://assets/sprites/%s/%s_base_v3.png" % [dir, dir]


func _level_with(app: Control, gid: String) -> int:
	for i in app.levels.size():
		if (app.levels[i]["hand"] as Array).has(gid):
			return i
	ok(false, "nenhuma fase com " + gid)
	return 0


func _level_index(app: Control, id: String) -> int:
	for i in app.levels.size():
		if app.levels[i]["id"] == id:
			return i
	ok(false, "falta a fase " + id)
	return 0


# ------------------------------------------------------------------ 1. retratos

func test_catalogo_tem_retratos_aprovados_de_todo_guardiao_menos_o_et() -> void:
	_begin()
	var section: Dictionary = _raw().get("retratos", {})
	var ids: Array = section.keys()
	ids.sort()
	var wanted: Array = PORTRAITS.duplicate()
	wanted.sort()
	eq(ids, wanted, "ids com retrato")
	var cat := _catalog(["portrait_path"])
	if cat != null:
		for id in PORTRAITS:
			eq(str(cat.call("portrait_path", id)), _portrait_file(id), id + ": retrato")
			ok(ResourceLoader.exists(_portrait_file(id)), id + ": arquivo existe")
		for id in ["et_varginha", "lenhador", "nada"]:
			eq(str(cat.call("portrait_path", id)), "", id + ": sem retrato")
	var data := _raw().duplicate(true)
	data["retratos"] = {"saci": {"arquivo": "res://assets/sprites/saci/nao_existe.png"}}
	var broken := _catalog(["portrait_path"], _temp(data))
	if broken != null:
		eq(str(broken.call("portrait_path", "saci")), "", "arquivo ausente")
	_clean()
	_end()


func test_tela_guardioes_mostra_os_retratos_aprovados() -> void:
	_begin()
	var app := _app()
	app.set_mode("progressao")
	app.open_guardians()
	# P48 (CARTOES §8.8): o retrato de cada guardião é a camada Personagem da carta na miniatura,
	# igual à `pose_carta` resolvida do P47 (cai no mesmo `_base_v3.png` sem pose própria).
	var scr: Control = app.guardians_screen
	if not ("tiles" in scr):
		ok(false, "falta a grade de miniaturas (tiles) na tela Guardiões")
	else:
		var ids: Array = scr.tiles.keys()
		ids.sort()
		var wanted: Array = PORTRAITS.duplicate()
		wanted.sort()
		eq(ids, wanted, "uma miniatura para cada um; o ET não entra na grade")
		for id in PORTRAITS:
			var tile: Node = scr.tiles.get(id)
			var mini: Node = tile.get_node_or_null("Miniatura") if tile != null else null
			if mini == null or not mini.has_method("layer_source"):
				ok(false, id + ": miniatura sem a carta P47")
				continue
			var expected: String = str(CardData.resolve_layers(id, CardData.entry_of(id))["pose_carta"])
			ok(expected != "", id + ": pose_carta resolvida")
			eq(str(mini.call("layer_source", "Personagem")), expected, id + ": retrato = pose_carta")
	_close(app)
	_end()


func test_barra_da_mao_mostra_retrato_de_quem_tem() -> void:
	_begin()
	var app := _app()
	app.settings.debug = true  # o ET só existe no sandbox
	for gid in PORTRAITS + ["et_varginha"]:
		app.play_level(_level_with(app, gid))
		ok(app.game.hand_buttons.has(gid), "abriu uma fase com " + gid)
		for other in app.game.hand_buttons:
			var expected: Array = [_portrait_file(other)] if PORTRAITS.has(other) else []
			eq(_sprite_images(app.game.hand_buttons[other]), expected, "%s na mão" % other)
	_close(app)
	_end()


func test_arte_desligada_nao_mostra_retrato() -> void:
	_begin()
	var app := _app(false)
	app.play_level(_level_with(app, "saci"))
	eq(_sprite_images(app.game.hand_box), [], "mão sem retrato")
	app.open_guardians()
	eq(_sprite_images(app.screens["guardians"]), [], "Guardiões sem retrato")
	_close(app)
	_end()


# ------------------------------------------------------------------ 2. tabuleiro pintado

func test_sem_moldura_ou_sem_piso_vale_o_desenho_provisorio() -> void:
	_begin()
	var plain := fase(["......", "..L...", "......", "......", "......", "......"], ["caramelo"])
	for key in ["moldura", "mata"]:
		var data := _raw().duplicate(true)
		if key == "moldura":
			data.erase("moldura")
		else:
			data["terrenos"].erase(".")
		var cat := _catalog([], _temp(data))
		eq(cat.call("can_use_art", plain), false, "sem " + str(key))
	_clean()
	_end()


func _expect_painted(app: Control, where: String) -> void:
	eq(app.current, "game", where + ": abriu o jogo")
	eq(app.game.board.uses_art(), true, where + ": tabuleiro pintado")
	ok(app.game.backdrop.visible and app.game.backdrop.texture != null, where + ": fundo pintado")


func test_desafio_e_infinito_usam_o_tabuleiro_pintado() -> void:
	_begin()
	var app := _app()
	app.open_daily()
	_expect_painted(app, "Desafio")
	app.go_back()
	for n in [1, 150, 300]:
		app.play_infinite(n)
		_expect_painted(app, "Infinito %d" % n)
	_close(app)
	_end()


func test_peca_com_arte_e_desenhada_e_sem_arte_vira_ficha() -> void:
	_begin()
	var app := _app()
	app.settings.debug = true  # o ET só existe no sandbox
	var board: Control = app.game.board
	if not board.has_method("piece_look"):
		ok(false, "board.gd sem piece_look()")
	else:
		var data := _raw().duplicate(true)
		data["personagens"].erase("garimpeiro")
		data["personagens"].erase("et_varginha")
		board.set("art", _catalog([], _temp(data)))
		app.play_level(_level_with(app, "et_varginha"))
		eq(board.call("piece_look", "et_varginha"), "token", "ET fora do catálogo: ficha")
		eq(board.call("piece_look", "garimpeiro"), "token", "invasor fora do catálogo: ficha")
		eq(board.call("piece_look", "caramelo"), "sprite", "Caramelo desenhado")
		eq(board.call("piece_look", "lenhador"), "sprite", "Lenhador desenhado")
	_close(app)
	_end()


func test_arte_desligada_mantem_o_desenho_provisorio() -> void:
	_begin()
	var app := _app(false)
	app.settings.debug = true  # o ET só existe no sandbox
	var board: Control = app.game.board
	app.play_level(_level_with(app, "et_varginha"))
	eq(board.uses_art(), false, "sem tabuleiro pintado")
	eq(app.game.backdrop.visible, false, "sem fundo")
	if not board.has_method("piece_look"):
		ok(false, "board.gd sem piece_look()")
	else:
		eq(board.call("piece_look", "caramelo"), "plain", "peça com arte")
		eq(board.call("piece_look", "et_varginha"), "plain", "ET com arte desligada")
	_close(app)
	_end()


# ------------------------------------------------------------------ 3. textos

func _summary(types: Array) -> String:
	var script: GDScript = load(GAME_SCRIPT)
	if not script.get_script_method_list().any(func(m): return m["name"] == "enemy_summary"):
		ok(false, "game_screen.gd sem enemy_summary()")
		return ""
	return str(script.call("enemy_summary", types.map(func(t): return {"type": t})))


func test_resumo_dos_invasores_usa_singular_e_plural() -> void:
	_begin()
	var names := {
		"lenhador": ["Lenhador", "Lenhadores"],
		"grileiro": ["Grileiro", "Grileiros"],
		"turista": ["Turista", "Turistas"],
		"trator": ["Tratorzão", "Tratorzões"],
		"garimpeiro": ["Garimpeiro", "Garimpeiros"],
		"drone": ["Caçador de Drone", "Caçadores de Drone"],
		"influencer": ["Influencer", "Influencers"],
	}
	for id in names:
		eq(_summary([id]), "Invasores: 1 " + str(names[id][0]), id + ": singular")
		eq(_summary([id, id]), "Invasores: 2 " + str(names[id][1]), id + ": plural")
	eq(_summary(["lenhador", "trator", "lenhador"]), "Invasores: 2 Lenhadores, 1 Tratorzão", "misto")
	_end()


func test_a_tela_do_jogo_mostra_o_resumo_com_plural() -> void:
	_begin()
	var app := _app()
	app.play_level(_level_index(app, "p04"))
	eq(app.game.msg_label.text, "Invasores: 4 Lenhadores", "p04")
	_close(app)
	_end()


func test_faixa_explica_as_3_estrelas_em_portugues() -> void:
	_begin()
	var app := _app()
	var seen := {}
	for i in app.levels.size():
		var par := int(app.levels[i]["par"])
		if par > 2 or seen.has(par):
			continue
		seen[par] = true
		app.play_level(i)
		var noun := "guardião" if par == 1 else "guardiões"
		var text: String = app.game.band_label.text
		ok(text.contains("Para 3★: vença com %d %s no Poder 1" % [par, noun]), "faixa: " + text)
		ok(not text.contains("Nv"), "sem 'Nv': " + text)
	eq(seen.size(), 2, "conferiu par 1 e par 2")
	app.open_daily()
	var daily: String = app.game.band_label.text
	var p := int(app.game.level["par"])
	ok(daily.contains("Para 3★: vença com %d %s" % [p, "guardião" if p == 1 else "guardiões"]), "Desafio: " + daily)
	ok(not daily.contains("Nv"), "Desafio sem 'Nv': " + daily)
	_close(app)
	_end()


func test_linha_de_poder_usa_o_nome_do_guardiao() -> void:
	_begin()
	var app := _app()
	for power in [1, 2]:
		app.profile.test_power = power
		app.play_level(_level_index(app, "p01"))
		eq(app.game.hand_power_label.text, "Poder: Caramelo %d" % power, "p01")
		for i in app.levels.size():
			if (app.levels[i]["hand"] as Array).size() >= 3:
				app.play_level(i)
				break
		var parts: Array = app.game.hand_buttons.keys().map(
			func(g): return "%s %d" % [str(Guardians.GUARDIANS[g]["name"]).split(" ")[0], power])
		eq(app.game.hand_power_label.text, "Poder: " + " · ".join(parts), "mão de 3 ou mais")
	_close(app)
	_end()


# ------------------------------------------------------------------ 4. efeitos animados

func test_catalogo_tem_os_efeitos_animados_aprovados() -> void:
	_begin()
	var cat := _catalog(["effect_frames", "effect_duration", "effect_region"])
	if cat != null:
		var effects: Dictionary = _raw()["efeitos"]
		for id in ANIMATED:
			var path := "res://assets/fx/%s/%s_v3.tres" % [id, id]
			eq(str(effects.get(id, {}).get("spriteframes", "")), path, id + ": spriteframes")
			var sf: SpriteFrames = cat.call("effect_frames", id)
			ok(sf != null, id + ": animação carregada (rodou o import?)")
			if sf == null:
				continue
			eq(sf.resource_path, path, id + ": arquivo")
			eq(sf.get_frame_count("default"), 10, id + ": quadros")
			eq(sf.get_animation_loop("default"), false, id + ": sem laço")
			ok(is_equal_approx(cat.call("effect_duration", id), 10.0 / 12.0), id + ": duração")
			for pair in [[0.0, 0], [1.5 / 12.0, 1], [9.5 / 12.0, 9], [5.0, 9]]:
				var frame: AtlasTexture = sf.get_frame_texture("default", pair[1])
				eq(cat.call("effect_region", id, pair[0]), frame.region, "%s em %.2f s" % [id, pair[0]])
	_end()


func test_efeito_sem_animacao_continua_parado() -> void:
	_begin()
	var cat := _catalog(["effect_frames", "effect_duration", "effect_region"])
	if cat != null:
		for id in ["impacto", "tonto", "afogar", "nada"]:
			ok(cat.call("effect_frames", id) == null, id + ": sem animação")
			eq(cat.call("effect_duration", id), 0.0, id + ": duração")
			eq(cat.call("effect_region", id, 0.1), Rect2(), id + ": região")
		var data := _raw().duplicate(true)
		data["efeitos"]["latido"]["spriteframes"] = "res://assets/fx/latido/nao_existe.tres"
		var broken := _catalog([], _temp(data))
		ok(broken.call("effect_frames", "latido") == null, "animação ausente")
		ok(str(broken.call("effect_path", "latido")) != "", "a imagem parada continua")
	_clean()
	_end()


func test_efeito_animado_dura_a_animacao_inteira_e_o_parado_como_antes() -> void:
	_begin()
	var painter: RefCounted = BoardArtScript.new()
	painter.catalog = _catalog([])
	for id in ANIMATED:
		painter.reset()
		painter.add_effect(id, Vector2.ZERO)
		eq(painter.effects.size(), 1, id + ": entrou")
		painter.advance(0.8)
		eq(painter.effects.size(), 1, id + ": ainda toca em 0,8 s")
		painter.advance(0.4)
		eq(painter.effects.size(), 0, id + ": acabou em 1,2 s (sem laço)")
	painter.reset()
	painter.add_effect("impacto", Vector2.ZERO)
	painter.advance(0.5)
	eq(painter.effects.size(), 0, "efeito parado dura como antes")
	_end()


func test_efeito_some_suave_no_fim() -> void:
	_begin()
	var script: GDScript = BoardArtScript
	if not script.get_script_method_list().any(func(m): return m["name"] == "effect_alpha"):
		ok(false, "board_art.gd sem effect_alpha()")
	else:
		var d := 10.0 / 12.0
		ok(is_equal_approx(script.call("effect_alpha", d * 0.3, d), 1.0), "opaco no começo")
		var near_end: float = script.call("effect_alpha", d * 0.95, d)
		ok(near_end > 0.0 and near_end < 0.7, "quase sumindo no fim: %f" % near_end)
		ok(is_equal_approx(script.call("effect_alpha", d, d), 0.0), "sumiu")
		var last := 1.0
		for i in range(5, 21):
			var a: float = script.call("effect_alpha", d * i / 20.0, d)
			ok(a <= last + 0.001, "nunca volta a aparecer (%d/20)" % i)
			last = a
	_end()
