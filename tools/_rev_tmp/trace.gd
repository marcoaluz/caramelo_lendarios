extends SceneTree
const Rules = preload("res://scripts/rules.gd")
func _init() -> void:
	for id in OS.get_cmdline_user_args():
		var lv: Dictionary = LevelLoader.load_file(id)
		var sols := Rules.solutions(lv, 1)
		print("=== ", id)
		var sol: Array = sols[0]
		print(sol)
		var r := Rules.resolve(lv, sol, 1)
		for ev in r["events"]:
			print("   ", ev)
		# without each guardian
		for i in sol.size():
			var sub: Array = sol.duplicate(true)
			sub.remove_at(i)
			var r2 := Rules.resolve(lv, sub, 1)
			print("  sem ", sol[i]["type"], " win=", r2["win"])
	quit()
