extends SceneTree
## Playtest automático pela interface real (P19): navega Início → Capítulos → Fases → Jogo,
## posiciona a solução do solucionador, aperta Resolver e salva 3 capturas por fase
## (<id>_1_posicionado.png, <id>_2_resolvendo.png, <id>_3_resultado.png).
## Uso: godot --path . --rendering-method gl_compatibility --script res://tools/playtest.gd -- <alvo> <pasta> [falha] [tamanho LxA]
## <alvo>: id (p05, c1-05), número na lista do jogo, "cap0" … "cap3", "all-chapters" (as 70
##   fases do jogo, em ordem, liberando pela Progressão), "convidados" (as 20 Fases dos Convidados)
##   ou "all" (as 70, o sandbox e os convidados).
## "falha" posiciona errado de propósito para testar a tela de derrota.
## "sem_arte" (em qualquer posição) joga com o ajuste "Arte" desligado.
## "lancamento" (em qualquer posição) joga a versão de lançamento (PROGRESSAO §18): "all" vira
##   só as 50 fases dos caps. 0–2, sem sandbox.
## "tamanho LxA" (padrão 720x1280): a tela é desenhada num SubViewport desse tamanho em pixels,
##   com o mesmo esticamento do projeto (canvas_items + expand, base 720×1280). Ex.: 1080x2400.
## `daily <AAAA-MM-DD> <pasta> [tamanho LxA]`: abre o Desafio do Dia dessa data, joga a solução
## em Poder 1, captura o resultado e depois o painel "já jogado" (sem jogada nova).
## `telas <pasta> [sem_arte] [tamanho LxA]`: uma captura de cada tela e estado da interface (P29).
## `infinito <pasta> [tamanho LxA]`: com os três capítulos vencidos no perfil de teste, entra pelo
## botão "Modo Infinito" da Início e joga as fases de INFINITE_PHASES com o meta.example.
## `trilha <pasta> [sem_arte] [lancamento] [tamanho LxA]` (P52, PROGRESSAO §23): abre a trilha com perfis
##   sintéticos e salva `NN_<estado>_<tamanho>.png` (começo, meio e fim do capítulo, portão, transição
##   entre capítulos, nós bloqueado/atual/vencido, token andando, "Fase atual", fim da trilha).
##   Ex.: bash tools/godot.sh playtest trilha reports/shots/p52 ; ... trilha reports/shots/p52 tamanho 1080x2400
## `guia <pasta> [sem_arte] [tamanho LxA]` (P67, CARTOES §12): perfil novo, c1-01 em cada passo do guia
##   (guia_c1-01_<tamanho>_1_ficha, _2_casas, _3_posicionado, _4_resolvendo, _5_resultado) e c1-03 em
##   posicionado, resolvendo e resultado (c1-03_<tamanho>_1/2/3_*.png). Cada captura espera o pico do pulso.
##   Os dois tamanhos: rodar duas vezes, sem "tamanho" (720x1280) e com "tamanho 1080x2400".
##   Ex.: bash tools/godot.sh playtest guia reports/shots/guia ; ... guia reports/shots/guia tamanho 1080x2400
## `completo <pasta> [tamanho LxA]`: Início do jogo completo, Missões, Convidados, Loja, Enfeites, porta dos
##   responsáveis, Passe antes e depois da premium (compra de teste) e uma fase com enfeites em uso.
## Joga no modo Progressão com perfil e ajustes isolados (apagados no começo e no fim): nunca
## toca em user://perfil.cfg nem user://ajustes.cfg. Fase avulsa, capítulo avulso e o sandbox
## ligam o debug (libera as fases); all-chapters/cap0 jogam só o que a Progressão libera.
## No fim captura Início, Capítulos, Fases, Ajustes, o cartão no jogo e Guardiões (tela_*.png,
## guardioes_*.png).

const Rules = preload("res://scripts/rules.gd")
const UiDriver = preload("res://tools/ui_driver.gd")
const HintExamples = preload("res://scripts/ui/hint_examples.gd")
const HomeData = preload("res://scripts/ui/home_data.gd")
const INFINITE_PHASES := [1, 30, 60, 90, 120, 150, 180, 220, 260, 300]
const PROFILE_PATH := "user://playtest_perfil.cfg"
const SETTINGS_PATH := "user://playtest_ajustes.cfg"
const LEGACY_PATH := "user://playtest_sem_legado.cfg"  # nunca existe: sem migração
const NEWS_PATH := "user://playtest_novidades.json"
const BASE := Vector2i(720, 1280)

var main: Control
var game: Control
var view: SubViewport


func _initialize() -> void:
	_run()


func _run() -> void:
	var args: Array = Array(OS.get_cmdline_user_args())
	var px := BASE
	var k := args.find("tamanho")
	if k >= 0:
		var parsed := _parse_size(args[k + 1] if k + 1 < args.size() else "")
		if parsed == Vector2i.ZERO:
			print("Tamanho inválido (use LxA, ex.: 1080x2400).")
			quit(2)
			return
		px = parsed
		args.remove_at(k + 1)
		args.remove_at(k)
	var sem_arte := args.has("sem_arte")
	args.erase("sem_arte")
	if args.has("lancamento"):  # antes de montar o main, que lê os capítulos no _ready
		args.erase("lancamento")
		LevelLoader.launch_override = 1
	var alvo: String = args[0] if args.size() > 0 else "p01"
	_clean()
	_mount(px)
	await _frames(2)
	game = main.game  # o _ready do main só roda quando a árvore começa
	main.settings.arte = not sem_arte
	main.apply_art()
	if alvo == "telas":
		var dir: String = args[1] if args.size() > 1 else "user://"
		DirAccess.make_dir_recursive_absolute(dir)
		await _all_screens(dir, "%dx%d%s" % [px.x, px.y, "_sem_arte" if sem_arte else ""])
		_finish(0)
		return
	if alvo == "completo":
		var pasta_c: String = args[1] if args.size() > 1 else "user://"
		DirAccess.make_dir_recursive_absolute(pasta_c)
		var ok_c := await _full_shots(pasta_c, "%dx%d" % [px.x, px.y])
		print("PLAYTEST COMPLETO: %s (%dx%d)" % ["OK" if ok_c else "FALHOU", px.x, px.y])
		_finish(0 if ok_c else 1)
		return
	if alvo == "trilha":
		var pasta_trilha: String = args[1] if args.size() > 1 else "user://"
		DirAccess.make_dir_recursive_absolute(pasta_trilha)
		var tag_trilha := "%dx%d%s%s" % [px.x, px.y, "_sem_arte" if sem_arte else "", "_lancamento" if LevelLoader.is_launch() else ""]
		await _trail_shots(pasta_trilha, tag_trilha)
		_finish(0)
		return
	if alvo == "daily":
		var dia: String = args[1] if args.size() > 1 else "2027-01-04"
		var pasta: String = args[2] if args.size() > 2 else "user://"
		DirAccess.make_dir_recursive_absolute(pasta)
		var ok := await _play_daily(dia, pasta)
		print("PLAYTEST DESAFIO: %s" % ("OK" if ok else "FALHOU"))
		_finish(0 if ok else 1)
		return
	var out: String = args[1] if args.size() > 1 else "user://"
	if alvo == "guia":
		DirAccess.make_dir_recursive_absolute(out)
		var guia_ok := await _guide_shots(out, "%dx%d%s" % [px.x, px.y, "_sem_arte" if sem_arte else ""])
		print("PLAYTEST GUIA: %s (%dx%d)" % ["OK" if guia_ok else "FALHOU", px.x, px.y])
		_finish(0 if guia_ok else 1)
		return
	if alvo == "infinito":
		DirAccess.make_dir_recursive_absolute(out)
		var erros := await _play_infinite(out)
		print("PLAYTEST INFINITO: %d fases, %d falhas (%dx%d)" % [_infinite_phases().size(), erros, px.x, px.y])
		_finish(0 if erros == 0 else 1)
		return
	var tag: String = args[2] if args.size() > 2 else ""
	DirAccess.make_dir_recursive_absolute(out)
	var lista := _targets(alvo)
	if lista.is_empty():
		print("Fase não encontrada no jogo: ", alvo)
		_finish(2)
		return
	main.settings.debug = not (alvo == "all-chapters" or alvo == "all" or alvo == "cap0")
	var falhas := 0
	for i in lista:
		if main.is_sandbox(i):
			main.settings.debug = true  # o sandbox só aparece no debug
		var esperado := tag != "falha"
		var venceu := await _play(i, out, tag)
		if venceu != esperado:
			falhas += 1
			print("FALHOU playtest %s (vitória=%s, esperado=%s)" % [main.levels[i]["id"], venceu, esperado])
	if tag != "falha":
		await _screen_shots(out)
	print("PLAYTEST: %d fases, %d falhas (%dx%d)" % [lista.size(), falhas, px.x, px.y])
	_finish(0 if falhas == 0 else 1)


func _parse_size(s: String) -> Vector2i:
	var parts := s.split("x")
	if parts.size() != 2 or not parts[0].is_valid_int() or not parts[1].is_valid_int():
		return Vector2i.ZERO
	return Vector2i(int(parts[0]), int(parts[1]))


## SubViewport do tamanho pedido com o esticamento do projeto (canvas_items + expand):
## a largura ou a altura lógica fica na base 720×1280 e a outra cresce.
func _mount(px: Vector2i) -> void:
	view = SubViewport.new()
	view.size = px
	view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	var logical := Vector2(BASE)
	var aspect := float(px.y) / float(px.x)
	var base_aspect := float(BASE.y) / float(BASE.x)
	if aspect >= base_aspect:
		logical = Vector2(BASE.x, round(BASE.x * aspect))
	else:
		logical = Vector2(round(BASE.y / aspect), BASE.y)
	if Vector2i(logical) != px:
		view.size_2d_override = Vector2i(logical)
		view.size_2d_override_stretch = true
	root.add_child(view)
	main = load("res://scenes/main.tscn").instantiate()
	main.profile_path = PROFILE_PATH
	main.legacy_path = LEGACY_PATH
	main.settings_path = SETTINGS_PATH
	view.add_child(main)
	print("Tela %dx%d px (lógica %dx%d)" % [px.x, px.y, int(logical.x), int(logical.y)])


func _targets(alvo: String) -> Array:
	var n_game: int = main.game_count
	if alvo == "all":
		return range(n_game if LevelLoader.is_launch() else main.levels.size())
	if alvo == "convidados":
		return range(main.guest_start, main.levels.size())
	if alvo == "all-chapters":
		return range(n_game)
	if alvo.begins_with("cap") and alvo.substr(3).is_valid_int():
		var b := int(alvo.substr(3))
		if b >= 0 and b < main.game_chapter_count():
			var r: Array = main.chapter_range(b)
			return range(r[0], r[1])
		return []
	if alvo.is_valid_int() and int(alvo) >= 1 and int(alvo) <= main.levels.size():
		return [int(alvo) - 1]
	var lv: Dictionary = LevelLoader.load_file(alvo)
	for i in main.levels.size():
		if lv.get("id", "") == main.levels[i]["id"]:
			return [i]
	return []


## Navega até a fase pelos botões das telas e joga.
func _play(i: int, out: String, tag: String) -> bool:
	var lv: Dictionary = main.levels[i]
	var id: String = lv["id"]
	main.open_home()
	main.open_chapters()
	main.open_levels(int(lv["book"]))
	main.play_level(i)
	if main.current != "game":
		print("Fase %s bloqueada: não abriu." % id)
		return false
	await _frames(5)
	var sol: Array = Rules.solve(lv, 1)["example"]
	if tag == "falha":
		sol = [_wrong_placement(lv, sol[0])]
	_place(sol)
	await _frames(10)
	await _shot(out + "/%s%s_1_posicionado.png" % [id, tag])
	game.resolve()
	await create_timer(1.3).timeout
	await _shot(out + "/%s%s_2_resolvendo.png" % [id, tag])
	while game.busy:
		await process_frame
	await _frames(10)
	if not game.overlay.visible:
		print("ERRO %s: painel de Resultado não abriu." % id)
		return tag == "falha"  # o oposto do esperado: conta como falha nos dois casos
	await _shot(out + "/%s%s_3_resultado.png" % [id, tag])
	var titulo: String = game.overlay_title.text
	print("Fase %s — Vitória: %s | %s" % [id, titulo, game.overlay_text.text.replace("\n", " / ")])
	return titulo.contains("★")


## P67: o guia da primeira partida passo a passo na c1-01 e a c1-03 nova (perfil novo, Progressão).
func _guide_shots(out: String, tag: String) -> bool:
	var i1 := _index_of("c1-01")
	var i3 := _index_of("c1-03")
	if i1 < 0 or i3 < 0:
		print("c1-01 ou c1-03 não encontrada.")
		return false
	main.settings.debug = false
	main.open_home()
	main.open_chapters()
	main.open_levels(1)
	main.play_level(i1)
	if main.current != "game":
		print("c1-01 não abriu.")
		return false
	await _frames(5)
	var base := "%s/guia_c1-01_%s" % [out, tag]
	var ok: bool = game.guide_step == "hand"
	await _guide_peak()
	await _shot(base + "_1_ficha.png")
	game.select("caramelo")
	await _frames(3)
	ok = ok and game.guide_step == "cells"
	await _guide_peak()
	await _shot(base + "_2_casas.png")
	game.tap_cell(Vector2i(1, 0))
	await _frames(3)
	ok = ok and game.guide_step == "board"
	await _guide_peak()
	await _shot(base + "_3_posicionado.png")
	game.resolve()
	await create_timer(1.3).timeout
	await _shot(base + "_4_resolvendo.png")
	while game.busy:
		await process_frame
	await _frames(10)
	await _shot(base + "_5_resultado.png")
	ok = ok and game.overlay_title.text.contains("★") and game.guide_step == ""
	main.settings.debug = true  # abre a c1-03 sem jogar as anteriores
	var venceu := await _play(i3, out, "_" + tag)
	return ok and venceu


## Espera o pulso do guia chegar perto do pico (ou desiste); sem guia, não espera.
func _guide_peak() -> void:
	var t0 := Time.get_ticks_msec()
	while game.guide_step != "" and (game.guide_t < 0.6 or game.guide_t > 0.8) and Time.get_ticks_msec() - t0 < 3000:
		await process_frame


func _index_of(id: String) -> int:
	for i in main.levels.size():
		if main.levels[i]["id"] == id:
			return i
	return -1


## Posiciona pela interface (toques), girando os direcionais até a direção certa.
func _place(sol: Array) -> void:
	UiDriver.place(game, sol)


## Desafio do Dia (DESAFIO §7): abre, joga, captura o resultado e o painel "já jogado".
func _play_daily(dia: String, out: String) -> bool:
	main.today_override = dia
	main.open_daily()
	if not game.daily_mode:
		print("Desafio não abriu: ", main.home.msg_label.text)
		return false
	await _frames(10)
	await _shot(out + "/desafio_1_aberto.png")
	_place(Rules.solve(game.level, 1)["example"])
	await _frames(10)
	game.resolve()
	while game.busy:
		await process_frame
	await _frames(10)
	await _shot(out + "/desafio_2_resultado.png")
	var venceu: bool = game.overlay_title.text.contains("★")
	print("Desafio %s — %s | %s" % [dia, game.overlay_title.text, game.overlay_text.text.replace("\n", " / ")])
	game.copy_daily()
	print("Texto copiado:\n", main.profile.daily[dia]["text"])
	main.go_back()
	await _frames(5)
	main.open_daily()  # já jogado: só o painel com o resultado guardado
	await _frames(10)
	await _shot(out + "/desafio_3_ja_jogado.png")
	var painel_ok: bool = game.overlay.visible and game.daily_saved and game.overlay_title.text.contains("já jogado")
	print("Painel: ", game.overlay_title.text)
	main.go_back()
	return venceu and painel_ok and main.current == "home"


## Modo Infinito (PROGRESSAO §16): devolve o número de fases que falharam.
func _play_infinite(out: String) -> int:
	for i in main.game_count:  # campanha vencida só no perfil isolado
		main.profile.stars[main.levels[i]["id"]] = 3
	main.open_home()
	await _frames(10)
	await _shot(out + "/infinito_inicio.png")
	await _energy_shots(out)
	var falhas := 0
	for n in _infinite_phases():
		if not await _play_infinite_level(n, out):
			falhas += 1
			print("FALHOU playtest do Infinito, fase %d" % n)
	return falhas


## PROGRESSAO §19.7: Início com 3/5 e o painel "Sem energia".
func _energy_shots(out: String) -> void:
	_set_energy(3)
	main.open_home()
	await _frames(10)
	await _shot(out + "/energia_inicio_3.png")
	_set_energy(0)
	main.open_infinite()
	await _frames(10)
	await _shot(out + "/energia_sem_energia.png")


func _set_energy(n: int) -> void:
	main.profile.energy = n
	main.profile.energy_anchor = main.now()


## As fases de INFINITE_PHASES que existem neste build (INFINITO §9).
func _infinite_phases() -> Array:
	return INFINITE_PHASES.filter(func(n): return n <= Infinite.total())


## Entra pelo botão da Início, joga o meta.example e volta. O perfil é levado até a fase n
## (as anteriores contam como vencidas), para a vitória ser a primeira e pagar moedas.
func _play_infinite_level(n: int, out: String) -> bool:
	main.profile.inf_best = n - 1
	main.profile.inf_current = n
	var coins: int = main.profile.coins
	_set_energy(Energy.ENERGY_MAX)  # cada fase é uma entrada nova: enche o perfil de teste
	main.open_home()
	var button: Button = main.home.find_child("Modo Infinito", true, false)
	button.pressed.emit()
	var id := Infinite.level_id(n)
	if main.current != "game" or not game.infinite_mode or game.level["id"] != id:
		print("Fase %s não abriu: %s" % [id, main.home.msg_label.text])
		return false
	await _frames(5)
	var meta: Dictionary = game.level["meta"]
	_place(HintExamples.parse_list(meta["example"]))
	await _frames(10)
	await _shot(out + "/%s_1_posicionado.png" % id)
	game.resolve()
	while game.busy:
		await process_frame
	await _frames(10)
	if not game.overlay.visible:
		print("ERRO %s: painel de Resultado não abriu." % id)
		return false
	await _shot(out + "/%s_2_resultado.png" % id)
	var titulo: String = game.overlay_title.text
	print("Fase %s: %s | %s" % [id, titulo, game.overlay_text.text.replace("
", " / ")])
	var venceu: bool = titulo.contains("★")
	var gravou: bool = main.profile.inf_best == n and main.profile.coins == coins + Infinite.COINS_PER_WIN
	main.go_back()
	return venceu and gravou and main.current == "home"


## P29: uma captura de cada tela e estado da interface (<ordem>_<tela>_<sufixo>.png).
func _all_screens(out: String, tag: String) -> void:
	main.today_override = "2027-01-04"
	var shot := func(name: String):
		await _frames(8)
		await _shot("%s/%s_%s.png" % [out, name, tag])
	main.profile.coins = 480
	main.open_home()
	await shot.call("01_inicio")
	main.home.set_msg("Termine a Mata para abrir o Modo Infinito.")
	main.home.sound_btn.pressed.emit()
	await shot.call("02_inicio_mudo_aviso")
	main.home.sound_btn.pressed.emit()
	main.home.set_msg("")
	for i in 10:  # perfil com o cap0 vencido: mostra aberto, atual e bloqueado
		var id: String = main.levels[i]["id"]
		main.profile.stars[id] = 3 - i % 3
		_unlock(id)
	main.open_due_chapters()
	for i in range(10, 14):
		_unlock(main.levels[i]["id"])
	main.profile.stars[main.levels[10]["id"]] = 2
	main.open_chapters()
	await shot.call("03_trilha")
	main.open_levels(0)  # P52: a lista de fases só existe para o Treino e o Sandbox
	await shot.call("04_fases_treino")
	main.play_level(0)
	await shot.call("05_jogo_inicio")
	var sol: Array = Rules.solve(main.levels[0], 1)["example"]
	_place(sol)
	await shot.call("06_jogo_posicionado")
	game.resolve()
	await create_timer(0.8).timeout
	await _shot("%s/07_jogo_resolvendo_%s.png" % [out, tag])
	while game.busy:
		await process_frame
	await shot.call("08_resultado_vitoria")
	main.play_level(0)
	_place([_wrong_placement(main.levels[0], sol[0])])
	game.resolve()
	while game.busy:
		await process_frame
	await shot.call("09_resultado_derrota")
	var big: int = main.chapter_range(1)[0] + 3
	main.play_level(big)
	game.use_hint()
	await shot.call("10_jogo_dica")
	main.profile.hints = 0
	game.board.hint = {}
	game.use_hint()
	await shot.call("11_sem_dicas")
	main.go_back()
	main.go_back()
	await _card_shot(out)
	DirAccess.rename_absolute(out + "/tela_cartao.png", "%s/12_jogo_mao_grande_%s.png" % [out, tag])
	main.open_guardians()
	await shot.call("13_guardioes")
	var scroll: ScrollContainer = main.guardians_screen.grid.get_parent()
	scroll.scroll_vertical = int(main.guardians_screen.grid.size.y)
	await shot.call("14_guardioes_fim")
	scroll.scroll_vertical = 0
	main.guardians_screen.open_card("caramelo")
	await shot.call("14b_guardioes_carta")
	main.guardians_screen.close_card()
	main.go_back()
	main.open_settings()
	await shot.call("15_configuracoes")
	scroll = main.settings_screen.art_btn.get_parent().get_parent().get_parent().get_parent()
	scroll.scroll_vertical = 100000
	await shot.call("16_configuracoes_fim")
	scroll.scroll_vertical = 0
	main.go_back()
	main.open_about()
	await shot.call("17_sobre")
	main.go_back()
	for i in main.game_count:
		main.profile.stars[main.levels[i]["id"]] = 3
	main.open_infinite()
	await shot.call("18_infinito")
	_place(HintExamples.parse_list(game.level["meta"]["example"]))
	game.resolve()
	while game.busy:
		await process_frame
	await shot.call("19_infinito_resultado")
	main.go_back()
	main.open_daily()
	await shot.call("20_desafio")
	_place(Rules.solve(game.level, 1)["example"])
	game.resolve()
	while game.busy:
		await process_frame
	await shot.call("21_desafio_resultado")
	main.go_back()
	main.open_daily()
	await shot.call("22_desafio_ja_jogado")
	main.go_back()
	await _board_shots(out, tag)
	await _effect_shots(out, tag)


## Fases dos capítulos 1 a 3 e do Infinito com a solução posicionada (legibilidade do piso:
## trilha, rio sujo, pegadas, alvo, noite) e o fogo da Mula no meio da resolução.
func _board_shots(out: String, tag: String) -> void:
	main.settings.debug = true
	var list := [["23_cap1_trilha_pegadas", "c1-16"], ["24_cap2_rio_sujo", "c2-05"],
		["25_cap2_alvo_boto", "c2-18"], ["26_cap3_noite_trilha", "c3-18"], ["27_cap3_noite_chefes", "c3-19"]]
	for pair in list:
		if not _open_id(pair[1]):
			continue
		_place(Rules.solve(game.level, 1)["example"])
		await _frames(10)
		await _shot("%s/%s_%s.png" % [out, pair[0], tag])
		main.go_back()
	if _open_id("c3-08"):
		var sol: Array = Rules.solve(game.level, 1)["example"]
		_place(sol)
		game.board.preview = {}
		game.board.resolving = true
		game._refresh()
		for ev in Rules.resolve(game.level, game.board.placements, 1)["events"]:
			if ev["kind"] == "fire_trail":
				for c in ev["cells"]:
					game.board.fire_cells[c] = true
		await _frames(10)
		await _shot("%s/28_cap3_fogo_%s.png" % [out, tag])
		game.board.resolving = false
		main.go_back()
	main.play_infinite(150)
	_place(HintExamples.parse_list(game.level["meta"]["example"]))
	await _frames(10)
	await _shot("%s/29_infinito_tabuleiro_%s.png" % [out, tag])
	main.go_back()
	main.settings.debug = false


func _open_id(id: String) -> bool:
	for i in main.levels.size():
		if main.levels[i]["id"] == id:
			main.play_level(i)
			return main.current == "game"
	return false


## Três quadros de cada efeito animado, com o tempo do jogo parado.
func _effect_shots(out: String, tag: String) -> void:
	main.settings.debug = true
	for pair in [["latido", "p01", "act", "caramelo"], ["redemoinho", "p04", "act", "saci"],
			["splash", "", "splash", ""]]:
		var found := _find_event(pair[1], pair[2], pair[3])
		if found.is_empty():
			print("Sem evento para o efeito ", pair[0])
			continue
		main.play_level(found["index"])
		var board: Control = game.board
		_place(found["solution"])
		board.preview = {}
		board.resolving = true
		game._refresh()
		var ev: Dictionary = found["event"]
		Engine.time_scale = 0.0
		if pair[2] == "act":
			board.art_act(pair[3], ev["cell"], ev["cells"])
		else:
			var enemy: Dictionary = board.enemy(ev["id"])
			enemy["vis"] = Vector2(ev["pos"])
			board.art_effect("splash", Vector2(ev["pos"]))
		var k := 0
		for frac in [0.12, 0.45, 0.8]:
			k += 1
			for f in board.painter.effects:
				f["t"] = frac * board.art.effect_duration(f["id"])
			board.painter.punches = {}
			board.queue_redraw()
			await _frames(4)
			await _shot("%s/efeito_%s_%d_%s.png" % [out, pair[0], k, tag])
		Engine.time_scale = 1.0
		board.resolving = false
		board.art_clear()
		main.go_back()
	main.settings.debug = false


## Primeira fase (ou a `id`) cuja solução gera o evento `kind` (de `guardian`, se for `act`).
func _find_event(id: String, kind: String, guardian: String) -> Dictionary:
	for i in main.game_count:
		var lv: Dictionary = main.levels[i]
		if id != "" and lv["id"] != id:
			continue
		var sol: Array = Rules.solve(lv, 1)["example"]
		for ev in Rules.resolve(lv, sol, 1)["events"]:
			if ev["kind"] == kind and (kind != "act" or ev["guardian"] == guardian):
				return {"index": i, "solution": sol, "event": ev}
	return {}


func _unlock(id: String) -> void:
	if not main.profile.liberadas.has(id):
		main.profile.liberadas.append(id)


## P51 (CARTOES 9): a Início do perfil novo (`inicio.png`) e a do meio da Mata, com o Desafio feito,
## uma novidade e a Loja ligada (`inicio_meio.png`). O perfil do playtest volta ao que era.
func _home_shots(out: String) -> void:
	var p: Profile = main.profile
	var saved := [p.liberadas.duplicate(), p.stars.duplicate(), p.daily.duplicate(true), p.coins, p.hints,
		p.guardians.duplicate(true), main.today_override, main.news_path, main.clock_override]
	main.today_override = "2027-01-04"
	main.clock_override = 67680  # 18:48:00
	p.liberadas = ["p01", "c1-01"]
	p.stars = {}
	p.daily = {}
	p.coins = 0
	p.hints = 3
	main.open_home()
	await _frames(10)
	await _shot(out + "/inicio.png")
	var lv: Array = main.levels
	var ids: Array = []
	for i in range(10, 17):
		ids.append(str(lv[i]["id"]))
	p.liberadas = ["p01"] + ids
	p.stars = {"p01": 2}
	for i in range(0, 6):
		p.stars[ids[i]] = 3
	p.daily = {"2027-01-04": {"won": true, "stars": 2, "combo": 3, "text": "x"}}
	p.coins = 480
	p.guardians["saci"]["unlocked"] = true
	p.guardians["saci"]["stars"] = 3
	p.guardians["saci"]["fragments"] = 7
	p.guardians["iara"]["fragments"] = 3
	var f := FileAccess.open(NEWS_PATH, FileAccess.WRITE)
	f.store_string(JSON.stringify({"format": 1, "itens": [{"texto": "Nova Galeria de Guardiões: toque nas cartas!"}]}))
	f.close()
	main.news_path = NEWS_PATH
	main.home.set_msg("Você ganhou 1 energia. Toque em Modo Infinito para jogar.")
	HomeData.shop_override = 1
	main.open_home()
	await _frames(10)
	await _shot(out + "/inicio_meio.png")
	HomeData.shop_override = -1
	main.home.set_msg("")
	main.news_path = saved[7]
	main.today_override = saved[6]
	main.clock_override = saved[8]
	p.liberadas = saved[0]
	p.stars = saved[1]
	p.daily = saved[2]
	p.coins = saved[3]
	p.hints = saved[4]
	p.guardians = saved[5]


## Ids de `main.levels` de `from` até `to` (exclusivo).
func _ids(from: int, to: int) -> Array:
	var out: Array = []
	for i in range(from, mini(to, main.game_count)):
		out.append(str(main.levels[i]["id"]))
	return out


## Perfil sintético da trilha: `won` com `stars` estrelas, `open` só liberadas (sem estrela).
func _trail_profile(won: Array, open: Array, stars := 2) -> void:
	var p: Profile = main.profile
	p.liberadas = ["p01"]
	p.liberadas.append_array(won)
	p.liberadas.append_array(open)
	p.stars = {}
	for id in won:
		p.stars[id] = stars


func _trail_shot(out: String, name: String, tag: String) -> void:
	await _frames(8)
	main.advance_transition(1.0)  # o fade da troca de tela não entra na captura
	await _frames(2)
	await _shot("%s/%s_%s.png" % [out, name, tag])


## P52: a trilha em cada estado que a spec descreve. Os relógios da trilha ficam parados e são
## avançados à mão (`advance_trail`), para a captura sair sempre no mesmo quadro.
func _trail_shots(out: String, tag: String) -> void:
	var trail: Control = main.trail
	trail.set_process(false)
	var saved_min: Array = main.min_stars.duplicate()
	main.settings.debug = false
	# 01: perfil novo (token em c1-01, Treino no pé, resto bloqueado)
	_trail_profile([], ["c1-01"])
	main.open_trail()
	await _trail_shot(out, "01_comeco", tag)
	# 02: meio do capítulo (vencidas com 1 a 3 estrelas, atual, bloqueada, marco 5)
	_trail_profile(_ids(10, 16), ["c1-07"], 2)
	main.profile.stars["c1-02"] = 1
	main.profile.stars["c1-04"] = 3
	main.open_trail()
	await _trail_shot(out, "02_meio", tag)
	# 03: fim do capítulo (prova c1-20 e portal fechado)
	_trail_profile(_ids(10, 28), ["c1-19"], 2)
	main.open_trail("c1-20")
	await _trail_shot(out, "03_fim_do_capitulo", tag)
	# 04: portão (40 de 50 estrelas: o portal fica preso pela chave)
	main.min_stars = [0, 0, 50, 0]
	_trail_profile(_ids(10, 30), [], 2)
	main.open_trail()
	await _trail_shot(out, "04_portao_da_chave", tag)
	trail.press_portal(1)
	await _trail_shot(out, "05_portao_mensagem", tag)
	main.min_stars = saved_min.duplicate()
	# 06: nó bloqueado tocado (mensagem e tremida)
	_trail_profile(_ids(10, 16), ["c1-07"], 2)
	main.open_trail()
	trail.press_node("c1-12")
	trail.advance_trail(0.06)
	await _trail_shot(out, "06_no_bloqueado", tag)
	# 07-09: vitória nova em c1-07: o token anda até c1-08 (antes, no meio e depois)
	main.trail_walk_from = "c1-07"
	_trail_profile(_ids(10, 17), ["c1-08"], 2)
	main.open_trail()
	await _trail_shot(out, "07_caminhada_inicio", tag)
	trail.advance_trail(0.4)
	await _trail_shot(out, "08_caminhada_meio", tag)
	trail.advance_trail(0.45)
	await _trail_shot(out, "09_caminhada_fim", tag)
	# 10-13: transição entre capítulos (c1-20 vencida: o token passa pelo portal até c2-01)
	main.trail_walk_from = "c1-20"
	_trail_profile(_ids(10, 30), ["c2-01"], 1)
	main.open_trail()
	await _trail_shot(out, "10_transicao_inicio", tag)
	trail.advance_trail(0.6)
	await _trail_shot(out, "11_transicao_no_portal", tag)
	trail.advance_trail(0.6)
	trail.advance_trail(0.15)
	await _trail_shot(out, "12_transicao_chegada", tag)
	trail.advance_trail(0.3)
	await _trail_shot(out, "13_capitulo_novo_comeco", tag)
	# 14: "Fase atual" (o token está longe da vista)
	trail.scroll.scroll_vertical = 0
	await _trail_shot(out, "14_fase_atual_botao", tag)
	# 15: tudo vencido (fim da trilha; no lançamento, o portal "Em breve.")
	var all: Array = _ids(10, main.game_count)
	_trail_profile(all, [], 3)
	main.open_trail()
	await _trail_shot(out, "15_fim_da_trilha", tag)
	trail.set_process(true)
	print("PLAYTEST TRILHA: %s" % tag)


## Capturas das telas de menu e da tela Guardiões (antes e depois de evoluir o Caramelo).
func _screen_shots(out: String) -> void:
	await _home_shots(out)
	main.open_home()
	await _frames(10)
	await _shot(out + "/tela_inicio.png")
	main.open_chapters()
	await _frames(10)
	await _shot(out + "/tela_trilha.png")
	main.open_levels(0)
	await _frames(10)
	await _shot(out + "/tela_fases_treino.png")
	main.open_settings()
	await _frames(10)
	await _shot(out + "/tela_ajustes.png")
	main.play_level(main.chapter_range(1)[0])  # dica na primeira fase do cap1
	if main.current == "game":
		game.use_hint()
		await _frames(10)
		await _shot(out + "/tela_dica.png")
		print("Dica: ", game.msg_label.text)
		main.go_back()
	await _card_shot(out)
	main.open_guardians()
	await _frames(10)
	await _shot(out + "/guardioes_1.png")
	var scroll: ScrollContainer = main.guardians_screen.grid.get_parent()
	scroll.scroll_vertical = int(main.guardians_screen.grid.size.y)
	await _frames(10)
	await _shot(out + "/guardioes_1_fim.png")
	scroll.scroll_vertical = 0
	await _shot(out + "/guardioes_grade.png")
	main.guardians_screen.open_card("caramelo")  # CARTOES 8.9: carta grande do Caramelo
	await _frames(10)
	await _shot(out + "/guardioes_carta.png")
	main.guardians_screen.close_card()
	for i in 3:
		main.guardians_screen.evolve("caramelo")
	var blocked := ""
	for gid in main.Econ.visible_guardians():
		if not bool(main.profile.guardians[gid]["unlocked"]):
			blocked = gid
			break
	if blocked != "":
		main.guardians_screen.evolve(blocked)
	await _frames(10)
	await _shot(out + "/guardioes_2.png")
	print("Guardiões: ", main.guardians_screen.msg_label.text, " | ", main.guardians_screen.coins_label.text)
	main.go_back()
	main.set_mode("teste")  # tela só de consulta (PROGRESSAO §12)
	main.open_guardians()
	await _frames(10)
	await _shot(out + "/guardioes_3_teste.png")
	main.go_back()
	main.set_mode("progressao")


## CARTOES §4: fase com a maior mão do último capítulo, com o cartão mais longo selecionado.
func _card_shot(out: String) -> void:
	var r: Array = main.chapter_range(main.game_chapter_count() - 1)
	var best: int = r[0]
	for i in range(r[0], r[1]):
		if main.levels[i]["hand"].size() > main.levels[best]["hand"].size():
			best = i
	var debug: bool = main.settings.debug
	main.settings.debug = true
	main.play_level(best)
	var longest := ""
	var text := ""
	for gid in game.level["hand"]:
		game.select(gid)
		if game.card_label.text.length() > text.length():
			longest = gid
			text = game.card_label.text
	game.select(longest)
	await _frames(10)
	await _shot(out + "/tela_cartao.png")
	print("Cartão: ", game.card_label.text)
	main.go_back()
	main.settings.debug = debug


## Jogo completo: passa por todas as telas novas com a compra de teste ligada.
func _full_shots(out: String, tag: String) -> bool:
	var real: Callable = main.feature_check
	main.feature_check = func(f: String): return f == "compra_teste" or bool(real.call(f))
	main.today_override = "2026-12-30"
	var p: Profile = main.profile
	for i in main.game_count:
		if int(main.levels[i]["book"]) <= 1:
			p.stars[main.levels[i]["id"]] = 3
			p.ensure_open([main.levels[i]["id"]])
	p.coins = 640
	main.open_home()
	p.live.season_xp = 1240
	await _snap(out, tag, "01_inicio")
	main.open_missions()
	main.missions_screen.claim_gift()
	await _snap(out, tag, "02_missoes")
	main.open_guests()
	await _snap(out, tag, "03_convidados")
	main.open_shop()
	await _snap(out, tag, "04_loja")
	main.shop_screen.buttons["pacote_inicial"].pressed.emit()
	await _snap(out, tag, "05_porta_dos_responsaveis")
	_pass_gate()
	var ok: bool = p.live.owns("lenco_festa")
	await _snap(out, tag, "06_loja_comprado")
	main.shop_screen.show_tab("enfeites")
	main.shop_screen.buttons["moldura:moldura_festa"].pressed.emit()
	main.shop_screen.buttons["lenco:lenco_azul"].pressed.emit()
	main.shop_screen.buttons["vitoria:vitoria_confete"].pressed.emit()
	await _snap(out, tag, "07_enfeites")
	main.open_pass()
	await _snap(out, tag, "08_passe")
	main.pass_screen.buy_premium()
	_pass_gate()
	main.pass_screen.claim_all()
	ok = ok and p.live.has_premium() and (p.live.claimed["premium"] as Array).size() == 12
	await _snap(out, tag, "09_passe_premium")
	# passe inteiro: vitrine recebida, prêmio depois do 30 e a segunda temporada
	p.live.season_xp = 3450
	main.pass_screen.refresh()
	main.pass_screen.claim_all()
	ok = ok and p.live.wild == 110 + 6 + 10 and p.live.owns("pelo_varginha") and p.live.owns("borda_luzes")
	await _snap(out, tag, "09b_passe_completo")
	main.pass_screen.list.get_parent().scroll_vertical = 100000
	await _snap(out, tag, "09c_passe_depois_do_30")
	main.open_shop()
	main.shop_screen.show_tab("enfeites")
	main.shop_screen.buttons["pelo:pelo_varginha"].pressed.emit()
	main.shop_screen.buttons["borda:borda_luzes"].pressed.emit()
	await _snap(out, tag, "09d_enfeites_visuais")
	main.open_guardians()
	await _snap(out, tag, "10_guardioes")
	main.guardians_screen.open_card("caramelo")
	await _snap(out, tag, "10b_carta_caramelo")
	main.guardians_screen.wild_btn.pressed.emit()
	ok = ok and int(p.guardians["caramelo"]["fragments"]) >= 10
	await _snap(out, tag, "10c_carta_curingas")
	main.guardians_screen.close_card()
	main.guardians_screen.open_card("cuca")
	await _snap(out, tag, "11_carta_cuca")
	main.guardians_screen.open_card("boi_bumba")
	await _snap(out, tag, "12_carta_boi")
	main.guardians_screen.close_card()
	main.open_home()
	await _snap(out, tag, "13_inicio_enfeitado")
	main.settings.debug = true
	ok = await _play(_index_of("bb-2"), out, "_enfeites_" + tag) and ok
	return ok


## Responde certo à porta dos responsáveis, como um adulto faria.
func _pass_gate() -> void:
	var gate: Control = main.purchase_gate
	for d in str(gate.a * gate.b):
		gate.press(d)
	gate.confirm()


func _snap(out: String, tag: String, name: String) -> void:
	await _frames(8)
	await _shot("%s/%s_%s.png" % [out, name, tag])


func _clean() -> void:
	for f in [PROFILE_PATH, SETTINGS_PATH, NEWS_PATH]:
		if FileAccess.file_exists(f):
			DirAccess.remove_absolute(f)


## Sai sempre apagando perfil e ajustes isolados (vale também para "falha" e alvo inválido).
func _finish(code: int) -> void:
	Engine.time_scale = 1.0
	_clean()
	quit(code)


func _wrong_placement(lv: Dictionary, right: Dictionary) -> Dictionary:
	for y in 6:
		for x in 6:
			var c := Vector2i(x, y)
			if c != right["cell"] and Rules.placement_error(lv, [], right["type"], c) == "":
				var tentativa := {"type": right["type"], "cell": c, "dir": 0}
				if not Rules.resolve(lv, [tentativa], 1)["win"]:
					return tentativa
	return right


func _frames(n: int) -> void:
	for i in n:
		await process_frame


## Espera um quadro desenhado de fato antes de ler a textura (sem isso a captura pode
## sair com um quadro velho, como o p10 no meio da animação).
func _shot(path: String) -> void:
	await RenderingServer.frame_post_draw
	var img := view.get_texture().get_image()
	img.save_png(path)
	print("captura: ", path)
