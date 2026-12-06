extends "res://tests/base_test.gd"
## Interface do ET de Varginha (RULES 2.6.8, 2.7, 4.13.12): o 2º toque define o alvo, RESOLVER
## fica bloqueado sem alvo, mensagens de erro e `Ninguém perto!`. Fase montada na hora.

const EventFx = preload("res://scripts/ui/event_fx.gd")
const PROFILE := "user://teste_et_perfil.cfg"
const SETTINGS := "user://teste_et_ajustes.cfg"
const LEGACY := "user://teste_et_sem_legado.cfg"
const ET := "et_varginha"


func _clean() -> void:
	for f in [PROFILE, SETTINGS]:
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


## Abre uma fase montada na hora na tela Jogo (invasor em (3,0) com o mapa abaixo).
func _open(app: Control, linhas: Array) -> Control:
	var lv := fase(linhas, [ET, "caramelo"])
	lv["id"] = "t-et"
	lv["hint"] = "teste"
	lv["book"] = 0
	lv["number"] = 1
	var game: Control = app.game
	game.level_index = 0
	game._show_level(lv)
	app.current = "game"
	return game


const MAPA := [
	"...L..",
	"......",
	"......",
	"......",
	"......",
	"......",
]


func test_segundo_toque_define_o_alvo() -> void:
	var app := _app()
	var game := _open(app, MAPA)
	game.select(ET)
	game.tap_cell(Vector2i(1, 1))
	eq(game.board.placements.size(), 1, "ET posicionado")
	eq(game.aiming, ET, "espera o 2º toque")
	ok(not game.board.placements[0].has("target"), "ainda sem alvo")
	ok(game.resolve_btn.disabled, "RESOLVER bloqueado sem alvo")
	eq(game.resolve_btn.text, "Toque numa casa para o ET soltar.", "texto do botão")
	ok(game.msg_label.text.contains("Toque numa casa"), "mensagem de posicionar")
	game.tap_cell(Vector2i(3, 1))
	eq(game.board.placements[0]["target"], Vector2i(3, 1), "alvo definido")
	eq(game.aiming, "", "terminou a escolha")
	eq(game.msg_label.text, "O ET vai soltar aqui.", "mensagem do alvo")
	ok(not game.resolve_btn.disabled, "RESOLVER liberado")
	eq(game.resolve_btn.text, "RESOLVER", "texto normal")
	_close(app)


func test_alvo_invalido_mostra_a_mensagem_e_nao_muda() -> void:
	var app := _app()
	var game := _open(app, MAPA)
	game.select(ET)
	game.tap_cell(Vector2i(1, 1))
	game.tap_cell(Vector2i(5, 5))
	eq(game.msg_label.text, "Longe demais: o ET solta até 3 casas dele.", "mensagem de placement_error")
	eq(game.aiming, ET, "continua escolhendo")
	ok(not game.board.placements[0].has("target"), "alvo não muda")
	ok(game.resolve_btn.disabled, "segue bloqueado")
	game.tap_cell(Vector2i(2, 1))
	eq(game.board.placements[0]["target"], Vector2i(2, 1), "alvo válido depois do erro")
	_close(app)


func test_tocar_no_et_reabre_a_escolha_e_de_novo_remove() -> void:
	var app := _app()
	var game := _open(app, MAPA)
	game.select(ET)
	game.tap_cell(Vector2i(1, 1))
	game.tap_cell(Vector2i(2, 1))
	game.tap_cell(Vector2i(1, 1))  # toque no ET posicionado: escolher o alvo de novo
	eq(game.aiming, ET, "reabriu a escolha")
	eq(game.board.placements[0]["target"], Vector2i(2, 1), "alvo antigo vale até o novo")
	game.tap_cell(Vector2i(1, 3))
	eq(game.board.placements[0]["target"], Vector2i(1, 3), "alvo trocado")
	game.tap_cell(Vector2i(1, 1))
	game.tap_cell(Vector2i(1, 1))  # toque no ET durante a escolha: volta para a mão
	eq(game.board.placements.size(), 0, "ET removido")
	eq(game.aiming, "", "sem escolha pendente")
	_close(app)


func test_mover_o_et_apaga_o_alvo_e_escolher_outro_guardiao_cancela() -> void:
	var app := _app()
	var game := _open(app, MAPA)
	game.select(ET)
	game.tap_cell(Vector2i(1, 1))
	game.tap_cell(Vector2i(2, 1))
	game.select(ET)
	game.tap_cell(Vector2i(2, 2))  # move o ET
	ok(not game.board.placements[0].has("target"), "mover apaga o alvo")
	eq(game.aiming, ET, "pede o alvo de novo")
	game.select("caramelo")
	eq(game.aiming, "", "escolher outro guardião cancela a escolha")
	ok(game.resolve_btn.disabled, "ET sem alvo continua bloqueando")
	game.resolve()
	ok(not game.overlay.visible, "resolve() recusado sem alvo")
	eq(game.msg_label.text, "Toque numa casa para o ET soltar.", "mensagem ao tentar resolver")
	_close(app)


func test_et_sem_invasor_perto_ainda_pede_alvo() -> void:
	var app := _app()
	var game := _open(app, MAPA)
	game.select(ET)
	game.tap_cell(Vector2i(5, 5))  # invasor em (3,0): distância 7, mas a regra olha a casa do momento
	ok(not game.msg_label.text.contains("Ninguém perto!"), "sem aviso ao posicionar")
	eq(game.aiming, ET, "sempre abre a escolha do alvo")
	ok(game.resolve_btn.disabled, "RESOLVER bloqueado sem alvo")
	eq(game.resolve_btn.text, "Toque numa casa para o ET soltar.", "texto da RULES no botão")
	game.resolve()
	ok(not game.overlay.visible, "resolve() recusado")
	eq(game.msg_label.text, "Toque numa casa para o ET soltar.", "mensagem da RULES")
	_close(app)


func test_et_longe_com_outro_guardiao_ainda_pede_alvo() -> void:
	# O invasor pode entrar na zona só depois de ser movido por outro guardião: o ET pede alvo igual.
	var app := _app()
	var game := _open(app, MAPA)
	game.select("caramelo")
	game.tap_cell(Vector2i(3, 1))
	game.select(ET)
	game.tap_cell(Vector2i(5, 5))
	eq(game.aiming, ET, "ET pede alvo")
	ok(game.resolve_btn.disabled, "RESOLVER bloqueado até o ET ter alvo")
	game.tap_cell(Vector2i(4, 4))
	ok(not game.resolve_btn.disabled, "liberado com alvo")
	_close(app)


func test_act_do_et_sem_abduct_mostra_ninguem_perto() -> void:
	var app := _app()
	var game := _open(app, MAPA)
	var ev := {"kind": "act", "guardian": ET, "cell": Vector2i(5, 5), "cells": []}
	game._on_act(ev, false)
	var textos: Array = []
	for f in game.board.floaters:
		textos.append(f["text"])
	ok(textos.has("Ninguém perto!"), "floater Ninguém perto! sem abduct")
	game.board.floaters = []
	game._on_act(ev, true)
	ok(not (game.board.floaters.any(func(f): return f["text"] == "Ninguém perto!")), "sem floater com abduct")
	_close(app)


func test_resolve_com_alvo_anima_abduct_e_drop() -> void:
	var app := _app()
	var game := _open(app, MAPA)
	game.select(ET)
	game.tap_cell(Vector2i(2, 1))
	game.tap_cell(Vector2i(2, 2))
	var r := Rules.resolve(game.level, game.board.placements, 1)
	var kinds_seen := kinds(r)
	ok(kinds_seen.has("abduct") and kinds_seen.has("drop"), "o motor emite abduct e drop")
	game.resolve()
	ok(game.overlay.visible, "resolução terminou sem erro")
	eq(EventFx.text_for({"kind": "abduct"}), "Abduzido!", "texto de abduct")
	eq(EventFx.text_for({"kind": "drop"}), "Soltou!", "texto de drop")
	_close(app)
