extends SceneTree
## Mede a "margem de erro comprada": quantas posições vencem no Nv1, Nv2 e Nv3.
## Uso: godot --headless --path . --script res://tools/margin_report.gd

const Rules = preload("res://scripts/rules.gd")
const Levels = preload("res://scripts/levels.gd")


func _init() -> void:
	for i in Levels.LEVELS.size():
		var lv: Dictionary = Levels.LEVELS[i]
		var line := "Fase %2d %-24s" % [i + 1, lv["name"]]
		for pw in [1, 2, 3]:
			var r := Rules.solve(lv, pw)
			var total := 0
			for k in r["by_size"]:
				total += r["by_size"][k]
			line += "  Nv%d: %4d vitórias (mín. %d guardião)" % [pw, total, r["par"]]
		print(line)
	quit()
