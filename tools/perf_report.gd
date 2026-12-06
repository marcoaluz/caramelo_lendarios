extends SceneTree
## P20 tarefa 3 — Desempenho do solucionador e da resolução, em todas as fases de data/levels/*.
## Por fase: tempo de Rules.solve(lv, 1) e Rules.solve(lv, 2) (melhor de N execuções, padrão 2)
## e tempo médio de Rules.resolve(lv, exemplo, 1) em M repetições (padrão 200).
## Imprime em Markdown: as 10 fases mais lentas (solve Nv1), a média por capítulo (pasta) e o
## resumo do resolve. Só mede: não muda regra nem fase.
## Uso: bash tools/godot.sh perf [<arquivo.md>] [--reps N] [--resolve-reps M] [--todas]
##   --todas inclui a tabela completa (uma linha por fase).

const Rules = preload("res://scripts/rules.gd")


func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	var out_path := ""
	var reps := 2
	var resolve_reps := 200
	var all_rows := false
	var i := 0
	while i < args.size():
		var a: String = args[i]
		if a == "--reps" and i + 1 < args.size():
			reps = maxi(1, int(args[i + 1]))
			i += 2
			continue
		if a == "--resolve-reps" and i + 1 < args.size():
			resolve_reps = maxi(1, int(args[i + 1]))
			i += 2
			continue
		if a == "--todas":
			all_rows = true
			i += 1
			continue
		out_path = a
		i += 1

	var rows: Array = []
	for lv in LevelLoader.load_all():
		if lv.has("error"):
			print("ERRO DE ESQUEMA: ", lv["error"])
			continue
		var s1 := _time_solve(lv, 1, reps)
		var s2 := _time_solve(lv, 2, reps)
		var r1: Dictionary = s1["r"]
		var ex: Array = r1["example"]
		var hand: Array = lv["hand"]
		var res_us := _time_resolve(lv, ex, resolve_reps)
		rows.append({
			"id": lv["id"], "chapter": str(lv["path"]).get_base_dir().get_file(),
			"hand": hand.size(), "par": int(r1["par"]), "count": int(r1["count"]),
			"ms1": s1["ms"], "ms2": s2["ms"], "res_us": res_us,
		})
		print("%s  solve Nv1 %.1f ms  Nv2 %.1f ms  resolve %.1f us" % [lv["id"], s1["ms"], s2["ms"], res_us])

	var lines: Array = []
	lines.append("# Desempenho (P20)")
	lines.append("")
	lines.append("- Godot %s; %d fases; solve = melhor de %d; resolve = média de %d chamadas do exemplo em Poder 1." % [
		Engine.get_version_info()["string"], rows.size(), reps, resolve_reps])
	lines.append("")
	# --- top 10
	var by_ms: Array = rows.duplicate()
	by_ms.sort_custom(func(a, b): return float(a["ms1"]) > float(b["ms1"]))
	lines.append("## 10 fases mais lentas (solve Nv1)")
	lines.append("")
	lines.append("| # | Fase | Capítulo | Mão | par | sol. Nv1 | solve Nv1 (ms) | solve Nv2 (ms) |")
	lines.append("| --- | --- | --- | --- | --- | --- | --- | --- |")
	for k in mini(10, by_ms.size()):
		var r: Dictionary = by_ms[k]
		lines.append("| %d | %s | %s | %d | %d | %d | %.1f | %.1f |" % [
			k + 1, r["id"], r["chapter"], r["hand"], r["par"], r["count"], r["ms1"], r["ms2"]])
	lines.append("")
	# --- por capítulo
	var chapters: Array = []
	var groups := {}
	for r in rows:
		var ch: String = r["chapter"]
		if not groups.has(ch):
			groups[ch] = []
			chapters.append(ch)
		var g: Array = groups[ch]
		g.append(r)
	lines.append("## Média por capítulo")
	lines.append("")
	lines.append("| Capítulo | Fases | solve Nv1 médio (ms) | solve Nv1 máx (ms) | solve Nv2 médio (ms) | resolve médio (µs) |")
	lines.append("| --- | --- | --- | --- | --- | --- |")
	var tot1 := 0.0
	var tot2 := 0.0
	var tot_res := 0.0
	var max_res := 0.0
	var max_res_id := ""
	for ch in chapters:
		var g: Array = groups[ch]
		var s1 := 0.0
		var s2 := 0.0
		var sr := 0.0
		var m1 := 0.0
		for r in g:
			s1 += float(r["ms1"])
			s2 += float(r["ms2"])
			sr += float(r["res_us"])
			m1 = maxf(m1, float(r["ms1"]))
			if float(r["res_us"]) > max_res:
				max_res = float(r["res_us"])
				max_res_id = str(r["id"])
		tot1 += s1
		tot2 += s2
		tot_res += sr
		var n := float(g.size())
		lines.append("| %s | %d | %.1f | %.1f | %.1f | %.1f |" % [ch, g.size(), s1 / n, m1, s2 / n, sr / n])
	var nn := float(maxi(1, rows.size()))
	lines.append("| **todas** | %d | %.1f | %.1f | %.1f | %.1f |" % [rows.size(), tot1 / nn, float(by_ms[0]["ms1"]) if not by_ms.is_empty() else 0.0, tot2 / nn, tot_res / nn])
	lines.append("")
	lines.append("## Resolve")
	lines.append("")
	lines.append("| Item | Valor |")
	lines.append("| --- | --- |")
	lines.append("| resolve médio (todas as fases) | %.1f µs |" % (tot_res / nn))
	lines.append("| resolve mais lento (média da fase) | %.1f µs (%s) |" % [max_res, max_res_id])
	lines.append("| solve Nv1 somado (89 fases) | %.0f ms |" % tot1)
	lines.append("| solve Nv2 somado (89 fases) | %.0f ms |" % tot2)
	if all_rows:
		lines.append("")
		lines.append("## Todas as fases")
		lines.append("")
		lines.append("| Fase | Capítulo | Mão | par | sol. Nv1 | solve Nv1 (ms) | solve Nv2 (ms) | resolve (µs) |")
		lines.append("| --- | --- | --- | --- | --- | --- | --- | --- |")
		for r in rows:
			lines.append("| %s | %s | %d | %d | %d | %.1f | %.1f | %.1f |" % [
				r["id"], r["chapter"], r["hand"], r["par"], r["count"], r["ms1"], r["ms2"], r["res_us"]])
	var text := "\n".join(lines) + "\n"
	print("")
	print(text)
	if out_path != "":
		var f := FileAccess.open(out_path, FileAccess.WRITE)
		if f == null:
			print("ERRO: não consegui gravar ", out_path)
			quit(1)
			return
		f.store_string(text)
		f.close()
		print("gravado: ", out_path)
	quit(0)


func _time_solve(lv: Dictionary, power: int, reps: int) -> Dictionary:
	var best := INF
	var r: Dictionary = {}
	for k in reps:
		var t0 := Time.get_ticks_usec()
		r = Rules.solve(lv, power)
		best = minf(best, float(Time.get_ticks_usec() - t0) / 1000.0)
	return {"ms": best, "r": r}


## Média em µs; a cópia dos posicionamentos é feita antes do relógio.
func _time_resolve(lv: Dictionary, ex: Array, reps: int) -> float:
	var copies: Array = []
	for k in reps:
		copies.append(ex.duplicate(true))
	var t0 := Time.get_ticks_usec()
	for k in reps:
		Rules.resolve(lv, copies[k], 1)
	return float(Time.get_ticks_usec() - t0) / float(reps)
