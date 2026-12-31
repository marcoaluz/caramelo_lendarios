extends "res://tests/base_test.gd"
## Galeria de Guardiões (P48): docs/CARTOES.md §8, casos P48-01..P48-16.
## Escrito antes do código (TDD): a API nova (grid, tiles, card_view, open_card, cerimônia...)
## é verificada por `_api` e a cerimônia por `load()` do script, para o arquivo carregar e cada
## caso falhar com mensagem clara enquanto a implementação não existe.
##
## Não cobertos aqui (são verificações de processo, não de código): "profile.gd, economy.gd,
## scripts/rules*.gd e guardian_card*.gd sem diferença no diff" e "goldens e hash de determinism
## iguais" (P48-16); quem confere é o revisor, com `git diff` e `bash tools/godot.sh determinism`.

const Econ = preload("res://scripts/progress/economy.gd")
const Guardians = preload("res://scripts/data/guardians.gd")
const Cards = preload("res://scripts/ui/cards.gd")
const Kit = preload("res://scripts/ui/ui_kit.gd")
const SettingsScript = preload("res://scripts/ui/settings.gd")

const CEREMONY_PATH := "res://scripts/ui/card_ceremony.gd"
const BASE_PATH := "res://scripts/purchases/purchase_provider.gd"

const PROFILE := "user://teste_galeria_perfil.cfg"
const SETTINGS := "user://teste_galeria_ajustes.cfg"
const LEGACY := "user://teste_galeria_sem_legado.cfg"
const DAY := "2027-01-04"
const UNFINISHED := "o teste não chegou ao fim (erro de execução)"

const SCREEN := Vector2i(720, 1280)
const TALL := Vector2i(720, 1600)
const SIL := Color(0.07, 0.05, 0.04)  # SILHOUETTE da tela Guardiões
const GREY := Color(0.45, 0.45, 0.45)

const ORDER12 := ["caramelo", "saci", "iara", "curupira", "batatao", "boitata", "cobra", "boto",
	"galafuz", "mula", "lobisomem", "mae_de_ouro"]
const ORDER16 := ORDER12 + ["cuca", "et_varginha", "caipora", "boi_bumba"]
const HIDDEN := ["mula", "lobisomem", "mae_de_ouro"]
const NINE := ["caramelo", "saci", "iara", "curupira", "batatao", "boitata", "cobra", "boto", "galafuz"]

const API_PROPS := ["grid", "tiles", "card_view", "card_gid", "big_card", "card_title",
	"card_coins_label", "card_text", "card_info", "card_actions", "card_status", "card_msg",
	"ceremony_fx", "ceremony_running", "ceremony_t", "ceremony_from", "ceremony_to"]
const API_METHODS := ["grid_ids", "tile_state", "open_card", "close_card", "handle_back",
	"advance_ceremony", "skip_ceremony"]

const MSG_BOUGHT := "O Curupira agora é seu! Já pode evoluir."
const TXT_OFFER := "Emprestado nas fases · R$ 4,90 (compra de teste)"
const MSG_LENT_STAR := "O Curupira está emprestado: só sobe de estrela quando for seu."

var _old_size := Vector2i.ZERO


# ---------------------------------------------------------------- apoio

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
	for f in [PROFILE, SETTINGS]:
		_erase(f)


func _sfx() -> Node:
	return _tree().root.get_node_or_null("Sfx")


func _spy_on() -> void:
	var s := _sfx()
	if s != null:
		s.set("spy", true)
		s.set("spy_log", [])


func _estrelas() -> int:
	var s := _sfx()
	if s == null:
		return -1
	return (s.get("spy_log") as Array).count("estrela")


func _app(art := true, size := SCREEN, debug := false) -> Control:
	_clean()
	_old_size = _tree().root.size
	_tree().root.size = size
	var s: RefCounted = SettingsScript.new()
	s.set("arte", art)
	s.set("debug", debug)
	s.call("save_to", SETTINGS)
	var app: Control = load("res://scenes/main.tscn").instantiate()
	app.profile_path = PROFILE
	app.legacy_path = LEGACY
	app.settings_path = SETTINGS
	app.today_override = DAY
	_tree().root.add_child(app)
	app.game.instant = true
	app.settings.arte = art
	app.settings.debug = debug
	app.apply_art()
	app.set_mode("progressao")
	_spy_on()
	return app


func _close(app: Control) -> void:
	app.get_parent().remove_child(app)
	app.free()
	Engine.time_scale = 1.0
	Kit.set_art(false)
	LevelLoader.launch_override = -1
	var s := _sfx()
	if s != null:
		s.set("spy", false)
		s.set("spy_log", [])
	if _old_size != Vector2i.ZERO:
		_tree().root.size = _old_size
	_clean()


## Roda `body` com o lançamento forçado (0 = fora, 1 = lançamento).
## Responde à porta dos responsáveis (MONETIZACAO §5) e confirma.
func _pass_gate(app: Control) -> void:
	var gate: Control = app.purchase_gate
	ok(gate.visible, "a porta dos responsáveis abriu")
	for digit in str(gate.a * gate.b):
		gate.press(digit)
	gate.confirm()


func _launch(value: int) -> void:
	LevelLoader.launch_override = value


## Verifica que a API nova da tela existe; registra UMA falha clara se faltar algo.
func _api(app: Control) -> bool:
	var s: Control = app.guardians_screen
	var missing: Array = []
	for p in API_PROPS:
		if not (p in s):
			missing.append(p)
	for m in API_METHODS:
		if not s.has_method(m):
			missing.append(m + "()")
	if not missing.is_empty():
		ok(false, "tela Guardiões sem a API do P48: %s" % ", ".join(missing))
		return false
	ok(true, "API do P48 presente")
	return true


func _cer() -> GDScript:
	if not ResourceLoader.exists(CEREMONY_PATH):
		ok(false, "falta %s" % CEREMONY_PATH)
		return null
	return load(CEREMONY_PATH)


func _perfil(app: Control, gid: String, dono: bool, estrelas: int, frags: int, nivel := 1) -> void:
	app.profile.guardians[gid] = {"unlocked": dono, "level": nivel, "fragments": frags, "stars": estrelas}


func _g(app: Control, gid: String) -> Array:
	var gd: Dictionary = app.profile.guardians[gid]
	return [gd["unlocked"], gd["stars"], gd["fragments"], gd["level"]]


func _nodes(root: Node, out: Array = []) -> Array:
	if root == null or root.is_queued_for_deletion():
		return out
	out.append(root)
	for c in root.get_children():
		_nodes(c, out)
	return out


## Só a parte visível da subárvore (um nó invisível esconde os filhos).
func _shown(root: Node, out: Array = []) -> Array:
	if root == null or root.is_queued_for_deletion():
		return out
	if root is CanvasItem and not (root as CanvasItem).visible:
		return out
	out.append(root)
	for c in root.get_children():
		_shown(c, out)
	return out


func _labels(root: Node) -> Array:
	var out: Array = []
	for n in _shown(root):
		if n is Label:
			out.append((n as Label).text)
	return out


func _all_labels(root: Node) -> Array:
	var out: Array = []
	for n in _nodes(root):
		if n is Label:
			out.append((n as Label).text)
	return out


func _buttons(root: Node) -> Array:
	return _shown(root).filter(func(n): return n is Button)


func _btn_texts(root: Node) -> Array:
	return _buttons(root).map(func(b): return (b as Button).text)


func _btn(root: Node, text: String) -> Button:
	for b in _buttons(root):
		if (b as Button).text == text:
			return b
	ok(false, "sem o botão '%s' (há %s)" % [text, str(_btn_texts(root))])
	return null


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


func _near(a: float, b: float, msg: String, tol := 0.001) -> void:
	checks += 1
	if absf(a - b) > tol:
		erros.append("%s (esperado %s, veio %s)" % [msg, str(b), str(a)])


func _file(path: String) -> String:
	return FileAccess.get_file_as_string(path)


func _saved(gid: String) -> Dictionary:
	var cf := ConfigFile.new()
	if cf.load(PROFILE) != OK:
		ok(false, "perfil não salvo")
		return {}
	return cf.get_value("guardioes", gid, {})


## Provedor espião: disponível, conta as chamadas e responde `answer`.
func _spy(answer: bool):
	if not ResourceLoader.exists(BASE_PATH):
		ok(false, "script %s não existe" % BASE_PATH)
		return null
	var s := GDScript.new()
	s.source_code = "\n".join([
		"extends \"%s\"" % BASE_PATH,
		"var calls: Array = []",
		"var answer := false",
		"func is_available() -> bool:",
		"\treturn true",
		"func purchase(gid: String, on_done: Callable) -> void:",
		"\tcalls.append(gid)",
		"\ton_done.call(answer)",
		"",
	])
	s.reload()
	var p = s.new()
	p.set("answer", answer)
	return p


func _tile_part(tile: Node, part: String) -> Node:
	return tile.get_node_or_null(part)


func _visible_part(tile: Node, part: String) -> bool:
	var n := _tile_part(tile, part)
	return n != null and (n as CanvasItem).visible


## Clique (botão esquerdo) entregue ao `ceremony_fx` pelos dois caminhos possíveis.
func _click_fx(fx: Control) -> void:
	var ev := InputEventMouseButton.new()
	ev.button_index = MOUSE_BUTTON_LEFT
	ev.pressed = true
	ev.position = Vector2(10, 10)
	fx.gui_input.emit(ev)
	if fx.has_method("_gui_input"):
		fx.call("_gui_input", ev)


## Perfil novo + Caramelo dono; abre Guardiões. Devolve a tela ou null (falha registrada).
func _open(app: Control) -> Control:
	app.open_guardians()
	if not _api(app):
		return null
	return app.guardians_screen


# ---------------------------------------------------------------- P48-01

func test_p48_01_grade_na_ordem_fixa() -> void:
	_begin()
	for size in [SCREEN, TALL]:
		_launch(0)
		var app := _app(true, size)
		var s := _open(app)
		if s == null:
			_close(app)
			_end()
			return
		var tag := "%dx%d" % [size.x, size.y]
		eq(s.grid_ids(), ORDER16, tag + ": grid_ids na ordem fixa")
		var children: Array = s.grid.get_children().filter(func(c): return not c.is_queued_for_deletion())
		eq(children.size(), 16, tag + ": 16 filhos na grade")
		for i in mini(children.size(), 16):
			eq(children[i], s.tiles.get(ORDER16[i]), "%s: filho %d é a miniatura de %s" % [tag, i, ORDER16[i]])
		eq(s.grid.columns, 3, tag + ": 3 colunas")
		eq(s.tiles.keys().size(), 16, tag + ": tiles só dos 16")
		for gid in ORDER16:
			var t: Control = s.tiles.get(gid)
			if t == null:
				ok(false, "%s: sem miniatura de %s" % [tag, gid])
				continue
			var m := t.get_combined_minimum_size()
			ok(m.x >= 220 and m.y >= 318, "%s: %s com alvo %s (>= 220x318)" % [tag, gid, str(m)])
			var nome := _tile_part(t, "Nome")
			ok(nome is Label, "%s: %s com filho Nome" % [tag, gid])
			if nome is Label:
				eq((nome as Label).text, Guardians.GUARDIANS[gid]["name"], "%s: nome de %s" % [tag, gid])
		_close(app)
	_end()


# ---------------------------------------------------------------- P48-02

func test_p48_02_lancamento_esconde_os_tres_do_interior() -> void:
	_begin()
	_launch(1)
	var app := _app()
	var s := _open(app)
	if s == null:
		_close(app)
		_end()
		return
	eq(s.grid_ids(), NINE, "9 na ordem fixa")
	for gid in HIDDEN:
		ok(not s.tiles.has(gid), "%s fora da grade" % gid)
		var todos := _all_labels(s)
		ok(not todos.has(Guardians.GUARDIANS[gid]["name"]), "nenhum Label com o nome de %s" % gid)
		ok(not todos.has(Cards.text_of(gid)), "nenhum Label com o cartão de %s" % gid)
	s.open_card("mula")
	eq(s.card_view.visible, false, "open_card('mula') não abre")
	eq(s.card_gid, "", "card_gid vazio")
	_close(app)
	_end()


# ---------------------------------------------------------------- P48-03

func test_p48_03_estados_das_miniaturas() -> void:
	_begin()
	_launch(0)
	var app := _app()
	var s := _open(app)
	if s == null:
		_close(app)
		_end()
		return
	eq(s.tile_state("caramelo"), "aberto", "caramelo aberto")
	eq(s.tile_state("saci"), "bloqueado", "saci bloqueado")
	eq(s.tile_state("curupira"), "pago", "curupira pago")
	eq(s.tile_state("x"), "", "fora da grade")
	var saci: Control = s.tiles["saci"]
	ok(_visible_part(saci, "Cadeado"), "saci com Cadeado visível")
	var mini: Node = _tile_part(saci, "Miniatura")
	ok(mini != null and mini.has_method("layer"), "saci com Miniatura (carta)")
	if mini != null and mini.has_method("layer"):
		var p: CanvasItem = mini.layer("Personagem")
		ok(p != null and p.modulate == SIL, "saci: Personagem em silhueta")
	ok(_tile_part(saci, "Etiqueta") == null, "saci sem Etiqueta")
	var cur: Control = s.tiles["curupira"]
	ok(not _visible_part(cur, "Cadeado"), "curupira sem Cadeado")
	var cm: Node = _tile_part(cur, "Miniatura")
	if cm != null and cm.has_method("layer"):
		var p2: CanvasItem = cm.layer("Personagem")
		ok(p2 != null and p2.modulate != SIL, "curupira: Personagem sem silhueta")
	else:
		ok(false, "curupira sem Miniatura (carta)")
	var et := _tile_part(cur, "Etiqueta")
	ok(et is Label, "curupira com Etiqueta")
	if et is Label:
		eq((et as Label).text, "Emprestado", "texto da Etiqueta")
	var car: Control = s.tiles["caramelo"]
	ok(not _visible_part(car, "Cadeado"), "caramelo sem Cadeado")
	ok(_tile_part(car, "Etiqueta") == null, "caramelo sem Etiqueta")
	var carm: Node = _tile_part(car, "Miniatura")
	ok(carm != null and carm.has_method("category"), "caramelo com Miniatura (carta)")
	if carm != null and carm.has_method("category"):
		eq(carm.category(), 0, "caramelo categoria 0")
	_perfil(app, "saci", true, 3, 0)
	s.refresh()
	eq(s.tile_state("saci"), "aberto", "saci aberto depois do refresh")
	var m2: Node = _tile_part(s.tiles["saci"], "Miniatura")
	if m2 != null and m2.has_method("category"):
		eq(m2.category(), 2, "saci 3 estrelas = categoria 2")
	else:
		ok(false, "saci sem Miniatura (carta) depois do refresh")
	_close(app)
	_end()


# ---------------------------------------------------------------- P48-04

func test_p48_04_bloqueado_sem_botoes_de_acao() -> void:
	_begin()
	var app := _app()
	_perfil(app, "iara", false, 1, 4)
	app.save()
	var antes: Dictionary = app.profile.to_dict()
	var arquivo := _file(PROFILE)
	var s := _open(app)
	if s == null:
		_close(app)
		_end()
		return
	s.open_card("iara")
	eq(s.card_view.visible, true, "página aberta")
	eq(s.card_title.text, "Iara", "título")
	eq(s.card_text.text, Cards.text_of("iara"), "habilidade")
	var info := _labels(s.card_info)
	ok(info.has("Nv 1 · Poder 1 · Fragmentos 4/10"), "dados: %s" % str(info))
	ok(info.has("1★ Bronze"), "categoria: %s" % str(info))
	eq(_buttons(s.card_actions).size(), 0, "nenhum botão (visível)")
	eq(_nodes(s.card_actions).filter(func(n): return n is Button).size(), 0, "nenhum Button na árvore")
	eq(s.card_status.visible, true, "status visível")
	eq(s.card_status.text, "Bloqueado", "status Bloqueado")
	ok(s.big_card != null, "tem carta grande")
	if s.big_card != null:
		var p: CanvasItem = s.big_card.layer("Personagem")
		ok(p != null and p.modulate == SIL, "Personagem em silhueta")
	eq(app.profile.to_dict(), antes, "perfil intacto")
	eq(_file(PROFILE), arquivo, "arquivo não regravado")
	_close(app)
	_end()


# ---------------------------------------------------------------- P48-05

func test_p48_05_pago_com_comprar() -> void:
	_begin()
	var app := _app(true, SCREEN, true)
	var spy = _spy(true)
	if spy == null:
		_close(app)
		_end()
		return
	app.set("purchase_provider", spy)
	app.profile.coins = 100
	_perfil(app, "curupira", false, 1, 4)
	app.save()
	var s := _open(app)
	if s == null:
		_close(app)
		_end()
		return
	s.open_card("curupira")
	var info := _labels(s.card_info)
	ok(info.has("Nv 1 · Poder 1 · Fragmentos 4"), "dados: %s" % str(info))
	ok(info.has(TXT_OFFER), "oferta: %s" % str(info))
	eq(_btn_texts(s.card_actions), ["Comprar"], "só Comprar")
	var b := _btn(s.card_actions, "Comprar")
	if b != null:
		eq(b.disabled, false, "Comprar ativo")
		b.pressed.emit()
		eq(spy.get("calls"), [], "antes da porta dos responsáveis, nada é pedido à loja")
		_pass_gate(app)
		eq(spy.get("calls"), ["curupira"], "espião chamado 1 vez")
		eq(app.profile.guardians["curupira"]["unlocked"], true, "desbloqueado")
		eq(app.profile.coins, 100, "moedas intactas")
		eq(s.card_msg.text, MSG_BOUGHT, "card_msg")
		eq(s.msg_label.text, MSG_BOUGHT, "msg_label")
		eq(s.card_view.visible, true, "página continua aberta")
		eq(_btn_texts(s.card_actions), ["Evoluir (25)", "Subir estrela (10)"], "botões do dono")
		eq(s.tile_state("curupira"), "aberto", "miniatura aberta")
		eq(_saved("curupira").get("desbloqueado"), true, "salvo como desbloqueado")
		eq(s.ceremony_running, false, "sem cerimônia")
	_close(app)
	# Sem Debug: provedor falso padrão, indisponível.
	var app2 := _app(true, SCREEN, false)
	_perfil(app2, "curupira", false, 1, 4)
	var s2 := _open(app2)
	if s2 != null:
		s2.open_card("curupira")
		eq(_btn_texts(s2.card_actions), ["Emprestado"], "sem Debug: Emprestado")
		var e := _btn(s2.card_actions, "Emprestado")
		if e != null:
			eq(e.disabled, true, "Emprestado desativado")
		for n in _nodes(s2):
			if n is Label or n is Button:
				var t: String = n.text
				ok(not t.contains("R$") and not t.contains("Comprar") and not t.contains("compra"),
					"menção a compra sem Debug: %s" % t)
	_close(app2)
	_end()


# ---------------------------------------------------------------- P48-06

func test_p48_06_abrir_e_fechar_a_carta() -> void:
	_begin()
	var app := _app()
	var s := _open(app)
	if s == null:
		_close(app)
		_end()
		return
	s.open_card("caramelo")
	eq(s.card_gid, "caramelo", "card_gid")
	ok(s.big_card != null, "carta grande existe")
	if s.big_card != null:
		eq(s.big_card.miniature, false, "carta grande não é miniatura")
		eq(s.big_card.category(), 0, "categoria 0")
		eq(s.big_card.mouse_filter, Control.MOUSE_FILTER_STOP, "carta recebe o toque")
	eq(s.card_msg.text, "", "card_msg vazio")
	s.open_card("saci")
	eq(s.card_gid, "saci", "uma página só: troca para o saci")
	eq(s.card_view.visible, true, "página aberta")
	# tocar na carta não fecha
	if s.big_card != null:
		var ev := InputEventMouseButton.new()
		ev.button_index = MOUSE_BUTTON_LEFT
		ev.pressed = true
		s.big_card.gui_input.emit(ev)
		eq(s.card_view.visible, true, "tocar na carta não fecha")
		eq(s.card_gid, "saci", "card_gid igual")
	# Voltar da página
	var back: Button = null
	for b in _buttons(s.card_view):
		if (b as Button).text == "Voltar":
			back = b
			break
	ok(back != null, "página tem o Voltar")
	if back != null:
		back.pressed.emit()
		eq(s.card_view.visible, false, "Voltar fecha a página")
		eq(s.card_gid, "", "card_gid vazio")
		eq(app.current, "guardians", "continua em Guardiões")
	# go_back: fecha a carta; outro go_back: Início
	s.open_card("caramelo")
	app.go_back()
	eq(s.card_view.visible, false, "go_back fecha a carta")
	eq(app.current, "guardians", "go_back com carta aberta fica em Guardiões")
	eq(s.handle_back(), false, "handle_back sem carta devolve false")
	app.go_back()
	eq(app.current, "home", "go_back sem carta volta à Início")
	# miniatura abre a carta
	app.open_guardians()
	s.tiles["iara"].pressed.emit()
	eq(s.card_gid, "iara", "tocar na miniatura abre a Iara")
	eq(s.handle_back(), true, "handle_back com carta devolve true")
	eq(s.card_gid, "", "e fecha")
	_close(app)
	_end()


# ---------------------------------------------------------------- P48-07

func test_p48_07_evoluir_chama_o_profile_e_salva() -> void:
	_begin()
	var app := _app()
	app.profile.coins = 100
	_perfil(app, "saci", true, 1, 0)
	app.save()
	var s := _open(app)
	if s == null:
		_close(app)
		_end()
		return
	s.open_card("saci")
	var b := _btn(s.card_actions, "Evoluir (25)")
	if b != null:
		b.pressed.emit()
		eq(app.profile.guardians["saci"]["level"], 2, "Nv 2")
		eq(app.profile.coins, 75, "75 moedas")
		eq(s.card_msg.text, "Saci subiu para o Nv 2.", "card_msg")
		eq(s.msg_label.text, "Saci subiu para o Nv 2.", "msg_label")
		eq(_btn_texts(s.card_actions), ["Evoluir (%d)" % Econ.level_cost(2), "Subir estrela (10)"], "botões")
		ok(s.card_coins_label.text.contains("75"), "card_coins_label: " + s.card_coins_label.text)
		ok(s.coins_label.text.contains("75"), "coins_label: " + s.coins_label.text)
		eq(_saved("saci").get("nivel"), 2, "arquivo com nivel=2")
		eq(s.ceremony_running, false, "Evoluir não faz cerimônia")
		if s.big_card != null:
			eq(s.big_card.texts()["level"], "2", "carta com o nível novo")
		else:
			ok(false, "sem carta grande")
	_close(app)
	# sem saldo
	var app2 := _app()
	app2.profile.coins = 10
	_perfil(app2, "saci", true, 1, 0)
	app2.save()
	var antes: Dictionary = app2.profile.to_dict()
	var arquivo := _file(PROFILE)
	var s2 := _open(app2)
	if s2 != null:
		s2.open_card("saci")
		var b2 := _btn(s2.card_actions, "Evoluir (25)")
		if b2 != null:
			b2.pressed.emit()
			eq(s2.card_msg.text, "Faltam 15 moedas.", "card_msg")
			eq(s2.msg_label.text, "Faltam 15 moedas.", "msg_label")
			eq(str(s2.card_msg.theme_type_variation), Kit.WARN, "card_msg em WARN")
			eq(str(s2.msg_label.theme_type_variation), Kit.WARN, "msg_label em WARN")
			eq(app2.profile.to_dict(), antes, "perfil intacto")
			eq(_file(PROFILE), arquivo, "arquivo intacto")
	_close(app2)
	_end()


# ---------------------------------------------------------------- P48-08

## Saci (dono, 1★, 14 fragmentos): sobe para Prata pela página. Devolve [app, s] ou [].
func _saci_sobe() -> Array:
	var app := _app()
	app.profile.coins = 100
	_perfil(app, "saci", true, 1, 14)
	app.save()
	var s := _open(app)
	if s == null:
		_close(app)
		return []
	s.open_card("saci")
	var b := _btn(s.card_actions, "Subir estrela (10)")
	if b == null:
		_close(app)
		return []
	b.pressed.emit()
	return [app, s]


func test_p48_08_subir_estrela_salva_e_faz_a_cerimonia() -> void:
	_begin()
	var r := _saci_sobe()
	if r.is_empty():
		_end()
		return
	var app: Control = r[0]
	var s: Control = r[1]
	eq(_g(app, "saci"), [true, 2, 4, 1], "perfil (sim, 2, 4, 1)")
	eq(s.card_msg.text, "Saci agora é Prata (2★)!", "card_msg")
	eq(_saved("saci").get("estrelas"), 2, "arquivo: estrelas")
	eq(_saved("saci").get("fragmentos"), 4, "arquivo: fragmentos")
	ok(_labels(s.card_info).has("2★ Prata"), "card_info com 2★ Prata")
	eq(_btn_texts(s.card_actions), ["Evoluir (25)", "Subir estrela (30)"], "botões logo no toque")
	eq(s.tile_state("saci"), "aberto", "miniatura aberta")
	var m: Node = _tile_part(s.tiles["saci"], "Miniatura")
	if m != null and m.has_method("category"):
		eq(m.category(), 1, "miniatura já na categoria 1")
	else:
		ok(false, "saci sem Miniatura (carta)")
	eq(s.ceremony_running, true, "cerimônia rodando")
	eq(s.ceremony_from, 0, "de 0")
	eq(s.ceremony_to, 1, "para 1")
	ok(s.big_card != null, "carta grande")
	if s.big_card != null:
		eq(s.big_card.category(), 0, "carta ainda na categoria antiga")
		eq(s.big_card.follow_pointer, false, "carta parada")
		s.advance_ceremony(0.20)
		eq(s.big_card.category(), 0, "aos 0,20 s ainda 0")
		_near(s.big_card.scale.x, cos(0.2 / 0.35 * PI / 2.0), "escala x aos 0,20 s", 0.02)
		s.advance_ceremony(0.16)
		eq(s.big_card.category(), 1, "aos 0,36 s a moldura trocou")
		eq(_estrelas(), 1, "som 'estrela' tocou 1 vez")
		s.advance_ceremony(2.0)
		eq(s.ceremony_running, false, "cerimônia acabou")
		_near(s.big_card.scale.x, 1.0, "escala 1 no fim")
		eq(s.big_card.follow_pointer, true, "carta volta a seguir o ponteiro")
		var parts := _nodes(s.ceremony_fx).filter(func(n): return n is CPUParticles2D)
		eq(parts.size(), 0, "sem partículas")
		eq(_estrelas(), 1, "1 'estrela' no total")
	_close(app)
	_end()


# ---------------------------------------------------------------- P48-09

func test_p48_09_cerimonia_so_quando_a_categoria_muda() -> void:
	_begin()
	var c := _cer()
	if c != null:
		for par in [[1, 2], [2, 3], [4, 5]]:
			eq(c.call("should_play", par[0], par[1]), true, "should_play%s" % str(par))
		for par in [[2, 2], [5, 5], [1, 1]]:
			eq(c.call("should_play", par[0], par[1]), false, "should_play%s" % str(par))
	# Evoluir com sucesso
	var app := _app()
	app.profile.coins = 100
	_perfil(app, "saci", true, 1, 0)
	var s := _open(app)
	if s != null:
		s.open_card("saci")
		var ev := _btn(s.card_actions, "Evoluir (25)")
		if ev != null:
			ev.pressed.emit()
			eq(s.ceremony_running, false, "Evoluir sem cerimônia")
	_close(app)
	# Subir estrela sem fragmentos
	var app2 := _app()
	_perfil(app2, "saci", true, 2, 3)
	app2.save()
	var antes: Dictionary = app2.profile.to_dict()
	var arq := _file(PROFILE)
	var s2 := _open(app2)
	if s2 != null:
		s2.open_card("saci")
		var b := _btn(s2.card_actions, "Subir estrela (30)")
		if b != null:
			b.pressed.emit()
			eq(s2.card_msg.text, "Faltam 27 fragmentos.", "mensagem de falta")
			eq(s2.ceremony_running, false, "erro sem cerimônia")
			eq(app2.profile.to_dict(), antes, "perfil intacto")
			eq(_file(PROFILE), arq, "nada salvo")
	_close(app2)
	# Ultimate
	var app3 := _app()
	_perfil(app3, "boitata", true, 5, 999)
	var s3 := _open(app3)
	if s3 != null:
		s3.open_card("boitata")
		var antes3: Dictionary = app3.profile.to_dict()
		var u := _btn(s3.card_actions, "Ultimate")
		if u != null:
			eq(u.disabled, true, "Ultimate desativado")
			u.pressed.emit()
			eq(app3.profile.to_dict(), antes3, "tocar não faz nada")
			eq(s3.ceremony_running, false, "sem cerimônia")
	_close(app3)
	# Comprar com sucesso
	var app4 := _app(true, SCREEN, true)
	var spy = _spy(true)
	if spy != null:
		app4.set("purchase_provider", spy)
		_perfil(app4, "curupira", false, 1, 4)
		var s4 := _open(app4)
		if s4 != null:
			s4.open_card("curupira")
			var cb := _btn(s4.card_actions, "Comprar")
			if cb != null:
				cb.pressed.emit()
				eq(s4.ceremony_running, false, "Comprar sem cerimônia")
	_close(app4)
	# Arte desligada
	var app5 := _app(false)
	app5.profile.coins = 100
	_perfil(app5, "saci", true, 1, 14)
	var s5 := _open(app5)
	if s5 != null:
		s5.open_card("saci")
		var sb := _btn(s5.card_actions, "Subir estrela (10)")
		if sb != null:
			sb.pressed.emit()
			eq(s5.card_msg.text, "Saci agora é Prata (2★)!", "mensagem sem arte")
			eq(_saved("saci").get("estrelas"), 2, "salvo sem arte")
			eq(s5.big_card, null, "sem carta grande")
			eq(s5.ceremony_running, false, "sem cerimônia sem arte")
	_close(app5)
	_end()


# ---------------------------------------------------------------- P48-10

func test_p48_10_pular_a_cerimonia() -> void:
	_begin()
	var r := _saci_sobe()
	if r.is_empty():
		_end()
		return
	var app: Control = r[0]
	var s: Control = r[1]
	if s.big_card == null:
		ok(false, "sem carta grande")
		_close(app)
		_end()
		return
	s.advance_ceremony(0.10)
	eq(s.ceremony_running, true, "ainda rodando")
	eq(s.ceremony_fx.mouse_filter, Control.MOUSE_FILTER_STOP, "ceremony_fx engole o toque enquanto roda")
	_click_fx(s.ceremony_fx)
	eq(s.ceremony_running, false, "clique pula")
	eq(s.big_card.category(), 1, "categoria nova")
	_near(s.big_card.scale.x, 1.0, "escala 1")
	var flash := _nodes(s.ceremony_fx).filter(func(n): return n is ColorRect and (n as ColorRect).color.a > 0.001)
	eq(flash.size(), 0, "clarão 0")
	eq(_nodes(s.ceremony_fx).filter(func(n): return n is CPUParticles2D).size(), 0, "sem partículas")
	eq(_estrelas(), 1, "1 'estrela' no total")
	eq(_g(app, "saci"), [true, 2, 4, 1], "o clique não subiu outra estrela")
	eq(s.card_view.visible, true, "carta aberta")
	eq(s.ceremony_fx.mouse_filter, Control.MOUSE_FILTER_IGNORE, "ceremony_fx solta o toque")
	var b := _btn(s.card_actions, "Subir estrela (30)")
	if b != null:
		b.pressed.emit()
		eq(s.card_msg.text, "Faltam 26 fragmentos.", "clique seguinte vai ao botão")
	# go_back no meio de outra cerimônia
	app.profile.guardians["saci"]["fragments"] = 30
	s.refresh()
	var b2 := _btn(s.card_actions, "Subir estrela (30)")
	if b2 != null:
		b2.pressed.emit()
		eq(s.ceremony_running, true, "segunda cerimônia rodando")
		s.advance_ceremony(0.10)
		app.go_back()
		eq(s.ceremony_running, false, "go_back encerra a cerimônia")
		eq(s.card_view.visible, false, "carta fechada")
		eq(app.current, "guardians", "continua em Guardiões")
		eq(_estrelas(), 1, "nenhuma 'estrela' a mais")
		eq(app.profile.guardians["saci"]["stars"], 3, "estrela já tinha subido")
	_close(app)
	_end()


# ---------------------------------------------------------------- P48-11

func test_p48_11_linha_do_tempo_pura() -> void:
	_begin()
	var c := _cer()
	if c == null:
		_end()
		return
	_near(c.call("total"), 2.30, "total() = 2,30")
	var maximo = c.get_script_constant_map().get("CEREMONY_MAX")
	ok(maximo != null and float(c.call("total")) <= float(maximo), "total() <= CEREMONY_MAX")
	for par in [[0.0, 1.0], [0.175, 0.7071], [0.35, 0.0], [0.525, 0.7071], [0.70, 1.0], [3.0, 1.0]]:
		_near(c.call("flip_scale", par[0]), par[1], "flip_scale(%s)" % str(par[0]), 0.001)
	eq(c.call("swapped", 0.34), false, "swapped(0,34)")
	eq(c.call("swapped", 0.35), true, "swapped(0,35)")
	for par in [[0.69, 0.0], [0.80, 0.85], [1.00, 0.425], [1.20, 0.0], [2.0, 0.0]]:
		_near(c.call("flash_alpha", par[0]), par[1], "flash_alpha(%s)" % str(par[0]), 0.001)
	for par in [[0.69, false], [0.70, true], [1.69, true], [1.70, false]]:
		eq(c.call("burst_on", par[0]), par[1], "burst_on(%s)" % str(par[0]))
	eq(c.call("flip_scale", 0.2), c.call("flip_scale", 0.2), "mesma entrada, mesma saída")
	eq(c.call("flash_alpha", 0.9), c.call("flash_alpha", 0.9), "flash_alpha determinístico")
	var proibido := RegEx.create_from_string("\\bTime\\.|\\brandi\\b|\\brandf\\b|\\brandi_range\\b|RandomNumberGenerator")
	for linha in _file(CEREMONY_PATH).split("\n"):
		var codigo: String = linha.get_slice("#", 0)
		ok(proibido.search(codigo) == null, "card_ceremony.gd usa relógio ou sorteio: " + linha)
	_end()


# ---------------------------------------------------------------- P48-12

func test_p48_12_modo_teste_so_consulta() -> void:
	_begin()
	var app := _app(true, SCREEN, true)
	var spy = _spy(true)
	if spy == null:
		_close(app)
		_end()
		return
	app.set("purchase_provider", spy)
	app.profile.coins = 500
	_perfil(app, "saci", true, 1, 40)
	_perfil(app, "curupira", false, 1, 4)
	app.set_mode("teste")
	app.save()
	var antes: Dictionary = app.profile.to_dict()
	var arq := _file(PROFILE)
	var s := _open(app)
	if s == null:
		_close(app)
		_end()
		return
	eq(s.test_label.visible, true, "linha do Teste visível")
	s.open_card("saci")
	eq(_btn_texts(s.card_actions), ["Evoluir (25)", "Subir estrela (10)"], "mesmos textos no Teste")
	for b in _buttons(s.card_actions):
		eq((b as Button).disabled, true, "'%s' desativado" % (b as Button).text)
		(b as Button).pressed.emit()
	s.evolve("saci")
	s.raise_star("saci")
	eq(app.profile.to_dict(), antes, "perfil intacto")
	eq(_file(PROFILE), arq, "arquivo intacto")
	eq(s.card_msg.text, "", "sem mensagem (card_msg)")
	eq(s.msg_label.text, "", "sem mensagem (msg_label)")
	eq(s.ceremony_running, false, "sem cerimônia")
	s.open_card("curupira")
	var c := _btn(s.card_actions, "Comprar")
	if c != null:
		eq(c.disabled, true, "Comprar desativado")
		c.pressed.emit()
	s.buy("curupira")
	eq(spy.get("calls"), [], "espião com 0 chamadas")
	s.open_card("iara")
	eq(_buttons(s.card_actions).size(), 0, "iara sem botões")
	eq(s.card_status.text, "Bloqueado", "iara Bloqueado")
	_close(app)
	_end()


# ---------------------------------------------------------------- P48-13

func test_p48_13_mao_do_tabuleiro_continua_compacta() -> void:
	_begin()
	var app := _app()
	var s := _open(app)
	if s != null:
		s.open_card("caramelo")
		s.close_card()
	app.profile.liberadas.append("c1-05")
	var idx := -1
	for i in app.levels.size():
		if app.levels[i]["id"] == "c1-05":
			idx = i
	ok(idx >= 0, "c1-05 existe")
	if idx < 0:
		_close(app)
		_end()
		return
	app.play_level(idx)
	_layout(app)
	for n in _nodes(app.game):
		var sc: Script = n.get_script()
		ok(sc == null or not str(sc.resource_path).ends_with("guardian_card.gd"),
			"carta P47 na tela de jogo: %s" % str(n.get_path()))
	for path in ["res://scripts/ui/game_screen.gd", "res://scripts/board.gd"]:
		ok(FileAccess.file_exists(path) and not _file(path).contains("guardian_card"),
			"%s cita guardian_card" % path)
	ok(float(app.game.board.cell_size()) >= 108.0, "cell_size >= 108 (%s)" % str(app.game.board.cell_size()))
	var hand: Array = app.game.level["hand"]
	app.game.select(hand[0])
	eq(app.game.card_label.text, Cards.text_of(hand[0]), "card_label com o texto do cartão")
	_close(app)
	_end()


# ---------------------------------------------------------------- P48-14

func test_p48_14_tamanhos_nos_dois_formatos() -> void:
	_begin()
	var alturas: Array = []
	for size in [SCREEN, TALL]:
		var app := _app(true, size)
		_perfil(app, "saci", true, 1, 0)
		var s := _open(app)
		if s == null:
			_close(app)
			_end()
			return
		var tag := "%dx%d" % [size.x, size.y]
		_layout(app)
		for b in _buttons(s):
			var m: Vector2 = (b as Button).get_combined_minimum_size()
			ok(m.x >= 72 and m.y >= 72, "%s: botão '%s' da grade com %s" % [tag, (b as Button).text, str(m)])
		s.open_card("saci")
		_layout(app)
		for b in _buttons(s):
			var m: Vector2 = (b as Button).get_combined_minimum_size()
			ok(m.x >= 72 and m.y >= 72, "%s: botão '%s' com %s" % [tag, (b as Button).text, str(m)])
		var h: float = _tree().root.get_visible_rect().size.y
		var tela := Rect2(-0.5, -0.5, 721.0, h + 1.0)
		if s.big_card == null:
			ok(false, tag + ": sem carta grande")
		else:
			alturas.append(s.big_card.size.y)
			if size == SCREEN:
				ok(s.big_card.size.y >= 560.0, "%s: big_card.size.y %.0f >= 560" % [tag, s.big_card.size.y])
		for part in [s.card_actions, s.card_msg]:
			var r: Rect2 = (part as Control).get_global_rect()
			ok(tela.encloses(r), "%s: %s dentro da tela (%s)" % [tag, (part as Control).name, str(r)])
		for gid in ORDER16:
			s.open_card(gid)
			_layout(app, 4)
			var lines: int = s.card_text.get_line_count()
			ok(lines <= 2, "%s: card_text de %s com %d linhas" % [tag, gid, lines])
			eq(s.card_text.get_visible_line_count(), lines, "%s: card_text de %s sem corte" % [tag, gid])
		s.open_card("curupira")
		s.raise_star("curupira")
		eq(s.card_msg.text, MSG_LENT_STAR, tag + ": mensagem do Curupira")
		_layout(app, 4)
		ok(s.card_msg.get_line_count() <= 2, "%s: card_msg com %d linhas" % [tag, s.card_msg.get_line_count()])
		_close(app)
	if alturas.size() == 2:
		ok(alturas[1] > alturas[0], "carta maior em 720x1600 (%s > %s)" % [str(alturas[1]), str(alturas[0])])
	_end()


# ---------------------------------------------------------------- P48-15

func test_p48_15_sem_arte() -> void:
	_begin()
	var app := _app(false)
	app.profile.coins = 100
	_perfil(app, "saci", true, 1, 14)
	var s := _open(app)
	if s == null:
		_close(app)
		_end()
		return
	for n in _nodes(s):
		var sc: Script = n.get_script()
		ok(sc == null or not str(sc.resource_path).ends_with("guardian_card.gd"),
			"carta P47 sem arte: %s" % str(n.get_path()))
	for gid in s.tiles:
		var t: Control = s.tiles[gid]
		ok(_tile_part(t, "Miniatura") != null, "%s: Miniatura (quadrado)" % gid)
		ok(not _visible_part(t, "Cadeado"), "%s: sem Cadeado visível" % gid)
	var iara := _tile_part(s.tiles["iara"], "Miniatura")
	if iara != null:
		eq((iara as CanvasItem).modulate, GREY, "bloqueado em cinza")
	s.open_card("saci")
	eq(s.big_card, null, "big_card nulo")
	var info := _labels(s.card_info)
	ok(info.has("Nv 1 · Poder 1 · Fragmentos 14/10") or info.has("Nv 1 · Poder 1 · Fragmentos 14"), "dados: %s" % str(info))
	eq(_btn_texts(s.card_actions), ["Evoluir (25)", "Subir estrela (10)"], "botões como no P48-07")
	var ev := _btn(s.card_actions, "Evoluir (25)")
	if ev != null:
		ev.pressed.emit()
		eq(app.profile.guardians["saci"]["level"], 2, "Evoluir funciona")
		eq(_saved("saci").get("nivel"), 2, "e salva")
	var st := _btn(s.card_actions, "Subir estrela (10)")
	if st != null:
		st.pressed.emit()
		eq(app.profile.guardians["saci"]["stars"], 2, "Subir estrela funciona")
		eq(_saved("saci").get("estrelas"), 2, "e salva")
	eq(s.ceremony_running, false, "nenhuma cerimônia")
	_close(app)
	_end()


# ---------------------------------------------------------------- P48-16

## Mesmo perfil, pela página e direto no Profile: os dois dão o mesmo resultado.
func _equal_to_direct(gid: String, dono: bool, estrelas: int, frags: int, via_screen: Callable, direct: Callable) -> void:
	var a := _app(true, SCREEN, true)
	var spy_a = _spy(true)
	if spy_a != null:
		a.set("purchase_provider", spy_a)
	a.profile.coins = 100
	_perfil(a, gid, dono, estrelas, frags)
	var s := _open(a)
	if s != null:
		s.open_card(gid)
		via_screen.call(s, gid)
	var got_g: Dictionary = (a.profile.guardians as Dictionary).duplicate(true)
	var got_c: int = a.profile.coins
	_close(a)
	var b := _app(true, SCREEN, true)
	b.profile.coins = 100
	_perfil(b, gid, dono, estrelas, frags)
	direct.call(b.profile, gid)
	eq(got_g, b.profile.guardians, "%s: guardiões iguais" % gid)
	eq(got_c, b.profile.coins, "%s: moedas iguais" % gid)
	_close(b)


func test_p48_16_nada_muda_fora_da_interface() -> void:
	_begin()
	_equal_to_direct("saci", true, 1, 14,
		func(s, gid): s.raise_star(gid),
		func(p, gid): p.raise_star(gid))
	_equal_to_direct("saci", true, 1, 0,
		func(s, gid): s.evolve(gid),
		func(p, gid): p.evolve(gid))
	_equal_to_direct("curupira", false, 1, 4,
		func(s, gid):
			s.buy(gid)
			_pass_gate(s.get_parent()),
		func(p, gid): p.buy_guardian(gid))
	_end()
