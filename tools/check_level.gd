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
	var hand: Array = lv["hand"].duplicate()
	hand.sort_custom(func(a, b): return Rules.order_index(a) < Rules.order_index(b))
	var sols := []
	_all(lv, hand, 0, [], sols)
	print("Fase %s: %d soluções com a mão inteira" % [lv["id"], sols.size()])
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
