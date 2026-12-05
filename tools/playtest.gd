extends SceneTree
## Playtest automático pela interface real: posiciona a solução do solucionador,
## aperta Resolver e salva 3 capturas por fase.
## Uso: godot --path . --rendering-method gl_compatibility --script res://tools/playtest.gd -- <id|número|all> <pasta> [falha]
## <alvo>: id (p05, c1-05, sandbox), número, "cap0" … "cap3" (fases do capítulo) ou "all" (cap0 + sandbox).
## "falha" posiciona errado de propósito para testar a tela de derrota.

const Rules = preload("res://scripts/rules.gd")

var main: Control


func _initialize() -> void:
	_run()


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	var alvo: String = args[0] if args.size() > 0 else "p01"
	var out: String = args[1] if args.size() > 1 else "user://"
	var tag: String = args[2] if args.size() > 2 else ""
	DirAccess.make_dir_recursive_absolute(out)
	main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	await process_frame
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
	main.unlocked = main.levels.size() - 1
	var lista := []
	if alvo == "all":
		lista = range(ranges[0][1]) + range(n_game, main.levels.size())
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
	print("PLAYTEST: %d fases, %d falhas" % [lista.size(), falhas])
	quit(0 if falhas == 0 else 1)


func _play(lvl: int, out: String, tag: String) -> bool:
	main._hide_overlay()
	main._load_level(lvl)
	await _frames(5)
	var sol: Array = Rules.solve(main.levels[lvl], 1)["example"]
	if tag == "falha":
		sol = [_wrong_placement(main.levels[lvl], sol[0])]
	for p in sol:
		main._select(p["type"])
		main._on_cell_tapped(p["cell"])
		var guard := 0
		while _directional(p["type"]) and main.board.placements[main._placement_index(p["type"])]["dir"] != p["dir"] and guard < 4:
			main._select(p["type"])
			main._on_cell_tapped(p["cell"])
			guard += 1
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


## Índice na lista do jogo a partir de id (`p05`), número ("5") ou caminho.
func _index_of(alvo: String) -> int:
	var lv: Dictionary = LevelLoader.load_file(alvo)
	for i in main.levels.size():
		if lv.get("id", "") == main.levels[i]["id"]:
			return i
	print("Fase não encontrada no jogo: ", alvo)
	quit(2)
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
