extends "res://tests/base_test.gd"
## P68 — Tela de jogo sem atrapalhar (docs/CARTOES.md §7.7 a §7.12, casos P68-01 a P68-14).
## Escrito antes do código (TDD): enquanto a API nova não existe, cada teste falha por isso
## (nunca por acesso direto a algo ausente: tudo passa por `_need`, `_has` e `.call`).
## Só interface. `Rules.resolve`, goldens, hashes, fases e economia ficam iguais aos do P67.
##
## Contratos de CARTOES §7 usados aqui, sem inventar outros:
##   scripts/ui/balloon_layout.gd: GAP (6.0), PAD_Y (10.0),
##     place(full_h, compact_h, cells, msg_top, top_min) -> {side, compact, y}
##   game_screen.gd: static combo_text(n), left_text(n), count_text(n, zero, one, many),
##     shows_evo_row(testing, daily, guardians, hand); PREVIEW_TEXT; msg_plate, board_rect(),
##     goal_popup_side, goal_popup_compact, card_bubble_side, card_bubble_compact
##   main.gd: dev_options_visible(), can_quit(), feature_check
##   settings_screen.gd: cartões escondidos por dev_options_visible()
##
## Telas: 720×1280 e 1080×2400 (a janela raiz é redimensionada; o lógico fica 720×1280 e 720×1600).
##
## Medidas do `main` do P67 (commit 6b0c8a8), arte ligada, Progressão, `board.cell_size()` e
## `board.size.y` (largura sempre 684):
##   720×1280: c1-01 109/721 · c1-03 109/721 · c1-16 109/721 · c2-18 109/689 · c2-20 108/679
##             c3-19 103/647 · Desafio 109/801 · Infinito 109/742 · Modo Teste 109/721 · Nv2 109/721
##   1080×2400 (lógico 720×1600): 109/1041 · 109/1041 · 109/1041 · 109/1009 · 109/999 · 109/967
##             Desafio 109/1121 · Infinito 109/1062 · Modo Teste 109/1041 · Nv2 109/1041
##   Sem arte: cell_size 114 em todas.
## Medida do `msg_label` do P67 (c2-20 e c3-19 têm 2 linhas: altura 81; as outras, 39).

const UiDriver = preload("res://tools/ui_driver.gd")
const SimGame = preload("res://tests/fixtures/sim_game.gd")
const Econ = preload("res://scripts/progress/economy.gd")
const Kit = preload("res://scripts/ui/ui_kit.gd")
const HintExamples = preload("res://scripts/ui/hint_examples.gd")
const Daily = preload("res://scripts/daily/daily.gd")
const Guardians = preload("res://scripts/data/guardians.gd")
const BoardScript = preload("res://scripts/board.gd")

const GAME_SCRIPT := "res://scripts/ui/game_screen.gd"
const LAYOUT_SCRIPT := "res://scripts/ui/balloon_layout.gd"
const PROFILE := "user://teste_p68_perfil.cfg"
const SETTINGS := "user://teste_p68_ajustes.cfg"
const LEGACY := "user://teste_p68_sem_legado.cfg"
const TELEMETRY := "user://teste_p68_ajustes_telemetria.cfg"
const DAY := "2027-01-04"
const SCREEN := Vector2i(720, 1280)
const TALL := Vector2i(1080, 2400)
const SIZES := [Vector2i(720, 1280), Vector2i(1080, 2400)]
const TOL := 0.6

const PREVIEW_NEW := "Prévia: só este guardião, sem os outros."
const PREVIEW_OLD := "Sozinho, faria isto."
const WARN := "Com evoluído: vale no máximo ★."
const RESOLVE_SHA := "e16ab2e3c7f3635562108bfd24a78a76ce2a65af4134f7c714d69954ceabbd1d"  # P67
const GOLDEN := "res://tests/golden/prototipo.json"
const GOLDEN_SHA := "04ca1692848e5f4c2f369987da0f2911dba050cb4ae0a0606f43469579763a46"  # sem \r

## As telas da matriz P68-04. "daily" e "infinito" são os modos.
const MATRIX := ["c1-01", "c1-03", "c1-16", "c2-18", "c2-20", "c3-19", "daily", "infinito"]

## Medidas do P67 (arte ligada): tela -> {cell, height}; ver o cabeçalho.
const P67_720 := {"c1-01": [109.0, 721.0], "c1-03": [109.0, 721.0], "c1-16": [109.0, 721.0],
	"c2-18": [109.0, 689.0], "c2-20": [108.0, 679.0], "c3-19": [103.0, 647.0],
	"daily": [109.0, 801.0], "infinito": [109.0, 742.0]}
const P67_TALL := {"c1-01": [109.0, 1041.0], "c1-03": [109.0, 1041.0], "c1-16": [109.0, 1041.0],
	"c2-18": [109.0, 1009.0], "c2-20": [109.0, 999.0], "c3-19": [109.0, 967.0],
	"daily": [109.0, 1121.0], "infinito": [109.0, 1062.0]}

var _old_size := Vector2i.ZERO


# ================================================================ apoio

func _tree() -> SceneTree:
	return Engine.get_main_loop()


func _erase(path: String) -> void:
	if FileAccess.file_exists(path):
		DirAccess.remove_absolute(path)


func _clean() -> void:
	for f in [PROFILE, SETTINGS, TELEMETRY]:
		_erase(f)


## Perfil novo, Progressão, arte `art`, tela `size`; `props` vai para o main antes de entrar
## na árvore (ex.: feature_check).
func _app(size := SCREEN, art := true, props := {}) -> Control:
	_clean()
	_old_size = _tree().root.size
	_tree().root.size = size
	var app: Control = load("res://scenes/main.tscn").instantiate()
	app.profile_path = PROFILE
	app.legacy_path = LEGACY
	app.settings_path = SETTINGS
	app.today_override = DAY
	for k in props:
		ok(k in app, "main.gd sem a variável " + k)
		if k in app:
			app.set(k, props[k])
	_tree().root.add_child(app)
	app.game.instant = true
	app.settings.arte = art
	app.apply_art()
	app.set_mode(Econ.MODE_PROGRESSION)
	app.settings.show_reach = true
	return app


func _close(app: Control) -> void:
	app.get_parent().remove_child(app)
	app.free()
	Engine.time_scale = 1.0
	Kit.set_art(false)
	if _old_size != Vector2i.ZERO:
		_tree().root.size = _old_size
	_clean()


func _sim(app: Control) -> Control:
	var sim: Control = SimGame.new()
	app.add_child(sim)
	sim.setup(app)
	sim.instant = false
	return sim


func _layout(root: Node, passes: int = 6) -> void:
	for i in passes:
		_layout_pass(root)


func _layout_pass(n: Node) -> void:
	if n is Control and n.get_parent() is Control and not (n.get_parent() is Container):
		var c: Control = n
		if c.anchor_left == 0 and c.anchor_top == 0 and c.anchor_right == 1 and c.anchor_bottom == 1:
			c.set_offsets_preset(Control.PRESET_FULL_RECT)
	if n is Label:
		(n as Label).get_line_count()
		(n as Control).update_minimum_size()
	if n is Container:
		n.notification(Container.NOTIFICATION_SORT_CHILDREN)
	for ch in n.get_children():
		_layout_pass(ch)


func _index_of(app: Control, id: String) -> int:
	for i in app.levels.size():
		if app.levels[i]["id"] == id:
			return i
	ok(false, "fase %s não achada" % id)
	return -1


func _near(a: float, b: float, msg: String, tol := TOL) -> void:
	checks += 1
	if absf(a - b) > tol:
		erros.append("%s (esperado %.2f, veio %.2f)" % [msg, b, a])


func _gscript() -> GDScript:
	var s: GDScript = load(GAME_SCRIPT)
	if s == null:
		ok(false, "game_screen.gd não carregou")
	return s


func _lscript() -> GDScript:
	if not ResourceLoader.exists(LAYOUT_SCRIPT):
		ok(false, "scripts/ui/balloon_layout.gd não existe")
		return null
	var s: GDScript = load(LAYOUT_SCRIPT)
	if s == null:
		ok(false, "balloon_layout.gd não carregou")
	return s


func _has(s: GDScript, methods: Array) -> bool:
	if s == null:
		return false
	var names: Array = s.get_script_method_list().map(func(m): return str(m["name"]))
	var all := true
	for m in methods:
		if not names.has(m):
			ok(false, "%s sem a função '%s'" % [s.resource_path.get_file(), m])
			all = false
	return all


## Chama uma função estática da tela de jogo; null (e falha registrada) se ela não existe.
func _gcall(fn: String, args: Array) -> Variant:
	var s := _gscript()
	if not _has(s, [fn]):
		return null
	return s.callv(fn, args)


## true se a tela tem todos os campos e métodos; senão registra a falha.
func _need(obj: Object, names: Array) -> bool:
	var all := true
	for n in names:
		if not (n in obj) and not obj.has_method(n):
			ok(false, "tela Jogo sem '%s'" % n)
			all = false
	return all


const BALLOON_API := ["msg_plate", "board_rect", "goal_popup", "card_bubble", "goal_popup_side",
	"goal_popup_compact", "card_bubble_side", "card_bubble_compact", "hand_bar", "action_row"]


func _open_campaign(app: Control, id: String) -> Control:
	if not app.profile.liberadas.has(id):
		app.profile.liberadas.append(id)
	app.play_level(_index_of(app, id))
	_layout(app)
	eq(str(app.game.level.get("id", "")), id, "abriu a fase " + id)
	return app.game


## Abre uma tela da matriz P68-04 e deixa o layout resolvido.
func _open_screen(app: Control, key: String) -> Control:
	match key:
		"daily":
			app.open_daily()
			ok(app.game.daily_mode, "Desafio aberto")
			_layout(app)
			return app.game
		"infinito":
			app.play_infinite(1)
			ok(app.game.infinite_mode, "Infinito aberto")
			_layout(app)
			return app.game
		_:
			return _open_campaign(app, key)


func _example(game: Control) -> Array:
	var id := str(game.level.get("id", ""))
	var hints: Dictionary = HintExamples.load_all()
	if hints.has(id):
		return (hints[id] as Array).duplicate(true)
	return (Rules.solve(game.level, 1)["example"] as Array).duplicate(true)


func _visible_buttons(root: Node, out: Array = []) -> Array:
	if root is Button and (root as Button).is_visible_in_tree():
		out.append(root)
	for ch in root.get_children():
		_visible_buttons(ch, out)
	return out


func _labels(root: Node, out: Array = []) -> Array:
	if root is Label:
		out.append(root)
	for c in root.get_children():
		_labels(c, out)
	return out


func _label_with(root: Node, text: String) -> Label:
	for l in _labels(root):
		if (l as Label).text == text:
			return l
	return null


func _shown(n: Variant) -> bool:
	return n is CanvasItem and (n as CanvasItem).is_visible_in_tree()


func _lv(inimigos: Array, mao: Array, hint := "teste") -> Dictionary:
	var mapa: Array = []
	for y in 6:
		mapa.append("......")
	var es: Array = []
	for e in inimigos:
		es.append({"type": e[0], "x": e[1], "y": e[2]})
	return {
		"id": "t-p68", "name": "teste", "hint": hint, "book": 0, "number": 1, "n": 1,
		"map": mapa, "enemies": es, "hand": mao, "par": mao.size(), "period": "dia",
	}


func _open_custom(app: Control, game: Control, lv: Dictionary) -> void:
	game.level_index = 0
	game._show_level(lv)
	app.call("_show", "game")
	_layout(app)


func _evolve(app: Control, gid: String, lvl: int) -> void:
	app.profile.guardians[gid]["unlocked"] = true
	app.profile.guardians[gid]["level"] = lvl


## Caramelo vence o lenhador (3,2) em Poder 1 (combo 1 ou mais).
func _vitoria() -> Dictionary:
	return {"lv": _lv([["lenhador", 3, 2]], ["caramelo"]), "pl": [g("caramelo", 0, 2, DIREITA)]}


## O grileiro (2 de vida) leva o latido e sobra: 1 vivo.
func _derrota() -> Dictionary:
	return {"lv": _lv([["grileiro", 3, 2]], ["caramelo"]), "pl": [g("caramelo", 0, 2, DIREITA)]}


## Vence a c1-05 pela 1ª vez no sim (relógio simulado) com o Resultado aberto.
func _win_c105(app: Control) -> Control:
	var i := _index_of(app, "c1-05")
	if not app.profile.liberadas.has("c1-05"):
		app.profile.liberadas.append("c1-05")
	app.profile.coins = 420
	var sim := _sim(app)
	sim.start_level(i)
	_layout(app)
	UiDriver.place(sim, HintExamples.load_all()["c1-05"])
	sim.resolve()
	sim.run_all()
	_layout(app)
	return sim


# ================================================================ verificações de balão

## Zonas da §7.7 e o que o balão não pode cobrir. `which` = "goal" ou "card".
func _balloon_checks(game: Control, which: String, tag: String) -> void:
	var bubble: Control = game.get(which + "_popup" if which == "goal" else "card_bubble")
	var side: String = str(game.get(which + "_popup_side" if which == "goal" else "card_bubble_side"))
	var compact: bool = bool(game.get(which + "_popup_compact" if which == "goal" else "card_bubble_compact"))
	ok(bubble.visible, tag + ": balão visível")
	if not bubble.visible:
		return
	var r: Rect2 = bubble.get_global_rect()
	var cells: Rect2 = game.board_rect()
	var msg_top: float = (game.msg_plate as Control).get_global_rect().position.y
	var top_min: float = game.get_global_rect().position.y + Kit.MARGIN
	var gap := 6.0
	ok(side == "lower" or side == "upper", "%s: lado '%s' (lower ou upper)" % [tag, side])
	ok(not r.intersects(cells), "%s: não cruza as 36 casas (%s x %s)" % [tag, str(r), str(cells)])
	ok(not r.intersects((game.msg_plate as Control).get_global_rect()), tag + ": não cobre a msg_plate")
	ok(not r.intersects((game.hand_bar as Control).get_global_rect()), tag + ": não cobre a mão")
	ok(not r.intersects((game.action_row as Control).get_global_rect()), tag + ": não cobre as ações")
	for b in [game.clear_btn, game.hint_btn, game.resolve_btn]:
		var btn: Button = b
		if btn.is_visible_in_tree():
			ok(not r.intersects(btn.get_global_rect()), "%s: não cobre '%s'" % [tag, btn.text])
	if side == "lower":
		ok(r.position.y >= cells.end.y + gap - TOL, "%s: lower começa depois das casas + GAP" % tag)
		ok(r.end.y <= msg_top - gap + TOL, "%s: lower termina GAP acima da msg_plate" % tag)
	elif side == "upper":
		ok(r.end.y <= cells.position.y - gap + TOL, "%s: upper termina GAP acima da grade" % tag)
		ok(r.position.y >= top_min - TOL, "%s: upper dentro da tela (top_min)" % tag)
	ok(r.position.x >= Kit.MARGIN - TOL and r.end.x <= game.get_global_rect().end.x - Kit.MARGIN + TOL, tag + ": na largura da tela")
	# o lado e o y são os de BalloonLayout.place com a altura medida (balão inteiro)
	var ls := _lscript()
	if ls != null and _has(ls, ["place"]) and not compact:
		var got: Dictionary = ls.call("place", r.size.y, r.size.y, cells, msg_top, top_min)
		eq(str(got.get("side", "")), side, tag + ": lado = BalloonLayout.place")
		_near(float(got.get("y", -1.0)), r.position.y, tag + ": y = BalloonLayout.place", 1.0)
		eq(bool(got.get("compact", true)), false, tag + ": place não pede compacto")
	# o compacto só esconde a linha de cima
	var top_label: Label = game.band_label if which == "goal" else game.preview_label
	if compact:
		ok(not top_label.visible, tag + ": compacto esconde a linha de cima")
	elif which == "goal":
		ok(top_label.visible, tag + ": objetivo inteiro mostra a linha 1")


func _both_sizes(fn: Callable) -> void:
	for size in SIZES:
		fn.call(size)


# ================================================================ P68-01 plurais (puro)

func test_combo_text_com_0_1_e_2() -> void:  # P68-01
	eq(_gcall("combo_text", [0]), "Combo: nenhum golpe.", "0 golpes")
	eq(_gcall("combo_text", [1]), "Combo: 1 golpe.", "1 golpe")
	eq(_gcall("combo_text", [2]), "Combo: 2 golpes.", "2 golpes")
	eq(_gcall("combo_text", [7]), "Combo: 7 golpes.", "7 golpes")
	eq(_gcall("combo_text", [-1]), _gcall("combo_text", [0]), "n negativo = 0")
	eq(_gcall("combo_text", [2]), _gcall("combo_text", [2]), "mesma entrada, mesma saída")


func test_left_text_com_0_1_e_2() -> void:  # P68-01
	eq(_gcall("left_text", [0]), "Nenhum invasor de pé.", "0 invasores")
	eq(_gcall("left_text", [1]), "Sobrou 1 invasor de pé.", "1 invasor")
	eq(_gcall("left_text", [2]), "Sobraram 2 invasores de pé.", "2 invasores")
	eq(_gcall("left_text", [12]), "Sobraram 12 invasores de pé.", "12 invasores")
	eq(_gcall("left_text", [-3]), _gcall("left_text", [0]), "n negativo = 0")


func test_count_text_escolhe_zero_um_ou_varios() -> void:  # P68-01
	var z := "nada"
	var o := "um só"
	var m := "%d coisas"
	eq(_gcall("count_text", [0, z, o, m]), "nada", "zero")
	eq(_gcall("count_text", [-5, z, o, m]), "nada", "negativo")
	eq(_gcall("count_text", [1, z, o, m]), "um só", "um")
	eq(_gcall("count_text", [2, z, o, m]), "2 coisas", "muitos")
	eq(_gcall("count_text", [9, z, o, m]), "9 coisas", "muitos (9)")


func _gd_files(dir: String, out: Array = []) -> Array:
	var d := DirAccess.open(dir)
	if d == null:
		return out
	for f in d.get_files():
		if f.ends_with(".gd"):
			out.append(dir.path_join(f))
	for sub in d.get_directories():
		_gd_files(dir.path_join(sub), out)
	return out


func test_nenhum_plural_com_parenteses_e_o_literal_do_combo_so_uma_vez() -> void:  # P68-01
	var combo_literals := 0
	var re := RegEx.new()
	re.compile("\"[^\"\\n]*[a-zà-ú]\\((es|s)\\)[^\"\\n]*\"")
	var bad: Array = []
	for f in _gd_files("res://scripts"):
		var txt := FileAccess.get_file_as_string(f)
		combo_literals += txt.count("Combo: %d golpes.")
		for line in txt.split("\n"):
			if line.strip_edges().begins_with("#"):
				continue
			if re.search(line) != null:
				bad.append("%s: %s" % [f.get_file(), line.strip_edges()])
	eq(bad, [], "texto de interface com plural entre parênteses")
	eq(combo_literals, 1, "o literal 'Combo: %d golpes.' aparece uma vez só (dentro de combo_text)")


# ================================================================ P68-01/02 plurais na tela

func test_desafio_perdido_sem_dano_mostra_combo_nenhum_golpe_nos_dois_paineis() -> void:  # P68-02
	var app := _app()
	var game: Control = app.game
	var lv: Dictionary = Daily.level_for(DAY)
	game.start_daily(DAY, lv)
	app.call("_show", "game")
	_layout(app)
	var gid: String = lv["hand"][0]
	var found: Array = []
	for y in 6:
		for x in 6:
			for d in 4:
				if not found.is_empty() or Rules.placement_error(lv, [], gid, Vector2i(x, y)) != "":
					continue
				var p := [g(gid, x, y, d)]
				var res: Dictionary = Daily.make_result(lv, p)
				if not res["win"] and int(res["combo"]) == 0:
					found = p
	ok(not found.is_empty(), "achou uma jogada do Desafio que perde sem nenhum golpe")
	if found.is_empty():
		_close(app)
		return
	var alive: int = (Daily.make_result(lv, found)["alive"] as Array).size()
	UiDriver.place(game, found)
	game.resolve()
	ok(game.overlay.visible, "painel do resultado")
	ok(game.overlay_text.text.contains("Combo: nenhum golpe."), "resultado: Combo: nenhum golpe. (veio: %s)" % game.overlay_text.text)
	ok(not game.overlay_text.text.contains("0 golpes"), "resultado: sem '0 golpes'")
	var left := "Sobrou 1 invasor de pé." if alive == 1 else "Sobraram %d invasores de pé." % alive
	ok(game.overlay_text.text.contains(left), "resultado: '%s' (veio: %s)" % [left, game.overlay_text.text])
	game.show_daily_saved(DAY, lv)
	ok(game.overlay_text.text.contains("Combo: nenhum golpe."), "já jogado: Combo: nenhum golpe. (veio: %s)" % game.overlay_text.text)
	_close(app)


func test_infinito_perdido_com_1_e_com_2_vivos() -> void:  # P68-02
	var app := _app()
	var game: Control = app.game
	var um := _derrota()
	game.start_infinite(um["lv"])
	app.call("_show", "game")
	UiDriver.place(game, um["pl"])
	game.resolve()
	eq(game.overlay_text.text, "Sobrou 1 invasor de pé.", "1 vivo")
	game.retry()
	var dois_lv := _lv([["grileiro", 3, 2], ["grileiro", 5, 5]], ["caramelo"])
	var vivos := 0
	for e in Rules.resolve(dois_lv, um["pl"], 1)["enemies"]:
		if e["alive"]:
			vivos += 1
	eq(vivos, 2, "a jogada deixa 2 vivos")
	game.start_infinite(dois_lv)
	app.call("_show", "game")
	UiDriver.place(game, um["pl"])
	game.resolve()
	eq(game.overlay_text.text, "Sobraram 2 invasores de pé.", "2 vivos")
	_close(app)


func test_vitoria_da_campanha_com_combo_1_usa_o_singular() -> void:  # P68-02
	var app := _app()
	var game: Control = app.game
	var c := _vitoria()
	var combo := int(Rules.resolve(c["lv"], c["pl"], 1)["combo"])
	ok(combo >= 1, "a vitória tem combo (%d)" % combo)
	_open_custom(app, game, c["lv"])
	UiDriver.place(game, c["pl"])
	game.resolve()
	ok(game.overlay.visible and game.overlay_title.text.contains("★"), "vitória")
	var expect := "Combo: 1 golpe." if combo == 1 else "Combo: %d golpes." % combo
	ok(game.overlay_text.text.contains(expect), "'%s' no painel (veio: %s)" % [expect, game.overlay_text.text])
	ok(not game.overlay_text.text.contains("1 golpes"), "nunca '1 golpes'")
	eq(game.overlay_text.text.contains(str(_gcall("combo_text", [combo]))), true, "= combo_text(result[\"combo\"])")
	_close(app)


# ================================================================ P68-03 prévia

func test_previa_tem_o_texto_novo_e_o_antigo_nao_existe_mais() -> void:  # P68-03
	var s := _gscript()
	var consts: Dictionary = s.get_script_constant_map()
	eq(consts.get("PREVIEW_TEXT", ""), PREVIEW_NEW, "PREVIEW_TEXT")
	eq(str(consts.get("PREVIEW_TEXT", "")).length(), 40, "40 caracteres")
	var old_found: Array = []
	for f in _gd_files("res://scripts"):
		if FileAccess.get_file_as_string(f).contains(PREVIEW_OLD):
			old_found.append(f.get_file())
	eq(old_found, [], "a legenda antiga não aparece em scripts/")


func test_previa_cabe_inteira_em_uma_linha_no_balao() -> void:  # P68-03
	var app := _app()
	var game := _open_campaign(app, "c1-05")
	if not _need(game, BALLOON_API):
		_close(app)
		return
	game.select("caramelo")
	# a prévia só existe depois de posicionar: primeira casa livre com prévia não vazia
	for y in range(5, -1, -1):
		for x in 6:
			if not game.board.preview.is_empty():
				break
			var c := Vector2i(x, y)
			if Rules.placement_error(game.level, game.board.placements, "caramelo", c, game.placement_index("caramelo")) == "":
				game.tap_cell(c)
				if game.board.preview.is_empty():
					game.tap_cell(c)  # sai da casa (volta para a mão) e tenta a próxima
					game.select("caramelo")
	ok(not game.board.preview.is_empty(), "o Caramelo posicionado gera prévia")
	_layout(app)
	eq(game.preview_label.text, PREVIEW_NEW, "legenda no balão com o alcance ligado")
	ok(game.preview_label.visible, "legenda visível")
	eq(game.preview_label.get_line_count(), 1, "em 1 linha")
	eq(game.preview_label.get_visible_line_count(), game.preview_label.get_line_count(), "inteira")
	_close(app)


# ================================================================ P68-12 Sair

func test_sair_escondido_no_android() -> void:  # P68-12
	var app := _app(SCREEN, true, {"feature_check": func(f: String) -> bool: return f == "android"})
	eq(app.can_quit(), false, "can_quit() no Android")
	var quit: Variant = app.home.get("quit_btn")
	ok(quit is Button, "quit_btn existe")
	if quit is Button:
		ok(not (quit as Button).visible, "Sair escondido no Android")
	_close(app)


func test_sair_visivel_no_pc_e_escondido_em_ios_e_web() -> void:  # P68-12
	for feature in ["", "windows", "linux", "macos"]:
		var app := _app(SCREEN, true, {"feature_check": func(f: String) -> bool: return feature != "" and f == feature})
		eq(app.can_quit(), true, "can_quit() no PC (%s)" % feature)
		var quit: Variant = app.home.get("quit_btn")
		ok(quit is Button and (quit as Button).visible, "Sair visível no PC (%s)" % feature)
		_close(app)
	for feature in ["ios", "web"]:
		var app := _app(SCREEN, true, {"feature_check": func(f: String) -> bool: return f == feature})
		eq(app.can_quit(), false, "can_quit() em %s" % feature)
		var quit: Variant = app.home.get("quit_btn")
		ok(quit is Button and not (quit as Button).visible, "Sair escondido em %s" % feature)
		_close(app)


# ================================================================ P68-11 opções de desenvolvimento

func _tags(list: Array) -> Callable:
	return func(f: String) -> bool: return list.has(f)


func test_dev_options_visible_por_tag() -> void:  # P68-11
	var cases := [[[], true], [["teste_humano"], false], [["lancamento"], false],
		[["teste_humano", "lancamento"], false], [["windows"], true], [["android"], true]]
	for c in cases:
		var tags: Array = c[0]
		var app := _app(SCREEN, true, {"feature_check": _tags(tags)})
		if not app.has_method("dev_options_visible"):
			ok(false, "main.gd sem dev_options_visible()")
			_close(app)
			return
		eq(app.call("dev_options_visible"), c[1], "dev_options_visible() com %s" % str(tags))
		_close(app)


## Visibilidade (na árvore) de cada peça da tela Configurações.
func _settings_state(app: Control) -> Dictionary:
	app.open_settings()
	var sc: Control = app.settings_screen
	var mode_btn: Button = sc.mode_buttons[Econ.MODE_PROGRESSION]
	return {
		"modo_cartao": _shown(_label_with(sc, "Modo de jogo")) and _shown(mode_btn),
		"arte": _shown(sc.art_btn),
		"arte_nota": _shown(_label_with(sc, "Desligada: tabuleiro em formas e letras.")),
		"debug_cartao": _shown(_label_with(sc, "Modo debug")) and _shown(sc.debug_btn),
		"dados_cartao": _shown(_label_with(sc, "Dados do teste")),
		"exportar": _shown(sc.export_btn),
		"apagar": _shown(sc.erase_btn),
		"alcance": _shown(sc.reach_btn),
		"visual_cartao": _shown(_label_with(sc, "Visual")),
		"velocidade": _shown(sc.speed_buttons[1]),
		"som": _shown(sc.mute_btn),
		"ritmo": _shown(sc.drag_btn),
	}


## `test_card`: o cartão "Dados do teste" não existe na versão da loja (só `lancamento`).
func _expect_dev(state: Dictionary, shown: bool, tag: String, test_card := true) -> void:
	for k in ["modo_cartao", "arte", "arte_nota", "debug_cartao"]:
		eq(state[k], shown, "%s: %s %s" % [tag, k, "visível" if shown else "escondido"])
	for k in ["dados_cartao", "exportar", "apagar"]:
		eq(state[k], test_card, "%s: %s %s" % [tag, k, "visível" if test_card else "escondido"])
	for k in ["alcance", "visual_cartao", "velocidade", "som", "ritmo"]:
		eq(state[k], true, "%s: %s continua visível" % [tag, k])


func test_configuracoes_no_editor_mostram_modo_arte_e_debug() -> void:  # P68-11
	var app := _app(SCREEN, true, {"feature_check": _tags([])})
	_expect_dev(_settings_state(app), true, "editor")
	_close(app)


func test_configuracoes_escondem_modo_arte_e_debug_com_teste_humano() -> void:  # P68-11
	var app := _app(SCREEN, true, {"feature_check": _tags(["teste_humano"])})
	_expect_dev(_settings_state(app), false, "teste_humano")
	_close(app)


func test_configuracoes_escondem_modo_arte_e_debug_com_lancamento() -> void:  # P68-11
	var app := _app(SCREEN, true, {"feature_check": _tags(["lancamento"])})
	_expect_dev(_settings_state(app), false, "lancamento", false)
	var both := _app(SCREEN, true, {"feature_check": _tags(["teste_humano", "lancamento"])})
	_expect_dev(_settings_state(both), false, "as duas tags")
	_close(both)
	_close(app)


func test_configuracoes_conferem_a_tag_a_cada_abertura() -> void:  # P68-11 ("setup e refresh()")
	var app := _app(SCREEN, true, {"feature_check": _tags([])})
	_expect_dev(_settings_state(app), true, "começa no editor")
	app.feature_check = _tags(["teste_humano"])
	_expect_dev(_settings_state(app), false, "tag ligada depois")
	app.feature_check = _tags([])
	_expect_dev(_settings_state(app), true, "tag desligada de novo")
	_close(app)


func test_dados_do_teste_visivel_com_teste_humano() -> void:  # P68-11
	var app := _app(SCREEN, true, {"feature_check": _tags(["teste_humano"])})
	app.open_settings()
	var sc: Control = app.settings_screen
	ok(_shown(_label_with(sc, "Dados do teste")), "cartão Dados do teste")
	ok(_shown(sc.telemetry_btn), "registrar")
	ok(_shown(sc.export_btn), "exportar")
	eq(sc.export_btn.text, "Exportar dados do teste", "texto do botão de exportar")
	ok(_shown(sc.erase_btn), "apagar")
	ok(_shown(sc.reach_btn), "Mostrar alcance")
	ok(_shown(sc.speed_buttons[1]) and _shown(sc.speed_buttons[2]), "Velocidade padrão da resolução")
	_close(app)


func test_a_string_teste_humano_so_aparece_em_main_gd() -> void:  # P68-11
	var with_tag: Array = []
	for f in _gd_files("res://scripts"):
		if FileAccess.get_file_as_string(f).contains("teste_humano"):
			with_tag.append(f.get_file())
	eq(with_tag, ["main.gd"], "arquivos de scripts/ com a string teste_humano")


func test_aparelho_novo_sem_debug_sem_placa_de_modo_e_sem_sandbox() -> void:  # P68-11
	_clean()
	var s = load("res://scripts/ui/settings.gd").new()
	eq(s.debug, false, "Settings.new(): debug desligado")
	eq(s.arte, true, "Settings.new(): arte ligada")
	var app := _app()
	app.settings.arte = true
	app.settings.debug = false
	app.open_home()
	app.home.refresh()
	eq(app.profile.mode, Econ.MODE_PROGRESSION, "perfil novo em Progressão")
	ok(not app.home.mode_plate.visible, "placa 'Modo: Progressão · debug' escondida")
	eq(app.chapter_count(), app.game_chapter_count(), "sem Sandbox na contagem de capítulos")
	app.open_trail()
	var tb: Variant = app.trail.get("sandbox_btn")
	ok(tb is Button and not (tb as Button).visible, "botão Sandbox escondido sem Debug")
	if tb is Button:
		eq((tb as Button).text, "Sandbox", "o Sandbox continua com o nome Sandbox")
	_close(app)


# ================================================================ P68-13 vitória: Próxima fase

func _check_win_panel(sim: Control, tag: String) -> void:
	var next: Button = sim.overlay_next
	var retry: Button = sim.retry_btn
	var list: Button = sim.list_btn
	ok(next.is_visible_in_tree(), tag + ": Próxima fase visível")
	eq(next.text, "Próxima fase", tag + ": texto")
	eq(next.theme_type_variation, StringName(Kit.PRIMARY), tag + ": Próxima fase é PRIMARY")
	ok(next.size.y > retry.size.y, "%s: Próxima mais alta que Tentar de novo (%.0f > %.0f)" % [tag, next.size.y, retry.size.y])
	ok(next.size.y > list.size.y, "%s: Próxima mais alta que Trilha (%.0f > %.0f)" % [tag, next.size.y, list.size.y])
	ok(next.size.x > retry.size.x, "%s: Próxima mais larga que Tentar de novo" % tag)
	ok(next.size.x > list.size.x, "%s: Próxima mais larga que Trilha" % tag)
	var nr := next.get_global_rect()
	for b in _visible_buttons(sim.overlay):
		var bt: Button = b
		if bt == next:
			continue
		var br := bt.get_global_rect()
		ok(br.end.y <= nr.position.y + TOL or br.position.y >= nr.end.y - TOL, "%s: '%s' fora da faixa vertical da Próxima" % [tag, bt.text])
	_near(retry.get_global_rect().position.y, list.get_global_rect().position.y, tag + ": Tentar de novo e Trilha na mesma linha", 1.0)
	ok(retry.get_global_rect().position.y >= nr.end.y - TOL, tag + ": os dois ficam abaixo da Próxima")
	ok(list.get_global_rect().position.y >= nr.end.y - TOL, tag + ": Trilha abaixo da Próxima")
	_near(retry.size.x, list.size.x, tag + ": mesma largura", 1.0)
	# sem corte
	for b in _visible_buttons(sim.overlay):
		var bt: Button = b
		var ms := bt.get_combined_minimum_size()
		ok(bt.size.x + TOL >= ms.x and bt.size.y + TOL >= ms.y, "%s: '%s' sem corte (%s < %s)" % [tag, bt.text, str(bt.size), str(ms)])
		var r := bt.get_global_rect()
		var view: Vector2 = sim.get_viewport_rect().size
		ok(r.position.x >= -TOL and r.end.x <= view.x + TOL and r.position.y >= -TOL and r.end.y <= view.y + TOL, "%s: '%s' dentro da tela" % [tag, bt.text])
	var panel: Control = next
	while panel != null and not (panel is PanelContainer):
		panel = panel.get_parent() as Control
	if panel != null:
		var pr := panel.get_global_rect()
		var view2: Vector2 = sim.get_viewport_rect().size
		ok(pr.position.y >= -TOL and pr.end.y <= view2.y + TOL, "%s: painel dentro da altura (%s)" % [tag, str(pr)])
	# fontes: nenhum texto diminui; o principal sobe
	eq(next.get_theme_font_size("font_size"), 34, tag + ": fonte da Próxima = 34")
	eq(retry.get_theme_font_size("font_size"), 26, tag + ": fonte do Tentar de novo = 26")
	eq(list.get_theme_font_size("font_size"), 26, tag + ": fonte da Trilha = 26")
	ok(next.custom_minimum_size.y >= 100.0, tag + ": altura mínima da Próxima ≥ 100")
	eq(retry.text, "Tentar de novo", tag + ": texto do Tentar de novo")
	eq(list.text, "Trilha", tag + ": texto da Trilha")


func test_proxima_fase_e_o_botao_principal_em_linha_propria_nos_dois_tamanhos() -> void:  # P68-13
	for size in SIZES:
		var app := _app(size, true)
		var sim := _win_c105(app)
		sim.skip_result_anim()
		_layout(app)
		_check_win_panel(sim, "arte %dx%d" % [size.x, size.y])
		_close(app)


func test_proxima_fase_sem_arte_tambem_e_a_principal() -> void:  # P68-13
	for size in SIZES:
		var app := _app(size, false)
		var sim := _win_c105(app)
		_layout(app)
		_check_win_panel(sim, "sem arte %dx%d" % [size.x, size.y])
		_close(app)


func test_vitoria_sem_proxima_mantem_tentar_de_novo_como_principal() -> void:  # P68-13
	for size in SIZES:
		var app := _app(size, true)
		var sim := _sim(app)
		var c := _vitoria()
		_open_custom(app, sim, c["lv"])
		UiDriver.place(sim, c["pl"])
		sim.resolve()
		sim.run_all()
		sim.skip_result_anim()
		_layout(app)
		var tag := "%dx%d" % [size.x, size.y]
		ok(sim.overlay.visible, tag + ": painel aberto")
		ok(not sim.overlay_next.is_visible_in_tree(), tag + ": Próxima fase escondida (última aberta)")
		eq(sim.retry_btn.theme_type_variation, StringName(Kit.PRIMARY), tag + ": Tentar de novo é PRIMARY")
		_near(sim.retry_btn.get_global_rect().position.y, sim.list_btn.get_global_rect().position.y, tag + ": Tentar de novo e Trilha na mesma linha", 1.0)
		ok(not sim.retry_btn.get_global_rect().intersects(sim.list_btn.get_global_rect()), tag + ": lado a lado")
		_close(app)


func test_derrota_da_campanha_mantem_os_botoes_do_p36() -> void:  # P68-13
	var app := _app()
	var sim := _sim(app)
	var c := _derrota()
	_open_custom(app, sim, c["lv"])
	UiDriver.place(sim, c["pl"])
	sim.resolve()
	sim.run_all()
	_layout(app)
	ok(sim.overlay.visible, "derrota aberta")
	ok(not sim.overlay_next.is_visible_in_tree(), "sem Próxima fase")
	eq(sim.retry_btn.theme_type_variation, StringName(Kit.PRIMARY), "Tentar de novo PRIMARY")
	ok(sim.steps_btn.is_visible_in_tree(), "Ver passo a passo visível")
	_near(sim.retry_btn.get_global_rect().position.y, sim.steps_btn.get_global_rect().position.y, "mesma linha de Tentar de novo", 1.0)
	ok(sim.list_btn.get_global_rect().position.y > sim.retry_btn.get_global_rect().end.y - TOL, "Lista de fases embaixo")
	_close(app)


func test_infinito_primeira_vitoria_proxima_em_linha_propria() -> void:  # P68-13
	for size in SIZES:
		var app := _app(size, true)
		app.profile.stars[str(app.chapter_last_ids()[1])] = 3  # libera a fase 2 do Infinito
		var sim := _sim(app)
		var lv := LevelLoader.load_infinite(1)
		sim.start_infinite(lv)
		_layout(app)
		UiDriver.place(sim, Rules.solve(lv, 1)["example"])
		sim.resolve()
		sim.run_all()
		sim.skip_result_anim()
		_layout(app)
		var tag := "Infinito %dx%d" % [size.x, size.y]
		ok(sim.overlay.visible, tag + ": painel")
		var next: Button = sim.overlay_next
		ok(next.is_visible_in_tree(), tag + ": Próxima visível")
		eq(next.text, "Próxima", tag + ": texto")
		eq(sim.retry_btn.text, "Jogar de novo", tag + ": Jogar de novo")
		eq(sim.list_btn.text, "Voltar", tag + ": Voltar")
		ok(next.size.y > sim.retry_btn.size.y and next.size.y > sim.list_btn.size.y, tag + ": Próxima mais alta")
		ok(next.size.x > sim.retry_btn.size.x and next.size.x > sim.list_btn.size.x, tag + ": Próxima mais larga")
		var nr := next.get_global_rect()
		ok(sim.retry_btn.get_global_rect().position.y >= nr.end.y - TOL, tag + ": Jogar de novo abaixo")
		_near(sim.retry_btn.get_global_rect().position.y, sim.list_btn.get_global_rect().position.y, tag + ": mesma linha", 1.0)
		_close(app)


func test_desafio_mantem_a_fileira_do_resultado() -> void:  # P68-13
	var app := _app()
	var sim := _sim(app)
	var lv: Dictionary = Daily.level_for(DAY)
	sim.start_daily(DAY, lv)
	_layout(app)
	UiDriver.place(sim, Rules.solve(lv, 1)["example"])
	sim.resolve()
	sim.run_all()
	sim.skip_result_anim()
	_layout(app)
	ok(sim.daily_row.is_visible_in_tree(), "daily_row visível")
	ok(not sim.campaign_box.is_visible_in_tree(), "sem os botões da campanha")
	ok(not sim.overlay_next.is_visible_in_tree(), "sem Próxima")
	_near(sim.copy_btn.get_global_rect().position.y, (sim.daily_row.get_child(1) as Control).get_global_rect().position.y, "Copiar resultado e Voltar na mesma linha", 1.0)
	_close(app)


# ================================================================ P68-05 BalloonLayout.place (puro)

func _place(full_h: float, compact_h: float, msg_top: float) -> Dictionary:
	var ls := _lscript()
	if not _has(ls, ["place"]):
		return {}
	return ls.call("place", full_h, compact_h, Rect2(18, 181, 654, 654), msg_top, 18.0)


func _expect_place(r: Dictionary, side: String, compact: bool, y: float, tag: String) -> void:
	eq(str(r.get("side", "")), side, tag + ": lado")
	eq(bool(r.get("compact", not compact)), compact, tag + ": compacto")
	_near(float(r.get("y", -1000.0)), y, tag + ": y", 0.01)


func test_balloon_layout_constantes() -> void:  # §7.7
	var ls := _lscript()
	if ls == null:
		return
	var c: Dictionary = ls.get_script_constant_map()
	eq(c.get("GAP", -1.0), 6.0, "GAP = 6")
	eq(c.get("PAD_Y", -1.0), 10.0, "PAD_Y = 10")


func test_balloon_layout_place_segue_a_ordem_da_faixa() -> void:  # P68-05 (lower 841→966 = 125; upper 18→175 = 157)
	_expect_place(_place(110, 80, 972), "lower", false, 856.0, "110/80: inteiro embaixo")
	_expect_place(_place(125, 90, 972), "lower", false, 841.0, "125/90: empate cabe")
	_expect_place(_place(145, 114, 972), "upper", false, 30.0, "145/114: inteiro acima")
	_expect_place(_place(160, 114, 972), "lower", true, 852.0, "160/114: compacto embaixo")
	_expect_place(_place(160, 130, 972), "upper", true, 45.0, "160/130: compacto acima")
	_expect_place(_place(110, 80, 897), "upper", false, 65.0, "lower = 50: inteiro acima")


func test_balloon_layout_place_e_deterministico() -> void:  # P68-05
	eq(_place(145, 114, 972), _place(145, 114, 972), "mesma entrada = mesma saída")
	eq(_place(160, 130, 972), _place(160, 130, 972), "mesma entrada (compacto) = mesma saída")


func test_balloon_layout_place_com_compacto_igual_ao_inteiro_nao_muda_a_escolha() -> void:  # §7.7 (sem laço)
	var a := _place(110, 110, 972)
	var b := _place(110, 80, 972)
	eq(a.get("side"), b.get("side"), "mesmo lado com ou sem a linha de cima")
	eq(a.get("compact"), b.get("compact"), "mesmo compacto")
	eq(a.get("y"), b.get("y"), "mesmo y")


# ================================================================ P68-09 grade no alto e board_rect()

func test_board_rect_sao_as_36_casas_com_a_grade_no_alto() -> void:  # P68-09
	for art in [true, false]:
		for size in SIZES:
			var app := _app(size, art)
			var game := _open_campaign(app, "c1-05")
			var tag := "%s %dx%d" % ["arte" if art else "sem arte", size.x, size.y]
			if not _need(game, ["board_rect"]):
				_close(app)
				return
			var cs: float = game.board.cell_size()
			var r: Rect2 = game.board_rect()
			_near(r.size.x, 6.0 * cs, tag + ": largura = 6·cs", 0.01)
			_near(r.size.y, 6.0 * cs, tag + ": altura = 6·cs", 0.01)
			var pad: float = BoardScript.FRAME_PAD * cs if art else 0.0
			_near(r.position.y, game.board.global_position.y + pad, tag + ": topo = topo do board + FRAME_PAD·cs", 0.01)
			var bc: float = game.board.global_position.x + game.board.size.x / 2.0
			_near(r.get_center().x, bc, tag + ": centro x = centro x do board", 0.5)
			_near(game.board.origin().y, pad, tag + ": origin().y", 0.01)
			var origin: Vector2 = game.board.origin()
			eq(r, Rect2(game.board.global_position + origin, Vector2(6.0 * cs, 6.0 * cs)), tag + ": board_rect() = global_position + origin()")
			_close(app)


func test_msg_plate_leva_o_msg_label_e_fica_na_coluna() -> void:  # §7.3/§7.7
	var app := _app()
	var game := _open_campaign(app, "c1-05")
	if not _need(game, ["msg_plate"]):
		_close(app)
		return
	var plate: Control = game.msg_plate
	ok(plate is PanelContainer, "msg_plate é PanelContainer")
	ok(plate.is_ancestor_of(game.msg_label), "msg_label dentro da msg_plate")
	ok(game.board.get_parent().is_ancestor_of(plate), "msg_plate na mesma coluna do tabuleiro")
	ok(plate.get_global_rect().position.y >= game.board_rect().end.y - TOL, "msg_plate abaixo das 36 casas")
	ok(plate.get_global_rect().end.y <= game.hand_bar.get_global_rect().position.y + TOL, "msg_plate acima da mão")
	_close(app)


## CARTOES §7.7.1 (decisão do Marco, 2026-12-27): em 1080x2400 a faixa e a grade descem 80 px, que
## saem só da altura do board; em 720x1280, nada muda. As casas nunca diminuem.
const TALL_DOWN := {SCREEN: 0.0, TALL: 80.0}


func test_tabuleiro_nao_diminui_em_relacao_ao_p67() -> void:  # P68-09
	for size in SIZES:
		var table: Dictionary = P67_720 if size == SCREEN else P67_TALL
		var down: float = TALL_DOWN[size]
		var app := _app(size, true)
		for key in MATRIX:
			var game := _open_screen(app, key)
			var tag := "%s %dx%d" % [key, size.x, size.y]
			var base: Array = table[key]
			ok(game.board.cell_size() >= base[0], "%s: cell_size %.0f ≥ P67 %.0f" % [tag, game.board.cell_size(), base[0]])
			ok(game.board.size.y + down >= base[1] - 0.5, "%s: board.size.y %.0f + %.0f ≥ P67 %.0f" % [tag, game.board.size.y, down, base[1]])
			_near(game.band.global_position.y - game.back_btn.get_parent().get_global_rect().end.y, 8.0 + down, tag + ": a faixa desce só o combinado")
		# Modo Teste e Nível 2 (evo_row visível): iguais ou maiores que no P67 (109 / 721 e 109 / 1041)
		app.set_mode(Econ.MODE_TEST)
		var gt := _open_campaign(app, "c1-05")
		var h67: float = 721.0 if size == SCREEN else 1041.0
		ok(gt.board.cell_size() >= 109.0 and gt.board.size.y + down >= h67 - 0.5, "Modo Teste %dx%d: não diminui" % [size.x, size.y])
		app.set_mode(Econ.MODE_PROGRESSION)
		_evolve(app, "caramelo", 2)
		var gn := _open_campaign(app, "c1-05")
		ok(gn.board.cell_size() >= 109.0 and gn.board.size.y + down >= h67 - 0.5, "Nível 2 %dx%d: não diminui" % [size.x, size.y])
		_close(app)
	var app2 := _app(SCREEN, false)
	var g2 := _open_campaign(app2, "c1-05")
	ok(g2.board.cell_size() >= 114.0, "sem arte: cell_size ≥ 114")
	_close(app2)


func test_tabuleiro_limitado_pela_largura_em_toda_tela_da_matriz() -> void:  # P68-09 (board.size.y ≥ board.size.x)
	for size in SIZES:
		var app := _app(size, true)
		for key in MATRIX:
			var game := _open_screen(app, key)
			ok(game.board.size.y >= game.board.size.x, "%s %dx%d: board.size.y %.0f ≥ board.size.x %.0f" % [key, size.x, size.y, game.board.size.y, game.board.size.x])
		_close(app)


# ================================================================ P68-04 nenhum balão cobre o tabuleiro (matriz)

func test_balao_do_objetivo_ao_abrir_nao_cruza_o_tabuleiro_na_matriz() -> void:  # P68-04 (a)
	for size in SIZES:
		var app := _app(size, true)
		for key in MATRIX:
			var game := _open_screen(app, key)
			var tag := "%s %dx%d" % [key, size.x, size.y]
			if not _need(game, BALLOON_API):
				_close(app)
				return
			ok(game.goal_popup.visible, tag + ": o objetivo abre sozinho")
			_balloon_checks(game, "goal", tag + " objetivo")
		_close(app)


func test_balao_do_guardiao_ao_selecionar_cada_ficha_nao_cruza_na_matriz() -> void:  # P68-04 (b)
	for size in SIZES:
		var app := _app(size, true)
		for key in MATRIX:
			var game := _open_screen(app, key)
			if not _need(game, BALLOON_API):
				_close(app)
				return
			for gid in (game.level["hand"] as Array):
				game.select(gid)
				_layout(app)
				var tag := "%s %dx%d select(%s)" % [key, size.x, size.y, gid]
				ok(not game.goal_popup.visible, tag + ": o do guardião fecha o do objetivo")
				eq(str(game.goal_popup_side), "", tag + ": goal_popup_side vazio")
				_balloon_checks(game, "card", tag)
		_close(app)


func test_balao_ao_posicionar_a_solucao_toque_a_toque_nao_cruza_na_matriz() -> void:  # P68-04 (c)
	for size in SIZES:
		var app := _app(size, true)
		for key in MATRIX:
			var game := _open_screen(app, key)
			if not _need(game, BALLOON_API):
				_close(app)
				return
			var sol := _example(game)
			ok(not sol.is_empty(), "%s: tem solução de exemplo" % key)
			for p in sol:
				UiDriver.place(game, [p])
				_layout(app)
				_balloon_checks(game, "card", "%s %dx%d posicionar %s" % [key, size.x, size.y, p["type"]])
			ok(game.board.placements.size() == sol.size(), "%s: posicionou a solução inteira" % key)
			if sol.size() >= 2:
				var first: Dictionary = sol[0]
				var other: Dictionary = sol[1]
				game.select(other["type"])
				game.tap_cell(first["cell"])  # tira o primeiro (volta para a mão)
				_layout(app)
				eq(game.placement_index(first["type"]), -1, "%s: tirou %s" % [key, first["type"]])
				_balloon_checks(game, "card", "%s %dx%d tirar %s" % [key, size.x, size.y, first["type"]])
				UiDriver.place(game, [first])
				_layout(app)
				_balloon_checks(game, "card", "%s %dx%d repor %s" % [key, size.x, size.y, first["type"]])
			game._on_clear()
		_close(app)


# ================================================================ pendências do revisor (a) e (b)

func test_refresh_respeita_o_balao_compacto_e_nao_traz_a_legenda_de_volta() -> void:  # pendência (a)
	for size in SIZES:
		var app := _app(size, true)
		var game := _open_campaign(app, "c1-05")
		if not _need(game, BALLOON_API):
			_close(app)
			return
		var tag := "c1-05 %dx%d" % [size.x, size.y]
		game.select("caramelo")
		for y in range(5, -1, -1):
			for x in 6:
				if not game.board.preview.is_empty():
					break
				var c := Vector2i(x, y)
				if Rules.placement_error(game.level, game.board.placements, "caramelo", c, game.placement_index("caramelo")) == "":
					game.tap_cell(c)
					if game.board.preview.is_empty():
						game.tap_cell(c)
						game.select("caramelo")
		ok(not game.board.preview.is_empty(), tag + ": há prévia")
		_layout(app)
		# força o modo compacto como o BalloonLayout faria: sem a linha da prévia
		game.card_bubble_compact = true
		game.preview_label.visible = false
		game._refresh()
		ok(not game.preview_label.visible, tag + ": _refresh não traz a legenda de volta no modo compacto")
		_layout(app)
		ok(not (game.card_bubble as Control).get_global_rect().intersects((game.msg_plate as Control).get_global_rect()), tag + ": balão não cobre a msg_plate")
		# sem o modo compacto, a legenda volta a aparecer
		game.card_bubble_compact = false
		game._refresh()
		ok(game.preview_label.visible, tag + ": fora do compacto a legenda aparece")
		_close(app)


func test_fantasma_do_objetivo_nasce_do_tamanho_do_balao_e_fora_das_casas() -> void:  # pendência (b)
	for size in SIZES:
		var app := _app(size, true)
		var sim := _sim(app)
		var i := _index_of(app, "c1-05")
		if not app.profile.liberadas.has("c1-05"):
			app.profile.liberadas.append("c1-05")
		sim.start_level(i)
		_layout(app)
		var tag := "%dx%d" % [size.x, size.y]
		ok(sim.goal_popup.visible, tag + ": o objetivo abriu sozinho")
		var before := sim.get_children()
		var popup_size: Vector2 = sim.goal_popup.size
		var cells: Rect2 = sim.board_rect()
		sim.close_goal()
		var ghost: PanelContainer = null
		for ch in sim.get_children():
			if not before.has(ch) and ch is PanelContainer:
				ghost = ch
		ok(ghost != null, tag + ": o fechamento criou o fantasma")
		if ghost != null:
			eq(ghost.size, popup_size, tag + ": ghost.size == goal_popup.size (sem 684x1479)")
			ok(not ghost.get_global_rect().intersects(cells), tag + ": o fantasma não cruza as casas no 1º quadro")
		_close(app)


# ================================================================ P68-06 balão e mensagem de girar juntos

func _msg_whole(game: Control, tag: String) -> void:
	eq(game.msg_label.get_visible_line_count(), game.msg_label.get_line_count(), tag + ": msg_label inteira à vista")
	ok(not (game.card_bubble as Control).get_global_rect().intersects((game.msg_plate as Control).get_global_rect()), tag + ": balão não cruza a msg_plate")
	ok(not (game.card_bubble as Control).get_global_rect().intersects(game.board_rect()), tag + ": balão não cruza as casas")


func test_c1_01_balao_e_toque_nele_para_girar_aparecem_juntos() -> void:  # P68-06
	var app := _app(SCREEN, true)
	var game := _open_campaign(app, "c1-01")
	if not _need(game, BALLOON_API + ["guide_rects", "guide_step"]):
		_close(app)
		return
	# (a) guia na ficha da mão; o objetivo aberto
	eq(game.guide_step, "hand", "guia no passo (a)")
	ok(game.goal_popup.visible, "(a) objetivo aberto")
	eq(str(game.goal_popup_side), "lower", "(a) c1-01: o objetivo abre embaixo (mão de 1, evo_row escondida)")
	_balloon_checks(game, "goal", "c1-01 (a) objetivo")
	for r in game.guide_rects():
		ok(not (r as Rect2).intersects((game.goal_popup as Control).get_global_rect()), "(a) o guia não cruza o objetivo")
	# (b) selecionou: casas pulsam
	game.select("caramelo")
	_layout(app)
	eq(game.guide_step, "cells", "guia no passo (b)")
	ok(game.card_bubble.visible, "(b) balão do guardião")
	eq(str(game.card_bubble_side), "lower", "(b) c1-01: o do guardião abre embaixo")
	_balloon_checks(game, "card", "c1-01 (b) guardião")
	for r in game.guide_rects():
		ok(not (r as Rect2).intersects((game.card_bubble as Control).get_global_rect()), "(b) o guia não cruza o balão")
	# (c) posicionou: Toque nele para girar.
	game.tap_cell(Vector2i(1, 0))
	_layout(app)
	eq(game.guide_step, "board", "guia no passo (c)")
	eq(game.msg_label.text, "Caramelo posicionado. Toque nele para girar.", "mensagem de girar")
	ok(game.card_bubble.visible, "balão do guardião aberto")
	_balloon_checks(game, "card", "c1-01 (c) guardião")
	_msg_whole(game, "c1-01 (c)")
	var rects: Array = game.guide_rects()
	eq(rects.size(), 2, "(c) dois retângulos: Caramelo e RESOLVER")
	for r in rects:
		ok(not (r as Rect2).intersects((game.card_bubble as Control).get_global_rect()), "(c) o guia não cruza o balão")
	_close(app)


func test_c1_03_balao_e_mensagens_de_posicionar_caramelo_e_iara() -> void:  # P68-06
	for size in SIZES:
		var app := _app(size, true)
		var game := _open_campaign(app, "c1-03")
		if not _need(game, BALLOON_API):
			_close(app)
			return
		var tag := "c1-03 %dx%d" % [size.x, size.y]
		game.select("caramelo")
		game.tap_cell(Vector2i(0, 4))
		_layout(app)
		ok(game.msg_label.text.begins_with("Caramelo posicionado."), tag + ": mensagem do Caramelo (veio: %s)" % game.msg_label.text)
		_msg_whole(game, tag + " Caramelo")
		_balloon_checks(game, "card", tag + " Caramelo")
		game.select("iara")
		game.tap_cell(Vector2i(2, 3))
		_layout(app)
		eq(game.msg_label.text, "Iara posicionada.", tag + ": mensagem da Iara")
		_msg_whole(game, tag + " Iara")
		_balloon_checks(game, "card", tag + " Iara")
		_close(app)


# ================================================================ P68-07/10 reserva acima, mão e ações nunca cobertas

func _all_balloons_open(game: Control, tag: String) -> void:
	for gid in (game.level["hand"] as Array):
		game.select(gid)
		_layout(game.get_tree().root)
		_balloon_checks(game, "card", "%s select(%s)" % [tag, gid])
	game.open_goal()
	_layout(game.get_tree().root)
	_balloon_checks(game, "goal", tag + " objetivo reaberto")


func test_com_o_evo_row_visivel_o_balao_usa_a_reserva_acima_ou_cabe_embaixo() -> void:  # P68-07
	for size in SIZES:
		var app := _app(size, true)
		_evolve(app, "caramelo", 2)
		var game := _open_campaign(app, "c1-05")
		if not _need(game, BALLOON_API):
			_close(app)
			return
		var tag := "c1-05 Nv2 %dx%d" % [size.x, size.y]
		ok(game.evo_row.visible, tag + ": evo_row visível")
		game.select("caramelo")
		_layout(app)
		_balloon_checks(game, "card", tag)
		if str(game.card_bubble_side) == "upper":
			ok(game.card_bubble.get_global_rect().end.y <= game.board_rect().position.y - 6.0 + TOL, tag + ": fundo do balão ≤ topo da grade − GAP")
		if size == TALL:
			eq(str(game.card_bubble_side), "lower", tag + ": em 720×1600 sempre embaixo")
			game.open_goal()
			_layout(app)
			eq(str(game.goal_popup_side), "lower", tag + ": objetivo também embaixo em 720×1600")
		_all_balloons_open(game, tag)
		_close(app)


func test_modo_teste_e_desafio_baloes_fora_da_grade_e_das_acoes() -> void:  # P68-07
	for size in SIZES:
		var app := _app(size, true)
		app.set_mode(Econ.MODE_TEST)
		var gt := _open_campaign(app, "c1-05")
		if not _need(gt, BALLOON_API):
			_close(app)
			return
		ok(gt.power_row.visible, "Modo Teste: fileira de Nv")
		_all_balloons_open(gt, "Modo Teste %dx%d" % [size.x, size.y])
		app.set_mode(Econ.MODE_PROGRESSION)
		var gd := _open_screen(app, "daily")
		ok(gd.goal_popup.visible, "Desafio: objetivo aberto")
		_balloon_checks(gd, "goal", "Desafio %dx%d abertura" % [size.x, size.y])
		_all_balloons_open(gd, "Desafio %dx%d" % [size.x, size.y])
		_close(app)


func test_mao_limpar_dica_e_resolver_nunca_cobertos_com_os_dois_baloes() -> void:  # P68-10
	for size in SIZES:
		var app := _app(size, true)
		for key in ["c1-05", "c2-20", "c3-19", "daily", "infinito"]:
			var game := _open_screen(app, key)
			if not _need(game, BALLOON_API):
				_close(app)
				return
			var hand: Rect2 = game.hand_bar.get_global_rect()
			var tag := "%s %dx%d" % [key, size.x, size.y]
			game.open_goal()
			_layout(app)
			var goal_r: Rect2 = game.goal_popup.get_global_rect()
			var covered: Array = [["mão", hand], ["Limpar", game.clear_btn.get_global_rect()], ["RESOLVER", game.resolve_btn.get_global_rect()]]
			if game.hint_btn.is_visible_in_tree():
				covered.append(["Dica", game.hint_btn.get_global_rect()])
			for c in covered:
				ok(not goal_r.intersects(c[1]), "%s: objetivo não cobre %s" % [tag, c[0]])
			game.select((game.level["hand"] as Array)[0])
			_layout(app)
			var card_r: Rect2 = game.card_bubble.get_global_rect()
			for c in covered:
				ok(not card_r.intersects(c[1]), "%s: balão do guardião não cobre %s" % [tag, c[0]])
			ok(not goal_r.intersects(card_r) or not game.goal_popup.visible, "%s: só um balão por vez" % tag)
		_close(app)


func test_abrir_e_fechar_balao_nao_muda_o_tamanho_do_tabuleiro_nem_a_grade() -> void:  # P68-09
	for size in SIZES:
		var app := _app(size, true)
		var game := _open_campaign(app, "c1-05")
		if not _need(game, BALLOON_API):
			_close(app)
			return
		var size0: Vector2 = game.board.size
		var rect0: Rect2 = game.board_rect()
		var msg0: Rect2 = game.msg_plate.get_global_rect()
		var tag := "c1-05 %dx%d" % [size.x, size.y]
		for gid in (game.level["hand"] as Array):
			game.select(gid)
			_layout(app)
			eq(game.board.size, size0, "%s: abrir o balão de %s não muda board.size" % [tag, gid])
			eq(game.board_rect(), rect0, "%s: nem a grade" % tag)
			eq(game.msg_plate.get_global_rect(), msg0, "%s: nem a msg_plate" % tag)
			game.close_card()
			_layout(app)
			eq(game.board.size, size0, "%s: fechar não muda board.size" % tag)
		game.open_goal()
		_layout(app)
		eq(game.board.size, size0, tag + ": abrir o objetivo")
		game.close_goal()
		_layout(app)
		eq(game.board.size, size0, tag + ": fechar o objetivo")
		eq(game.board_rect(), rect0, tag + ": grade no mesmo lugar")
		_close(app)


# ================================================================ P68-08 evo_row

func test_shows_evo_row_puro() -> void:  # P68-08
	var nv1 := {"caramelo": {"level": 1}}
	var nv2 := {"caramelo": {"level": 2}}
	eq(_gcall("shows_evo_row", [false, false, nv1, ["caramelo"]]), false, "todos em Nível 1: escondida")
	eq(_gcall("shows_evo_row", [false, false, nv2, ["caramelo"]]), true, "um em Nível 2: visível")
	eq(_gcall("shows_evo_row", [true, false, nv2, ["caramelo"]]), false, "Modo Teste: escondida")
	eq(_gcall("shows_evo_row", [false, true, nv2, ["caramelo"]]), false, "Desafio: escondida")
	eq(_gcall("shows_evo_row", [false, false, {}, ["caramelo"]]), false, "gid fora de guardians não conta")
	eq(_gcall("shows_evo_row", [false, false, nv2, []]), false, "mão vazia")
	eq(_gcall("shows_evo_row", [false, false, nv2, ["saci"]]), false, "só conta o que está na mão")
	eq(_gcall("shows_evo_row", [false, false, {"caramelo": {"level": 1}, "saci": {"level": 3}}, ["caramelo", "saci"]]), true, "basta um da mão em Nível > 1")
	eq(_gcall("shows_evo_row", [false, false, {"caramelo": {}}, ["caramelo"]]), false, "sem 'level' = Nível 1")


func test_evo_row_escondida_com_todos_em_nivel_1() -> void:  # P68-08
	var app := _app()
	var evo_before: bool = app.profile.evolution
	var game := _open_campaign(app, "c1-05")
	ok(not game.evo_row.visible, "evo_row escondida")
	ok(not game.evo_btn.is_visible_in_tree(), "botão Evolução escondido")
	ok(not game.hand_power_label.is_visible_in_tree(), "linha de Poder escondida")
	ok(not game.power_warn_label.is_visible_in_tree(), "aviso de Poder escondido")
	eq(game.hand_power_label.text, "Poder: Caramelo 1 · Saci 1", "o texto continua calculado")
	eq(game.power_warn_label.text, "", "aviso vazio (todo Poder é 1)")
	eq(app.profile.evolution, evo_before, "app.profile.evolution não muda")
	ok(not game.power_row.visible, "sem fileira de Nv na Progressão")
	_close(app)


func test_evo_row_visivel_com_um_guardiao_em_nivel_2_e_textos_do_p67() -> void:  # P68-08
	var app := _app()
	_evolve(app, "caramelo", 2)
	var game := _open_campaign(app, "c1-05")
	ok(game.evo_row.visible, "evo_row visível")
	ok(game.evo_btn.is_visible_in_tree(), "botão Evolução visível")
	ok(game.hand_power_label.is_visible_in_tree(), "linha de Poder visível")
	eq(game.hand_power_label.text, "Poder: Caramelo 1 · Saci 1", "texto igual ao do P67 (Nível 2 ainda é Poder 1)")
	ok(game.evo_btn.text.begins_with("Evolução: "), "texto do botão: " + game.evo_btn.text)
	_close(app)


func test_aviso_de_poder_do_p36_igual_com_nivel_10() -> void:  # P68-08 (P36-14)
	var app := _app()
	_evolve(app, "caramelo", 10)
	_evolve(app, "saci", 1)
	app.profile.evolution = true
	var game := _open_campaign(app, "c1-05")
	ok(game.evo_row.visible, "evo_row visível com Nível 10")
	ok(game.evo_row.is_ancestor_of(game.power_warn_label), "aviso no evo_row")
	eq(game.power_warn_label.text, "", "sem ninguém posicionado")
	UiDriver.place(game, [g("caramelo", 0, 2, DIREITA)])
	eq(game.power_warn_label.text, WARN, "Caramelo Nv10 posicionado: aviso")
	ok(game.power_warn_label.is_visible_in_tree(), "aviso visível")
	eq(game.hand_power_label.text, "Poder: Caramelo 2 · Saci 1", "linha de Poder não muda")
	_close(app)


func test_modo_teste_evo_row_escondida_e_fileira_de_poder_visivel() -> void:  # P68-08
	var app := _app()
	_evolve(app, "caramelo", 5)
	app.set_mode(Econ.MODE_TEST)
	var game := _open_campaign(app, "c1-05")
	ok(not game.evo_row.visible, "Modo Teste: evo_row escondida mesmo com Nível > 1")
	ok(game.power_row.visible, "Modo Teste: power_row visível")
	_close(app)


func test_desafio_esconde_as_duas_linhas() -> void:  # P68-08
	var app := _app()
	_evolve(app, "caramelo", 5)
	var game := _open_screen(app, "daily")
	ok(not game.evo_row.visible, "Desafio: evo_row escondida")
	ok(not game.power_row.visible, "Desafio: power_row escondida")
	_close(app)


func test_infinito_segue_a_mesma_regra_da_campanha() -> void:  # P68-08
	var app := _app()
	var game := _open_screen(app, "infinito")
	ok(not game.evo_row.visible, "Infinito com todos em Nível 1: evo_row escondida")
	ok(not game.power_row.visible, "Infinito: sem fileira de Nv")
	var gid: String = (game.level["hand"] as Array)[0]
	_evolve(app, gid, 2)
	game = _open_screen(app, "infinito")
	ok(game.evo_row.visible, "Infinito com %s em Nível 2: evo_row visível" % gid)
	ok(not game.power_row.visible, "Infinito: sem fileira de Nv")
	_close(app)


# ================================================================ P68-14 nada muda fora da interface

func test_resolve_das_70_fases_e_golden_iguais_aos_do_p67() -> void:  # P68-14
	var hints: Dictionary = HintExamples.load_all()
	var hasher := HashingContext.new()
	hasher.start(HashingContext.HASH_SHA256)
	var n := 0
	for lv in LevelLoader.load_all():
		if lv.has("error") or not hints.has(lv["id"]):
			continue
		n += 1
		for p in [1, 2, 3]:
			var r: Dictionary = Rules.resolve(lv, (hints[lv["id"]] as Array).duplicate(true), p)
			hasher.update(("## %s p%d\n%s\n" % [lv["id"], p, var_to_str(r)]).to_utf8_buffer())
	eq(n, 70, "as 70 fases do jogo")
	eq(hasher.finish().hex_encode(), RESOLVE_SHA, "Rules.resolve do exemplo de cada fase = P67")
	var txt := FileAccess.get_file_as_string(GOLDEN).replace("\r", "")
	eq(txt.sha256_text(), GOLDEN_SHA, "golden do protótipo igual")


func test_perfil_igual_depois_de_abrir_e_fechar_baloes_e_mudar_de_tela() -> void:  # P68-14
	var app := _app()
	var game := _open_campaign(app, "c1-05")
	var before: Dictionary = app.profile.to_dict()
	before.erase("energy_anchor")
	for gid in (game.level["hand"] as Array):
		game.select(gid)
		game.close_card()
	game.open_goal()
	game.close_goal()
	app.set_mode(Econ.MODE_TEST)
	app.set_mode(Econ.MODE_PROGRESSION)
	var after: Dictionary = app.profile.to_dict()
	after.erase("energy_anchor")
	eq(after, before, "to_dict() igual depois de abrir e fechar balões")
	_close(app)


func test_modo_teste_segue_o_mesmo_fluxo_de_jogada() -> void:  # P68-14
	var app := _app()
	app.set_mode(Econ.MODE_TEST)
	var game := _open_campaign(app, "c1-05")
	var sol := _example(game)
	UiDriver.place(game, sol)
	eq(game.board.placements.size(), sol.size(), "posicionou a solução no Modo Teste")
	game.resolve()
	ok(game.overlay.visible, "painel do resultado")
	ok(game.overlay_title.text.contains("★"), "vitória no Modo Teste")
	ok(game.overlay_text.text.contains("Combo: "), "combo no painel")
	_close(app)
