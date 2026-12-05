extends SceneTree
## Playtest automático pela interface real: posiciona a solução do solucionador,
## aperta Resolver e salva 3 capturas por fase.
## Uso: godot --path . --rendering-method gl_compatibility --script res://tools/playtest.gd -- <id|número|all> <pasta> [falha]
## <alvo>: id (p05, c1-05, sandbox), número, "cap0" … "cap3" (fases do capítulo) ou "all" (todas as fases do jogo + sandbox).
## "falha" posiciona errado de propósito para testar a tela de derrota.
## `daily <AAAA-MM-DD> <pasta>` (P18): abre o Desafio do Dia dessa data, joga a solução do
## solucionador em Poder 1, captura o resultado e depois o painel "já jogado" (sem jogada nova).
## Joga no modo Progressão com um perfil isolado (PROFILE_PATH, apagado no começo): nunca
## toca no user://perfil.cfg real. No fim captura a tela Guardiões (guardioes_1/2.png).

const Rules = preload("res://scripts/rules.gd")
const PROFILE_PATH := "user://playtest_perfil.cfg"
const LEGACY_PATH := "user://playtest_sem_legado.cfg"  # nunca existe: sem migração

var main: Control


func _initialize() -> void:
	_run()


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	var alvo: String = args[0] if args.size() > 0 else "p01"
	var out: String = args[1] if args.size() > 1 else "user://"
	var tag: String = args[2] if args.size() > 2 else ""
	DirAccess.make_dir_recursive_absolute(out)
	if FileAccess.file_exists(PROFILE_PATH):
		DirAccess.remove_absolute(PROFILE_PATH)
	main = load("res://scenes/main.tscn").instantiate()
	main.profile_path = PROFILE_PATH
	main.legacy_path = LEGACY_PATH
	root.add_child(main)
	await process_frame
	if alvo == "daily":
		var dia: String = args[1] if args.size() > 1 else "2027-01-04"
		var pasta: String = args[2] if args.size() > 2 else "user://"
		DirAccess.make_dir_recursive_absolute(pasta)
		var ok := await _play_daily(dia, pasta)
		print("PLAYTEST DESAFIO: %s" % ("OK" if ok else "FALHOU"))
		_finish(0 if ok else 1)
		return
	# o jogo já carrega os capítulos de GAME_CHAPTERS; o playtest acrescenta só o sandbox ao fim
	var ranges: Array = []  # faixa [início, fim) de cada capítulo em main.levels
	var start := 0
	for b in LevelLoader.GAME_CHAPTERS.size():
		var end := start
		while end < main.levels.size() and int(main.levels[end]["book"]) == b:
			end += 1
		ranges.append([start, end])
		start = end
	var n_game: int = main.levels.size()
	for lv in LevelLoader.valid_only(LevelLoader.load_chapter("res://data/levels/sandbox")):
		lv["book"] = 0
		lv["number"] = main.levels.size() - n_game + 1
		main.levels.append(lv)
	var lista := []
	if alvo == "all":
		lista = range(main.levels.size())  # as fases do jogo + o sandbox
	elif alvo.begins_with("cap") and alvo.substr(3).is_valid_int() and int(alvo.substr(3)) >= 0 and int(alvo.substr(3)) < ranges.size():
		lista = range(ranges[int(alvo.substr(3))][0], ranges[int(alvo.substr(3))][1])
	else:
		lista = [_index_of(alvo)]
	var falhas := 0
	for lvl in lista:
		var esperado_vitoria := tag != "falha"
		var venceu := await _play(lvl, out, tag)
		if venceu != esperado_vitoria:
			falhas += 1
			print("FALHOU playtest fase %d (vitória=%s, esperado=%s)" % [lvl + 1, venceu, esperado_vitoria])
	if tag != "falha":
		await _guardians_shots(out)
	print("PLAYTEST: %d fases, %d falhas" % [lista.size(), falhas])
	_finish(0 if falhas == 0 else 1)


func _play(lvl: int, out: String, tag: String) -> bool:
	main._hide_overlay()
	main._load_level(lvl)
	await _frames(5)
	var sol: Array = Rules.solve(main.levels[lvl], 1)["example"]
	if tag == "falha":
		sol = [_wrong_placement(main.levels[lvl], sol[0])]
	_place(sol)
	await _frames(10)
	_shot(out + "/fase%02d%s_1_posicionado.png" % [lvl + 1, tag])
	main._on_resolve()
	await create_timer(1.3).timeout
	_shot(out + "/fase%02d%s_2_resolvendo.png" % [lvl + 1, tag])
	while main.busy:
		await process_frame
	await _frames(10)
	_shot(out + "/fase%02d%s_3_resultado.png" % [lvl + 1, tag])
	var titulo: String = main.overlay_title.text
	print("Fase %d — Vitória: %s | %s" % [lvl + 1, titulo, main.overlay_text.text.replace("\n", " / ")])
	return titulo.contains("★")


## Posiciona pela interface (toques), girando os direcionais até a direção certa.
func _place(sol: Array) -> void:
	for p in sol:
		main._select(p["type"])
		main._on_cell_tapped(p["cell"])
		var guard := 0
		while _directional(p["type"]) and main.board.placements[main._placement_index(p["type"])]["dir"] != p["dir"] and guard < 4:
			main._select(p["type"])
			main._on_cell_tapped(p["cell"])
			guard += 1


## Desafio do Dia (DESAFIO §7): abre, joga, captura o resultado e o painel "já jogado".
func _play_daily(dia: String, out: String) -> bool:
	main.today_override = dia
	main._open_daily()
	if not main.daily_mode:
		print("Desafio não abriu: ", main.msg_label.text)
		return false
	await _frames(10)
	_shot(out + "/desafio_1_aberto.png")
	_place(Rules.solve(main.level, 1)["example"])
	await _frames(10)
	main._on_resolve()
	while main.busy:
		await process_frame
	await _frames(10)
	_shot(out + "/desafio_2_resultado.png")
	var venceu: bool = main.overlay_title.text.contains("★")
	print("Desafio %s — %s | %s" % [dia, main.overlay_title.text, main.overlay_text.text.replace("\n", " / ")])
	main._copy_daily()
	print("Texto copiado:\n", main.profile.daily[dia]["text"])
	main._leave_daily()
	await _frames(5)
	main._open_daily()  # já jogado: só o painel com o resultado guardado
	await _frames(10)
	_shot(out + "/desafio_3_ja_jogado.png")
	var painel_ok: bool = main.overlay.visible and not main.daily_mode and main.overlay_title.text.contains("já jogado")
	print("Painel: ", main.overlay_title.text)
	return venceu and painel_ok


## Índice na lista do jogo a partir de id (`p05`), número ("5") ou caminho.
## Tela Guardiões antes e depois de evoluir o Caramelo (e tentar o primeiro bloqueado).
func _guardians_shots(out: String) -> void:
	main._hide_overlay()
	main._open_guardians()
	await _frames(10)
	_shot(out + "/guardioes_1.png")
	for i in 3:
		main.guardians_screen.evolve("caramelo")
	var blocked := ""
	for gid in main.Econ.GUARDIAN_ORDER:
		if not bool(main.profile.guardians[gid]["unlocked"]):
			blocked = gid
			break
	if blocked != "":
		main.guardians_screen.evolve(blocked)
	await _frames(10)
	_shot(out + "/guardioes_2.png")
	print("Guardiões: ", main.guardians_screen.msg_label.text, " | ", main.guardians_screen.coins_label.text)
	main._close_guardians()
	main._set_mode("teste")  # tela só de consulta (PROGRESSAO §12)
	main._open_guardians()
	await _frames(10)
	_shot(out + "/guardioes_3_teste.png")
	main._close_guardians()
	main._set_mode("progressao")
	if FileAccess.file_exists(PROFILE_PATH):
		DirAccess.remove_absolute(PROFILE_PATH)


## Sai sempre apagando o perfil isolado (vale também para "falha" e alvo inválido).
func _finish(code: int) -> void:
	if FileAccess.file_exists(PROFILE_PATH):
		DirAccess.remove_absolute(PROFILE_PATH)
	quit(code)


func _index_of(alvo: String) -> int:
	var lv: Dictionary = LevelLoader.load_file(alvo)
	for i in main.levels.size():
		if lv.get("id", "") == main.levels[i]["id"]:
			return i
	print("Fase não encontrada no jogo: ", alvo)
	_finish(2)
	return 0


func _directional(t: String) -> bool:
	return t in ["caramelo", "curupira", "batatao", "mula"]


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


func _shot(path: String) -> void:
	var img := root.get_texture().get_image()
	img.save_png(path)
	print("captura: ", path)
