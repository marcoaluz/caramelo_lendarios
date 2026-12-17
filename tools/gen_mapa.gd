extends SceneTree
## Gera data/mapa.json (PROGRESSAO §23.9): a geometria da trilha de todas as fases do jogo.
## Uso: bash tools/godot.sh mapa [--check]
##   sem opção  grava res://data/mapa.json do build completo ("data/mapa.json: gravado (N fases)")
##   --check    não grava; sai 0 se o arquivo está igual ao calculado, 1 se ausente ou diferente
## Rodar sempre que uma fase de capítulo entrar, sair ou mudar de id (junto com o validate).

const TrailMap = preload("res://scripts/map/trail_map.gd")


func _initialize() -> void:
	LevelLoader.launch_override = 0  # o arquivo cobre o build completo; o lançamento filtra ao ler
	var levels := LevelLoader.load_game()
	var text := TrailMap.to_text(TrailMap.build(levels))
	LevelLoader.launch_override = -1
	if OS.get_cmdline_user_args().has("--check"):
		quit(_check(text))
		return
	var f := FileAccess.open(TrailMap.PATH, FileAccess.WRITE)
	if f == null:
		print("ERRO: não consegui gravar data/mapa.json")
		quit(1)
		return
	f.store_string(text)
	f.close()
	print("data/mapa.json: gravado (%d fases)" % levels.size())
	quit(0)


func _check(text: String) -> int:
	var err := mapa_error(text)
	if err != "":
		print("data/mapa.json: %s; rode bash tools/godot.sh mapa" % err)
		return 1
	print("data/mapa.json: OK")
	return 0


## "" se o arquivo existe e é igual a `text`; senão "não existe" ou "desatualizado".
static func mapa_error(text: String, path := TrailMap.PATH) -> String:
	if not FileAccess.file_exists(path):
		return "não existe"
	return "" if FileAccess.get_file_as_string(path) == text else "desatualizado"
