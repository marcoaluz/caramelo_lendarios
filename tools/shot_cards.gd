extends SceneTree
## Captura a prévia das cartas nas 5 categorias (precisa de janela; fora do gate): os três com
## arte, dois sem arte (fallback), uma carta inclinada e as miniaturas dos 12.
## Uso: godot --path . --rendering-method gl_compatibility --script res://tools/shot_cards.gd -- [pasta]
## Padrão da pasta: res://reports/shots/cartas (Caramelo); os demais em <pasta>/<id>.

const PREVIEW := "res://scenes/preview/card_preview.tscn"
const Styles = preload("res://scripts/ui/guardian_card_styles.gd")
const Guardians = preload("res://scripts/ui/guardian_card_guardians.gd")
const CardScene = preload("res://scenes/ui/guardian_card.tscn")
const Econ = preload("res://scripts/progress/economy.gd")
const NO_ART := ["boto", "lobisomem"]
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
	for id in Guardians.TABLE.keys() + NO_ART:
		var folder: String = out if id == "caramelo" else out.path_join(id)
		DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(folder))
		preview.show_guardian(id)
		for i in Styles.NAMES.size():
			preview.show_category(i)
			preview.card.follow_pointer = false
			preview.card.tilt = Vector2.ZERO
			var path := "%s/%d_%s.png" % [folder, i + 1, String(Styles.NAMES[i]).to_lower()]
			if not await _save(viewport, path):
				return
	preview.show_guardian("caramelo")
	preview.show_category(Styles.Category.OURO)
	preview.card.follow_pointer = false
	preview.card.tilt = Vector2(1.0, 0.6)
	if not await _save(viewport, out.path_join("inclinada.png")):
		return
	preview.queue_free()
	_show_miniatures(viewport)
	if not await _save(viewport, out.path_join("miniaturas.png")):
		return
	quit(0)


func _save(viewport: SubViewport, path: String) -> bool:
	await create_timer(0.8).timeout
	await RenderingServer.frame_post_draw
	if viewport.get_texture().get_image().save_png(path) != OK:
		push_error("falhou ao salvar " + path)
		quit(1)
		return false
	print("salvo: ", path)
	return true


func _show_miniatures(viewport: SubViewport) -> void:
	var back := ColorRect.new()
	back.color = Color(0.09, 0.12, 0.10)
	back.size = SIZE
	viewport.add_child(back)
	for i in Econ.GUARDIAN_ORDER.size():
		var card: Control = CardScene.instantiate()
		card.miniature = true
		viewport.add_child(card)
		card.set_card({"guardian": Econ.GUARDIAN_ORDER[i], "stars": i % 5 + 1})
		card.size = Vector2(220, 297)
		card.position = Vector2(15 + (i % 3) * 235, 25 + (i / 3) * 312)
