extends "res://tests/base_test.gd"
## P53 — Tabuleiro limpo e resultado animado (docs/CARTOES.md §7; PROMPTS "## P53").
## Só interface: nenhuma regra, texto, fase ou recompensa muda. Casos P53-01..P53-15 da §7.6.
##
## API nova acessada por nome (load/call/get) para o arquivo carregar antes do código existir:
##   scripts/ui/goal_strip.gd: parts(period, par, mode, record) -> Array
##   scripts/ui/result_fx.gd: constantes da §7.5, coin_icons, frag_icons, timeline, total,
##     star_pose, arc_point, counter_at
##   tela Jogo: band (faixa de ícones), goal_parts, goal_popup, open_goal(), close_goal(),
##     card_bubble, card_bubble_side, open_card(gid), close_card(), screen_pressed(pos),
##     coins_chip; no Resultado: result_fx, result_anim_running, result_anim_t,
##     advance_result(dt), skip_result_anim(), result_stars_landed, result_coins_label,
##     result_coins_shown, reward_minis, result_frags_shown
##
## Relógio: o Resultado animado é dirigido por `advance_result(dt)` (segundos reais); a
## resolução até o painel usa tests/fixtures/sim_game.gd (relógio simulado). O sim não toca
## `vitoria` (o `_play_result_sounds` dele é vazio), então aqui só se conta `estrela`, que pela
## §7.5 toca no POUSO de cada estrela.
## Toques de verdade (`push_input`) só onde a §7 fala de toque que atravessa ou é engolido.

const UiDriver = preload("res://tools/ui_driver.gd")
const SimGame = preload("res://tests/fixtures/sim_game.gd")
const Kit = preload("res://scripts/ui/ui_kit.gd")
const Cards = preload("res://scripts/ui/cards.gd")
const Econ = preload("res://scripts/progress/economy.gd")
const HintExamples = preload("res://scripts/ui/hint_examples.gd")
const Daily = preload("res://scripts/daily/daily.gd")
const Guardians = preload("res://scripts/data/guardians.gd")

const GOAL_STRIP := "res://scripts/ui/goal_strip.gd"
const RESULT_FX := "res://scripts/ui/result_fx.gd"
const PROFILE := "user://teste_limpo_perfil.cfg"
const SETTINGS := "user://teste_limpo_ajustes.cfg"
const LEGACY := "user://teste_limpo_sem_legado.cfg"
const TELEMETRY := "user://teste_limpo_ajustes_telemetria.cfg"
const DAY := "2027-01-04"
const SCREEN := Vector2i(720, 1280)
const TALL := Vector2i(720, 1600)

## `board.cell_size()` medido no código de ANTES do P53 (main @ 0d5d2ca, P50), 720×1280,
## arte ligada, Progressão, c1-05, mão de 2: 90 (tabuleiro 684×563). Sem arte: 104 (684×629).
## Medido com quadros de verdade (SceneTree, 10 process_frame) e com o `_layout` deste arquivo.
const CELL_BEFORE := 90.0
const CELL_BEFORE_NO_ART := 104.0

const C105_BAND := "Dia · Recorde ★★☆ · Para 3★: vença com 2 guardiões no Poder 1"
const C105_HINT := "Empurre primeiro, depois o Saci acerta quem parou na diagonal."
const C105_REWARD := "+30 moedas · +3 fragmentos (Caramelo, Saci)"
const PREVIEW_TEXT := "Prévia: só este guardião, sem os outros."  # P68 (CARTOES §7.8); antes: "Sozinho, faria isto."
const WARN := "Com evoluído: vale no máximo ★."

## Hash dos `Rules.resolve` (Poder 1, 2 e 3) do exemplo da Dica de cada uma das 70 fases,
## medido antes do P53 (P53-15). O hash do `determinism` em si já é conferido em
## tests/test_derrota_clara.gd (mesma conta da passada A).
const RESOLVE_SHA := "e16ab2e3c7f3635562108bfd24a78a76ce2a65af4134f7c714d69954ceabbd1d"  # P67: só a c1-03 trocada (DECISOES 2026-12-21); antes: 068275e44773e42354619bd8cd29b979f93f8fdb1b4198583cdfe9adc375cd20
const GOLDEN := "res://tests/golden/prototipo.json"
const GOLDEN_SHA := "04ca1692848e5f4c2f369987da0f2911dba050cb4ae0a0606f43469579763a46"  # sem \r

const TOL := 0.001


# ================================================================ acesso à API nova

func _script(path: String, what: String) -> GDScript:
	if not ResourceLoader.exists(path):
		ok(false, "%s não existe" % what)
		return null
	var s: GDScript = load(path)
	if s == null:
		ok(false, "%s não carregou" % what)
	return s


func _gs() -> GDScript:
	return _script(GOAL_STRIP, "scripts/ui/goal_strip.gd")


func _rf() -> GDScript:
	return _script(RESULT_FX, "scripts/ui/result_fx.gd")


## true se o script tem todos os métodos; senão registra a falha.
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


## true se a tela tem todos os campos e métodos; senão registra a falha (e o teste para
## antes de chamar algo que não existe).
func _need(obj: Object, names: Array) -> bool:
	var all := true
	for n in names:
		if not (n in obj) and not obj.has_method(n):
			ok(false, "tela Jogo sem '%s'" % n)
			all = false
	return all


const GOAL_API := ["band", "goal_parts", "goal_popup", "open_goal", "close_goal", "screen_pressed"]
const CARD_API := ["card_bubble", "card_bubble_side", "open_card", "close_card", "screen_pressed"]
const RESULT_API := ["result_fx", "result_anim_running", "result_anim_t", "advance_result",
	"skip_result_anim", "result_stars_landed", "result_coins_label", "result_coins_shown",
	"reward_minis", "result_frags_shown", "coins_chip"]


func _parts(period: String, par: int, mode: String, record: int) -> Variant:
	var s := _gs()
	if not _has(s, ["parts"]):
		return null
	return s.call("parts", period, par, mode, record)


func _const(s: GDScript, name: String) -> Variant:
	var m: Dictionary = s.get_script_constant_map()
	if not m.has(name):
		ok(false, "result_fx.gd sem a constante %s" % name)
		return null
	return m[name]


func _near(a: float, b: float, msg: String, tol := TOL) -> void:
	checks += 1
	if absf(a - b) > tol:
		erros.append("%s (esperado %.4f, veio %.4f)" % [msg, b, a])


# ================================================================ app, layout e toques

func _erase(path: String) -> void:
	if FileAccess.file_exists(path):
		DirAccess.remove_absolute(path)


func _clean() -> void:
	for f in [PROFILE, SETTINGS, TELEMETRY]:
		_erase(f)


func _tree() -> SceneTree:
	return Engine.get_main_loop()


var _old_size := Vector2i.ZERO


func _app(art: bool = false, mode: String = Econ.MODE_PROGRESSION) -> Control:
	_clean()
	_old_size = _tree().root.size
	_tree().root.size = SCREEN
	var app: Control = load("res://scenes/main.tscn").instantiate()
	app.profile_path = PROFILE
	app.legacy_path = LEGACY
	app.settings_path = SETTINGS
	app.today_override = DAY
	_tree().root.add_child(app)
	app.game.instant = true
	app.settings.arte = art
	app.apply_art()
	app.set_mode(mode)
	app.profile.evolution = false
	return app


func _close(app: Control) -> void:
	app.get_parent().remove_child(app)
	app.free()
	Engine.time_scale = 1.0
	Kit.set_art(false)
	_spy_off()
	if _old_size != Vector2i.ZERO:
		_tree().root.size = _old_size
	_clean()


func _sim(app: Control) -> Control:
	var sim: Control = SimGame.new()
	app.add_child(sim)
	sim.setup(app)
	sim.instant = false
	return sim


## Layout sem quadros: tamanho dos nós com âncora cheia (o primeiro layout pode deixar um
## tamanho velho, maior), reshaping dos Labels e NOTIFICATION_SORT_CHILDREN de cima para baixo.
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


## Toque de verdade (aperta e solta) no ponto global `pos` do canvas.
func _click(pos: Vector2) -> void:
	var at: Vector2 = _tree().root.get_final_transform() * pos
	for down in [true, false]:
		var ev := InputEventMouseButton.new()
		ev.button_index = MOUSE_BUTTON_LEFT
		ev.button_mask = MOUSE_BUTTON_MASK_LEFT if down else 0
		ev.pressed = down
		ev.position = at
		ev.global_position = at
		_tree().root.push_input(ev, true)


func _sfx() -> Node:
	return _tree().root.get_node_or_null("Sfx")


func _spy() -> Node:
	var s := _sfx()
	if s == null:
		return null
	s.set("spy", true)
	s.set("spy_log", [])
	s.set("volume", 80)
	s.set("muted", false)
	return s


func _spy_off() -> void:
	var s := _sfx()
	if s != null:
		s.set("spy", false)
		s.set("spy_log", [])


func _estrelas() -> int:
	var s := _sfx()
	if s == null:
		return -1
	var l: Variant = s.get("spy_log")
	return (l as Array).count("estrela") if l is Array else -1


func _index_of(app: Control, id: String) -> int:
	for i in app.levels.size():
		if app.levels[i]["id"] == id:
			return i
	ok(false, "fase %s não achada" % id)
	return -1


## Fase 6x6 de Mata; `inimigos` = [[tipo, x, y], ...]; `casas` = {Vector2i: "~"|"#"}.
func _lv(inimigos: Array, mao: Array, casas: Dictionary = {}, hint := "teste") -> Dictionary:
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
		"id": "t-limpo", "name": "teste", "hint": hint, "book": 0, "number": 1, "n": 1,
		"map": mapa, "enemies": es, "hand": mao, "par": mao.size(), "period": "dia",
	}


## Vitória 3★ de um guardião (o lenhador, 1 de vida, cai no latido).
func _vitoria() -> Dictionary:
	return {"lv": _lv([["lenhador", 3, 2]], ["caramelo"]), "pl": [g("caramelo", 0, 2, DIREITA)]}


## P36-01: o grileiro (2 de vida) leva o latido e sobra.
func _derrota() -> Dictionary:
	return {"lv": _lv([["grileiro", 3, 2]], ["caramelo"]), "pl": [g("caramelo", 0, 2, DIREITA)]}


## P36-13: ordem 3.2 = Mula, Caramelo, Saci (a mão está em outra ordem).
func _c13() -> Dictionary:
	return {"lv": _lv([["lenhador", 5, 0]], ["saci", "caramelo", "mula"]),
		"pl": [g("mula", 0, 1, DIREITA), g("caramelo", 1, 3, DIREITA), g("saci", 4, 5)]}


## P36-06: derrota com 3 eventos (passo a passo 0/3).
func _c02() -> Dictionary:
	return {"lv": _lv([["grileiro", 4, 2], ["drone", 3, 2]], ["caramelo"]), "pl": [g("caramelo", 0, 2, DIREITA)]}


## Abre uma fase avulsa na tela (campanha, índice 0: id fora de `liberadas`, nada grava).
func _open(game: Control, lv: Dictionary, index := 0) -> void:
	game.level_index = index
	game._show_level(lv)


## Retângulo global da casa `c` do tabuleiro.
func _cell_rect(game: Control, c: Vector2i) -> Rect2:
	var b: Control = game.board
	var cs: float = b.cell_size()
	var o: Vector2 = b.origin()
	return Rect2(b.get_global_rect().position + o + Vector2(c) * cs, Vector2(cs, cs))


## Primeira casa válida para `gid` com y em [ymin, ymax], fora de `skip`.
func _free_cell(game: Control, gid: String, ymin: int, ymax: int, skip: Array = []) -> Vector2i:
	for y in range(ymin, ymax + 1):
		for x in 6:
			var c := Vector2i(x, y)
			if skip.has(c):
				continue
			if Rules.placement_error(game.level, game.board.placements, gid, c, game.placement_index(gid)) == "":
				return c
	ok(false, "sem casa livre para %s com y em [%d, %d]" % [gid, ymin, ymax])
	return Vector2i(-1, -1)


func _labels(root: Node, out: Array = []) -> Array:
	if root is Label:
		out.append(root)
	for c in root.get_children():
		_labels(c, out)
	return out


func _label_texts(root: Node) -> Array:
	return _labels(root).map(func(l): return (l as Label).text)


func _all_ignore(root: Node, tag: String) -> void:
	if root is Control:
		eq((root as Control).mouse_filter, Control.MOUSE_FILTER_IGNORE, "%s: %s com mouse_filter IGNORE" % [tag, root.name])
	for c in root.get_children():
		_all_ignore(c, tag)


func _visible_buttons(root: Node, out: Array = []) -> Array:
	if root is Button and (root as Button).is_visible_in_tree():
		out.append(root)
	for ch in root.get_children():
		_visible_buttons(ch, out)
	return out


## Estrelas cheias em `overlay_stars` (Kit.set_stars grava a textura no meta `art_tex`).
func _full_stars(row: Node) -> int:
	var n := 0
	for c in row.get_children():
		if c.has_meta("art_tex") and str(c.get_meta("art_tex")) == "ui_estrela_cheia":
			n += 1
	return n


## Peça do Resultado à vista (null = não existe, conta como escondida: sem arte ela pode
## nem ser criada).
func _shown(v: Variant) -> bool:
	return v is CanvasItem and (v as CanvasItem).is_visible_in_tree()


## mouse_filter do `result_fx`; sem o nó (sem arte), nada engole o toque: IGNORE.
func _fx_filter(game: Control) -> int:
	var v: Variant = game.get("result_fx")
	return (v as Control).mouse_filter if v is Control else Control.MOUSE_FILTER_IGNORE


## `n` visível considerando só os pais até `top` (o overlay fecha ao sair; as peças não).
func _visible_under(n: Node, top: Node) -> bool:
	var cur := n
	while cur != null and cur != top:
		if cur is CanvasItem and not (cur as CanvasItem).visible:
			return false
		cur = cur.get_parent()
	return true


## Chip de moedas do Resultado (PanelContainer em volta de `result_coins_label`).
func _result_chip(game: Control) -> Control:
	var n: Node = game.get("result_coins_label")
	while n != null and not (n is PanelContainer):
		n = n.get_parent()
	return n


func _goal_vis(game: Control) -> bool:
	return (game.get("goal_popup") as CanvasItem).visible


func _card_vis(game: Control) -> bool:
	return (game.get("card_bubble") as CanvasItem).visible


## Vence c1-05 (exemplo da Dica) pela primeira vez no sim, com 420 moedas, arte ligada:
## devolve o sim com o Resultado aberto (resolução já toda rodada pelo relógio simulado).
func _win_c105(app: Control, coins := 420) -> Control:
	var i := _index_of(app, "c1-05")
	if not app.profile.liberadas.has("c1-05"):
		app.profile.liberadas.append("c1-05")
	app.profile.coins = coins
	var sim := _sim(app)
	sim.start_level(i)
	_layout(app)
	UiDriver.place(sim, HintExamples.load_all()["c1-05"])
	sim.resolve()
	sim.run_all()
	_layout(app)
	return sim


# ================================================================ P53-01 (puro)

func test_icones_do_objetivo_por_modo() -> void:  # P53-01
	var a: Variant = _parts("Dia", 2, "campaign", 2)
	if a == null:
		return
	eq(a, [
		{"kind": "period", "text": "Dia"}, {"kind": "record", "stars": 2},
		{"kind": "goal", "text": "3★:"}, {"kind": "guardians", "count": 2, "text": "×2"},
		{"kind": "power", "text": "Poder 1"}, {"kind": "more", "text": "?"},
	], "campanha, Dia, par 2, recorde 2")
	eq(_parts("Noite", 1, "infinite", 3), [
		{"kind": "period", "text": "Noite"}, {"kind": "record", "stars": 3},
		{"kind": "goal", "text": "3★:"}, {"kind": "guardians", "count": 1, "text": "×1"},
		{"kind": "power", "text": "Poder 1"}, {"kind": "more", "text": "?"},
	], "Infinito, Noite, par 1, recorde 3")
	eq(_parts("Dia", 4, "daily", 0), [
		{"kind": "period", "text": "Dia"}, {"kind": "goal", "text": "3★:"},
		{"kind": "guardians", "count": 4, "text": "×4"}, {"kind": "power", "text": "Poder 1"},
		{"kind": "tries", "text": "1 tentativa"}, {"kind": "more", "text": "?"},
	], "Desafio: sem record, com tries antes do more")
	eq(_parts("Dia", 2, "campaign", 2), a, "pura: mesma entrada, mesma saída")


func test_goal_strip_e_result_fx_sao_puros() -> void:  # 7 (contrato): RefCounted, só static, sem relógio
	for path in [GOAL_STRIP, RESULT_FX]:
		var s := _script(path, path.get_file())
		if s == null:
			continue
		eq(str(s.get_instance_base_type()), "RefCounted", "%s extends RefCounted" % path.get_file())
		var txt := FileAccess.get_file_as_string(path)
		for proibido in ["randi", "randf", "Time.", "OS.get_ticks", "get_tree", "Engine."]:
			ok(not txt.contains(proibido), "%s usa '%s'" % [path.get_file(), proibido])
		for m in s.get_script_method_list():
			if not str(m["name"]).begins_with("_"):
				ok((int(m["flags"]) & METHOD_FLAG_STATIC) != 0, "%s: %s não é static" % [path.get_file(), m["name"]])


# ================================================================ P53-08 (puro)

func test_constantes_do_resultado_animado() -> void:  # 7.5
	var s := _rf()
	if s == null:
		return
	var want := {
		"STAR_GAP": 0.30, "STAR_FALL": 0.40, "STAR_DROP": 220.0, "STAR_TILT": -30.0,
		"STAR_FROM": 1.4, "LAND_TIME": 0.12, "COIN_GAP": 0.06, "COIN_FLY": 0.45,
		"FRAG_DELAY": 0.15, "FRAG_GAP": 0.06, "FRAG_SPREAD": 0.66, "FRAG_FLY": 0.50,
		"ARC_RISE": 140.0, "RESULT_MAX": 2.5,
	}
	for k in want:
		var v: Variant = _const(s, k)
		if v != null:
			_near(float(v), float(want[k]), k)
	for k in ["COINS_PER_ICON", "COIN_ICONS_MAX"]:
		var v: Variant = _const(s, k)
		if v != null:
			eq(v, 10 if k == "COINS_PER_ICON" else 8, k)


func test_icones_de_moeda_e_contador() -> void:  # P53-08
	var s := _rf()
	if not _has(s, ["coin_icons", "counter_at"]):
		return
	for pair in [[0, 0], [5, 1], [10, 1], [30, 3], [45, 5], [200, 8], [-10, 0]]:
		eq(s.call("coin_icons", pair[0]), pair[1], "coin_icons(%d)" % pair[0])
	eq([1, 2, 3].map(func(k): return s.call("counter_at", 420, 30, k, 3)), [430, 440, 450], "counter_at(420, 30, k, 3)")
	eq(s.call("counter_at", 420, 30, 0, 3), 420, "nada chegou: valor de antes")
	eq(s.call("counter_at", 0, 45, 5, 5), 45, "landed = n dá o valor exato")
	eq(s.call("counter_at", 0, 45, 2, 5), 18, "divisão inteira")


func test_fragmentos_e_tempo_total() -> void:  # P53-08
	var s := _rf()
	if not _has(s, ["frag_icons", "total", "timeline"]):
		return
	eq(s.call("frag_icons", {"caramelo": 3, "saci": 3}),
		["caramelo", "caramelo", "caramelo", "saci", "saci", "saci"], "frag_icons na ordem do dicionário")
	eq(s.call("frag_icons", {}), [], "sem fragmentos")
	var four := {"caramelo": 3, "saci": 3, "curupira": 3, "mula": 3}
	_near(float(s.call("total", 3, 30, {"caramelo": 3, "saci": 3}, 1)), 2.07, "c1-05: 3★, +30, 2×3")
	var worst := float(s.call("total", 3, 80, four, 1))
	_near(worst, 2.43, "pior caso: 3★, 8 moedas, 12 fragmentos")
	var max_t: float = s.get_script_constant_map().get("RESULT_MAX", 2.5)
	ok(worst <= max_t + TOL, "pior caso ≤ RESULT_MAX")
	var worst2 := float(s.call("total", 3, 80, four, 2))
	_near(worst2, 1.215, "pior caso em 2×")
	ok(worst2 <= 1.25 + TOL, "2×: ≤ 1,25 s")
	_near(float(s.call("total", 1, 0, {}, 1)), 0.52, "1★ sem recompensa")
	_near(float(s.call("total", 3, 0, {}, 1)), 1.12, "3★ sem recompensa")
	_near(float(s.call("total", 2, 0, {}, 1)), 0.82, "2★ sem recompensa")
	_near(float(s.call("total", 3, 5, {}, 1)), 1.57, "Infinito: 3★, +5 (1 moeda)")
	ok(s.call("timeline", 3, 30, {"caramelo": 3, "saci": 3}) is Dictionary, "timeline devolve Dictionary")
	eq(s.call("total", 3, 30, {"caramelo": 3, "saci": 3}, 1), s.call("total", 3, 30, {"caramelo": 3, "saci": 3}, 1), "pura")


func test_pose_da_estrela_e_arco() -> void:  # P53-08
	var s := _rf()
	if not _has(s, ["star_pose", "arc_point"]):
		return
	var p0: Dictionary = s.call("star_pose", 0.0)
	_near(float(p0.get("offset_y", 0)), -220.0, "u=0: offset_y")
	_near(float(p0.get("rot", 0)), -30.0, "u=0: rot")
	_near(float(p0.get("scale_y", 0)), 1.4, "u=0: scale_y")
	var p1: Dictionary = s.call("star_pose", 1.0)
	_near(float(p1.get("offset_y", 9)), 0.0, "u=1: offset_y")
	_near(float(p1.get("rot", 9)), 0.0, "u=1: rot")
	_near(float(p1.get("scale_y", 9)), 1.0, "u=1: scale_y")
	_near(float(p1.get("scale_x", 9)), 1.0, "u=1: scale_x")
	eq(p1.get("dark"), false, "u=1: frente")
	var q: Dictionary = s.call("star_pose", 0.25)
	_near(float(q.get("scale_x", 0)), 0.15 * float(q.get("scale_y", 0)), "u=0,25: de perfil (piso 0,15)")
	eq((s.call("star_pose", 0.1) as Dictionary).get("dark"), false, "u=0,1: frente")
	eq((s.call("star_pose", 0.5) as Dictionary).get("dark"), true, "u=0,5: verso")
	var mid: Dictionary = s.call("star_pose", 0.5)
	_near(float(mid.get("offset_y", 0)), -220.0 * 0.75, "u=0,5: QUAD in (−220·(1 − u²))")
	var a := Vector2(10, 300)
	var b := Vector2(400, 40)
	ok((s.call("arc_point", a, b, 0.0) as Vector2).is_equal_approx(a), "arc_point(a, b, 0) == a")
	ok((s.call("arc_point", a, b, 1.0) as Vector2).is_equal_approx(b), "arc_point(a, b, 1) == b")
	var m: Vector2 = s.call("arc_point", a, b, 0.5)
	_near(m.x, 205.0, "meio do arco: x no meio")
	ok(m.y < (a.y + b.y) / 2.0 - 1.0, "meio do arco sobe (y %.1f)" % m.y)


# ================================================================ P53-02 faixa

func test_faixa_de_icones_bate_com_c1_05_e_o_texto_completo_nao_muda() -> void:  # P53-02
	var app := _app(true)
	var game: Control = app.game
	if not _need(game, GOAL_API):
		_close(app)
		return
	app.profile.liberadas.append("c1-05")
	app.profile.stars["c1-05"] = 2
	app.play_level(_index_of(app, "c1-05"))
	_layout(app)
	eq(game.get("goal_parts"), _parts("Dia", 2, "campaign", 2), "goal_parts = parts(Dia, 2, campaign, 2)")
	eq(game.band_label.text, C105_BAND, "band_label: texto de hoje")
	eq(game.hint_label.text, C105_HINT, "hint_label: texto de hoje")
	var band: Control = game.band
	var popup: Control = game.get("goal_popup")
	ok(not band.is_ancestor_of(game.band_label), "band_label saiu da faixa")
	ok(popup.is_ancestor_of(game.band_label), "band_label no goal_popup")
	ok(popup.is_ancestor_of(game.hint_label), "hint_label no goal_popup")
	eq(band.mouse_filter, Control.MOUSE_FILTER_STOP, "faixa recebe o toque")
	var texts := _label_texts(band)
	for t in ["Dia", "3★:", "×2", "Poder 1", "?"]:
		ok(texts.has(t), "faixa mostra '%s' (veio %s)" % [t, str(texts)])
	eq(texts.count("·"), 3, "3 separadores (nenhum entre 3★: e o aro, nem antes do ?)")
	var cheias := 0
	for n in band.find_children("*", "TextureRect", true, false):
		if n.has_meta("art_tex") and str(n.get_meta("art_tex")) == "ui_estrela_cheia":
			cheias += 1
	eq(cheias, 2, "com arte: recorde em 2 estrelas cheias do kit")
	ok(not texts.has("★★☆"), "com arte: recorde não é texto")
	for n in band.find_children("*", "Button", true, false):
		ok(false, "faixa não tem Button (%s)" % n.name)
	ok(band.size.y <= 46.0, "faixa de uma linha (altura %.0f)" % band.size.y)
	_close(app)


func test_aro_de_guardioes_conta_o_par_de_cada_fase() -> void:  # P53-02
	var app := _app(false, Econ.MODE_TEST)
	var game: Control = app.game
	if not _need(game, GOAL_API):
		_close(app)
		return
	var seen := {}
	for i in app.game_count:
		var lv: Dictionary = app.levels[i]
		app.play_level(i)
		var parts: Variant = game.get("goal_parts")
		var count := -1
		var period := ""
		if parts is Array:
			for p in parts:
				if str(p.get("kind", "")) == "guardians":
					count = int(p.get("count", -1))
				if str(p.get("kind", "")) == "period":
					period = str(p.get("text", ""))
		eq(count, int(lv["par"]), "%s: aro com o par" % lv["id"])
		eq(period, "Noite" if lv.get("period", "dia") == "noite" else "Dia", "%s: período" % lv["id"])
		seen[int(lv["par"])] = true
	ok(seen.has(1) and seen.has(2), "conferiu fases com par 1 e par 2")
	_close(app)


func test_faixa_nos_outros_modos() -> void:  # P53-02, 7.1 (Treino/Teste, sandbox, Infinito, Desafio)
	var app := _app(false, Econ.MODE_TEST)
	var game: Control = app.game
	if not _need(game, GOAL_API):
		_close(app)
		return
	# Modo Teste: campanha com o recorde de profile.stars
	app.profile.stars["c1-05"] = 1
	app.play_level(_index_of(app, "c1-05"))
	eq(game.get("goal_parts"), _parts("Dia", 2, "campaign", 1), "Modo Teste: campaign")
	var heights: Array = []
	_layout(app)
	heights.append((game.band as Control).size.y)
	# sem arte: recorde em texto
	ok(_label_texts(game.band).has("★☆☆"), "sem arte: recorde em texto (★☆☆)")
	# sandbox
	app.settings.debug = true
	var sb: int = app.game_count
	app.play_level(sb)
	var lv: Dictionary = app.levels[sb]
	var per := "Noite" if lv.get("period", "dia") == "noite" else "Dia"
	eq(game.get("goal_parts"), _parts(per, int(lv["par"]), "campaign", int(app.profile.stars.get(lv["id"], 0))), "sandbox: campaign")
	# Infinito: record de inf_stars
	var inf := LevelLoader.load_infinite(1)
	app.profile.inf_stars[inf["id"]] = 3
	game.start_infinite(inf)
	var iper := "Noite" if inf.get("period", "dia") == "noite" else "Dia"
	eq(game.get("goal_parts"), _parts(iper, int(inf["par"]), "infinite", 3), "Infinito: infinite com inf_stars")
	_layout(app)
	heights.append((game.band as Control).size.y)
	# Desafio do Dia
	app.open_daily()
	var d: Dictionary = game.level
	var dper := "Noite" if d.get("period", "dia") == "noite" else "Dia"
	eq(game.get("goal_parts"), _parts(dper, int(d["par"]), "daily", 0), "Desafio: daily")
	ok(_label_texts(game.band).has("1 tentativa"), "Desafio: '1 tentativa' na faixa")
	_layout(app)
	heights.append((game.band as Control).size.y)
	eq(heights.min(), heights.max(), "faixa com a mesma altura em todo modo (%s)" % str(heights))
	_close(app)


# ================================================================ P53-03 balão do objetivo

func test_balao_do_objetivo_abre_sozinho_fecha_no_toque_e_reabre() -> void:  # P53-03
	var app := _app()
	var game: Control = app.game
	if not _need(game, GOAL_API):
		_close(app)
		return
	app.profile.liberadas.append("c1-05")
	var i := _index_of(app, "c1-05")
	app.play_level(i)
	_layout(app)
	var popup: Control = game.get("goal_popup")
	ok(popup.visible, "abre sozinho ao abrir a fase")
	ok(popup.is_ancestor_of(game.band_label) and popup.is_ancestor_of(game.hint_label), "com band_label e hint_label")
	ok(game.hint_label.visible, "dica não vazia: visível")
	_all_ignore(popup, "goal_popup")
	var col: Node = game.board.get_parent()
	ok(not col.is_ancestor_of(popup), "fora da coluna")
	var r := popup.get_global_rect()
	_near(r.position.x, float(Kit.MARGIN), "x = Kit.MARGIN", 1.0)
	_near(r.size.x, 684.0, "largura 684", 1.0)
	# P68 (CARTOES §7.2/§7.7): nunca cobre as casas; abre na faixa dos balões (lower ou upper); antes: topo = fundo da faixa + 6
	if _need(game, ["board_rect", "goal_popup_side"]):
		ok(not r.intersects(game.board_rect()), "não cruza as 36 casas")
		ok(["lower", "upper"].has(game.get("goal_popup_side")), "goal_popup_side lower ou upper")
	# toque na faixa: continua aberto
	game.screen_pressed((game.band as Control).get_global_rect().get_center())
	ok(popup.visible, "toque na faixa com ele aberto: fica aberto")
	# toque numa casa vazia: fecha e o MESMO toque posiciona o selecionado
	var sel: String = game.selected
	var c := _free_cell(game, sel, 0, 5)
	game.screen_pressed(_cell_rect(game, c).get_center())
	game.tap_cell(c)
	ok(not popup.visible, "toque fora da faixa fecha")
	ok(game.placement_index(sel) >= 0, "o toque que fecha posiciona o %s" % sel)
	# reabre pela faixa
	game.open_goal()
	ok(popup.visible, "open_goal() reabre")
	# Limpar, Dica e balão do guardião fecham
	game._on_clear()
	ok(not popup.visible, "Limpar fecha")
	game.open_goal()
	app.set_mode(Econ.MODE_TEST)
	game.use_hint()
	ok(not popup.visible, "Dica fecha")
	game.open_goal()
	game.open_card("caramelo")
	ok(not popup.visible, "abrir o balão do guardião fecha o do objetivo")
	ok(_card_vis(game), "balão do guardião aberto")
	game.open_goal()
	ok(popup.visible and not _card_vis(game), "abrir o do objetivo fecha o do guardião")
	game.close_goal()
	ok(not popup.visible, "close_goal()")
	_close(app)


func test_balao_do_objetivo_fechado_na_resolucao_e_no_tentar_de_novo() -> void:  # P53-03
	var app := _app()
	var sim := _sim(app)
	if not _need(sim, GOAL_API):
		_close(app)
		return
	var c := _vitoria()
	_open(sim, c["lv"])
	app.call("_show", "game")
	UiDriver.place(sim, c["pl"])
	sim.open_goal()
	ok(_goal_vis(sim), "aberto antes do RESOLVER")
	sim.resolve()
	ok(sim.busy, "resolvendo")
	ok(not _goal_vis(sim), "RESOLVER fecha")
	sim.open_goal()
	ok(not _goal_vis(sim), "open_goal() com busy: continua fechado")
	sim.run_all()
	ok(sim.overlay.visible, "Resultado aberto")
	ok(not _goal_vis(sim), "fechado depois da resolução")
	sim.retry()
	ok(not _goal_vis(sim), "Tentar de novo não reabre")
	sim.start_level(0)
	ok(_goal_vis(sim), "abrir outra fase (start_level) reabre")
	_close(app)


func test_balao_do_objetivo_no_desafio_e_no_painel_de_ja_jogado() -> void:  # P53-03
	var app := _app()
	var game: Control = app.game
	if not _need(game, GOAL_API):
		_close(app)
		return
	app.open_daily()
	ok(game.daily_mode, "Desafio aberto")
	ok(_goal_vis(game), "abre sozinho no Desafio")
	var t: String = game.band_label.text
	ok(t.contains(" · Poder 1 para todos · uma tentativa · Para 3★: vença com "), "texto do Desafio: " + t)
	ok((game.get("goal_popup") as Control).is_ancestor_of(game.band_label), "band_label no balão")
	UiDriver.place(game, Rules.solve(game.level, 1)["example"])
	game.resolve()
	ok(game.overlay.visible and not _goal_vis(game), "Resultado aberto, balão fechado")
	app.go_back()
	app.open_daily()
	ok(game.daily_saved, "painel de já jogado")
	ok(not _goal_vis(game), "show_daily_saved não abre o balão")
	_close(app)


func test_balao_do_objetivo_sem_dica_fica_so_com_a_linha_1() -> void:  # 7.2
	var app := _app()
	var game: Control = app.game
	if not _need(game, GOAL_API):
		_close(app)
		return
	game.start_infinite(_lv([["lenhador", 3, 2]], ["caramelo"], {}, ""))
	ok(_goal_vis(game), "abre sozinho no Infinito")
	eq(game.hint_label.text, "", "dica vazia")
	ok(not game.hint_label.visible, "dica vazia: rótulo some")
	ok(game.band_label.visible, "linha 1 visível")
	_close(app)


func test_toque_atravessa_o_balao_do_objetivo_e_posiciona() -> void:  # 7.2 (IGNORE), 7.3 (_input); P68: o balão não cobre mais casas
	var app := _app()
	var game: Control = app.game
	app.set_mode(Econ.MODE_TEST)
	app.play_level(_index_of(app, "c1-05"))
	_layout(app)
	var sel: String = game.selected
	var popup: Variant = game.get("goal_popup")
	var target := Vector2i(-1, -1)
	if popup != null and (popup as Control).visible:
		var pr := (popup as Control).get_global_rect()
		for y in 6:
			for x in 6:
				var c := Vector2i(x, y)
				ok(not pr.has_point(_cell_rect(game, c).get_center()), "o balão não cobre a casa (%d,%d) (P68)" % [x, y])
		target = _free_cell(game, sel, 0, 1)
	else:
		ok(false, "goal_popup aberto ao abrir a fase")
	if target.x < 0:
		target = _free_cell(game, sel, 0, 1)
	_click(_cell_rect(game, target).get_center())
	eq(game.placement_index(sel), 0, "o toque posicionou o %s" % sel)
	if game.placement_index(sel) >= 0:
		eq(game.board.placements[0]["cell"], target, "na casa tocada")
	if popup != null:
		ok(not (popup as Control).visible, "o mesmo toque fechou o balão (screen_pressed pelo _input)")
	_close(app)


# ================================================================ P53-04/05 balão do guardião

func test_balao_do_guardiao_ao_selecionar_na_mao() -> void:  # P53-04
	var app := _app(false, Econ.MODE_TEST)
	var game: Control = app.game
	if not _need(game, CARD_API + ["board_rect", "msg_plate"]):
		_close(app)
		return
	app.play_level(_index_of(app, "c1-20"))
	_layout(app)
	var bubble: Control = game.get("card_bubble")
	eq(game.card_label.text, "", "cartão vazio ao abrir")
	ok(not bubble.visible, "balão fechado ao abrir")
	eq(game.get("card_bubble_side"), "", "lado vazio fechado")
	ok(bubble.is_ancestor_of(game.card_label) and bubble.is_ancestor_of(game.preview_label), "card_label e preview_label no balão")
	ok(not game.board.get_parent().is_ancestor_of(bubble), "balão fora da coluna")
	_all_ignore(bubble, "card_bubble")
	var board_size: Vector2 = game.board.size
	var msg: String = game.msg_label.text
	var last := ""
	for gid in game.level["hand"]:
		game.select(gid)
		_layout(app)
		ok(bubble.visible, "%s: balão aberto" % gid)
		ok(["lower", "upper"].has(game.get("card_bubble_side")), "%s: lado lower ou upper (P68, §7.7; era hand)" % gid)
		eq(game.card_label.text, Cards.text_of(gid), "%s: cartão" % gid)
		eq(game.msg_label.text, msg, "%s: msg_label não muda" % gid)
		eq(game.board.size, board_size, "%s: abrir não muda o tabuleiro" % gid)
		ok(not bubble.get_global_rect().intersects(game.board_rect()), "%s: não cruza as 36 casas (P68)" % gid)
		ok(not bubble.get_global_rect().intersects((game.msg_plate as Control).get_global_rect()), "%s: não cruza a msg_plate (P68)" % gid)
		ok(not bubble.get_global_rect().intersects(game.hand_scroll.get_parent().get_global_rect()), "%s: não cobre a mão (P68)" % gid)
		last = gid
		game.screen_pressed(_cell_rect(game, Vector2i(2, 2)).get_center())
		_layout(app)
		ok(not bubble.visible, "%s: o próximo toque fecha" % gid)
		eq(game.get("card_bubble_side"), "", "%s: lado vazio depois de fechar" % gid)
		eq(game.card_label.text, Cards.text_of(gid), "%s: fechar só esconde (texto fica)" % gid)
		eq(game.board.size, board_size, "%s: fechar não muda o tabuleiro" % gid)
	game.open_card(last)
	game.close_card()
	ok(not bubble.visible, "close_card()")
	app.play_level(_index_of(app, "p01"))
	eq(game.card_label.text, "", "abrir outra fase esvazia o cartão")
	ok(not bubble.visible, "e fecha o balão")
	_close(app)


func test_balao_do_guardiao_lado_no_tabuleiro_e_previa() -> void:  # P53-05 (reescrito no P68, §7.12)
	for size in [SCREEN, TALL]:
		_p53_05(size)


func _p53_05(size: Vector2i) -> void:
	var app := _app(true, Econ.MODE_PROGRESSION)
	var game: Control = app.game
	if not _need(game, CARD_API + ["board_rect", "msg_plate"]):
		_close(app)
		return
	_tree().root.size = size
	app.settings.show_reach = true
	app.settings.arrastar = true
	app.profile.liberadas.append("c1-05")
	app.play_level(_index_of(app, "c1-05"))
	_layout(app)
	var tag := "%dx%d" % [size.x, size.y]
	var bubble: Control = game.get("card_bubble")
	eq(game.selected, "caramelo", "Caramelo selecionado ao abrir")
	var clear := func(who: String) -> void:
		ok(not bubble.get_global_rect().intersects(game.board_rect()), "%s: %s: não cruza as 36 casas" % [tag, who])
		ok(not bubble.get_global_rect().intersects((game.msg_plate as Control).get_global_rect()), "%s: %s: não cruza a msg_plate" % [tag, who])
	# Caramelo numa casa com y >= 3: cartão do Caramelo (não do Saci), balão embaixo
	var low := _free_cell(game, "caramelo", 3, 5)
	game.tap_cell(low)
	_layout(app)
	eq(game.selected, "saci", "%s: o Saci virou o selecionado" % tag)
	ok(bubble.visible, "%s: posicionar abre o balão" % tag)
	eq(game.card_label.text, Cards.text_of("caramelo"), "%s: cartão do posicionado" % tag)
	eq(game.get("card_bubble_side"), "lower", "%s: y >= 3: lower" % tag)
	clear.call("Caramelo")
	var bottom: float = bubble.get_global_rect().end.y
	eq(game.preview_label.text, PREVIEW_TEXT, "%s: legenda da prévia" % tag)
	ok(game.preview_label.visible, "%s: legenda visível" % tag)
	game.screen_pressed(Vector2(360, 5))
	ok(not bubble.visible, "%s: toque fecha" % tag)
	ok(not game.board.preview.is_empty(), "%s: a prévia no tabuleiro não some com o balão" % tag)
	# Saci numa casa com y <= 2: mesmo lugar (lower, fundo no mesmo y)
	var high := _free_cell(game, "saci", 0, 2)
	game.tap_cell(high)
	_layout(app)
	eq(game.card_label.text, Cards.text_of("saci"), "%s: cartão do Saci" % tag)
	eq(game.get("card_bubble_side"), "lower", "%s: y <= 2: lower também" % tag)
	_near(bubble.get_global_rect().end.y, bottom, "%s: fundo do balão no mesmo y" % tag, 1.0)
	clear.call("Saci")
	# girar o Caramelo: abre no mesmo lugar
	game.select("caramelo")
	game.tap_cell(low)
	_layout(app)
	eq(game.get("card_bubble_side"), "lower", "%s: girar: lower" % tag)
	eq(game.card_label.text, Cards.text_of("caramelo"), "%s: girar: cartão do Caramelo" % tag)
	_near(bubble.get_global_rect().end.y, bottom, "%s: girar: fundo no mesmo y" % tag, 1.0)
	# alcance desligado: só o cartão
	app.settings.show_reach = false
	game.select("caramelo")
	game.tap_cell(low)
	eq(game.preview_label.text, "", "%s: sem alcance: legenda vazia" % tag)
	ok(not game.preview_label.visible, "%s: sem alcance: legenda invisível" % tag)
	ok(bubble.visible, "%s: sem alcance: o balão abre só com o cartão" % tag)
	# casa inválida (pedra): erro, sem balão
	game.close_card()
	game.select("caramelo")
	game.close_card()
	game.tap_cell(Vector2i(5, 5))
	eq(str(game.msg_label.theme_type_variation), Kit.WARN, "%s: pedra: mensagem de erro" % tag)
	ok(not bubble.visible, "%s: erro de posicionamento não abre o balão" % tag)
	# tirar o Saci (tocar nele com outro selecionado): volta para a mão
	game.select("caramelo")
	game.tap_cell(high)
	eq(game.placement_index("saci"), -1, "%s: Saci voltou para a mão" % tag)
	eq(game.get("card_bubble_side"), "lower", "%s: tirado: lower" % tag)
	eq(game.card_label.text, Cards.text_of("saci"), "%s: tirado: cartão do Saci" % tag)
	# arrastar da mão e arrastar um posicionado
	var high2 := _free_cell(game, "saci", 0, 2)
	game.drag_from_hand("saci", high2)
	eq(game.placement_index("saci"), 1, "%s: arrastou o Saci da mão" % tag)
	eq(game.get("card_bubble_side"), "lower", "%s: arrastar da mão: lower" % tag)
	eq(game.card_label.text, Cards.text_of("saci"), "%s: arrastar da mão: cartão do Saci" % tag)
	var low2 := _free_cell(game, "saci", 3, 5, [low])
	game.drag_placed(high2, low2)
	_layout(app)
	eq(game.get("card_bubble_side"), "lower", "%s: arrastar posicionado: lower" % tag)
	clear.call("arrastar")
	_close(app)


func test_baloes_nao_cobrem_a_fileira_de_acoes() -> void:  # 7.4
	var app := _app(true)
	var game: Control = app.game
	if not _need(game, GOAL_API + CARD_API):
		_close(app)
		return
	app.profile.liberadas.append("c1-05")
	app.play_level(_index_of(app, "c1-05"))
	_layout(app)
	var actions: Rect2 = game.action_row.get_global_rect()
	var popup: Control = game.get("goal_popup")
	ok(not popup.get_global_rect().intersects(actions), "goal_popup longe das ações")
	for gid in game.level["hand"]:
		game.select(gid)
		_layout(app)
		ok(not (game.get("card_bubble") as Control).get_global_rect().intersects(actions), "balão de %s longe das ações" % gid)
		ok(not (game.get("card_bubble") as Control).get_global_rect().intersects(game.hand_scroll.get_global_rect()), "balão de %s não cobre a mão" % gid)
	_close(app)


# ================================================================ P53-06 o que o P36 deixou fixo

func test_baloes_fechados_na_vez_de_cada_guardiao() -> void:  # P53-06
	var app := _app()
	var sim := _sim(app)
	if not _need(sim, GOAL_API + CARD_API):
		_close(app)
		return
	var c := _c13()
	_open(sim, c["lv"])
	app.call("_show", "game")
	UiDriver.place(sim, c["pl"])
	sim.open_card("saci")
	ok(_card_vis(sim), "balão do guardião aberto antes do RESOLVER")
	sim.resolve()
	ok(not _card_vis(sim) and not _goal_vis(sim), "RESOLVER fecha os dois")
	sim.open_card("saci")
	ok(not _card_vis(sim), "durante a resolução o balão do guardião não abre")
	var agora: Array = []
	for k in 100000:
		var t: String = sim.msg_label.text
		if t.begins_with("Agora:") and (agora.is_empty() or agora.back() != t):
			agora.append(t)
			ok(not _card_vis(sim) and not _goal_vis(sim), "balões fechados em '%s'" % t)
		if not sim.advance():
			break
	eq(agora, ["Agora: 1 · Mula sem Cabeça", "Agora: 2 · Caramelo", "Agora: 3 · Saci"], "msg_label com a vez (5.4)")
	eq(sim.overlay_title.text, "Faltou derrubar: Lenhador (1 de vida)", "derrota de hoje")
	_close(app)


func test_aviso_de_poder_fica_no_evo_row_com_o_balao_aberto_ou_fechado() -> void:  # P53-06 (P36-14)
	var app := _app()
	var game: Control = app.game
	if not _need(game, CARD_API):
		_close(app)
		return
	var p: RefCounted = app.profile
	p.guardians["caramelo"]["unlocked"] = true
	p.guardians["caramelo"]["level"] = 10
	p.guardians["saci"]["unlocked"] = true
	p.guardians["saci"]["level"] = 1
	p.evolution = true
	_open(game, _lv([["grileiro", 3, 2]], ["caramelo", "saci"]))
	app.call("_show", "game")
	UiDriver.place(game, [g("caramelo", 0, 2, DIREITA)])
	ok(_card_vis(game), "balão aberto depois de posicionar")
	eq(game.power_warn_label.text, WARN, "aviso com o balão aberto")
	ok(game.evo_row.is_ancestor_of(game.power_warn_label) and game.power_warn_label.is_visible_in_tree(), "no evo_row, visível")
	game.close_card()
	eq(game.power_warn_label.text, WARN, "aviso com o balão fechado")
	ok(game.power_warn_label.is_visible_in_tree(), "continua visível")
	ok(not (game.get("card_bubble") as Control).is_ancestor_of(game.msg_label), "msg_label fora do balão")
	ok(not (game.get("card_bubble") as Control).is_ancestor_of(game.power_warn_label), "aviso fora do balão")
	_close(app)


func test_passo_a_passo_da_derrota_continua_e_fecha_os_baloes() -> void:  # P53-06 (P36-06)
	var app := _app()
	var game: Control = app.game
	if not _need(game, GOAL_API + CARD_API):
		_close(app)
		return
	var c := _c02()
	_open(game, c["lv"])
	app.call("_show", "game")
	UiDriver.place(game, c["pl"])
	game.resolve()
	var textos: Array = _visible_buttons(game.overlay).map(func(b): return b.text)
	textos.sort()
	eq(textos, ["Lista de fases", "Tentar de novo", "Ver passo a passo"], "botões da derrota de hoje")
	game.steps_btn.pressed.emit()
	eq(game.msg_label.text, "0/3 · Antes de resolver.", "passo a passo de hoje")
	ok(not _goal_vis(game) and not _card_vis(game), "passo a passo com os balões fechados")
	_close(app)


# ================================================================ P53-07 altura e RESOLVER

func _board_check(app: Control, size: Vector2i, tag: String, want_cell: float) -> void:
	_tree().root.size = size
	_layout(app)
	var b: Control = app.game.board
	ok(b.size.y >= b.size.x, "%s: tabuleiro limitado pela largura (%.0f×%.0f)" % [tag, b.size.x, b.size.y])
	if want_cell > 0:
		ok(float(b.cell_size()) >= want_cell, "%s: cell_size %.0f ≥ %.0f" % [tag, b.cell_size(), want_cell])


func test_tabuleiro_mais_alto_em_720x1280() -> void:  # P53-07
	for art in [true, false]:
		var app := _app(art)
		app.profile.liberadas.append("c1-05")
		app.play_level(_index_of(app, "c1-05"))
		var tag := "com arte" if art else "sem arte"
		for size in [SCREEN, TALL]:
			_board_check(app, size, "%s %dx%d" % [tag, size.x, size.y], 108.0 if art else 114.0)
			var cs: float = app.game.board.cell_size()
			if art:
				ok(cs > CELL_BEFORE, "%s: maior que antes (%.0f > %.0f)" % [tag, cs, CELL_BEFORE])
			else:
				eq(cs, 114.0, "sem arte: cell_size == 114")
				ok(cs > CELL_BEFORE_NO_ART, "sem arte: maior que antes")
		_close(app)


func test_tabuleiro_limitado_pela_largura_no_modo_teste_e_no_desafio() -> void:  # P53-07
	var app := _app(true, Econ.MODE_TEST)
	app.play_level(_index_of(app, "c1-05"))
	ok(app.game.power_row.visible, "Modo Teste: fileira de Nv")
	_board_check(app, SCREEN, "Modo Teste", 0)
	app.open_daily()
	ok(app.game.daily_mode, "Desafio")
	_board_check(app, SCREEN, "Desafio", 0)
	_close(app)


func test_resolver_continua_o_unico_primario() -> void:  # P53-07
	var app := _app(true)
	var game: Control = app.game
	app.profile.liberadas.append("c1-05")
	app.play_level(_index_of(app, "c1-05"))
	_layout(app)
	eq(game.resolve_btn.theme_type_variation, StringName(Kit.PRIMARY), "RESOLVER é PRIMARY")
	eq(game.resolve_btn.custom_minimum_size, Vector2(216, 88), "216×88")
	_near(game.resolve_btn.size_flags_stretch_ratio, 1.6, "stretch_ratio 1,6")
	ok(game.resolve_btn.size.y >= 88.0, "altura ≥ 88")
	ok(game.resolve_btn.size.x > game.clear_btn.size.x, "mais largo que Limpar")
	ok(game.resolve_btn.size.x > game.hint_btn.size.x, "mais largo que Dica")
	eq(game.resolve_btn.get_theme_font_size("font_size"), 32, "fonte 32")
	for b in _visible_buttons(game):
		if game.overlay.is_ancestor_of(b) or b == game.resolve_btn:
			continue
		ok(str((b as Button).theme_type_variation) != Kit.PRIMARY, "'%s' não é PRIMARY" % (b as Button).text)
	_close(app)


# ================================================================ P53-09/10 resultado da c1-05

func test_vitoria_c1_05_mostra_o_que_rewards_for_deu() -> void:  # P53-09
	var app := _app(true)
	var s := _spy()
	var sim := _win_c105(app)
	if not _need(sim, RESULT_API):
		_close(app)
		return
	var lr := {"id": "c1-05", "mode": Econ.MODE_PROGRESSION, "win": true, "stars": 3, "best_stars": 0,
		"used": ["caramelo", "saci"], "gold": 0, "best_gold": 0}
	var rw: Dictionary = Econ.rewards_for(lr)
	eq(rw["coins"], 30, "rewards_for: 30 moedas")
	eq(rw["fragments"], {"caramelo": 3, "saci": 3}, "rewards_for: 3 + 3 fragmentos")
	eq(sim.last_reward.get("coins"), rw["coins"], "last_reward = rewards_for (moedas)")
	eq(sim.last_reward.get("fragments"), rw["fragments"], "last_reward = rewards_for (fragmentos)")
	ok(sim.overlay.visible, "painel aberto")
	ok(sim.overlay_text.text.contains(C105_REWARD), "texto de hoje: " + sim.overlay_text.text)
	eq(app.profile.coins, 450, "perfil já gravado antes do painel")
	ok(sim.get("result_anim_running"), "animação rodando ao abrir")
	eq(sim.get("result_stars_landed"), 0, "nenhuma estrela pousou")
	eq(_full_stars(sim.overlay_stars), 0, "três vazias ao abrir")
	eq(sim.get("result_coins_shown"), 420, "contador começa em coins − amount")
	eq(_fx_filter(sim), Control.MOUSE_FILTER_STOP, "result_fx engole toques enquanto anima")
	var coins_lbl: Label = sim.get("result_coins_label")
	ok(coins_lbl.is_visible_in_tree(), "chip de moedas do resultado visível (amount > 0)")
	var chip: Control = sim.get("coins_chip")
	var my_chip := coins_lbl.get_parent()
	while my_chip != null and not (my_chip is PanelContainer):
		my_chip = my_chip.get_parent()
	if my_chip != null:
		var a := (my_chip as Control).get_global_rect()
		var b := chip.get_global_rect()
		ok(a.position.distance_to(b.position) <= 2.0 and a.size.distance_to(b.size) <= 2.0, "chip no mesmo lugar do coins_chip (%s vs %s)" % [str(a), str(b)])
	var minis: Control = sim.get("reward_minis")
	ok(minis.is_visible_in_tree(), "miniaturas visíveis (há fragmentos)")
	ok(sim.overlay.is_ancestor_of(minis), "miniaturas no painel")
	eq(_estrelas(), 0 if s != null else -1, "nenhuma estrela toca ao abrir (só no pouso)")
	if s != null:
		s.set("spy_log", [])
	sim.advance_result(0.41)
	eq(sim.get("result_stars_landed"), 1, "0,41 s: 1 estrela")
	eq(_full_stars(sim.overlay_stars), 1, "0,41 s: 1 cheia")
	eq(_estrelas(), 1, "som estrela no pouso da 1ª")
	sim.advance_result(0.30)
	eq(sim.get("result_stars_landed"), 2, "0,71 s: 2 estrelas")
	sim.advance_result(0.30)
	eq(sim.get("result_stars_landed"), 3, "1,01 s: 3 estrelas")
	eq(_estrelas(), 3, "3 sons estrela")
	ok(sim.get("result_anim_running"), "moedas e fragmentos ainda no ar")
	sim.advance_result(1.1)
	eq(sim.get("result_coins_shown"), 450, "contador termina em 450")
	eq(sim.get("result_coins_shown"), app.profile.coins, "== app.profile.coins")
	eq(coins_lbl.text, "450", "chip mostra 450")
	eq(sim.get("result_frags_shown"), {"caramelo": 3, "saci": 3}, "fragmentos que chegaram")
	var minis_txt: Array = _label_texts(minis).filter(func(t): return str(t).begins_with("+"))
	eq(minis_txt, ["+3", "+3"], "rótulos das miniaturas")
	ok(not sim.get("result_anim_running"), "acabou (2,07 s)")
	eq(_fx_filter(sim), Control.MOUSE_FILTER_IGNORE, "result_fx solta os toques")
	eq(_estrelas(), 3, "nenhuma estrela a mais")
	eq(Engine.time_scale, 1.0, "time_scale 1 no Resultado")
	_close(app)


func test_vitoria_c1_05_pelo_relogio_com_pontos_intermediarios() -> void:  # 7.5 (moedas e fragmentos em ordem)
	var app := _app(true)
	var sim := _win_c105(app)
	if not _need(sim, RESULT_API):
		_close(app)
		return
	# moedas: R = 1,00; a 1ª chega em 1,00 + 0,45 = 1,45; a 3ª em 1,57
	sim.advance_result(1.40)
	eq(sim.get("result_coins_shown"), 420, "1,40 s: nenhuma moeda chegou")
	sim.advance_result(0.07)  # 1,47
	eq(sim.get("result_coins_shown"), 430, "1,47 s: 1 de 3 moedas")
	_near(float(sim.get("result_anim_t")), 1.47, "result_anim_t soma o tempo", 0.01)
	sim.advance_result(0.12)  # 1,59
	eq(sim.get("result_coins_shown"), 450, "1,59 s: 3 de 3 moedas")
	# fragmentos: 1,00 + 0,15 + k·0,06 + 0,50 → 1,65 .. 1,95
	eq(sim.get("result_frags_shown").get("caramelo", 0), 0, "1,59 s: nenhum fragmento")
	sim.advance_result(0.08)  # 1,67
	eq(sim.get("result_frags_shown").get("caramelo", 0), 1, "1,67 s: 1º fragmento do Caramelo")
	sim.advance_result(0.30)  # 1,97
	eq(sim.get("result_frags_shown"), {"caramelo": 3, "saci": 3}, "1,97 s: todos")
	ok(sim.get("result_anim_running"), "assentar ainda roda até 2,07")
	sim.advance_result(0.11)  # 2,08
	ok(not sim.get("result_anim_running"), "2,08 s: acabou")
	_close(app)


func test_tocar_pula_e_o_toque_nao_aperta_botao() -> void:  # P53-10
	var app := _app(true)
	var s := _spy()
	var sim := _win_c105(app)
	var next: Button = sim.overlay_next
	ok(next.is_visible_in_tree(), "Próxima fase visível")
	var api := _need(sim, RESULT_API)
	if api:
		if s != null:
			s.set("spy_log", [])
		sim.advance_result(0.5)
		eq(sim.get("result_stars_landed"), 1, "0,5 s: 1 estrela")
	var at := next.get_global_rect().get_center()
	_click(at)
	ok(sim.overlay.visible, "o 1º toque não fecha o painel")
	eq(str(sim.level.get("id", "")), "c1-05", "continua na c1-05")
	ok(str(app.game.level.get("id", "")) != "c1-06", "o 1º toque não apertou Próxima fase")
	if api:
		ok(not sim.get("result_anim_running"), "pulou")
		eq(sim.get("result_stars_landed"), 3, "3 estrelas na hora")
		eq(_full_stars(sim.overlay_stars), 3, "3 cheias")
		eq(sim.get("result_coins_shown"), 450, "chip no final")
		eq(sim.get("result_frags_shown"), {"caramelo": 3, "saci": 3}, "fragmentos no final")
		eq(_label_texts(sim.get("reward_minis")).filter(func(t): return str(t).begins_with("+")), ["+3", "+3"], "+3/+3 na hora")
		eq(_fx_filter(sim), Control.MOUSE_FILTER_IGNORE, "result_fx solta")
		eq(_estrelas(), 3, "as 2 estrelas que faltavam tocam na hora (3 no total)")
	_click(at)
	eq(str(app.game.level.get("id", "")), "c1-06", "o 2º toque em Próxima fase abre a c1-06")
	eq(app.current, "game", "tela Jogo")
	if "goal_popup" in app.game:
		ok(_goal_vis(app.game), "next_level abre o balão do objetivo")
	_close(app)


func test_sair_no_meio_nao_deixa_nada_no_ar() -> void:  # 7.5 Sair
	var app := _app(true)
	var sim := _win_c105(app)
	if not _need(sim, RESULT_API):
		_close(app)
		return
	sim.advance_result(0.9)
	ok(sim.get("result_anim_running"), "no meio")
	sim.leave()
	ok(not sim.get("result_anim_running"), "Sair pula a animação")
	eq(_fx_filter(sim), Control.MOUSE_FILTER_IGNORE, "nada engole toque depois de sair")
	var flying := 0
	var chip := _result_chip(sim)
	var fx: Variant = sim.get("result_fx")
	if fx is Node:
		for n in (fx as Node).find_children("*", "TextureRect", true, false):
			if _visible_under(n, fx) and not n.is_queued_for_deletion() and (chip == null or not chip.is_ancestor_of(n)):
				flying += 1
	eq(flying, 0, "nenhuma peça no ar")
	_close(app)


# ================================================================ P53-11 sem recompensa, sandbox, Teste

func test_rejogar_sem_estrela_nova_so_as_estrelas_caem() -> void:  # P53-11
	var app := _app(true)
	var sim := _win_c105(app)
	if not _need(sim, RESULT_API):
		_close(app)
		return
	sim.skip_result_anim()
	var coins: int = app.profile.coins
	sim.retry()
	sim.resolve()
	sim.run_all()
	ok(sim.overlay_text.text.contains("Sem recompensa nova."), "texto de hoje")
	eq(app.profile.coins, coins, "sem moeda nova")
	ok(sim.get("result_anim_running"), "estrelas caem")
	ok(not _shown(sim.get("reward_minis")), "sem miniaturas")
	ok(not _shown(sim.get("result_coins_label")), "sem chip de moedas voando (amount 0)")
	sim.advance_result(1.05)
	eq(sim.get("result_stars_landed"), 3, "3 estrelas em 1,05")
	ok(sim.get("result_anim_running"), "assentar até 1,12")
	sim.advance_result(0.08)
	ok(not sim.get("result_anim_running"), "acabou em 1,12")
	_close(app)


func test_sandbox_e_modo_teste_estrelas_caem_e_nada_voa() -> void:  # P53-11
	for mode in [Econ.MODE_PROGRESSION, Econ.MODE_TEST]:
		var app := _app(true, mode)
		app.settings.debug = true
		var sim := _sim(app)
		if not _need(sim, RESULT_API):
			_close(app)
			return
		var c := _vitoria()
		var tag := "sandbox" if mode == Econ.MODE_PROGRESSION else "Modo Teste"
		_open(sim, c["lv"], app.game_count if mode == Econ.MODE_PROGRESSION else 0)
		_layout(app)
		UiDriver.place(sim, c["pl"])
		var coins: int = app.profile.coins
		sim.resolve()
		sim.run_all()
		if mode == Econ.MODE_PROGRESSION:
			ok(sim.overlay_text.text.ends_with("Sandbox: nada é salvo."), "%s: texto de hoje" % tag)
		eq(app.profile.coins, coins, "%s: não grava" % tag)
		ok(sim.get("result_anim_running"), "%s: estrelas caem" % tag)
		ok(not _shown(sim.get("reward_minis")), "%s: sem miniaturas" % tag)
		ok(not _shown(sim.get("result_coins_label")), "%s: sem moedas" % tag)
		sim.advance_result(1.2)
		ok(not sim.get("result_anim_running"), "%s: acabou em 1,12" % tag)
		eq(_full_stars(sim.overlay_stars), 3, "%s: 3 cheias" % tag)
		_close(app)


# ================================================================ P53-12 2×, Pular animação, instant

func test_em_2x_o_resultado_dura_a_metade_sem_mexer_no_time_scale() -> void:  # P53-12
	var app := _app(true)
	app.settings.speed = 2
	var sim := _win_c105(app)
	if not _need(sim, RESULT_API):
		_close(app)
		return
	eq(sim.speed, 2, "resolução em 2×")
	eq(Engine.time_scale, 1.0, "time_scale 1 ao abrir o Resultado")
	sim.advance_result(0.21)
	_near(float(sim.get("result_anim_t")), 0.42, "result_anim_t = delta·speed", 0.01)
	eq(sim.get("result_stars_landed"), 1, "0,21 s reais: 1ª estrela (0,40 de 1×)")
	eq(Engine.time_scale, 1.0, "time_scale 1 no meio")
	sim.advance_result(1.25 - 0.21)
	ok(not sim.get("result_anim_running"), "termina em ≤ 1,25 s reais")
	eq(sim.get("result_coins_shown"), app.profile.coins, "estado final")
	eq(Engine.time_scale, 1.0, "time_scale 1 no fim")
	_close(app)


func test_pular_animacao_na_resolucao_abre_o_resultado_no_estado_final() -> void:  # P53-12
	var app := _app(true)
	var i := _index_of(app, "c1-05")
	app.profile.liberadas.append("c1-05")
	app.profile.coins = 420
	var sim := _sim(app)
	if not _need(sim, RESULT_API):
		_close(app)
		return
	sim.start_level(i)
	UiDriver.place(sim, HintExamples.load_all()["c1-05"])
	sim.resolve()
	sim.advance()
	sim.skip_animation()
	sim.run_all()
	ok(sim.overlay.visible, "painel aberto")
	ok(not sim.get("result_anim_running"), "Pular animação: sem animação do Resultado")
	eq(sim.get("result_stars_landed"), 3, "3 estrelas")
	eq(_full_stars(sim.overlay_stars), 3, "3 cheias")
	eq(sim.get("result_coins_shown"), 450, "chip final")
	eq(sim.get("result_frags_shown"), {"caramelo": 3, "saci": 3}, "fragmentos finais")
	eq(_fx_filter(sim), Control.MOUSE_FILTER_IGNORE, "nada engole toque")
	_close(app)


func test_instant_abre_o_resultado_no_estado_final() -> void:  # P53-12
	var app := _app(true)
	var s := _spy()
	var game: Control = app.game
	if not _need(game, RESULT_API):
		_close(app)
		return
	app.profile.liberadas.append("c1-05")
	app.profile.coins = 420
	app.play_level(_index_of(app, "c1-05"))
	UiDriver.place(game, HintExamples.load_all()["c1-05"])
	if s != null:
		s.set("spy_log", [])
	game.resolve()
	ok(not game.get("result_anim_running"), "instant: sem animação")
	eq(_full_stars(game.overlay_stars), 3, "instant: 3 cheias")
	eq(game.get("result_coins_shown"), 450, "instant: chip final")
	eq(game.get("result_frags_shown"), {"caramelo": 3, "saci": 3}, "instant: fragmentos finais")
	if s != null:
		var l: Array = s.get("spy_log")
		eq(l.count("vitoria"), 1, "vitoria uma vez")
		eq(l.count("estrela"), 3, "3 estrelas, como hoje")
	_close(app)


# ================================================================ P53-13 Infinito e Desafio

func test_infinito_primeira_vitoria_voa_moeda_e_fragmentos_e_a_segunda_nada() -> void:  # P53-13 + PROGRESSAO §22.5 (P46b)
	var app := _app(true)
	var sim := _sim(app)
	if not _need(sim, RESULT_API):
		_close(app)
		return
	var lv := LevelLoader.load_infinite(1)
	var sol: Array = Rules.solve(lv, 1)["example"]
	sim.start_infinite(lv)
	_layout(app)
	UiDriver.place(sim, sol)
	sim.resolve()
	sim.run_all()
	ok(sim.overlay_text.text.contains("+5 moedas"), "texto de hoje: " + sim.overlay_text.text)
	ok(sim.get("result_anim_running"), "anima")
	eq(sim.get("result_coins_shown"), app.profile.coins - 5, "contador começa em coins − 5")
	ok(_shown(sim.get("result_coins_label")), "chip de moedas visível")
	var frags: Dictionary = {}
	for p in sol:
		frags[str(p["type"])] = 1
	eq(sim.last_reward.get("fragments"), frags, "P46b: 1 fragmento por guardião posicionado")
	ok(_shown(sim.get("reward_minis")), "1ª vitória: miniaturas visíveis (há fragmentos)")
	sim.skip_result_anim()
	eq(sim.get("result_coins_shown"), app.profile.coins, "termina em app.profile.coins")
	eq(sim.get("result_frags_shown"), sim.last_reward.get("fragments"), "fragmentos que chegaram = last_reward[\"fragments\"]")
	eq(sim.get("result_frags_shown"), frags, "um por guardião posicionado")
	sim.retry()
	sim.resolve()
	sim.run_all()
	ok(not sim.overlay_text.text.contains("moedas"), "2ª vitória: sem moedas no texto")
	ok(not _shown(sim.get("result_coins_label")), "2ª vitória: nenhuma moeda voa")
	eq(sim.last_reward.get("fragments"), {}, "2ª vitória: sem fragmentos")
	ok(not _shown(sim.get("reward_minis")), "2ª vitória: nenhum fragmento voa")
	_close(app)


func test_desafio_voa_as_moedas_da_tentativa_e_ja_jogado_nao_anima() -> void:  # P53-13
	var app := _app(true)
	var sim := _sim(app)
	if not _need(sim, RESULT_API):
		_close(app)
		return
	var lv: Dictionary = Daily.level_for(DAY)
	sim.start_daily(DAY, lv)
	_layout(app)
	UiDriver.place(sim, Rules.solve(lv, 1)["example"])
	sim.resolve()
	sim.run_all()
	var amount := int(sim.daily_attempt.get("coins", 0))
	ok(amount > 0, "tentativa vencida paga moedas")
	ok(sim.overlay_text.text.contains("+%d moedas" % amount), "texto de hoje")
	ok(sim.get("result_anim_running"), "anima")
	eq(sim.get("result_coins_shown"), app.profile.coins - amount, "contador começa em coins − amount")
	sim.skip_result_anim()
	eq(sim.get("result_coins_shown"), app.profile.coins, "termina em app.profile.coins")
	sim.show_daily_saved(DAY, lv)
	ok(sim.overlay.visible, "painel de já jogado")
	ok(not sim.get("result_anim_running"), "já jogado: sem animação")
	_close(app)


func test_derrota_no_infinito_e_no_desafio_nao_anima() -> void:  # P53-13
	var app := _app(true)
	var sim := _sim(app)
	if not _need(sim, RESULT_API):
		_close(app)
		return
	var c := _derrota()
	sim.start_infinite(c["lv"])
	UiDriver.place(sim, c["pl"])
	sim.resolve()
	sim.run_all()
	eq(sim.overlay_title.text, "Invadiram a vila!", "Infinito: painel de derrota de hoje")
	ok(not sim.get("result_anim_running"), "Infinito: derrota não anima")
	var lv: Dictionary = Daily.level_for("2027-01-05")
	sim.start_daily("2027-01-05", lv)
	var wrong: Array = []
	for y in 6:
		for x in 6:
			var gid: String = lv["hand"][0]
			if wrong.is_empty() and Rules.placement_error(lv, [], gid, Vector2i(x, y)) == "" \
					and not Rules.resolve(lv, [g(gid, x, y)], 1)["win"]:
				wrong = [g(gid, x, y)]
	ok(not wrong.is_empty(), "Desafio: achou uma jogada perdedora")
	UiDriver.place(sim, wrong)
	sim.resolve()
	sim.run_all()
	eq(sim.overlay_title.text, "Invadiram a vila!", "Desafio: painel de derrota de hoje")
	ok(not sim.get("result_anim_running"), "Desafio: derrota não anima")
	_close(app)


# ================================================================ P53-14 derrota e sem arte

func test_derrota_da_campanha_nao_anima_e_o_painel_do_p36_fica() -> void:  # P53-14
	var app := _app(true)
	var sim := _sim(app)
	if not _need(sim, RESULT_API):
		_close(app)
		return
	var c := _derrota()
	_open(sim, c["lv"])
	UiDriver.place(sim, c["pl"])
	sim.resolve()
	sim.run_all()
	eq(sim.overlay_title.text, "Faltou derrubar: Grileiro (1 de vida)", "título do P36")
	eq(sim.overlay_text.text, "\n".join(["Faltou 1 de vida no total.", "Grileiro: levou 1 de 2.", "",
		"Mude onde os guardiões ficam."]), "texto do P36")
	var textos: Array = _visible_buttons(sim.overlay).map(func(b): return b.text)
	textos.sort()
	eq(textos, ["Lista de fases", "Tentar de novo", "Ver passo a passo"], "botões do P36")
	ok(not sim.get("result_anim_running"), "derrota não anima")
	ok(not _shown(sim.get("reward_minis")), "sem miniaturas")
	ok(not _shown(sim.get("result_coins_label")), "sem chip de moedas")
	eq(_fx_filter(sim), Control.MOUSE_FILTER_IGNORE, "nada engole o toque na derrota")
	_close(app)


func test_sem_arte_o_painel_e_o_de_hoje() -> void:  # P53-14
	var app := _app(false)
	app.profile.stars["c1-05"] = 2
	app.profile.liberadas.append("c1-05")
	var i := _index_of(app, "c1-05")
	var sim := _sim(app)
	if not _need(sim, RESULT_API + GOAL_API):
		_close(app)
		return
	sim.start_level(i)
	ok(_label_texts(sim.band).has("★★☆"), "sem arte: recorde em texto na faixa")
	UiDriver.place(sim, HintExamples.load_all()["c1-05"])
	sim.resolve()
	sim.run_all()
	ok(sim.overlay_title.visible, "título em texto")
	eq(sim.overlay_title.text, "★★★", "título ★★★")
	ok(not sim.overlay_stars.visible, "sem estrelas do kit")
	ok(not sim.get("result_anim_running"), "sem arte: sem animação")
	ok(not _shown(sim.get("reward_minis")), "sem miniaturas")
	ok(not _shown(sim.get("result_coins_label")), "sem chip extra")
	_close(app)


# ================================================================ P53-15 nada muda fora da interface

func test_perfil_igual_com_e_sem_pular_o_resultado() -> void:  # P53-15
	var dicts: Array = []
	for skip in [false, true]:
		var app := _app(true)
		var sim := _win_c105(app)
		if not _need(sim, RESULT_API):
			_close(app)
			return
		if skip:
			sim.skip_result_anim()
		else:
			for k in 30:
				sim.advance_result(0.1)
		ok(not sim.get("result_anim_running"), "acabou (skip=%s)" % skip)
		app.save()
		var d: Dictionary = app.profile.to_dict()
		d.erase("energy_anchor")  # relógio de parede da energia, fora do P53
		dicts.append(d)
		_close(app)
	eq(dicts[0], dicts[1], "perfil igual com e sem pular a animação")


func test_resolve_das_70_fases_e_golden_iguais() -> void:  # P53-15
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
	var sha := hasher.finish().hex_encode()
	eq(sha, RESOLVE_SHA, "Rules.resolve do exemplo de cada fase igual ao de antes do P53")
	var txt := FileAccess.get_file_as_string(GOLDEN).replace("\r", "")
	eq(txt.sha256_text(), GOLDEN_SHA, "golden do protótipo igual")


func test_textos_cabem_nos_baloes() -> void:  # P53-15 (5.7 de novo, dentro dos balões)
	var app := _app(true)
	var game: Control = app.game
	if not _need(game, GOAL_API + CARD_API):
		_close(app)
		return
	app.profile.liberadas.append("c1-05")
	app.play_level(_index_of(app, "c1-05"))
	for gid in Guardians.GUARDIANS:
		game.open_card(gid)
		_layout(app)
		var l: Label = game.card_label
		eq(l.text, Cards.text_of(gid), "%s: cartão" % gid)
		ok(l.get_line_count() <= 2, "%s: cartão em ≤ 2 linhas (veio %d)" % [gid, l.get_line_count()])
		eq(l.get_visible_line_count(), l.get_line_count(), "%s: cartão todo visível" % gid)
		ok(not l.clip_text and l.text_overrun_behavior == TextServer.OVERRUN_NO_TRIMMING, "%s: sem corte" % gid)
	game.close_card()
	# maior faixa: Desafio de Noite com 4 guardiões
	game.open_goal()
	game.band_label.text = "Noite · Poder 1 para todos · uma tentativa · Para 3★: vença com 4 guardiões"
	_layout(app)
	ok(game.band_label.get_line_count() <= 2, "band_label em ≤ 2 linhas (veio %d)" % game.band_label.get_line_count())
	eq(game.band_label.get_visible_line_count(), game.band_label.get_line_count(), "band_label todo visível")
	var r := (game.get("goal_popup") as Control).get_global_rect()
	ok(r.end.x <= 720.5 and r.position.x >= -0.5, "balão dentro dos 720")
	# estilos (7.2/7.3)
	eq(str(game.band_label.theme_type_variation), "CardText", "band_label CardText")
	eq(game.band_label.get_theme_font_size("font_size"), 20, "band_label 20")
	eq(str(game.hint_label.theme_type_variation), "CardText", "hint_label CardText")
	eq(game.hint_label.get_theme_font_size("font_size"), 22, "hint_label 22")
	eq(str(game.card_label.theme_type_variation), "CardText", "card_label CardText")
	eq(game.card_label.get_theme_font_size("font_size"), 22, "card_label 22")
	eq(str(game.preview_label.theme_type_variation), "CardNote", "preview_label CardNote")
	eq(game.preview_label.get_theme_font_size("font_size"), 18, "preview_label 18")
	for l in [game.band_label, game.hint_label, game.card_label]:
		ok((l as Label).autowrap_mode != TextServer.AUTOWRAP_OFF, "%s quebra linha" % (l as Label).name)
	_close(app)


# ================================================================ regressões da revisão do P53

## Com `emulate_mouse_from_touch` (padrão), cada toque chega também como clique: o
## ScreenTouch do mesmo toque não pode fechar o balão que o clique acabou de abrir.
## No código antigo, `_input` chamava `screen_pressed` também no ScreenTouch e o balão fechava.
func test_toque_duplo_screen_touch_nao_fecha_o_balao_aberto_pelo_clique() -> void:  # 7.3
	var app := _app(false, Econ.MODE_TEST)
	var game: Control = app.game
	if not _need(game, CARD_API):
		_close(app)
		return
	ok(bool(ProjectSettings.get_setting("input_devices/pointing/emulate_mouse_from_touch", true)), "emulação de mouse ligada (padrão)")
	app.play_level(_index_of(app, "c1-05"))
	_layout(app)
	var sel: String = game.selected
	var c := _free_cell(game, sel, 3, 5)
	var at := _cell_rect(game, c).get_center()
	_click(at)
	eq(game.placement_index(sel), 0, "o clique posicionou o %s" % sel)
	ok(_card_vis(game), "balão aberto pelo clique")
	var touch := InputEventScreenTouch.new()
	touch.index = 0
	touch.pressed = true
	touch.position = _tree().root.get_final_transform() * at
	_tree().root.push_input(touch, true)
	ok(_card_vis(game), "o ScreenTouch do mesmo toque não fecha o balão")
	eq(game.card_label.text, Cards.text_of(sel), "cartão continua o do posicionado")
	_close(app)


## Sair no meio do Resultado animado: nenhuma `estrela` toca depois (nem as que faltavam, nem
## num avanço de relógio que sobrou). No código antigo, `leave` pulava a animação pelo
## `skip_result_anim`, que toca as estrelas que faltavam.
func test_sair_no_meio_do_resultado_nao_toca_estrela() -> void:  # 7.5 Sair
	var app := _app(true)
	var s := _spy()
	var sim := _win_c105(app)
	if s == null or not _need(sim, RESULT_API):
		ok(s != null, "Sfx existe")
		_close(app)
		return
	sim.advance_result(0.5)
	eq(sim.get("result_stars_landed"), 1, "no meio: 1 estrela pousou")
	ok(sim.get("result_anim_running"), "no meio da linha do tempo")
	s.set("spy_log", [])
	sim.leave()
	ok(not sim.get("result_anim_running"), "Sair encerra a animação")
	eq(_estrelas(), 0, "Sair não toca as estrelas que faltavam")
	sim.advance_result(2.0)
	ok(not sim.get("result_anim_running"), "continua parada")
	eq(_estrelas(), 0, "nenhuma estrela depois de sair")
	_close(app)
