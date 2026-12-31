extends "res://tests/base_test.gd"
## P36 — Clareza da derrota (docs/CARTOES.md §5; DECISOES 2026-12-11). Só interface: nenhuma
## regra muda. Casos P36-01..P36-15 da §5.8.
## API nova acessada por nome (load/call/get) para o arquivo carregar antes do código existir:
##   scripts/ui/defeat_text.gd: survivors, damage_taken, diagnosis, title, body, step_text
##   EventFx.chain_indices(events), EventFx.turns(events)
##   tela Jogo: turn_gid, power_warn_label, steps_btn, step_index; tabuleiro: blink_ids, step_arrow
## Os botões `Próximo` e `Ver resultado` do passo a passo não têm nome fixo na §5: são achados
## pelo texto entre os botões visíveis da tela Jogo.
## Mapas montados com `_lv` (a §5.8 usa D = drone e IN = Influencer, diferente das letras da base).

const UiDriver = preload("res://tools/ui_driver.gd")
const EventFx = preload("res://scripts/ui/event_fx.gd")
const Econ = preload("res://scripts/progress/economy.gd")
const HintExamples = preload("res://scripts/ui/hint_examples.gd")
const Guardians = preload("res://scripts/data/guardians.gd")
const Enemies = preload("res://scripts/data/enemies.gd")

const DEFEAT_TEXT := "res://scripts/ui/defeat_text.gd"
const PROFILE := "user://teste_derrota_perfil.cfg"
const SETTINGS := "user://teste_derrota_ajustes.cfg"
const LEGACY := "user://teste_derrota_sem_legado.cfg"
const TELEMETRY := "user://teste_derrota_ajustes_telemetria.cfg"

const DAMAGE := ["hit", "drown", "bump", "tonto", "burn"]
const END := "Mude onde os guardiões ficam."
const WARN := "Com evoluído: vale no máximo ★."

## Hash de `bash tools/godot.sh determinism` (passada A) e do golden do protótipo no P36
## (CARTOES §5.8 P36-15). Mudam só com registro na DECISOES, como os goldens.
const DETERMINISM_SHA := "d84f1e26971ae7a5fb8405076281832064e5ab63af8e466d483c3d5593b7e41d"  # P67: só a c1-03 trocada (DECISOES 2026-12-21); antes: 82e0d953c21e8b8afcb6bcdb9336d8f1e271943585dade0b4421c1dbf5618c39
const GOLDEN := "res://tests/golden/prototipo.json"
const GOLDEN_SHA := "04ca1692848e5f4c2f369987da0f2911dba050cb4ae0a0606f43469579763a46"  # sem \r


# ---------------------------------------------------------------- fases da §5.8

## Fase 6x6 de Mata; `inimigos` = [[tipo, x, y], ...] (id = índice); `casas` = {Vector2i: "~"|"#"}.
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
		"id": "t-derrota", "name": "teste", "hint": "teste", "book": 0, "number": 1, "n": 1,
		"map": mapa, "enemies": es, "hand": mao, "par": mao.size(), "period": "dia",
	}


const RIO_32_33 := {Vector2i(3, 2): "~", Vector2i(3, 3): "~"}


func _c01() -> Dictionary:
	return {"lv": _lv([["grileiro", 3, 2]], ["caramelo"]), "pl": [g("caramelo", 0, 2, DIREITA)]}


func _c02() -> Dictionary:
	return {"lv": _lv([["grileiro", 4, 2], ["drone", 3, 2]], ["caramelo"]), "pl": [g("caramelo", 0, 2, DIREITA)]}


func _c03() -> Dictionary:
	return {"lv": _lv([["grileiro", 2, 3], ["lenhador", 2, 4]], ["boto"]), "pl": [g("boto", 2, 2)]}


func _c04() -> Dictionary:
	return {"lv": _lv([["grileiro", 1, 1], ["influencer", 1, 0]], ["saci"]), "pl": [g("saci", 2, 2)]}


func _c05(extra: bool = false) -> Dictionary:
	var es := [["lenhador", 5, 0], ["lenhador", 0, 5], ["lenhador", 1, 5], ["lenhador", 2, 5]]
	if extra:
		es.append(["lenhador", 3, 5])
	return {"lv": _lv(es, ["caramelo"]), "pl": [g("caramelo", 0, 0, CIMA)]}


func _c07() -> Dictionary:
	return {"lv": _lv([["grileiro", 4, 2]], ["caramelo"], {Vector2i(5, 2): "#"}), "pl": [g("caramelo", 0, 2, DIREITA)]}


func _c08() -> Dictionary:
	return {"lv": _lv([["grileiro", 3, 3], ["turista", 1, 1]], ["saci"]), "pl": [g("saci", 2, 2)]}


func _c09() -> Dictionary:
	return {"lv": _lv([["grileiro", 2, 2]], ["caramelo", "saci"]),
		"pl": [g("caramelo", 0, 2, DIREITA), g("saci", 4, 3)]}


func _c10() -> Dictionary:
	return {"lv": _lv([["turista", 2, 2]], ["caramelo", "iara"], RIO_32_33),
		"pl": [g("caramelo", 0, 2, DIREITA), g("iara", 3, 3)]}


func _c11() -> Dictionary:
	return {"lv": _lv([["grileiro", 2, 2]], ["curupira", "caramelo"]),
		"pl": [g("curupira", 3, 0, BAIXO), g("caramelo", 0, 2, DIREITA)]}


func _c12() -> Dictionary:
	return {"lv": _lv([["grileiro", 2, 2]], ["cobra"], RIO_32_33), "pl": [g("cobra", 3, 3)]}


func _c13() -> Dictionary:
	return {"lv": _lv([["lenhador", 5, 0]], ["saci", "caramelo", "mula"]),
		"pl": [g("mula", 0, 1, DIREITA), g("caramelo", 1, 3, DIREITA), g("saci", 4, 5)]}


func _r(c: Dictionary, poder: Variant = 1) -> Dictionary:
	return Rules.resolve(c["lv"], c["pl"], poder)


# ---------------------------------------------------------------- acesso à API nova

## EventFx como valor (chamar `call` direto na constante não compila).
func _fx() -> GDScript:
	var s: GDScript = EventFx
	return s


func _dt() -> GDScript:
	if not ResourceLoader.exists(DEFEAT_TEXT):
		ok(false, "scripts/ui/defeat_text.gd não existe")
		return null
	var s: GDScript = load(DEFEAT_TEXT)
	if s == null:
		ok(false, "scripts/ui/defeat_text.gd não carregou")
	return s


## true se o script tem todos os métodos; senão registra a falha.
func _has(s: GDScript, methods: Array) -> bool:
	if s == null:
		return false
	var names: Array = s.get_script_method_list().map(func(m): return m["name"])
	var all := true
	for m in methods:
		if not names.has(m):
			ok(false, "%s sem a função '%s'" % [s.resource_path.get_file(), m])
			all = false
	return all


func _chain(events: Array) -> Variant:
	if not _has(_fx(), ["chain_indices"]):
		return null
	return _fx().call("chain_indices", events)


func _turns(events: Array) -> Variant:
	if not _has(_fx(), ["turns"]):
		return null
	return _fx().call("turns", events)


## Título e linhas do texto do painel (DefeatText), ou {} se a API não existe.
func _panel(r: Dictionary) -> Dictionary:
	var dt := _dt()
	if not _has(dt, ["title", "body"]):
		return {}
	var body: String = dt.call("body", r)
	return {"title": str(dt.call("title", r)), "lines": Array(body.split("\n"))}


func _ids(list: Array) -> Array:
	return list.map(func(e): return int(e["id"]))


# ---------------------------------------------------------------- tela Jogo

func _erase(path: String) -> void:
	if FileAccess.file_exists(path):
		DirAccess.remove_absolute(path)


func _clean() -> void:
	for f in [PROFILE, SETTINGS, TELEMETRY]:
		_erase(f)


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


## Abre a fase na tela Jogo como campanha (índice 0, não é sandbox; id fora de `liberadas`,
## então nada é gravado) e abre a visita da telemetria para os contadores valerem.
func _open(app: Control, lv: Dictionary) -> Control:
	var game: Control = app.game
	game.level_index = 0
	game._show_level(lv)
	app.call("_show", "game")
	app.telemetry.open_level(str(lv["id"]))
	return game


func _play(app: Control, c: Dictionary) -> Control:
	var game := _open(app, c["lv"])
	UiDriver.place(game, c["pl"])
	eq(game.board.placements.size(), (c["pl"] as Array).size(), "todos posicionados")
	game.resolve()
	return game


func _field(obj: Object, name: String) -> Variant:
	var v: Variant = obj.get(name)
	if v == null:
		ok(false, "%s sem o campo '%s'" % [obj.get_script().resource_path.get_file(), name])
	return v


## Botões visíveis (na árvore) sob `root`.
func _visible_buttons(root: Node, out: Array = []) -> Array:
	if root is Button and (root as Button).is_visible_in_tree():
		out.append(root)
	for ch in root.get_children():
		_visible_buttons(ch, out)
	return out


func _button(root: Node, text: String) -> Button:
	for b in _visible_buttons(root):
		if (b as Button).text == text:
			return b
	return null


## Toca o botão visível com `text`; false (e falha) se não houver.
func _tap(root: Node, text: String) -> bool:
	var b := _button(root, text)
	if b == null:
		ok(false, "sem botão visível '%s'" % text)
		return false
	if b.disabled:
		ok(false, "botão '%s' desativado" % text)
		return false
	b.pressed.emit()
	return true


## Abre o passo a passo pelo `steps_btn`; false se não deu.
func _enter_steps(game: Control) -> bool:
	var btn: Variant = _field(game, "steps_btn")
	if btn == null:
		return false
	var b: Button = btn
	ok(b.is_visible_in_tree(), "Ver passo a passo visível na derrota")
	b.pressed.emit()
	return true


## Estado dos invasores no tabuleiro: id -> {pos, hp, alive}.
func _board_state(board: Control) -> Dictionary:
	var out := {}
	for e in board.enemies:
		var v: Vector2 = e["vis"]
		out[int(e["id"])] = {"pos": Vector2i(roundi(v.x), roundi(v.y)), "hp": int(e["hp"]), "alive": bool(e["alive"])}
	return out


func _state_of(enemies: Array) -> Dictionary:
	var out := {}
	for e in enemies:
		out[int(e["id"])] = {"pos": Vector2i(e["pos"]), "hp": int(e["hp"]), "alive": bool(e.get("alive", true))}
	return out


func _telemetry_snapshot(app: Control) -> String:
	return var_to_str(app.telemetry.get("_phases")) + "|" + str(app.telemetry.get("_total"))


func _file(path: String) -> String:
	return FileAccess.get_file_as_string(path) if FileAccess.file_exists(path) else "<ausente>"


# ================================================================ 5.1 / 5.2 (texto puro)

func test_derrota_basica_titulo_e_levou_1_de_2() -> void:  # P36-01
	var r := _r(_c01())
	eq(r["win"], false, "derrota")
	var p := _panel(r)
	if p.is_empty():
		return
	eq(p["title"], "Faltou derrubar: Grileiro (1 de vida)", "título")
	eq(p["lines"], ["Faltou 1 de vida no total.", "Grileiro: levou 1 de 2.", "", END], "texto")
	for t in [p["title"], "\n".join(p["lines"])]:
		ok(not str(t).contains("ordem do combo"), "sem 'ordem do combo'")
		ok(not str(t).contains("Invadiram a vila!"), "sem 'Invadiram a vila!'")


func test_sobreviventes_em_ordem_de_leitura_drone_antes_do_grileiro() -> void:  # P36-02
	var r := _r(_c02())
	var dt := _dt()
	if not _has(dt, ["survivors", "title", "body"]):
		return
	var s: Array = dt.call("survivors", r)
	eq(_ids(s), [1, 0], "drone (3,2) antes do grileiro (5,2), apesar do id")
	var p := _panel(r)
	eq(p["title"], "Faltou derrubar: Caçador de Drone (1 de vida)", "título com o 1º sobrevivente")
	eq(str(p["title"]).length(), 45, "título mais longo: 45 caracteres")
	eq(p["lines"], ["Faltou 2 de vida no total.", "Caçador de Drone: ninguém acertou.",
		"Grileiro: levou 1 de 2.", "", END], "texto")


func test_sobreviventes_ordenados_por_y_depois_x() -> void:  # 5.1
	var r := _r(_c05())  # L em (5,0), (0,5), (1,5), (2,5); ids 0..3
	var dt := _dt()
	if not _has(dt, ["survivors"]):
		return
	var s: Array = dt.call("survivors", r)
	eq(_ids(s), [0, 1, 2, 3], "y primeiro: (5,0) vem antes dos de y=5")
	var lv := _lv([["lenhador", 4, 3], ["lenhador", 1, 3], ["lenhador", 5, 1]], ["caramelo"])
	var r2 := Rules.resolve(lv, [g("caramelo", 0, 0, CIMA)], 1)
	eq(_ids(dt.call("survivors", r2)), [2, 1, 0], "(5,1), (1,3), (4,3)")


func test_encantado_pelo_boto_e_ninguem_acertou_sem_cadeia() -> void:  # P36-03
	var r := _r(_c03())
	eq(kinds(r), ["act", "charm", "hit", "defeat"], "eventos")
	eq(r["combo"], 1, "combo = 1")
	var p := _panel(r)
	if not p.is_empty():
		eq(p["title"], "Faltou derrubar: Grileiro (2 de vida)", "título")
		eq(p["lines"], ["Faltou 2 de vida no total.", "Grileiro: ninguém acertou.", "", END], "texto")
	var ch: Variant = _chain(r["events"])
	if ch != null:
		eq(ch, [], "golpe no encantado não é Cadeia")


func test_escudo_segurou_e_ponto_absorvido_nao_conta() -> void:  # P36-04
	var r1 := _r(_c04(), 1)
	eq(kinds(r1), ["shield", "act", "shield_block"], "Poder 1: eventos")
	eq(r1["combo"], 0, "combo 0")
	var p1 := _panel(r1)
	if p1.is_empty():
		return
	eq(p1["title"], "Faltou derrubar: Influencer (1 de vida)", "título")
	eq(p1["lines"], ["Faltou 3 de vida no total.", "Influencer: ninguém acertou.",
		"Grileiro: o escudo segurou.", "", END], "Poder 1: texto")
	var r2 := _r(_c04(), 2)
	eq(kinds(r2), ["shield", "act", "shield_block", "hit"], "Poder 2: eventos")
	var p2 := _panel(r2)
	eq(p2["lines"], ["Faltou 2 de vida no total.", "Influencer: ninguém acertou.",
		"Grileiro: levou 1 de 2.", "", END], "Poder 2: o ponto do escudo não entra")


func test_quatro_sobreviventes_e_mais_1_invasor_cinco_e_mais_2() -> void:  # P36-05
	var r := _r(_c05())
	eq(kinds(r), ["act"], "só o act, sem casas")
	var p := _panel(r)
	if p.is_empty():
		return
	eq(p["title"], "Faltou derrubar: Lenhador (1 de vida)", "título com o de (5,0)")
	var nobody := "Lenhador: ninguém acertou."
	eq(p["lines"], ["Faltou 4 de vida no total.", nobody, nobody, nobody,
		"E mais 1 invasor de pé.", "", END], "4 sobreviventes: no máximo 3 diagnósticos")
	var p5 := _panel(_r(_c05(true)))
	eq(p5["lines"], ["Faltou 5 de vida no total.", nobody, nobody, nobody,
		"E mais 2 invasores de pé.", "", END], "5 sobreviventes")


func test_dano_recebido_igual_a_vida_inicial_menos_a_final() -> void:  # 5.2
	var dt := _dt()
	if not _has(dt, ["survivors", "damage_taken", "diagnosis"]):
		return
	var casos: Array = [_c01(), _c02(), _c03(), _c04(), _c05(), _c08(), _c12(), _c13()]
	var vistos := 0
	for c in casos:
		for pw in [1, 2]:
			var r := _r(c, pw)
			for e in dt.call("survivors", r):
				var row: Dictionary = Enemies.ENEMIES[e["type"]]
				var v := int(row["hp"])
				var d: int = dt.call("damage_taken", r["events"], int(e["id"]))
				eq(d, v - int(e["hp"]), "D == V - vida (%s id %d, Poder %d)" % [e["type"], e["id"], pw])
				vistos += 1
	ok(vistos >= 10, "conferiu sobreviventes suficientes")


func test_diagnostico_das_tres_formas() -> void:  # 5.2
	var dt := _dt()
	if not _has(dt, ["diagnosis"]):
		return
	var r1 := _r(_c01())
	eq(dt.call("diagnosis", r1["events"], r1["enemies"][0]), "Grileiro: levou 1 de 2.", "D >= 1")
	var r3 := _r(_c03())
	eq(dt.call("diagnosis", r3["events"], r3["enemies"][0]), "Grileiro: ninguém acertou.", "encantado")
	var r4 := _r(_c04())
	eq(dt.call("diagnosis", r4["events"], r4["enemies"][0]), "Grileiro: o escudo segurou.", "D == 0, B >= 1")
	var r12 := _r(_c12())  # puxado e apertado: levou
	eq(dt.call("diagnosis", r12["events"], r12["enemies"][0]), "Grileiro: levou 1 de 2.", "Cobra")


# ================================================================ 5.3 (texto do passo, puro)

func test_texto_do_passo_sem_invasor() -> void:  # 5.3
	var dt := _dt()
	if not _has(dt, ["step_text"]):
		return
	var casos := [
		[{"kind": "pegadas", "cell": Vector2i(3, 0), "cells": [Vector2i(3, 1), Vector2i(3, 2), Vector2i(3, 3)]}, "Curupira marcou 3 pegadas."],
		[{"kind": "pegadas", "cell": Vector2i(3, 0), "cells": [Vector2i(3, 1)]}, "Curupira marcou 1 pegada."],
		[{"kind": "pegadas", "cell": Vector2i(3, 0), "cells": []}, "Curupira: sem pegadas."],
		[{"kind": "act", "guardian": "caramelo", "cell": Vector2i(0, 2), "cells": []}, "Vez do Caramelo."],
		[{"kind": "act", "guardian": "mula", "cell": Vector2i(0, 1), "cells": []}, "Vez da Mula sem Cabeça."],
		[{"kind": "act", "guardian": "cobra", "cell": Vector2i(3, 3), "cells": []}, "Vez da Cobra Grande."],
		[{"kind": "fire_trail", "cells": [Vector2i(1, 1)]}, "A Mula deixou fogo."],
		[{"kind": "blaze", "cells": [Vector2i(1, 1)]}, "O Boitatá incendiou a trilha."],
		[{"kind": "ricochet", "cell": Vector2i(1, 1)}, "A bola do Batatão girou."],
		[{"kind": "gold", "cell": Vector2i(1, 1)}, "A Mãe-de-Ouro achou ouro."],
		[{"kind": "evento_que_nao_existe"}, "?"],
	]
	for c in casos:
		eq(dt.call("step_text", c[0]), c[1], "step_text " + str(c[0]["kind"]))


# ================================================================ 5.4 / 5.5 (EventFx, puro)

func test_cadeia_sim_no_bateu() -> void:  # P36-07
	var r := _r(_c07())
	eq(kinds(r), ["act", "hit", "bump", "defeat"], "eventos")
	eq(r["win"], true, "vitória")
	eq(r["combo"], 2, "combo = 2 (como antes)")
	var ch: Variant = _chain(r["events"])
	if ch != null:
		eq(ch, [2], "só o Bateu é Cadeia")


func test_cadeia_nao_em_dois_alvos_separados() -> void:  # P36-08
	var r := _r(_c08())
	eq(kinds(r), ["act", "hit", "hit"], "eventos")
	eq(r["combo"], 2, "combo = 2 (o antigo COMBO x2)")
	eq(EventFx.sounds_for(r["events"]), ["impacto", "impacto", "combo"], "som do combo não muda (P38)")
	var ch: Variant = _chain(r["events"])
	if ch != null:
		eq(ch, [], "nenhum Cadeia!")
	var p := _panel(r)
	if not p.is_empty():
		eq(p["title"], "Faltou derrubar: Turista (1 de vida)", "título")
		eq(p["lines"], ["Faltou 2 de vida no total.", "Turista: levou 1 de 2.",
			"Grileiro: levou 1 de 2.", "", END], "texto")


func test_cadeia_sim_no_golpe_em_invasor_empurrado() -> void:  # P36-09
	var r := _r(_c09())
	eq(kinds(r), ["act", "hit", "move", "act", "hit", "defeat"], "eventos")
	eq(r["combo"], 2, "combo")
	var ch: Variant = _chain(r["events"])
	if ch != null:
		eq(ch, [4], "o golpe do Caramelo vem antes do empurrão: só o do Saci")
	var t: Variant = _turns(r["events"])
	if t != null:
		eq(t, ["caramelo", "caramelo", "caramelo", "saci", "saci", "saci"], "turns")


func test_cadeia_sim_no_afogado_depois_do_empurrao() -> void:  # P36-10
	var r := _r(_c10())
	eq(kinds(r), ["act", "hit", "move", "splash", "act", "drown", "defeat"], "eventos")
	eq(r["win"], true, "vitória")
	var ch: Variant = _chain(r["events"])
	if ch != null:
		eq(ch, [5], "drown no empurrado")


func test_cadeia_sim_no_tonto_e_vez_do_curupira_primeiro() -> void:  # P36-11
	var r := _r(_c11())
	eq(kinds(r), ["pegadas", "act", "hit", "tonto", "defeat"], "eventos")
	var ch: Variant = _chain(r["events"])
	if ch != null:
		eq(ch, [3], "Tonto é sempre Cadeia")
	var t: Variant = _turns(r["events"])
	if t != null:
		eq(t, ["curupira", "caramelo", "caramelo", "caramelo", "caramelo"], "pegadas = vez do Curupira")
	eq(Rules.relative_order(_c11()["lv"]["hand"], "curupira"), "P", "Curupira: P")
	eq(Rules.relative_order(_c11()["lv"]["hand"], "caramelo"), "1", "Caramelo: 1")


func test_cadeia_sim_no_aperto_da_cobra_no_puxado() -> void:  # P36-12
	var r := _r(_c12())
	eq(kinds(r), ["act", "pull", "splash", "hit"], "eventos")
	var ch: Variant = _chain(r["events"])
	if ch != null:
		eq(ch, [3], "puxado antes do aperto")
	var p := _panel(r)
	if not p.is_empty():
		eq(p["title"], "Faltou derrubar: Grileiro (1 de vida)", "título")
		eq(p["lines"][1], "Grileiro: levou 1 de 2.", "diagnóstico")


func test_cadeia_nao_conta_abduct_sem_drop_nem_shield_block() -> void:  # 5.5 regra 4
	var evs := [
		{"kind": "act", "guardian": "et_varginha", "cell": Vector2i(0, 0), "cells": []},
		{"kind": "abduct", "id": 0, "pos": Vector2i(1, 1)},
		{"kind": "hit", "id": 0, "dmg": 1, "hp": 1, "pos": Vector2i(1, 1), "source": "saci"},
		{"kind": "shield_block", "id": 1, "pos": Vector2i(2, 2)},
		{"kind": "drop", "id": 2, "from": Vector2i(3, 3), "to": Vector2i(4, 4)},
		{"kind": "hit", "id": 2, "dmg": 1, "hp": 0, "pos": Vector2i(4, 4), "source": "saci"},
		{"kind": "defeat", "id": 2, "pos": Vector2i(4, 4)},
		{"kind": "burn", "id": 1, "dmg": 1, "hp": 0, "pos": Vector2i(2, 2)},
	]
	var ch: Variant = _chain(evs)
	if ch != null:
		eq(ch, [5, 7], "abduct não move; drop move; burn sempre")


func test_vez_comeca_vazia_e_segue_a_ordem_3_2_nao_a_mao() -> void:  # 5.4, P36-13
	var r4 := _r(_c04())
	var t4: Variant = _turns(r4["events"])
	if t4 == null:
		return
	eq(t4, ["", "saci", "saci"], "shield da fase 0 antes do act fica com ''")
	var c := _c13()
	var r := _r(c)
	eq(kinds(r), ["act", "fire_trail", "act", "act"], "eventos")
	var t: Array = _turns(r["events"])
	eq(t.size(), (r["events"] as Array).size(), "mesmo tamanho de events")
	var seq: Array = []
	for gid in t:
		if gid != "" and (seq.is_empty() or seq.back() != gid):
			seq.append(gid)
	eq(seq, ["mula", "caramelo", "saci"], "ordem 3.2, não a da mão [saci, caramelo, mula]")
	var hand: Array = c["lv"]["hand"]
	var agora: Array = seq.map(func(gid): return "Agora: %s · %s" % [Rules.relative_order(hand, gid), Guardians.GUARDIANS[gid]["name"]])
	eq(agora, ["Agora: 1 · Mula sem Cabeça", "Agora: 2 · Caramelo", "Agora: 3 · Saci"], "textos da vez")
	var p := _panel(r)
	if not p.is_empty():
		eq(p["lines"][1], "Lenhador: ninguém acertou.", "diagnóstico")


# ================================================================ P36-15 (invariantes e 70 fases)

func test_cadeia_so_em_dano_e_combo_igual_nas_70_fases() -> void:  # P36-15
	var hints: Dictionary = HintExamples.load_all()
	var fases := 0
	var cadeia_ok := _has(_fx(), ["chain_indices", "turns"])
	for lv in LevelLoader.load_all():
		if lv.has("error") or not hints.has(lv["id"]):
			continue
		fases += 1
		var sol: Array = hints[lv["id"]]
		for pl in [sol, [_wrong_placement(lv, sol[0])]]:
			var r := Rules.resolve(lv, pl, 1)
			var evs: Array = r["events"]
			var dano: Array = []
			for i in evs.size():
				if str(evs[i]["kind"]) in DAMAGE:
					dano.append(i)
			eq(int(r["combo"]), dano.size(), "%s: combo = nº de eventos de dano" % lv["id"])
			if not cadeia_ok:
				continue
			var ch: Array = _fx().call("chain_indices", evs)
			for i in ch:
				ok(dano.has(i), "%s: Cadeia no índice %d que não é dano" % [lv["id"], i])
			var sorted := ch.duplicate()
			sorted.sort()
			eq(ch, sorted, "%s: índices crescentes" % lv["id"])
			eq((_fx().call("turns", evs) as Array).size(), evs.size(), "%s: turns do tamanho de events" % lv["id"])
	eq(fases, 70, "as 70 fases do jogo")


## Mesmo posicionamento errado do playtest `falha` (tools/playtest.gd::_wrong_placement).
func _wrong_placement(lv: Dictionary, right: Dictionary) -> Dictionary:
	for y in 6:
		for x in 6:
			var c := Vector2i(x, y)
			if c != right["cell"] and Rules.placement_error(lv, [], right["type"], c) == "":
				var tentativa := {"type": right["type"], "cell": c, "dir": 0}
				if not Rules.resolve(lv, [tentativa], 1)["win"]:
					return tentativa
	return right


func test_hash_do_determinismo_nao_mudou() -> void:  # P36-15 (mesma conta da passada A de tools/determinism_check.gd)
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
	eq(hasher.finish().hex_encode(), DETERMINISM_SHA, "hash do determinism igual ao de antes do P36")


func _fmt(ex: Array) -> String:
	var parts: Array = []
	for p in ex:
		var c: Vector2i = p["cell"]
		var part := "%s(%d,%d)d%d" % [p["type"], c.x, c.y, int(p.get("dir", 0))]
		if p.has("target"):
			part += "t(%d,%d)" % [p["target"].x, p["target"].y]
		parts.append(part)
	return " ".join(parts)


func test_golden_do_prototipo_nao_mudou_no_p36() -> void:  # P36-15
	ok(FileAccess.file_exists(GOLDEN), "golden existe")
	var txt := FileAccess.get_file_as_string(GOLDEN).replace("\r", "")
	eq(txt.sha256_text(), GOLDEN_SHA, "arquivo do golden igual ao de antes do P36")


func test_nenhum_script_fala_em_ordem_do_combo_nem_combo_x() -> void:  # 5.1, 5.5, P36-15
	var arquivos := _gd_files("res://scripts", [])
	ok(arquivos.size() > 20, "achou os scripts")
	for f in arquivos:
		var txt := FileAccess.get_file_as_string(f)
		ok(not txt.contains("ordem do combo"), "%s contém 'ordem do combo'" % f)
		ok(not txt.contains("COMBO x"), "%s contém 'COMBO x'" % f)


func _gd_files(dir: String, out: Array) -> Array:
	for f in DirAccess.get_files_at(dir):
		if f.ends_with(".gd"):
			out.append(dir.path_join(f))
	for d in DirAccess.get_directories_at(dir):
		_gd_files(dir.path_join(d), out)
	return out


# ================================================================ interface: painel (5.1)

func test_painel_de_derrota_da_campanha() -> void:  # P36-01 pela interface
	var app := _app()
	var game := _play(app, _c01())
	ok(game.overlay.visible, "painel aberto")
	eq(game.overlay_title.text, "Faltou derrubar: Grileiro (1 de vida)", "título")
	eq(str(game.overlay_title.theme_type_variation), "PanelWarn", "variação PanelWarn")
	eq(game.overlay_title.get_theme_font_size("font_size"), 40, "título em 40")
	ok(game.overlay_title.autowrap_mode != TextServer.AUTOWRAP_OFF, "título quebra linha")
	eq(game.overlay_text.text, "\n".join(["Faltou 1 de vida no total.", "Grileiro: levou 1 de 2.", "", END]), "texto")
	ok(not game.overlay_text.text.contains("ordem do combo"), "sem 'ordem do combo'")
	ok(not game.overlay_title.text.contains("Invadiram"), "sem 'Invadiram a vila!'")
	var textos: Array = _visible_buttons(game.overlay).map(func(b): return b.text)
	textos.sort()
	eq(textos, ["Lista de fases", "Tentar de novo", "Ver passo a passo"], "botões da derrota")
	ok(not game.overlay_next.visible, "Próxima fase escondida")
	var sb: Variant = _field(game, "steps_btn")
	if sb != null:
		eq((sb as Button).text, "Ver passo a passo", "steps_btn")
		eq((sb as Button).get_parent(), game.retry_btn.get_parent(), "mesma fileira do Tentar de novo")
	_close(app)


func test_sobreviventes_piscam_e_param_ao_tentar_de_novo_ou_trocar_de_fase() -> void:  # 5.1, P36-02
	var app := _app()
	var c := _c02()
	var game := _play(app, c)
	var ids: Variant = _field(game.board, "blink_ids")
	if ids != null:
		eq(ids, [1, 0], "blink_ids na ordem de leitura com instant")
		game.retry()
		eq(game.board.get("blink_ids"), [], "vazio depois de Tentar de novo")
		UiDriver.place(game, c["pl"])
		game.resolve()
		eq(game.board.get("blink_ids"), [1, 0], "de novo na derrota")
		_open(app, _c01()["lv"])
		eq(game.board.get("blink_ids"), [], "vazio ao trocar de fase")
	_close(app)


func test_vitoria_mantem_combo_n_golpes() -> void:  # P36-07 e P36-09 (invariante)
	var app := _app()
	var game := _play(app, _c07())
	ok(game.overlay_title.text.contains("★"), "vitória")
	ok(game.overlay_text.text.contains("Combo: 2 golpes."), "Combo: 2 golpes. (Bateu)")
	game.retry()
	game = _play(app, _c09())
	ok(game.overlay_title.text.contains("★"), "vitória")
	ok(game.overlay_text.text.contains("Combo: 2 golpes."), "Combo: 2 golpes. (Caramelo + Saci)")
	ok(not game.overlay_text.text.contains("Cadeia"), "o resultado não fala em Cadeia")
	_close(app)


func test_infinito_mantem_o_painel_de_derrota_de_hoje() -> void:  # DECISOES 2026-12-11 (1)
	var app := _app()
	var c := _c01()
	var game: Control = app.game
	game.start_infinite(c["lv"])
	app.call("_show", "game")
	UiDriver.place(game, c["pl"])
	game.resolve()
	eq(game.overlay_title.text, "Invadiram a vila!", "título antigo no Infinito")
	eq(game.overlay_text.text, "Sobrou 1 invasor de pé.", "texto do Infinito (P68: plural por left_text; era 'invasor(es)')")
	var textos: Array = _visible_buttons(game.overlay).map(func(b): return b.text)
	ok(not textos.has("Ver passo a passo"), "sem Ver passo a passo no Infinito")
	_close(app)


# ================================================================ interface: passo a passo (5.3)

func test_passo_a_passo_percorre_tudo_e_nao_muda_nada() -> void:  # P36-06
	var app := _app()
	var c := _c02()
	var result := _r(c)
	var game := _play(app, c)
	var titulo: String = game.overlay_title.text
	var texto: String = game.overlay_text.text
	app.save()
	var perfil: Dictionary = app.profile.to_dict()
	var arquivo := _file(PROFILE)
	var tele := _telemetry_snapshot(app)
	if not _enter_steps(game):
		_close(app)
		return
	ok(not game.overlay.visible, "painel fechado")
	eq(game.get("step_index"), 0, "step_index 0")
	eq(game.msg_label.text, "0/3 · Antes de resolver.", "mensagem inicial")
	eq(game.board.get("step_arrow"), {}, "sem seta no início")
	eq(_board_state(game.board), _state_of(Rules.new_enemies(c["lv"])), "tabuleiro no início")
	ok(_button(game, "Ver resultado") != null, "Ver resultado visível")
	ok(not game.resolve_btn.is_visible_in_tree(), "RESOLVER some")
	ok(not game.clear_btn.is_visible_in_tree(), "Limpar some")
	var esperado := [
		["1/3 · Vez do Caramelo.", {}],
		["2/3 · Grileiro levou 1 do Caramelo.", {}],
		["3/3 · Grileiro andou.", {"from": Vector2i(4, 2), "to": Vector2i(5, 2)}],
	]
	for k in esperado.size():
		if not _tap(game, "Próximo"):
			break
		eq(game.get("step_index"), k + 1, "step_index %d" % (k + 1))
		eq(game.msg_label.text, esperado[k][0], "mensagem do passo %d" % (k + 1))
		eq(game.board.get("step_arrow"), esperado[k][1], "seta do passo %d" % (k + 1))
		if k == 0:
			eq(game.get("turn_gid"), "caramelo", "vez do Caramelo no act")
		if k == 1:
			eq(_board_state(game.board)[0]["hp"], 1, "grileiro com 1 depois do hit")
	var prox := _button(game, "Próximo")
	ok(prox != null and prox.disabled, "Próximo desativado no fim")
	eq(_board_state(game.board), _state_of(result["enemies"]), "estado final == result.enemies")
	eq(app.profile.to_dict(), perfil, "perfil intacto")
	eq(_file(PROFILE), arquivo, "arquivo salvo intacto")
	eq(_telemetry_snapshot(app), tele, "telemetria intacta")
	if _tap(game, "Ver resultado"):
		ok(game.overlay.visible, "painel reaberto")
		eq(game.overlay_title.text, titulo, "mesmo título")
		eq(game.overlay_text.text, texto, "mesmo texto")
	eq(_telemetry_snapshot(app), tele, "Ver resultado não conta na telemetria")
	_close(app)


func test_passo_a_passo_nao_chama_resolve_de_novo_nem_aceita_toque() -> void:  # 5.3
	var app := _app()
	var c := _c01()
	var game := _play(app, c)
	if not _enter_steps(game):
		_close(app)
		return
	var antes: Array = game.board.placements.duplicate(true)
	game.select("caramelo")
	game.tap_cell(Vector2i(0, 2))  # fora do passo a passo: girar
	game.tap_cell(Vector2i(2, 4))  # casa vazia
	eq(game.board.placements, antes, "mão e tabuleiro não aceitam toque")
	_tap(game, "Próximo")
	eq(game.get("step_index"), 1, "um passo")
	ok(not game.overlay.visible, "painel continua fechado")
	if _tap(game, "Ver resultado"):
		if _tap(game.overlay, "Tentar de novo"):
			ok(not game.overlay.visible, "volta ao posicionamento")
			ok(game.resolve_btn.is_visible_in_tree(), "RESOLVER de volta")
			eq(game.board.get("blink_ids"), [], "sem pisca-pisca")
			eq(game.board.placements, antes, "posicionamento mantido como hoje")
	_close(app)


func test_passo_a_passo_da_cobra_mostra_cadeia_parada() -> void:  # P36-12, 5.3
	var app := _app()
	var game := _play(app, _c12())
	if not _enter_steps(game):
		_close(app)
		return
	var esperado := [
		["1/4 · Vez da Cobra Grande.", {}, ""],
		["2/4 · A Cobra puxou o Grileiro.", {"from": Vector2i(2, 2), "to": Vector2i(3, 2)}, ""],
		["3/4 · Grileiro caiu no rio.", {}, ""],
		["4/4 · Grileiro levou 1 da Cobra Grande.", {}, "Cadeia!"],
	]
	for k in esperado.size():
		if not _tap(game, "Próximo"):
			break
		eq(game.msg_label.text, esperado[k][0], "mensagem do passo %d" % (k + 1))
		eq(game.board.get("step_arrow"), esperado[k][1], "seta do passo %d" % (k + 1))
		eq(game.board.combo_text, esperado[k][2], "Cadeia! só no passo do aperto (%d)" % (k + 1))
	_close(app)


func test_passo_a_passo_escudo() -> void:  # P36-04, 5.3
	var app := _app()
	var game := _play(app, _c04())
	if not _enter_steps(game):
		_close(app)
		return
	var esperado := ["1/3 · Grileiro ganhou escudo.", "2/3 · Vez do Saci.", "3/3 · Grileiro: o escudo segurou 1."]
	for k in esperado.size():
		if not _tap(game, "Próximo"):
			break
		eq(game.msg_label.text, esperado[k], "passo %d" % (k + 1))
		eq(game.board.combo_text, "", "sem Cadeia (%d)" % (k + 1))
	_close(app)


func test_vez_no_passo_a_passo_e_vazia_no_fim_da_resolucao() -> void:  # P36-13, 5.4
	var app := _app()
	var game := _play(app, _c13())
	eq(game.get("turn_gid"), "", "turn_gid vazio ao fim da resolução")
	for gid in game.hand_buttons:  # 5.4: a marca da vez sai; só a seleção normal continua
		eq((game.hand_buttons[gid] as Button).button_pressed, gid == game.selected, "ficha %s no fim" % gid)
	eq(game.overlay_title.text, "Faltou derrubar: Lenhador (1 de vida)", "derrota")
	if not _enter_steps(game):
		_close(app)
		return
	var esperado := [
		["1/4 · Vez da Mula sem Cabeça.", "mula"],
		["2/4 · A Mula deixou fogo.", "mula"],
		["3/4 · Vez do Caramelo.", "caramelo"],
		["4/4 · Vez do Saci.", "saci"],
	]
	for k in esperado.size():
		if not _tap(game, "Próximo"):
			break
		eq(game.msg_label.text, esperado[k][0], "passo %d" % (k + 1))
		eq(game.get("turn_gid"), esperado[k][1], "vez no passo %d" % (k + 1))
		for gid in game.hand_buttons:
			eq((game.hand_buttons[gid] as Button).button_pressed, gid == esperado[k][1], "ficha %s no passo %d" % [gid, k + 1])
		if k == 1:
			for x in range(1, 6):
				ok(game.board.fire_cells.has(Vector2i(x, 1)), "fogo em (%d,1) depois do fire_trail" % x)
	_close(app)


# ================================================================ interface: aviso de Poder (5.6)

func test_aviso_de_poder_aparece_e_some() -> void:  # P36-14
	var app := _app()
	var p: RefCounted = app.profile
	p.mode = Econ.MODE_PROGRESSION
	p.guardians["caramelo"]["unlocked"] = true
	p.guardians["caramelo"]["level"] = 10
	p.guardians["saci"]["unlocked"] = true
	p.guardians["saci"]["level"] = 1
	p.evolution = true
	var lv := _lv([["grileiro", 3, 2]], ["caramelo", "saci"])
	var game := _open(app, lv)
	var lbl: Variant = _field(game, "power_warn_label")
	if lbl == null:
		_close(app)
		return
	var warn: Label = lbl
	ok(game.evo_row.is_ancestor_of(warn), "aviso no evo_row")
	eq(warn.text, "", "sem ninguém posicionado")
	ok(warn.visible, "linha sempre no layout (vazia)")
	UiDriver.place(game, [g("saci", 5, 5)])
	eq(warn.text, "", "Saci Nv1 posicionado: sem aviso")
	UiDriver.place(game, [g("caramelo", 0, 2, DIREITA)])
	eq(warn.text, WARN, "Caramelo Nv10 posicionado: aviso")
	ok(warn.visible, "linha visível com aviso")
	eq(game.hand_power_label.text, "Poder: Caramelo 2 · Saci 1", "linha de Poder não muda")
	game.select("saci")
	game.tap_cell(Vector2i(0, 2))  # tira o Caramelo
	eq(game.placement_index("caramelo"), -1, "Caramelo tirado")
	eq(warn.text, "", "tirou o evoluído: some")
	UiDriver.place(game, [g("caramelo", 0, 2, DIREITA)])
	eq(warn.text, WARN, "pôs de novo")
	game._toggle_evolution()
	eq(p.evolution, false, "evolução desligada")
	eq(warn.text, "", "evolução desligada: some")
	game._toggle_evolution()
	eq(warn.text, WARN, "religou: volta")
	game._on_clear()
	eq(warn.text, "", "Limpar: some")
	# Modo Teste com Nv 2: não aparece
	p.mode = Econ.MODE_TEST
	p.test_power = 2
	game._show_level(lv)
	UiDriver.place(game, [g("caramelo", 0, 2, DIREITA), g("saci", 5, 5)])
	eq(warn.text, "", "Modo Teste: sem aviso")
	# Progressão de novo, só o Caramelo: aviso e vitória ★
	p.mode = Econ.MODE_PROGRESSION
	p.test_power = 1
	game._show_level(lv)
	UiDriver.place(game, [g("caramelo", 0, 2, DIREITA)])
	eq(warn.text, WARN, "aviso antes do RESOLVER")
	game.resolve()
	eq(game.overlay_title.text, "★☆☆", "vitória ★")
	ok(game.overlay_text.text.contains("Venceu com guardião evoluído. Desligue a evolução para mais estrelas."), "texto de evoluído de hoje")
	_open(app, _c01()["lv"])
	eq(warn.text, "", "outra fase: some")
	_close(app)


# ================================================================ 5.7 limites

func test_textos_cabem_nos_limites_de_comprimento() -> void:  # 5.7
	var dt := _dt()
	if not _has(dt, ["title", "body", "step_text"]):
		return
	var casos: Array = [_c01(), _c02(), _c03(), _c04(), _c05(true), _c08(), _c12(), _c13()]
	for c in casos:
		for pw in [1, 2]:
			var r := _r(c, pw)
			if r["win"]:
				continue
			var t: String = dt.call("title", r)
			ok(t.length() <= 45, "título com %d > 45: %s" % [t.length(), t])
			for line in str(dt.call("body", r)).split("\n"):
				ok(line.length() <= 36, "linha do painel com %d > 36: %s" % [line.length(), line])
			var evs: Array = r["events"]
			for ev in evs:
				var s := "%d/%d · %s" % [evs.size(), evs.size(), dt.call("step_text", ev)]
				ok(s.length() <= 46, "passo com %d > 46: %s" % [s.length(), s])
	ok(WARN.length() <= 32, "aviso de Poder")
	for gid in Guardians.GUARDIANS:
		var s := "Agora: %s · %s" % ["P", Guardians.GUARDIANS[gid]["name"]]
		ok(s.length() <= 30, "vez: " + s)
	var app := _app()
	var game: Control = app.game
	var labels: Array = [game.overlay_title, game.overlay_text, game.msg_label]
	var w: Variant = game.get("power_warn_label")
	if w != null:
		labels.append(w)
	for l in labels:
		var lab: Label = l
		ok(not lab.clip_text, "%s sem clip_text" % lab.name)
		eq(lab.text_overrun_behavior, TextServer.OVERRUN_NO_TRIMMING, "%s sem reticências" % lab.name)
	_close(app)
