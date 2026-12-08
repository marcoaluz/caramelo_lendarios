extends "res://tools/generate_levels.gd"
## Gerador do Desafio do Dia (P18): uma fase por dia, igual para todos, a partir da data.
##
## Uso:
##   bash tools/godot.sh daily <AAAA-MM-DD> <dias>   gera <dias> fases a partir da data
##   (--verbose em qualquer posição: recusas e tempo por etapa de cada dia)
##   bash tools/godot.sh daily --check [AAAA ...]    confere os arquivos de data/daily
##                                                   (todos, sem ano) e sai com 1 se algo falhar
##   --lancamento em qualquer posição (P28, DESAFIO §8): gera ou confere os arquivos do
##   build de lançamento, data/daily/<AAAA>_lancamento.json (sem a opção, nada os lê).
##
## ---------------------------------------------------------------- versão de lançamento (§8)
## Mesmo formato, dias, TIERS e filtros. Muda só o sorteio: mão entre os 9 de LAUNCH_POOL,
## nenhum influencer, semente da tentativa FNV-1a("daily_lancamento:<AAAAMMDD>:<t>"). Período
## sempre "dia" (sem Lobisomem o sorteio do período não acontece). Os 30 dias sem repetir
## olham só o próprio arquivo. O --check confere também mão, invasores, período e se os dias
## são os mesmos do arquivo normal. O --check força LevelLoader.launch_override (0 ou 1), então
## carrega pelo carregador do jogo o arquivo certo, qualquer que seja o build configurado.
##
## Reaproveita tools/generate_levels.gd por herança (sorteio de mapa/invasores no modo
## construtivo, _features, _tighten, _fnv) sem mudar nada lá: as fases de capítulo continuam
## idênticas. Só _evaluate é sobrescrito aqui (par pode ser menor que a mão; descarte cedo).
##
## ---------------------------------------------------------------- formato do arquivo
## data/daily/<AAAA>.json, um arquivo por ano (um intervalo que cruza o ano grava os dois):
##   {
##     "format": 1, "year": 2027, "epoch": "2027-01-01",
##     "levels": [ <fase>, <fase>, ... ]      // uma por linha (JSON compacto, chaves em
##   }                                        // ordem alfabética), ordenadas por "date"
## <fase> = formato da RULES 9 (LevelLoader.validate aceita) + campos do desafio:
##   "id": "d2027-01-01", "chapter": 0, "name": "Desafio #1", "hint": "...",
##   "period", "map", "enemies", "hand" (3 guardiões, na ordem de ação), "par" (2 ou 3),
##   "margin_cap": 25,
##   "date": "2027-01-01", "weekday": 5 (ISO: 1 = segunda ... 7 = domingo), "n": 1
##   (dias desde 2027-01-01 + 1), "daily": true,
##   "meta": {"solutions_nv1", "wins_nv2", "par_nv2", "recommended_power": 1, "events",
##            "difficulty" (1-5), "hash" (FNV-1a de mapa+mão, 8 hex),
##            "generator": {"seed": AAAAMMDD, "try": t}}
## Carregar: LevelLoader.load_daily("AAAA-MM-DD") (scripts/level_loader.gd) acha o arquivo
## do ano, a entrada com "date" igual, valida e normaliza (path "<arquivo>#<data>").
## Calendário (dia da semana, nº do desafio, seed) em scripts/daily/calendar.gd, sem `Time`.
##
## ---------------------------------------------------------------- determinismo
## Seed do dia = AAAAMMDD. Tentativa t do dia usa um RandomNumberGenerator novo (PCG32,
## aritmética inteira) com seed = FNV-1a("daily:<AAAAMMDD>:<t>"). Listas de sorteio são
## constantes ordenadas (nada itera Dictionary para sortear); nenhuma decisão usa tempo
## (o tempo só é medido e impresso). Mesma data + mesmo histórico = mesma fase.
## Histórico: a regra "sem mapa+mão repetidos nos 30 dias anteriores" lê esses 30 dias.
## Eles vêm do arquivo (dias já gerados) ou são gerados na mesma rodada: se falta algum
## dia entre max(2027-01-01, início - 30) e o início, o início recua até ele (e repete a
## conferência), então o resultado de um dia nunca depende de onde a rodada começou.
##
## ---------------------------------------------------------------- dificuldade
## Dia da semana (ISO, fórmula de Sakamoto) -> TIERS: par, nº de invasores e tipos.
## Segunda: par 2 com 2 invasores leves ... domingo: par 3 com 5 invasores de todos os tipos.
## Mão sempre de 3 guardiões (sorteados entre os 12). Com par 2, um dos 3 sobra: a fase
## vence com 2 (3★) e nada vence com 1.
##
## ---------------------------------------------------------------- filtros (por tentativa)
##  0. Sorteio: mão, (par 2) a dupla que joga, invasores, período, mapa no modo construtivo
##     de generate_levels (_random_level: um posicionamento da dupla/trinca vence em Poder 1
##     e nenhum guardião dele sobra). O guardião de fora (par 2) precisa ter casa válida.
##  1. Mapa+mão (hash) diferente dos 30 dias anteriores (antes e depois do aperto).
##  2. RULES 10.2: nada com menos de `par` vence em Poder 1 (Rules.solve(lv, 1, par-1, 1)).
##  3. Descarte cedo: a lista de soluções de tamanho par (Rules.solutions por subconjunto,
##     com limit = 31) para na 31ª (sem aperto); com <= 30 ela é completa.
##     RULES 10.1/10.3 do desafio: 1 a 3 soluções (mais apertado que o 1-6 do capítulo).
##     Soluções demais (4..30): o aperto de generate_levels (_tighten) põe pedra e refaz 2-5.
##  5. RULES 10.4: Rules.solve(lv, 2, 99, floor(25 × soluções) + 1). Se parar no teto com
##     par < mão, as vitórias Nv1 de todos os tamanhos (denominador do validador) são contadas
##     e o teto refeito com elas. Poder 2 economiza no máximo 1 guardião.
## Toda decisão vem de Rules.solve / Rules.solutions / Rules.resolve (o código do jogo).
## --check refaz, para cada dia, o que o validate faz (Rules.solve completo em Poder 1 e 2,
## regras 10.1-10.4 com teto de 3 soluções), pelo carregador do jogo (LevelLoader.load_daily),
## e confere id, data, dia da semana, n, faixa da tier, meta e a regra dos 30 dias.

const Cal = preload("res://scripts/daily/calendar.gd")

const DAILY_DIR := "res://data/daily"
const DAILY_FORMAT := 1
const DAILY_HAND := 3
const DAILY_MAX_SOLS := 3
const DAILY_MARGIN_CAP := 25
const DAILY_MAX_TRIES := 4000  # por dia; esgotou = erro (nunca corta por tempo: determinismo)
const NO_REPEAT_DAYS := 30
## Os 12 guardiões, em ordem alfabética fixa (o sorteio não lê a ordem do Dictionary).
const DAILY_POOL := ["batatao", "boitata", "boto", "caramelo", "cobra", "curupira", "galafuz",
	"iara", "lobisomem", "mae_de_ouro", "mula", "saci"]
## Lançamento (DESAFIO §8): os 9 guardiões, na mesma ordem alfabética fixa, e o invasor de fora.
const LAUNCH_POOL := ["batatao", "boitata", "boto", "caramelo", "cobra", "curupira", "galafuz",
	"iara", "saci"]
const LAUNCH_NO_ENEMY := "influencer"
const LAUNCH_SUFFIX := "_lancamento"
const LIGHT := ["lenhador", "grileiro", "turista"]
const MID := ["lenhador", "grileiro", "turista", "trator"]
const ALL_ENEMIES := ["lenhador", "grileiro", "turista", "trator", "garimpeiro", "drone", "influencer"]
const ONE_OF := ["trator", "garimpeiro", "drone", "influencer"]  # no máximo 1 de cada por fase
## Índice = dia da semana ISO (1 = segunda ... 7 = domingo).
const TIERS := [
	{},
	{"par": 2, "enemies": 2, "types": LIGHT, "difficulty": 1},
	{"par": 2, "enemies": 3, "types": LIGHT, "difficulty": 2},
	{"par": 3, "enemies": 3, "types": MID, "difficulty": 2},
	{"par": 3, "enemies": 4, "types": MID, "difficulty": 3},
	{"par": 3, "enemies": 4, "types": ALL_ENEMIES, "difficulty": 3},
	{"par": 3, "enemies": 4, "types": ALL_ENEMIES, "difficulty": 4},
	{"par": 3, "enemies": 5, "types": ALL_ENEMIES, "difficulty": 5},
]


var _verbose := false
var _launch := false  # --lancamento


func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	if args.has("--verbose"):
		_verbose = true
		args.remove_at(args.find("--verbose"))
	if args.has("--lancamento"):
		_launch = true
		args.remove_at(args.find("--lancamento"))
	if not args.is_empty() and String(args[0]) == "--check":
		quit(_check_files(args.slice(1)))
		return
	if args.size() < 2 or not Cal.is_valid(String(args[0])) or not String(args[1]).is_valid_int():
		print("Uso: bash tools/godot.sh daily <AAAA-MM-DD> <dias>  |  daily --check [AAAA ...]  (--lancamento: arquivos do lançamento)")
		quit(2)
		return
	var start: String = args[0]
	var days := int(args[1])
	if days < 1 or start < Cal.EPOCH:
		print("ERRO: dias >= 1 e data >= %s." % Cal.EPOCH)
		quit(2)
		return
	quit(_generate(start, days))


# ---------------------------------------------------------------- geração

func _generate(start: String, days: int) -> int:
	var last := Cal.add_days(start, days - 1)
	var known := {}  # data -> fase (arquivos existentes + gerados agora)
	var loaded := {}  # anos lidos
	for y in range(int(start.substr(0, 4)) - 1, int(last.substr(0, 4)) + 1):
		_load_year(y, known, loaded)
	# Histórico estável (cabeçalho): recua o início até não faltar dia nos 30 anteriores.
	var first := start
	while true:
		var missing := ""
		for k in range(NO_REPEAT_DAYS, 0, -1):
			var d := Cal.add_days(first, -k)
			if d < Cal.EPOCH:
				continue
			_load_year(int(d.substr(0, 4)), known, loaded)
			if not known.has(d):
				missing = d
				break
		if missing == "":
			break
		first = missing
	if first != start:
		print("Histórico: faltam dias antes de %s; gerando a partir de %s." % [start, first])
	var t_all := Time.get_ticks_msec()
	var rows: Array = []
	var d := first
	while d <= last:
		var t0 := Time.get_ticks_msec()
		var st := {"tries": 0, "solver_max": 0, "reasons": {}, "stages": {}}
		var lv := _make_day(d, known, st)
		var ms := Time.get_ticks_msec() - t0
		if lv.is_empty():
			print("ERRO: %s sem fase em %d tentativas; recusas=%s" % [d, DAILY_MAX_TRIES, st["reasons"]])
			return 1
		known[d] = lv
		var meta: Dictionary = lv["meta"]
		print("%s %s n=%d par=%d inv=%d mão=%s sol=%d nv2=%d tent=%d %d ms (solucionador máx %d ms)" % [
			d, Cal.WEEKDAY_NAMES[lv["weekday"]], lv["n"], lv["par"], lv["enemies"].size(),
			",".join(lv["hand"]), meta["solutions_nv1"], meta["wins_nv2"], st["tries"], ms, st["solver_max"]])
		if _verbose:
			var parts: Array = []
			var sk: Array = (st["stages"] as Dictionary).keys()
			sk.sort()
			for k in sk:
				var v: Array = st["stages"][k]
				parts.append("%s %d× %d ms" % [k, v[0], v[1]])
			print("    recusas=%s  etapas: %s" % [st["reasons"], "; ".join(parts)])
		rows.append({"date": d, "ms": ms, "tries": st["tries"], "lv": lv})
		d = Cal.add_days(d, 1)
	var total := Time.get_ticks_msec() - t_all
	# Grava cada ano tocado com TODAS as fases conhecidas dele (as fora do intervalo ficam).
	var years := {}
	for r in rows:
		years[int(String(r["date"]).substr(0, 4))] = true
	var ylist: Array = years.keys()
	ylist.sort()
	for y in ylist:
		if not _write_year(int(y), known):
			return 1
	var worst: Dictionary = rows[0]
	for r in rows:
		if int(r["ms"]) > int(worst["ms"]):
			worst = r
	print("")
	print("Tempo total: %.1f s para %d dias (média %.2f s); pior dia: %s (%.1f s, %d tentativas)." % [
		total / 1000.0, rows.size(), total / 1000.0 / rows.size(), worst["date"], int(worst["ms"]) / 1000.0, int(worst["tries"])])
	var lvs: Array = []
	for r in rows:
		lvs.append(r["lv"])
	_print_weekday_table(lvs)
	return 0


## A fase do dia `date`, ou {} se esgotar as tentativas.
func _make_day(date: String, known: Dictionary, st: Dictionary) -> Dictionary:
	var day_seed := Cal.seed_of(date)
	var wd := Cal.weekday(date)
	var tier: Dictionary = TIERS[wd]
	var recent := {}  # hash -> data, dos 30 dias anteriores
	for k in range(1, NO_REPEAT_DAYS + 1):
		var prev := Cal.add_days(date, -k)
		if known.has(prev):
			recent[_key_hash(known[prev])] = prev
	var reasons: Dictionary = st["reasons"]
	var stages: Dictionary = st["stages"]
	for t in range(1, DAILY_MAX_TRIES + 1):
		st["tries"] = t
		var rng := RandomNumberGenerator.new()
		rng.seed = _fnv("%s:%d:%d" % ["daily" + (LAUNCH_SUFFIX if _launch else ""), day_seed, t])
		var spec := _day_spec(rng, date, tier)
		var ts := Time.get_ticks_msec()
		var lv := _random_level(rng, spec, true)
		_stage(stages, "0_sorteio", ts)
		if lv.is_empty():
			_count(reasons, "sorteio")
			continue
		lv["hand"] = (spec["full_hand"] as Array).duplicate()
		if not _all_placeable(lv):
			_count(reasons, "guardiao_sem_casa")
			continue
		if recent.has(_key_hash(lv)):
			_count(reasons, "repetida_30_dias")
			continue
		var t0 := Time.get_ticks_msec()
		var many: Array = []
		var res := _evaluate(lv, spec, reasons, stages, many)
		if res.is_empty() and not many.is_empty():
			res = _tighten(lv, spec, reasons, stages, many)
			if not res.is_empty():
				lv = res["lv"]
		st["solver_max"] = maxi(int(st["solver_max"]), Time.get_ticks_msec() - t0)
		if res.is_empty():
			continue
		if recent.has(_key_hash(lv)):  # o aperto mudou o mapa
			_count(reasons, "repetida_30_dias")
			continue
		return _daily_record(date, wd, tier, lv, res, day_seed, t)
	return {}


## Spec de uma tentativa, no formato de generate_levels (só as chaves que _random_level lê).
## A ordem dos sorteios é fixa: mão, dupla (par 2), invasores, período.
func _day_spec(rng: RandomNumberGenerator, date: String, tier: Dictionary) -> Dictionary:
	var pool: Array = (LAUNCH_POOL if _launch else DAILY_POOL).duplicate()
	var hand: Array = []
	for _k in DAILY_HAND:
		hand.append(pool.pop_at(rng.randi_range(0, pool.size() - 1)))
	hand.sort_custom(func(a, b): return Rules.order_index(a) < Rules.order_index(b))
	var acting: Array = hand.duplicate()
	var par: int = tier["par"]
	while acting.size() > par:
		acting.remove_at(rng.randi_range(0, acting.size() - 1))
	var water := false
	for g in hand:
		if Rules.Guardians.GUARDIANS[g]["aquatic"]:
			water = true
	# Drone só leva dano de Saci e Batatão (RULES 5.3): sem eles no posicionamento sorteado,
	# o modo construtivo nunca venceria; Garimpeiro sem rio seria só um Grileiro.
	var can_drone := acting.has("saci") or acting.has("batatao")
	var enemies: Array = []
	for _k in int(tier["enemies"]):
		var opts: Array = []
		for e in tier["types"]:
			if _launch and e == LAUNCH_NO_ENEMY:
				continue
			if e == "drone" and not can_drone:
				continue
			if e == "garimpeiro" and not water:
				continue
			if ONE_OF.has(e) and enemies.has(e):
				continue
			opts.append(e)
		enemies.append(opts[rng.randi_range(0, opts.size() - 1)])
	var period := "dia"
	if hand.has("lobisomem") and rng.randi_range(0, 1) == 1:
		period = "noite"
	var spec := {
		"id": "d" + date, "name": "Desafio #%d" % Cal.challenge_number(date), "hand": acting,
		"full_hand": hand, "enemies": enemies, "period": period, "river": 0,
		"rock_density": [1, 5], "trail": [3, 5] if hand.has("boitata") else 0,
		"enemies_on_trail": 1 if acting.has("boitata") else 0,
		"par_target": par, "sol_nv1": [1, DAILY_MAX_SOLS], "margin_cap": DAILY_MARGIN_CAP,
	}
	if water:
		spec["water"] = [3, 6]
		spec["water_blobs"] = [1, 2]
		spec["enemies_on_river"] = [0, 1]
	return spec


## Todo guardião da mão tem ao menos uma casa válida sozinho (Rules.placement_error).
func _all_placeable(lv: Dictionary) -> bool:
	for g in lv["hand"]:
		var ok := false
		for y in Grid.SIZE:
			for x in Grid.SIZE:
				if not ok and Rules.placement_error(lv, [], g, Vector2i(x, y)) == "":
					ok = true
		if not ok:
			return false
	return true


## Sobrescreve generate_levels._evaluate (também é o que _tighten chama). Passos 2-5 do
## cabeçalho; par = spec.par_target pode ser menor que a mão. {} = recusada (motivo em
## `reasons`); 4..30 soluções vão para `many` (aperto).
func _evaluate(lv: Dictionary, spec: Dictionary, reasons: Dictionary, stages: Dictionary, many: Array) -> Dictionary:
	var hand: Array = lv["hand"]
	var par: int = spec["par_target"]
	var t0 := Time.get_ticks_msec()
	if par > 1:
		var smaller := Rules.solve(lv, 1, par - 1, 1)
		_stage(stages, "2_menos", t0)
		if smaller["par"] != -1:
			_count(reasons, "vence_com_menos")
			return {}
	# Descarte cedo: a lista para na 31ª solução (Rules.solutions com limit = prefixo da
	# lista completa). 31 = passou do que o aperto aceita; nem lista nem aperto.
	t0 = Time.get_ticks_msec()
	var sols := _solutions_of_size(lv, par, TIGHTEN_MAX_SOLS + 1)
	_stage(stages, "3_solucoes", t0)
	if sols.is_empty():
		_count(reasons, "sem_solucao")
		return {}
	if sols.size() > TIGHTEN_MAX_SOLS:
		_count(reasons, "solucoes_%d+" % (TIGHTEN_MAX_SOLS + 1))
		return {}
	if sols.size() > DAILY_MAX_SOLS:
		_count(reasons, "solucoes_%d" % sols.size())
		many.append_array(sols)
		return {}
	var common := {}
	for si in sols.size():
		var f := _features(lv, sols[si])
		if si == 0:
			common = f
		else:
			for k in common.keys():
				if not f.has(k):
					common.erase(k)
	var cap := float(spec.get("margin_cap", DAILY_MARGIN_CAP))
	var count := sols.size()
	t0 = Time.get_ticks_msec()
	# Teto com as soluções de tamanho par: são <= vitórias Nv1 de todos os tamanhos, então
	# passar nele já passa no teto do validador. Só se parar no teto (e houver tamanho maior
	# que par) as vitórias Nv1 completas são contadas e o teto refeito com elas.
	var r2 := Rules.solve(lv, 2, 99, int(floor(cap * count)) + 1)
	if not r2["complete"] and par < hand.size():
		var wins1 := _wins(Rules.solve(lv, 1))
		r2 = Rules.solve(lv, 2, 99, int(floor(cap * wins1)) + 1)
	_stage(stages, "5_nv2", t0)
	if not r2["complete"]:
		_count(reasons, "margem_nv2")
		return {}
	if int(r2["par"]) < par - 1:
		_count(reasons, "nv2_economiza_2")
		return {}
	var ev: Array = []
	for k in common:
		if not String(k).contains(":") and not String(k).begins_with("_") and not String(k).begins_with("src_"):
			ev.append(k)
	ev.sort()
	return {"count": count, "wins2": _wins(r2), "par2": r2["par"], "events": ev, "example": sols[0]}


## As soluções em Poder 1 com exatamente `size` guardiões: Rules.solutions de cada
## subconjunto da mão desse tamanho (máscara crescente, como Rules.solve). Mão sem repetidos.
## limit > 0: para ao juntar `limit` (cada subconjunto recebe o que falta).
func _solutions_of_size(lv: Dictionary, size: int, limit := 0) -> Array:
	var hand: Array = lv["hand"]
	if size == hand.size():
		return Rules.solutions(lv, 1, limit)
	var out: Array = []
	for mask in range(1, 1 << hand.size()):
		var sub: Array = []
		for i in hand.size():
			if mask & (1 << i):
				sub.append(hand[i])
		if sub.size() != size:
			continue
		var lv2: Dictionary = lv.duplicate()
		lv2["hand"] = sub
		out.append_array(Rules.solutions(lv2, 1, limit - out.size() if limit > 0 else 0))
		if limit > 0 and out.size() >= limit:
			break
	return out


func _daily_record(date: String, wd: int, tier: Dictionary, lv: Dictionary, res: Dictionary, day_seed: int, t: int) -> Dictionary:
	var par: int = tier["par"]
	var hint := "Dá para vencer com só 2 dos 3 guardiões." if par < DAILY_HAND else "Os três guardiões precisam agir juntos."
	return {
		"id": "d" + date, "chapter": 0, "name": "Desafio #%d" % Cal.challenge_number(date), "hint": hint,
		"period": String(lv["period"]), "map": lv["map"], "enemies": lv["enemies"], "hand": lv["hand"],
		"par": par, "margin_cap": DAILY_MARGIN_CAP,
		"date": date, "weekday": wd, "n": Cal.challenge_number(date), "daily": true,
		"meta": {
			"solutions_nv1": res["count"], "wins_nv2": res["wins2"], "par_nv2": res["par2"],
			"recommended_power": 1, "events": res["events"], "difficulty": tier["difficulty"],
			"hash": "%08x" % _key_hash(lv), "generator": {"seed": day_seed, "try": t},
		},
	}


## Hash de mapa (terreno) + mão (ordenada): FNV-1a do JSON, estável entre versões.
## Mais estrito que "mesma fase": mesmo terreno e mesma mão já contam como repetição.
func _key_hash(lv: Dictionary) -> int:
	var hand: Array = (lv["hand"] as Array).duplicate()
	hand.sort()
	return _fnv(JSON.stringify([lv["map"], hand]))


# ---------------------------------------------------------------- arquivos

func _year_path(y: int) -> String:
	return DAILY_DIR.path_join("%d%s.json" % [y, LAUNCH_SUFFIX if _launch else ""])


## Lê as fases de um ano para `known` (uma vez por ano). Arquivo ausente = nenhuma.
func _load_year(y: int, known: Dictionary, loaded: Dictionary) -> void:
	if loaded.has(y):
		return
	loaded[y] = true
	var path := _year_path(y)
	if not FileAccess.file_exists(path):
		return
	var v: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	if not v is Dictionary or not (v as Dictionary).get("levels") is Array:
		print("AVISO: %s ilegível; tratado como vazio." % path)
		return
	for e in (v as Dictionary)["levels"]:
		var lv: Dictionary = _ints(e)
		known[String(lv["date"])] = lv


## Grava o ano `y`: todas as fases de `known` desse ano, por data, uma por linha.
func _write_year(y: int, known: Dictionary) -> bool:
	var dates: Array = []
	for k in known.keys():
		if String(k).begins_with("%d-" % y):
			dates.append(k)
	dates.sort()
	var lines: Array = []
	for k in dates:
		lines.append("    " + JSON.stringify(known[k]))
	var text := "{\n  \"format\": %d,\n  \"year\": %d,\n  \"epoch\": \"%s\",\n  \"levels\": [\n%s\n  ]\n}\n" % [
		DAILY_FORMAT, y, Cal.EPOCH, ",\n".join(lines)]
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(DAILY_DIR))
	var path := _year_path(y)
	var f := FileAccess.open(path, FileAccess.WRITE)
	if f == null:
		print("ERRO: não consegui gravar ", path)
		return false
	f.store_string(text)
	f.close()
	print("gravado: %s (%d fases)" % [path, dates.size()])
	return true


## JSON lê todo número como float; devolve int onde o valor é inteiro (regrava igual).
func _ints(v: Variant) -> Variant:
	if v is Dictionary:
		var d := {}
		for k in v:
			d[k] = _ints(v[k])
		return d
	if v is Array:
		var a: Array = []
		for x in v:
			a.append(_ints(x))
		return a
	if v is float and v == floorf(v):
		return int(v)
	return v


# ---------------------------------------------------------------- conferência (--check)

func _check_files(years_arg: Array) -> int:
	LevelLoader.launch_override = 1 if _launch else 0  # qual arquivo load_daily lê
	var years: Array = []
	if years_arg.is_empty():
		for f in DirAccess.get_files_at(DAILY_DIR):
			var base: String = f.get_basename()
			if _launch:
				if not base.ends_with(LAUNCH_SUFFIX):
					continue
				base = base.trim_suffix(LAUNCH_SUFFIX)
			if f.ends_with(".json") and base.is_valid_int():
				years.append(int(base))
	else:
		for a in years_arg:
			years.append(int(a))
	years.sort()
	if years.is_empty():
		print("ERRO: nenhum arquivo em ", DAILY_DIR)
		return 1
	var bad := 0
	var all: Array = []
	var by_date := {}
	for y in years:
		var path := _year_path(int(y))
		var v: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
		if not v is Dictionary:
			print("%s: JSON inválido [ERRO]" % path)
			bad += 1
			continue
		var data: Dictionary = v
		if int(data.get("format", 0)) != DAILY_FORMAT or int(data.get("year", 0)) != int(y) or String(data.get("epoch", "")) != Cal.EPOCH:
			print("%s: cabeçalho errado (format/year/epoch) [ERRO]" % path)
			bad += 1
		var prev := ""
		for e in data.get("levels", []):
			var raw: Dictionary = e
			var date := String(raw.get("date", ""))
			if not Cal.is_valid(date) or not date.begins_with("%d-" % int(y)) or date <= prev:
				print("%s: data '%s' inválida, de outro ano ou fora de ordem [ERRO]" % [path, date])
				bad += 1
				continue
			prev = date
			if not _check_day(raw):
				bad += 1
			all.append(raw)
			by_date[date] = raw
		if _launch and not _same_days_as_normal(int(y), data.get("levels", [])):
			print("%s: dias diferentes do arquivo normal de %d [ERRO]" % [path, int(y)])
			bad += 1
	# Regra dos 30 dias (inclusive entre anos).
	for raw in all:
		var h := _key_hash(raw)
		for k in range(1, NO_REPEAT_DAYS + 1):
			var p := Cal.add_days(String(raw["date"]), -k)
			if by_date.has(p) and _key_hash(by_date[p]) == h:
				print("%s repete mapa+mão de %s [ERRO]" % [raw["date"], p])
				bad += 1
	_print_weekday_table(all)
	print("DESAFIO: %s%d dias, %s" % ["(lançamento) " if _launch else "", all.size(), "TODOS OK" if bad == 0 else "%d PROBLEMAS" % bad])
	return 0 if bad == 0 else 1


## Um dia: campos do desafio + o que validate_levels._check faz (Rules.solve completo em
## Poder 1 e 2), com o teto de soluções do desafio (3) no lugar do 6, pelo carregador do jogo.
func _check_day(raw: Dictionary) -> bool:
	var t0 := Time.get_ticks_msec()
	var date := String(raw["date"])
	var tags: Array = []
	var wd := Cal.weekday(date)
	var tier: Dictionary = TIERS[wd]
	if String(raw.get("id", "")) != "d" + date:
		tags.append("ID")
	if int(raw.get("weekday", 0)) != wd:
		tags.append("DIA DA SEMANA")
	if int(raw.get("n", 0)) != Cal.challenge_number(date):
		tags.append("N")
	var lv := LevelLoader.load_daily(date)
	if lv.has("error"):
		print("%s %s [ERRO DE ESQUEMA]" % [date, lv["error"]])
		return false
	var hand: Array = lv["hand"]
	var distinct := {}
	for g in hand:
		distinct[g] = true
	if hand.size() != DAILY_HAND or distinct.size() != DAILY_HAND:
		tags.append("MAO (%s)" % ",".join(hand))
	if _launch:
		tags.append_array(_launch_problems(lv))
	if int(lv["par"]) != int(tier["par"]) or lv["enemies"].size() != int(tier["enemies"]):
		tags.append("TIER (par %d, %d invasores)" % [lv["par"], lv["enemies"].size()])
	var r1 := Rules.solve(lv, 1)
	var r2 := Rules.solve(lv, 2)
	var wins1 := _wins(r1)
	var wins2 := _wins(r2)
	if r1["par"] == -1:
		tags.append("SEM SOLUCAO")
	elif r1["par"] != lv["par"]:
		tags.append("PAR ERRADO (declarado %d, real %d)" % [lv["par"], r1["par"]])
	if r1["par"] != -1 and (r1["count"] < 1 or r1["count"] > DAILY_MAX_SOLS):
		tags.append("SOLUCOES (%d)" % r1["count"])
	var saves: bool = r1["par"] != -1 and r2["par"] != -1 and r2["par"] < r1["par"] - 1
	if float(wins2) > float(lv["margin_cap"]) * float(wins1) or saves:
		tags.append("MARGEM (Poder 2: %d, Poder 1: %d)" % [wins2, wins1])
	var meta: Dictionary = lv["meta"]
	if int(meta.get("solutions_nv1", -1)) != int(r1["count"]) or int(meta.get("wins_nv2", -1)) != wins2 \
			or int(meta.get("par_nv2", -9)) != int(r2["par"]) or String(meta.get("hash", "")) != "%08x" % _key_hash(lv):
		tags.append("META")
	print("%s %s par=%d sol=%d nv1=%d nv2=%d inv=%d mão=%s %s %d ms" % [date, Cal.WEEKDAY_NAMES[wd], r1["par"],
		r1["count"], wins1, wins2, lv["enemies"].size(), ",".join(hand),
		"[OK]" if tags.is_empty() else " ".join(tags.map(func(t): return "[" + t + "]")), Time.get_ticks_msec() - t0])
	return tags.is_empty()


## O que o build de lançamento não tem (DESAFIO §8 e INFINITO §9): guardião fora dos 9,
## influencer e noite. [] = a fase serve.
func _launch_problems(lv: Dictionary) -> Array:
	var out: Array = []
	for g in lv["hand"]:
		if not LAUNCH_POOL.has(g):
			out.append("FORA DOS 9 DO LANCAMENTO (%s)" % g)
	for e in lv["enemies"]:
		if String(e["type"]) == LAUNCH_NO_ENEMY:
			out.append("INFLUENCER NO LANCAMENTO")
			break
	if String(lv.get("period", "dia")) != "dia":
		out.append("NOITE NO LANCAMENTO")
	return out


## DESAFIO §8: o arquivo do lançamento de `y` tem os mesmos dias do arquivo normal.
func _same_days_as_normal(y: int, launch_levels: Array) -> bool:
	var path := DAILY_DIR.path_join("%d.json" % y)
	if not FileAccess.file_exists(path):
		return false
	var v: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	if not v is Dictionary or not (v as Dictionary).get("levels") is Array:
		return false
	var get_date := func(e): return String((e as Dictionary).get("date", ""))
	return launch_levels.map(get_date) == ((v as Dictionary)["levels"] as Array).map(get_date)


## Média de par e de invasores por dia da semana (segunda -> domingo).
func _print_weekday_table(levels: Array) -> void:
	var acc := []
	for _i in 8:
		acc.append([0, 0, 0])
	for lv in levels:
		var wd := Cal.weekday(String(lv["date"]))
		acc[wd][0] += 1
		acc[wd][1] += int(lv["par"])
		acc[wd][2] += (lv["enemies"] as Array).size()
	print("| dia | fases | par médio | invasores médios |")
	print("| --- | --- | --- | --- |")
	for wd in range(1, 8):
		var n: int = acc[wd][0]
		if n == 0:
			continue
		print("| %s | %d | %.2f | %.2f |" % [Cal.WEEKDAY_NAMES[wd], n, float(acc[wd][1]) / n, float(acc[wd][2]) / n])
