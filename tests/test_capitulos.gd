extends "res://tests/base_test.gd"
## Lista de capítulos do jogo (P12b): ordem, ids únicos, total e índices do cap0.

const Loader = preload("res://scripts/level_loader.gd")


func test_total_de_fases_do_jogo() -> void:
	eq(Loader.load_game().size(), 70, "10 + 20 + 20 + 20 fases")


func test_ordem_dos_capitulos_e_ids_unicos() -> void:
	var levels := Loader.load_game()
	var seen := {}
	var last_book := 0
	for lv in levels:
		var id: String = lv["id"]
		ok(not seen.has(id), "id repetido: " + id)
		seen[id] = true
		ok(int(lv["book"]) >= last_book, "capítulos fora de ordem em " + id)
		last_book = int(lv["book"])
	eq(levels[0]["book"], 0, "começa no cap0")
	eq(levels[10]["book"], 1, "fase 10 é do cap1")
	eq(levels[30]["book"], 2, "fase 30 é do cap2")
	eq(levels[49]["number"], 20, "fase 49 é a 20 do cap2")
	eq(levels[50]["book"], 3, "fase 50 é do cap3")
	eq(levels[50]["id"], "c3-01", "cap3 começa na c3-01")
	eq(levels[69]["book"], 3, "fase 69 é do cap3")
	eq(levels[69]["number"], 20, "última fase é a 20 do cap3")


func test_todas_as_fases_dos_capitulos_entram() -> void:
	var levels := Loader.load_game()
	var pos := 0
	for ch in Loader.GAME_CHAPTERS:
		var all: Array = Loader.load_chapter(ch["dir"])
		var valid: Array = Loader.valid_only(all)
		eq(valid.size(), all.size(), "fase inválida em " + ch["dir"])
		for lv in valid:
			eq(levels[pos]["id"], lv["id"], "ordem em " + ch["dir"])
			pos += 1
	eq(pos, levels.size(), "total")


func test_cap0_continua_nos_indices_0_a_9() -> void:
	var levels := Loader.load_game()
	var cap0: Array = Loader.valid_only(Loader.load_chapter("res://data/levels/cap0_prototipo"))
	eq(cap0.size(), 10, "cap0 com 10 fases")
	for i in cap0.size():
		eq(levels[i]["id"], cap0[i]["id"], "índice %d" % i)
