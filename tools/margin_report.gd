extends SceneTree
## Mede a "margem de erro comprada": quantas posições vencem no Nv1, Nv2 e Nv3.
## Uso: bash tools/godot.sh margin [all|<id>|<caminho>]

const Rules = preload("res://scripts/rules.gd")


func _init() -> void:
	var args := OS.get_cmdline_user_args()
	for lv in LevelLoader.load_target(args[0] if args.size() > 0 else "all"):
		if lv.has("error"):
			print("Fase ??  ", lv["error"])
			continue
		var line := "Fase %s %-24s" % [lv["id"], lv["name"]]
		for pw in [1, 2, 3]:
			var r := Rules.solve(lv, pw)
			var total := 0
			for k in r["by_size"]:
				total += r["by_size"][k]
			line += "  Nv%d: %4d vitórias (mín. %d guardião)" % [pw, total, r["par"]]
		print(line)
	quit()
