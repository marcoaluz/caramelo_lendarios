extends SceneTree
## Captura a prévia das cartas nas 5 categorias (precisa de janela; fora do gate).
## Uso: godot --path . --rendering-method gl_compatibility --script res://tools/shot_cards.gd -- [pasta]
## Padrão da pasta: res://reports/shots/cartas (Caramelo); os demais em <pasta>/<id>.

const PREVIEW := "res://scenes/preview/card_preview.tscn"
const Styles = preload("res://scripts/ui/guardian_card_styles.gd")
const Guardians = preload("res://scripts/ui/guardian_card_guardians.gd")
const SIZE := Vector2i(720, 1280)


func _initialize() -> void:
	_run()


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	var out: String = args[0] if args.size() > 0 else "res://reports/shots/cartas"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(out))
	var viewport := SubViewport.new()
	viewport.size = SIZE
	viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(viewport)
	var preview: Control = load(PREVIEW).instantiate()
	viewport.add_child(preview)
	await process_frame
	for id in Guardians.TABLE:
		var folder: String = out if id == "caramelo" else out.path_join(id)
		DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(folder))
		preview.show_guardian(id)
		for i in Styles.NAMES.size():
			preview.show_category(i)
			preview.card.follow_pointer = false
			preview.card.tilt = Vector2.ZERO
			await create_timer(0.8).timeout
			await RenderingServer.frame_post_draw
			var path := "%s/%d_%s.png" % [folder, i + 1, String(Styles.NAMES[i]).to_lower()]
			var error := viewport.get_texture().get_image().save_png(path)
			if error != OK:
				push_error("falhou ao salvar " + path)
				quit(1)
				return
			print("salvo: ", path)
	quit(0)
