extends "res://tests/base_test.gd"
## P23 Ritmo casual: arrastar para posicionar, prévia do primeiro golpe e tremor por acerto.
## Interface esperada (o dev-gdscript segue estes nomes):
##   Settings (scripts/ui/settings.gd)
##     var arrastar: bool = true    chave "arrastar" em [ajustes]; padrão ligado (lançamento)
##     var tremor: bool = true      chave "tremor"   em [ajustes]; padrão ligado
##   GameScreen (scripts/ui/game_screen.gd)
##     drag_from_hand(gtype: String, to: Vector2i)  pressionar o guardião da mão e soltar em `to`
##         (fora do tabuleiro = qualquer Vector2i fora de 0..5). Sem efeito se settings.arrastar
##         for falso. Mesmo caminho do toque-toque (mesmo placement_error, mesma msg_label).
##     drag_placed(from: Vector2i, to: Vector2i)    arrastar guardião já posicionado; casa nova
##         inválida (ou fora do grid) = ele continua na casa antiga, msg de erro igual à do toque.
##     shake_for(kind: String) -> float             intensidade de tremor do kind agora:
##         EventFx.SHAKE_BY_KIND[kind], ou 0.0 com tremor desligado, "Pular animação"
##         (skipping/instant) ou kind fora da tabela.
##   Board (scripts/board.gd)
##     var preview: Dictionary          {} sem prévia; senão {key, events, cells} da prévia atual
##     var preview_computes: int        quantas vezes a prévia foi realmente calculada (cache)
##     preview_alone(p: Dictionary, power: int) -> Dictionary
##         Rules.resolve(level, [p], power) numa cópia; devolve {key: Array(tipo, casa, dir, alvo),
##         events: Array (os mesmos de Rules.resolve), cells: Array}. Cache por key: mesma key =
##         não recalcula (preview_computes não sobe). Não mexe em placements.
##     game.select + tap_cell/drag numa casa válida preenche board.preview; show_reach=false = {}.
##   EventFx (scripts/ui/event_fx.gd)
##     const SHAKE_BY_KIND := {hit 0.4, tonto 0.5, burn 0.5, defeat 0.6, drown 0.7, bump 1.0}

const EventFx = preload("res://scripts/ui/event_fx.gd")
const SettingsRes = preload("res://scripts/ui/settings.gd")
const PROFILE := "user://teste_ritmo_perfil.cfg"
const SETTINGS := "user://teste_ritmo_ajustes.cfg"
const LEGACY := "user://teste_ritmo_sem_legado.cfg"
const TMP_CFG := "user://teste_ritmo_cfg.cfg"
const ET := "et_varginha"
const FORA := Vector2i(9, 9)

const MAPA := [
	"...L..",
	".#....",
	"......",
	"..~...",
	"......",
	"......",
]


func _clean() -> void:
	for f in [PROFILE, SETTINGS, TMP_CFG]:
		if FileAccess.file_exists(f):
			DirAccess.remove_absolute(f)


func _app() -> Control:
	_clean()
	var app: Control = load("res://scenes/main.tscn").instantiate()
	app.profile_path = PROFILE
	app.legacy_path = LEGACY
	app.settings_path = SETTINGS
	var tree: SceneTree = Engine.get_main_loop()
	tree.root.add_child(app)
	app.game.instant = true
	return app


func _close(app: Control) -> void:
	app.get_parent().remove_child(app)
	app.free()
	Engine.time_scale = 1.0
	_clean()


func _open(app: Control, linhas: Array = MAPA) -> Control:
	var lv := fase(linhas, ["caramelo", ET])
	lv["id"] = "t-ritmo"
	lv["hint"] = "teste"
	lv["book"] = 0
	lv["number"] = 1
	var game: Control = app.game
	game.level_index = 0
	game._show_level(lv)
	app.current = "game"
	return game


func _snap(game: Control) -> String:
	return var_to_str(game.board.placements)


# ------------------------------------------------------------------ arrastar

func test_arrastar_desligado_nao_posiciona() -> void:
	var app := _app()
	var game := _open(app)
	eq(app.settings.arrastar, true, "padrão ligado")
	app.settings.arrastar = false
	game.drag_from_hand("caramelo", Vector2i(1, 2))
	eq(game.board.placements.size(), 0, "arrastar desligado não posiciona")
	_close(app)


func test_arrastar_ligado_posiciona_igual_ao_toque_toque() -> void:
	var app := _app()
	var game := _open(app)
	game.select("caramelo")
	game.tap_cell(Vector2i(1, 2))
	var por_toque := _snap(game)
	var msg_toque: String = game.msg_label.text
	game._show_level(game.level)
	app.settings.arrastar = true
	game.drag_from_hand("caramelo", Vector2i(1, 2))
	eq(_snap(game), por_toque, "mesmo board.placements do toque-toque")
	eq(game.msg_label.text, msg_toque, "mesma mensagem")
	_close(app)


func test_soltar_em_casa_invalida_da_a_mesma_mensagem_do_toque_e_nada_muda() -> void:
	var app := _app()
	var game := _open(app)
	app.settings.arrastar = true
	# Pedra (1,1), Rio (2,3) para guardião terrestre.
	for c in [Vector2i(1, 1), Vector2i(2, 3)]:
		game._show_level(game.level)
		game.select("caramelo")
		game.tap_cell(c)
		var msg_toque: String = game.msg_label.text
		eq(game.board.placements.size(), 0, "toque inválido não posiciona %s" % str(c))
		ok(msg_toque != "", "toque dá mensagem %s" % str(c))
		game._show_level(game.level)
		game.drag_from_hand("caramelo", c)
		eq(game.board.placements.size(), 0, "soltar inválido não posiciona %s" % str(c))
		eq(game.msg_label.text, msg_toque, "mesma mensagem do toque em %s" % str(c))
	# Casa ocupada por outro guardião.
	game._show_level(game.level)
	game.drag_from_hand("caramelo", Vector2i(2, 2))
	var antes := _snap(game)
	var msg_esperada := Rules.placement_error(game.level, game.board.placements, ET, Vector2i(2, 2))
	ok(msg_esperada != "", "casa ocupada tem erro de placement_error")
	game.drag_from_hand(ET, Vector2i(2, 2))
	eq(_snap(game), antes, "casa ocupada: nada muda")
	eq(game.msg_label.text, msg_esperada, "casa ocupada: mensagem de placement_error")
	_close(app)


func test_soltar_fora_do_tabuleiro_nao_muda_nada() -> void:
	var app := _app()
	var game := _open(app)
	app.settings.arrastar = true
	game.drag_from_hand("caramelo", FORA)
	eq(game.board.placements.size(), 0, "fora do tabuleiro cancela")
	game.drag_from_hand("caramelo", Vector2i(1, 2))
	var antes := _snap(game)
	game.drag_placed(Vector2i(1, 2), FORA)
	eq(_snap(game), antes, "arrastar posicionado para fora não muda nada")
	_close(app)


func test_arrastar_posicionado_move_e_casa_invalida_volta_para_a_antiga() -> void:
	var app := _app()
	var game := _open(app)
	app.settings.arrastar = true
	game.drag_from_hand("caramelo", Vector2i(1, 2))
	game.drag_placed(Vector2i(1, 2), Vector2i(4, 4))
	eq(game.board.placements.size(), 1, "continua um só")
	eq(game.board.placements[0]["cell"], Vector2i(4, 4), "arrastar move o guardião")
	game.drag_placed(Vector2i(4, 4), Vector2i(1, 1))  # Pedra
	eq(game.board.placements[0]["cell"], Vector2i(4, 4), "pedra: volta para a casa antiga")
	game.drag_placed(Vector2i(4, 4), Vector2i(2, 3))  # Rio
	eq(game.board.placements[0]["cell"], Vector2i(4, 4), "rio: volta para a casa antiga")
	_close(app)


func test_arrastar_o_et_so_libera_resolver_depois_do_alvo_valido() -> void:
	var app := _app()
	var game := _open(app)
	app.settings.arrastar = true
	game.drag_from_hand(ET, Vector2i(1, 2))
	eq(game.board.placements.size(), 1, "ET solto")
	eq(game.aiming, ET, "ET pede o alvo")
	ok(game.resolve_btn.disabled, "RESOLVER bloqueado sem alvo")
	game.tap_cell(FORA)
	ok(game.resolve_btn.disabled, "alvo fora do mapa não libera")
	game.tap_cell(Vector2i(2, 2))
	eq(game.board.placements[0]["target"], Vector2i(2, 2), "alvo definido")
	ok(not game.resolve_btn.disabled, "RESOLVER liberado após o alvo válido")
	_close(app)


func test_toque_toque_continua_funcionando_com_arrastar_ligado() -> void:
	var app := _app()
	var game := _open(app)
	app.settings.arrastar = true
	game.select("caramelo")
	game.tap_cell(Vector2i(1, 2))
	eq(game.board.placements.size(), 1, "toque-toque posiciona")
	var dir0: int = game.board.placements[0]["dir"]
	game.select("caramelo")
	game.tap_cell(Vector2i(1, 2))
	eq(game.board.placements[0]["dir"], (dir0 + 1) % 4, "toque no direcional solto gira a seta")
	_close(app)


# ------------------------------------------------------------------ prévia

## Acha, por busca, um posicionamento do Caramelo que sozinho derruba o turista no rio.
func _fase_turista() -> Array:
	var linhas := [
		"......",
		"......",
		"..T...",
		"..~...",
		"......",
		"......",
	]
	return linhas


func _caramelo_que_afoga(lv: Dictionary) -> Dictionary:
	for y in 6:
		for x in 6:
			for d in 4:
				if Rules.placement_error(lv, [], "caramelo", Vector2i(x, y)) != "":
					continue
				var p := g("caramelo", x, y, d)
				var r := Rules.resolve(lv, [p], 1)
				if kinds(r).has("splash"):
					return p
	return {}


func test_previa_do_caramelo_empurrando_turista_no_rio_bate_com_o_resolve() -> void:
	var app := _app()
	var game := _open(app, _fase_turista())
	var alvo := _caramelo_que_afoga(game.level)
	ok(not alvo.is_empty(), "pré-condição: existe Caramelo que afoga o turista sozinho")
	if alvo.is_empty():
		_close(app)
		return
	game.select("caramelo")
	game.tap_cell(alvo["cell"])
	var p: Dictionary = game.board.placements[0].duplicate(true)
	var r := Rules.resolve(game.level, [p], game._resolve_power())
	var esperado: Array = r["events"]
	var prev: Dictionary = game.board.get("preview") if game.board.get("preview") is Dictionary else {}
	ok(not prev.is_empty(), "a prévia aparece com guardião selecionado em casa válida")
	var evs: Array = prev.get("events", [])
	eq(evs.map(func(e): return e["kind"]), esperado.map(func(e): return e["kind"]), "mesmos kinds do Rules.resolve")
	var moves_prev := evs.filter(func(e): return e["kind"] == "move")
	var moves_regra := esperado.filter(func(e): return e["kind"] == "move")
	ok(moves_prev.size() >= 1, "tem seta de move na prévia")
	eq(var_to_str(moves_prev), var_to_str(moves_regra), "setas de move iguais às do resolve")
	ok(evs.any(func(e): return e["kind"] == "splash"), "splash na prévia")
	_close(app)


func test_previa_nao_muda_placements_estrelas_nem_resultado() -> void:
	var app := _app()
	var game := _open(app, _fase_turista())
	var alvo := _caramelo_que_afoga(game.level)
	var estrelas := var_to_str(app.profile.stars)
	game.select("caramelo")
	game.tap_cell(alvo.get("cell", Vector2i(1, 1)))
	var antes := _snap(game)
	var copia: Dictionary = game.board.placements[0].duplicate(true)
	var r1 := Rules.resolve(game.level, game.board.placements, 1)
	game.board.preview_alone(copia, 1)
	game.board.preview_alone(copia, 2)
	var r2 := Rules.resolve(game.level, game.board.placements, 1)
	eq(_snap(game), antes, "placements intactos")
	eq(var_to_str(app.profile.stars), estrelas, "estrelas intactas")
	ok(not game.overlay.visible, "nenhum resultado aberto pela prévia")
	ok(not game.board.resolved, "fase não resolvida pela prévia")
	eq(var_to_str(r1["events"]), var_to_str(r2["events"]), "resultado da fase igual")
	_close(app)


func test_previa_e_deterministica_e_usa_cache_pela_chave() -> void:
	var app := _app()
	var game := _open(app, _fase_turista())
	var p := g("caramelo", 2, 4, CIMA)
	var a: Dictionary = game.board.preview_alone(p, 1)
	var n: int = game.board.preview_computes
	var b: Dictionary = game.board.preview_alone(p, 1)
	eq(var_to_str(a), var_to_str(b), "mesma casa duas vezes: mesmos dados")
	eq(game.board.preview_computes, n, "mesma chave não recalcula")
	game.board.preview_alone(g("caramelo", 2, 4, DIREITA), 1)
	eq(game.board.preview_computes, n + 1, "direção nova recalcula")
	game.board.preview_alone(p, 2)
	eq(game.board.preview_computes, n + 2, "outro Poder recalcula")
	game.board.preview_alone(g("caramelo", 3, 4, CIMA), 1)
	eq(game.board.preview_computes, n + 3, "outra casa recalcula")
	var et1 := {"type": ET, "cell": Vector2i(1, 2), "dir": 0, "target": Vector2i(2, 2)}
	var et2 := {"type": ET, "cell": Vector2i(1, 2), "dir": 0, "target": Vector2i(3, 2)}
	game.board.preview_alone(et1, 1)
	game.board.preview_alone(et2, 1)
	eq(game.board.preview_computes, n + 5, "outro alvo do ET recalcula")
	_close(app)


func test_arrastar_et_posicionado_com_alvo_longe_apaga_o_alvo() -> void:
	var app := _app()
	var game := _open(app)
	app.settings.arrastar = true
	game.drag_from_hand(ET, Vector2i(1, 2))
	game.tap_cell(Vector2i(2, 2))
	ok(game.board.placements[0].has("target"), "pré-condição: ET com alvo")
	game.drag_placed(Vector2i(1, 2), Vector2i(5, 5))
	eq(game.board.placements[0]["cell"], Vector2i(5, 5), "ET mudou de casa")
	ok(not game.board.placements[0].has("target"), "alvo apagado")
	eq(game.aiming, ET, "ET volta a pedir o alvo")
	ok(game.resolve_btn.disabled, "RESOLVER bloqueado")
	_close(app)


func test_arrastar_posicionado_para_casa_ocupada_continua_na_antiga() -> void:
	var app := _app()
	var game := _open(app)
	app.settings.arrastar = true
	game.drag_from_hand("caramelo", Vector2i(1, 2))
	game.drag_from_hand(ET, Vector2i(4, 4))
	var antes := _snap(game)
	game.drag_placed(Vector2i(1, 2), Vector2i(4, 4))
	eq(_snap(game), antes, "casa ocupada: nada muda")
	eq(game.board.placements[0]["cell"], Vector2i(1, 2), "continua na casa antiga")
	_close(app)


func test_arrastar_da_mao_desligado_nao_muda_selected() -> void:
	var app := _app()
	var game := _open(app)
	game.select("caramelo")
	game.drag_from_hand(ET, Vector2i(1, 2))
	eq(game.selected, "caramelo", "selected intacto com ajuste desligado")
	_close(app)


func test_mostrar_alcance_desligado_desliga_a_previa() -> void:
	var app := _app()
	app.settings.show_reach = false
	var game := _open(app, _fase_turista())
	game.select("caramelo")
	game.tap_cell(Vector2i(2, 4))
	eq(game.board.placements.size(), 1, "posicionou")
	var prev: Variant = game.board.get("preview")
	ok(prev is Dictionary and prev.is_empty(), "sem prévia com Mostrar alcance desligado")
	game.board.placements.clear()
	app.settings.show_reach = true
	game._show_level(game.level)
	game.select("caramelo")
	game.tap_cell(Vector2i(2, 4))
	var prev2: Variant = game.board.get("preview")
	ok(prev2 is Dictionary and not prev2.is_empty(), "com Mostrar alcance ligado a prévia aparece")
	_close(app)


# ------------------------------------------------------------------ tremor

func test_tabela_de_tremor_tem_entrada_para_cada_kind_que_treme() -> void:
	var scr: Script = EventFx
	var tabela: Dictionary = scr.get_script_constant_map().get("SHAKE_BY_KIND", {})
	ok(not tabela.is_empty(), "EventFx.SHAKE_BY_KIND existe")
	var esperado := {"hit": 0.4, "tonto": 0.5, "burn": 0.5, "defeat": 0.6, "drown": 0.7, "bump": 1.0}
	for k in esperado:
		ok(tabela.has(k), "tabela tem '%s'" % k)
		if tabela.has(k):
			ok(absf(float(tabela[k]) - float(esperado[k])) < 0.001, "intensidade de '%s'" % k)


func test_pular_animacao_nao_treme_e_tremor_desligado_zera() -> void:
	var app := _app()
	var game := _open(app)
	game.instant = false
	game.skipping = false
	app.settings.tremor = true
	ok(game.shake_for("bump") > 0.0, "bump treme com tremor ligado")
	game.skipping = true
	eq(game.shake_for("bump"), 0.0, "Pular animação: não treme")
	game.skipping = false
	app.settings.tremor = false
	eq(game.shake_for("drown"), 0.0, "tremor desligado: não treme")
	game.instant = true
	app.settings.tremor = true
	game.select("caramelo")
	game.tap_cell(Vector2i(3, 1))
	game.resolve()
	eq(game.board.shake, 0.0, "resolver pulando a animação: board.shake fica 0")
	_close(app)


# ------------------------------------------------------------------ ajustes

func test_arrastar_e_tremor_salvam_e_carregam() -> void:
	_clean()
	var s: RefCounted = SettingsRes.load_from(TMP_CFG)
	s.set("arrastar", true)
	s.set("tremor", false)
	s.save_to(TMP_CFG)
	var t: RefCounted = SettingsRes.load_from(TMP_CFG)
	eq(t.get("arrastar"), true, "arrastar carregado")
	eq(t.get("tremor"), false, "tremor carregado")
	_clean()


func test_arquivo_antigo_sem_as_chaves_usa_os_padroes() -> void:
	_clean()
	var cf := ConfigFile.new()
	cf.set_value("ajustes", "velocidade", 2)
	cf.set_value("ajustes", "alcance", false)
	cf.save(TMP_CFG)
	var t: RefCounted = SettingsRes.load_from(TMP_CFG)
	eq(t.speed, 2, "chave antiga lida")
	eq(t.get("arrastar"), true, "arrastar padrão ligado")
	eq(t.get("tremor"), true, "tremor padrão ligado")
	_clean()
