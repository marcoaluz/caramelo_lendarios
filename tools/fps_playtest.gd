extends SceneTree
## P20 tarefa 3 — FPS médio num playtest curto pela interface real (sem capturas).
## Monta a tela num SubViewport do tamanho pedido (padrão 720x1280, mesmo esticamento do
## tools/playtest.gd), joga as fases do alvo com a solução do solucionador e mede os quadros
## durante cada resolução animada (do Resolver até o fim da animação) e na sessão inteira.
## FPS médio = quadros / tempo de parede; "pior quadro" = maior intervalo entre dois quadros.
## Uso: bash tools/godot.sh fps [cap1|cap0..cap3|<id>] [tamanho LxA] [--sem-vsync]
##   --sem-vsync desliga o V-Sync da janela (mostra a folga acima da taxa do monitor).
## Perfil e ajustes isolados (user://fps_*.cfg, apagados no começo e no fim): nunca toca em
## user://perfil.cfg nem nos arquivos do tools/playtest.gd.

const Rules = preload("res://scripts/rules.gd")
const UiDriver = preload("res://tools/ui_driver.gd")
const PROFILE_PATH := "user://fps_perfil.cfg"
const SETTINGS_PATH := "user://fps_ajustes.cfg"
const LEGACY_PATH := "user://fps_sem_legado.cfg"  # nunca existe: sem migração
const BASE := Vector2i(720, 1280)

var main: Control
var game: Control
var view: SubViewport
var _last_us := 0
var _worst_us := 0


func _initialize() -> void:
	_run()


func _run() -> void:
	var args: Array = Array(OS.get_cmdline_user_args())
	var vsync := true
	if args.has("--sem-vsync"):
		vsync = false
		args.erase("--sem-vsync")
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	var px := BASE
	var k := args.find("tamanho")
	if k >= 0 and k + 1 < args.size():
		var parts: PackedStringArray = str(args[k + 1]).split("x")
		if parts.size() == 2 and parts[0].is_valid_int() and parts[1].is_valid_int():
			px = Vector2i(int(parts[0]), int(parts[1]))
		args.remove_at(k + 1)
		args.remove_at(k)
	var alvo: String = args[0] if args.size() > 0 else "cap1"
	_clean()
	_mount(px)
	await _frames(2)
	game = main.game
	main.settings.debug = true  # libera as fases do alvo sem jogar as anteriores
	var lista := _targets(alvo)
	if lista.is_empty():
		print("Alvo não encontrado: ", alvo)
		_finish(2)
		return
	var anim_frames := 0
	var anim_us := 0
	var worst_level_fps := INF
	var worst_level := ""
	var wins := 0
	var t_session := Time.get_ticks_usec()
	var f_session := Engine.get_process_frames()
	_worst_us = 0
	for i in lista:
		var lv: Dictionary = main.levels[i]
		main.open_levels(int(lv["book"]))
		main.play_level(i)
		await _frames(5)
		UiDriver.place(game, Rules.solve(lv, 1)["example"])
		await _frames(5)
		var f0 := Engine.get_process_frames()
		var t0 := Time.get_ticks_usec()
		_last_us = t0
		game.resolve()
		while game.busy:
			await process_frame
			var now := Time.get_ticks_usec()
			_worst_us = maxi(_worst_us, now - _last_us)
			_last_us = now
		var frames := Engine.get_process_frames() - f0
		var us := Time.get_ticks_usec() - t0
		anim_frames += frames
		anim_us += us
		var fps := float(frames) / maxf(0.000001, float(us) / 1e6)
		if fps < worst_level_fps:
			worst_level_fps = fps
			worst_level = str(lv["id"])
		if game.overlay_title.text.contains("★"):
			wins += 1
		print("Fase %s: %d quadros em %.2f s = %.1f FPS" % [lv["id"], frames, float(us) / 1e6, fps])
		await _frames(5)
		main.go_back()
	var s_frames := Engine.get_process_frames() - f_session
	var s_us := Time.get_ticks_usec() - t_session
	print("")
	print("| Item | Valor |")
	print("| --- | --- |")
	print("| Alvo | %s (%d fases, %d vitórias) |" % [alvo, lista.size(), wins])
	print("| Tela | %dx%d px, %s, V-Sync %s |" % [px.x, px.y, RenderingServer.get_current_rendering_method(), "ligado" if vsync else "desligado"])
	print("| FPS médio nas resoluções | %.1f (%d quadros em %.1f s) |" % [
		float(anim_frames) / maxf(0.000001, float(anim_us) / 1e6), anim_frames, float(anim_us) / 1e6])
	print("| FPS médio da sessão | %.1f (%d quadros em %.1f s) |" % [
		float(s_frames) / maxf(0.000001, float(s_us) / 1e6), s_frames, float(s_us) / 1e6])
	print("| Fase com menor FPS médio | %s (%.1f) |" % [worst_level, worst_level_fps])
	print("| Pior quadro nas resoluções | %.1f ms |" % (float(_worst_us) / 1000.0))
	print("FPS: %s" % ("OK" if wins == lista.size() else "FALHOU (fase não venceu)"))
	_finish(0 if wins == lista.size() else 1)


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


func _targets(alvo: String) -> Array:
	if alvo.begins_with("cap") and alvo.substr(3).is_valid_int():
		var b := int(alvo.substr(3))
		if b >= 0 and b < main.game_chapter_count():
			var r: Array = main.chapter_range(b)
			return range(r[0], r[1])
		return []
	for i in main.levels.size():
		if main.levels[i]["id"] == alvo:
			return [i]
	return []


func _clean() -> void:
	for f in [PROFILE_PATH, SETTINGS_PATH]:
		if FileAccess.file_exists(f):
			DirAccess.remove_absolute(f)


func _finish(code: int) -> void:
	Engine.time_scale = 1.0
	_clean()
	quit(code)


func _frames(n: int) -> void:
	for i in n:
		await process_frame
