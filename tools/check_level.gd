extends SceneTree
## Lista todas as soluções puras de uma fase e o que acontece em cada uma.
## Uso: godot --headless --path . --script res://tools/check_level.gd -- <fase>

const Rules = preload("res://scripts/rules.gd")
const Levels = preload("res://scripts/levels.gd")


func _init() -> void:
	var i := int(OS.get_cmdline_user_args()[0]) - 1
	var lv: Dictionary = Levels.LEVELS[i]
	var hand: Array = lv["hand"].duplicate()
	hand.sort_custom(func(a, b): return Rules.order_index(a) < Rules.order_index(b))
	var sols := []
	_all(lv, hand, 0, [], sols)
	print("Fase %d: %d soluções com a mão inteira" % [i + 1, sols.size()])
	for sol in sols:
		var r := Rules.resolve(lv, sol, 1)
		var kinds := {}
		for ev in r["events"]:
			kinds[ev["kind"]] = kinds.get(ev["kind"], 0) + 1
		var desc := []
		for p in sol:
			var s: String = "%s(%d,%d)" % [p["type"], p["cell"].x, p["cell"].y]
			if p["type"] == "caramelo":
				s += "^>v<"[p["dir"]]
			desc.append(s)
		print("  ", " ".join(desc), "  eventos=", kinds)
	quit()


func _all(lv: Dictionary, hand: Array, idx: int, placed: Array, sols: Array) -> void:
	if idx == hand.size():
		if Rules.resolve(lv, placed, 1)["win"]:
			sols.append(placed.duplicate(true))
		return
	for y in 6:
		for x in 6:
			var c := Vector2i(x, y)
			if Rules.placement_error(lv, placed, hand[idx], c) != "":
				continue
			for d in ([0, 1, 2, 3] if hand[idx] == "caramelo" else [0]):
				placed.append({"type": hand[idx], "cell": c, "dir": d})
				_all(lv, hand, idx + 1, placed, sols)
				placed.pop_back()
