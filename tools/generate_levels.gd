extends SceneTree
## Gerador de fases candidatas (P08). Sorteia mapa (pedras, trilha conectada, rio) e
## invasores a partir de uma especificação por fase, roda o solucionador e grava cada
## candidata aceita NA HORA em data/levels/_candidatas/<id>_<tentativa>.json
## (o carregador e o validador ignoram pastas que começam com "_").
##
## Uso:
##   bash tools/godot.sh generate cap1 [--only c1-07[,c1-08]] [--tries N] [--seconds S]
##                                     [--keep K] [--seed B] [--random]
##   bash tools/godot.sh generate [<slot>|<id>|<caminho>]...   (specs antigas do protótipo:
##                                     5, p05, data/levels/cap0_prototipo/p09.json; sem nada = todas)
##   --only    só essas fases (lista separada por vírgula; pode repetir a opção).
##   --tries   tentativas por fase (padrão 1000).
##   --seconds limite de tempo POR FASE, em segundos (padrão 0 = sem limite). É conferido
##             antes de cada tentativa: uma tentativa já começada termina.
##   --keep    para a fase depois de K candidatas aceitas (padrão 3).
##   --seed    semente base (padrão 20261016).
##   --random  desliga o modo construtivo (sorteio puro de invasores, como no P03).
##   --audit PASTA  não gera nada: confere, nas fases prontas da PASTA (ex.:
##             res://data/levels/cap2_rio) que têm spec nos alvos, se TODA solução em Poder 1
##             cumpre as need_events, e mostra eventos comuns, soluções, rio, dica e o
##             "gêmeo de rio limpo" (ver dirt_decides). Sai com código 1 se algo falhar.
## O wrapper usa GT=86400 s de teto para o generate (sobrescreva com GT=...).
##
## Fonte das specs: `capN` lê o PRIMEIRO bloco ```json de docs/capitulos/capN.md
## (bloco "Especificação para o gerador"). Lido direto do documento, sem cópia em data/:
## a tabela do capítulo e a spec ficam num lugar só. Também aceita um caminho .md ou um
## .json com a lista de specs.
##
## Chaves da spec: id, name, hand, enemies ({tipo: quantidade} ou lista de tipos),
## rock_density [min,max], trail (0 ou [min,max] casas), river (faixas de rio, 0..n),
## river_len [min,max] (padrão [2,4]), enemies_on_trail (mínimo de invasores que começam
## na trilha), need_events, par_target, tutorial, sol_nv1 [min,max], margin_cap,
## difficulty, chapter (padrão: número de `capN`).
## P12 (só mudam o sorteio quando a chave existe, então o cap1 sorteia igual a antes):
## water [min,max] (total de casas de rio em manchas conectadas, somadas às faixas de
## `river`), water_blobs [min,max] (manchas separadas; padrão 1), enemies_on_river
## [min,max] (quantos invasores COMEÇAM no rio; sem a chave, nenhum), river_types (tipos
## que podem começar no rio; padrão: todos menos o trator), teaches (vai para meta.teaches).
## P16: period ("dia" ou "noite"; padrão "dia"; vai para a fase sorteada e para o arquivo:
## o solucionador lê o período da fase, então as exigências e a margem já valem à noite).
## P16: plan (lista [tipo, x, y, dir] com a mão inteira): no modo construtivo, usa SEMPRE esse
## posicionamento no lugar dos PLACEMENT_DRAWS sorteados (pedras, trilha e rio não caem nas
## casas dele). Serve para fases em que a ideia exige geometria rara (ex.: latido cruzando o
## fogo da Mula com 4 guardiões). Só muda o sorteio: os passos 2–5 decidem igual, e a fase
## aceita pode ter outras soluções (todas contadas pelo solucionador).
##
## need_events: qualquer `kind` de evento com invasor (`pull`, `dirty`, `charm`, `drown`...),
## com `:tipo` opcional (`hit:drone`), as derivadas de _features (`pull_hit`, `charm_hit`,
## `push_drown`, `dirty_move`, `dirty_hit`, `src_<guardião>`, `gold_finish`...; P16: `burn`,
## `shield`, `shield_block`, `shield_lost`, `gold` são kinds com invasor) e a exigência de FASE
## `dirt_decides` (o rio sujo decide: trocando cada Garimpeiro por um Grileiro, que tem a
## mesma vida e não suja, passam a existir MAIS vitórias em Poder 1; ver _clean_twin).
##
## Determinismo: cada tentativa t de uma fase usa um RandomNumberGenerator próprio com
## seed = FNV-1a("<id>:<seed base>:<t>"). Mesma spec + mesma seed base = mesma fase na
## tentativa t, rode o que rodar antes; o nome do arquivo (<id>_<t>.json) é estável e uma
## rodada com mais tentativas só acrescenta arquivos. --seconds só corta o fim da lista.
##
## Filtros, do mais barato para o mais caro (RULES 10; todo resultado vem de Rules.solve,
## Rules.solutions e Rules.resolve, o mesmo código do jogo, sem regra copiada aqui):
##  1. Mapa: invasor só em casa de terra (Mata/Trilha; nunca Pedra; rio fica livre para o
##     deslize), trilha conectada, e com Boitatá na mão uma casa de Mata livre colada na trilha.
##     Modo construtivo (padrão): sorteia antes um posicionamento válido da mão inteira
##     (Rules.placement_error; até PLACEMENT_DRAWS) e, para cada um, até ENEMY_DRAWS conjuntos de
##     invasores (só em casas do alcance, Rules.reach_cells, de quem age nele; peso maior onde
##     mais guardiões alcançam, para quem tem mais vida), ficando com o primeiro em que esse
##     posicionamento vence em Poder 1 com os eventos exigidos e sem nenhum guardião sobrando
##     (sem um deles ele já não vence; Rules.resolve). Sem isso ~90% das tentativas de mão 3–4 não têm solução e custam uma
##     busca inteira à toa. É só um atalho do sorteio: os passos 2–5 decidem do mesmo jeito.
##  2. Regra 10.2: nenhuma vitória em Poder 1 com menos guardiões que a mão
##     (Rules.solve(lv, 1, mão - 1, 1): para na 1ª vitória).
##  3. Regras 10.1/10.3: Rules.solutions(lv, 1) UMA vez; par = mão, nº de soluções na faixa
##     sol_nv1 (fora do tutorial, nunca acima de 6). Como nada menor vence, as vitórias Nv1
##     somando todos os tamanhos (o que o validador usa na margem) = essa contagem.
##  4. Eventos exigidos (need_events, modo all): cada solução da lista do passo 3 é
##     resolvida com Rules.resolve e precisa ter cada exigência (ver _features).
##     Exigência "a|b" = uma das duas; "splash:turista" = só conta evento desse tipo de invasor.
##  5. Regra 10.4: Rules.solve(lv, 2, 99, teto) com teto = floor(margin_cap × vitórias Nv1) + 1:
##     se a busca para no teto, Poder 2 passou da margem; e o par em Poder 2 ≥ mão − 1.
##     Aplicado também ao tutorial (o validador o isenta, mas a spec dá margin_cap).
##  Aperto (_tighten): recusada só por soluções demais e com pedra sobrando na spec, tenta
##     uma pedra a mais nas casas de guardião mais usadas pelas soluções e refaz os passos 2–5.

const Rules = preload("res://scripts/rules.gd")
const Grid = preload("res://scripts/rules/grid.gd")
const Terrain = preload("res://scripts/data/terrain.gd")

const OUT_DIR := "res://data/levels/_candidatas"
const DEFAULT_TRIES := 1000
const DEFAULT_KEEP := 3
const DEFAULT_SEED := 20261016
const MAX_SOLUTIONS := 6  # RULES 10.3
const TIGHTEN_MAX_SOLS := 30  # aperto: só tenta com até tantas soluções
const TIGHTEN_TRIES := 3  # aperto: casas testadas por nível
const PLACEMENT_DRAWS := 20  # modo construtivo: posicionamentos sorteados por tentativa
const ENEMY_DRAWS := 25  # modo construtivo: sorteios de invasores por posicionamento
const LEVEL_NEEDS := ["dirt_decides"]  # exigências da fase inteira, não de cada solução
const RIVER_TYPES := ["lenhador", "grileiro", "turista", "garimpeiro", "drone"]

## Specs antigas do protótipo (P03), no formato novo. Diferenças: as exigências agora valem
## para TODA solução (antes, só a de exemplo); "trator" (trator derrotado) saiu porque toda
## vitória derrota o trator; "turista_splash_all" virou "splash:turista".
const LEGACY := [
	{"id": "p05", "slot": 5, "hand": ["caramelo", "saci"], "enemies": ["grileiro", "lenhador", "lenhador"],
		"river": 0, "rock_density": [0, 2], "need_events": ["move_then_hit"]},
	{"id": "p07", "slot": 7, "hand": ["caramelo", "iara"], "enemies": ["grileiro", "grileiro", "lenhador"],
		"river": 2, "river_len": [1, 3], "rock_density": [0, 1], "need_events": ["splash", "drown"]},
	{"id": "p08", "slot": 8, "hand": ["caramelo", "saci", "iara"], "enemies": ["trator", "lenhador", "lenhador"],
		"river": 1, "river_len": [1, 3], "rock_density": [0, 2], "need_events": []},
	{"id": "p09", "slot": 9, "hand": ["caramelo", "saci", "iara"], "enemies": ["turista", "grileiro", "lenhador"],
		"river": 2, "river_len": [1, 3], "rock_density": [0, 2], "need_events": ["splash:turista"]},
	{"id": "p10", "slot": 10, "hand": ["caramelo", "saci", "iara"], "enemies": ["trator", "grileiro", "turista", "lenhador"],
		"river": 2, "river_len": [1, 3], "rock_density": [1, 2], "need_events": ["bump|splash"]},
]


func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	var opts := {"tries": DEFAULT_TRIES, "keep": DEFAULT_KEEP, "seconds": 0.0, "seed": DEFAULT_SEED, "construct": true}
	var only: Array = []
	var targets: Array = []
	var audit := ""
	var i := 0
	while i < args.size():
		var a: String = args[i]
		if a in ["--only", "--tries", "--seconds", "--keep", "--seed", "--audit"] and i + 1 < args.size():
			var v: String = args[i + 1]
			match a:
				"--only":
					for s in v.split(",", false):
						only.append(s.strip_edges())
				"--tries":
					opts["tries"] = maxi(1, int(v))
				"--seconds":
					opts["seconds"] = maxf(0.0, float(v))
				"--keep":
					opts["keep"] = maxi(1, int(v))
				"--seed":
					opts["seed"] = int(v)
				"--audit":
					audit = v
			i += 2
			continue
		if a == "--random":
			opts["construct"] = false
			i += 1
			continue
		targets.append(a)
		i += 1
	var specs := _load_specs(targets)
	if specs.is_empty():
		print("ERRO: nenhuma spec encontrada para ", targets)
		quit(2)
		return
	if audit != "":
		quit(_audit(specs, audit, only))
		return
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT_DIR))
	var summary: Array = []
	var ids := {}
	for spec in specs:
		ids[String(spec["id"])] = true
		if not only.is_empty() and not only.has(String(spec["id"])):
			continue
		var hs: int = spec["hand"].size()
		if int(spec.get("par_target", hs)) != hs:
			# Os filtros exigem par = mão inteira (nada menor vence); outra meta não é suportada.
			print("AVISO: %s tem par_target %d diferente do tamanho da mão (%d); pulada." % [spec["id"], int(spec["par_target"]), hs])
			continue
		summary.append(_run_spec(spec, opts))
	for o in only:
		if not ids.has(o):
			print("AVISO: --only %s não existe nas specs." % o)
	print("")
	print("=== Resumo (seed base %d)" % opts["seed"])
	print("| fase | mão | tentativas | aceitas | tempo s | ms/tentativa no solucionador | ms máx |")
	print("| --- | --- | --- | --- | --- | --- | --- |")
	for s in summary:
		print("| %s | %d | %d | %d | %.1f | %.0f | %d |" % [s["id"], s["hand"], s["tries"], s["kept"],
			s["ms"] / 1000.0, s["avg_solver_ms"], s["max_solver_ms"]])
	quit(0)


# ---------------------------------------------------------------- specs

## Alvos: `capN`, caminho .md / .json de specs, ou slots/ids/caminhos do protótipo.
func _load_specs(targets: Array) -> Array:
	var out: Array = []
	var legacy_slots: Array = []
	var legacy_all := targets.is_empty()
	for t in targets:
		var a: String = t
		var path := ""
		var chapter := 0
		var re := RegEx.create_from_string("^cap(\\d+)$")
		var m := re.search(a)
		if m != null:
			path = "res://docs/capitulos/%s.md" % a
			chapter = int(m.get_string(1))
		elif a.ends_with(".md"):
			path = a
		elif a.ends_with(".json") and _is_spec_list(a):
			path = a
		if path == "":
			legacy_slots.append(_slot_of(a))
			continue
		var list := _read_spec_file(path)
		for s in list:
			var spec: Dictionary = s
			if not spec.has("chapter"):
				spec["chapter"] = chapter if chapter > 0 else _chapter_of(String(spec["id"]))
			spec["source"] = path
			out.append(spec)
	for s in LEGACY:
		if legacy_all or legacy_slots.has(int(s["slot"])):
			var spec: Dictionary = s.duplicate(true)
			spec["chapter"] = 0
			spec["name"] = "Candidata %s" % spec["id"]
			spec["source"] = "tools/generate_levels.gd (LEGACY)"
			out.append(spec)
	return out


func _is_spec_list(path: String) -> bool:
	var v: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	return v is Array


## Lista de specs de um .json (lista) ou do primeiro bloco ```json de um .md.
func _read_spec_file(path: String) -> Array:
	var text := FileAccess.get_file_as_string(path)
	if text == "":
		print("ERRO: não consegui ler ", path)
		return []
	if path.ends_with(".md"):
		var a := text.find("```json")
		if a == -1:
			print("ERRO: %s não tem bloco ```json" % path)
			return []
		a = text.find("\n", a) + 1
		var b := text.find("```", a)
		text = text.substr(a, b - a)
	var v: Variant = JSON.parse_string(text)
	if not v is Array:
		print("ERRO: as specs de %s não são uma lista JSON" % path)
		return []
	return v


## "c1-07" -> 1 (primeiro grupo de dígitos).
func _chapter_of(id: String) -> int:
	var m := RegEx.create_from_string("\\d+").search(id)
	return int(m.get_string()) if m != null else 0


## Aceita "9", "p09", "cand_p09_1", "p09_12" ou um caminho .json e devolve o slot (int).
## Usa só o PRIMEIRO grupo de dígitos do nome ("cand_p09_1" -> 9, não 91).
func _slot_of(arg: String) -> int:
	var m := RegEx.create_from_string("\\d+").search(arg.get_file().get_basename())
	if m == null:
		print("AVISO: '%s' não tem número de slot; ignorado." % arg)
		return -1
	return int(m.get_string())


# ---------------------------------------------------------------- laço por fase

func _run_spec(spec: Dictionary, opts: Dictionary) -> Dictionary:
	var id: String = spec["id"]
	var hand: Array = spec["hand"]
	var hs := hand.size()
	print("")
	print("=== %s %s  mão=%s  exige=%s" % [id, spec.get("name", ""), hand, spec.get("need_events", [])])
	if spec.has("plan") and not _same_types(_fixed_plan(spec), hand):
		print("ERRO: %s: os tipos de `plan` %s não são os da `hand` %s; spec recusada." % [id, spec["plan"], hand])
		return {"id": id, "hand": hs, "tries": 0, "kept": 0, "ms": 0, "avg_solver_ms": 0.0, "max_solver_ms": 0}
	var t_start := Time.get_ticks_msec()
	var limit_ms := float(opts["seconds"]) * 1000.0
	var reasons := {}
	var stages := {}  # etapa -> [vezes, ms]
	var seen := {}
	var kept := 0
	var tries := 0
	var solver_n := 0
	var solver_ms := 0
	var max_ms := 0
	for t in range(1, int(opts["tries"]) + 1):
		if limit_ms > 0.0 and Time.get_ticks_msec() - t_start >= limit_ms:
			print("  limite de %.0f s atingido na tentativa %d" % [opts["seconds"], t])
			break
		tries += 1
		var rng := RandomNumberGenerator.new()
		rng.seed = _fnv("%s:%d:%d" % [id, opts["seed"], t])
		var lv := _random_level(rng, spec, bool(opts["construct"]))
		if lv.is_empty():
			_count(reasons, "sorteio")
			continue
		var key := JSON.stringify([lv["map"], lv["enemies"]])
		if seen.has(key):
			_count(reasons, "repetida")
			continue
		seen[key] = true
		var t0 := Time.get_ticks_msec()
		var many: Array = []
		var res := _evaluate(lv, spec, reasons, stages, many)
		if res.is_empty() and not many.is_empty():
			res = _tighten(lv, spec, reasons, stages, many)
			if not res.is_empty():
				lv = res["lv"]
		var dt := Time.get_ticks_msec() - t0
		solver_n += 1
		solver_ms += dt
		max_ms = maxi(max_ms, dt)
		if res.is_empty():
			continue
		kept += 1
		var path := _save(spec, lv, res, t, int(opts["seed"]))
		print("  ACEITA tentativa %d (%d ms): soluções=%d nv2=%d par_nv2=%d eventos=%s" % [
			t, dt, res["count"], res["wins2"], res["par2"], res["events"]])
		print("    ex=", _fmt_ex(res["example"]))
		print("    map=", JSON.stringify(lv["map"]), "  enemies=", JSON.stringify(lv["enemies"]))
		print("    gravada: ", path)
		if kept >= int(opts["keep"]):
			break
	var ms := Time.get_ticks_msec() - t_start
	var avg := float(solver_ms) / float(solver_n) if solver_n > 0 else 0.0
	print("=== %s: %d candidatas em %d tentativas, %.1f s; %d chegaram ao solucionador (média %.0f ms, máx %d ms); recusas=%s" % [
		id, kept, tries, ms / 1000.0, solver_n, avg, max_ms, reasons])
	var parts: Array = []
	for k in stages:
		var v: Array = stages[k]
		parts.append("%s %d× média %.0f ms" % [k, v[0], float(v[1]) / maxf(1.0, float(v[0]))])
	print("    etapas: ", "; ".join(parts))
	return {"id": id, "hand": hs, "tries": tries, "kept": kept, "ms": ms,
		"avg_solver_ms": avg, "max_solver_ms": max_ms}


func _count(d: Dictionary, k: String) -> void:
	d[k] = int(d.get(k, 0)) + 1


## Passos 2 a 5 do cabeçalho. Devolve {} (motivo em `reasons`) ou os números da candidata.
## Recusada só por ter soluções demais: as soluções vão para `many` (para _tighten).
func _evaluate(lv: Dictionary, spec: Dictionary, reasons: Dictionary, stages: Dictionary, many: Array) -> Dictionary:
	var hs: int = spec["hand"].size()
	var tutorial: bool = spec.get("tutorial", false)
	# 2. RULES 10.2: nada com menos guardiões vence em Poder 1.
	var t0 := Time.get_ticks_msec()
	if hs > 1:
		var smaller := Rules.solve(lv, 1, hs - 1, 1)
		_stage(stages, "2_menos", t0)
		if smaller["par"] != -1:
			_count(reasons, "vence_com_menos")
			return {}
	# 3. RULES 10.1 e 10.3: todas as soluções com a mão inteira, uma vez só.
	t0 = Time.get_ticks_msec()
	var sols := Rules.solutions(lv, 1)
	_stage(stages, "3_solucoes", t0)
	var rng_sol: Array = spec.get("sol_nv1", [1, MAX_SOLUTIONS])
	var lo := maxi(1, int(rng_sol[0]))
	var hi := int(rng_sol[1])
	if not tutorial:
		hi = mini(hi, MAX_SOLUTIONS)
	if sols.is_empty():
		_count(reasons, "sem_solucao")
		return {}
	if sols.size() < lo or sols.size() > hi:
		_count(reasons, "solucoes_%d" % sols.size() if sols.size() <= 12 else "solucoes_13+")
		if sols.size() > hi:
			many.append_array(sols)
		return {}
	# 4. Exigências de evento em toda solução (modo all).
	var need: Array = spec.get("need_events", [])
	var common := {}
	for si in sols.size():
		var f := _features(lv, sols[si])
		if si == 0:
			common = f
		else:
			for k in common.keys():
				if not f.has(k):
					common.erase(k)
		for n in need:
			if not LEVEL_NEEDS.has(String(n)) and not _has_need(f, String(n)):
				_count(reasons, "falta_" + String(n))
				return {}
	var wins1 := sols.size()
	if need.has("dirt_decides"):
		t0 = Time.get_ticks_msec()
		var decides := _dirt_decides(lv, wins1)
		_stage(stages, "4_rio_limpo", t0)
		if not decides:
			_count(reasons, "falta_dirt_decides")
			return {}
	# 5. RULES 10.4: margem em Poder 2 (para cedo no teto) e economia de no máximo 1 guardião.
	var cap := float(spec.get("margin_cap", 25))
	t0 = Time.get_ticks_msec()
	var r2 := Rules.solve(lv, 2, 99, int(floor(cap * wins1)) + 1)
	_stage(stages, "5_nv2", t0)
	if not r2["complete"]:
		_count(reasons, "margem_nv2")
		return {}
	if hs > 1 and int(r2["par"]) < hs - 1:
		_count(reasons, "nv2_economiza_2")
		return {}
	var wins2 := 0
	for k in r2["by_size"]:
		wins2 += int(r2["by_size"][k])
	var ev: Array = []
	for k in common:
		# `src_*` só serve para need_events e para a auditoria; não vai para meta.events.
		if not String(k).contains(":") and not String(k).begins_with("_") and not String(k).begins_with("src_"):
			ev.append(k)
	ev.sort()
	return {"count": wins1, "wins2": wins2, "par2": r2["par"], "events": ev, "example": sols[0]}


## Aperto: candidata recusada só por soluções demais (até TIGHTEN_MAX_SOLS) e com pedras
## abaixo do máximo da spec. Põe 1 pedra numa das TIGHTEN_TRIES casas de guardião mais usadas
## pelas soluções (fora da 1ª solução e das casas de início de invasor; empate em ordem de
## leitura) e reavalia TUDO (passos 2–5, _evaluate); se ainda sobra solução e pedra, repete.
## Só heurística de busca: a decisão é sempre a de _evaluate. Devolve o resultado com "lv".
func _tighten(lv: Dictionary, spec: Dictionary, reasons: Dictionary, stages: Dictionary, sols: Array) -> Dictionary:
	var rocks := 0
	for row in lv["map"]:
		rocks += String(row).count(Grid.PEDRA)
	if rocks >= _range_of(spec.get("rock_density", [0, 0])).y or sols.size() > TIGHTEN_MAX_SOLS:
		return {}
	var keep := {}
	for p in sols[0]:
		keep[p["cell"]] = true
	for e in lv["enemies"]:
		keep[Vector2i(e["x"], e["y"])] = true
	var freq := {}
	for sol in sols:
		for p in sol:
			if not keep.has(p["cell"]):
				freq[p["cell"]] = int(freq.get(p["cell"], 0)) + 1
	var cells: Array = freq.keys()
	cells.sort_custom(func(a, b):
		if freq[a] != freq[b]:
			return freq[a] > freq[b]
		return a.y < b.y or (a.y == b.y and a.x < b.x))
	for i in mini(TIGHTEN_TRIES, cells.size()):
		var c: Vector2i = cells[i]
		var lv2: Dictionary = lv.duplicate(true)
		var row: String = lv2["map"][c.y]
		lv2["map"][c.y] = row.substr(0, c.x) + Grid.PEDRA + row.substr(c.x + 1)
		_count(reasons, "aperto")
		var many: Array = []
		var res := _evaluate(lv2, spec, reasons, stages, many)
		if res.is_empty() and not many.is_empty():
			res = _tighten(lv2, spec, reasons, stages, many)
		if not res.is_empty():
			if not res.has("lv"):
				res["lv"] = lv2
			return res
	return {}


func _stage(stages: Dictionary, name: String, t0: int) -> void:
	var v: Array = stages.get(name, [0, 0])
	stages[name] = [int(v[0]) + 1, int(v[1]) + Time.get_ticks_msec() - t0]


func _has_need(f: Dictionary, need: String) -> bool:
	for alt in need.split("|", false):
		if f.has(alt.strip_edges()):
			return true
	return false


## O que acontece numa solução, lido dos eventos de Rules.resolve (Poder 1). Cada `kind` de
## evento com invasor vira uma feature (`bump`, `tonto`, `splash`, `drown`, `firm`, `defeat`,
## `pull`, `dirty`, `charm`...), também na forma `kind:tipo` (ex.: `splash:turista`).
## Features derivadas:
## - `ricochet`: a bola do Batatão gira E acerta alguém depois do giro (ricochete que importa);
## - `blaze`: o Boitatá incendeia a trilha E acerta alguém nela (hit com source boitata);
## - `move_then_hit`: invasor que já se moveu (`move`) leva `hit` ou `drown` depois;
## - `push_drown`: invasor que já se moveu (`move`) é afogado depois;
## - `pull_hit`: invasor puxado pela Cobra leva `hit` ou `drown` depois;
## - `src_<guardião>`: o guardião fere alguém (`hit.source`; a Iara também por `drown`);
## - `charm_hit`: o encantado do Boto acerta alguém (o mesmo que `src_boto`);
## - `dirty_move`: um rio fica sujo durante as ações (Garimpeiro entrou nele), não na fase 0;
## - `dirty_hit`: invasor parado em casa de rio sujo leva `hit` ou `bump` (a solução resolve
##   quem a Iara não pode afogar).
## - `gold_finish` (P16): a Mãe-de-Ouro derrota (`gold`) um invasor que JÁ tinha levado dano
##   antes na resolução (`hit`, `drown`, `bump`, `tonto` ou `burn`): ela finaliza o ferido.
## (Os eventos `ricochet` e `blaze` crus não viram feature: sem acerto eles não ensinam nada.)
func _features(lv: Dictionary, sol: Array) -> Dictionary:
	var r := Rules.resolve(lv, sol, 1)
	var types := {}
	var where := {}
	for e in Rules.new_enemies(lv):
		types[e["id"]] = e["type"]
		where[e["id"]] = e["pos"]
	var f := {}
	if r["win"]:
		f["_win"] = true  # não é evento: marca de vitória para o modo construtivo
	var moved := {}
	var pulled := {}
	var dirt := {}
	var hurt := {}
	var ric_open := false
	var acted := false
	for ev in r["events"]:
		var kind: String = ev["kind"]
		var who := ""
		if ev.has("id") and types.has(ev["id"]):
			who = types[ev["id"]]
		match kind:
			"act":
				ric_open = false
				acted = true
			"ricochet":
				ric_open = true
			"move":
				moved[ev["id"]] = true
				where[ev["id"]] = ev["to"]
			"pull":
				pulled[ev["id"]] = true
				where[ev["id"]] = ev["to"]
			"dirty":
				for c in ev["cells"]:
					dirt[c] = true
				if acted:
					_feat(f, "dirty_move", who)
			"hit":
				var src: String = ev.get("source", "")
				if src != "":
					f["src_" + src] = true
				if src == "boto":
					_feat(f, "charm_hit", who)
				if src == "batatao" and ric_open:
					_feat(f, "ricochet", who)
				if src == "boitata":
					_feat(f, "blaze", who)
				if moved.has(ev["id"]):
					_feat(f, "move_then_hit", who)
				if pulled.has(ev["id"]):
					_feat(f, "pull_hit", who)
				if dirt.has(where[ev["id"]]):
					_feat(f, "dirty_hit", who)
			"drown":
				f["src_iara"] = true
				if moved.has(ev["id"]):
					_feat(f, "move_then_hit", who)
					_feat(f, "push_drown", who)
				if pulled.has(ev["id"]):
					_feat(f, "pull_hit", who)
			"bump":
				if dirt.has(where[ev["id"]]):
					_feat(f, "dirty_hit", who)
			"gold":
				if hurt.has(ev["id"]):
					_feat(f, "gold_finish", who)
		# O golpe da própria Mãe-de-Ouro (logo antes do `gold`) não conta como ferida anterior.
		if kind in ["hit", "drown", "bump", "tonto", "burn"] and ev.has("id") and ev.get("source", "") != "mae_de_ouro":
			hurt[ev["id"]] = true
		if who != "":
			_feat(f, kind, who)
	return f


## O "gêmeo de rio limpo": a mesma fase com cada Garimpeiro trocado por um Grileiro (mesma
## vida, sem poder nenhum). Nenhuma regra é copiada: é só outra fase para o solucionador.
func _clean_twin(lv: Dictionary) -> Dictionary:
	var twin: Dictionary = lv.duplicate(true)
	for e in twin["enemies"]:
		if e["type"] == "garimpeiro":
			e["type"] = "grileiro"
	return twin


## `dirt_decides`: há Garimpeiro e o gêmeo de rio limpo tem MAIS vitórias em Poder 1 do que as
## `wins1` da fase. Só a Iara lê a sujeira e, com os guardiões do cap. 2, afogar nunca
## atrapalha ninguém depois dela: toda vitória real também vence no gêmeo, e as que sobram
## são jogadas que só o rio sujo faz perder.
func _dirt_decides(lv: Dictionary, wins1: int) -> bool:
	var has_digger := false
	for e in lv["enemies"]:
		if e["type"] == "garimpeiro":
			has_digger = true
	if not has_digger:
		return false
	var r := Rules.solve(_clean_twin(lv), 1, 99, wins1 + 1)
	return _wins(r) > wins1


## Vitórias somando todos os tamanhos de um resultado de Rules.solve.
func _wins(r: Dictionary) -> int:
	var total := 0
	for k in r["by_size"]:
		total += int(r["by_size"][k])
	return total


# ---------------------------------------------------------------- auditoria

## --audit: confere as fases prontas contra as exigências das specs. Devolve o código de saída.
func _audit(specs: Array, dir: String, only: Array) -> int:
	var by_id := {}
	for s in specs:
		by_id[String(s["id"])] = s
	var bad := 0
	var n := 0
	for lv in LevelLoader.load_chapter(dir):
		if lv.has("error"):
			print(lv["error"])
			bad += 1
			continue
		var id: String = lv["id"]
		if not by_id.has(id) or (not only.is_empty() and not only.has(id)):
			continue
		n += 1
		var spec: Dictionary = by_id[id]
		var t0 := Time.get_ticks_msec()
		var sols := Rules.solutions(lv, 1)
		var common := {}
		for si in sols.size():
			var f := _features(lv, sols[si])
			if si == 0:
				common = f
			else:
				for k in common.keys():
					if not f.has(k):
						common.erase(k)
		var missing: Array = []
		for need in spec.get("need_events", []):
			var ns := String(need)
			if LEVEL_NEEDS.has(ns):
				if not _dirt_decides(lv, sols.size()):
					missing.append(ns)
			elif sols.is_empty() or not _has_need(common, ns):
				missing.append(ns)
		var water := 0
		for row in lv["map"]:
			water += String(row).count(Grid.RIO)
		var extra := ""
		for e in lv["enemies"]:
			if e["type"] == "garimpeiro":
				extra = " vitorias_nv1_rio_limpo=%d" % _wins(Rules.solve(_clean_twin(lv), 1))
				break
		var hint: String = lv["hint"]
		if hint.length() > 90:
			missing.append("dica_longa")
		if int(lv["chapter"]) == 2 and (water < 2 or water > 10):
			missing.append("rio_fora_de_2_a_10")
		var nv2 := Rules.solve(lv, 2)
		print("%s sols_nv1=%d vitorias_nv2=%d par_nv2=%d rio=%d dica=%d%s %d ms %s" % [id, sols.size(),
			_wins(nv2), nv2["par"], water, hint.length(), extra, Time.get_ticks_msec() - t0,
			"[OK]" if missing.is_empty() else "[FALTA %s]" % ", ".join(missing)])
		var ev: Array = []
		for k in common:
			if not String(k).begins_with("_"):
				ev.append(k)
		ev.sort()
		print("    em toda solução: ", ", ".join(ev))
		for sol in sols:
			print("    sol ", _fmt_ex(sol))
		if not missing.is_empty():
			bad += 1
	print("AUDITORIA: %d fases, %d com falha" % [n, bad])
	return 0 if bad == 0 else 1


func _feat(f: Dictionary, name: String, who: String) -> void:
	f[name] = true
	if who != "":
		f[name + ":" + who] = true


# ---------------------------------------------------------------- sorteio do mapa

## [min, max] a partir de um número ou de uma lista.
func _range_of(v: Variant) -> Vector2i:
	if v is Array:
		var a: Array = v
		return Vector2i(int(a[0]), int(a[1]))
	return Vector2i(int(v), int(v))


func _random_level(rng: RandomNumberGenerator, spec: Dictionary, construct: bool) -> Dictionary:
	var grid: Array = []
	for y in Grid.SIZE:
		grid.append([".", ".", ".", ".", ".", "."])
	var fixed := _fixed_plan(spec)
	# Casas do `plan` ficam reservadas (como Mata) enquanto o mapa é sorteado; liberadas antes dos invasores.
	for p in fixed:
		grid[p["cell"].y][p["cell"].x] = "P"
	# Rio: faixas retas inteiras dentro do mapa.
	var rl := _range_of(spec.get("river_len", [2, 4]))
	for _b in int(spec.get("river", 0)):
		var n := rng.randi_range(rl.x, rl.y)
		var horizontal := rng.randi() % 2 == 0
		var x := rng.randi_range(0, Grid.SIZE - (n if horizontal else 1))
		var y := rng.randi_range(0, Grid.SIZE - (1 if horizontal else n))
		for k in n:
			var cx: int = x + (k if horizontal else 0)
			var cy: int = y + (0 if horizontal else k)
			if grid[cy][cx] != "P":  # casas do `plan` não recebem rio (cabeçalho, P16)
				grid[cy][cx] = Grid.RIO
	# Rio em manchas conectadas (P12); só sorteia se a spec tem a chave.
	if spec.has("water") and not _grow_water(rng, spec, grid):
		return {}
	# Trilha: caminho ortogonal conectado (passeio sem repetir casa) em casas de Mata.
	var trail: Array = []
	var tr := _range_of(spec.get("trail", 0))
	var tn := rng.randi_range(tr.x, tr.y)
	if tn > 0:
		trail = _random_walk(rng, grid, tn)
		if trail.is_empty():
			return {}
		for c in trail:
			grid[c.y][c.x] = Grid.TRILHA
	# Pedras: exatamente o número sorteado, em Mata.
	var rd := _range_of(spec.get("rock_density", [0, 0]))
	var nr := rng.randi_range(rd.x, rd.y)
	var mata := _cells_of(grid, [Grid.MATA])
	for _k in nr:
		if mata.is_empty():
			return {}
		var c: Vector2i = mata.pop_at(rng.randi_range(0, mata.size() - 1))
		grid[c.y][c.x] = Grid.PEDRA
	for p in fixed:
		grid[p["cell"].y][p["cell"].x] = Grid.MATA  # `plan` só com guardiões terrestres
	var rows: Array = []
	for y in Grid.SIZE:
		rows.append("".join(grid[y]))
	var hand: Array = spec["hand"]
	var lv := {"id": spec["id"], "name": spec.get("name", "?"), "period": String(spec.get("period", "dia")),
		"map": rows, "enemies": [], "hand": hand.duplicate()}
	# Modo construtivo: PLACEMENT_DRAWS posicionamentos da mão inteira (Rules.placement_error,
	# sem invasores ainda); para cada um, ENEMY_DRAWS sorteios de invasores, até ele vencer em
	# Poder 1 com os eventos exigidos. Só é um atalho do sorteio: quem decide é o solucionador.
	if not construct:
		var enemies0 := _random_enemies(rng, spec, grid, trail, {}, {})
		if enemies0.is_empty():
			return {}
		lv["enemies"] = enemies0
		return lv
	var need: Array = spec.get("need_events", [])
	for _pd in PLACEMENT_DRAWS:
		var plan: Array = []
		if fixed.is_empty():
			plan = _random_placement(rng, lv, hand)
		elif _plan_ok(lv, fixed):
			plan = fixed
		if plan.is_empty():
			continue
		var forbidden := {}
		var allowed := {}  # casa -> quantos guardiões que agem a alcançam
		for p in plan:
			forbidden[p["cell"]] = true
			# Invasor que começa fora do alcance de todo guardião que age nunca é alterado
			# (contrato de act_<id> em actions.gd): para este posicionamento vencer, todo
			# invasor começa no alcance de algum deles. Restringir o sorteio a essas casas não
			# perde nenhuma vitória do posicionamento.
			if not Rules.Guardians.GUARDIANS[p["type"]]["passive"]:
				for c in Rules.reach_cells(lv, plan, p):
					allowed[c] = int(allowed.get(c, 0)) + 1
		if allowed.is_empty():
			continue
		for _ed in ENEMY_DRAWS:
			var enemies := _random_enemies(rng, spec, grid, trail, forbidden, allowed)
			if enemies.is_empty():
				continue
			lv["enemies"] = enemies
			var f := _features(lv, plan)
			if not f.has("_win"):
				continue
			var good := true
			for n in need:
				if not LEVEL_NEEDS.has(String(n)) and not _has_need(f, String(n)):
					good = false
			# Necessário para a regra 10.2: se o posicionamento sem um dos guardiões já
			# vence, existe solução menor e o passo 2 recusaria a fase.
			for gi in plan.size():
				if not good:
					break
				var less: Array = plan.duplicate()
				less.remove_at(gi)
				if Rules.resolve(lv, less, 1)["win"]:
					good = false
			if good:
				return lv
	return {}


## `plan` da spec como posicionamentos ({type, cell, dir}); [] sem a chave.
func _fixed_plan(spec: Dictionary) -> Array:
	var out: Array = []
	for p in spec.get("plan", []):
		var a: Array = p
		out.append({"type": String(a[0]), "cell": Vector2i(int(a[1]), int(a[2])), "dir": int(a[3])})
	return out


## O `plan` é um posicionamento válido neste mapa (Rules.placement_error, um a um).
func _plan_ok(lv: Dictionary, plan: Array) -> bool:
	var hand: Array = lv["hand"]
	if not _same_types(plan, hand):
		return false  # a recusa com mensagem está em _run_spec (uma vez por spec)
	var placed: Array = []
	for p in plan:
		if Rules.placement_error(lv, placed, p["type"], p["cell"]) != "":
			return false
		placed.append(p)
	return true


## Os tipos do `plan` e da `hand` são os mesmos (contados, sem ordem).
func _same_types(plan: Array, hand: Array) -> bool:
	var a: Array = []
	for p in plan:
		a.append(String(p["type"]))
	var b: Array = []
	for g in hand:
		b.append(String(g))
	a.sort()
	b.sort()
	return a == b


## Posicionamento válido da mão inteira (na ordem da mão), casa e direção sorteadas.
func _random_placement(rng: RandomNumberGenerator, lv: Dictionary, hand: Array) -> Array:
	var placed: Array = []
	for g in hand:
		var gtype: String = g
		var spots: Array = []
		for y in Grid.SIZE:
			for x in Grid.SIZE:
				if Rules.placement_error(lv, placed, gtype, Vector2i(x, y)) == "":
					spots.append(Vector2i(x, y))
		if spots.is_empty():
			return []
		var cell: Vector2i = spots[rng.randi_range(0, spots.size() - 1)]
		var dir := rng.randi_range(0, 3) if Rules.Guardians.GUARDIANS[gtype]["directional"] else 0
		placed.append({"type": gtype, "cell": cell, "dir": dir})
	return placed


## Invasores da spec: `enemies_on_trail` deles (sorteados) começam na trilha; os outros em
## qualquer casa de terra (Mata ou Trilha). Nunca em Pedra (RULES 9), no rio nem em
## `forbidden` (casas do posicionamento do modo construtivo, RULES 2.3); se `allowed` não
## é vazio, só nas casas dele (modo construtivo). Com Boitatá na mão,
## sobra uma casa de Mata livre colada na trilha (RULES 4.5.1). [] se não couber.
func _random_enemies(rng: RandomNumberGenerator, spec: Dictionary, grid: Array, trail: Array, forbidden: Dictionary, allowed: Dictionary) -> Array:
	var types := _enemy_list(spec)
	var on_trail := int(spec.get("enemies_on_trail", 0))
	if on_trail > mini(types.size(), trail.size()):
		return []
	var order: Array = range(types.size())
	for k in range(order.size() - 1, 0, -1):  # Fisher-Yates com o rng da tentativa
		var j := rng.randi_range(0, k)
		var tmp: int = order[k]
		order[k] = order[j]
		order[j] = tmp
	var to_trail := {}
	for k in on_trail:
		to_trail[order[k]] = true
	var to_river := {}
	if spec.has("enemies_on_river"):
		var rr := _range_of(spec["enemies_on_river"])
		var want := rng.randi_range(rr.x, rr.y)
		var river_types: Array = spec.get("river_types", RIVER_TYPES)
		for k in order:
			if to_river.size() < want and not to_trail.has(k) and river_types.has(types[k]):
				to_river[k] = true
		if to_river.size() < want:
			return []
	var used := forbidden.duplicate()
	var enemies: Array = []
	for k in types.size():
		var pool: Array = []
		var weights: Array = []
		var total := 0
		var hp: int = Rules.Enemies.ENEMIES[types[k]]["hp"]
		var syms: Array = [Grid.TRILHA] if to_trail.has(k) else [Grid.MATA, Grid.TRILHA]
		if to_river.has(k):
			syms = [Grid.RIO]
		for c in _cells_of(grid, syms):
			if not used.has(c) and (to_river.has(k) or _enemy_ok(String(types[k]), grid[c.y][c.x])) and (allowed.is_empty() or allowed.has(c)):
				# Heurística de amostragem (não é regra): com vida > 1, casas alcançadas por
				# mais guardiões pesam mais (peso = cobertura ^ (vida - 1)).
				var w := 1
				if not allowed.is_empty():
					w = int(pow(int(allowed[c]), hp - 1))
				pool.append(c)
				weights.append(w)
				total += w
		if pool.is_empty():
			return []
		var pick := rng.randi_range(0, total - 1)
		var c: Vector2i = pool[0]
		for wi in pool.size():
			pick -= int(weights[wi])
			if pick < 0:
				c = pool[wi]
				break
		used[c] = true
		enemies.append({"type": types[k], "x": c.x, "y": c.y})
	var hand: Array = spec["hand"]
	if hand.has("boitata") and not trail.is_empty():
		var spot := false
		for c in trail:
			for d in Grid.ORTHO:
				var b: Vector2i = c + d
				if Grid.inside(b) and grid[b.y][b.x] == Grid.MATA and (not used.has(b) or forbidden.has(b)):
					spot = true
		if not spot:
			return []
	return enemies


func _enemy_list(spec: Dictionary) -> Array:
	var e: Variant = spec["enemies"]
	if e is Array:
		return (e as Array).duplicate()
	var out: Array = []
	var d: Dictionary = e
	for t in d:
		for _k in int(d[t]):
			out.append(t)
	return out


## Invasor pode começar na casa pela tabela de terrenos (RULES 9) e, por escolha do
## gerador, só em terra: o rio fica livre para o deslize/splash (a spec pede invasores
## começando no rio com `enemies_on_river`).
func _enemy_ok(_etype: String, sym: String) -> bool:
	return Terrain.TERRAIN[sym]["enemy"] and sym != Grid.RIO


func _cells_of(grid: Array, syms: Array) -> Array:
	var out: Array = []
	for y in Grid.SIZE:
		for x in Grid.SIZE:
			if syms.has(grid[y][x]):
				out.append(Vector2i(x, y))
	return out


## `water` casas de rio em `water_blobs` manchas conectadas que não se encostam (nem nas
## faixas de `river`), crescidas casa a casa em Mata. false se não couber.
func _grow_water(rng: RandomNumberGenerator, spec: Dictionary, grid: Array) -> bool:
	var wr := _range_of(spec["water"])
	var total := rng.randi_range(wr.x, wr.y)
	var br := _range_of(spec.get("water_blobs", 1))
	var blobs := clampi(rng.randi_range(br.x, br.y), 1, maxi(1, total))
	for b in blobs:
		var size := int(total / float(blobs)) + (1 if b < total % blobs else 0)
		var blob := {}
		for _k in size:
			var from: Array = _cells_of(grid, [Grid.MATA])
			if not blob.is_empty():
				from = []
				for c in blob:
					for d in Grid.ORTHO:
						var n: Vector2i = c + d
						if Grid.inside(n) and grid[n.y][n.x] == Grid.MATA and not from.has(n):
							from.append(n)
			var pool: Array = []
			for c in from:
				var touches := false
				for d in Grid.ORTHO:
					var n: Vector2i = c + d
					if Grid.inside(n) and grid[n.y][n.x] == Grid.RIO and not blob.has(n):
						touches = true
				if not touches:
					pool.append(c)
			if pool.is_empty():
				return false
			var pick: Vector2i = pool[rng.randi_range(0, pool.size() - 1)]
			grid[pick.y][pick.x] = Grid.RIO
			blob[pick] = true
	return true


## Passeio aleatório sem repetir casa, só por Mata, com `n` casas (conectado por construção).
## Cresce por uma das duas pontas; até 20 recomeços; [] se não couber.
func _random_walk(rng: RandomNumberGenerator, grid: Array, n: int) -> Array:
	var mata := _cells_of(grid, [Grid.MATA])
	if mata.size() < n:
		return []
	for _attempt in 20:
		var path: Array = [mata[rng.randi_range(0, mata.size() - 1)]]
		var inpath := {path[0]: true}
		while path.size() < n:
			var head_first := rng.randi() % 2 == 0
			var grown := false
			for side in 2:
				var at_head: bool = head_first == (side == 0)
				var end: Vector2i = path[path.size() - 1] if at_head else path[0]
				var nb: Array = []
				for d in Grid.ORTHO:
					var c: Vector2i = end + d
					if Grid.inside(c) and grid[c.y][c.x] == Grid.MATA and not inpath.has(c):
						nb.append(c)
				if nb.is_empty():
					continue
				var c2: Vector2i = nb[rng.randi_range(0, nb.size() - 1)]
				inpath[c2] = true
				if at_head:
					path.append(c2)
				else:
					path.push_front(c2)
				grown = true
				break
			if not grown:
				break
		if path.size() == n:
			return path
	return []


# ---------------------------------------------------------------- saída

func _save(spec: Dictionary, lv: Dictionary, res: Dictionary, t: int, base_seed: int) -> String:
	var id: String = spec["id"]
	var data := {
		"id": id, "chapter": int(spec["chapter"]), "name": spec.get("name", id), "hint": "",
		"period": String(lv.get("period", "dia")), "map": lv["map"], "enemies": lv["enemies"], "hand": lv["hand"],
		"par": lv["hand"].size(), "margin_cap": spec.get("margin_cap", 25),
		"meta": {
			"solutions_nv1": res["count"], "wins_nv2": res["wins2"], "par_nv2": res["par2"],
			"events": res["events"], "difficulty": spec.get("difficulty", 0),
			"generator": {"source": spec.get("source", ""), "seed": base_seed, "try": t},
		},
	}
	if spec.has("teaches"):
		data["meta"]["teaches"] = spec["teaches"]
	if spec.get("tutorial", false):
		data["tutorial"] = true
	var path := OUT_DIR + "/%s_%d.json" % [id, t]
	var f := FileAccess.open(path, FileAccess.WRITE)
	if f == null:
		print("ERRO: não consegui gravar ", path)
		return ""
	f.store_string(JSON.stringify(data, "  ", false) + "\n")
	f.close()
	return path


func _fmt_ex(ex: Array) -> String:
	var out := []
	for p in ex:
		var s: String = "%s(%d,%d)" % [p["type"], p["cell"].x, p["cell"].y]
		if Rules.Guardians.GUARDIANS[p["type"]]["directional"]:
			s += "^>v<"[p["dir"]]
		out.append(s)
	return " ".join(out)


## FNV-1a de 32 bits (estável entre versões do Godot, ao contrário de String.hash()).
func _fnv(s: String) -> int:
	var h := 2166136261
	for b in s.to_utf8_buffer():
		h = ((h ^ b) * 16777619) & 0xFFFFFFFF
	return h
