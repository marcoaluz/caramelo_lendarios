extends "res://tests/base_test.gd"
## Parados animados das ondas 3 e 4: catálogo coerente com o SpriteFrames de cada um.

const ArtCatalog = preload("res://scripts/ui/art_catalog.gd")
const FOLDERS := {
	"curupira": "curupira", "batatao": "batatao", "boitata": "boitata", "galafuz": "galafuz",
	"boto": "boto", "cobra": "cobra_grande", "garimpeiro": "garimpeiro", "drone": "drone",
}


func test_parados_apontam_para_a_folha_e_o_quadro_confere() -> void:
	var cat: RefCounted = ArtCatalog.load_from()
	for id in FOLDERS:
		var base := "res://assets/sprites/%s/%s_parado_v3" % [FOLDERS[id], FOLDERS[id]]
		eq(cat.texture_path(id), base + ".png", id + ": folha")
		eq(cat.has_art(id), true, id + ": tem arte")
		var frames: SpriteFrames = load(base + ".tres")
		var first: AtlasTexture = frames.get_frame_texture("default", 0)
		eq(cat.frame_size(id), first.region.size, id + ": tamanho do quadro")
		eq(cat.frame_index(id, (frames.get_frame_count("default") - 0.5) / 8.0),
			frames.get_frame_count("default") - 1, id + ": percorre todos os quadros")
