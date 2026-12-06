extends SceneTree
## Lista todas as soluções puras de uma fase e o que acontece em cada uma.
## Uso: godot --headless --path . --script res://tools/check_level.gd -- <id|caminho>

const Rules = preload("res://scripts/rules.gd")


func _init() -> void:
	var args := OS.get_cmdline_user_args()
	if args.is_empty():
		print("Uso: bash tools/godot.sh check <id|caminho>")
		quit(2)
		return
	var lv: Dictionary = LevelLoader.load_file(args[0])
	if lv.has("error"):
		print(lv["error"])
		quit(1)
		return
	var sols := Rules.solutions(lv, 1)
	print("Fase %s: %d soluções com a mão inteira" % [lv["id"], sols.size()])
	for sol in sols:
		var r := Rules.resolve(lv, sol, 1)
		var kinds := {}
		for ev in r["events"]:
			kinds[ev["kind"]] = kinds.get(ev["kind"], 0) + 1
		var desc := []
		for p in sol:
			var s: String = "%s(%d,%d)" % [p["type"], p["cell"].x, p["cell"].y]
			if Rules.Guardians.GUARDIANS[p["type"]]["directional"]:
				s += "^>v<"[p["dir"]]
			if p.has("target"):
				s += "->(%d,%d)" % [p["target"].x, p["target"].y]
			desc.append(s)
		print("  ", " ".join(desc), "  eventos=", kinds)
	quit()

