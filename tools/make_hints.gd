extends SceneTree
## Gera data/hint_examples.json (exemplos do botão Dica) para todas as fases do jogo.
## Uso: bash tools/godot.sh hints   — rode de novo sempre que uma fase mudar
## (tests/test_dicas.gd falha se o arquivo ficar desatualizado).

const Rules = preload("res://scripts/rules.gd")
const HintExamples = preload("res://scripts/ui/hint_examples.gd")


func _initialize() -> void:
	var examples := {}
	for lv in LevelLoader.load_game():
		var sol: Dictionary = Rules.solve(lv, 1, 99, 1)
		examples[lv["id"]] = sol["example"]
	var f := FileAccess.open(HintExamples.PATH, FileAccess.WRITE)
	if f == null:
		print("ERRO: não deu para gravar ", HintExamples.PATH)
		quit(1)
		return
	f.store_string(HintExamples.to_json(examples) + "\n")
	f.close()
	print("DICAS: %d fases gravadas em %s" % [examples.size(), HintExamples.PATH])
	quit(0)
