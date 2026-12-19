extends SceneTree
## Captura a carta do ET de Varginha nos 5 estilos (Bronze..Ultimate) sem tocar na Galeria do jogo
## (o ET fica fora de GUARDIAN_ORDER). Precisa de janela; fora do gate.
## Uso: godot --path . --rendering-method gl_compatibility --script res://tools/shot_card_et.gd -- [pasta]
## Padrão da pasta: res://reports/shots/cartas_et

const PREVIEW := "res://scenes/preview/card_preview.tscn"
const Styles = preload("res://scripts/ui/guardian_card_styles.gd")
const SIZE := Vector2i(2100, 1280)


func _initialize() -> void:
	_run()


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	var out: String = args[0] if args.size() > 0 else "res://reports/shots/cartas_et"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(out))
	var viewport := SubViewport.new()
	viewport.size = SIZE
	viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(viewport)
	var preview: Control = load(PREVIEW).instantiate()
	viewport.add_child(preview)
	await process_frame
	preview.show_guardian("et_varginha")
	for i in Styles.NAMES.size():
		preview.show_category(i)
		preview.card.follow_pointer = false
		preview.card.tilt = Vector2.ZERO
		var path := "%s/%d_%s.png" % [out, i + 1, String(Styles.NAMES[i]).to_lower()]
		await create_timer(0.8).timeout
		await RenderingServer.frame_post_draw
		if viewport.get_texture().get_image().save_png(path) != OK:
			push_error("falhou ao salvar " + path)
			quit(1)
			return
		print("salvo: ", path)
	quit(0)
