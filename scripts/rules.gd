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
## Só para as podas do solucionador: touch_<id>(st, p) -> Array (otimização 8, ver _search_inc (j)).
static var _touch: Dictionary = _build_dispatch("touch_")
## Só para as podas do solucionador: never_clears_<id>() (otimização 8, ver _search_inc (k)).
static var _never_clears: Dictionary = _build_dispatch("never_clears_")
## Só para as podas do solucionador: max_dmg_<id>(power, etype) (otimização 9, ver _search_inc (l)).
static var _act_class: Dictionary = _build_dispatch("act_class_")  # act_class_<id>(level, p) (otimização 10, (m))
static var _max_dmg: Dictionary = _build_dispatch("max_dmg_")
## Só para as podas do solucionador: max_target_hp_<id>(power, etype) (otimização 11, ver _floor_after).
static var _max_target: Dictionary = _build_dispatch("max_target_hp_")
## Só para as podas do solucionador: targets_only_<id>() (otimização 12, ver _search_inc (o)).
static var _targets_only: Dictionary = _build_dispatch("targets_only_")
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


## RULES 4.16.10: índices dos posicionamentos na roda do Boi-bumbá (a interface usa a mesma conta).
static func dancers(placements: Array) -> Array:
	var wheel := {}
	for p in placements:
		if p["type"] == "boi_bumba":
			for c in Actions.diagonals(p["cell"]):
				wheel[c] = true
	var out := []
	for i in placements.size():
		if wheel.has(placements[i]["cell"]) and not Guardians.GUARDIANS[placements[i]["type"]]["passive"]:
			out.append(i)
	return out


static func enemy_start_cells(level: Dictionary) -> Dictionary:
	var cells := {}
	for e in level["enemies"]:
		cells[Vector2i(e["x"], e["y"])] = true
	return cells


## Devolve "" se pode posicionar, ou o motivo em português se não pode.
## Ordem das checagens (e dos textos): primeiro a casa em si (_cell_error), depois os
## outros guardiões (_conflict_error), e por fim o alvo do ET (RULES 2.6.8). O solucionador usa
## as duas primeiras metades separadas. `target` (sem tipo: null = ausente, não confere o alvo)
## só vale para guardião com alvo (o ET de Varginha); os outros ignoram.
static func placement_error(level: Dictionary, placements: Array, gtype: String, cell: Vector2i, ignore_index := -1, target = null) -> String:
	var err := _cell_error(level, gtype, cell)
	if err != "":
		return err
	err = _conflict_error(placements, cell, ignore_index)
	if err != "":
		return err
	if target is Vector2i and is_targeted(gtype):
		return _target_error(level, cell, target)
	return ""


## Guardião cujo posicionamento leva `target` (RULES 2.7; hoje só o ET de Varginha).
static func is_targeted(gtype: String) -> bool:
	return Guardians.GUARDIANS.has(gtype) and Guardians.GUARDIANS[gtype].get("targeted", false)


## Checagem 8 da RULES 2.6: alvo do ET (fora do grid, na casa dele, longe demais, Pedra).
static func _target_error(level: Dictionary, cell: Vector2i, target: Vector2i) -> String:
	if not inside(target):
		return "O ET só solta dentro do mapa."
	if target == cell:
		return "O ET não solta em cima dele."
	if abs(target.x - cell.x) + abs(target.y - cell.y) > Actions.ET_RADIUS:
		return "Longe demais: o ET solta até 3 casas dele."
	if tile(level, target) == PEDRA:
		return "O ET não solta na pedra."
	return ""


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
	_act_with(st, p, _reach_of(st.level, st.occ, p))


## Alcance de um guardião que age (reach_<id>; [] se não tem). Depende só de mapa, p e occ.
static func _reach_of(level: Dictionary, occ, p: Dictionary) -> Array:
	var gid: String = p["type"]
	if _reach.has(gid):
		var fn: Callable = _reach[gid]
		return fn.call(level, occ, p)
	return []


## Resto de _act_one, com `cells` = _reach_of(st.level, st.occ, p) já calculado.
static func _act_with(st: State, p: Dictionary, cells: Array) -> void:
	var gid: String = p["type"]
	st.actor_bonus = 1 if not st.dance.is_empty() and st.dance.has(p["cell"]) else 0  # RULES 4.16.4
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


## Fase 0 na ordem da RULES 3.1: invasores (rio sujo, escudos), depois passivos, na ordem da
## tabela de guardiões (pegadas, marca, dança).
const PHASE0_ENEMY_ORDER := ["garimpeiro", "influencer"]


static func _run_phase0(st: State) -> void:
	_run_phase0_enemies(st)
	for gid in _phase0:
		for p in st.placements:
			if p["type"] == gid:
				var fp: Callable = _phase0[gid]
				fp.call(st, p)


## Primeira parte da fase 0: a dos invasores. Por tipo, na ordem de PHASE0_ENEMY_ORDER
## (garimpeiro antes de influencer): todos os `dirty`, depois todos os `shield`, mesmo com
## Influencer de id menor (RULES 3.1). O solucionador roda esta mesma função uma vez no
## estado inicial (otimização 7, ver _new_ctx).
static func _run_phase0_enemies(st: State) -> void:
	for etype in PHASE0_ENEMY_ORDER:
		if not _phase0_enemy.has(etype):
			continue
		var fe: Callable = _phase0_enemy[etype]
		for e in st.enemies:
			if e["type"] == etype:
				fe.call(st, e)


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
##    Prova em _search_inc. Vale também com passivo de fase 0 de guardião (Curupira, P08),
##    nas condições de _inc_ok; fora delas, a busca direta (_search).
## 4. Direções "paradas" contadas em bloco (prova em _search_inc): se o 1o guardião a agir
##    é direcional e tem idle_<id> (hoje Caramelo e Batatão), entre as direções de uma casa em
##    que a ação com certeza não faz nada só a primeira é resolvida; as vitórias dela
##    valem para as outras.
## 5. Mão com guardião repetido: máscaras diferentes podem dar o mesmo subconjunto (ex.: os
##    dois Sacis de caramelo/saci/saci). A busca de um subconjunto só depende da sequência
##    de tipos (fase e Poder fixos), então a segunda vez só soma as vitórias da primeira.
##    O exemplo não muda: se a primeira teve vitória, ela já gravou um exemplo antes.
## 6. Folha sem alcance (P08; prova em _search_inc (f)): o último guardião do subconjunto
##    só é resolvido se o alcance dele cobre todo invasor ainda vivo; senão a folha perde.
##    Antes, o teste barato (g) com o alcance sem ocupação, pré-calculado por casa e direção;
##    folhas indexadas por alcance (h); e o penúltimo guardião é pulado quando nenhum
##    posicionamento do último cobre quem ele não alcança (i). Provas (f)–(i) em _search_inc;
##    contratos de act_/reach_ em actions.gd, conferidos em tests/test_solver.gd.
## 7. Fase 0 dos invasores no estado inicial (P10; prova em _phase0_in_base0): Garimpeiro e
##    Influencer não dependem dos guardiões, então a fase 0 deles roda uma vez em base0 e a
##    fase com eles também usa a busca incremental e as otimizações 4 e 6.
## 8. Alcance do momento (P10; provas em _search_inc (j) e (k)): guardião de alcance largo
##    (Boto; P11: Cobra Grande) tem touch_<id>(st, p), as casas que a ação pode alterar com o
##    estado do começo dela, e never_clears_<id>() (a ação nunca derruba o último invasor; só o
##    Boto); as podas (f) e (i) usam isso além do alcance sem ocupação.
## 9. Teto de dano (P11; provas em _search_inc (l) e _hopeless): max_dmg_<id>(power, etype) = o
##    máximo de vida que um invasor perde numa ação do guardião (-1 = sem teto). Um subconjunto
##    inteiro é pulado se algum invasor tem mais vida que a soma dos tetos dele; uma folha, se algum
##    vivo tem mais vida que o teto do último; e o penúltimo, na poda (i), se algum vivo não cai nem
##    com os dois tetos somados.
## 10. Ação por classe (P11; prova em _search_inc (m)): act_class_<id>(level, p) (hoje a Cobra: a
##    região de rio). Nas folhas do último guardião, duas casas da mesma classe que a ação não
##    perguntou dão o mesmo resultado; a segunda reaproveita a vitória (ou derrota) da primeira.
## 11. Vida de alvo e nó sem saída (P15; provas em _floor_after e _search_inc (n)):
##    max_target_hp_<id>(power, etype) (hoje a Mãe-de-Ouro: P) = a ação só altera quem começa com
##    vida <= esse valor. Os tetos da otimização 9 passam a ser contados em sequência (quem tem
##    mais vida que o limite não perde nada naquela ação), e um nó do meio da busca é pulado se,
##    no estado depois do passo dele, algum vivo não cai com os guardiões que faltam e nenhum deles
##    pode ficar numa casa que os anteriores perguntaram.
## 12. Ação só pelos alvos (P15; prova em _search_inc (o)): targets_only_<id>() (hoje a Mãe-de-Ouro)
##    = alcance e ação não perguntam a ocupação e a ação só depende da casa pelo conjunto de casas do
##    alcance com invasor vivo. No último guardião, as folhas de casa não perguntada que cobrem todos
##    os vivos têm o mesmo conjunto: a primeira é resolvida e as outras reaproveitam a vitória.
static func solve(level: Dictionary, power = 1, max_size := 99, limit := 0) -> Dictionary:
	return _solve(level, power, max_size, limit, SEARCH_FAST)


## P26 (INFINITO §4.5): a mesma busca de solve(level, power) completo (sem max_size nem limit),
## com a chave extra "work" = contador de trabalho determinístico (nós da busca, ver _tick). As
## outras chaves são as de solve. work_cap > 0: para assim que work passa de work_cap e devolve
## "over_cap": true e complete = false (números parciais; serve só para recusar). Com work_cap = 0,
## ou quando a busca acaba antes do teto, par/count/example/by_size/complete são exatamente os de
## solve(level, power): o contador só soma um int e o teto só liga ctx.stopped, que toda busca já
## respeita (o mesmo caminho do `limit`). O relógio nunca entra: mesma fase = mesmo "work".
static func solve_work(level: Dictionary, power = 1, work_cap := 0) -> Dictionary:
	return _solve(level, power, 99, 0, SEARCH_FAST, work_cap, true)


## Modos de _solve. DIRECT desliga as otimizações 3 e 4 (resolve completo em cada folha,
## com _run): é a definição direta, que tests/test_solver.gd compara com a rápida.
## FORCE_REPLAY = FAST refazendo a parte já resolvida em toda casa (só para testes: com as
## regras sem Batatão o _replay nunca roda sozinho; ver _search_inc (b)).
const SEARCH_DIRECT := 0
const SEARCH_FAST := 1
const SEARCH_FORCE_REPLAY := 2


static func _solve(level: Dictionary, power, max_size: int, limit: int, mode: int, work_cap := 0, with_work := false) -> Dictionary:
	var hand: Array = level["hand"]
	var result := {"par": -1, "count": 0, "example": [], "by_size": {}, "complete": true}
	var n := hand.size()
	var ctx := _new_ctx(level, power, limit, mode)
	ctx.work_cap = work_cap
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
	if with_work:  # só solve_work: solve e os testes que comparam str(_solve) não veem a chave
		result["work"] = ctx.work
		result["over_cap"] = ctx.over_cap
	return result


## Todas as soluções com a mão inteira, na mesma ordem de busca de solve (para as
## ferramentas check e generate não repetirem a busca). Sem a otimização 4: cada direção
## parada vira uma solução própria na lista.
## limit > 0 (P18): para na `limit`-ésima solução e devolve só as primeiras `limit` da mesma
## ordem (um prefixo da lista completa). Não muda poda nem ordem: o limite só liga
## ctx.stopped em _win, e toda busca já volta quando ctx.stopped (o mesmo de solve(limit)).
## Quem precisa saber se havia mais pede limit = máximo aceito + 1.
static func solutions(level: Dictionary, power = 1, limit := 0) -> Array:
	var ctx := _new_ctx(level, power, limit, SEARCH_FAST)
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
		if _phase0_enemy.has(e["type"]):
			ctx.phase0_leaf = true
	if ctx.phase0_leaf and ctx.incremental:
		_phase0_in_base0(ctx)
	for e in ctx.enemies0:  # otimização 11: vida nunca sobe, então nenhum invasor passa disto
		ctx.hmax = maxi(ctx.hmax, int(e["hp"]))
	for e in ctx.base0.enemies:  # (d): invasores quando o 1o guardião que age começa
		if e["alive"]:
			ctx.starts[e["pos"]] = true
	for gtype in hand:
		if ctx.cells.has(gtype):
			continue
		_fill_caps(ctx, gtype)
		var cells: Array = []
		for y in SIZE:
			for x in SIZE:
				var cell := Vector2i(x, y)
				if _cell_error(level, gtype, cell) == "":
					cells.append(cell)
		ctx.cells[gtype] = cells
		ctx.cell_set[gtype] = _cell_set(cells)
		var dirs: Array = [0, 1, 2, 3] if Guardians.GUARDIANS[gtype]["directional"] else [0]
		ctx.dirs[gtype] = dirs
		if is_targeted(gtype):  # RULES 4.13.10: no lugar das direções, os alvos de cada casa
			var td := {}
			for cell in cells:
				td[cell] = _reach_of(level, {}, {"type": gtype, "cell": cell, "dir": 0})
			ctx.tdirs[gtype] = td
		# otimização 10 (m): classe de cada folha. Com o Boi na mão o golpe depende também da casa
		# (par ou não, RULES 4.16.4): sem classe.
		if ctx.incremental and _act_class.has(gtype) and not hand.has("boi_bumba"):
			var kf: Callable = _act_class[gtype]
			var kc := {}
			for cell in cells:
				var ks: Array = []
				for d in dirs:
					ks.append(kf.call(level, {"type": gtype, "cell": cell, "dir": d}))
				kc[cell] = ks
			ctx.klass[gtype] = kc
		if ctx.incremental and _idle.has(gtype) and dirs.size() > 1:
			var fn: Callable = _idle[gtype]
			var idle := {}
			for cell in cells:
				var flags: Array = []
				for d in dirs:
					flags.append(fn.call(level, ctx.starts, {"type": gtype, "cell": cell, "dir": d}))
				idle[cell] = flags
			ctx.idle[gtype] = idle
		if ctx.incremental and _acts.has(gtype):  # otimização 6 (g): alcance sem ocupação
			var r0 := {}
			var cover := {}  # (h): casa -> PackedInt32Array crescente de folhas ci*LEAF_W+di que a alcançam
			var index := {}  # casa -> ci
			for ci in cells.size():
				var cell: Vector2i = cells[ci]
				index[cell] = ci
				var sets: Array = []
				var cdirs: Array = _dirs_at(ctx, gtype, cell)
				for di in cdirs.size():
					var rs := {}
					for c in _reach_of(level, {}, _mk_p(gtype, cell, cdirs[di])):
						rs[c] = true
						if not cover.has(c):
							cover[c] = PackedInt32Array()
						var arr: PackedInt32Array = cover[c]
						arr.append(ci * LEAF_W + di)
						cover[c] = arr
					sets.append(rs)
				r0[cell] = sets
			ctx.reach0[gtype] = r0
			ctx.cover[gtype] = cover
			ctx.cell_index[gtype] = index
	return ctx


## Otimização 9: tetos de dano de `gtype` contra cada tipo de invasor da fase, com o Poder dele.
## cap = max_dmg_<id> (-1 = sem teto, ou o guardião não tem max_dmg_<id>). lcap = o que o último
## guardião pode tirar de quem está vivo para a folha vencer: 0 se never_clears_<id> (se há
## alguém vivo quando ele age, a folha perde; um vivo tem vida >= 1), senão cap.
static func _fill_caps(ctx: SolveCtx, gtype: String) -> void:
	var caps := {}
	var lcaps := {}
	var mts := {}
	var pw := ctx.base0.power_of(gtype)
	# RULES 4.14.12, 4.15.12 e 4.16.16.7: com a Cuca na mão vale o pior caso entre o tipo e o terrestre
	# comum (sapo); com a Caipora e com o Boi, cada golpe pode valer +1. Cada guardião fere um mesmo
	# invasor no máximo uma vez por ação, então o teto sobe só isso. Teto maior que o real nunca erra.
	var hand: Array = ctx.st.level["hand"]
	var extra := int(hand.has("caipora")) + int(hand.has("boi_bumba"))
	for e in ctx.enemies0:
		var et: String = e["type"]
		var c := -1
		if _max_dmg.has(gtype):
			var fn: Callable = _max_dmg[gtype]
			c = fn.call(pw, et)
			if hand.has("cuca"):
				var frog: int = fn.call(pw, "lenhador")
				c = -1 if c < 0 or frog < 0 else maxi(c, frog)
			if c > 0:
				c += extra
		caps[et] = c
		lcaps[et] = 0 if _never_clears.has(gtype) else c
		var m := -1
		if _max_target.has(gtype):  # otimização 11
			var fm: Callable = _max_target[gtype]
			m = fm.call(pw, et)
		mts[et] = m
	ctx.cap[gtype] = caps
	ctx.lcap[gtype] = lcaps
	ctx.mt[gtype] = mts
	# Otimização 11, em tabela (só desempenho: os mesmos valores de _floor_after). Vida atual de um
	# vivo fica em 1..hmax (nunca sobe). ftab[et][h] = _floor_after(h) com cap, h = 0..hmax;
	# lthr[et] = menor h em 1..hmax com _floor_after(h) > 0 com lcap (hmax + 1 = nenhum). Como
	# _floor_after é crescente em h (prova lá), "> 0" vale exatamente para h >= lthr.
	var ftab := {}
	var lthr := {}
	for et in caps:
		var row := PackedInt32Array()
		for h in ctx.hmax + 1:
			row.append(_floor_after(ctx, gtype, et, h, false))
		ftab[et] = row
		var t := ctx.hmax + 1
		for h in range(ctx.hmax, 0, -1):
			if _floor_after(ctx, gtype, et, h, true) > 0:
				t = h
		lthr[et] = t
	ctx.ftab[gtype] = ftab
	ctx.lthr[gtype] = lthr


## Otimização 9, subconjunto inteiro (prova): nas condições de _inc_ok, toda folha é base0 seguida
## dos passos (_step) do subconjunto, um por guardião (prova (a) de _search_inc). Vida só cai em
## st.damage, nunca sobe, e o invasor só é derrotado quando ela chega a 0. Cada passo tira de um
## invasor no máximo o teto do guardião (max_dmg_<id>, com qualquer casa, ocupação e estado). Se
## um invasor vivo em base0 tem vida > soma dos tetos do subconjunto, ele termina vivo em toda
## folha: nenhuma vence, e pular a busca dá as mesmas 0 vitórias (sem exemplo e sem `limit` a
## alcançar). Sem teto (-1) em algum guardião, não há soma e não se poda.
## P15 (otimização 11): a soma vira a sequência de _floor_after (com max_target_hp_<id>, quem tem
## mais vida que o limite de um guardião não perde nada na ação dele); sem limite é a mesma soma.
static func _hopeless(ctx: SolveCtx, subset: Array) -> bool:
	return _survivor(ctx, subset, 0, ctx.base0, false)


## Otimizações 9 e 11: algum vivo em `st` termina com vida > 0 depois dos passos de subset[from..],
## contando para cada guardião o limite de baixo de _floor_after. `last` = o último usa lcap (0 com
## never_clears: se alguém chega vivo à ação dele a folha perde, ver (k)); false = cap, como antes.
static func _survivor(ctx: SolveCtx, subset: Array, from: int, st: ResolveState, last: bool) -> bool:
	var n := subset.size()
	for e in st.enemies:
		if not e["alive"]:
			continue
		var et: String = e["type"]
		var h: int = e["hp"]
		for k in range(from, n):
			h = _floor_after(ctx, subset[k], et, h, last and k == n - 1)
			if h <= 0:
				break
		if h > 0:
			return true
	return false


## Otimização 9 (l): algum vivo em `st` tem mais vida do que o último guardião `gtype` pode tirar
## (lcap; P15: ou mais que max_target_hp_<id>, e então ele não perde nada); então a ação dele,
## começando em `st`, não deixa todos derrotados.
static func _beyond_cap(ctx: SolveCtx, st: ResolveState, gtype: String) -> bool:
	var lthr: Dictionary = ctx.lthr[gtype]  # = _floor_after(..., true) > 0 (ver _fill_caps)
	for e in st.enemies:
		if e["alive"] and e["hp"] >= lthr[e["type"]]:
			return true
	return false


## Sem limite de baixo (algum guardião sem teto): bem negativo, nunca > 0 nem com somas.
const NO_FLOOR := -(1 << 30)


## Otimizações 9 e 11: limite de baixo da vida de um invasor do tipo `et` depois de uma ação de `g`,
## sabendo que ele começa a ação com vida >= `h` (NO_FLOOR se `g` não tem teto). `last` = usar lcap.
## Prova: seja a a vida real no começo (a >= h) e a' a do fim. Contratos (actions.gd, conferidos em
## tests/test_solver.gd): max_dmg_<id> = c (a' >= a - c) e max_target_hp_<id> = m (a > m => a' = a:
## a ação não altera quem começa com mais vida que m). Com f(x) = x se x > m, senão x - c, vale
## a' >= f(a), e f é crescente (x - c <= m - c < m + 1 = f(m + 1), c >= 0), então a' >= f(a) >= f(h).
## Sem max_target_hp (m = -1) f(x) = x - c, a soma da otimização 9. Por indução vale numa
## sequência de ações; vida só cai e o invasor só é derrotado com vida 0, então limite > 0 = vivo.
static func _floor_after(ctx: SolveCtx, g: String, et: String, h: int, last: bool) -> int:
	var mts: Dictionary = ctx.mt[g]
	var m: int = mts[et]
	if m >= 0 and h > m:
		return h
	var caps: Dictionary = ctx.lcap[g] if last else ctx.cap[g]
	var c: int = caps[et]
	if c < 0:
		return NO_FLOOR
	return h - c


## Otimização 7 (P10): a fase 0 dos invasores (_run_phase0_enemies, o mesmo código de _run)
## roda uma vez em base0, com uma ocupação OccView vazia. Contrato de phase0_enemy_<id>
## (actions.gd; conferido em tests/test_solver.gd): não lê `st.placements` e só vê os
## guardiões por `st.occ.has`. Então, se ela não perguntou nenhuma casa (`reads` vazio), com
## qualquer conjunto de guardiões ela faria exatamente as mesmas perguntas... nenhuma, e
## (determinismo) chegaria ao mesmo estado: o estado depois dela não depende dos
## posicionamentos. Em _run ela é a primeira coisa a rodar, sempre sobre new_enemies(level)
## e o estado zerado de reset; base0 parte do mesmo estado. Logo _run de qualquer folha =
## (base0 depois dela) + phase0 dos passivos + ações, que é o que a busca incremental faz a
## partir de base0 (prova (a) de _search_inc); phase0_leaf = false libera _inc_ok.
## Se ela perguntou alguma casa (nenhuma regra de hoje faz isso), base0 volta ao estado
## inicial e phase0_leaf continua true: busca direta, como antes do P10.
static func _phase0_in_base0(ctx: SolveCtx) -> void:
	var b := ctx.base0
	var view := ResolveState.OccView.new()
	b.enemies = ctx.enemies0.duplicate(true)  # enemies0 continua sendo o molde intocado
	b.occ = view
	_run_phase0_enemies(b)
	if view.reads.is_empty():
		b.occ = {}
		ctx.phase0_leaf = false
	else:
		b.reset(ctx.placed)
		b.enemies = ctx.enemies0


## Busca um subconjunto já na ordem de ação: incremental quando _inc_ok, senão direta.
static func _search_subset(ctx: SolveCtx, subset: Array) -> void:
	if ctx.incremental and _inc_ok(ctx, subset):
		if _hopeless(ctx, subset):  # otimização 9: nenhuma folha vence
			return
		# Otimização 4 no primeiro guardião que age, se ele tem idle_<id>; antes dele, por
		# _inc_ok, só passivos de fase 0 (prova (d) de _search_inc).
		var a := 0
		while a < subset.size() and not _acts.has(subset[a]):
			a += 1
		ctx.collapse_at = a if a < subset.size() and ctx.idle.has(subset[a]) else -1
		ctx.doom_thr = _suffix_thresholds(ctx, subset)
		_search_inc(ctx, subset, 0, ctx.base0, {})
	else:
		ctx.collapse_at = -1
		_search(ctx, subset, 0)


## Condição da busca incremental: a sequência de passos (_step) de cada posicionamento, na
## ordem do subconjunto, é exatamente a sequência de chamadas de _run. Vale quando:
## 1. a fase 0 dos invasores, se existe, já está em base0 (otimização 7, phase0_leaf = false;
##    ela rodaria antes de tudo e não é um posicionamento);
## 2. os guardiões com fase 0 (passivos: phase0_<id>) não agem na fase de ações (_acts) e
##    formam um PREFIXO do subconjunto (vêm antes de todo guardião que age; o Curupira tem
##    ordem 0, a menor);
## 3. os tipos deles aparecem no subconjunto na ordem de _phase0: _run_phase0 percorre os tipos
##    nessa ordem e, dentro do tipo, os posicionamentos na ordem. O subconjunto está ordenado por
##    `order`, e os passivos têm ordens na sequência das etapas (guardians.gd), então vale sempre.
## Com isso _run = phase0 de cada passivo (na ordem) e depois _act_one de cada um que age
## (na ordem), que é o que _search_inc faz um guardião por vez (prova (a) de _search_inc).
static func _inc_ok(ctx: SolveCtx, subset: Array) -> bool:
	if ctx.phase0_leaf:
		return false
	var stages: Array = _phase0.keys()
	var stage := -1
	var seen_actor := false
	for g in subset:
		var gid: String = g
		if _phase0.has(gid):
			if seen_actor or _acts.has(gid):
				return false
			var k := stages.find(gid)
			if k < stage:
				return false
			stage = k
		else:
			seen_actor = true
	return true


## Um passo da busca incremental: a fase 0 do passivo ou a ação de quem age (o mesmo
## código de _run_phase0 / _act_one; nenhum passo para quem não tem nenhum dos dois).
static func _step(st: State, p: Dictionary) -> void:
	var gid: String = p["type"]
	if _phase0.has(gid):
		var fp: Callable = _phase0[gid]
		fp.call(st, p)
	elif _acts.has(gid):
		_act_one(st, p)


## Folhas indexadas por (casa, direção ou alvo): ci * LEAF_W + di. LEAF_W precisa caber em qualquer
## lista de `dirs` (4 direções; até 24 alvos do ET, RULES 4.13.10).
const LEAF_BITS := 5
const LEAF_W := 1 << LEAF_BITS


## Direções (int) ou alvos (Vector2i, só o ET) testados para `gtype` na casa `cell`.
static func _dirs_at(ctx: SolveCtx, gtype: String, cell: Vector2i) -> Array:
	if ctx.tdirs.has(gtype):
		var td: Dictionary = ctx.tdirs[gtype]
		return td[cell]
	return ctx.dirs[gtype]


## Posicionamento de busca: `d` é a direção (int) ou, para o ET, o alvo (Vector2i).
static func _mk_p(gtype: String, cell: Vector2i, d) -> Dictionary:
	if d is Vector2i:
		return {"type": gtype, "cell": cell, "dir": 0, "target": d}
	return {"type": gtype, "cell": cell, "dir": d}


## Estado da busca: estados e Arrays reaproveitados entre ramos.
class SolveCtx:
	var limit: int
	var st: ResolveState  # folha da busca direta
	var base0: ResolveState  # estado inicial (só invasores, já com a fase 0 deles se phase0_leaf = false); nunca é alterado na busca
	var pool: Array = []  # [i] = estado depois da ação do guardião i (busca incremental)
	var replay: Array = []  # [i] = estado refeito das ações 0..i-1 (busca incremental)
	var views: Array = []  # [i] = OccView usado por pool[i]
	var enemies0: Array  # molde: new_enemies(level)
	var placed: Array = []
	var cells := {}  # tipo -> casas válidas (só terreno e invasores), em ordem de leitura
	var dirs := {}  # tipo -> direções testadas
	var tdirs := {}  # tipo com alvo (ET) -> {casa -> alvos (Vector2i) em ordem de leitura}; no lugar de `dirs` (RULES 4.13.10)
	var starts := {}  # casas dos invasores vivos em base0 (= início: a fase 0 deles não move ninguém hoje)
	var idle := {}  # tipo -> {casa -> [bool por direção]}: idle_<id> com os invasores de `starts`
	var reach0 := {}  # tipo -> {casa -> [Dictionary de casas por direção]}: reach com occ vazio
	var cover := {}  # tipo -> {casa -> PackedInt32Array de folhas ci*LEAF_W+di}: índice inverso de reach0
	var cell_index := {}  # tipo -> {casa -> posição em cells[tipo]}
	var cap := {}  # tipo de guardião -> {tipo de invasor -> max_dmg_<id> (-1 = sem teto)} (otimização 9)
	var klass := {}  # tipo -> {casa -> [act_class_<id> por direção]} (otimização 10)
	var lcap := {}  # o mesmo para o último guardião: 0 se never_clears_<id> (ver _fill_caps)
	var mt := {}  # tipo de guardião -> {tipo de invasor -> max_target_hp_<id> (-1 = sem limite)} (otimização 11)
	var cell_set := {}  # tipo -> {casa -> true}: as mesmas casas de `cells` (otimização 11 (n))
	var hmax := 0  # maior vida inicial dos invasores (otimização 11)
	var ftab := {}  # tipo -> {tipo de invasor -> PackedInt32Array}: _floor_after com cap, por vida (11)
	var lthr := {}  # tipo -> {tipo de invasor -> menor vida que sobrevive ao último} (11)
	var doom_thr: Array = []  # subconjunto atual: _suffix_thresholds (otimização 11 (n))
	var phase0_leaf := false  # a fase 0 dos invasores roda em cada folha (busca direta); false se não há ou se já está em base0 (otimização 7)
	var collapse_at := -1  # otimização 4: índice do guardião (o 1o que age) em que ela vale no subconjunto atual; -1 = em nenhum
	var incremental := true  # otimizações 3, 4 e 6 (false = SEARCH_DIRECT)
	var force_replay := false  # SEARCH_FORCE_REPLAY (testes)
	var collect := false  # guarda toda vitória em `collected` (Rules.solutions)
	var collected: Array = []
	var wins := 0
	var first: Array = []  # primeira vitória do tamanho atual
	var stopped := false
	var work := 0  # P26: contador de trabalho (_tick); não muda a busca
	var work_cap := 0  # P26: > 0 = parar ao passar deste trabalho (solve_work)
	var over_cap := false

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


## P26 (INFINITO §4.5): soma `w` ao contador de trabalho. Uma unidade = um passo de guardião
## executado pela busca (ação ou fase 0: cada nó resolvido de _search_inc/_search_leaf, cada passo
## refeito por _replay, cada passo de uma folha da busca direta). É o que domina o tempo do solve, e
## só depende da fase, do Poder e da ordem de busca (nada de relógio). Não muda a busca: só lê/soma
## ints; com work_cap > 0 liga ctx.stopped ao passar do teto (como o `limit` faz em _win).
static func _tick(ctx: SolveCtx, w: int) -> void:
	ctx.work += w
	if ctx.work_cap > 0 and ctx.work > ctx.work_cap and not ctx.over_cap:
		ctx.over_cap = true
		ctx.stopped = true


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
		_tick(ctx, subset.size())  # P26: a folha resolve todos os passos
		_run(st)
		if _all_down(st):
			_win(ctx)
		return
	var gtype: String = subset[idx]
	var cells: Array = ctx.cells[gtype]
	for cell in cells:
		if _conflict_error(placed, cell) != "":
			continue
		for d in _dirs_at(ctx, gtype, cell):
			placed.append(_mk_p(gtype, cell, d))
			_search(ctx, subset, idx + 1)
			placed.pop_back()
			if ctx.stopped:
				return


## Busca incremental. `base` = estado depois das ações dos guardiões 0..idx-1 (já em
## ctx.placed), calculado com a ocupação só deles; `reads` = casas cuja ocupação essas
## ações perguntaram (OccView). Por que dá o mesmo resultado que a busca direta:
## (a) Ordem: o subconjunto está na ordem de ação (sort por order; ordens únicas, ver
##     test_dados) e _run age na ordem de _order e, no mesmo tipo, na ordem de placements.
##     Logo, sem fase 0, _run = _act_one de cada placement que age (_acts), na ordem de
##     placements. Com passivo de fase 0 de guardião, nas condições de _inc_ok, _run =
##     phase0 de cada passivo (o prefixo) e depois _act_one de cada um que age, ambos na
##     ordem de placements: é a sequência de _step na ordem do subconjunto. Fase 0 de
##     invasor: ou já está em base0 (otimização 7, prova em _phase0_in_base0) ou a busca é
##     a direta (_inc_ok); nada além dela roda antes do passo do guardião 0.
## (b) Um passo (ação ou fase 0) só enxerga os outros guardiões pela ocupação (occ.has: o
##     próprio p, nunca o `dir` de outro nem st.placements; contrato em actions.gd, que vale
##     para act_/reach_/phase0_; phase0_curupira só lê occ dentro de reach_curupira, e as
##     pegadas que ela escreve são copiadas por copy_from). Se um guardião
##     posicionado depois cai numa casa que ninguém perguntou, cada pergunta feita teria a
##     mesma resposta, e (determinismo) as ações já feitas dão exatamente o mesmo estado.
##     Se cai numa casa perguntada, as ações 0..idx-1 são refeitas do zero com ele no mapa
##     (_replay), e vale de novo a mesma garantia para os próximos. Isso acontece com o
##     Batatão (RULES 4.4): depois do giro a bola lê casas fora da linha/coluna dele, onde
##     pode cair um guardião posterior. SEARCH_FORCE_REPLAY refaz em toda casa (testes).
## (c) Na folha, o estado é o de _run com todos posicionados: mesma vitória.
## Otimização 4 (direções paradas; só no primeiro guardião que age, idx = ctx.collapse_at):
## (d) Por (a), quando o primeiro guardião que age (A) age, já rodaram sobre base0 (com a fase 0
##     dos invasores, se houver) só as fases 0 dos passivos antes dele (o prefixo de _inc_ok;
##     P11: antes só valia com A = guardião 0). Contrato de phase0_<id> de passivo (actions.gd,
##     conferido em tests/test_solver.gd): não altera invasores (casa, vida, vivo), com qualquer
##     ocupação. Então, com qualquer ocupação (refeito ou não por (b)), os invasores vivos estão
##     nas casas de ctx.starts quando A age, e
##     idle[cell][d] = idle_<id>(level, ctx.starts, p) garante que a ação dele não faz
##     nada, haja os guardiões que houver (prova de cada idle_<id> ao lado da ação, em
##     actions.gd; ela só olha as casas dos invasores, não pegadas). Para a mesma casa e os
##     mesmos demais guardiões, duas direções paradas dão a mesma resolução (_run): mesma
##     ocupação, mesmos passos antes de A, mesma ação nula, e por (b) ninguém lê o `dir`
##     dele (só o evento "act" mudaria, e ele não é gravado). A busca incremental dá o
##     resultado de _run em cada folha ((a)-(c)), então as vitórias da primeira direção
##     parada valem para cada uma das seguintes.
## (e) Ordem e exemplo: a busca percorre casas e direções na mesma ordem da busca direta;
##     a primeira direção parada é resolvida no lugar dela, e as seguintes só repetem
##     resultados já vistos, então a primeira vitória na ordem não muda.
## Otimização 6 (folha sem alcance; só no último guardião, se ele age):
## (f) Contrato de act_<id> (actions.gd, conferido em tests/test_solver.gd): a ação só
##     altera (dano, movimento, derrota) invasores vivos que, quando ela começa, estão numa
##     casa de `cells` = reach_<id>(level, occ, p). Na folha ninguém age depois do último
##     guardião, então um invasor vivo em `b` fora de `cells` continua vivo no fim: a folha
##     não vence, e pular copy_from + ação não muda vitória nenhuma (nem a ordem: folhas que
##     venceriam são resolvidas igual, no mesmo lugar). `reach` é calculado com a mesma
##     ocupação (todos os posicionados) que _act_one usaria, e é o mesmo Array passado à ação.
## (g) Contrato de reach_<id> (actions.gd, conferido em tests/test_solver.gd): mais guardiões
##     só encurtam o alcance, reach(level, occ, p) ⊆ reach(level, {}, p). Então, se um invasor
##     vivo em `b` está fora do alcance sem ocupação (ctx.reach0), está fora de `reach` e,
##     por (f), a folha não vence: ela é pulada sem montar ocupação nem calcular reach. Como
##     a folha não venceria, com direção parada (d) as vitórias dela são 0 (idle_wins = 0).
##     `alive` vem de `b` já refeito pelo _replay quando a casa foi perguntada.
## (h) Folha indexada (_search_leaf; último guardião que age, idx > 0, fora do
##     FORCE_REPLAY): em vez de percorrer todas as casas e direções, percorre só as
##     folhas candidatas, em ordem crescente de (casa, direção) = a ordem do laço acima:
##     (1) as de casa NÃO perguntada cujo alcance sem ocupação cobre todo invasor vivo em
##     `base` (interseção de ctx.cover); as outras de casa não perguntada usam b = base e
##     perdem por (g); (2) todas as de casa perguntada (reads), que fazem _replay e passam
##     pelo mesmo teste (g) com o estado refeito. Cada folha visitada é tratada como no
##     laço acima (_conflict_error, replay, (f), ação, vitória); as puladas não venceriam.
##     Mesma ordem, mesmas vitórias, mesmo exemplo e o mesmo ponto de parada do `limit`.
## (i) Penúltimo guardião G (idx = n-2; G e o último, L, agem; fora do FORCE_REPLAY), antes
##     de copiar o estado e agir: S = invasores vivos em `b` fora do alcance sem ocupação de G.
##     Por (f) e (g), G não altera ninguém de S (com qualquer ocupação). Folhas de L numa casa
##     c' (válida: sem conflito com os anteriores nem com G):
##     - c' fora de `r` (as casas perguntadas por 0..n-3, já com G no lugar): se c' também não
##       foi perguntada por G, a folha usa o estado depois de G; se foi, o _replay refaz 0..n-3
##       igual (c' não está em `r`, (b)) e G com c' ocupada; nos dois casos S chega vivo e no
##       lugar à ação de L, e por (g) a folha só vence se o alcance sem ocupação de L em c'
##       cobre S, ou seja, se a folha está na interseção de ctx.cover[L] sobre S;
##     - c' em `r`: o replay pode mudar tudo; a folha precisa ser vista.
##     _dead_end = interseção vazia E nenhuma casa válida de L em `r`: nenhuma folha vence e G
##     é pulado nessa casa/direção (0 vitórias; com direção parada (d), idle_wins = 0).
## Otimização 8 (touch; P10, para alcance largo como o do Boto):
## (j) Contrato de touch_<id> (actions.gd, conferido em tests/test_solver.gd): com o estado `st`
##     do começo da ação, act_<id> só altera invasores vivos numa casa de touch_<id>(st, p),
##     com qualquer ocupação; touch não lê occ nem escreve em `st`. Em (i), G age sobre `b` nas
##     duas situações de c' fora de `r` (mesmo estado antes dele; só a ocupação muda, e touch
##     vale para qualquer uma), então quem está fora de touch_G(b, p) também não é alterado
##     por G: S = vivos fora de (alcance sem ocupação de G) OU fora de touch_G(b, p), um S
##     maior e a mesma conclusão. Na folha (f), o último age sobre `b`: um vivo fora de
##     touch_L(b, p) continua vivo e a folha não vence; esse teste vem antes do reach (mais
##     barato) e a folha é pulada como em (f). Folhas que venceriam passam pelos dois testes
##     e são resolvidas igual, no mesmo lugar: mesma ordem, exemplo e parada do `limit`.
## (k) Contrato de never_clears_<id> (actions.gd, conferido em tests/test_solver.gd): a ação
##     nunca termina com todos derrotados se começou com alguém vivo. Na folha o último guardião
##     L é o último a agir: se há vivo no estado `b` em que ele age, a folha não vence. Em
##     _search_leaf, com vivo em `base` só as folhas de casa perguntada (que refazem e mudam `b`)
##     podem vencer, e cada uma é pulada se o `b` refeito tem vivo; no laço de _search_inc
##     (último, FORCE_REPLAY ou idx 0) a folha é pulada se `b` tem vivo. Em (i) com L
##     never_clears: as folhas de c' fora de `r` chegam à ação de L com S vivo (prova de (i)),
##     então, com S não vazio, nenhuma delas vence, qualquer que seja a cobertura de L: basta a
##     condição sobre as casas de L em `r`. Folhas puladas não venceriam; as outras são
##     resolvidas igual: mesma ordem, exemplo e parada do `limit`.
## Otimização 9 (teto de dano; P11):
## (l) Contrato de max_dmg_<id> (actions.gd, conferido em tests/test_solver.gd): numa ação do
##     guardião, com qualquer casa, ocupação e estado, um invasor do tipo T perde no máximo
##     cap[id][T] de vida (-1 = sem teto). Vida só cai (st.damage), e só quem chega a 0 é derrotado.
##     Folha: o último guardião L age sobre `b`; se um vivo em `b` tem vida > lcap[L][T] (= cap; 0 com
##     never_clears, que já exigia ninguém vivo (k)), ele termina vivo e a folha não vence. No laço
##     de _search_inc a casa inteira é pulada (o teste só depende de `b`, já refeito se a casa foi
##     perguntada); em _search_leaf, com `base` assim só as folhas de casa perguntada podem vencer
##     (como em (k)), e cada uma é testada com o `b` refeito. Em (i): nas folhas de c' fora de `r`, G
##     começa em `b` (prova de (i)); quem G talvez altere (no alcance sem ocupação e no touch) chega a
##     L com vida >= vida em `b` - cap[G][T], e quem G não altera chega com a vida de `b`. Se para um
##     vivo isso passa de lcap[L][T], nenhuma dessas folhas vence, como um S sem cobertura: sobra a
##     condição sobre as casas de L em `r`. Folhas puladas não venceriam; as outras são resolvidas
##     igual: mesma ordem, exemplo e parada do `limit`. O subconjunto inteiro: ver _hopeless.
## Otimização 10 (ação por classe; P11, em _search_leaf):
## (m) Contrato de act_class_<id> (actions.gd, conferido em tests/test_solver.gd): act_<id> só
##     depende de `p` pela classe. Nas folhas de casa não perguntada o último L age sobre o mesmo
##     estado `base` (não alterado no laço: as ações rodam na cópia `child`), com a ocupação
##     placed + a casa de L. A primeira folha de cada classe que chega à ação roda com um OccView e
##     guarda (casa c1, perguntas Q, venceu). Outra folha da mesma classe, em c2, tem ocupação que
##     só difere da de c1 em c1 e c2; se nem c1 nem c2 está em Q, cada pergunta de Q tem a mesma
##     resposta e (determinismo, e mesma ação pela classe) a ação faz as mesmas perguntas e chega ao
##     mesmo estado: mesma vitória, sem rodar (e sem (j) nem (f), que só descartam folhas que
##     perdem: o resultado exato já é conhecido). Senão roda normalmente. Ninguém lê st.placements nem o
##     `cells` além do alcance já testado em (f) (que é calculado para cada folha). A vitória é
##     contada no mesmo lugar (_win): mesma ordem, exemplo e parada do `limit`.
##     No meio (guardião que não é o último, casa não perguntada, b = base), o mesmo argumento vale
##     para o passo inteiro: reach_<id> não pergunta nada (contrato), então as perguntas do passo
##     são as da ação. O primeiro de cada classe guarda (c1, r + Q, estado depois do passo); outro
##     da mesma classe em c2, com c1 e c2 fora de r + Q (fora de r já estão: casas não perguntadas),
##     chega ao mesmo estado e às mesmas perguntas r + Q; só a ocupação passada adiante muda (c2 no
##     lugar de c1), e ela é montada de `placed` como sempre. O resto da busca segue igual.
## Otimização 11 (nó sem saída; P15, em _doomed, no meio da busca):
## (n) Nó de um guardião que não é o último, depois do passo dele: `child` = estado depois dos passos
##     0..idx (com a ocupação de `placed`), Q = view.reads = TODAS as casas que esses passos
##     perguntaram (no _replay, em (m) e no caminho normal; prova de (b) e (m)). Toda folha abaixo
##     põe os guardiões idx+1..n-1 em casas válidas do tipo (ctx.cells) sem conflito com `placed`.
##     Se nenhuma dessas casas está em Q, então na resolução da folha (_run, com todos no mapa) os
##     passos 0..idx recebem as mesmas respostas para as mesmas perguntas e (determinismo) chegam a
##     `child`; depois agem só idx+1..n-1, e por _floor_after (tetos max_dmg_<id> em sequência, com
##     max_target_hp_<id>) um invasor vivo em `child` cujo limite de baixo continua > 0 termina vivo
##     (com o último, lcap: com never_clears, chegar vivo à ação dele já perde (k)). Então, se
##     _survivor acha um vivo assim e nenhum dos que faltam tem casa válida e sem conflito em Q,
##     nenhuma folha abaixo vence: o nó é pulado (0 vitórias; com direção parada (d), idle_wins = 0,
##     que é o que as outras direções paradas dariam). As outras folhas são resolvidas igual: mesma
##     ordem, exemplo e parada do `limit`. Vale também no FORCE_REPLAY (Q vem do replay).
##     _hopeless (o subconjunto inteiro) é o mesmo teste na raiz (base0, Q vazio), com cap no último.
## Otimização 12 (ação só pelos alvos; P15, em _search_leaf):
## (o) Contrato de targets_only_<id> (actions.gd, conferido em tests/test_solver.gd): reach_<id> e
##     act_<id> não perguntam a ocupação, e act_<id>(st, p, reach) só depende de `p` (e do `cells`
##     que recebe, o reach) pelo conjunto A = casas do alcance com invasor vivo em `st` no começo da
##     ação. Em _search_leaf, toda folha de casa não perguntada (b = base) vem da parte (1) da lista:
##     o alcance sem ocupação dela cobre a casa de todo vivo de `base` (ou não há vivo). Sem pergunta
##     de ocupação, o alcance da folha é esse mesmo (reach0), então A = casas de todos os vivos de
##     `base`, igual em todas essas folhas: mesmo estado inicial, mesma ação, mesma vitória (a
##     ocupação diferente não é perguntada; ninguém lê placements nem o evento "act", que não é
##     gravado). A primeira dessas folhas sem conflito é resolvida inteira (copy_from + ação, sem os
##     testes (j)/(f), que só descartam folhas que perdem) e as seguintes só contam a mesma vitória
##     (ou derrota), no mesmo lugar (_win): mesma ordem, exemplo e parada do `limit`. Folhas de casa
##     perguntada refazem as anteriores (b ≠ base) e seguem o caminho normal.
static func _search_inc(ctx: SolveCtx, subset: Array, idx: int, base: ResolveState, reads: Dictionary) -> void:
	if idx > 0 and idx + 1 == subset.size() and _acts.has(subset[idx]) and not ctx.force_replay:
		_search_leaf(ctx, subset, idx, base, reads)  # (h)
		return
	var placed := ctx.placed
	var gtype: String = subset[idx]
	var cells: Array = ctx.cells[gtype]
	var dirs: Array = ctx.dirs[gtype]
	var targeted: bool = ctx.tdirs.has(gtype)  # ET: alvos no lugar das direções
	# Poda dos alvos do ET (RULES 4.13.10, prova em _t_stable): fora de Rules.solutions (que lista
	# cada alvo) e só enquanto nenhum guardião que falta pode cair numa casa perguntada.
	var t_base: bool = targeted and not ctx.collect
	var acts: bool = _acts.has(gtype) or _phase0.has(gtype)  # tem passo (_step)
	var last: bool = idx + 1 == subset.size()
	var child: ResolveState = ctx.pool[idx]
	var view: ResolveState.OccView = ctx.views[idx]
	var idle: Dictionary = ctx.idle[gtype] if idx == ctx.collapse_at else {}
	var r0: Dictionary = ctx.reach0.get(gtype, {}) if last else {}  # (g)
	# (i): penúltimo guardião, os dois agem
	var pre: bool = idx + 2 == subset.size() and _acts.has(gtype) and _acts.has(subset[idx + 1]) 		and not ctx.force_replay and ctx.reach0.has(gtype) and ctx.reach0.has(subset[idx + 1])
	var g0: Dictionary = ctx.reach0[gtype] if pre else {}
	var next_type: String = subset[idx + 1] if pre else ""
	var g_touch: Callable = _touch[gtype] if pre and _touch.has(gtype) else Callable()  # (j)
	var l_touch: Callable = _touch[gtype] if last and _touch.has(gtype) and _acts.has(gtype) else Callable()  # (j)
	var l_cap: bool = last and _acts.has(gtype)  # (k), (l)
	var l_in_reads: Array = _l_cells_in(ctx, next_type, reads) if pre else []  # (i): só depende de reads e placed
	var g_class: Dictionary = ctx.klass.get(gtype, {}) if not last else {}  # (m): casa -> [classe por direção]
	var step_memo := {}  # (m): classe -> [casa, perguntas depois do passo (r + Q), estado depois do passo]
	for cell in cells:
		if _conflict_error(placed, cell) != "":
			continue
		var b := base
		var r := reads
		var l_in_r := l_in_reads
		if reads.has(cell) or (ctx.force_replay and idx > 0):  # (b): refaz as anteriores
			b = ctx.replay[idx]
			r = _replay(ctx, b, idx, cell)
			if pre:
				l_in_r = _l_cells_in(ctx, next_type, r)
		if l_cap and _beyond_cap(ctx, b, gtype):  # (k), (l): nenhuma folha desta casa vence
			continue
		var cdirs: Array = _dirs_at(ctx, gtype, cell) if targeted else dirs
		var flags: Array = idle[cell] if not idle.is_empty() else []
		var sets: Array = r0[cell] if not r0.is_empty() else []
		var t_prune: bool = t_base and not cdirs.is_empty() and _t_stable(ctx, subset, idx + 1, r)
		var gcells := {}  # t_prune: casas dos guardiões já posicionados
		var abductee := {}
		var touched_cell = null  # targeted: touch_<id> não depende do alvo; uma vez por casa
		if targeted and not cdirs.is_empty():
			var p0 := _mk_p(gtype, cell, cdirs[0])
			if t_prune:
				for q in placed:
					gcells[q["cell"]] = true
				abductee = Actions.et_pick(b, p0)
			if pre and g_touch.is_valid():
				touched_cell = _cell_set(g_touch.call(b, p0))
		var alive: Array = []  # casas dos invasores vivos em b (depois do replay, se houve)
		if not sets.is_empty():
			for e in b.enemies:
				if e["alive"]:
					alive.append(e["pos"])
		var memo := {}  # classe -> vitórias da 1a folha da classe: "i" = direção parada (d), "P"/"H" = alvos do ET
		for di in cdirs.size():
			var mkey := ""
			if not flags.is_empty() and flags[di]:
				mkey = "i"
			elif t_prune:
				mkey = Actions.et_target_class(b, abductee, cdirs[di], gcells)
			if mkey != "" and memo.has(mkey):  # (d) e a poda dos alvos do ET
				_add_wins(ctx, memo[mkey])
				if ctx.stopped:
					return
				continue
			var wins_before := ctx.wins
			if not sets.is_empty() and _outside(alive, sets[di]):  # (g): a folha não vence
				if mkey != "":
					memo[mkey] = 0
				continue
			if pre:
				var touched = touched_cell  # (j): casas que G pode alterar com o estado b; null = sem touch_<id>
				if not targeted and g_touch.is_valid():
					touched = _cell_set(g_touch.call(b, _mk_p(gtype, cell, cdirs[di])))
				if _dead_end(ctx, gtype, next_type, b, g0[cell][di], touched, l_in_r, cell):  # (i), (l)
					if mkey != "":
						memo[mkey] = 0
					continue
			var p := _mk_p(gtype, cell, cdirs[di])
			placed.append(p)
			_tick(ctx, 1)  # P26: um nó (o passo deste guardião)
			if last:
				# Último guardião: ninguém depois dele, então não é preciso anotar perguntas.
				var occ := {}
				for q in placed:
					occ[q["cell"]] = true
				if _acts.has(gtype):
					var skip: bool = l_touch.is_valid() and _misses_alive(b, l_touch.call(b, p))  # (j): antes do reach ((k) e (l) já pularam a casa)
					var reach: Array = [] if skip else _reach_of(b.level, occ, p)
					if not skip and not _misses_alive(b, reach):  # (f)
						child.copy_from(b)
						child.placements = placed
						child.occ = occ
						_act_with(child, p, reach)
						if _all_down(child):
							_win(ctx)
				else:
					child.copy_from(b)
					child.placements = placed
					child.occ = occ
					if acts:
						_step(child, p)
					if _all_down(child):
						_win(ctx)
			else:
				var key = g_class[cell][di] if not g_class.is_empty() and b == base else null  # (m)
				var seen: Array = step_memo.get(key, []) if key != null else []
				view.cells = {}
				for q in placed:
					view.cells[q["cell"]] = true
				if not seen.is_empty() and not seen[1].has(cell) and not seen[1].has(seen[0]):
					child.copy_from(seen[2])  # (m): o mesmo passo, as mesmas perguntas e respostas
					view.reads = seen[1].duplicate()
				else:
					child.copy_from(b)
					view.reads = r.duplicate()
					child.occ = view
					if acts:
						_step(child, p)
					if key != null and seen.is_empty():
						var snap := ResolveState.new(b.level, placed, b.power)
						snap.record_events = false
						snap.copy_from(child)
						step_memo[key] = [cell, view.reads.duplicate(), snap]
				child.placements = placed
				child.occ = view
				if not _doomed(ctx, subset, idx + 1, child, view.reads, ctx.doom_thr):  # (n)
					_search_inc(ctx, subset, idx + 1, child, view.reads)
			placed.pop_back()
			if ctx.stopped:
				return
			if mkey != "":
				memo[mkey] = ctx.wins - wins_before


## Otimização 6 (h): folhas do último guardião (idx > 0, ele age) por índice de alcance; com a
## otimização 10 (m) para quem tem act_class_<id>.
static func _search_leaf(ctx: SolveCtx, subset: Array, idx: int, base: ResolveState, reads: Dictionary) -> void:
	var placed := ctx.placed
	var gtype: String = subset[idx]
	var cells: Array = ctx.cells[gtype]
	var dirs: Array = ctx.dirs[gtype]
	var tdirs: Dictionary = ctx.tdirs.get(gtype, {})  # ET: alvos de cada casa
	var r0: Dictionary = ctx.reach0[gtype]
	var index: Dictionary = ctx.cell_index[gtype]
	var child: ResolveState = ctx.pool[idx]
	var l_touch: Callable = _touch[gtype] if _touch.has(gtype) else Callable()  # (j)
	var klass: Dictionary = ctx.klass.get(gtype, {})  # (m): casa -> [classe por direção]
	var memo := {}  # (m): classe -> [casa, casas perguntadas pela ação, venceu], de folhas com b = base
	# (o); com o Boi na mão o golpe depende também da casa (RULES 4.16.4)
	var t_only: bool = _targets_only.has(gtype) and not ctx.cells.has("boi_bumba")
	var base_won := -1  # (o): -1 = ainda não resolvida; 0/1 = vitória das folhas com b = base
	# (1) folhas cujo alcance sem ocupação cobre os vivos de `base` (com never_clears e alguém
	# vivo em `base` (k), ou alguém vivo com mais vida que o teto do último (l), nenhuma de casa
	# não perguntada vence)
	var cand := PackedInt32Array()
	var alive0 := _alive_cells(base)
	if alive0.is_empty():
		for ci in cells.size():
			for di in _dirs_at(ctx, gtype, cells[ci]).size():
				cand.append(ci * LEAF_W + di)
	elif not _beyond_cap(ctx, base, gtype):
		var cover: Dictionary = ctx.cover[gtype]
		for k in alive0.size():
			var c: Vector2i = alive0[k]
			if not cover.has(c):
				cand = PackedInt32Array()
				break
			cand = cover[c] if k == 0 else _intersect(cand, cover[c])
			if cand.is_empty():
				break
	# (2) mais todas as folhas de casa perguntada (refazem as anteriores). As que conflitam com
	# os já posicionados ficam de fora: o laço abaixo as pularia no _conflict_error (mesmo `placed`).
	var extra := PackedInt32Array()
	for c in reads:
		if index.has(c) and _conflict_error(placed, c) == "":
			var ci: int = index[c]
			for di in _dirs_at(ctx, gtype, c).size():
				extra.append(ci * LEAF_W + di)
	if not extra.is_empty():
		extra.sort()
		cand = _union(cand, extra)
	var replayed_ci := -1
	var touch_ci := -1  # ET: casa cujo touch já foi testado
	var touch_skip := false
	var b := base
	var alive := alive0
	var beyond := false
	for k in cand:
		var ci: int = k >> LEAF_BITS
		var di: int = k & (LEAF_W - 1)
		var cell: Vector2i = cells[ci]
		if _conflict_error(placed, cell) != "":
			continue
		if reads.has(cell):  # (b): refaz as anteriores com o guardião em `cell`
			if replayed_ci != ci:
				b = ctx.replay[idx]
				_replay(ctx, b, idx, cell)
				alive = _alive_cells(b)
				beyond = _beyond_cap(ctx, b, gtype)
				replayed_ci = ci
			if beyond or _outside(alive, r0[cell][di]):  # (k), (l), (g)
				continue
		else:
			b = base
		var p := _mk_p(gtype, cell, tdirs[cell][di] if not tdirs.is_empty() else dirs[di])
		if t_only and b == base:  # (o): o mesmo resultado em todas as folhas com b = base
			placed.append(p)
			if base_won < 0:
				_tick(ctx, 1)  # P26
				var occ0 := {}
				for q in placed:
					occ0[q["cell"]] = true
				child.copy_from(b)
				child.placements = placed
				child.occ = occ0
				_act_with(child, p, _reach_of(b.level, occ0, p))
				base_won = 1 if _all_down(child) else 0
			if base_won == 1:
				_win(ctx)
			placed.pop_back()
			if ctx.stopped:
				return
			continue
		var key = klass[cell][di] if not klass.is_empty() and b == base else null  # (m)
		var seen: Array = memo.get(key, []) if key != null else []
		if not seen.is_empty() and not seen[1].has(cell) and not seen[1].has(seen[0]):
			# (m): o resultado exato da ação nesta folha; (j) e (f) só descartam folhas que perdem.
			if seen[2]:
				placed.append(p)
				_win(ctx)
				placed.pop_back()
				if ctx.stopped:
					return
			continue
		if l_touch.is_valid():  # (j): antes do reach, que custa mais
			if tdirs.is_empty():
				if _misses_alive(b, l_touch.call(b, p)):
					continue
			else:  # touch do ET não depende do alvo: uma vez por casa (b só muda com a casa)
				if touch_ci != ci:
					touch_ci = ci
					touch_skip = _misses_alive(b, l_touch.call(b, p))
				if touch_skip:
					continue
		placed.append(p)
		_tick(ctx, 1)  # P26: uma folha (alcance e talvez a ação)
		var occ := {}
		for q in placed:
			occ[q["cell"]] = true
		var reach := _reach_of(b.level, occ, p)
		if not _misses_alive(b, reach):  # (f)
			child.copy_from(b)
			child.placements = placed
			var view: ResolveState.OccView = null
			if key != null and seen.is_empty():
				view = ResolveState.OccView.new()
				view.cells = occ
				child.occ = view
			else:
				child.occ = occ
			_act_with(child, p, reach)
			var won := _all_down(child)
			if view != null:
				memo[key] = [cell, view.reads, won]
			if won:
				_win(ctx)
		placed.pop_back()
		if ctx.stopped:
			return


## Otimização 11 (n): nenhuma folha abaixo deste nó vence. `st` = estado depois dos passos 0..from-1
## (os de ctx.placed), `reads` = as casas que eles perguntaram (o mesmo `view.reads` passado adiante),
## `thr` = _suffix_thresholds(ctx, subset). O teste de vida é o de _survivor(ctx, subset, from, st, true).
static func _doomed(ctx: SolveCtx, subset: Array, from: int, st: ResolveState, reads: Dictionary, thr: Array) -> bool:
	var t: Dictionary = thr[from]
	if t.is_empty():
		return false  # nenhuma vida em 1..hmax sobrevive aos que faltam
	var found := false
	for e in st.enemies:
		if e["alive"] and e["hp"] >= t[e["type"]]:
			found = true
			break
	if not found:
		return false
	for k in range(from, subset.size()):
		var cs: Dictionary = ctx.cell_set[subset[k]]
		for c in reads:
			if cs.has(c) and _conflict_error(ctx.placed, c) == "":
				return false  # um dos que faltam pode cair numa casa perguntada: o replay muda tudo
	return true


## Poda dos alvos do ET (RULES 4.13.10): true se nenhum dos guardiões subset[from..] pode ser posicionado
## (casa válida do tipo, sem conflito com ctx.placed) numa casa de `reads` = as casas perguntadas pelos
## passos 0..from-2 (antes do ET). Prova: em toda folha abaixo, esses passos recebem as mesmas
## respostas (nenhum guardião novo cai numa casa perguntada por eles: sem _replay, ver (b)), então o
## estado `b` antes do ET e as classes de alvo (Actions.et_target_class: parado "P", fica e leva 1 "H")
## não dependem de quem vem depois. Classe "P"/"H" = o ET deixa o mesmo estado, qualquer que seja o
## alvo da classe e qualquer guardião no alvo (alvo ocupado continua ocupado, e um alvo de classe "P"/"H"
## não depende da pegada nem de ninguém além de `b` e dos guardiões já posicionados). Logo todo alvo da
## classe tem a mesma vitória em cada folha (o alvo do ET não restringe os outros guardiões), e basta
## resolver o primeiro da classe e somar as vitórias nos demais (exemplo e `limit`: como em (d)).
static func _t_stable(ctx: SolveCtx, subset: Array, from: int, reads: Dictionary) -> bool:
	for k in range(from, subset.size()):
		var cs: Dictionary = ctx.cell_set[subset[k]]
		for c in reads:
			if cs.has(c) and _conflict_error(ctx.placed, c) == "":
				return false
	return true


## Otimização 11 (n), em tabela (só desempenho): [from] = {tipo de invasor -> menor vida em 1..hmax
## que termina > 0 pela sequência de _floor_after de subset[from..] (lcap no último)}, ou {} se nenhuma
## vida termina > 0. Cada passo é crescente em h (prova em _floor_after), a composição também; então
## "termina > 0" vale exatamente de um limiar para cima, e um vivo (vida em 1..hmax, que nunca sobe)
## sobrevive em _survivor(ctx, subset, from, st, true) se e só se vida >= limiar.
static func _suffix_thresholds(ctx: SolveCtx, subset: Array) -> Array:
	var n := subset.size()
	var out: Array = []
	for from in n:
		var t := {}
		var any := false
		for et in ctx.cap[subset[0]]:
			var thr := ctx.hmax + 1
			for h0 in range(ctx.hmax, 0, -1):
				var h := h0
				for k in range(from, n):
					h = _floor_after(ctx, subset[k], et, h, k == n - 1)
					if h <= 0:
						break
				if h > 0:
					thr = h0
			t[et] = thr
			if thr <= ctx.hmax:
				any = true
		out.append(t if any else {})
	return out


static func _any_alive(st: ResolveState) -> bool:
	for e in st.enemies:
		if e["alive"]:
			return true
	return false


## Array de casas -> Dictionary (casa -> true).
static func _cell_set(cells: Array) -> Dictionary:
	var out := {}
	for c in cells:
		out[c] = true
	return out


static func _alive_cells(st: ResolveState) -> Array:
	var out: Array = []
	for e in st.enemies:
		if e["alive"]:
			out.append(e["pos"])
	return out


## Interseção de dois PackedInt32Array crescentes (sem repetição).
static func _intersect(a: PackedInt32Array, b: PackedInt32Array) -> PackedInt32Array:
	var out := PackedInt32Array()
	var i := 0
	var j := 0
	while i < a.size() and j < b.size():
		if a[i] == b[j]:
			out.append(a[i])
			i += 1
			j += 1
		elif a[i] < b[j]:
			i += 1
		else:
			j += 1
	return out


## União de dois PackedInt32Array crescentes, crescente e sem repetição.
static func _union(a: PackedInt32Array, b: PackedInt32Array) -> PackedInt32Array:
	var out := PackedInt32Array()
	var i := 0
	var j := 0
	while i < a.size() or j < b.size():
		var v: int
		if j >= b.size() or (i < a.size() and a[i] <= b[j]):
			v = a[i]
			i += 1
		else:
			v = b[j]
			j += 1
		if out.is_empty() or out[out.size() - 1] != v:
			out.append(v)
	return out


## Alguma casa de `alive` fora do conjunto `rs` (otimização 6, _search_inc (g)).
static func _outside(alive: Array, rs: Dictionary) -> bool:
	for c in alive:
		if not rs.has(c):
			return true
	return false


## Otimização 6 (i): true se nenhuma folha abaixo do penúltimo guardião G (`g_type`, em `cell`,
## com alcance sem ocupação `g_reach`) pode vencer. `b` = estado antes dele, `next_type` = último
## guardião, `l_in_r` = casas perguntadas pelos anteriores (`r`) onde ele pode ficar sem conflito
## com os anteriores (_l_cells_in). `touched` (j) = casas que G pode alterar com esse estado
## (touch_<id>), ou null se ele não tem.
static func _dead_end(ctx: SolveCtx, g_type: String, next_type: String, b: ResolveState, g_reach: Dictionary, touched, l_in_r: Array, cell: Vector2i) -> bool:
	var cover: Dictionary = ctx.cover[next_type]
	var g_tab: Dictionary = ctx.ftab[g_type]
	var l_thr: Dictionary = ctx.lthr[next_type]
	var cand := PackedInt32Array()
	var empty_s := true
	var blocked := false  # nenhuma folha de casa fora de `r` vence
	for e in b.enemies:
		if not e["alive"]:
			continue
		var c: Vector2i = e["pos"]
		var et: String = e["type"]
		var g_may: bool = g_reach.has(c) and (touched == null or touched.has(c))  # fora de S
		# (l), e (k) com lcap 0: chega vivo a L e L não o derruba. P15: em sequência (_floor_after);
		# quem G não altera (fora de S) chega a L com a vida de `b`.
		var h: int = e["hp"]
		if g_may:
			var row: PackedInt32Array = g_tab[et]  # = _floor_after(G, h) (ver _fill_caps)
			h = row[h]
		if h >= l_thr[et]:  # = _floor_after(L, h, last) > 0
			blocked = true
			break
		if g_may:
			continue  # G talvez o altere: fora de S
		if not cover.has(c):
			blocked = true
			break
		cand = cover[c] if empty_s else _intersect(cand, cover[c])
		empty_s = false
		if cand.is_empty():
			blocked = true
			break
	if not blocked:
		return false  # S vazio, ou algum posicionamento do último cobre S
	for c in l_in_r:
		var rc: Vector2i = c
		if rc.x != cell.x and rc.y != cell.y:  # nem na linha nem na coluna de G
			return false  # folha de casa perguntada pelos anteriores: o replay muda tudo
	return true


## Para _dead_end: casas de `reads` válidas para o último guardião `next_type` (ctx.cell_index) e
## sem conflito com os já posicionados (ctx.placed = os anteriores ao penúltimo). O mesmo teste que
## _dead_end fazia casa a casa, menos a linha/coluna do penúltimo, que ele confere depois.
static func _l_cells_in(ctx: SolveCtx, next_type: String, reads: Dictionary) -> Array:
	var index: Dictionary = ctx.cell_index[next_type]
	var out: Array = []
	for c in reads:
		var rc: Vector2i = c
		if index.has(rc) and _conflict_error(ctx.placed, rc) == "":
			out.append(rc)
	return out


## Algum invasor vivo em `st` fora de `cells` (otimização 6, _search_inc (f)).
static func _misses_alive(st: ResolveState, cells: Array) -> bool:
	for e in st.enemies:
		if e["alive"] and not cells.has(e["pos"]):
			return true
	return false


## Refaz do zero os passos (_step) dos guardiões 0..idx-1 com mais um guardião em `cell`.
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
	_tick(ctx, idx)  # P26: os passos refeitos
	for k in idx:
		var q: Dictionary = placed[k]
		_step(st, q)
	return v.reads
