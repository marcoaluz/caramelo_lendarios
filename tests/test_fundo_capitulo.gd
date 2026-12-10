extends "res://tests/base_test.gd"
## Fundo por capítulo (data/arte.json "fundo.capitulos"): só visual, com volta ao padrão.

const ArtCatalog = preload("res://scripts/ui/art_catalog.gd")
const RIVER := "res://assets/backgrounds/rio/rio_tarde_v3.png"
const FOREST := "res://assets/backgrounds/mata/mata_manha_v3.png"
const TEMP := "user://teste_fundo_capitulo.json"


func test_capitulo_2_tem_o_fundo_do_rio() -> void:
	eq(ArtCatalog.load_from().background_path(2), RIVER, "cap2")


func test_outros_capitulos_ficam_com_o_fundo_padrao() -> void:
	var cat: RefCounted = ArtCatalog.load_from()
	for chapter in [-1, 0, 1, 3]:
		eq(cat.background_path(chapter), FOREST, "capítulo %d" % chapter)
	eq(cat.background_path(), FOREST, "sem capítulo")


func test_arquivo_do_capitulo_ausente_volta_ao_padrao() -> void:
	var f := FileAccess.open(TEMP, FileAccess.WRITE)
	f.store_string(JSON.stringify({"fundo": {"arquivo": FOREST,
		"capitulos": {"2": "res://assets/backgrounds/rio/nao_existe.png"}}}))
	f.close()
	var cat: RefCounted = ArtCatalog.load_from(TEMP)
	DirAccess.remove_absolute(TEMP)
	eq(cat.background_path(2), FOREST, "volta ao padrão")
