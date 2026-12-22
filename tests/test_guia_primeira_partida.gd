extends "res://tests/base_test.gd"
## P67 — guia da primeira partida e a nova c1-03 (docs/CARTOES.md §12, casos G-01 a G-12).
## Escrito antes do código (TDD): enquanto `scripts/ui/first_guide.gd` e a integração na tela de
## jogo não existem, cada teste do guia falha por isso (nunca por acesso direto a algo ausente).
## Os testes das fases (c1-01, c1-03, hint_examples, as outras 68, jogador sem gastar) conferem
## dados que o level-designer já gravou: passam hoje e travam a regressão.
##
## Contratos de CARTOES §12.1 usados aqui, sem inventar outros:
##   scripts/ui/first_guide.gd: LEVEL_ID, GID, PERIOD, LOW, HIGH, CELL_HIGH,
##     campaign_stars(stars, ids), active(level_id, context, testing, stars, ids),
##     step(on, placed, touched), cells(level, placements), alpha(t, high)
##   game_screen: guide_step, guide_touched, guide_cells, guide_layer, guide_rects()

const UiDriver = preload("res://tools/ui_driver.gd")
const Econ = preload("res://scripts/progress/economy.gd")
const HintExamples = preload("res://scripts/ui/hint_examples.gd")
const Daily = preload("res://scripts/daily/daily.gd")

const GUIDE := "res://scripts/ui/first_guide.gd"
const FIXTURE_SHA := "res://tests/fixtures/levels_sha_p67.json"
const PROFILE := "user://teste_guia_perfil.cfg"
const SETTINGS := "user://teste_guia_ajustes.cfg"
const LEGACY := "user://teste_guia_sem_legado.cfg"
const TELEMETRY := "user://teste_guia_ajustes_telemetria.cfg"
const DAY := "2027-01-04"
const SCREEN := Vector2i(720, 1280)
const TALL := Vector2i(720, 1600)
const UNFINISHED := "o teste não chegou ao fim (erro de execução)"
const HINT_C101 := "Toque no Caramelo, depois numa casa. Toque nele de novo para girar."

var _old_size := Vector2i.ZERO


# ================================================================ apoio

func _begin() -> void:
	erros.append(UNFINISHED)


func _end() -> void:
	erros.erase(UNFINISHED)


func _tree() -> SceneTree:
	return Engine.get_main_loop()


func _erase(path: String) -> void:
	if FileAccess.file_exists(path):
		DirAccess.remove_absolute(path)


func _clean() -> void:
	for f in [PROFILE, SETTINGS, TELEMETRY]:
		_erase(f)


## Perfil novo (nada salvo): liberadas = [p01, c1-01], stars = {}. Progressão.
func _app(size := SCREEN) -> Control:
	_clean()
	_old_size = _tree().root.size
	_tree().root.size = size
	var app: Control = load("res://scenes/main.tscn").instantiate()
	app.profile_path = PROFILE
	app.legacy_path = LEGACY
	app.settings_path = SETTINGS
	app.today_override = DAY
	_tree().root.add_child(app)
	app.game.instant = true
	app.settings.arte = false
	app.apply_art()
	app.set_mode("progressao")
	return app


func _close(app: Control) -> void:
	app.get_parent().remove_child(app)
	app.free()
	Engine.time_scale = 1.0
	if _old_size != Vector2i.ZERO:
		_tree().root.size = _old_size
	_clean()


func _layout(root: Node, passes: int = 8) -> void:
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


## Abre a fase pela campanha e deixa o layout resolvido.
func _play(app: Control, id: String) -> Control:
	app.play_level(_index_of(app, id))
	_layout(app)
	return app.game


func _campaign_ids(levels: Array) -> Array:
	var out: Array = []
	for lv in levels:
		if int(lv["book"]) >= 1:
			out.append(str(lv["id"]))
	return out


func _level(id: String) -> Dictionary:
	for lv in LevelLoader.load_game():
		if lv["id"] == id:
			return lv
	ok(false, "fase %s não existe" % id)
	return {}


func _gscript() -> GDScript:
	if not ResourceLoader.exists(GUIDE):
		ok(false, "scripts/ui/first_guide.gd não existe")
		return null
	var s: GDScript = load(GUIDE)
	if s == null:
		ok(false, "first_guide.gd não carregou")
	return s


func _names(s: GDScript) -> Array:
	return s.get_script_method_list().map(func(m): return str(m["name"]))


## Chama uma função estática do guia; registra UMA falha clara se ela não existe.
func _fg(fname: String, args: Array) -> Variant:
	var s := _gscript()
	if s == null:
		return null
	if not _names(s).has(fname):
		ok(false, "first_guide.gd sem a função '%s'" % fname)
		return null
	return s.callv(fname, args)


func _fg_const(name: String) -> Variant:
	var s := _gscript()
	if s == null:
		return null
	var m: Dictionary = s.get_script_constant_map()
	if not m.has(name):
		ok(false, "first_guide.gd sem a constante %s" % name)
		return null
	return m[name]


## true se a tela de jogo tem todos os campos e métodos do contrato; senão registra a falha.
func _need(game: Object) -> bool:
	var all := true
	for n in ["guide_step", "guide_touched", "guide_cells", "guide_layer", "guide_rects"]:
		if not (n in game) and not game.has_method(n):
			ok(false, "tela Jogo sem '%s'" % n)
			all = false
	return all


func _step(game: Control) -> String:
	return str(game.get("guide_step"))


func _rects(game: Control) -> Array:
	var r: Variant = game.call("guide_rects") if game.has_method("guide_rects") else null
	if r == null:
		ok(false, "tela Jogo sem guide_rects()")
		return []
	return r


func _near(a: float, b: float, msg: String, tol := 0.001) -> void:
	checks += 1
	if absf(a - b) > tol:
		erros.append("%s (esperado %.4f, veio %.4f)" % [msg, b, a])


## Retângulo global da casa `c` do tabuleiro.
func _cell_rect(game: Control, c: Vector2i) -> Rect2:
	var b: Control = game.board
	var cs: float = b.cell_size()
	var o: Vector2 = b.origin()
	return Rect2(b.get_global_rect().position + o + Vector2(c) * cs, Vector2(cs, cs))


## `inner` cabe em `outer` (tolerância de meio pixel).
func _inside(inner: Rect2, outer: Rect2) -> bool:
	return outer.grow(0.5).encloses(inner)


func _all_cells(game: Control) -> Array:
	var out: Array = []
	var i: int = game.placement_index("caramelo")
	for y in 6:
		for x in 6:
			var c := Vector2i(x, y)
			if Rules.placement_error(game.level, game.board.placements, "caramelo", c, i) == "":
				out.append(c)
	return out


func _no_button(n: Node) -> bool:
	if n is Button:
		return false
	for ch in n.get_children():
		if not _no_button(ch):
			return false
	return true


func _all_ignore(n: Node) -> bool:
	if n is Control and (n as Control).mouse_filter != Control.MOUSE_FILTER_IGNORE:
		return false
	for ch in n.get_children():
		if not _all_ignore(ch):
			return false
	return true


func _wins_in(app: Control, id: String) -> void:
	_play(app, id)
	UiDriver.place(app.game, [{"type": "caramelo", "cell": Vector2i(1, 0), "dir": BAIXO}])
	app.game.resolve()


# ================================================================ G-01 · funções puras

func test_g01_estrelas_da_campanha_so_contam_os_ids_da_campanha() -> void:
	var ids := ["c1-01", "c1-02"]
	eq(_fg("campaign_stars", [{}, ids]), 0, "sem estrelas = 0")
	eq(_fg("campaign_stars", [{"p01": 3}, ["c1-01"]]), 0, "estrela do Treino não conta")
	eq(_fg("campaign_stars", [{"c1-02": 1}, ids]), 1, "1★ em c1-02 conta")
	eq(_fg("campaign_stars", [{"c1-01": 2, "c1-02": 3}, ids]), 5, "soma")
	eq(_fg("campaign_stars", [{"c1-01": 2}, ids]), _fg("campaign_stars", [{"c1-01": 2}, ids]), "mesma entrada, mesma saída")


func test_g01_guia_ativo_so_na_c1_01_da_campanha_sem_estrela_e_fora_do_modo_teste() -> void:
	var ids := ["c1-01", "c1-02"]
	eq(_fg("active", ["c1-01", "campaign", false, {}, ids]), true, "c1-01, campanha, sem estrela")
	for ctx in ["treino", "sandbox", "infinite", "daily", "daily_saved"]:
		eq(_fg("active", ["c1-01", ctx, false, {}, ids]), false, "contexto %s" % ctx)
	eq(_fg("active", ["c1-01", "campaign", true, {}, ids]), false, "Modo Teste")
	eq(_fg("active", ["c1-02", "campaign", false, {}, ids]), false, "outra fase da campanha")
	eq(_fg("active", ["p01", "campaign", false, {}, ids]), false, "p01")
	eq(_fg("active", ["c1-01", "campaign", false, {"c1-01": 1}, ids]), false, "depois da 1ª vitória")
	eq(_fg("active", ["c1-01", "campaign", false, {"c1-02": 1}, ids]), false, "estrela em outra fase da campanha")
	eq(_fg("active", ["c1-01", "campaign", false, {"p01": 3}, ids]), true, "estrela do Treino não apaga o guia")


func test_g01_passo_e_pulso() -> void:
	for placed in [true, false]:
		for touched in [true, false]:
			eq(_fg("step", [false, placed, touched]), "", "desligado (%s, %s)" % [placed, touched])
	eq(_fg("step", [true, true, false]), "board", "posicionado")
	eq(_fg("step", [true, true, true]), "board", "posicionado, tocou a ficha")
	eq(_fg("step", [true, false, true]), "cells", "tocou a ficha, não posicionou")
	eq(_fg("step", [true, false, false]), "hand", "nada feito")
	var low: Variant = _fg_const("LOW")
	var high: Variant = _fg_const("HIGH")
	var cell_high: Variant = _fg_const("CELL_HIGH")
	var period: Variant = _fg_const("PERIOD")
	eq(_fg_const("LEVEL_ID"), "c1-01", "LEVEL_ID")
	eq(_fg_const("GID"), "caramelo", "GID")
	if low == null or high == null or cell_high == null or period == null:
		return
	_near(float(period), 1.4, "PERIOD 1,4 s")
	_near(float(low), 0.2, "LOW 0,2")
	_near(float(high), 0.7, "HIGH 0,7")
	_near(float(cell_high), 0.45, "CELL_HIGH 0,45")
	_near(float(_fg("alpha", [0.0, high])), float(low), "alpha(0) = LOW")
	_near(float(_fg("alpha", [0.7, high])), float(high), "alpha(0,7) = HIGH")
	_near(float(_fg("alpha", [1.4, cell_high])), float(low), "alpha(1,4) volta a LOW")
	_near(float(_fg("alpha", [0.7, cell_high])), float(cell_high), "alpha(0,7) das casas = CELL_HIGH")
	eq(_fg("alpha", [0.3, high]), _fg("alpha", [0.3, high]), "determinístico")


func test_g03_cells_lista_as_34_casas_em_ordem_de_leitura_e_nao_aponta_a_solucao() -> void:
	var lv := _level("c1-01")
	var cells: Variant = _fg("cells", [lv, []])
	if not (cells is Array):
		return
	var arr: Array = cells
	eq(arr.size(), 34, "36 casas menos 2 lenhadores")
	var want: Array = []
	for y in 6:
		for x in 6:
			if Rules.placement_error(lv, [], "caramelo", Vector2i(x, y), -1) == "":
				want.append(Vector2i(x, y))
	eq(arr, want, "mesma lista de placement_error, em ordem de leitura (y, depois x)")
	var sol_cells: Array = []
	for s in Rules.solutions(lv, 1):
		sol_cells.append(s[0]["cell"])
	eq(sol_cells.size(), 3, "3 soluções de Poder 1")
	for c in sol_cells:
		ok(arr.has(c), "contém a casa da solução %s" % str(c))
	var non_solution := 0
	for c in arr:
		if not sol_cells.has(c):
			non_solution += 1
	ok(non_solution > 0, "contém casas que não são solução (não revela)")
	# com o Caramelo já posicionado, ele próprio é ignorado (índice 0)
	var placed := [{"type": "caramelo", "cell": Vector2i(1, 0), "dir": BAIXO}]
	eq(_fg("cells", [lv, placed]), want, "com o Caramelo posicionado a lista é a mesma")


# ================================================================ dica da c1-01 e as fases novas

func test_dica_da_c1_01_e_a_mesma_da_p01() -> void:
	eq(_level("c1-01")["hint"], HINT_C101, "dica da c1-01")
	eq(_level("p01")["hint"], _level("c1-01")["hint"], "igual à da p01 (pedido do Marco)")
	var lv := _level("c1-01")
	eq(lv["name"], "Late, Caramelo!", "nome igual")
	eq(lv["hand"], ["caramelo"], "mão igual")
	eq(lv["enemies"].size(), 2, "2 lenhadores como antes")
	eq(Rules.solutions(lv, 1).size(), 3, "3 soluções como antes")


func test_c1_03_e_a_fase_pedida_todo_mundo_pra_agua() -> void:
	var lv := _level("c1-03")
	eq(lv["name"], "Todo mundo pra água!", "nome")
	eq(lv["hint"], "O latido joga na água. A Iara afoga quem caiu no rio.", "dica")
	eq(lv["hand"], ["caramelo", "iara"], "mão: Caramelo e Iara emprestada")
	eq(lv["par"], 2, "par 2")
	eq(lv["map"], ["......", "......", "..~..~", "..~~~~", "......", "......"], "mapa")
	var types: Array = lv["enemies"].map(func(e): return str(e["type"]))
	eq(types, ["grileiro", "lenhador", "grileiro"], "invasores")
	eq(lv["period"], "dia", "dia")
	eq(Rules.solutions(lv, 1).size(), 4, "4 soluções em Poder 1")


func test_c1_03_toda_solucao_de_poder_1_tem_2_drown_e_2_splash() -> void:
	var lv := _level("c1-03")
	var sols: Array = Rules.solutions(lv, 1)
	ok(sols.size() > 0, "tem solução")
	for s in sols:
		var sol: Array = s
		eq(sol.size(), 2, "toda solução usa a mão inteira")
		var r := resolver(lv, sol, 1)
		eq(r["win"], true, "a solução vence")
		eq(kinds(r).count("drown"), 2, "2 drown (a Iara afoga os 2 grileiros)")
		eq(kinds(r).count("splash"), 2, "2 splash (o latido joga os 2 na água)")


func test_c1_03_nenhuma_vitoria_com_1_guardiao_em_poder_1() -> void:
	var lv := _level("c1-03")
	var wins := 0
	var tried := 0
	for gid in lv["hand"]:
		for y in 6:
			for x in 6:
				for d in 4:
					var p := [g(gid, x, y, d)]
					if Rules.placement_error(lv, [], gid, Vector2i(x, y), -1) != "":
						continue
					tried += 1
					if resolver(lv, p, 1)["win"]:
						wins += 1
	ok(tried > 0, "testou posicionamentos de 1 guardião (%d)" % tried)
	eq(wins, 0, "nenhum guardião sozinho vence em Poder 1")


func test_hint_examples_cobre_as_70_e_a_c1_03_usa_os_2_guardioes() -> void:
	var pre: Dictionary = HintExamples.load_all()
	var levels: Array = LevelLoader.load_game()
	eq(levels.size(), 70, "70 fases do jogo")
	eq(pre.size(), 70, "70 dicas pré-calculadas (rode: bash tools/godot.sh hints)")
	for lv in levels:
		ok(pre.has(lv["id"]), "dica pré-calculada de %s" % lv["id"])
	var ex: Array = pre.get("c1-03", [])
	eq(ex.size(), 2, "a dica da c1-03 posiciona os 2 guardiões")
	ok(Rules.resolve(_level("c1-03"), ex, 1)["win"], "a dica da c1-03 vence")
	eq(ex, Rules.solve(_level("c1-03"), 1, 99, 1)["example"], "e é a do solucionador")
	ok(Rules.resolve(_level("c1-01"), pre.get("c1-01", []), 1)["win"], "a dica da c1-01 vence")


func test_as_outras_68_fases_continuam_identicas_ao_commit_0c20af7() -> void:
	var txt := FileAccess.get_file_as_string(FIXTURE_SHA)
	var parsed: Variant = JSON.parse_string(txt)
	if not (parsed is Dictionary):
		ok(false, "fixture %s ilegível" % FIXTURE_SHA)
		return
	var want: Dictionary = parsed
	var n := 0
	for k in want:
		var path: String = str(k)
		if path.begins_with("_"):
			continue
		n += 1
		var raw := FileAccess.get_file_as_string("res://" + path)
		ok(raw != "", "%s existe" % path)
		eq(raw.replace("\r", "").sha256_text(), str(want[k]), "fase %s igual à de antes do P67" % path)
		ok(not path.ends_with("c1-01.json") and not path.ends_with("c1-03.json"), "a tabela não inclui c1-01 nem c1-03")
	eq(n, 68, "68 fases na tabela (70 menos c1-01 e c1-03)")


func test_jogador_sem_gastar_continua_ok_nas_70_fases() -> void:
	var levels := LevelLoader.load_game()
	var ents: Array = []
	var recomendado := {}
	for i in levels.size():
		var lv: Dictionary = levels[i]
		var sol := Rules.solve(lv, 1)
		var ex: Array = sol["example"]
		recomendado[lv["id"]] = 1 if int(sol["par"]) != -1 else 0
		var gold := 0
		if not ex.is_empty():
			gold = int(Econ.gold_count(Rules.resolve(lv, ex, 1)["events"]))
		var last := i == levels.size() - 1 or int(levels[i + 1]["book"]) != int(lv["book"])
		ents.append({"id": lv["id"], "book": int(lv["book"]), "last_of_book": last,
			"hand": lv["hand"], "par": int(lv["par"]), "example": ex, "gold": gold})
	var linhas: Array = Econ.simulate_free_player(ents)
	eq(linhas.size(), 70, "uma linha por fase")
	var tres := 0
	for l in linhas:
		if l["three_stars"]:
			tres += 1
	eq(tres, 70, "3 estrelas em todas as fases, sem gastar")
	eq(Econ.free_player_failures(linhas, recomendado), [], "0 reprovas")
	eq(recomendado.get("c1-03", -1), 1, "c1-03 recomendada em Poder 1")


# ================================================================ G-02 a G-07 · o guia na tela

func test_g02_perfil_novo_abre_a_c1_01_no_passo_da_ficha() -> void:
	_begin()
	for size in [SCREEN, TALL]:
		var app := _app(size)
		var game := _play(app, "c1-01")
		if not _need(game):
			_close(app)
			_end()
			return
		eq(game.selected, "caramelo", "o Caramelo já vem selecionado")
		eq(_step(game), "hand", "%s: passo (a)" % str(size))
		eq(game.get("guide_touched"), false, "ainda não tocou a ficha")
		var rs := _rects(game)
		eq(rs.size(), 1, "um retângulo")
		if rs.size() == 1:
			var btn: Rect2 = game.hand_buttons["caramelo"].get_global_rect()
			ok(_inside(btn, rs[0]), "contém a ficha do Caramelo")
			ok(_inside(rs[0], btn.grow(4.0)), "não passa de 4 px além da ficha")
		_close(app)
	_end()


func test_g03_tocar_a_ficha_pulsa_todas_as_casas_sem_apontar_a_solucao() -> void:
	_begin()
	var app := _app()
	var game := _play(app, "c1-01")
	if not _need(game):
		_close(app)
		_end()
		return
	game.select("caramelo")
	_layout(app)
	eq(_step(game), "cells", "passo (b)")
	eq(game.get("guide_touched"), true, "tocou a ficha")
	var want := _all_cells(game)
	eq(want.size(), 34, "34 casas livres")
	eq(game.get("guide_cells"), want, "guide_cells = casas com placement_error vazio, em ordem de leitura")
	var sol_cells: Array = []
	for s in Rules.solutions(game.level, 1):
		sol_cells.append(s[0]["cell"])
	for c in sol_cells:
		ok((game.get("guide_cells") as Array).has(c), "contém a casa da solução %s" % str(c))
	var extra := 0
	for c in game.get("guide_cells"):
		if not sol_cells.has(c):
			extra += 1
	ok(extra > 0, "e casas que não são solução")
	var rs := _rects(game)
	eq(rs.size(), 34, "um retângulo por casa")
	for c in want:
		var cr := _cell_rect(game, c)
		var found := false
		for r in rs:
			if _inside(r, cr) and r.get_center().distance_to(cr.get_center()) < 1.0:
				found = true
				break
		ok(found, "a casa %s tem o seu retângulo, dentro dela" % str(c))
	_close(app)
	_end()


func test_g04_posicionar_mostra_o_caramelo_e_o_resolver_e_girar_mantem() -> void:
	_begin()
	var app := _app()
	var game := _play(app, "c1-01")
	if not _need(game):
		_close(app)
		_end()
		return
	game.select("caramelo")
	game.tap_cell(Vector2i(1, 0))
	_layout(app)
	eq(_step(game), "board", "passo (c)")
	var rs := _rects(game)
	eq(rs.size(), 2, "o Caramelo e o RESOLVER, juntos")
	var cr := _cell_rect(game, Vector2i(1, 0))
	var btn: Rect2 = game.resolve_btn.get_global_rect()
	var on_cell := 0
	var on_btn := 0
	for r in rs:
		if _inside(r, cr):
			on_cell += 1
		elif _inside(btn, r) and _inside(r, btn.grow(4.0)):
			on_btn += 1
	eq(on_cell, 1, "um retângulo dentro da casa (1,0)")
	eq(on_btn, 1, "um retângulo em volta do RESOLVER, até 4 px")
	game.tap_cell(Vector2i(1, 0))
	ok(game.msg_label.text.begins_with("Caramelo virou para"), "o toque de novo gira: %s" % game.msg_label.text)
	eq(_step(game), "board", "girar mantém o passo (c)")
	eq(_rects(game).size(), 2, "ainda 2 retângulos")
	_close(app)
	_end()


func test_g05_o_guia_nao_exige_seguir_a_ordem() -> void:
	_begin()
	var app := _app()
	var game := _play(app, "c1-01")
	if not _need(game):
		_close(app)
		_end()
		return
	game.tap_cell(Vector2i(1, 4))  # sem tocar a ficha: vai direto ao passo (c)
	eq(_step(game), "board", "toque direto numa casa pula para (c)")
	game._on_clear()
	eq(_step(game), "hand", "Limpar volta ao (a)")
	app.settings.arrastar = true
	game.drag_from_hand("caramelo", Vector2i(1, 5))
	eq(_step(game), "board", "arrastar da mão para uma casa vai para (c)")
	game._on_clear()
	game.drag_from_hand("caramelo", Vector2i(9, 9))
	eq(_step(game), "hand", "arrasto solto fora do grid não muda o passo")
	_close(app)
	_end()


func test_g06_voltar_um_passo() -> void:
	_begin()
	var app := _app()
	var game := _play(app, "c1-01")
	if not _need(game):
		_close(app)
		_end()
		return
	game.select("caramelo")
	game.tap_cell(Vector2i(1, 4))
	game._on_clear()
	eq(_step(game), "hand", "Limpar: passo (a)")
	eq(game.get("guide_touched"), false, "Limpar zera guide_touched")
	eq(game.board.placements, [], "Limpar tira o Caramelo")
	# derrota: Caramelo no canto, nenhuma direção acerta
	game.tap_cell(Vector2i(0, 0))
	game.resolve()
	ok(game.overlay.visible, "derrota abre o Resultado")
	eq(_rects(game), [], "Resultado aberto: nada pulsa")
	game.retry()
	_layout(app)
	eq(_step(game), "board", "Tentar de novo: o posicionamento fica, passo (c)")
	eq(_rects(game).size(), 2, "2 retângulos")
	game.resolve()
	game.start_steps()
	ok(game.stepping, "passo a passo aberto")
	eq(_rects(game), [], "durante o passo a passo, nada pulsa")
	game.show_step_result()
	game.retry()
	_layout(app)
	eq(_step(game), "board", "ao sair do passo a passo, (c)")
	eq(_rects(game).size(), 2, "ao sair, 2 retângulos")
	# sai da fase e reabre
	app.go_back()
	_play(app, "c1-01")
	eq(_step(game), "hand", "sair e voltar sem vitória: passo (a)")
	_close(app)
	_end()


func test_g07_a_primeira_vitoria_apaga_o_guia_para_sempre() -> void:
	_begin()
	var app := _app()
	var game := _play(app, "c1-01")
	if not _need(game):
		_close(app)
		_end()
		return
	eq(_step(game), "hand", "antes de vencer")
	_wins_in(app, "c1-01")
	ok(game.overlay.visible, "venceu: Resultado aberto")
	ok(int(app.profile.stars.get("c1-01", 0)) >= 1, "a estrela já foi gravada")
	eq(_rects(game), [], "Resultado aberto: nada pulsa")
	game.retry()
	eq(_step(game), "", "Tentar de novo: sem guia")
	eq(_rects(game), [], "sem retângulos")
	_play(app, "c1-01")
	eq(_step(game), "", "reabrir a c1-01: sem guia")
	eq(_rects(game), [], "sem retângulos")
	_close(app)
	_end()


# ================================================================ G-08 · ausente fora da regra

func _assert_off(game: Control, why: String) -> void:
	eq(_step(game), "", "%s: guide_step vazio" % why)
	eq(_rects(game), [], "%s: nenhum retângulo" % why)


func test_g08_guia_ausente_em_outra_fase_da_campanha_e_no_treino() -> void:
	_begin()
	var app := _app()
	var game := _play(app, "c1-01")
	if not _need(game):
		_close(app)
		_end()
		return
	app.profile.stars = {"c1-01": 3}
	app.profile.liberadas.append_array(["c1-02", "c1-03"])
	_assert_off(_play(app, "c1-02"), "c1-02")
	app.profile.stars = {}
	_assert_off(_play(app, "c1-03"), "c1-03 (perfil sem estrela)")
	_assert_off(_play(app, "p01"), "Treino p01 (perfil novo)")
	_close(app)
	_end()


func test_g08_guia_ausente_no_sandbox_no_infinito_e_no_desafio() -> void:
	_begin()
	var app := _app()
	var game := _play(app, "c1-01")
	if not _need(game):
		_close(app)
		_end()
		return
	if app.levels.size() > app.game_count:
		app.settings.debug = true
		app.play_level(app.game_count)
		_layout(app)
		eq(app.current, "game", "sandbox abriu")
		_assert_off(game, "sandbox")
		app.settings.debug = false
	else:
		ok(false, "sem fase de sandbox para testar")
	game.start_infinite(LevelLoader.load_infinite(1))
	_layout(app)
	_assert_off(game, "Infinito fase 1")
	app.open_daily()
	_layout(app)
	ok(game.daily_mode, "Desafio aberto")
	_assert_off(game, "Desafio do Dia")
	_close(app)
	_end()


func test_g08_guia_ausente_no_painel_de_ja_jogado() -> void:
	_begin()
	var app := _app()
	var game := _play(app, "c1-01")
	if not _need(game):
		_close(app)
		_end()
		return
	app.profile.daily[DAY] = {"won": true, "stars": 3, "combo": 2}
	app.open_daily()
	_layout(app)
	ok(game.daily_saved, "painel de já jogado aberto")
	_assert_off(game, "painel de já jogado")
	_close(app)
	_end()


func test_g08_guia_ausente_no_modo_teste_e_com_estrela_na_campanha_e_presente_com_so_treino() -> void:
	_begin()
	var app := _app()
	var game := _play(app, "c1-01")
	if not _need(game):
		_close(app)
		_end()
		return
	eq(_step(game), "hand", "controle: perfil novo na Progressão liga o guia")
	app.set_mode("teste")
	_play(app, "c1-01")
	_assert_off(game, "c1-01 no Modo Teste")
	app.set_mode("progressao")
	app.profile.stars = {"c1-02": 1}
	app.settings.debug = true
	_play(app, "c1-01")
	_assert_off(game, "c1-01 com estrela em c1-02 (Debug)")
	app.settings.debug = false
	app.profile.stars = {"p01": 3}
	_play(app, "c1-01")
	eq(_step(game), "hand", "estrela só do Treino: o guia aparece")
	_close(app)
	_end()


# ================================================================ G-09 a G-12 · sem efeitos colaterais

func test_g09_o_guia_nao_consome_toque() -> void:
	_begin()
	var on := _app()
	var gon := _play(on, "c1-01")
	if not _need(gon):
		_close(on)
		_end()
		return
	var layer: Control = gon.get("guide_layer")
	ok(layer != null, "guide_layer existe")
	if layer != null:
		eq(layer.mouse_filter, Control.MOUSE_FILTER_IGNORE, "guide_layer ignora o mouse")
		ok(_all_ignore(layer), "todo descendente ignora o mouse")
		ok(_no_button(layer), "nenhum Button dentro do guia")
	var log_on := _script_log(on, gon)
	_close(on)
	var off := _app()
	off.profile.stars = {"c1-02": 1}  # guia desligado: campanha com estrela
	var goff := _play(off, "c1-01")
	eq(_step(goff), "", "controle: guia desligado")
	var log_off := _script_log(off, goff)
	_close(off)
	eq(log_on.size(), log_off.size(), "mesmo número de passos observados")
	for i in mini(log_on.size(), log_off.size()):
		eq(log_on[i], log_off[i], "passo %d igual com e sem guia" % i)
	_end()


## Roteiro do jogador: tocar a ficha, tocar (1,4), girar, RESOLVER. Anota o que a tela mostra.
func _script_log(app: Control, game: Control) -> Array:
	var out: Array = []
	var snap := func(tag: String) -> void:
		out.append({"tag": tag, "placements": game.board.placements.duplicate(true),
			"selected": game.selected, "msg": game.msg_label.text,
			"bubble": game.card_bubble.visible,
			"resolve": kinds(Rules.resolve(game.level, game.board.placements, 1))})
	snap.call("abre")
	game.select("caramelo")
	snap.call("ficha")
	game.tap_cell(Vector2i(1, 4))
	snap.call("casa")
	game.tap_cell(Vector2i(1, 4))
	snap.call("gira")
	game.resolve()
	out.append({"tag": "resolveu", "overlay": game.overlay.visible,
		"placements": game.board.placements.duplicate(true)})
	return out


func test_g10_o_guia_so_desenha_no_alvo_e_nao_mexe_no_layout() -> void:
	_begin()
	var on := _app()
	var gon := _play(on, "c1-01")
	if not _need(gon):
		_close(on)
		_end()
		return
	var screen := Rect2(Vector2.ZERO, Vector2(_tree().root.size))
	var sizes_on := {}
	# passo (a)
	var rs := _rects(gon)
	var btn: Rect2 = gon.hand_buttons["caramelo"].get_global_rect()
	for r in rs:
		ok(_inside(r, btn.grow(4.0)), "(a) dentro da ficha crescida 4 px")
		ok(r.size.x < screen.size.x * 0.8 and r.size.y < screen.size.y * 0.5, "(a) não cobre a tela")
	# passo (b)
	gon.select("caramelo")
	_layout(on)
	var board_rect: Rect2 = gon.board.get_global_rect()
	for r in _rects(gon):
		ok(_inside(r, board_rect), "(b) cada casa dentro do tabuleiro")
		ok(r.size.x < board_rect.size.x * 0.5, "(b) menor que o tabuleiro")
	# passo (c)
	gon.tap_cell(Vector2i(1, 0))
	_layout(on)
	var rb: Rect2 = gon.resolve_btn.get_global_rect()
	for r in _rects(gon):
		ok(_inside(r, _cell_rect(gon, Vector2i(1, 0))) or _inside(r, rb.grow(4.0)), "(c) só a casa e o RESOLVER")
		ok(r.size.x < screen.size.x * 0.8 and r.size.y < screen.size.y * 0.5, "(c) não cobre a tela")
	sizes_on = {"board": gon.board.size, "hand": gon.hand_scroll.size, "resolve": gon.resolve_btn.size}
	_close(on)
	var off := _app()
	off.profile.stars = {"c1-02": 1}
	var goff := _play(off, "c1-01")
	goff.select("caramelo")
	goff.tap_cell(Vector2i(1, 0))
	_layout(off)
	eq(sizes_on["board"], goff.board.size, "board.size igual com e sem guia")
	eq(sizes_on["hand"], goff.hand_scroll.size, "hand_scroll.size igual")
	eq(sizes_on["resolve"], goff.resolve_btn.size, "resolve_btn.size igual")
	_close(off)
	_end()


func test_g11_escondido_nao_muda_o_passo_e_a_dica_cede_o_lugar() -> void:
	_begin()
	var app := _app()
	var game := _play(app, "c1-01")
	if not _need(game):
		_close(app)
		_end()
		return
	game.select("caramelo")
	_layout(app)
	eq(_step(game), "cells", "(b)")
	# resolvendo
	game.busy = true
	eq(_rects(game), [], "busy: nada pulsa")
	eq(_step(game), "cells", "busy: o passo continua")
	game.busy = false
	# painel de dicas aberto (saldo 0)
	app.profile.hints = 0
	game.use_hint()
	ok(game.hint_panel.visible, "painel de dicas aberto sem saldo")
	eq(_rects(game), [], "painel aberto: nada pulsa")
	eq(_step(game), "cells", "painel aberto: o passo continua")
	game.hint_panel.close()
	# a marca da Dica no tabuleiro
	app.profile.hints = 3
	game.use_hint()
	ok(not game.board.hint.is_empty(), "a Dica marcou uma casa")
	eq(_step(game), "cells", "com a Dica no tabuleiro o passo continua (b)")
	eq(_rects(game), [], "a marca da Dica: o guia some (duas marcas confundem)")
	var cell: Vector2i = game.board.hint["cell"]
	game.tap_cell(cell)
	_layout(app)
	eq(_step(game), "board", "posicionar na casa da Dica leva ao (c)")
	eq(_rects(game).size(), 2, "(c): 2 retângulos")
	_close(app)
	_end()


func test_g12_o_guia_nao_grava_nada_no_perfil() -> void:
	_begin()
	var app := _app()
	var before: Dictionary = app.profile.to_dict()
	var game := _play(app, "c1-01")
	if not _need(game):
		_close(app)
		_end()
		return
	eq(_step(game), "hand", "guia ligado")
	game.select("caramelo")
	eq(_step(game), "cells", "passo (b)")
	app.go_back()
	eq(app.profile.to_dict(), before, "abrir a c1-01, tocar a ficha e sair não muda o perfil")
	for k in app.profile.to_dict():
		ok(not str(k).contains("guia") and not str(k).contains("guide"), "nenhuma chave de guia no perfil: %s" % str(k))
	_wins_in(app, "c1-01")
	var after: Dictionary = app.profile.to_dict()
	eq(after.keys(), before.keys(), "depois de vencer, as mesmas chaves (nenhuma nova)")
	_close(app)
	_end()
