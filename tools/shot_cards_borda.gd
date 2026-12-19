extends SceneTree
## Captura só a carta (sem a interface da prévia) de todos os guardiões montados, em Bronze e
## Ultimate, uma imagem por guardião e categoria. Precisa de janela; fora do gate.
## Uso: godot --path . --rendering-method gl_compatibility --script res://tools/shot_cards_borda.gd -- [pasta]
## Padrão da pasta: res://reports/tmp18/borda_antes. Nome: <id>_<categoria>.png

const Styles = preload("res://scripts/ui/guardian_card_styles.gd")
const Guardians = preload("res://scripts/ui/guardian_card_guardians.gd")
const CardScene = preload("res://scenes/ui/guardian_card.tscn")
const SIZE := Vector2i(800, 900)
const CATEGORIES := [0, 4]  # Bronze e Ultimate


func _initialize() -> void:
	_run()


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	var out: String = args[0] if args.size() > 0 else "res://reports/tmp18/borda_antes"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(out))
	var viewport := SubViewport.new()
	viewport.size = SIZE
	viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(viewport)
	var back := ColorRect.new()
	back.color = Color(0.09, 0.12, 0.10)
	back.size = SIZE
	viewport.add_child(back)
	await process_frame
	for id in Guardians.TABLE.keys():
		for category in CATEGORIES:
			var card: Control = CardScene.instantiate()
			viewport.add_child(card)
			card.set_card({"guardian": id, "category": category, "stars": category + 1})
			card.size = Vector2(560, 756)
			card.position = Vector2(120, 70)
			card.follow_pointer = false
			card.tilt = Vector2.ZERO
			await create_timer(0.35).timeout
			await RenderingServer.frame_post_draw
			var path := "%s/%s_%s.png" % [out, id, String(Styles.NAMES[category]).to_lower()]
			if viewport.get_texture().get_image().save_png(path) != OK:
				push_error("falhou ao salvar " + path)
				quit(1)
				return
			card.queue_free()
			await process_frame
	print("salvo em ", out)
	quit(0)
