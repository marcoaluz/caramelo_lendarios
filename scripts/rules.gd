extends RefCounted
## Regras puras do Caramelo e os Lendários (sem interface).
## O mesmo código é usado pelo jogo e pelo solucionador de fases.

const Grid = preload("res://scripts/rules/grid.gd")

const SIZE := Grid.SIZE
const DIRS := Grid.DIRS
const DIAGS := Grid.DIAGS
const ORTHO := Grid.ORTHO

const MATA := Grid.MATA
const RIO := Grid.RIO
const PEDRA := Grid.PEDRA
const TRILHA := Grid.TRILHA

const Guardians = preload("res://scripts/data/guardians.gd")
const Enemies = preload("res://scripts/data/enemies.gd")
const Terrain = preload("res://scripts/data/terrain.gd")
const State = preload("res://scripts/rules/state.gd")
const Actions = preload("res://scripts/rules/actions.gd")

## Despacho por tabela: id habilitado -> Callable de Actions (act_<id> / reach_<id>).
static var _act: Dictionary = _build_dispatch("act_")
static var _reach: Dictionary = _build_dispatch("reach_")
## Fase 0 (RULES 3.1): phase0_enemy_<id>(st, e) dos invasores, depois phase0_<id>(st, p) dos passivos.
static var _phase0_enemy: Dictionary = _build_enemy_phase0()
static var _phase0: Dictionary = _build_dispatch("phase0_")
## Só para a poda do solucionador: idle_<id>(level, enemy_cells, p) -> bool (ver _search).
static var _idle: Dictionary = _build_dispatch("idle_")
## Ids habilitados, não passivos e com ação, na ordem global de ação (RULES 3.2).
static var _order: Array = _build_order()
## Os mesmos ids de _order, para consulta rápida (quem age na fase de ações).
static var _acts: Dictionary = _build_acts()


static func _build_dispatch(prefix: String) -> Dictionary:
	var script: Script = Actions
	var names := {}
	for m in script.get_script_method_list():
		names[m["name"]] = true
	var table := {}
	for id in Guardians.GUARDIANS:
		var row: Dictionary = Guardians.GUARDIANS[id]
		if row["enabled"] and names.has(prefix + id):
			table[id] = Callable(Actions, prefix + id)
	return table


static func _build_enemy_phase0() -> Dictionary:
	var script: Script = Actions
	var names := {}
	for m in script.get_script_method_list():
		names[m["name"]] = true
	var table := {}
	for id in Enemies.ENEMIES:
		var row: Dictionary = Enemies.ENEMIES[id]
		if row["enabled"] and names.has("phase0_enemy_" + id):
			table[id] = Callable(Actions, "phase0_enemy_" + id)
	return table


static func _build_acts() -> Dictionary:
	var d := {}
	for id in _order:
		d[id] = true
	return d


static func _build_order() -> Array:
	var ids := []
	for id in Guardians.GUARDIANS:
		var row: Dictionary = Guardians.GUARDIANS[id]
		if row["enabled"] and not row["passive"] and _act.has(id):
			ids.append(id)
	ids.sort_custom(func(a, b): return Guardians.GUARDIANS[a]["order"] < Guardians.GUARDIANS[b]["order"])
	return ids



static func inside(p: Vector2i) -> bool:
	return Grid.inside(p)


static func tile(level: Dictionary, p: Vector2i) -> String:
	return Grid.tile(level, p)


## Coluna "Ordem" da RULES 3.2; -1 se o guardião não existe.
static func order_index(gtype: String) -> int:
	if not Guardians.GUARDIANS.has(gtype):
		return -1
	var row: Dictionary = Guardians.GUARDIANS[gtype]
	return row["order"]


## Número mostrado na interface: posição relativa na mão ("P" para passivo). RULES 3.2.
static func relative_order(hand: Array, gtype: String) -> String:
	if not Guardians.GUARDIANS.has(gtype):
		return ""
	var row: Dictionary = Guardians.GUARDIANS[gtype]
	if row["passive"]:
		return "P"
	var rank := 1
	var seen := {}
	for other in hand:
		if seen.has(other) or other == gtype or not Guardians.GUARDIANS.has(other):
			continue
		seen[other] = true
		var orow: Dictionary = Guardians.GUARDIANS[other]
		if not orow["passive"] and orow["order"] < row["order"]:
			rank += 1
	return str(rank)


static func enemy_start_cells(level: Dictionary) -> Dictionary:
	var cells := {}
	for e in level["enemies"]:
		cells[Vector2i(e["x"], e["y"])] = true
	return cells


## Devolve "" se pode posicionar, ou o motivo em português se não pode.
## Ordem das checagens (e dos textos): primeiro a casa em si (_cell_error), depois os
## outros guardiões (_conflict_error). O solucionador usa as duas metades separadas.
static func placement_error(level: Dictionary, placements: Array, gtype: String, cell: Vector2i, ignore_index := -1) -> String:
	var err := _cell_error(level, gtype, cell)
	if err != "":
		return err
	return _conflict_error(placements, cell, ignore_index)


## Parte de placement_error que só depende da fase (mapa, invasores) e do tipo de guardião.
static func _cell_error(level: Dictionary, gtype: String, cell: Vector2i) -> String:
	if not inside(cell):
		return "Fora do mapa."
	var terr: Dictionary = Terrain.TERRAIN[tile(level, cell)]
	if not terr["land_guardian"] and not terr["water_guardian"]:
		return terr["deny"]
	if enemy_start_cells(level).has(cell):
		return "Já tem invasor aí."
	var g: Dictionary = Guardians.GUARDIANS[gtype]
	if g["aquatic"]:
		if not terr["water_guardian"]:
			return "%s %s só fica no rio." % [String(g["article"]).capitalize(), g["name"]]
	elif not terr["land_guardian"]:
		return terr["deny"]
	return ""


## Parte de placement_error que depende dos outros guardiões: casa, linha e coluna (RULES 2).
static func _conflict_error(placements: Array, cell: Vector2i, ignore_index := -1) -> String:
	for i in placements.size():
		if i == ignore_index:
			continue
		var other: Dictionary = placements[i]
		var oc: Vector2i = other["cell"]
		if oc == cell:
			return "Já tem guardião aí."
		if oc.y == cell.y:
			return "Só um guardião por linha."
		if oc.x == cell.x:
			return "Só um guardião por coluna."
	return ""


## Casas que cada guardião alcança (para mostrar o alcance antes de resolver).
static func reach_cells(level: Dictionary, placements: Array, p: Dictionary) -> Array:
	var occ := {}
	for q in placements:
		occ[q["cell"]] = true
	var gid: String = p["type"]
	if not _reach.has(gid):
		return []
	var fn: Callable = _reach[gid]
	return fn.call(level, occ, p)


static func new_enemies(level: Dictionary) -> Array:
	var list := []
	var i := 0
	for e in level["enemies"]:
		list.append({
			"id": i,
			"type": e["type"],
			"pos": Vector2i(e["x"], e["y"]),
			"hp": Enemies.ENEMIES[e["type"]]["hp"],
			"alive": true,
		})
		i += 1
	return list


## Resolve a fase. Devolve {win, events, combo, enemies}.
static func resolve(level: Dictionary, placements: Array, power) -> Dictionary:
	var st := State.new(level, placements, power)
	st.enemies = new_enemies(level)
	_run(st)
	return {"win": _all_down(st), "events": st.events, "combo": st.combo, "enemies": st.enemies}


## Fase 0 e ações na ordem global (RULES 3). Único caminho de resolução: o jogo (resolve)
## e o solucionador (solve) passam por aqui. `st` já tem placements, occ e enemies.
static func _run(st: State) -> void:
	_run_phase0(st)
	for gid in _order:
		for p in st.placements:
			if p["type"] == gid:
				_act_one(st, p)


## A ação de um guardião posicionado: alcance (o mesmo reach_<id> de reach_cells, com
## `st.occ`, que tem as casas dos mesmos placements; nenhuma regra escreve em occ),
## evento "act" e act_<id>.
static func _act_one(st: State, p: Dictionary) -> void:
	var gid: String = p["type"]
	var cells: Array = []
	if _reach.has(gid):
		var fn: Callable = _reach[gid]
		cells = fn.call(st.level, st.occ, p)
	if st.record_events:
		st.emit("act", {"guardian": gid, "cell": p["cell"], "cells": cells})
	var act: Callable = _act[gid]
	act.call(st, p, cells)


## Vitória: nenhum invasor de pé.
static func _all_down(st: State) -> bool:
	for e in st.enemies:
		if e["alive"]:
			return false
	return true


## Fase 0 na ordem da RULES 3.1: invasores (rio sujo, escudos), depois passivos (pegadas).
static func _run_phase0(st: State) -> void:
	for e in st.enemies:
		if _phase0_enemy.has(e["type"]):
			var fe: Callable = _phase0_enemy[e["type"]]
			fe.call(st, e)
	for gid in _phase0:
		for p in st.placements:
			if p["type"] == gid:
				var fp: Callable = _phase0[gid]
				fp.call(st, p)


static func stars(win: bool, power, used: int, par: int) -> int:
	if not win:
		return 0
	if _any_boosted(power):
		return 1
	if used <= par:
		return 3
	return 2


## Poder int > 1, ou Dictionary com algum guardião acima de 1 (RULES 7).
static func _any_boosted(power) -> bool:
	if power is Dictionary:
		var d: Dictionary = power
		for k in d:
			if int(d[k]) > 1:
				return true
		return false
	return int(power) > 1


# ---------------------------------------------------------------- solucionador

## Procura soluções. Devolve {par, count, example, by_size, complete}.
## par = menor número de guardiões que vence (-1 se nenhum); count = soluções com esse número;
## by_size[k] = soluções com k guardiões; example = a primeira solução de tamanho par na ordem
## de busca (subconjuntos da mão por máscara crescente, guardiões na ordem de ação, casas em
## ordem de leitura, direções 0..3). limit > 0: para ao achar `limit` soluções (somando todos
## os tamanhos) e devolve complete = false; os números ficam parciais, mas par e example já
## são os definitivos, porque os tamanhos são varridos do menor para o maior.
##
## Otimizações (P04; nenhuma muda contagens, ordem de busca nem exemplo; toda ação passa
## por _act_one, o mesmo código de resolve: nenhuma regra duplicada):
## 1. Casas válidas por tipo pré-calculadas com _cell_error (a mesma função de
##    placement_error); na busca só falta _conflict_error contra os já posicionados.
## 2. Estados reaproveitados (reset / copy_from), sem registro de eventos
##    (record_events = false: nenhuma regra lê eventos).
## 3. Busca incremental (_search_inc): cada guardião age uma vez por ramo, sobre a cópia
##    do estado deixado pelos anteriores, em vez de resolver tudo de novo em cada folha.
##    Prova em _search_inc. Fora dela (fase com fase 0), a busca direta (_search).
## 4. Direções "paradas" contadas em bloco (prova em _search_inc): se o 1o guardião a agir
##    é direcional e tem idle_<id> (hoje só o Caramelo), entre as direções de uma casa em
##    que a ação com certeza não faz nada só a primeira é resolvida; as vitórias dela
##    valem para as outras.
## 5. Mão com guardião repetido: máscaras diferentes podem dar o mesmo subconjunto (ex.: os
##    dois Sacis de caramelo/saci/saci). A busca de um subconjunto só depende da sequência
##    de tipos (fase e Poder fixos), então a segunda vez só soma as vitórias da primeira.
##    O exemplo não muda: se a primeira teve vitória, ela já gravou um exemplo antes.
static func solve(level: Dictionary, power = 1, max_size := 99, limit := 0) -> Dictionary:
	return _solve(level, power, max_size, limit, SEARCH_FAST)


## Modos de _solve. DIRECT desliga as otimizações 3 e 4 (resolve completo em cada folha,
## com _run): é a definição direta, que tests/test_solver.gd compara com a rápida.
## FORCE_REPLAY = FAST refazendo a parte já resolvida em toda casa (só para testes: com as
## regras de hoje nenhum guardião posterior cai numa casa perguntada, e o _replay nunca
## roda sozinho; ver _search_inc (b)).
const SEARCH_DIRECT := 0
const SEARCH_FAST := 1
const SEARCH_FORCE_REPLAY := 2


static func _solve(level: Dictionary, power, max_size: int, limit: int, mode: int) -> Dictionary:
	var hand: Array = level["hand"]
	var result := {"par": -1, "count": 0, "example": [], "by_size": {}, "complete": true}
	var n := hand.size()
	var ctx := _new_ctx(level, power, limit, mode)
	for size in range(1, min(n, max_size) + 1):
		var before := ctx.wins
		ctx.first = []
		var seen := {}  # otimização 5: subconjunto (já ordenado) -> vitórias
		for mask in range(1, 1 << n):
			if _bits(mask) != size:
				continue
			var subset := []
			for i in n:
				if mask & (1 << i):
					subset.append(hand[i])
			subset.sort_custom(func(a, b): return order_index(a) < order_index(b))
			var key := ",".join(subset)
			if seen.has(key):
				_add_wins(ctx, seen[key])
				if ctx.stopped:
					break
				continue
			var wins_before := ctx.wins
			_search_subset(ctx, subset)
			if ctx.stopped:
				break
			seen[key] = ctx.wins - wins_before
		var total := ctx.wins - before
		result["by_size"][size] = total
		if total > 0 and result["par"] == -1:
			result["par"] = size
			result["count"] = total
			result["example"] = ctx.first
		if ctx.stopped:
			result["complete"] = false
			break
	return result


## Todas as soluções com a mão inteira, na mesma ordem de busca de solve (para as
## ferramentas check e generate não repetirem a busca). Sem a otimização 4: cada direção
## parada vira uma solução própria na lista.
static func solutions(level: Dictionary, power = 1) -> Array:
	var ctx := _new_ctx(level, power, 0, SEARCH_FAST)
	ctx.idle = {}
	ctx.collect = true
	var subset: Array = level["hand"].duplicate()
	subset.sort_custom(func(a, b): return order_index(a) < order_index(b))
	if not subset.is_empty():
		_search_subset(ctx, subset)
	return ctx.collected


static func _new_ctx(level: Dictionary, power, limit: int, mode: int) -> SolveCtx:
	var hand: Array = level["hand"]
	var ctx := SolveCtx.new(level, power, limit, hand.size())
	ctx.incremental = mode != SEARCH_DIRECT
	ctx.force_replay = mode == SEARCH_FORCE_REPLAY
	ctx.enemies0 = new_enemies(level)
	ctx.base0.enemies = ctx.enemies0
	for e in ctx.enemies0:
		ctx.starts[e["pos"]] = true
		if _phase0_enemy.has(e["type"]):
			ctx.phase0_level = true
	for gtype in hand:
		if ctx.cells.has(gtype):
			continue
		var cells: Array = []
		for y in SIZE:
			for x in SIZE:
				var cell := Vector2i(x, y)
				if _cell_error(level, gtype, cell) == "":
					cells.append(cell)
		ctx.cells[gtype] = cells
		var dirs: Array = [0, 1, 2, 3] if Guardians.GUARDIANS[gtype]["directional"] else [0]
		ctx.dirs[gtype] = dirs
		if ctx.incremental and _idle.has(gtype) and dirs.size() > 1:
			var fn: Callable = _idle[gtype]
			var idle := {}
			for cell in cells:
				var flags: Array = []
				for d in dirs:
					flags.append(fn.call(level, ctx.starts, {"type": gtype, "cell": cell, "dir": d}))
				idle[cell] = flags
			ctx.idle[gtype] = idle
	return ctx


## Busca um subconjunto já na ordem de ação. Sem fase 0 (de invasor da fase ou de guardião
## do subconjunto), nada acontece antes da ação do 1o guardião: condição das otimizações 3 e 4.
static func _search_subset(ctx: SolveCtx, subset: Array) -> void:
	var no_phase0 := not ctx.phase0_level
	for g in subset:
		if _phase0.has(g):
			no_phase0 = false
	if ctx.incremental and no_phase0:
		ctx.collapse = ctx.idle.has(subset[0])
		_search_inc(ctx, subset, 0, ctx.base0, {})
	else:
		ctx.collapse = false
		_search(ctx, subset, 0)


## Estado da busca: estados e Arrays reaproveitados entre ramos.
class SolveCtx:
	var limit: int
	var st: ResolveState  # folha da busca direta
	var base0: ResolveState  # estado inicial (só invasores); nunca é alterado
	var pool: Array = []  # [i] = estado depois da ação do guardião i (busca incremental)
	var replay: Array = []  # [i] = estado refeito das ações 0..i-1 (busca incremental)
	var views: Array = []  # [i] = OccView usado por pool[i]
	var enemies0: Array  # molde: new_enemies(level)
	var placed: Array = []
	var cells := {}  # tipo -> casas válidas (só terreno e invasores), em ordem de leitura
	var dirs := {}  # tipo -> direções testadas
	var starts := {}  # casas de início dos invasores
	var idle := {}  # tipo -> {casa -> [bool por direção]}: idle_<id> com invasores no início
	var phase0_level := false  # algum invasor da fase tem fase 0 (age antes de todo guardião)
	var collapse := false  # otimização 4 vale para o subconjunto atual
	var incremental := true  # otimizações 3 e 4 (false = SEARCH_DIRECT)
	var force_replay := false  # SEARCH_FORCE_REPLAY (testes)
	var collect := false  # guarda toda vitória em `collected` (Rules.solutions)
	var collected: Array = []
	var wins := 0
	var first: Array = []  # primeira vitória do tamanho atual
	var stopped := false

	func _init(p_level: Dictionary, p_power, p_limit: int, n: int) -> void:
		limit = p_limit
		st = _quiet(p_level, p_power)
		base0 = _quiet(p_level, p_power)
		for i in n:
			pool.append(_quiet(p_level, p_power))
			replay.append(_quiet(p_level, p_power))
			views.append(ResolveState.OccView.new())

	func _quiet(p_level: Dictionary, p_power) -> ResolveState:
		var s := ResolveState.new(p_level, placed, p_power)
		s.record_events = false
		return s


static func _bits(m: int) -> int:
	var c := 0
	while m > 0:
		c += m & 1
		m >>= 1
	return c


## Conta uma vitória na posição atual de ctx.placed.
static func _win(ctx: SolveCtx) -> void:
	ctx.wins += 1
	if ctx.collect:
		ctx.collected.append(ctx.placed.duplicate(true))
	if ctx.first.is_empty():
		ctx.first = ctx.placed.duplicate(true)
	if ctx.limit > 0 and ctx.wins >= ctx.limit:
		ctx.stopped = true


## Soma vitórias repetidas (otimizações 4 e 5) respeitando `limit`.
static func _add_wins(ctx: SolveCtx, w: int) -> void:
	if w <= 0:
		return
	if ctx.limit > 0 and ctx.wins + w >= ctx.limit:
		ctx.wins = ctx.limit
		ctx.stopped = true
		return
	ctx.wins += w


## Busca direta: posiciona todos e resolve a folha inteira com _run.
static func _search(ctx: SolveCtx, subset: Array, idx: int) -> void:
	var placed := ctx.placed
	if idx == subset.size():
		var st := ctx.st
		st.reset(placed)
		st.enemies = ctx.enemies0.duplicate(true)
		_run(st)
		if _all_down(st):
			_win(ctx)
		return
	var gtype: String = subset[idx]
	var cells: Array = ctx.cells[gtype]
	var dirs: Array = ctx.dirs[gtype]
	for cell in cells:
		if _conflict_error(placed, cell) != "":
			continue
		for d in dirs:
			placed.append({"type": gtype, "cell": cell, "dir": d})
			_search(ctx, subset, idx + 1)
			placed.pop_back()
			if ctx.stopped:
				return


## Busca incremental. `base` = estado depois das ações dos guardiões 0..idx-1 (já em
## ctx.placed), calculado com a ocupação só deles; `reads` = casas cuja ocupação essas
## ações perguntaram (OccView). Por que dá o mesmo resultado que a busca direta:
## (a) Ordem: o subconjunto está na ordem de ação (sort por order; ordens únicas, ver
##     test_dados) e _run age na ordem de _order e, no mesmo tipo, na ordem de placements.
##     Logo _run = _act_one de cada placement que age (_acts), na ordem de placements.
##     Sem fase 0 (condição de entrada), nada roda antes da ação do guardião 0.
## (b) Uma ação só enxerga os outros guardiões pela ocupação (occ.has: o próprio p, nunca
##     o `dir` de outro nem st.placements; contrato em actions.gd). Se um guardião
##     posicionado depois cai numa casa que ninguém perguntou, cada pergunta feita teria a
##     mesma resposta, e (determinismo) as ações já feitas dão exatamente o mesmo estado.
##     Se cai numa casa perguntada, as ações 0..idx-1 são refeitas do zero com ele no mapa
##     (_replay), e vale de novo a mesma garantia para os próximos. Hoje isso não acontece
##     (a única ação que pergunta é a do Caramelo, na linha/coluna dele, onde a RULES 2 não
##     deixa outro guardião), mas fica pronto para regras novas; SEARCH_FORCE_REPLAY testa.
## (c) Na folha, o estado é o de _run com todos posicionados: mesma vitória.
## Otimização 4 (direções paradas; só no guardião 0, com ctx.collapse):
## (d) Por (a), quando o guardião 0 age todo invasor está vivo na casa de início, e
##     idle[cell][d] = idle_<id>(level, casas de início, p) garante que a ação dele não faz
##     nada, haja os guardiões que houver (prova de cada idle_<id> ao lado da ação, em
##     actions.gd). Para a mesma casa e os mesmos demais guardiões, duas direções paradas
##     dão a mesma resolução: mesma ocupação, mesma ação nula, e por (b) ninguém lê o `dir`
##     dele (só o evento "act" mudaria, e ele não é gravado). As vitórias da primeira
##     direção parada valem para cada uma das seguintes.
## (e) Ordem e exemplo: a busca percorre casas e direções na mesma ordem da busca direta;
##     a primeira direção parada é resolvida no lugar dela, e as seguintes só repetem
##     resultados já vistos, então a primeira vitória na ordem não muda.
static func _search_inc(ctx: SolveCtx, subset: Array, idx: int, base: ResolveState, reads: Dictionary) -> void:
	var placed := ctx.placed
	var gtype: String = subset[idx]
	var cells: Array = ctx.cells[gtype]
	var dirs: Array = ctx.dirs[gtype]
	var acts: bool = _acts.has(gtype)
	var last: bool = idx + 1 == subset.size()
	var child: ResolveState = ctx.pool[idx]
	var view: ResolveState.OccView = ctx.views[idx]
	var idle: Dictionary = ctx.idle[gtype] if idx == 0 and ctx.collapse else {}
	for cell in cells:
		if _conflict_error(placed, cell) != "":
			continue
		var b := base
		var r := reads
		if reads.has(cell) or (ctx.force_replay and idx > 0):  # (b): refaz as anteriores
			b = ctx.replay[idx]
			r = _replay(ctx, b, idx, cell)
		var flags: Array = idle[cell] if not idle.is_empty() else []
		var idle_wins := -1
		for di in dirs.size():
			var is_idle: bool = not flags.is_empty() and flags[di]
			if is_idle and idle_wins >= 0:  # (d)
				_add_wins(ctx, idle_wins)
				if ctx.stopped:
					return
				continue
			var wins_before := ctx.wins
			var p := {"type": gtype, "cell": cell, "dir": dirs[di]}
			placed.append(p)
			child.copy_from(b)
			child.placements = placed
			if last:
				# Último guardião: ninguém depois dele, então não é preciso anotar perguntas.
				var occ := {}
				for q in placed:
					occ[q["cell"]] = true
				child.occ = occ
				if acts:
					_act_one(child, p)
				if _all_down(child):
					_win(ctx)
			else:
				view.cells = {}
				for q in placed:
					view.cells[q["cell"]] = true
				view.reads = r.duplicate()
				child.occ = view
				if acts:
					_act_one(child, p)
				_search_inc(ctx, subset, idx + 1, child, view.reads)
			placed.pop_back()
			if ctx.stopped:
				return
			if is_idle:
				idle_wins = ctx.wins - wins_before


## Refaz do zero as ações dos guardiões 0..idx-1 com mais um guardião em `cell`.
## Devolve as casas perguntadas (ver _search_inc (b)).
static func _replay(ctx: SolveCtx, st: ResolveState, idx: int, cell: Vector2i) -> Dictionary:
	var placed := ctx.placed
	st.copy_from(ctx.base0)
	st.placements = placed
	var v := ResolveState.OccView.new()
	for q in placed:
		v.cells[q["cell"]] = true
	v.cells[cell] = true
	st.occ = v
	for k in idx:
		var q: Dictionary = placed[k]
		if _acts.has(q["type"]):
			_act_one(st, q)
	return v.reads
