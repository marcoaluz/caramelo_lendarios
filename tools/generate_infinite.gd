extends "res://tools/generate_daily.gd"
## Gerador do Modo Infinito (P26). Especificação: docs/INFINITO.md (fonte única; seções citadas
## como §). 300 fases por semente, geradas no PC e lidas pelo jogo; o aparelho nunca gera nem
## resolve fase do Infinito.
##
## Uso:
##   bash tools/godot.sh infinite <semente> [<n>] [--out <pasta>] [--verbose]
##       gera as fases 1..n (padrão 300) em <pasta>/bloco_<semente>.json (padrão res://data/infinite)
##   bash tools/godot.sh infinite --check [<semente>] [--out <pasta>] [--quick]
##       confere o bloco (§4.7) e sai com 1 se algo falhar. `bash tools/godot.sh validate` roda
##       isto (sem --quick) depois das fases dos capítulos (§5.3; ~56 s, abaixo dos 60 s do teto).
##       --quick: sem busca (esquema, ids, campos da faixa, meta.hash, repetição), a saída prevista
##       se o validate passar de 60 s a mais no gate
##   bash tools/godot.sh infinite --calibrate [<k>]
##       mede trabalho x tempo do solve completo (calibração do WORK_CAP, §4.5); não grava nada
##
## Herda de tools/generate_daily.gd (e este de generate_levels.gd) sem mudar nada lá:
## _random_level (modo construtivo), _evaluate (sobrescrito aqui só para somar o teto de trabalho
## no fim), _tighten, _all_placeable, _key_hash, _fnv, _ints, _solutions_of_size, _features.
##
## ---------------------------------------------------------------- determinismo (§4.2)
## Fases geradas em ordem (n = 1, 2, ...). Tentativa t da fase n: RandomNumberGenerator novo com
## seed = _fnv("inf:<semente>:<n>:<t>"). Ordem fixa dos sorteios de uma tentativa (_inf_spec):
##   1. g1: índice em NEW do conteúdo (ordem alfabética; sem o Curupira na Mata com par 1);
##   2. resto da mão: pop_at de POOL (alfabética, sem g1), um a um, até o tamanho da faixa;
##      a mão é então ordenada pela ordem de ação (Rules.order_index);
##   3. quem sobra (só com folga 1): índice na mão (ordem de ação) sem g1;
##   4. invasores, um a um: índice na lista do conteúdo (alfabética) filtrada (§3 regras 5-6);
##   5. período: randi_range(0, 1) só se o Lobisomem está na mão;
##   6. mapa e posições: _random_level(rng, spec, true).
## Entrada = semente + n + fases da campanha (LevelLoader.load_game) + data/daily/*.json, menos os
## *_lancamento.json de outro build (§9; só para "sem repetição"). Listas de sorteio são constantes; nada itera Dictionary para sortear; nenhuma
## decisão lê o relógio (o tempo só é medido e impresso). A fase k só depende das fases 1..k-1,
## então rodar com n = 10 dá as mesmas 10 primeiras de n = 300. O arquivo não tem tempo nenhum.
##
## ---------------------------------------------------------------- filtros (§4.4)
## Os de _evaluate de generate_daily (Rules.solve / Rules.solutions / Rules.resolve):
##   RULES 10.2 (nada vence com par - 1), 1 a 3 soluções de tamanho par em Poder 1 (4..30: aperto),
##   RULES 10.4 (margem 25 em Poder 2; Poder 2 economiza no máximo 1).
## Mais, só para a candidata que passou em todos (aqui, em _evaluate):
##   âncora (§3 regra 4): g1 nunca é o que sobra, ou seja, NENHUMA solução de tamanho par em Poder 1
##   fica sem ele (_wins_without, com Rules.solutions). Só há o que conferir com folga: sem folga a
##   solução usa a mão inteira. O --check refaz o sorteio (meta.generator) para saber quem é g1;
##   teto de trabalho (§4.5):Rules.solve_work(lv, 1, WORK_CAP) e Rules.solve_work(lv, 2, WORK_CAP)
##   (a mesma busca de Rules.solve(lv, P) completo, a que o validador faz) não podem passar de
##   WORK_CAP. O contador é determinístico (passos de guardião da busca; ver Rules._tick); o
##   relógio só entra no relatório.
## E, fora de _evaluate: esquema (LevelLoader.validate), mão com casa para todos
## (_all_placeable), sem repetição (_key_hash antes e depois do aperto) contra o bloco, a campanha
## e o Desafio do Dia.
## No --check, as fases 1..LAUNCH_TOTAL também precisam servir ao build de lançamento (§9): só os
## 9 guardiões, sem influencer, período dia.
##
## ---------------------------------------------------------------- WORK_CAP (§4.5)
## Calibrado com `infinite --calibrate` (registro em docs/DECISOES.md): pior razão ms/trabalho
## medida nas fases do jogo, do Desafio e em candidatas de mão 3-4 do Interior, com folga, para que
## todo solve com trabalho <= WORK_CAP leve <= SOLVE_CAP_S no PC de referência.

const LevelLoaderScript = preload("res://scripts/level_loader.gd")

## INFINITO §1 (espelho das constantes de `Infinite`; o gerador não depende do script do jogo).
const INF_SEED := 1
const TOTAL := 300
const LAUNCH_TOTAL := 200  # §9: o lançamento joga as fases 1..200 deste mesmo bloco
const BAND_SIZE := 25
const MAX_SOLS := 3
const MARGIN_CAP := 25
const MAX_TRIES := 4000
const SOLVE_CAP_S := 5
const ROOT := "res://data/infinite"
const INF_FORMAT := 1
## Teto de trabalho determinístico (ver cabeçalho e docs/DECISOES.md).
const WORK_CAP := 25000

## §2: faixa -> mão, par, invasores, conteúdo (1 Mata, 2 Rio, 3 Interior). Índice 0 sem uso.
const BANDS := [
	{},
	{"hand": 1, "par": 1, "enemies": 2, "content": 1},
	{"hand": 1, "par": 1, "enemies": 3, "content": 1},
	{"hand": 2, "par": 1, "enemies": 3, "content": 1},
	{"hand": 2, "par": 2, "enemies": 3, "content": 1},
	{"hand": 2, "par": 2, "enemies": 3, "content": 2},
	{"hand": 3, "par": 2, "enemies": 3, "content": 2},
	{"hand": 3, "par": 2, "enemies": 4, "content": 2},
	{"hand": 3, "par": 3, "enemies": 4, "content": 2},
	{"hand": 3, "par": 3, "enemies": 4, "content": 3},
	{"hand": 4, "par": 3, "enemies": 4, "content": 3},
	{"hand": 4, "par": 3, "enemies": 5, "content": 3},
	{"hand": 4, "par": 3, "enemies": 6, "content": 3},
]
## §3, listas em ordem alfabética fixa. Sem ET de Varginha e sem chefes.
const MATA_POOL := ["batatao", "boitata", "caramelo", "curupira", "iara", "saci"]
const RIO_POOL := ["batatao", "boitata", "boto", "caramelo", "cobra", "curupira", "galafuz", "iara", "saci"]
const INTERIOR_POOL := ["batatao", "boitata", "boto", "caramelo", "cobra", "curupira", "galafuz", "iara",
	"lobisomem", "mae_de_ouro", "mula", "saci"]
const CONTENT := [
	{},
	{"name": "Mata", "pool": MATA_POOL, "new": MATA_POOL,
		"enemies1": ["grileiro", "lenhador", "turista"], "enemies": ["grileiro", "lenhador", "trator", "turista"]},
	{"name": "Rio", "pool": RIO_POOL, "new": ["boto", "cobra", "galafuz"],
		"enemies": ["drone", "garimpeiro", "grileiro", "lenhador", "trator", "turista"]},
	{"name": "Interior", "pool": INTERIOR_POOL, "new": ["lobisomem", "mae_de_ouro", "mula"],
		"enemies": ["drone", "garimpeiro", "grileiro", "influencer", "lenhador", "trator", "turista"]},
]
const AQUATIC := ["cobra", "galafuz", "iara"]

var _out := ROOT
var _quick := false


func _initialize() -> void:
	LevelLoader.launch_override = 0  # o bloco é o mesmo nos dois builds: campanha inteira (§9)
	var args: Array = Array(OS.get_cmdline_user_args())
	if args.has("--verbose"):
		_verbose = true
		args.erase("--verbose")
	if args.has("--quick"):
		_quick = true
		args.erase("--quick")
	var oi := args.find("--out")
	if oi != -1:
		if oi + 1 >= args.size():
			print("ERRO: --out precisa de uma pasta.")
			quit(2)
			return
		_out = String(args[oi + 1])
		args.remove_at(oi + 1)
		args.remove_at(oi)
	if not args.is_empty() and String(args[0]) == "--check":
		var s := INF_SEED
		if args.size() > 1 and String(args[1]).is_valid_int():
			s = int(args[1])
		quit(_check_block(s))
		return
	if not args.is_empty() and String(args[0]) == "--calibrate":
		quit(_calibrate(int(args[1]) if args.size() > 1 and String(args[1]).is_valid_int() else 40))
		return
	if args.is_empty() or not String(args[0]).is_valid_int() or (args.size() > 1 and not String(args[1]).is_valid_int()):
		print("Uso: bash tools/godot.sh infinite <semente> [<n>] [--out <pasta>] [--verbose]  |  infinite --check [<semente>] [--out <pasta>] [--quick]  |  infinite --calibrate [<k>]")
		quit(2)
		return
	var count := int(args[1]) if args.size() > 1 else TOTAL
	if count < 1 or count > TOTAL:
		print("ERRO: <n> de 1 a %d." % TOTAL)
		quit(2)
		return
	quit(_generate_block(int(args[0]), count))


static func band_of(n: int) -> int:
	return floori((n - 1) / float(BAND_SIZE)) + 1


static func inf_id(n: int) -> String:
	return "inf-%04d" % n


func _block_path(s: int) -> String:
	return _out.path_join("bloco_%d.json" % s)


# ---------------------------------------------------------------- geração

func _generate_block(s: int, count: int) -> int:
	var seen := _known_hashes()  # hash -> origem (campanha e desafio)
	var t_all := Time.get_ticks_msec()
	var levels: Array = []
	var rows: Array = []
	var cap_by_band := {}  # faixa -> candidatas descartadas pelo teto de trabalho
	for n in range(1, count + 1):
		var t0 := Time.get_ticks_msec()
		var st := {"tries": 0, "reasons": {}, "stages": {}}
		var res := _make_level(s, n, seen, st)
		var ms := Time.get_ticks_msec() - t0
		var reasons: Dictionary = st["reasons"]
		var b := band_of(n)
		cap_by_band[b] = int(cap_by_band.get(b, 0)) + int(reasons.get("teto_trabalho", 0))
		if res.is_empty():
			print("ERRO: fase %d sem fase em %d tentativas; recusas=%s" % [n, MAX_TRIES, _fmt_reasons(reasons)])
			return 1
		var lv: Dictionary = res["level"]
		seen[_key_hash(lv)] = String(lv["id"])
		levels.append(lv)
		var meta: Dictionary = lv["meta"]
		print("%s f%d mão=%s par=%d inv=%s sol=%d nv2=%d tent=%d %d ms | solve P1 %d ms (w %d), P2 %d ms (w %d)" % [
			lv["id"], b, ",".join(lv["hand"]), lv["par"], ",".join((lv["enemies"] as Array).map(func(e): return e["type"])),
			meta["solutions_nv1"], meta["wins_nv2"], st["tries"], ms, res["ms1"], res["work1"], res["ms2"], res["work2"]])
		if _verbose:
			print("    recusas=%s" % _fmt_reasons(reasons))
		rows.append({"id": lv["id"], "band": b, "ms": ms, "tries": st["tries"], "ms1": res["ms1"], "ms2": res["ms2"],
			"work1": res["work1"], "work2": res["work2"], "cap": int(reasons.get("teto_trabalho", 0))})
	var total := Time.get_ticks_msec() - t_all
	if not _write_block(s, levels):
		return 1
	_print_report(rows, cap_by_band, total)
	_print_band_table(levels)
	return 0


## Fase n do bloco, ou {} se esgotar as tentativas. Devolve {"level", "ms1", "ms2", "work1", "work2"}.
func _make_level(s: int, n: int, seen: Dictionary, st: Dictionary) -> Dictionary:
	var b := band_of(n)
	var band: Dictionary = BANDS[b]
	var reasons: Dictionary = st["reasons"]
	var stages: Dictionary = st["stages"]
	for t in range(1, MAX_TRIES + 1):
		st["tries"] = t
		var rng := RandomNumberGenerator.new()
		rng.seed = _fnv("inf:%d:%d:%d" % [s, n, t])
		var spec := _inf_spec(rng, n, band)
		var lv := _random_level(rng, spec, true)
		if lv.is_empty():
			_count(reasons, "sorteio")
			continue
		lv["hand"] = (spec["full_hand"] as Array).duplicate()
		if not _all_placeable(lv):
			_count(reasons, "guardiao_sem_casa")
			continue
		if seen.has(_key_hash(lv)):
			_count(reasons, "repetida")
			continue
		var many: Array = []
		var res := _evaluate(lv, spec, reasons, stages, many)
		if res.is_empty() and not many.is_empty():
			res = _tighten(lv, spec, reasons, stages, many)
			if not res.is_empty():
				lv = res["lv"]
		if res.is_empty():
			continue
		if seen.has(_key_hash(lv)):  # o aperto mudou o mapa
			_count(reasons, "repetida")
			continue
		var rec := _inf_record(s, n, t, band, lv, res)
		var err := LevelLoaderScript.validate(rec)
		if err != "":
			_count(reasons, "esquema")
			print("AVISO: %s tentativa %d com esquema inválido: %s" % [inf_id(n), t, err])
			continue
		return {"level": rec, "ms1": res["ms1"], "ms2": res["ms2"], "work1": res["work1"], "work2": res["work2"]}
	return {}


## Spec de uma tentativa (formato de generate_levels, como _day_spec do Desafio). Ordem fixa dos
## sorteios no cabeçalho.
func _inf_spec(rng: RandomNumberGenerator, n: int, band: Dictionary) -> Dictionary:
	var content: Dictionary = CONTENT[int(band["content"])]
	var size: int = band["hand"]
	var par: int = band["par"]
	var anchors: Array = (content["new"] as Array).duplicate()
	if int(band["content"]) == 1 and par == 1:
		anchors.erase("curupira")  # §3.4: passivo, não fere sozinho
	var g1: String = anchors[rng.randi_range(0, anchors.size() - 1)]
	var pool: Array = (content["pool"] as Array).duplicate()
	pool.erase(g1)
	var hand: Array = [g1]
	while hand.size() < size:
		hand.append(pool.pop_at(rng.randi_range(0, pool.size() - 1)))
	hand.sort_custom(func(a, b): return Rules.order_index(a) < Rules.order_index(b))
	var acting: Array = hand.duplicate()
	if size > par:  # folga 1: quem sobra nunca é o g1 (§3.4)
		var opts: Array = hand.duplicate()
		opts.erase(g1)
		acting.erase(opts[rng.randi_range(0, opts.size() - 1)])
	var water := false
	for g in hand:
		if AQUATIC.has(g):
			water = true
	# §3.6: Drone só leva dano de Saci e Batatão (RULES 5.3), então precisa de um deles agindo;
	# Garimpeiro só com rio no mapa (= guardião aquático na mão, §3.7).
	var can_drone := acting.has("saci") or acting.has("batatao")
	var types: Array = content["enemies1"] if size == 1 and content.has("enemies1") else content["enemies"]
	var enemies: Array = []
	for _k in int(band["enemies"]):
		var opts2: Array = []
		for e in types:
			if e == "drone" and not can_drone:
				continue
			if e == "garimpeiro" and not water:
				continue
			if ONE_OF.has(e) and enemies.has(e):
				continue
			opts2.append(e)
		enemies.append(opts2[rng.randi_range(0, opts2.size() - 1)])
	var period := "dia"
	if hand.has("lobisomem") and rng.randi_range(0, 1) == 1:
		period = "noite"
	var spec := {
		"id": inf_id(n), "name": "Fase %d" % n, "hand": acting, "full_hand": hand, "anchor": g1, "enemies": enemies,
		"period": period, "river": 0, "rock_density": [1, 5], "trail": [3, 5] if hand.has("boitata") else 0,
		"enemies_on_trail": 1 if acting.has("boitata") else 0,
		"par_target": par, "sol_nv1": [1, MAX_SOLS], "margin_cap": MARGIN_CAP,
	}
	if water:
		spec["water"] = [3, 6]
		spec["water_blobs"] = [1, 2]
		spec["enemies_on_river"] = [0, 1]
	return spec


## _evaluate do Desafio (passos 2-5, teto de 3 soluções vem de DAILY_MAX_SOLS = MAX_SOLS) e, se
## aceita, a âncora (§3 regra 4) e o teto de trabalho (§4.5) com a mesma busca completa que o
## validador faz. Também é o que _tighten chama, então toda versão apertada passa pelos dois.
func _evaluate(lv: Dictionary, spec: Dictionary, reasons: Dictionary, stages: Dictionary, many: Array) -> Dictionary:
	var res := super._evaluate(lv, spec, reasons, stages, many)
	if res.is_empty():
		return res
	if _wins_without(lv, String(spec["anchor"]), int(spec["par_target"])):
		_count(reasons, "ancora_sobra")
		return {}
	for pw in [1, 2]:
		var t0 := Time.get_ticks_usec()
		var r := Rules.solve_work(lv, pw, WORK_CAP)
		var ms := int((Time.get_ticks_usec() - t0) / 1000)
		_stage(stages, "6_teto_P%d" % pw, Time.get_ticks_msec() - ms)
		if r["over_cap"]:
			_count(reasons, "teto_trabalho")
			return {}
		res["work%d" % pw] = r["work"]
		res["ms%d" % pw] = ms
	return res


## §3 regra 4: true se há vitória em Poder 1 com `par` guardiões SEM `g1` (nela, g1 é o que sobra).
## Pergunta só se existe uma (Rules.solutions com limit 1, o solucionador do jogo) nos
## subconjuntos de tamanho par da mão sem g1. Mão sem g1 menor que par (folga 0): nada a procurar,
## toda solução de tamanho par usa a mão inteira.
func _wins_without(lv: Dictionary, g1: String, par: int) -> bool:
	var rest: Array = (lv["hand"] as Array).duplicate()
	rest.erase(g1)
	if rest.size() < par:
		return false
	var lv2: Dictionary = lv.duplicate()
	lv2["hand"] = rest
	return not _solutions_of_size(lv2, par, 1).is_empty()


func _inf_record(s: int, n: int, t: int, band: Dictionary, lv: Dictionary, res: Dictionary) -> Dictionary:
	var size: int = band["hand"]
	var par: int = band["par"]
	var hint := ""
	if size == 1:
		hint = "Um guardião só resolve. Ache o lugar certo."
	elif size > par:
		hint = "Dá para vencer com só %d dos %d guardiões." % [par, size]
	else:
		hint = "Os %d guardiões precisam agir juntos." % size
	var b := band_of(n)
	return {
		"id": inf_id(n), "n": n, "band": b, "infinite": true, "chapter": int(band["content"]),
		"name": "Fase %d" % n, "hint": hint,
		"period": String(lv["period"]), "map": lv["map"], "enemies": lv["enemies"], "hand": lv["hand"],
		"par": par, "margin_cap": MARGIN_CAP,
		"meta": {
			"solutions_nv1": res["count"], "wins_nv2": res["wins2"], "par_nv2": res["par2"],
			"recommended_power": 1, "events": res["events"], "teaches": "Infinito, faixa %d" % b,
			"hash": "%08x" % _key_hash(lv), "example": _example_of(lv),
			"generator": {"seed": s, "n": n, "try": t},
		},
	}


## §5.1: Rules.solve(lv, 1, 99, 1)["example"] (a chamada de tools/make_hints.gd), no formato de
## data/hint_examples.json. Sem ET no Infinito, então nunca há "tx"/"ty".
func _example_of(lv: Dictionary) -> Array:
	var out: Array = []
	for p in Rules.solve(lv, 1, 99, 1)["example"]:
		var c: Vector2i = p["cell"]
		out.append({"type": String(p["type"]), "x": c.x, "y": c.y, "dir": int(p.get("dir", 0))})
	return out


## Hashes de mapa+mão da campanha (LevelLoader.load_game) e dos data/daily/*.json, sem os
## *_lancamento.json (§4.4.6: arquivos de outro build; o bloco normal não muda por causa deles).
func _known_hashes() -> Dictionary:
	var seen := {}
	for lv in LevelLoader.load_game():
		seen[_key_hash(lv)] = String(lv["id"])
	for f in DirAccess.get_files_at(DAILY_DIR):
		if not f.ends_with(".json") or f.get_basename().ends_with(LAUNCH_SUFFIX):
			continue
		var v: Variant = JSON.parse_string(FileAccess.get_file_as_string(DAILY_DIR.path_join(f)))
		if not v is Dictionary or not (v as Dictionary).get("levels") is Array:
			print("AVISO: %s ilegível; fora do 'sem repetição'." % f)
			continue
		for e in (v as Dictionary)["levels"]:
			var d: Dictionary = _ints(e)
			seen[_key_hash(d)] = String(d.get("id", f))
	return seen


func _write_block(s: int, levels: Array) -> bool:
	var lines: Array = []
	for lv in levels:
		lines.append("    " + JSON.stringify(lv))  # chaves em ordem alfabética (sort_keys padrão)
	var text := "{\n  \"format\": %d,\n  \"seed\": %d,\n  \"count\": %d,\n  \"levels\": [\n%s\n  ]\n}\n" % [
		INF_FORMAT, s, levels.size(), ",\n".join(lines)]
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(_out))
	var path := _block_path(s)
	var f := FileAccess.open(path, FileAccess.WRITE)
	if f == null:
		print("ERRO: não consegui gravar ", path)
		return false
	f.store_string(text)
	f.close()
	print("gravado: %s (%d fases)" % [path, levels.size()])
	return true


func _fmt_reasons(reasons: Dictionary) -> String:
	var keys: Array = reasons.keys()
	keys.sort()
	var parts: Array = []
	for k in keys:
		parts.append("%s=%d" % [k, reasons[k]])
	return "{" + ", ".join(parts) + "}"


func _print_report(rows: Array, cap_by_band: Dictionary, total: int) -> void:
	var w1: Dictionary = rows[0]
	var w2: Dictionary = rows[0]
	var slow: Dictionary = rows[0]
	var caps := 0
	for r in rows:
		if int(r["ms1"]) > int(w1["ms1"]):
			w1 = r
		if int(r["ms2"]) > int(w2["ms2"]):
			w2 = r
		if int(r["ms"]) > int(slow["ms"]):
			slow = r
		caps += int(r["cap"])
	print("")
	print("Tempo total: %.1f s para %d fases (média %.2f s); fase mais demorada: %s (%.1f s, %d tentativas)." % [
		total / 1000.0, rows.size(), total / 1000.0 / rows.size(), slow["id"], int(slow["ms"]) / 1000.0, int(slow["tries"])])
	print("Pior solve completo: Poder 1 %s %d ms (trabalho %d); Poder 2 %s %d ms (trabalho %d). WORK_CAP = %d." % [
		w1["id"], w1["ms1"], w1["work1"], w2["id"], w2["ms2"], w2["work2"], WORK_CAP])
	var parts: Array = []
	var bands: Array = cap_by_band.keys()
	bands.sort()
	for b in bands:
		parts.append("f%d %d" % [b, cap_by_band[b]])
	print("Descartadas pelo teto de trabalho: %d (%s)." % [caps, ", ".join(parts)])


## §4.7: média de mão, par, invasores e soluções por faixa.
func _print_band_table(levels: Array) -> void:
	var acc := {}
	for lv in levels:
		var b := band_of(int(lv["n"]))
		var a: Array = acc.get(b, [0, 0, 0, 0, 0])
		a[0] += 1
		a[1] += (lv["hand"] as Array).size()
		a[2] += int(lv["par"])
		a[3] += (lv["enemies"] as Array).size()
		a[4] += int((lv["meta"] as Dictionary)["solutions_nv1"])
		acc[b] = a
	print("| faixa | fases | mão | par | invasores | soluções |")
	print("| --- | --- | --- | --- | --- | --- |")
	var keys: Array = acc.keys()
	keys.sort()
	for b in keys:
		var a: Array = acc[b]
		var c := float(a[0])
		print("| %d | %d | %.2f | %.2f | %.2f | %.2f |" % [b, a[0], a[1] / c, a[2] / c, a[3] / c, a[4] / c])


# ---------------------------------------------------------------- conferência (--check, §4.7)

## Fase n pelo carregador do jogo (LevelLoader.load_infinite, §5.2). Enquanto ele não existe, a
## mesma leitura aqui (arquivo, "levels", entrada com "n", validate, normalize), sem cache.
func _load_inf(n: int, s: int) -> Dictionary:
	var ll: Object = LevelLoaderScript.new()
	if ll.has_method("load_infinite"):
		return ll.call("load_infinite", n, s, _out)
	var file := _block_path(s)
	if not FileAccess.file_exists(file):
		return {"error": "%s: bloco do Modo Infinito não existe." % file, "path": file}
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(file))
	if not parsed is Dictionary or not (parsed as Dictionary).get("levels") is Array:
		return {"error": "%s: JSON inválido (esperava {\"levels\": [...]})." % file, "path": file}
	for e in (parsed as Dictionary)["levels"]:
		if e is Dictionary and int((e as Dictionary).get("n", 0)) == n and n >= 1:
			var path := "%s#%d" % [file, n]
			var err := LevelLoaderScript.validate(e)
			if err != "":
				return {"error": "%s: %s" % [path, err], "path": path}
			var lv := LevelLoaderScript.normalize(e, path)
			lv["n"] = int((e as Dictionary)["n"])
			lv["band"] = int((e as Dictionary).get("band", 0))
			return lv
	return {"error": "%s: sem a fase %d." % [file, n], "path": file}


func _check_block(s: int) -> int:
	var path := _block_path(s)
	if not FileAccess.file_exists(path):
		print("%s: não existe [ERRO]" % path)
		print("INFINITO: 0 fases, 1 PROBLEMAS")
		return 1
	var v: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	if not v is Dictionary or not (v as Dictionary).get("levels") is Array:
		print("%s: JSON inválido [ERRO]" % path)
		print("INFINITO: 0 fases, 1 PROBLEMAS")
		return 1
	var data: Dictionary = v
	var raws: Array = data["levels"]
	var bad := 0
	if int(data.get("format", 0)) != INF_FORMAT or int(data.get("seed", -1)) != s or int(data.get("count", -1)) != raws.size():
		print("%s: cabeçalho errado (format/seed/count) [ERRO]" % path)
		bad += 1
	var t_all := Time.get_ticks_msec()
	var seen := _known_hashes()
	var levels: Array = []
	var worst := {"ms1": 0, "id1": "", "ms2": 0, "id2": ""}
	for i in raws.size():
		var raw: Dictionary = _ints(raws[i])
		if not _check_one(raw, i + 1, s, seen, worst):
			bad += 1
		levels.append(raw)
		seen[_key_hash(raw)] = String(raw.get("id", "?"))
	_print_band_table(levels)
	if not _quick:
		print("Pior solve: Poder 1 %s %d ms; Poder 2 %s %d ms. Conferência em %.1f s." % [
			worst["id1"], worst["ms1"], worst["id2"], worst["ms2"], (Time.get_ticks_msec() - t_all) / 1000.0])
	print("INFINITO: %d fases, %s" % [raws.size(), "TODAS OK" if bad == 0 else "%d PROBLEMAS" % bad])
	return 0 if bad == 0 else 1


## Uma fase: campos do §5 e da faixa (§2, §3) e, fora do --quick, o que o validate faz (Rules.solve
## completo em Poder 1 e 2; aqui por Rules.solve_work, a mesma busca, que também dá o trabalho),
## com o teto de 3 soluções, a meta recalculada e o teto de trabalho.
func _check_one(raw: Dictionary, n: int, s: int, seen: Dictionary, worst: Dictionary) -> bool:
	var t0 := Time.get_ticks_msec()
	var tags: Array = []
	var b := band_of(n)
	var band: Dictionary = BANDS[b] if b >= 1 and b < BANDS.size() else {}
	if band.is_empty():
		print("%s fora das faixas [ERRO]" % inf_id(n))
		return false
	var content: Dictionary = CONTENT[int(band["content"])]
	if String(raw.get("id", "")) != inf_id(n) or int(raw.get("n", 0)) != n:
		tags.append("ID/N")
	if int(raw.get("band", 0)) != b or int(raw.get("chapter", 0)) != int(band["content"]) or raw.get("infinite") != true:
		tags.append("FAIXA/CHAPTER/INFINITE")
	if String(raw.get("name", "")) != "Fase %d" % n or int(raw.get("margin_cap", 0)) != MARGIN_CAP:
		tags.append("NOME/MARGIN_CAP")
	var lv := _load_inf(n, s)
	if lv.has("error"):
		print("%s %s [ERRO DE ESQUEMA]" % [inf_id(n), lv["error"]])
		return false
	var hand: Array = lv["hand"]
	var par: int = lv["par"]
	var distinct := {}
	for g in hand:
		distinct[g] = true
	var ordered: Array = hand.duplicate()
	ordered.sort_custom(func(a, c): return Rules.order_index(a) < Rules.order_index(c))
	if hand.size() != int(band["hand"]) or distinct.size() != hand.size() or ordered != hand or par != int(band["par"]):
		tags.append("MAO/PAR (%s, par %d)" % [",".join(hand), par])
	var pool: Array = content["pool"]
	var anchors: Array = (content["new"] as Array).duplicate()
	if int(band["content"]) == 1 and par == 1:
		anchors.erase("curupira")
	var has_anchor := false
	for g in hand:
		if not pool.has(g):
			tags.append("FORA DO POOL (%s)" % g)
		if anchors.has(g):
			has_anchor = true
	if not has_anchor:
		tags.append("SEM GUARDIAO NOVO")
	# §3 regra 4: g1 é o 1o sorteio da tentativa gravada; refazer o sorteio (§4.2) diz quem é.
	var gen_raw: Variant = (lv["meta"] as Dictionary).get("generator")
	var rng := RandomNumberGenerator.new()
	rng.seed = _fnv("inf:%d:%d:%d" % [s, n, int((gen_raw as Dictionary).get("try", 0)) if gen_raw is Dictionary else 0])
	var drawn := _inf_spec(rng, n, band)
	var g1: String = drawn["anchor"]
	if drawn["full_hand"] != Array(hand):
		tags.append("MAO DIFERENTE DO SORTEIO (%s)" % ",".join(drawn["full_hand"]))
	var hint :="Um guardião só resolve. Ache o lugar certo."
	if hand.size() > par:
		hint = "Dá para vencer com só %d dos %d guardiões." % [par, hand.size()]
	elif hand.size() > 1:
		hint = "Os %d guardiões precisam agir juntos." % hand.size()
	if String(lv["hint"]) != hint:
		tags.append("DICA")
	var enemies: Array = lv["enemies"]
	var types: Array = content["enemies1"] if hand.size() == 1 and content.has("enemies1") else content["enemies"]
	var count_of := {}
	for e in enemies:
		var et: String = e["type"]
		count_of[et] = int(count_of.get(et, 0)) + 1
		if not types.has(et):
			tags.append("INVASOR FORA DA LISTA (%s)" % et)
	for et in ONE_OF:
		if int(count_of.get(et, 0)) > 1:
			tags.append("MAIS DE 1 %s" % et)
	var water := 0
	var trail := 0
	for row in lv["map"]:
		water += String(row).count(Grid.RIO)
		trail += String(row).count(Grid.TRILHA)
	var aquatic := false
	for g in hand:
		if AQUATIC.has(g):
			aquatic = true
	if enemies.size() != int(band["enemies"]):
		tags.append("N INVASORES (%d)" % enemies.size())
	if count_of.has("drone") and not (hand.has("saci") or hand.has("batatao")):
		tags.append("DRONE SEM SACI/BATATAO")
	if count_of.has("garimpeiro") and water == 0:
		tags.append("GARIMPEIRO SEM RIO")
	# §3.7/§3.8: rio só com aquático e trilha só com Boitatá. O sorteio põe 3-6 casas de rio e 3-5
	# de trilha, mas o aperto (_tighten) pode trocar uma casa de guardião (a Iara fica no rio) por
	# pedra; então aqui só o teto, não o mínimo.
	if (water > 0 and not aquatic) or water > 6:
		tags.append("RIO (%d casas)" % water)
	if (trail > 0 and not hand.has("boitata")) or trail > 5:
		tags.append("TRILHA (%d casas)" % trail)
	if String(lv["period"]) == "noite" and not hand.has("lobisomem"):
		tags.append("NOITE SEM LOBISOMEM")
	if hand.has("et_varginha"):
		tags.append("ET")
	if n <= LAUNCH_TOTAL:
		tags.append_array(_launch_problems(lv))
	var h := _key_hash(lv)
	var meta: Dictionary = lv["meta"]
	if String(meta.get("hash", "")) != "%08x" % h:
		tags.append("META.HASH")
	if seen.has(h):
		tags.append("REPETE %s" % seen[h])
	var extra := ""
	if not _quick:
		var t1 := Time.get_ticks_usec()
		var r1 := Rules.solve_work(lv, 1)
		var ms1 := int((Time.get_ticks_usec() - t1) / 1000)
		t1 = Time.get_ticks_usec()
		var r2 := Rules.solve_work(lv, 2)
		var ms2 := int((Time.get_ticks_usec() - t1) / 1000)
		if ms1 > int(worst["ms1"]):
			worst["ms1"] = ms1
			worst["id1"] = inf_id(n)
		if ms2 > int(worst["ms2"]):
			worst["ms2"] = ms2
			worst["id2"] = inf_id(n)
		var wins1 := _wins(r1)
		var wins2 := _wins(r2)
		if r1["par"] == -1:
			tags.append("SEM SOLUCAO")
		elif int(r1["par"]) != par:
			tags.append("PAR ERRADO (declarado %d, real %d)" % [par, r1["par"]])
		if r1["par"] != -1 and (int(r1["count"]) < 1 or int(r1["count"]) > MAX_SOLS):
			tags.append("SOLUCOES (%d)" % r1["count"])
		var saves: bool = r1["par"] != -1 and r2["par"] != -1 and int(r2["par"]) < int(r1["par"]) - 1
		if float(wins2) > float(lv["margin_cap"]) * float(wins1) or saves:
			tags.append("MARGEM (Poder 2: %d, Poder 1: %d)" % [wins2, wins1])
		if _wins_without(lv, g1, par):
			tags.append("ANCORA SOBRA (%s)" % g1)
		if int(r1["work"]) > WORK_CAP or int(r2["work"]) > WORK_CAP:
			tags.append("TETO DE TRABALHO (%d, %d)" % [r1["work"], r2["work"]])
		# meta recalculada; comparada como JSON (chaves ordenadas, números inteiros por _ints).
		var m: Dictionary = _ints(meta)
		var gen: Dictionary = m.get("generator", {}) if m.get("generator") is Dictionary else {}
		var want := {
			"solutions_nv1": int(r1["count"]), "wins_nv2": wins2, "par_nv2": int(r2["par"]), "recommended_power": 1,
			"events": _common_events(lv, par), "teaches": "Infinito, faixa %d" % b, "example": _example_of(lv),
			"hash": "%08x" % h, "generator": {"seed": s, "n": n, "try": gen.get("try", 0)},
		}
		var keys: Array = want.keys()
		keys.sort()
		for k in keys:
			if JSON.stringify(m.get(k)) != JSON.stringify(want[k]):
				tags.append("META.%s" % k)
		for k in m:
			if not want.has(k):
				tags.append("META.%s (chave a mais)" % k)
		extra = " sol=%d nv1=%d nv2=%d P1 %d ms (w %d) P2 %d ms (w %d)" % [r1["count"], wins1, wins2, ms1, r1["work"], ms2, r2["work"]]
	print("%s f%d par=%d inv=%d mão=%s%s %d ms %s" % [inf_id(n), b, par, enemies.size(), ",".join(hand), extra,
		Time.get_ticks_msec() - t0, "[OK]" if tags.is_empty() else " ".join(tags.map(func(t): return "[" + t + "]"))])
	return tags.is_empty()


## meta.events recalculado como no _evaluate do Desafio: kinds comuns a todas as soluções de
## tamanho par em Poder 1 (sem ":", "_" nem "src_"), em ordem.
func _common_events(lv: Dictionary, par: int) -> Array:
	var sols := _solutions_of_size(lv, par)
	var common := {}
	for si in sols.size():
		var f := _features(lv, sols[si])
		if si == 0:
			common = f
		else:
			for k in common.keys():
				if not f.has(k):
					common.erase(k)
	var ev: Array = []
	for k in common:
		if not String(k).contains(":") and not String(k).begins_with("_") and not String(k).begins_with("src_"):
			ev.append(k)
	ev.sort()
	return ev


# ---------------------------------------------------------------- calibração do WORK_CAP (§4.5)

## Mede trabalho (Rules.solve_work) e tempo de relógio de solves completos em Poder 1 e 2: todas as
## fases dos capítulos (load_all), do Desafio, e `k` candidatas sorteadas por faixa 6..12 (só o
## sorteio do modo construtivo; sem filtros, para pegar mãos caras). Imprime cada caso e o resumo:
## pior ms por 1.000 de trabalho (entre os casos >= 200 ms) e o teto que caberia em 5 s.
func _calibrate(k: int) -> int:
	var samples: Array = []
	var levels: Array = LevelLoader.valid_only(LevelLoader.load_all())
	for f in DirAccess.get_files_at(DAILY_DIR):
		if f.ends_with(".json"):
			var v: Variant = JSON.parse_string(FileAccess.get_file_as_string(DAILY_DIR.path_join(f)))
			if v is Dictionary and (v as Dictionary).get("levels") is Array:
				for e in (v as Dictionary)["levels"]:
					levels.append(LevelLoaderScript.normalize(_ints(e), f))
	for b in range(6, BANDS.size()):
		for i in k:
			var rng := RandomNumberGenerator.new()
			rng.seed = _fnv("calib:%d:%d" % [b, i])
			var spec := _inf_spec(rng, (b - 1) * BAND_SIZE + 1, BANDS[b])
			var lv := _random_level(rng, spec, true)
			if lv.is_empty():
				continue
			lv["hand"] = (spec["full_hand"] as Array).duplicate()
			lv["id"] = "calib-f%d-%d" % [b, i]
			levels.append(lv)
	for lv in levels:
		for pw in [1, 2]:
			var t0 := Time.get_ticks_usec()
			var r := Rules.solve_work(lv, pw)
			var ms := (Time.get_ticks_usec() - t0) / 1000.0
			samples.append({"id": lv["id"], "pw": pw, "ms": ms, "work": int(r["work"]), "hand": ",".join(lv["hand"])})
			print("CAL %s P%d mão=%s work=%d ms=%.0f" % [lv["id"], pw, ",".join(lv["hand"]), r["work"], ms])
	samples.sort_custom(func(a, b): return float(a["ms"]) > float(b["ms"]))
	var worst_ratio := 0.0
	var worst_id := ""
	for sm in samples:
		if float(sm["ms"]) >= 200.0 and int(sm["work"]) > 0:
			var ratio := float(sm["ms"]) / float(sm["work"]) * 1000.0
			if ratio > worst_ratio:
				worst_ratio = ratio
				worst_id = "%s P%d" % [sm["id"], sm["pw"]]
	print("")
	print("Mais lentos:")
	for i in mini(15, samples.size()):
		var sm: Dictionary = samples[i]
		print("  %s P%d %.0f ms work=%d (%.3f ms/1000) mão=%s" % [sm["id"], sm["pw"], sm["ms"], sm["work"],
			float(sm["ms"]) / maxf(1.0, float(sm["work"])) * 1000.0, sm["hand"]])
	print("Casos: %d. Pior razão (>= 200 ms): %.3f ms por 1.000 de trabalho (%s). Teto para %d s: %d; WORK_CAP atual: %d." % [
		samples.size(), worst_ratio, worst_id, SOLVE_CAP_S, int(SOLVE_CAP_S * 1000.0 / maxf(worst_ratio, 0.000001) * 1000.0), WORK_CAP])
	return 0
