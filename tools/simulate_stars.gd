extends SceneTree
## P46 (docs/PROGRESSAO.md §22.9): simulação das estrelas do guardião (proposta, ainda não em vigor).
## Só mede: FORA do validador e do gate, não reprova nada, não grava nada fora de --out.
##
## Uso: bash tools/godot.sh stars [opções]
##   (sem opções)          build normal e de lançamento, custos 10,25,50,100 e 10,30,80,200
##   --normal | --launch   só um build
##   --costs a,b,c,d       uma tabela de custo (pode repetir a opção para rodar várias)
##   --days N              horizonte do cenário B (padrão 365)
##   --days-a N            horizonte do cenário A (padrão 60)
##   --inf N               teto de fases do Infinito no cenário A (padrão 100; B vai até Infinite.total())
##   --camp-per-day N      fases novas da campanha por dia (padrão 5)
##   --inf-per-day N       fases novas do Infinito por dia (padrão 5)
##   --out pasta           onde gravar (padrão res://reports/p46)
##   --selftest            roda os testes da ferramenta (§22.9) e sai com 0/1; não grava relatório
##
## Grava reports/p46/estrelas_<build>_<custos>.md e .csv (um par por build x custos, com os
## cenários A e B) e reports/p46/simulacao.md (resumo de tudo o que rodou). Sem data nem tempo no
## corpo. Determinística: sem randi, sem Time; as fases vêm do jogo (LevelLoader + Rules.solve).
##
## Jogador (§22.9): não paga (Curupira sempre emprestado), sem anúncio, sem dica, sem Ajuda;
## vence tudo com o exemplo em Poder 1 (3★ quando o exemplo tem `par` guardiões).
## Dia: (1) Desafio da data; (2) até CAMP_PER_DAY fases novas da campanha; (3) até INF_PER_DAY
## fases novas do Infinito (se liberadas); (4) fim do dia: cada guardião, na ordem fixa, sobe
## estrela enquanto raise_star daria certo.

const Rules = preload("res://scripts/rules.gd")
const Calendar = preload("res://scripts/daily/calendar.gd")
const Guardians = preload("res://scripts/data/guardians.gd")

## PROGRESSAO §22.5 (cópia local).
# P46b: trocar por Daily.DAILY_FRAGMENTS_PER_STAR
const DAILY_FRAGMENTS_PER_STAR := 1
## PROGRESSAO §22.5 (cópia local).
# P46b: trocar por Infinite.FRAGMENTS_PER_WIN
const FRAGMENTS_PER_WIN := 1

const DEFAULT_COSTS := [[10, 25, 50, 100], [10, 30, 80, 200]]
const DAILY_START := "2027-01-01"
const DAILY_CYCLE := 90  # o arquivo do Desafio tem 90 dias; depois o ciclo se repete
const TIER_NAMES := ["Bronze", "Prata", "Ouro", "Platina", "Ultimate"]
const RIO_BOOK := 2
const RIO_GUARDIANS := ["cobra", "boto", "galafuz"]

var _solve_cache := {}  # path -> example (Array): o mesmo exemplo nos dois builds e em todos os custos


func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	var opt := _parse_args(args)
	if opt.has("error"):
		printerr(opt["error"])
		quit(2)
		return
	if bool(opt["selftest"]):
		quit(_selftest(opt))
		return
	var summary: Array = []
	for launch in opt["builds"]:
		var data := _load_data(bool(launch))
		for c in opt["costs"]:
			var costs: Array = c
			var res_a := simulate(data, costs, int(opt["days_a"]), int(opt["inf_a"]),
					int(opt["camp_per_day"]), int(opt["inf_per_day"]))
			var res_b := simulate(data, costs, int(opt["days_b"]), int(data["inf"].size()),
					int(opt["camp_per_day"]), int(opt["inf_per_day"]))
			var rep := {"launch": launch, "costs": costs, "a": res_a, "b": res_b, "opt": opt}
			var name := "estrelas_%s_%s" % [_build_name(bool(launch)), _costs_tag(costs)]
			_write(opt["out"].path_join(name + ".md"), report_md(rep))
			_write(opt["out"].path_join(name + ".csv"), report_csv(rep))
			summary.append(rep)
			print("%s: %s" % [name, " · ".join(_verdict_lines(rep))])
	_write(opt["out"].path_join("simulacao.md"), summary_md(summary))
	print("Relatórios em %s" % opt["out"])
	quit(0)


# --- Cópias locais do que ainda não existe na Economy (P46b) ------------------------------

## PROGRESSAO §22.1 (cópia local; aqui a tabela entra por parâmetro para comparar custos).
# P46b: trocar por Economy.star_cost (a tabela padrão vira Economy.STAR_COSTS)
func _star_cost(stars: int, costs: Array) -> int:
	if stars < 1 or stars > costs.size():
		return -1
	return int(costs[stars - 1])


## PROGRESSAO §22.5 (cópia local).
# P46b: trocar por Economy.fragments_for
func _fragments_for(used: Array, amount: int) -> Dictionary:
	var out := {}
	if amount <= 0:
		return out
	var kinds: Array = []
	for t in used:
		var gid := str(t)
		if Economy.GUARDIAN_ORDER.has(gid) and not kinds.has(gid):
			kinds.append(gid)
	kinds.sort()
	for k in kinds:
		out[k] = amount
	return out


## PROGRESSAO §22.3 (cópia local: as checagens 1-5 de raise_star, sem os textos).
# P46b: trocar por Profile.raise_star(gid) == "" (a ferramenta passa a usar um Profile)
func _can_raise(guardians: Dictionary, gid: String, costs: Array) -> bool:
	if not Economy.visible_guardians().has(gid):
		return false
	var gd: Dictionary = guardians[gid]
	if not bool(gd["unlocked"]):  # pago não comprado e bloqueado: não sobe (§22.4)
		return false
	var stars := int(gd["stars"])
	if stars >= Economy.GUARDIAN_STARS_MAX:
		return false
	return int(gd["fragments"]) >= _star_cost(stars, costs)


# --- Dados do jogo ------------------------------------------------------------------------

## Campanha, Desafio (90 datas) e Infinito do build. Tudo do jogo, nada inventado.
func _load_data(launch: bool) -> Dictionary:
	LevelLoader.launch_override = 1 if launch else 0
	var camp: Array = []
	var levels := LevelLoader.load_game()  # Treino primeiro, como o §10
	for i in levels.size():
		var lv: Dictionary = levels[i]
		var ex := _example(lv)
		var last: bool = i == levels.size() - 1 or int(levels[i + 1]["book"]) != int(lv["book"])
		camp.append({
			"id": str(lv["id"]), "book": int(lv["book"]), "last": last,
			"used": _types(ex), "stars": _stars(ex, int(lv["par"])),
		})
	var daily: Array = []
	for k in DAILY_CYCLE:
		var date := Calendar.add_days(DAILY_START, k)
		var lv := LevelLoader.load_daily(date)
		if lv.has("error"):
			printerr("Desafio %s: %s" % [date, lv["error"]])
			daily.append({"date": date, "used": [], "stars": 0})
			continue
		var ex := _example(lv)
		daily.append({"date": date, "used": _types(ex), "stars": _stars(ex, int(lv["par"]))})
	var inf: Array = []
	for n in range(1, Infinite.total() + 1):
		var lv := LevelLoader.load_infinite(n)
		if lv.has("error"):
			printerr("Infinito %d: %s" % [n, lv["error"]])
			break
		var meta: Dictionary = lv["meta"]
		var ex: Array = meta.get("example", [])  # nunca Rules.solve no Infinito (§22.9)
		inf.append({"n": n, "used": _types(ex), "stars": _stars(ex, int(lv["par"]))})
	var visible: Array = Economy.visible_guardians().duplicate()
	LevelLoader.launch_override = -1
	return {"launch": launch, "camp": camp, "daily": daily, "inf": inf, "visible": visible}


## A mesma chamada do validador para o simulate_free_player (§10).
func _example(lv: Dictionary) -> Array:
	var key := str(lv["path"])
	if not _solve_cache.has(key):
		var r: Dictionary = Rules.solve(lv, 1)
		var ex: Array = r["example"]
		if ex.is_empty():
			printerr("Fase %s sem exemplo em Poder 1 (conta como derrota)." % lv["id"])
		_solve_cache[key] = ex
	var out: Array = _solve_cache[key]
	return out


func _types(example: Array) -> Array:
	var out: Array = []
	for p in example:
		out.append(str(p["type"]))
	return out


## RULES 7 em Poder 1; exemplo vazio = derrota (0).
func _stars(example: Array, par: int) -> int:
	if example.is_empty():
		return 0
	return Rules.stars(true, 1, example.size(), par)


# --- Simulação (pura sobre os dados carregados) ------------------------------------------

## Um cenário. `inf_cap` = teto de fases do Infinito. Devolve números por guardião visível.
func simulate(data: Dictionary, costs: Array, days: int, inf_cap: int, camp_per_day: int,
		inf_per_day: int) -> Dictionary:
	LevelLoader.launch_override = 1 if bool(data["launch"]) else 0  # visible_guardians do build
	var guardians := Economy.fresh_guardians()
	var visible: Array = data["visible"]
	var camp: Array = data["camp"]
	var daily: Array = data["daily"]
	var inf: Array = data["inf"]
	inf_cap = mini(inf_cap, inf.size())
	var src := {}
	var star_day := {}
	for gid in Economy.GUARDIAN_ORDER:
		src[gid] = {"camp": 0, "daily": 0, "inf": 0}
		star_day[gid] = [0, 0, 0, 0, 0, 0]  # índice = ★; 0 = não chegou
	var books_done := {}
	var inf_at_book := {}  # book -> fragmentos do Infinito por guardião quando o capítulo acabou
	var camp_i := 0
	var inf_n := 0
	var camp_end_day := -1
	var inf_open_day := -1
	var stars_camp_end := {}
	for d in range(1, days + 1):
		# (1) Desafio da data
		var dd: Dictionary = daily[(d - 1) % daily.size()]
		_gain(guardians, src, _fragments_for(dd["used"], DAILY_FRAGMENTS_PER_STAR * int(dd["stars"])), "daily")
		Economy.apply_unlocks(guardians, -1)
		# (2) campanha
		var k := 0
		while k < camp_per_day and camp_i < camp.size():
			var e: Dictionary = camp[camp_i]
			var r := Economy.rewards_for({
				"id": e["id"], "mode": Economy.MODE_PROGRESSION, "win": int(e["stars"]) > 0,
				"stars": int(e["stars"]), "best_stars": 0, "used": e["used"], "gold": 0, "best_gold": 0,
			})
			_gain(guardians, src, r["fragments"], "camp")
			var chapter: int = int(e["book"]) if bool(e["last"]) and int(e["stars"]) > 0 else -1
			Economy.apply_unlocks(guardians, chapter)
			if chapter >= 0:
				books_done[chapter] = true
				var snap := {}
				for gid in Economy.GUARDIAN_ORDER:
					snap[gid] = int(src[gid]["inf"])
				inf_at_book[chapter] = snap
			camp_i += 1
			k += 1
		if camp_i == camp.size() and camp_end_day < 0:
			camp_end_day = d
		# (3) Infinito: uma entrada de energia por dia (§19), INFINITO §6
		k = 0
		while k < inf_per_day and inf_n < inf_cap:
			var n := inf_n + 1
			if not books_done.has(1) or not books_done.has(Infinite.required_book(n)):
				break
			if inf_open_day < 0:
				inf_open_day = d
			var ie: Dictionary = inf[n - 1]
			if int(ie["stars"]) > 0:
				_gain(guardians, src, _fragments_for(ie["used"], FRAGMENTS_PER_WIN), "inf")
				Economy.apply_unlocks(guardians, -1)
			inf_n += 1
			k += 1
		# (4) fim do dia: sobe estrela enquanto der (o dia registrado é o mais cedo possível)
		for gid in visible:
			while _can_raise(guardians, gid, costs):
				var gd: Dictionary = guardians[gid]
				gd["fragments"] = int(gd["fragments"]) - _star_cost(int(gd["stars"]), costs)
				gd["stars"] = int(gd["stars"]) + 1
				star_day[gid][int(gd["stars"])] = d
		if d == camp_end_day:
			for gid in visible:
				stars_camp_end[gid] = int(guardians[gid]["stars"])
	var rows: Array = []
	for gid in visible:
		var gd: Dictionary = guardians[gid]
		var s: Dictionary = src[gid]
		var total := int(s["camp"]) + int(s["daily"]) + int(s["inf"])
		var row := {
			"gid": gid, "paid": Economy.is_paid(gid), "unlocked": bool(gd["unlocked"]),
			"camp": int(s["camp"]), "daily": int(s["daily"]), "inf": int(s["inf"]), "total": total,
			"stars_camp_end": int(stars_camp_end.get(gid, 0)), "days": star_day[gid].duplicate(),
			"stars_end": int(gd["stars"]), "fragments_end": int(gd["fragments"]),
			"if_bought": _stars_if_spent(int(gd["stars"]), int(gd["fragments"]), costs),
		}
		rows.append(row)
	LevelLoader.launch_override = -1
	return {
		"days": days, "inf_cap": inf_cap, "camp_end_day": camp_end_day, "inf_open_day": inf_open_day,
		"inf_played": inf_n, "rows": rows, "inf_at_book": inf_at_book,
		"camp_per_day": camp_per_day, "inf_per_day": inf_per_day,
	}


func _gain(guardians: Dictionary, src: Dictionary, frags: Dictionary, key: String) -> void:
	Economy.add_fragments(guardians, frags)
	for gid in frags:
		if src.has(gid):
			src[gid][key] = int(src[gid][key]) + int(frags[gid])


## Curupira: ★ se fosse comprado no último dia e gastasse tudo o que juntou.
func _stars_if_spent(stars: int, fragments: int, costs: Array) -> int:
	while stars < Economy.GUARDIAN_STARS_MAX and fragments >= _star_cost(stars, costs):
		fragments -= _star_cost(stars, costs)
		stars += 1
	return stars


# --- Metas (só informam) -----------------------------------------------------------------

func metas(rep: Dictionary) -> Array:
	var a: Dictionary = rep["a"]
	var b: Dictionary = rep["b"]
	var out: Array = []
	var car_a: Dictionary = _row(a, "caramelo")
	var m1 := int(car_a["stars_camp_end"]) >= 3
	out.append({"name": "Meta 1", "ok": m1, "text": "Caramelo ≥ Ouro no dia em que a campanha acaba (A, dia %d): %s" % [
		int(a["camp_end_day"]), _tier_label(int(car_a["stars_camp_end"]))]})
	var below: Array = []
	for r in a["rows"]:
		var row: Dictionary = r
		if bool(row["paid"]):
			continue
		var silver := int(row["days"][2])
		if silver == 0 or silver > int(a["days"]):
			below.append(_name(row["gid"]))
	out.append({"name": "Meta 2", "ok": below.is_empty(), "text": "todo grátis ≥ Prata no dia %d (A)%s" % [
		int(a["days"]), "" if below.is_empty() else ": abaixo " + ", ".join(below)]})
	var early: Array = []
	for r in b["rows"]:
		var row: Dictionary = r
		var u := int(row["days"][5])
		if u > 0 and u < 90:
			early.append("%s (dia %d)" % [_name(row["gid"]), u])
	var car_b: Dictionary = _row(b, "caramelo")
	var car_u := int(car_b["days"][5])
	var m3 := early.is_empty() and car_u > 0 and car_u <= 365
	var t3 := "ninguém Ultimate antes do dia 90 e Caramelo Ultimate até o 365 (B): Caramelo %s" % (
			"dia %d" % car_u if car_u > 0 else "não chega")
	if not early.is_empty():
		t3 += "; antes do 90: " + ", ".join(early)
	out.append({"name": "Meta 3", "ok": m3, "text": t3})
	return out


func _verdict_lines(rep: Dictionary) -> Array:
	var out: Array = []
	for m in metas(rep):
		out.append("%s %s" % [m["name"], "OK" if bool(m["ok"]) else "FALHA"])
	return out


func _row(res: Dictionary, gid: String) -> Dictionary:
	for r in res["rows"]:
		var row: Dictionary = r
		if row["gid"] == gid:
			return row
	return {}


# --- Relatórios --------------------------------------------------------------------------

func report_md(rep: Dictionary) -> String:
	var costs: Array = rep["costs"]
	var a: Dictionary = rep["a"]
	var b: Dictionary = rep["b"]
	var lines: Array = []
	lines.append("# Estrelas do guardião — simulação (PROGRESSAO §22.9)")
	lines.append("")
	lines.append("- Build: **%s**" % ("lançamento (caps. 0–2, Infinito até %d)" % b["inf_cap"] if bool(rep["launch"]) else "normal (caps. 0–3, Infinito até %d)" % b["inf_cap"]))
	lines.append("- Custos para subir (★1→2, 2→3, 3→4, 4→5): **%s** (total até Ultimate: %d)" % [
			_costs_text(costs), _sum(costs)])
	lines.append("- Dia: Desafio da data; até %d fases novas da campanha; até %d fases novas do Infinito; sobe estrela no fim do dia." % [
			int(a["camp_per_day"]), int(a["inf_per_day"])])
	lines.append("- Desafio: data = 2027-01-01 + ((dia − 1) mod 90). O ciclo de 90 dias existe só porque o arquivo do Desafio tem 90 dias.")
	lines.append("- Jogador: não paga (Curupira emprestado), sem anúncio, dica nem Ajuda; vence com o exemplo do solucionador em Poder 1.")
	lines.append("")
	for key in ["a", "b"]:
		var res: Dictionary = rep[key]
		lines.append("## Cenário %s — %s" % [key.to_upper(), "campanha + %d dias de Desafio + %d fases do Infinito" % [res["days"], res["inf_cap"]] if key == "a" else "%d dias jogando todo dia (Infinito até %d)" % [res["days"], res["inf_cap"]]])
		lines.append("")
		lines.append("Campanha acaba no dia %d · Infinito abre no dia %d · fases do Infinito jogadas: %d." % [
				res["camp_end_day"], res["inf_open_day"], res["inf_played"]])
		lines.append("")
		lines.append("| Guardião | Frag. campanha | Frag. Desafio | Frag. Infinito | Total ganho | ★ no fim da campanha | Dia Prata | Dia Ouro | Dia Platina | Dia Ultimate | ★ no fim |")
		lines.append("| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |")
		var notes: Array = []
		for r in res["rows"]:
			var row: Dictionary = r
			var cells: Array = [_name(row["gid"]), row["camp"], row["daily"], row["inf"], row["total"],
					row["stars_camp_end"]]
			for s in range(2, 6):
				cells.append(_day_cell(row, s))
			cells.append(row["stars_end"])
			lines.append("| " + " | ".join(cells.map(func(c): return str(c))) + " |")
			if bool(row["paid"]) and not bool(row["unlocked"]):
				notes.append("%s: ★ se comprasse no último dia: %d (%d fragmentos juntados)." % [
						_name(row["gid"]), row["if_bought"], row["total"]])
		lines.append("")
		for nt in notes:
			lines.append("- " + nt)
		lines.append("")
	lines.append("## Metas (só informam)")
	lines.append("")
	for m in metas(rep):
		lines.append("- **%s %s** — %s" % [m["name"], "OK" if bool(m["ok"]) else "FALHA", m["text"]])
	var no_ult: Array = []
	for r in b["rows"]:
		var row: Dictionary = r
		if int(row["days"][5]) == 0:
			no_ult.append(_name(row["gid"]))
	lines.append("- Informativo: sem Ultimate em %d dias (B): %s." % [b["days"], ", ".join(no_ult) if not no_ult.is_empty() else "ninguém"])
	lines.append("")
	return "\n".join(lines)


func report_csv(rep: Dictionary) -> String:
	var lines: Array = ["cenario,guardiao,frag_campanha,frag_desafio,frag_infinito,total_ganho,estrelas_fim_campanha,dia_prata,dia_ouro,dia_platina,dia_ultimate,estrelas_fim"]
	for key in ["a", "b"]:
		var res: Dictionary = rep[key]
		for r in res["rows"]:
			var row: Dictionary = r
			var cells: Array = [key.to_upper(), row["gid"], row["camp"], row["daily"], row["inf"],
					row["total"], row["stars_camp_end"]]
			for s in range(2, 6):
				cells.append(_day_cell(row, s, true))
			cells.append(row["stars_end"])
			lines.append(",".join(cells.map(func(c): return str(c))))
	return "\n".join(lines) + "\n"


## Resumo de todas as rodadas: veredito e tabela compacta (★ fim da campanha e dias no B).
func summary_md(reps: Array) -> String:
	var lines: Array = ["# Simulação das estrelas do guardião (P46, PROGRESSAO §22.9)", ""]
	lines.append("Proposta, ainda não em vigor. Ferramenta: `bash tools/godot.sh stars`. Detalhe por build e custo em `estrelas_<build>_<custos>.md`/`.csv`.")
	lines.append("")
	lines.append("## Metas")
	lines.append("")
	lines.append("| Build | Custos | Meta 1 | Meta 2 | Meta 3 |")
	lines.append("| --- | --- | --- | --- | --- |")
	for rep in reps:
		var ms: Array = metas(rep)
		var cells: Array = [_build_name(bool(rep["launch"])), _costs_text(rep["costs"])]
		for m in ms:
			cells.append("OK" if bool(m["ok"]) else "FALHA")
		lines.append("| " + " | ".join(cells) + " |")
	lines.append("")
	for rep in reps:
		lines.append("## %s · %s" % [_build_name(bool(rep["launch"])), _costs_text(rep["costs"])])
		lines.append("")
		var a: Dictionary = rep["a"]
		var b: Dictionary = rep["b"]
		lines.append("Campanha acaba no dia %d; Infinito abre no dia %d. A = %d dias, %d fases do Infinito; B = %d dias, %d fases do Infinito." % [
				a["camp_end_day"], a["inf_open_day"], a["days"], a["inf_played"], b["days"], b["inf_played"]])
		lines.append("")
		lines.append("| Guardião | ★ fim campanha | ★ dia %d (A) | Prata (B) | Ouro (B) | Platina (B) | Ultimate (B) | Total ganho (B) |" % a["days"])
		lines.append("| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |")
		for i in a["rows"].size():
			var ra: Dictionary = a["rows"][i]
			var rb: Dictionary = b["rows"][i]
			var cells: Array = [_name(ra["gid"]), ra["stars_camp_end"], ra["stars_end"]]
			for s in range(2, 6):
				cells.append(_day_cell(rb, s))
			cells.append(rb["total"])
			lines.append("| " + " | ".join(cells.map(func(c): return str(c))) + " |")
		lines.append("")
		for m in metas(rep):
			lines.append("- **%s %s** — %s" % [m["name"], "OK" if bool(m["ok"]) else "FALHA", m["text"]])
		lines.append("")
	return "\n".join(lines)


func _day_cell(row: Dictionary, s: int, csv := false) -> String:
	if bool(row["paid"]) and not bool(row["unlocked"]):
		return "emprestado"
	var d := int(row["days"][s])
	if d == 0:
		return "" if csv else "—"
	return str(d)


func _name(gid: String) -> String:
	var g: Dictionary = Guardians.GUARDIANS.get(gid, {})
	return str(g.get("name", gid))


func _tier_label(stars: int) -> String:
	return "%d★ %s" % [stars, TIER_NAMES[clampi(stars, 1, 5) - 1]]


func _build_name(launch: bool) -> String:
	return "lancamento" if launch else "normal"


func _costs_tag(costs: Array) -> String:
	return "-".join(costs.map(func(c): return str(c)))


func _costs_text(costs: Array) -> String:
	return "/".join(costs.map(func(c): return str(c)))


func _sum(costs: Array) -> int:
	var t := 0
	for c in costs:
		t += int(c)
	return t


func _write(path: String, text: String) -> void:
	DirAccess.make_dir_recursive_absolute(path.get_base_dir())
	var f := FileAccess.open(path, FileAccess.WRITE)
	if f == null:
		printerr("Não consegui gravar %s" % path)
		return
	f.store_string(text)
	f.close()


# --- Linha de comando --------------------------------------------------------------------

func _parse_args(args: PackedStringArray) -> Dictionary:
	var opt := {
		"builds": [false, true], "costs": [], "days_a": 60, "days_b": 365, "inf_a": 100,
		"camp_per_day": 5, "inf_per_day": 5, "out": ProjectSettings.globalize_path("res://reports/p46"),
		"selftest": false,
	}
	var i := 0
	while i < args.size():
		var a := args[i]
		var v := args[i + 1] if i + 1 < args.size() else ""
		match a:
			"--normal": opt["builds"] = [false]
			"--launch": opt["builds"] = [true]
			"--selftest": opt["selftest"] = true
			"--costs", "--days", "--days-a", "--inf", "--camp-per-day", "--inf-per-day", "--out":
				if v == "":
					return {"error": "%s precisa de um valor." % a}
				i += 1
				match a:
					"--costs":
						var c: Array = []
						for part in v.split(","):
							if not part.is_valid_int() or int(part) < 1:
								return {"error": "--costs: use 4 inteiros positivos, ex.: 10,25,50,100"}
							c.append(int(part))
						if c.size() != Economy.GUARDIAN_STARS_MAX - 1:
							return {"error": "--costs: use 4 inteiros positivos, ex.: 10,25,50,100"}
						opt["costs"].append(c)
					"--out":
						opt["out"] = ProjectSettings.globalize_path(v) if v.begins_with("res://") else v
					_:
						if not v.is_valid_int() or int(v) < 0:
							return {"error": "%s precisa de um inteiro ≥ 0." % a}
						opt[{"--days": "days_b", "--days-a": "days_a", "--inf": "inf_a",
								"--camp-per-day": "camp_per_day", "--inf-per-day": "inf_per_day"}[a]] = int(v)
			_:
				return {"error": "Opção desconhecida: %s" % a}
		i += 1
	if opt["costs"].is_empty():
		opt["costs"] = DEFAULT_COSTS.duplicate(true)
	return opt


# --- Testes da ferramenta (§22.9), fora do gate -------------------------------------------

func _selftest(opt: Dictionary) -> int:
	var fails: Array = []
	var checks := 0
	for launch in [false, true]:
		var data := _load_data(launch)
		var tag := _build_name(launch)
		var c1: Array = DEFAULT_COSTS[0]
		var c2: Array = DEFAULT_COSTS[1]
		var runs: Array = []
		for c in [c1, c2]:
			var a := simulate(data, c, int(opt["days_a"]), int(opt["inf_a"]), int(opt["camp_per_day"]), int(opt["inf_per_day"]))
			var b := simulate(data, c, int(opt["days_b"]), data["inf"].size(), int(opt["camp_per_day"]), int(opt["inf_per_day"]))
			runs.append({"launch": launch, "costs": c, "a": a, "b": b, "opt": opt})
		# 1. duas execuções = o mesmo relatório
		var again := {"launch": launch, "costs": c1, "opt": opt,
				"a": simulate(data, c1, int(opt["days_a"]), int(opt["inf_a"]), int(opt["camp_per_day"]), int(opt["inf_per_day"])),
				"b": simulate(data, c1, int(opt["days_b"]), data["inf"].size(), int(opt["camp_per_day"]), int(opt["inf_per_day"]))}
		checks += 1
		if report_md(runs[0]) != report_md(again) or report_csv(runs[0]) != report_csv(again):
			fails.append("%s: duas execuções deram relatórios diferentes" % tag)
		# 2. --costs muda só as colunas de dia/★ (fragmentos ganhos, dia da campanha e do Infinito iguais)
		for key in ["a", "b"]:
			var r1: Dictionary = runs[0][key]
			var r2: Dictionary = runs[1][key]
			checks += 1
			for f in ["camp_end_day", "inf_open_day", "inf_played"]:
				if r1[f] != r2[f]:
					fails.append("%s %s: %s mudou com os custos" % [tag, key, f])
			for i in r1["rows"].size():
				for f in ["gid", "camp", "daily", "inf", "total", "unlocked"]:
					if r1["rows"][i][f] != r2["rows"][i][f]:
						fails.append("%s %s: %s.%s mudou com os custos" % [tag, key, r1["rows"][i]["gid"], f])
		for run in runs:
			for key in ["a", "b"]:
				var res: Dictionary = run[key]
				var where := "%s %s %s" % [tag, _costs_text(run["costs"]), key]
				# 3. antes do Rio vencido, Cobra, Boto e Galafuz têm 0 fragmento do Infinito
				checks += 1
				var at: Dictionary = res["inf_at_book"]
				if not at.has(RIO_BOOK):
					fails.append("%s: o Rio não acabou no horizonte" % where)
				else:
					for gid in RIO_GUARDIANS:
						if int(at[RIO_BOOK][gid]) != 0:
							fails.append("%s: %s com %d fragmentos do Infinito antes do Rio" % [where, gid, at[RIO_BOOK][gid]])
				if int(res["inf_played"]) == 0:
					fails.append("%s: o Infinito não foi jogado" % where)
				for r in res["rows"]:
					var row: Dictionary = r
					# 4. o Curupira nunca sobe
					if row["gid"] == "curupira":
						checks += 1
						if int(row["stars_end"]) != 1 or row["days"] != [0, 0, 0, 0, 0, 0]:
							fails.append("%s: o Curupira subiu" % where)
					# 5. Prata ≤ Ouro ≤ Platina ≤ Ultimate (quem não chega fica depois de todos)
					checks += 1
					var prev := 0
					for s in range(2, 6):
						var dv := int(row["days"][s])
						var eff := dv if dv > 0 else 1 << 30
						if eff < prev:
							fails.append("%s: %s com dias fora de ordem %s" % [where, row["gid"], str(row["days"])])
							break
						prev = eff
	for f in fails:
		print("FALHOU " + str(f))
	print("SIMULATE_STARS SELFTEST: %d verificações, %d falhas" % [checks, fails.size()])
	return 0 if fails.is_empty() else 1
