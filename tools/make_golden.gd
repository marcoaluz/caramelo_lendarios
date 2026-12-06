extends SceneTree
## Gera tests/golden/prototipo.json: para cada fase do protótipo, o exemplo do
## solucionador em Poder 1 e 2, com kinds dos eventos e estado final.
## Uso: bash tools/godot.sh golden

const Rules = preload("res://scripts/rules.gd")
const LEVEL_DIR := "res://data/levels/cap0_prototipo"

const OUT_DIR := "res://tests/golden"
const OUT := "res://tests/golden/prototipo.json"


## Resolve `placements` (formato do motor) e serializa como uma entrada do golden.
static func entry(lv: Dictionary, id: String, placements: Array, power: int) -> Dictionary:
	var r := Rules.resolve(lv, placements, power)
	var out_placements := []
	for p in placements:
		var c: Vector2i = p["cell"]
		var item := {"type": p["type"], "x": c.x, "y": c.y, "dir": p["dir"]}
		if p.has("target"):  # alvo do ET (RULES 2.7); os goldens atuais não têm ET
			var t: Vector2i = p["target"]
			item["tx"] = t.x
			item["ty"] = t.y
		out_placements.append(item)
	var kinds := []
	for ev in r["events"]:
		kinds.append(ev["kind"])
	var final := []
	for e in r["enemies"]:
		var pos: Vector2i = e["pos"]
		final.append({"type": e["type"], "pos": [pos.x, pos.y], "hp": max(e["hp"], 0), "alive": e["alive"]})
	return {
		"id": id,
		"placements": out_placements,
		"power": power,
		"win": r["win"],
		"kinds": kinds,
		"final": final,
	}


## Só para regenerar o golden (registrar em docs/DECISOES.md): usa o solucionador.
static func build() -> Array:
	var out := []
	var levels: Array = LevelLoader.load_chapter(LEVEL_DIR)
	for i in levels.size():
		var lv: Dictionary = levels[i]
		for power in [1, 2]:
			var ex: Array = Rules.solve(lv, power)["example"]
			out.append(entry(lv, "proto-%02d" % (i + 1), ex, power))
	return out


## Reexecuta os placements gravados no golden (não chama o solucionador).
static func replay(golden: Array) -> Array:
	var out := []
	for g in golden:
		var id: String = g["id"]
		var idx := int(id.substr(6)) - 1
		var lv: Dictionary = LevelLoader.load_file("p%02d" % (idx + 1))
		var placements := []
		for p in g["placements"]:
			var pl := {"type": p["type"], "cell": Vector2i(int(p["x"]), int(p["y"])), "dir": int(p["dir"])}
			if p.has("tx") and p.has("ty"):
				pl["target"] = Vector2i(int(p["tx"]), int(p["ty"]))
			placements.append(pl)
		out.append(entry(lv, id, placements, int(g["power"])))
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
