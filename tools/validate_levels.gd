extends SceneTree
## Roda o solucionador em todas as fases.
## Uso: godot --headless --path . --script res://tools/validate_levels.gd

const Rules = preload("res://scripts/rules.gd")
const Levels = preload("res://scripts/levels.gd")


func _init() -> void:
	var ok := true
	for i in Levels.LEVELS.size():
		var lv: Dictionary = Levels.LEVELS[i]
		var t0 := Time.get_ticks_msec()
		var r := Rules.solve(lv, 1)
		var ms := Time.get_ticks_msec() - t0
		var status := "OK"
		if r["par"] == -1:
			status = "SEM SOLUCAO"
			ok = false
		elif r["par"] != lv["par"]:
			status = "PAR ERRADO (declarado %d)" % lv["par"]
			ok = false
		var ex := []
		for p in r["example"]:
			var s: String = "%s(%d,%d)" % [p["type"], p["cell"].x, p["cell"].y]
			if p["type"] == "caramelo":
				s += "^>v<"[p["dir"]]
			ex.append(s)
		print("Fase %2d %-24s par=%d solucoes=%d por_tamanho=%s  ex=%s  [%s] %dms" % [
			i + 1, lv["name"], r["par"], r["count"], str(r["by_size"]), " ".join(ex), status, ms])
	print("RESULTADO: ", "TODAS OK" if ok else "HA PROBLEMAS")
	quit(0 if ok else 1)
