extends SceneTree
## Prepara o que a carta de guardião media no aparelho (e travava a Galeria): a máscara do arco de
## cada moldura (`<moldura>_janela.png`) e o retângulo visível de cada pose (data/cartas_medidas.json).
## Uso: bash tools/godot.sh cartas          grava (rode `import` depois)
##      bash tools/godot.sh cartas --check  só confere; código 1 se algo está velho ou faltando
## Rodar sempre que uma moldura ou pose de data/cartas.json mudar.

const Card = preload("res://scripts/ui/guardian_card.gd")
const Data = preload("res://scripts/ui/guardian_card_data.gd")
const Table = preload("res://scripts/ui/guardian_card_guardians.gd")


func _initialize() -> void:
	var check := OS.get_cmdline_user_args().has("--check")
	var bad: Array = []
	var rects := {}
	for gid: String in Table.TABLE:
		var layers := Data.resolve_layers(gid, Data.entry_of(gid))
		var alpha := int(Table.geometry(gid)["pose_alpha"])
		for key in ["pose_carta", "pose_ultimate"]:
			var pose := str(layers[key])
			if pose != "":
				var r := Card.compute_used_rect(_source(pose), alpha)
				rects["%s:%d" % [pose, alpha]] = [int(r.position.x), int(r.position.y), int(r.size.x), int(r.size.y)]
		var frame := str(layers["moldura"])
		if frame != "":
			_mask(frame, check, bad)
	var text := JSON.stringify({"format": 1, "rects": rects}, "\t", true) + "\n"
	if FileAccess.get_file_as_string(Data.RECTS_PATH) != text:
		bad.append(Data.RECTS_PATH)
		if not check:
			var f := FileAccess.open(Data.RECTS_PATH, FileAccess.WRITE)
			f.store_string(text)
			f.close()
	print("CARTAS: %d poses; %s: %s" % [rects.size(), "desatualizados" if check else "gravados", str(bad)])
	quit(1 if check and not bad.is_empty() else 0)


func _mask(frame: String, check: bool, bad: Array) -> void:
	var mask := Card.compute_mask(_source(frame))
	var path := Card.mask_path(frame)
	var real := ProjectSettings.globalize_path(path)
	if FileAccess.file_exists(real):
		var old := Image.load_from_file(real)
		old.convert(Image.FORMAT_RGBA8)
		if old.get_data() == mask.get_data():
			return
	bad.append(path)
	if not check:
		mask.save_png(real)


## O PNG original, sem a compressão da importação.
func _source(path: String) -> Image:
	return Image.load_from_file(ProjectSettings.globalize_path(path))
