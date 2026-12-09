extends SceneTree
## Auditoria só de leitura: métricas 1-5 por fase (Poder 1). Não escreve nada no projeto.

const Rules = preload("res://scripts/rules.gd")
const Loader = preload("res://scripts/level_loader.gd")
const Guardians = preload("res://scripts/data/guardians.gd")
const Enemies = preload("res://scripts/data/enemies.gd")
const Actions = preload("res://scripts/rules/actions.gd")

const SAMPLES := 3000
const KINDS := ["bump", "tonto", "burn", "splash", "move", "pull", "charm", "drown", "firm", "shield_block", "shield_lost", "ricochet", "blaze", "fire_trail", "dirty"]

var out_dir := ""


## Contrafactual (só neste processo): o latido fere mas não empurra.
static func act_caramelo_nopush(st, _p: Dictionary, cells: Array) -> void:
	var pw: int = st.power_of("caramelo")
	var targets := []
	for k in range(cells.size() - 1, -1, -1):
		var e: Dictionary = st.enemy_at(cells[k])
		if not e.is_empty():
			targets.append(e)
	for e in targets:
		if Enemies.ENEMIES[e["type"]]["flying"]:
			continue
		st.damage(e, pw, "hit", "caramelo")


func _initialize() -> void:
	out_dir = (get_script() as Script).resource_path.get_base_dir()
	var levels: Array = Loader.load_game()
	print("fases: ", levels.size())
	var rows := []
	var t0 := Time.get_ticks_msec()
	for i in levels.size():
		var lv: Dictionary = levels[i]
		var t := Time.get_ticks_msec()
		rows.append(_audit(lv, i))
		var r: Dictionary = rows[-1]
		print("%s sols=%d chute=%.5f%% semInt=%d gulosaA=%s gulosaB=%s (%d ms)" % [lv["id"], r["solucoes"], r["chute_pct"], r["sols_sem_interacao"], r["gulosa_a_vence"], r["gulosa_b_vence"], Time.get_ticks_msec() - t])
		_save(rows)
	_duplicates(levels)
	print("total %d s" % ((Time.get_ticks_msec() - t0) / 1000))
	quit(0)


func _sorted_hand(lv: Dictionary) -> Array:
	var h: Array = lv["hand"].duplicate()
	h.sort_custom(func(a, b): return Rules.order_index(a) < Rules.order_index(b))
	return h


## Opções válidas de um guardião sozinho: {cell, dir, p, dmg: [vida tirada por invasor]}.
func _options(lv: Dictionary, g: String) -> Array:
	var out := []
	var dirs: Array = [0, 1, 2, 3] if Guardians.GUARDIANS[g]["directional"] else [0]
	for y in 6:
		for x in 6:
			var c := Vector2i(x, y)
			if Rules.placement_error(lv, [], g, c) != "":
				continue
			for d in dirs:
				var p := {"type": g, "cell": c, "dir": d}
				var res: Dictionary = Rules.resolve(lv, [p], 1)
				var dmg := []
				for e in res["enemies"]:
					dmg.append(int(Enemies.ENEMIES[e["type"]]["hp"]) - maxi(int(e["hp"]), 0))
				var tot := 0
				for v in dmg:
					tot += v
				out.append({"cell": c, "dir": d, "p": p, "dmg": dmg, "tot": tot})
	return out


## Nº de posicionamentos válidos com a mão inteira (casas sem repetir linha/coluna x direções).
func _count_placements(lv: Dictionary, hand: Array, opts: Dictionary, k: int, rows_m: int, cols_m: int, memo: Dictionary) -> int:
	if k == hand.size():
		return 1
	var key := "%d,%d,%d" % [k, rows_m, cols_m]
	if memo.has(key):
		return memo[key]
	var total := 0
	for o in opts[hand[k]]:
		var c: Vector2i = o["cell"]
		if rows_m & (1 << c.y) or cols_m & (1 << c.x):
			continue
		total += _count_placements(lv, hand, opts, k + 1, rows_m | (1 << c.y), cols_m | (1 << c.x), memo)
	memo[key] = total
	return total


## Gulosa: cada guardião na ordem de ação. marginal = conta só a vida que ainda falta.
## rng = null: empate resolvido pela 1a opção (ordem de leitura, direção 0..3).
func _greedy(lv: Dictionary, hand: Array, opts: Dictionary, hp: Array, marginal: bool, rng) -> Array:
	var placed := []
	var rem: Array = hp.duplicate()
	var rows_m := 0
	var cols_m := 0
	for g in hand:
		var best := -1
		var ties := []
		for o in opts[g]:
			var c: Vector2i = o["cell"]
			if rows_m & (1 << c.y) or cols_m & (1 << c.x):
				continue
			var v := 0
			if marginal:
				var dm: Array = o["dmg"]
				for i in rem.size():
					v += mini(rem[i], dm[i])
			else:
				v = o["tot"]
			if v > best:
				best = v
				ties = [o]
			elif v == best:
				ties.append(o)
		if ties.is_empty():
			return []
		var pick: Dictionary = ties[0] if rng == null else ties[rng.randi() % ties.size()]
		placed.append(pick["p"])
		var pc: Vector2i = pick["cell"]
		rows_m |= 1 << pc.y
		cols_m |= 1 << pc.x
		var pd: Array = pick["dmg"]
		for i in rem.size():
			rem[i] = maxi(0, rem[i] - pd[i])
	return placed


func _audit(lv: Dictionary, index: int) -> Dictionary:
	var hand := _sorted_hand(lv)
	var opts := {}
	for g in hand:
		if not opts.has(g):
			opts[g] = _options(lv, g)
	var hp := []
	for e in lv["enemies"]:
		hp.append(int(Enemies.ENEMIES[e["type"]]["hp"]))
	var total := _count_placements(lv, hand, opts, 0, 0, 0, {})
	var sols: Array = Rules.solutions(lv, 1)

	var solo := {}  # "tipo|casa|dir" -> dmg
	for g in opts:
		for o in opts[g]:
			solo["%s|%s|%d" % [g, o["cell"], o["dir"]]] = o["dmg"]

	var no_inter := 0
	var no_inter_example := ""
	var no_env := 0  # soluções sem nenhum evento de interação física
	var kind_count := {}
	for k in KINDS:
		kind_count[k] = 0
	var uniq := {}
	var cellsets := {}
	var need_push := 0
	var has_c: bool = hand.has("caramelo")
	var original: Callable = Rules._act["caramelo"]
	for s in sols:
		var sum := []
		sum.resize(hp.size())
		sum.fill(0)
		var keys := []
		var ck := []
		for p in s:
			var dm: Array = solo["%s|%s|%d" % [p["type"], p["cell"], p["dir"]]]
			for i in hp.size():
				sum[i] += dm[i]
			keys.append("%s%s%d" % [p["type"], p["cell"], p["dir"]])
			ck.append("%s%s" % [p["type"], p["cell"]])
		keys.sort()
		ck.sort()
		uniq["".join(keys)] = true
		cellsets["".join(ck)] = true
		var enough := true
		for i in hp.size():
			if sum[i] < hp[i]:
				enough = false
		if enough:
			no_inter += 1
			if no_inter_example == "":
				no_inter_example = _fmt(s)
		var res: Dictionary = Rules.resolve(lv, s, 1)
		var seen := {}
		for ev in res["events"]:
			seen[ev["kind"]] = true
		for k in KINDS:
			if seen.has(k):
				kind_count[k] += 1
		if has_c:
			Rules._act["caramelo"] = Callable(get_script(), "act_caramelo_nopush")
			var r2: Dictionary = Rules.resolve(lv, s, 1)
			Rules._act["caramelo"] = original
			if not r2["win"]:
				need_push += 1
	var solvable_without_push := -1
	if has_c:
		Rules._act["caramelo"] = Callable(get_script(), "act_caramelo_nopush")
		var rr: Dictionary = Rules._solve(lv, 1, 99, 1, Rules.SEARCH_FAST)
		Rules._act["caramelo"] = original
		solvable_without_push = 1 if int(rr["par"]) != -1 else 0

	# gulosas
	var ga := _greedy(lv, hand, opts, hp, false, null)
	var gb := _greedy(lv, hand, opts, hp, true, null)
	var ga_win: bool = not ga.is_empty() and Rules.resolve(lv, ga, 1)["win"]
	var gb_win: bool = not gb.is_empty() and Rules.resolve(lv, gb, 1)["win"]
	var rates := []
	for marginal in [false, true]:
		var rng := RandomNumberGenerator.new()
		rng.seed = 424200 + index * 2 + int(marginal)
		var w := 0
		var cache := {}
		for n in SAMPLES:
			var pl := _greedy(lv, hand, opts, hp, marginal, rng)
			if pl.is_empty():
				continue
			var key := _fmt(pl)
			if not cache.has(key):
				cache[key] = Rules.resolve(lv, pl, 1)["win"]
			if cache[key]:
				w += 1
		rates.append(100.0 * w / SAMPLES)

	var ens := {}
	for e in lv["enemies"]:
		ens[e["type"]] = ens.get(e["type"], 0) + 1
	var enl := []
	for k in ens:
		enl.append("%s:%d" % [k, ens[k]])
	enl.sort()
	var row := {
		"id": lv["id"], "capitulo": lv["book"], "numero": lv["number"], "nome": lv["name"], "tutorial": lv["tutorial"], "periodo": lv["period"],
		"mao": " ".join(hand), "tam_mao": hand.size(), "par": lv["par"], "invasores": " ".join(enl), "n_invasores": lv["enemies"].size(), "vida_total": _sum(hp),
		"posicionamentos": total, "solucoes": sols.size(), "solucoes_distintas": uniq.size(), "conjuntos_de_casas": cellsets.size(),
		"chute_pct": 100.0 * sols.size() / maxi(1, total), "um_em": float(total) / maxi(1, sols.size()),
		"sols_sem_interacao": no_inter, "pct_sem_interacao": 100.0 * no_inter / maxi(1, sols.size()), "exemplo_sem_interacao": no_inter_example,
		"gulosa_a_vence": ga_win, "gulosa_b_vence": gb_win, "gulosa_a_pct": rates[0], "gulosa_b_pct": rates[1],
		"caramelo_na_mao": has_c, "sols_que_exigem_empurrao": need_push if has_c else -1, "resolve_sem_empurrao": solvable_without_push,
	}
	for k in KINDS:
		row["ev_" + k] = kind_count[k]
	return row


func _sum(a: Array) -> int:
	var s := 0
	for v in a:
		s += v
	return s


func _fmt(pl: Array) -> String:
	var parts := []
	for p in pl:
		parts.append("%s@%d.%d.%d" % [p["type"], p["cell"].x, p["cell"].y, p["dir"]])
	return " ".join(parts)


func _save(rows: Array) -> void:
	var f := FileAccess.open(out_dir.path_join("metricas.json"), FileAccess.WRITE)
	f.store_string(JSON.stringify(rows, " "))
	f.close()
	var c := FileAccess.open(out_dir.path_join("metricas.csv"), FileAccess.WRITE)
	var cols: Array = rows[0].keys()
	c.store_csv_line(PackedStringArray(cols))
	for r in rows:
		var line := PackedStringArray()
		for k in cols:
			line.append(str(r[k]))
		c.store_csv_line(line)
	c.close()


# ------------------------------------------------------------ quase iguais

func _tr(c: Vector2i, t: int) -> Vector2i:
	var p := c
	if t >= 4:
		p = Vector2i(5 - p.x, p.y)
	for i in t % 4:
		p = Vector2i(5 - p.y, p.x)
	return p


## Grade 36 chars sob a transformação t: invasor (letra) por cima do terreno.
func _grid(lv: Dictionary, t: int, mode: int) -> Array:
	var g := []
	g.resize(36)
	var en := {}
	for e in lv["enemies"]:
		en[Vector2i(e["x"], e["y"])] = e["type"]
	for y in 6:
		for x in 6:
			var c := Vector2i(x, y)
			var q := _tr(c, t)
			var terr: String = lv["map"][y][x]
			var et: String = en.get(c, "")
			var v := ""
			if mode == 0:  # mapa + invasores
				v = terr + "|" + et
			elif mode == 1:  # só posições dos invasores (tipo)
				v = et
			else:
				v = terr
			g[q.y * 6 + q.x] = v
	return g


func _duplicates(levels: Array) -> void:
	var same := {}
	for lv in levels:
		var h := _sorted_hand(lv)
		var en := []
		for e in lv["enemies"]:
			en.append(e["type"])
		en.sort()
		var key := " ".join(h) + " || " + " ".join(en)
		if not same.has(key):
			same[key] = []
		same[key].append(lv["id"])
	var groups := []
	for k in same:
		if same[k].size() > 1:
			groups.append({"chave": k, "fases": same[k]})
	groups.sort_custom(func(a, b): return a["fases"].size() > b["fases"].size())
	var pairs := []
	for i in levels.size():
		var a := _grid(levels[i], 0, 0)
		var ae := _grid(levels[i], 0, 1)
		for j in range(i + 1, levels.size()):
			var best := 99
			var best_t := 0
			var enemy_eq := false
			var map_eq := false
			for t in 8:
				var b := _grid(levels[j], t, 0)
				var d := 0
				for k in 36:
					if a[k] != b[k]:
						d += 1
				if d < best:
					best = d
					best_t = t
				if ae == _grid(levels[j], t, 1):
					enemy_eq = true
				if _grid(levels[i], 0, 2) == _grid(levels[j], t, 2):
					map_eq = true
			var same_hand: bool = _sorted_hand(levels[i]) == _sorted_hand(levels[j])
			if best <= 4 or (enemy_eq and levels[i]["enemies"].size() >= 2):
				pairs.append({"a": levels[i]["id"], "b": levels[j]["id"], "casas_diferentes": best, "transformacao": best_t,
					"mesmas_posicoes_invasores": enemy_eq, "mesmo_mapa": map_eq, "mesma_mao": same_hand})
	pairs.sort_custom(func(x, y): return x["casas_diferentes"] < y["casas_diferentes"])
	var f := FileAccess.open(out_dir.path_join("quase_iguais.json"), FileAccess.WRITE)
	f.store_string(JSON.stringify({"mesma_mao_e_invasores": groups, "pares_geometricos": pairs}, " "))
	f.close()
	print("grupos mesma mao+invasores: ", groups.size(), "  pares geometricos: ", pairs.size())
