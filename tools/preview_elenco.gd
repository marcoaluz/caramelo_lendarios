extends SceneTree
## Pré-visualização do elenco novo (só catálogo de arte, fora do gate): põe as 5 imagens
## paradas novas no tabuleiro pintado, lado a lado com Caramelo e um invasor, para comparar
## tamanho e pivô. Usa o mesmo desenho do jogo (BoardArt.draw_shadow/draw_actor).
## Uso: godot --path . --rendering-method gl_compatibility --script res://tools/preview_elenco.gd -- [pasta]
## Padrão da pasta: reports/elenco_novo. Salva novos_na_tela.png (720x1280) e so_os_5.png.

const BoardScript = preload("res://scripts/board.gd")
const BoardArt = preload("res://scripts/ui/board_art.gd")
const ArtCatalog = preload("res://scripts/ui/art_catalog.gd")
const SIZE := Vector2i(720, 1280)
const NEW_FIVE := ["et_varginha", "cuca", "caipora", "boi_bumba", "negrinho_pastoreiro"]
const NAMES := {
	"caramelo": "Caramelo", "lenhador": "Lenhador", "et_varginha": "ET de Varginha",
	"cuca": "Cuca", "caipora": "Caipora", "boi_bumba": "Boi-bumbá",
	"negrinho_pastoreiro": "Negrinho",
}


## Camada de cima: só chama de volta, para desenhar com o pincel do tabuleiro.
class Overlay extends Control:
	var painter_draw: Callable

	func _draw() -> void:
		if painter_draw.is_valid():
			painter_draw.call(self)


var _board: Control
var _viewport: SubViewport
var _overlay: Control


func _initialize() -> void:
	_run()


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	var out: String = args[0] if args.size() > 0 else "res://reports/elenco_novo"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(out))
	_mount()
	await _frames(4)
	var cat: RefCounted = _board.art
	for id in NEW_FIVE:
		if not cat.has_art(id):
			push_error("sem arte no catálogo: " + id)
			quit(1)
			return
	_overlay.painter_draw = _draw_compare
	_overlay.queue_redraw()
	await _frames(3)
	await _shot(out + "/novos_na_tela.png")
	_overlay.painter_draw = _draw_five
	_overlay.queue_redraw()
	await _frames(3)
	await _shot(out + "/so_os_5.png")
	quit(0)


func _mount() -> void:
	_viewport = SubViewport.new()
	_viewport.size = SIZE
	_viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(_viewport)
	var cat: RefCounted = ArtCatalog.load_from()
	var back := TextureRect.new()
	back.texture = load(cat.background_path())
	back.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	back.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	back.modulate = Color(0.5, 0.5, 0.52)
	back.size = Vector2(SIZE)
	_viewport.add_child(back)
	_board = BoardScript.new()
	_board.position = Vector2(0, 280)
	_board.size = Vector2(720, 720)
	_viewport.add_child(_board)
	var rows := []
	for i in 6:
		rows.append("......")
	_board.set_level({"name": "previa", "map": rows, "enemies": [], "hand": [], "par": 1, "period": "dia"})
	_overlay = Overlay.new()
	_overlay.position = _board.position
	_overlay.size = _board.size
	_viewport.add_child(_overlay)


func _frames(n: int) -> void:
	for i in n:
		await process_frame


func _shot(path: String) -> void:
	await RenderingServer.frame_post_draw
	_viewport.get_texture().get_image().save_png(path)
	print("captura: ", path)


func _label(ci: CanvasItem, text: String, at: Vector2, size: int) -> void:
	var font := ThemeDB.fallback_font
	ci.draw_string_outline(font, at, text, HORIZONTAL_ALIGNMENT_CENTER, 110.0, size, 6, Color(0, 0, 0, 0.9))
	ci.draw_string(font, at, text, HORIZONTAL_ALIGNMENT_CENTER, 110.0, size, Color.WHITE)


func _actor(ci: CanvasItem, id: String, feet: Vector2, cs: float, enemy: bool) -> void:
	var painter: RefCounted = _board.painter
	painter.draw_shadow(ci, id, feet, cs, 1.0)
	painter.draw_actor(ci, id, feet, cs, {"flip": ArtCatalog.flip_h(enemy, 0), "alpha": 1.0})


## Quadro 1: Caramelo + os 5 numa fileira (casas do jogo) e um invasor logo abaixo.
func _draw_compare(ci: CanvasItem) -> void:
	var cs: float = _board.cell_size()
	var o: Vector2 = _board.origin()
	var ids: Array = ["caramelo"] + NEW_FIVE
	for k in ids.size():
		var feet: Vector2 = _board._feet(Vector2(k, 1), o, cs)
		_actor(ci, ids[k], feet, cs, false)
		_label(ci, NAMES[ids[k]], feet - Vector2(55, -cs * 0.2), 15)
	var feet2: Vector2 = _board._feet(Vector2(0, 3), o, cs)
	_actor(ci, "lenhador", feet2, cs, true)
	_label(ci, NAMES["lenhador"], feet2 - Vector2(55, -cs * 0.2), 15)


## Quadro 2: só os 5, ampliados (1,6 casa por peça), 3 + 2.
func _draw_five(ci: CanvasItem) -> void:
	var cs: float = _board.cell_size()
	var o: Vector2 = _board.origin()
	for k in NEW_FIVE.size():
		var col := k % 3
		var row := k / 3
		var feet: Vector2 = o + Vector2(1.0 + col * 2.0, 2.4 + row * 2.8) * cs
		_actor(ci, NEW_FIVE[k], feet, cs * 1.6, false)
		_label(ci, NAMES[NEW_FIVE[k]], feet + Vector2(-55, cs * 0.3), 15)
