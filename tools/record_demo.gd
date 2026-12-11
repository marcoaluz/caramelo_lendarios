extends SceneTree
## P37: vídeo curto de um capítulo para aprovar as animações (Movie Maker do Godot).
## Abre a tela Jogo real (arte ligada, velocidade 1×, sem pular), joga em sequência algumas
## fases do capítulo com o exemplo de data/hint_examples.json (o mesmo da Dica), mostra o
## Resultado por ~1 s e passa à próxima. Para de abrir fases depois de START_LIMIT s e sai
## sozinho com quit(); HARD_LIMIT s é o teto absoluto.
## Uso: bash tools/godot.sh video <cap1|cap2|cap3> <arquivo.avi> [pasta_quadros]
##   (o wrapper roda COM janela: --write-movie <arquivo> --fixed-fps 30 --resolution 720x1280).
## Se [pasta_quadros] vier, salva PNGs da janela em 5 s, 15 s e 25 s (quadro_05s.png ...).
## O tempo é contado em quadros (com --fixed-fps 30, 30 quadros = 1 s de vídeo).
## Perfil e ajustes isolados (user://video_*.cfg, apagados no começo e no fim).

const HintExamples = preload("res://scripts/ui/hint_examples.gd")
const UiDriver = preload("res://tools/ui_driver.gd")
const PROFILE_PATH := "user://video_perfil.cfg"
const SETTINGS_PATH := "user://video_ajustes.cfg"
const LEGACY_PATH := "user://video_sem_legado.cfg"  # nunca existe: sem migração
const FPS := 30
const START_LIMIT := 27.0   # segundos: depois disso não abre fase nova
const HARD_LIMIT := 40.0    # segundos: teto absoluto
const RESULT_HOLD := 1.2    # segundos com o Resultado na tela
const PHASES := 6           # fases espalhadas pelo capítulo
const SHOT_SECONDS := [5, 15, 25]

var main: Control
var game: Control
var frame := 0
var shots_dir := ""
var done := false


func _initialize() -> void:
	_run()


func _process(_delta: float) -> bool:
	frame += 1
	var sec := float(frame) / FPS
	if shots_dir != "" and frame % FPS == 0 and SHOT_SECONDS.has(int(sec)):
		_shot("%s/quadro_%02ds.png" % [shots_dir, int(sec)])
	if sec >= HARD_LIMIT and not done:
		print("VIDEO: teto de %.0f s atingido." % HARD_LIMIT)
		_finish(1)
	return false


func _run() -> void:
	var args: Array = Array(OS.get_cmdline_user_args())
	var alvo: String = args[0] if args.size() > 0 else "cap1"
	if args.size() > 1:
		shots_dir = str(args[1])
		DirAccess.make_dir_recursive_absolute(shots_dir)
	if not (alvo.begins_with("cap") and alvo.substr(3).is_valid_int()):
		print("Alvo inválido (use cap1, cap2 ou cap3): ", alvo)
		_finish(2)
		return
	_clean()
	main = load("res://scenes/main.tscn").instantiate()
	main.profile_path = PROFILE_PATH
	main.legacy_path = LEGACY_PATH
	main.settings_path = SETTINGS_PATH
	root.add_child(main)
	await _frames(2)
	game = main.game
	main.settings.arte = true
	main.settings.speed = 1
	main.settings.debug = true  # libera as fases do capítulo sem jogar as anteriores
	main.apply_art()
	var book := int(alvo.substr(3))
	if book < 0 or book >= main.game_chapter_count():
		print("Capítulo não existe: ", alvo)
		_finish(2)
		return
	var played := 0
	for i in _pick(book):
		if _seconds() >= START_LIMIT:
			break
		if await _play(i):
			played += 1
	print("VIDEO: %s, %d fases, %.1f s (%d quadros)" % [alvo, played, _seconds(), frame])
	_finish(0 if played > 0 else 1)


## PHASES fases espalhadas pelo capítulo (da 2ª em diante, para ter mais guardiões).
func _pick(book: int) -> Array:
	var r: Array = main.chapter_range(book)
	var first: int = r[0]
	var n: int = int(r[1]) - first
	var out: Array = []
	for k in PHASES:
		var idx: int = first + 1 + int(float(k) * float(n - 2) / float(PHASES - 1))
		if not out.has(idx):
			out.append(idx)
	return out


func _play(i: int) -> bool:
	var lv: Dictionary = main.levels[i]
	var id: String = lv["id"]
	var examples: Dictionary = HintExamples.load_all()
	if not examples.has(id):
		print("Sem exemplo para ", id)
		return false
	main.open_levels(int(lv["book"]))
	main.play_level(i)
	if main.current != "game":
		print("Fase %s não abriu." % id)
		return false
	game.speed = 1
	await _frames(12)
	var sol: Array = examples[id]
	UiDriver.place(game, sol)
	await _frames(15)
	game.resolve()
	while game.busy:
		await process_frame
	await _frames(int(RESULT_HOLD * FPS))
	print("Fase %s: %s (%.1f s)" % [id, game.overlay_title.text, _seconds()])
	return true


func _seconds() -> float:
	return float(frame) / FPS


func _shot(path: String) -> void:
	await RenderingServer.frame_post_draw
	var img := root.get_texture().get_image()
	img.save_png(path)
	print("captura: %s (%dx%d)" % [path, img.get_width(), img.get_height()])


func _clean() -> void:
	for f in [PROFILE_PATH, SETTINGS_PATH, "user://video_ajustes_telemetria.cfg"]:
		if FileAccess.file_exists(f):
			DirAccess.remove_absolute(f)


func _finish(code: int) -> void:
	done = true
	_clean()
	quit(code)


func _frames(n: int) -> void:
	for i in n:
		await process_frame
