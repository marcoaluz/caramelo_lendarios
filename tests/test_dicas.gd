extends "res://tests/base_test.gd"
## Dicas pré-calculadas (P19): data/hint_examples.json precisa bater com o solucionador.

const HintExamples = preload("res://scripts/ui/hint_examples.gd")


func test_arquivo_cobre_todas_as_fases_e_bate_com_o_solucionador() -> void:
	var pre: Dictionary = HintExamples.load_all()
	var levels: Array = LevelLoader.load_game()
	eq(pre.size(), levels.size(), "uma entrada por fase (rode: bash tools/godot.sh hints)")
	for lv in levels:
		var id: String = lv["id"]
		ok(pre.has(id), "sem dica pré-calculada: " + id)
		var sol: Dictionary = Rules.solve(lv, 1, 99, 1)
		eq(pre.get(id, []), sol["example"], "dica desatualizada em %s (rode: bash tools/godot.sh hints)" % id)
		var ex: Array = pre.get(id, [])
		ok(Rules.resolve(lv, ex, 1)["win"], "dica de %s vence" % id)


func test_formato_ida_e_volta() -> void:
	var ex := {"x1": [{"type": "caramelo", "cell": Vector2i(1, 2), "dir": 3}]}
	eq(HintExamples.parse(HintExamples.to_json(ex)), ex, "to_json -> parse")
	eq(HintExamples.parse("lixo"), {}, "ilegível = vazio")
