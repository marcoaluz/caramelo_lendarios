extends SceneTree
## Experimento de equipe (só leitura): em cada fase de mão 2 ou 3, todas as equipes com o Caramelo
## entre os 12 guardiões da campanha. Mesmo solucionador do jogo, parando na 1a solução (limit = 1),
## com teto de trabalho determinístico. Parciais em equipes.jsonl (retoma de onde parou).

const Rules = preload("res://scripts/rules.gd")
const Loader = preload("res://scripts/level_loader.gd")

const OTHERS := ["curupira", "mula", "cobra", "boto", "saci", "batatao", "boitata", "galafuz", "iara", "lobisomem", "mae_de_ouro"]
const WORK_CAP := 3000000


func _initialize() -> void:
	var dir: String = (get_script() as Script).resource_path.get_base_dir()
	var path := dir.path_join("equipes.jsonl")
	var done := {}
	if FileAccess.file_exists(path):
		for line in FileAccess.get_file_as_string(path).split("\n", false):
			var d: Dictionary = JSON.parse_string(line)
			done["%s|%s" % [d["fase"], d["equipe"]]] = true
	else:
		FileAccess.open(path, FileAccess.WRITE).close()
	var f := FileAccess.open(path, FileAccess.READ_WRITE)
	f.seek_end()
	var levels: Array = []
	for lv in Loader.load_game():
		var n: int = lv["hand"].size()
		if n == 2 or n == 3:
			levels.append(lv)
	# mão 2 primeiro (barata), depois mão 3
	levels.sort_custom(func(a, b): return a["hand"].size() * 1000 + a["book"] * 100 + a["number"] < b["hand"].size() * 1000 + b["book"] * 100 + b["number"])
	var t0 := Time.get_ticks_msec()
	var li := 0
	for lv in levels:
		li += 1
		var size: int = lv["hand"].size()
		var teams := []
		for i in OTHERS.size():
			if size == 2:
				teams.append(["caramelo", OTHERS[i]])
			else:
				for j in range(i + 1, OTHERS.size()):
					teams.append(["caramelo", OTHERS[i], OTHERS[j]])
		var solved := 0
		var over := 0
		var tl := Time.get_ticks_msec()
		for team in teams:
			var key := "%s|%s" % [lv["id"], "+".join(team)]
			if done.has(key):
				continue
			var level: Dictionary = lv.duplicate(true)
			level["hand"] = team
			var t := Time.get_ticks_msec()
			var r: Dictionary = Rules._solve(level, 1, 99, 1, Rules.SEARCH_FAST, WORK_CAP, true)
			var ok: bool = int(r["par"]) != -1
			var oc: bool = r["over_cap"] and not ok
			solved += int(ok)
			over += int(oc)
			f.store_line(JSON.stringify({"fase": lv["id"], "tam": size, "equipe": "+".join(team), "resolve": ok, "estourou": oc, "par": r["par"], "work": r["work"], "ms": Time.get_ticks_msec() - t}))
		f.flush()
		print("[%d/%d] %s mao=%d resolvem=%d estourou=%d (%d s, total %d s)" % [li, levels.size(), lv["id"], size, solved, over, (Time.get_ticks_msec() - tl) / 1000, (Time.get_ticks_msec() - t0) / 1000])
	f.close()
	print("FIM")
	quit(0)
