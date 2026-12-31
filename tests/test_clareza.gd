extends "res://tests/base_test.gd"
## P28 — Clareza: cartões (docs/CARTOES.md), estrelas como chave de capítulo (PROGRESSAO §17)
## e versão de lançamento (PROGRESSAO §18, INFINITO §9, DESAFIO §8).
## A API nova é acessada por nome (call/get/set) para o arquivo carregar antes do código.
## Todo corpo que liga `launch_override` roda dentro de `_with_launch`, que volta para -1.

const UiDriver = preload("res://tools/ui_driver.gd")
const Guardians = preload("res://scripts/data/guardians.gd")
const HintExamples = preload("res://scripts/ui/hint_examples.gd")

const PROFILE := "user://teste_clareza_perfil.cfg"
const SETTINGS := "user://teste_clareza_ajustes.cfg"
const LEGACY := "user://teste_clareza_sem_legado.cfg"
const KEYS := "user://teste_clareza_capitulos.json"
const CARDS := "res://data/cartoes.json"
const CARDS_DOC := "res://docs/CARTOES.md"
const BLOCK := "res://data/infinite/bloco_1.json"
const DAILY_LAUNCH := "res://data/daily/2027_lancamento.json"

const HIDDEN := ["mula", "lobisomem", "mae_de_ouro"]
const NINE := ["caramelo", "saci", "iara", "curupira", "batatao", "boitata", "cobra", "boto", "galafuz"]


# ---------------------------------------------------------------- helpers

func _script(path: String) -> GDScript:
	return load(path)


func _loader() -> GDScript:
	return _script("res://scripts/level_loader.gd")


func _econ() -> GDScript:
	return _script("res://scripts/progress/economy.gd")


func _infinite() -> GDScript:
	return _script("res://scripts/infinite/infinite.gd")


## true se o script tem todos os métodos; senão registra a falha.
func _has(s: GDScript, methods: Array) -> bool:
	var names: Array = s.get_script_method_list().map(func(m): return m["name"])
	var all := true
	for m in methods:
		if not names.has(m):
			ok(false, "%s sem a função '%s'" % [s.resource_path.get_file(), m])
			all = false
	return all


## Roda `body` com LevelLoader.launch_override = value e sempre volta para -1.
func _with_launch(value: int, body: Callable) -> void:
	var loader := _loader()
	if loader.get("launch_override") == null:
		ok(false, "LevelLoader sem a static var launch_override")
		return
	if not _has(loader, ["is_launch", "game_chapters"]):
		return
	loader.set("launch_override", value)
	body.call()
	loader.set("launch_override", -1)


func _erase(path: String) -> void:
	if FileAccess.file_exists(path):
		DirAccess.remove_absolute(path)


func _write(path: String, text: String) -> void:
	var f := FileAccess.open(path, FileAccess.WRITE)
	f.store_string(text)
	f.close()


func _json(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		ok(false, "arquivo %s não existe" % path)
		return {}
	var v: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	if not v is Dictionary:
		ok(false, "%s não é um objeto JSON" % path)
		return {}
	return v


func _cards() -> Dictionary:
	var out: Dictionary = _json(CARDS).get("cards", {})
	return out


func _app(clean := true) -> Control:
	if clean:
		_erase(PROFILE)
		_erase(SETTINGS)
	var app: Control = load("res://scenes/main.tscn").instantiate()
	app.profile_path = PROFILE
	app.legacy_path = LEGACY
	app.settings_path = SETTINGS
	app.today_override = "2027-01-04"
	var tree: SceneTree = Engine.get_main_loop()
	tree.root.add_child(app)
	app.game.instant = true
	return app


func _close(app: Control) -> void:
	app.get_parent().remove_child(app)
	app.free()
	Engine.time_scale = 1.0
	_erase(PROFILE)
	_erase(SETTINGS)


func _index_of(app: Control, id: String) -> int:
	for i in app.levels.size():
		if app.levels[i]["id"] == id:
			return i
	ok(false, "fase %s não achada" % id)
	return -1


## Libera a fase, joga a solução pré-calculada pela interface e resolve.
func _win_level(app: Control, id: String) -> void:
	var i := _index_of(app, id)
	if not app.profile.liberadas.has(id):
		app.profile.liberadas.append(id)
	app.play_level(i)
	var sol: Array = HintExamples.load_all()[id]
	UiDriver.place(app.game, sol)
	app.game.resolve()
	ok(app.game.overlay_title.text.contains("★"), "%s vencida" % id)


## Textos de todos os Labels vivos sob `root`.
func _labels(root: Node, out: Array = []) -> Array:
	if root.is_queued_for_deletion():
		return out
	if root is Label:
		out.append((root as Label).text)
	for c in root.get_children():
		_labels(c, out)
	return out


## Texto da linha do cartão na tela de jogo, ou null (com a falha registrada).
func _card_text(app: Control) -> Variant:
	if not ("card_label" in app.game):
		ok(false, "tela de jogo sem card_label")
		return null
	var label: Label = app.game.get("card_label")
	return label.text


## `n` casas válidas e distintas, uma para cada guardião de `types`.
func _spots(lv: Dictionary, types: Array) -> Array:
	var out: Array = []
	var placed: Array = []
	for t in types:
		var found := false
		for y in Rules.SIZE:
			for x in Rules.SIZE:
				var c := Vector2i(x, y)
				if not found and Rules.placement_error(lv, placed, t, c) == "":
					placed.append({"type": t, "cell": c, "dir": 0})
					out.append(c)
					found = true
	return out


# ---------------------------------------------------------------- cartões

func test_cartoes_sao_16_curtos_e_comecam_pelo_nome() -> void:
	var data := _json(CARDS)
	if data.is_empty():
		return
	eq(int(data.get("format", 0)), 1, "format 1")
	var cards: Dictionary = data.get("cards", {})
	eq(cards.size(), 16, "16 cartões")
	for gid in Guardians.GUARDIANS:
		var t := str(cards.get(gid, ""))
		var gname: String = Guardians.GUARDIANS[gid]["name"]
		ok(t.begins_with(gname + ":"), "%s começa pelo nome: '%s'" % [gid, t])
		ok(t.length() <= 70, "%s com %d caracteres (máximo 70)" % [gid, t.length()])
		ok(t.ends_with(".") and not t.contains("\n"), "%s é uma frase terminada em ponto" % gid)


func test_cartoes_do_json_sao_iguais_aos_do_documento() -> void:
	var doc := {}
	for line in FileAccess.get_file_as_string(CARDS_DOC).split("\n"):
		if line.begins_with("| `"):
			var cols: PackedStringArray = line.split("|")
			doc[cols[1].strip_edges().replace("`", "")] = cols[2].strip_edges()
	eq(doc.size(), 16, "CARTOES.md §2 tem 16 linhas")
	var cards := _cards()
	for gid in doc:
		eq(str(cards.get(gid, "")), str(doc[gid]), "cartão de %s igual ao CARTOES.md" % gid)


func test_selecionar_na_mao_mostra_o_cartao_sem_apagar_a_mensagem() -> void:
	var app := _app()
	app.set_mode("teste")
	app.play_level(_index_of(app, "c1-20"))
	var opening: Variant = _card_text(app)
	var cards := _cards()
	if opening != null:
		eq(opening, "", "vazio ao abrir a fase")
		var msg: String = app.game.msg_label.text
		var hand: Array = app.game.level["hand"]
		for gid in hand:
			app.game.select(gid)
			eq(_card_text(app), str(cards.get(gid, "sem cartão")), "cartão de %s" % gid)
		eq(app.game.msg_label.text, msg, "a linha de mensagem continua")
		app.play_level(_index_of(app, "p01"))
		eq(_card_text(app), "", "vazio ao abrir outra fase")
	_close(app)


func test_tocar_num_posicionado_mostra_o_cartao_sem_mudar_o_toque() -> void:
	var app := _app()
	app.set_mode("teste")
	var idx := -1
	for i in app.game_count:
		var h: Array = app.levels[i]["hand"]
		if h.has("caramelo") and h.size() >= 2:
			idx = i
			break
	app.play_level(idx)
	var game: Control = app.game
	var other := ""
	for gid in game.level["hand"]:
		if gid != "caramelo":
			other = gid
	var spots := _spots(game.level, ["caramelo", other])
	game.select("caramelo")
	game.tap_cell(spots[0])
	game.select(other)
	game.tap_cell(spots[1])
	var cards := _cards()
	# toque no selecionado direcional: gira, como hoje
	game.select("caramelo")
	var before: Dictionary = game.board.placements[game.placement_index("caramelo")].duplicate()
	game.tap_cell(spots[0])
	var after: Dictionary = game.board.placements[game.placement_index("caramelo")]
	eq(after["cell"], before["cell"], "casa não muda")
	eq(int(after["dir"]), (int(before["dir"]) + 1) % 4, "gira 1 vez")
	if _card_text(app) != null:
		eq(_card_text(app), str(cards.get("caramelo", "sem cartão")), "cartão ao girar")
		# toque num posicionado com outro selecionado: volta para a mão, como hoje
		game.select(other)
		game.tap_cell(spots[0])
		eq(game.placement_index("caramelo"), -1, "voltou para a mão")
		ok(game.placement_index(other) >= 0, "o outro continua no tabuleiro")
		eq(_card_text(app), str(cards.get("caramelo", "sem cartão")), "cartão do guardião tocado")
	_close(app)


func test_tocar_no_et_posicionado_reabre_o_alvo_e_mostra_o_cartao() -> void:
	var app := _app()
	app.settings.debug = true
	var idx := -1
	for i in range(app.game_count, app.levels.size()):
		if (app.levels[i]["hand"] as Array).has("et_varginha"):
			idx = i
			break
	ok(idx >= 0, "sandbox tem fase com o ET")
	app.play_level(idx)
	var game: Control = app.game
	var spot: Vector2i = _spots(game.level, ["et_varginha"])[0]
	game.select("et_varginha")
	game.tap_cell(spot)
	game.select("et_varginha")  # cancela a mira; o ET fica posicionado
	game.tap_cell(spot)
	eq(game.aiming, "et_varginha", "toque no ET reabre o alvo")
	eq(game.board.placements[0]["cell"], spot, "casa não muda")
	if _card_text(app) != null:
		eq(_card_text(app), str(_cards().get("et_varginha", "sem cartão")), "cartão do ET")
	_close(app)


func test_tela_guardioes_mostra_o_cartao_de_cada_um() -> void:
	var app := _app()
	app.open_guardians()
	var scr: Control = app.guardians_screen
	var cards := _cards()
	# P48 (CARTOES §8.8): o cartão agora aparece na página da carta (`card_text`) de cada guardião.
	if not scr.has_method("open_card") or not ("card_text" in scr):
		ok(false, "falta a página da carta (open_card/card_text) na tela Guardiões")
		_close(app)
		return
	for gid in _econ().get_script_constant_map()["GUARDIAN_ORDER"]:
		scr.call("open_card", gid)
		ok(cards.has(gid) and scr.get("card_gid") == gid and scr.card_text.text == cards[gid],
			"tela Guardiões sem o cartão de %s" % gid)
	_close(app)


# ---------------------------------------------------------------- estrelas como chave

func test_soma_de_estrelas_e_regra_da_chave() -> void:
	var econ := _econ()
	if not _has(econ, ["chapter_stars", "chapter_key_ok"]):
		return
	var ids := ["a", "b", "c", "d"]
	var stars := {"a": 2, "b": 9, "d": 1, "fora": 3}
	eq(econ.call("chapter_stars", stars, ids), 6, "soma só do capítulo, cada termo até 3")
	eq(econ.call("chapter_stars", {"a": -5}, ids), 0, "termo negativo vale 0")
	eq(econ.call("chapter_key_ok", {"d": 1}, ids, 0), true, "mínimo 0: basta vencer a última")
	eq(econ.call("chapter_key_ok", {"a": 3, "b": 3, "c": 3}, ids, 0), false, "última não vencida")
	eq(econ.call("chapter_key_ok", {"a": 3, "b": 3, "c": 3}, ids, 5), false, "soma basta, falta a última")
	eq(econ.call("chapter_key_ok", {"a": 3, "b": 3, "c": 2, "d": 1}, ids, 10), false, "9 de 10")
	eq(econ.call("chapter_key_ok", {"a": 3, "b": 3, "c": 3, "d": 1}, ids, 10), true, "10 de 10")
	var full := {"a": 3, "b": 3, "c": 3, "d": 3}
	eq(econ.call("chapter_key_ok", full, ids, 999), true, "mínimo impossível satura no máximo")
	eq(econ.call("chapter_key_ok", full, [], 0), false, "sem capítulo anterior")


func test_arquivo_de_minimos_e_leniente() -> void:
	var loader := _loader()
	if not _has(loader, ["load_min_stars", "game_chapters"]):
		return
	var chapters: Array = loader.call("game_chapters")
	var zeros := [0, 0, 0, 0]
	eq(Array(loader.call("load_min_stars", chapters)), zeros, "arquivo do jogo: todos 0")
	var data := _json("res://data/capitulos.json")
	eq(int(data.get("format", 0)), 1, "capitulos.json format 1")
	_erase(KEYS)
	eq(Array(loader.call("load_min_stars", chapters, KEYS)), zeros, "arquivo ausente")
	for bad in ["nao e json {", "[1, 2]", "{\"format\": 2, \"min_stars\": {\"cap1_mata\": 5}}",
			"{\"format\": 1, \"min_stars\": [5, 5]}", "{\"format\": 1}"]:
		_write(KEYS, bad)
		eq(Array(loader.call("load_min_stars", chapters, KEYS)), zeros, "arquivo ruim: " + bad)
	_write(KEYS, "{\"format\": 1, \"min_stars\": {\"cap0_prototipo\": 9, \"cap1_mata\": 2.0, \"cap2_rio\": -3}}")
	eq(Array(loader.call("load_min_stars", chapters, KEYS)), [0, 2, 0, 0], "índice 0 ignorado, 2.0 vale 2, negativo e ausente 0")
	_write(KEYS, "{\"format\": 1, \"min_stars\": {\"cap1_mata\": 2.5, \"cap2_rio\": \"7\", \"cap3_interior\": 12}}")
	eq(Array(loader.call("load_min_stars", chapters, KEYS)), [0, 0, 0, 12], "não inteiro vale 0")
	eq(Array(loader.call("load_min_stars", chapters.slice(0, 3), KEYS)), [0, 0, 0], "capítulo fora da lista é ignorado")
	_erase(KEYS)


func test_abrir_capitulos_respeita_o_minimo_e_nunca_tranca() -> void:
	var p := Profile.fresh("a1")
	if not p.has_method("open_chapters"):
		ok(false, "Profile sem open_chapters")
		return
	var chapters := [["a1", "a2"], ["b1", "b2"], ["c1"]]
	p.stars = {"a1": 1, "a2": 1}
	var rest: Dictionary = p.to_dict()
	eq(Array(p.call("open_chapters", chapters, [0, 5, 0])), [], "2 de 5 estrelas: fechado")
	eq(p.liberadas, ["a1"], "nada liberado")
	p.stars = {"a1": 3, "a2": 2}
	eq(Array(p.call("open_chapters", chapters, [0, 5, 0])), [1], "rejogar e subir estrelas abre")
	eq(p.liberadas, ["a1", "b1"], "primeira fase no fim de liberadas")
	eq(Array(p.call("open_chapters", chapters, [0, 5, 0])), [], "não abre de novo")
	eq(Array(p.call("open_chapters", chapters, [0, 6, 0])), [], "subir o mínimo não abre nada")
	eq(p.liberadas, ["a1", "b1"], "subir o mínimo nunca tranca")
	rest["stars"] = p.stars.duplicate()
	rest["liberadas"] = p.liberadas.duplicate()
	eq(p.to_dict(), rest, "não mexe em mais nada")
	var q := Profile.fresh("a1")
	q.stars = {"a2": 1, "b2": 1}
	eq(Array(q.call("open_chapters", chapters, [0, 0, 0])), [1, 2], "abre em ordem numa passada")
	eq(q.liberadas, ["a1", "b1", "c1"], "ordem de liberadas")


func test_minimo_zero_e_igual_a_progressao_de_hoje_pela_interface() -> void:
	var app := _app()
	_win_level(app, "c1-20")
	ok(app.profile.liberadas.has("c2-01"), "vencer c1-20 abre O Rio")
	eq(app.profile.liberadas, ["p01", "c1-01", "c1-20", "c2-01"], "entra logo depois, no fim")
	ok(not app.game.overlay_text.text.contains("Capítulo aberto"), "sem texto novo com mínimo 0")
	ok(not app.game.overlay_text.text.contains("para abrir"), "sem aviso de estrelas com mínimo 0")
	ok("min_stars" in app, "main sem a var min_stars")
	app.open_chapters()
	eq((app.trail.banner_labels[3] as Label).text, "Cap. 3 · O Interior\nbloqueado", "mínimo 0: texto de hoje")
	_close(app)


func test_perfil_carregado_abre_o_capitulo_devido() -> void:
	var p := Profile.fresh("p01")
	p.stars = {"c1-20": 1}
	p.liberadas = ["p01", "c1-20"]
	_erase(PROFILE)
	_erase(SETTINGS)
	p.save_to(PROFILE)
	var app := _app(false)
	ok(app.profile.liberadas.has("c2-01"), "abrir o jogo libera o capítulo já merecido")
	eq(app.profile.liberadas, ["p01", "c1-20", "c1-01", "c2-01"], "A Mata primeiro, depois O Rio")
	_close(app)


func test_chave_de_estrelas_na_tela_e_no_resultado() -> void:
	var app := _app()
	if not ("min_stars" in app):
		ok(false, "main sem a var min_stars")
		_close(app)
		return
	app.set("min_stars", [0, 0, 10, 0])
	app.profile.stars["c1-01"] = 2
	app.open_chapters()
	var cap2: Label = app.trail.banner_labels[2]
	eq(cap2.text, "Cap. 2 · O Rio\n★ 2/10 para abrir", "texto da chave")
	ok(app.trail.chapter_locked(2), "capítulo fechado")
	_win_level(app, "c1-20")
	ok(not app.profile.liberadas.has("c2-01"), "5 de 10: vencer a última não abre")
	ok(app.game.overlay_text.text.contains("Faltam 5 ★ em A Mata para abrir O Rio."),
		"aviso do que falta: " + app.game.overlay_text.text)
	for i in range(2, 7):
		app.profile.stars["c1-%02d" % i] = 1
	_win_level(app, "c1-01")
	ok(app.profile.liberadas.has("c2-01"), "rejogar até a soma bastar abre")
	ok(app.game.overlay_text.text.contains("Capítulo aberto: O Rio!"),
		"anúncio do capítulo: " + app.game.overlay_text.text)
	_close(app)


# ---------------------------------------------------------------- versão de lançamento

func test_lancamento_desligado_fica_igual_a_hoje() -> void:
	_with_launch(0, _body_off)
	var loader := _loader()
	if loader.get("launch_override") != null and _has(loader, ["is_launch"]):
		eq(loader.get("launch_override"), -1, "padrão -1")
		eq(loader.call("is_launch"), false, "sem a configuração, desligado")


func _body_off() -> void:
	var loader := _loader()
	var econ := _econ()
	var inf := _infinite()
	eq(loader.call("is_launch"), false, "override 0 desliga")
	eq(loader.call("game_chapters"), LevelLoader.GAME_CHAPTERS, "4 capítulos")
	eq(LevelLoader.load_game().size(), 70, "70 fases")
	if _has(econ, ["visible_guardians"]):
		eq(Array(econ.call("visible_guardians")), Array(econ.get_script_constant_map()["ROSTER"]), "16 guardiões")
	if _has(inf, ["total"]):
		eq(inf.call("total"), 300, "Infinito com 300")
	var lv := LevelLoader.load_daily("2027-01-04")
	ok(str(lv.get("path", "")).contains("/2027.json#"), "Desafio normal: " + str(lv.get("path", "")))


func test_lancamento_esconde_o_interior_e_os_tres_guardioes() -> void:
	_with_launch(1, _body_content)


func _body_content() -> void:
	var loader := _loader()
	var econ := _econ()
	eq(loader.call("is_launch"), true, "ligado")
	var chapters: Array = loader.call("game_chapters")
	eq(chapters.map(func(c): return c["name"]), ["Treino", "A Mata", "O Rio"], "sem O Interior")
	var levels := LevelLoader.load_game()
	eq(levels.size(), 50, "50 fases")
	ok(levels.all(func(lv): return int(lv["book"]) <= 2), "nenhuma fase do cap. 3")
	if not _has(econ, ["visible_guardians"]):
		return
	eq(Array(econ.get_script_constant_map().get("LAUNCH_HIDDEN", [])), HIDDEN, "LAUNCH_HIDDEN")
	eq(Array(econ.call("visible_guardians")), NINE, "9 guardiões na ordem fixa")
	var guardians := Economy.fresh_guardians()
	eq(guardians.size(), 16, "o perfil guarda os 16, mesmo os escondidos")
	for gid in HIDDEN + ["saci"]:
		guardians[gid]["fragments"] = 10
	eq(Economy.apply_unlocks(guardians, -1), ["saci"], "fragmentos não desbloqueiam os escondidos")


func test_lancamento_nas_telas_nao_mostra_interior_nem_escondidos() -> void:
	_with_launch(1, _body_screens)


func _body_screens() -> void:
	var app := _app()
	app.open_chapters()
	eq(app.trail.banner_labels.size(), 2, "2 capítulos na trilha")
	ok(app.trail.treino_btn != null and app.trail.treino_btn.visible, "botão do Treino visível")
	eq(app.chapter_last_ids(), ["p10", "c1-20", "c2-20"], "última fase de cada capítulo")
	eq(app.game_count, 50, "50 fases no jogo")
	app.open_guardians()
	var scr: Control = app.guardians_screen
	var cards := _cards()
	# P48 (CARTOES §8.8): nomes pelos `Nome` das miniaturas; os 3 escondidos ficam fora de `tiles`
	# e `open_card` neles não faz nada.
	if not ("tiles" in scr) or not scr.has_method("open_card"):
		ok(false, "falta a grade de miniaturas (tiles/open_card) na tela Guardiões")
		_close(app)
		return
	var names: Array = []
	for gid in scr.tiles:
		var nome: Node = (scr.tiles[gid] as Node).get_node_or_null("Nome")
		if nome is Label:
			names.append((nome as Label).text)
	for gid in NINE:
		ok(names.has(Guardians.GUARDIANS[gid]["name"]), "mostra " + gid)
	for gid in HIDDEN:
		ok(not names.has(Guardians.GUARDIANS[gid]["name"]), "esconde " + gid)
		ok(not scr.tiles.has(gid), "fora da grade " + gid)
		scr.call("open_card", gid)
		eq(scr.get("card_gid"), "", "open_card sem efeito em " + gid)
		var texts := _labels(scr)
		ok(not texts.has(cards.get(gid, "-")), "sem cartão de " + gid)
	for gid in HIDDEN:
		app.profile.guardians[gid]["fragments"] = 10
	_win_level(app, "c2-20")
	var t: String = app.game.overlay_text.text
	ok(t.contains("Cobra Grande"), "anuncia o desbloqueio do cap. 2: " + t)
	for word in ["Interior", "Mula", "Lobisomem", "Mãe-de-Ouro"]:
		ok(not t.contains(word), "resultado fala de %s: %s" % [word, t])
	ok(not app.game.overlay_next.visible, "c2-20 é a última fase do jogo")
	_close(app)


func test_lancamento_infinito_tem_200_fases() -> void:
	_with_launch(1, _body_infinite)


func _body_infinite() -> void:
	var inf := _infinite()
	if not _has(inf, ["total"]):
		return
	eq(inf.get_script_constant_map().get("LAUNCH_TOTAL", 0), 200, "LAUNCH_TOTAL")
	eq(inf.get_script_constant_map().get("TOTAL", 0), 300, "TOTAL não muda")
	eq(inf.call("total"), 200, "total() no lançamento")
	var levels: Array = _json(BLOCK).get("levels", [])
	var bad: Array = []
	for i in 200:
		var lv: Dictionary = levels[i]
		var hand_ok: bool = (lv["hand"] as Array).all(func(x): return NINE.has(x))
		var enemies_ok: bool = (lv["enemies"] as Array).all(func(e): return e["type"] != "influencer")
		if not hand_ok or not enemies_ok or str(lv.get("period", "dia")) != "dia":
			bad.append(lv["id"])
	eq(bad, [], "fases 1-200 só com o conteúdo do lançamento")
	var p := Profile.fresh("p01")
	p.inf_best = 199
	p.inf_current = 200
	Infinite.record_win(p, 200, 3)
	eq(p.inf_best, 200, "vence a 200")
	eq(p.inf_current, 200, "atual para na 200")
	var coins := p.coins
	Infinite.record_win(p, 201, 3)
	eq(p.inf_best, 200, "a 201 não existe")
	eq(p.coins, coins, "e não paga")
	# perfil vindo do build completo: melhor preservado, atual limitado a 200
	p.inf_best = 250
	p.inf_current = 251
	p.save_to(PROFILE)
	var back: Profile = Profile.load_from(PROFILE, ["p01"], LEGACY)["profile"]
	eq(back.inf_best, 250, "melhor não é cortado")
	eq(back.inf_current, 200, "atual = min(melhor + 1, 200)")
	_erase(PROFILE)


func test_lancamento_infinito_na_tela_termina_na_200() -> void:
	_with_launch(1, _body_infinite_screen)


func _body_infinite_screen() -> void:
	var app := _app()
	app.profile.stars["c1-20"] = 3
	app.profile.stars["c2-20"] = 3
	app.profile.inf_best = 199
	app.profile.inf_current = 200
	app.open_infinite()
	eq(app.current, "game", "abre a 200")
	var raw: Dictionary = _json(BLOCK)["levels"][199]
	var sol: Array = []
	for q in raw["meta"]["example"]:
		sol.append(g(str(q["type"]), int(q["x"]), int(q["y"]), int(q["dir"])))
	UiDriver.place(app.game, sol)
	app.game.resolve()
	var t: String = app.game.overlay_text.text
	ok(t.contains("Você venceu as 200 fases do Infinito!"), "texto do fim: " + t)
	eq(app.profile.inf_current, 200, "continua na 200")
	_close(app)


func test_lancamento_desafio_usa_arquivo_proprio_so_com_os_nove() -> void:
	_with_launch(1, _body_daily)


func _body_daily() -> void:
	var lv := LevelLoader.load_daily("2027-01-04")
	ok(not lv.has("error"), "carrega: " + str(lv.get("error", "")))
	ok(str(lv.get("path", "")).contains("/2027_lancamento.json#"), "lê o arquivo do lançamento: " + str(lv.get("path", "")))
	var levels: Array = _json(DAILY_LAUNCH).get("levels", [])
	eq(levels.size(), 365, "2027 inteiro")
	var bad: Array = []
	for i in levels.size():
		var d: Dictionary = levels[i]
		var hand: Array = d["hand"]
		var hand_ok: bool = hand.size() == 3 and hand.all(func(x): return NINE.has(x))
		var enemies_ok: bool = (d["enemies"] as Array).all(func(e): return e["type"] != "influencer")
		if not hand_ok or not enemies_ok or str(d.get("period", "dia")) != "dia" \
				or str(d["id"]) != "d" + str(d["date"]) or int(d["n"]) != i + 1:
			bad.append(d.get("date", i))
	eq(bad, [], "todos os dias dentro das regras do lançamento")
