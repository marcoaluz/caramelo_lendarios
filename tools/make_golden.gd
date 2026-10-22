extends SceneTree
## Gera tests/golden/prototipo.json: para cada fase do protótipo, o exemplo do
## solucionador em Poder 1 e 2, com kinds dos eventos e estado final.
## Uso: bash tools/godot.sh golden

const Rules = preload("res://scripts/rules.gd")
const Levels = preload("res://scripts/levels.gd")

const OUT_DIR := "res://tests/golden"
const OUT := "res://tests/golden/prototipo.json"


static func build() -> Array:
	var out := []
	for i in Levels.LEVELS.size():
		var lv: Dictionary = Levels.LEVELS[i]
		for power in [1, 2]:
			var ex: Array = Rules.solve(lv, power)["example"]
			var r := Rules.resolve(lv, ex, power)
			var placements := []
			for p in ex:
				var c: Vector2i = p["cell"]
				placements.append({"type": p["type"], "x": c.x, "y": c.y, "dir": p["dir"]})
			var kinds := []
			for ev in r["events"]:
				kinds.append(ev["kind"])
			var final := []
			for e in r["enemies"]:
				var pos: Vector2i = e["pos"]
				final.append({"type": e["type"], "pos": [pos.x, pos.y], "hp": max(e["hp"], 0), "alive": e["alive"]})
			out.append({
				"id": "proto-%02d" % (i + 1),
				"placements": placements,
				"power": power,
				"win": r["win"],
				"kinds": kinds,
				"final": final,
			})
	return out


func _initialize() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT_DIR))
	var f := FileAccess.open(OUT, FileAccess.WRITE)
	if f == null:
		print("ERRO: não consegui abrir ", OUT)
		quit(1)
		return
	f.store_string(JSON.stringify(build(), "\t", true) + "\n")
	f.close()
	print("GOLDEN: gravado ", OUT)
	quit(0)
