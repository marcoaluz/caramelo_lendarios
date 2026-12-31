extends RefCounted
## Ações dos guardiões (RULES 4). Uma dupla reach_<id>/act_<id> por guardião;
## o despacho por tabela fica em scripts/rules.gd. Puro e determinístico.
## Passivos usam phase0_<id>(st, p); invasores com passivo, phase0_enemy_<id>(st, e).
## phase0_<id> de guardião passivo não altera invasores (casa, vida, vivo), com qualquer ocupação:
## só marca o mapa (pegadas), o invasor (marca da Caipora: `e["mark"]`) ou as casas da roda do Boi
## (`st.dance`). O solucionador depende disso (Rules, otimização 4 depois de um
## passivo, _search_inc (d)); tests/test_solver.gd confere.
## idle_<id>(level, enemy_cells, p) é opcional e só serve à poda do solucionador.
## Ocupação: `occ` (em reach_<id> e st.occ) pode ser Dictionary ou ResolveState.OccView;
## só pergunte `occ.has(c)`. Ações não leem `st.placements` (o solucionador roda ações com
## só parte dos guardiões posicionados; ver Rules._search_inc).
## Alcance: act_<id>(st, p, cells) só altera (dano, movimento, derrota) invasores vivos que,
## quando a ação começa, estão numa casa de `cells` (o reach_<id> com a mesma ocupação).
## E reach_<id>(level, occ, p) ⊆ reach_<id>(level, {}, p): outros guardiões só encurtam o
## alcance. O solucionador depende dos dois (Rules, otimização 6); tests/test_solver.gd confere.
## touch_<id>(st, p) é opcional (P10; hoje Boto e Cobra, de alcance largo): com o estado `st` do
## começo da ação, as casas cujos invasores act_<id> pode alterar (dano, movimento, derrota),
## com QUALQUER ocupação. Não lê `occ` nem placements e não escreve em `st`. Pode ser bem menor
## que reach_<id>, porque olha os invasores do momento. Usada só nas podas (Rules, otimização 8);
## tests/test_solver.gd confere.
## never_clears_<id>() -> true é opcional (P10, hoje só o Boto): act_<id> NUNCA termina com todos
## os invasores derrotados se começou com algum vivo (qualquer p, ocupação e estado). Então esse
## guardião só "fecha" uma fase que já estava ganha antes dele (Rules, otimização 8 (k));
## tests/test_solver.gd confere.
## act_class_<id>(level, p) é opcional (P11, hoje só a Cobra): act_<id> só depende de `p` (e do
## `cells` que recebe) por meio dessa classe, e reach_<id> não pergunta a ocupação. Dois
## posicionamentos com a mesma classe, a partir do mesmo estado, fazem exatamente a mesma ação
## (mesmas perguntas, mesmo estado final) sempre que as perguntas de ocupação (occ.has) da ação
## tiverem as mesmas respostas. Usada só nas podas (Rules, otimização 10); tests/test_solver.gd
## confere.
## max_dmg_<id>(power, etype) -> int é opcional (P11): teto da vida que um invasor do tipo `etype`
## perde numa act_<id> (num passivo, na phase0_<id>) com o Poder `power` daquele guardião, com
## qualquer casa, ocupação e estado que as regras produzem; -1 = sem teto. Dano só sai de
## st.damage, que tira no máximo o dano pedido (escudo só reduz) e derruba só quando a vida chega a
## 0; nenhuma regra cura. Então quem começa a ação com vida > teto termina vivo. Usada só nas
## podas (Rules, otimização 9); tests/test_solver.gd confere.
## max_target_hp_<id>(power, etype) -> int é opcional (P15, hoje só a Mãe-de-Ouro): act_<id> só
## altera (dano, movimento, derrota) invasores do tipo `etype` que COMEÇAM a ação com vida <= esse
## valor (com o Poder `power` daquele guardião), com qualquer casa, ocupação e estado; -1 = sem
## limite. Quem começa com mais vida termina a ação com a mesma vida, vivo e no lugar. Só depende de
## Poder e tipo. Usada só nas podas (Rules, otimização 11); tests/test_solver.gd confere.
## targets_only_<id>() -> true é opcional (P15, hoje só a Mãe-de-Ouro): reach_<id> e act_<id> não
## perguntam a ocupação (nem occ.has, nem st.is_free/st.move), e act_<id>(st, p, reach) só depende
## de `p` (e do `cells` que recebe) pelo CONJUNTO de casas do alcance que têm invasor vivo em `st`
## no começo da ação: duas casas com o mesmo conjunto, a partir do mesmo estado, dão o mesmo estado
## final. Usada só nas podas (Rules, otimização 12); tests/test_solver.gd confere.
## Fase 0 de invasor: phase0_enemy_<id>(st, e) não depende dos guardiões: não chama
## `st.occ.has`, nem `st.is_free`/`st.move` (que perguntam a ocupação), nem lê placements; só
## mapa, invasores e o estado que a fase 0 escreve (sujo, escudos...). O solucionador a roda
## uma vez no estado inicial (Rules, otimização 7; se ela perguntar `occ`, ele volta à busca
## direta). tests/test_solver.gd confere no código e comparando com a busca direta.

const Grid = preload("res://scripts/rules/grid.gd")
const Enemies = preload("res://scripts/data/enemies.gd")
const Guardians = preload("res://scripts/data/guardians.gd")


# ---------------------------------------------------------------- auxiliares

## Casas de um conjunto (Vector2i -> true) em ordem de leitura (RULES 1).
static func _reading_order(cell_set: Dictionary) -> Array:
	var cells := []
	for y in Grid.SIZE:
		for x in Grid.SIZE:
			if cell_set.has(Vector2i(x, y)):
				cells.append(Vector2i(x, y))
	return cells


## Invasores terrestres vivos nas casas de `cells`, na ordem das casas. Em cada casa vale o
## mesmo invasor de st.enemy_at (o 1o vivo da lista nela); o mapa casa -> invasor é montado uma
## vez (P11, desempenho) e nada muda no estado enquanto a lista é feita.
static func _land_enemies_in(st: ResolveState, cells: Array) -> Array:
	var at := {}
	for e in st.enemies:
		if e["alive"] and not at.has(e["pos"]):
			at[e["pos"]] = e
	var out := []
	for c in cells:
		var e: Dictionary = at.get(c, {})
		if not e.is_empty() and not Enemies.row_of(e)["flying"]:
			out.append(e)
	return out


# ---------------------------------------------------------------- Caramelo (RULES 4.1)

## Linha a partir da vizinha até pedra, guardião ou borda; ordem perto -> longe.
static func reach_caramelo(level: Dictionary, occ, p: Dictionary) -> Array:
	var cells := []
	var d: Vector2i = Grid.DIRS[p.get("dir", 0)]
	var c: Vector2i = p["cell"] + d
	while Grid.inside(c) and Grid.tile(level, c) != Grid.PEDRA and not occ.has(c):
		cells.append(c)
		c += d
	return cells


## Do mais distante para o mais próximo: dano P e depois empurrão de 1 casa.
static func act_caramelo(st: ResolveState, p: Dictionary, cells: Array) -> void:
	var d: Vector2i = Grid.DIRS[p.get("dir", 0)]
	var pw := st.power_of("caramelo")
	var targets := []
	for k in range(cells.size() - 1, -1, -1):
		var e := st.enemy_at(cells[k])
		if not e.is_empty():
			targets.append(e)
	for e in targets:
		if Enemies.row_of(e)["flying"]:  # RULES 5.3: o latido passa pelo drone
			continue
		st.damage(e, pw, "hit", "caramelo")
		if e["alive"]:
			st.move(e, d)


## Para o solucionador (P04, poda das direções "paradas"): true se act_caramelo com certeza
## não faz nada quando ele é o primeiro a agir e os invasores estão em `enemy_cells`.
## Prova: act_caramelo só mexe em invasores que estão em `cells` (reach_caramelo); com
## guardiões no mapa a linha só encurta (occ só acrescenta parada), então basta olhar a
## linha com occ vazio. Mudou act_caramelo ou reach_caramelo? Revise esta função
## (tests/test_solver.gd confere a propriedade em casos sorteados).
static func idle_caramelo(level: Dictionary, enemy_cells: Dictionary, p: Dictionary) -> bool:
	for c in reach_caramelo(level, {}, p):
		if enemy_cells.has(c):
			return false
	return true


## Contrato max_dmg_<id> (cabeçalho). Drone: 0. Prova: act_caramelo pula quem voa (sem dano, sem
## empurrão), e Bateu/Tonto/Queimou de um empurrão só ferem quem está sendo movido (ResolveState.move),
## nunca o drone em que ele bate. Terrestre: sem teto aqui (-1; o empurrão pode somar ambiente).
static func max_dmg_caramelo(_power: int, etype: String) -> int:
	return 0 if Enemies.ENEMIES[etype]["flying"] else -1


# ---------------------------------------------------------------- Saci (RULES 4.2)

## Quatro diagonais, até 2 casas; o raio para em pedra ou borda.
static func reach_saci(level: Dictionary, _occ, p: Dictionary) -> Array:
	var cells := []
	var cell: Vector2i = p["cell"]
	for d in Grid.DIAGS:
		for k in range(1, 3):
			var c: Vector2i = cell + d * k
			if not Grid.inside(c) or Grid.tile(level, c) == Grid.PEDRA:
				break
			cells.append(c)
	return cells


static func act_saci(st: ResolveState, _p: Dictionary, cells: Array) -> void:
	var pw := st.power_of("saci")
	for c in cells:
		var e := st.enemy_at(c)
		if not e.is_empty():
			st.damage(e, pw, "hit", "saci")


# ---------------------------------------------------------------- Mula sem Cabeça (RULES 4.12)

## Mesma linha do latido (RULES 4.12 item 1): para em borda, pedra ou guardião; perto -> longe.
static func reach_mula(level: Dictionary, occ, p: Dictionary) -> Array:
	return reach_caramelo(level, occ, p)


## Golpe P em cada terrestre vivo da linha (perto -> longe), sem mover ninguém; depois o fogo
## nas casas de Mata/Trilha da linha e um único `fire_trail` (RULES 4.12 itens 2-5 e 10).
static func act_mula(st: ResolveState, _p: Dictionary, cells: Array) -> void:
	var pw := st.power_of("mula")
	for c in cells:
		var e := st.enemy_at(c)
		if not e.is_empty() and not Enemies.row_of(e)["flying"]:
			st.damage(e, pw, "hit", "mula")
	var burnt := []
	for c in cells:
		var t := Grid.tile(st.level, c)
		if t == Grid.MATA or t == Grid.TRILHA:
			st.fogo[c] = true
			burnt.append(c)
	if not burnt.is_empty():
		st.emit("fire_trail", {"cells": burnt})


## Contrato max_dmg_<id> (cabeçalho): P no terrestre, 0 no drone. Prova: as casas da linha são
## distintas, ninguém se move na ação e cada casa dá no máximo um damage(P) no terrestre dela; o
## fogo escrito aqui só fere quem entra num movimento depois (ninguém entra durante a ação).
static func max_dmg_mula(power: int, etype: String) -> int:
	return 0 if Enemies.ENEMIES[etype]["flying"] else power


## Contrato max_dmg_<id> (cabeçalho): P, inclusive no drone. Prova: as casas de reach_saci são
## distintas, ninguém se move na ação e cada casa dá um damage(P) no invasor dela: no máximo um por invasor.
static func max_dmg_saci(power: int, _etype: String) -> int:
	return power


# ---------------------------------------------------------------- Batatão (RULES 4.4)

const BATATAO_MAX_STEPS := 12

## Percurso da bola: {cells, ric_at, ric_cell, ric_dir}. `ric_at` = quantos passos já foram
## dados quando a bola gira (-1 = sem giro). Só pergunta `occ.has(n)` para casas dentro do
## grid que não são Pedra, na ordem do caminho (contrato do OccView).
static func _batatao_walk(level: Dictionary, occ, p: Dictionary) -> Dictionary:
	var cells := []
	var dir: int = p.get("dir", 0)
	var c: Vector2i = p["cell"]
	var out := {"cells": cells, "ric_at": -1, "ric_cell": c, "ric_dir": dir}
	var turned := false
	while true:
		var n: Vector2i = c + Grid.DIRS[dir]
		if not Grid.inside(n):
			break
		if Grid.tile(level, n) == Grid.PEDRA:
			if turned:
				break
			turned = true
			dir = (dir + 1) % 4
			out["ric_at"] = cells.size()
			out["ric_cell"] = c
			out["ric_dir"] = dir
			continue
		if occ.has(n):
			break
		cells.append(n)
		c = n
		if cells.size() >= BATATAO_MAX_STEPS:
			break
	return out


## Casas dos passos, na ordem (= act.cells).
static func reach_batatao(level: Dictionary, occ, p: Dictionary) -> Array:
	return _batatao_walk(level, occ, p)["cells"]


## Dano P em cada passo (inclusive drone); não move ninguém. O `ricochet` sai no momento do giro.
static func act_batatao(st: ResolveState, p: Dictionary, cells: Array) -> void:
	var ric_at := -1
	var ric := {}
	if st.record_events:
		ric = _batatao_walk(st.level, st.occ, p)
		ric_at = ric["ric_at"]
	var pw := st.power_of("batatao")
	if ric_at == 0:
		st.emit("ricochet", {"cell": ric["ric_cell"], "dir": ric["ric_dir"]})
	for k in cells.size():
		var e := st.enemy_at(cells[k])
		if not e.is_empty():
			st.damage(e, pw, "hit", "batatao")
		if ric_at == k + 1:
			st.emit("ricochet", {"cell": ric["ric_cell"], "dir": ric["ric_dir"]})


## Para o solucionador (poda das direções "paradas"): true se act_batatao com certeza não
## acerta ninguém quando ele é o primeiro a agir e os invasores estão em `enemy_cells`.
## Prova: act_batatao só fere invasores em `cells`. O percurso só consulta occ para decidir
## parar; com qualquer occ ele é idêntico ao de occ vazio até a primeira casa ocupada e aí
## termina, ou seja, é prefixo do caminho com occ vazio (mesmo giro, se chegou a ele).
## Basta olhar o caminho com occ vazio. Mudou _batatao_walk? Revise esta função
## (tests/test_batatao.gd confere a propriedade em casos sorteados).
static func idle_batatao(level: Dictionary, enemy_cells: Dictionary, p: Dictionary) -> bool:
	for c in reach_batatao(level, {}, p):
		if enemy_cells.has(c):
			return false
	return true


## Contrato max_dmg_<id> (cabeçalho): P, inclusive no drone. Prova: ninguém se move na ação e cada
## passo dá um damage(P) no invasor da casa. Os passos não repetem casa: até o giro a bola anda em
## linha reta; depois do giro (no máximo um) anda na perpendicular a partir da casa onde girou, que
## é a última do 1o trecho, então nunca volta a uma casa já pisada.
static func max_dmg_batatao(power: int, _etype: String) -> int:
	return power


# ---------------------------------------------------------------- Cobra Grande (RULES 4.9)

## R: a casa da Cobra e o Rio ortogonalmente ligado a ela, em ordem de leitura. Só o mapa conta.
static func _cobra_region(level: Dictionary, cell: Vector2i) -> Array:
	var seen := {cell: true}
	var stack: Array = [cell]
	while not stack.is_empty():
		var c: Vector2i = stack.pop_back()
		for d in Grid.ORTHO:
			var n: Vector2i = c + d
			if Grid.inside(n) and Grid.tile(level, n) == Grid.RIO and not seen.has(n):
				seen[n] = true
				stack.append(n)
	return _reading_order(seen)


## M: casas de terra (Mata ou Trilha) ortogonalmente vizinhas a `region`, em ordem de leitura.
static func _cobra_margin(level: Dictionary, region: Array) -> Array:
	var seen := {}
	for c in region:
		for d in Grid.ORTHO:
			var n: Vector2i = c + d
			if not Grid.inside(n):
				continue
			var t := Grid.tile(level, n)
			if t == Grid.MATA or t == Grid.TRILHA:
				seen[n] = true
	return _reading_order(seen)


## Geometria da Cobra numa casa: {region, region_set, margin, margin_set, reach} (R e M em
## ordem de leitura, R e M como conjuntos, e o alcance). Tudo vem de _cobra_region e
## _cobra_margin, que só leem level["map"] e a casa (RULES 4.9 itens 1, 2 e 9). Guardar o
## resultado por (mapa inteiro, casa) não muda nada: mesma entrada, mesma saída. É só
## desempenho (P11): o flood fill custava ~400 us por ação e o solucionador age a Cobra centenas
## de milhares de vezes. Quem recebe estes Arrays/Dictionaries só lê; o que sai para fora
## (reach_cobra) é uma cópia. Até COBRA_CACHE_MAX mapas (o gerador testa muitos); ao passar, esvazia.
## Atalho: o último mapa (cópia, comparada por conteúdo) e as casas dele, sem montar a chave.
static var _cobra_cache := {}
static var _last_rows: Array = []
static var _last_by_cell := {}
const COBRA_CACHE_MAX := 256


static func _cobra_geo(level: Dictionary, cell: Vector2i) -> Dictionary:
	var by_cell := _map_slot(level)
	if by_cell.has(cell):
		return by_cell[cell]
	var region := _cobra_region(level, cell)
	var margin := _cobra_margin(level, region)
	var region_set := {}
	for c in region:
		region_set[c] = true
	var margin_set := {}
	for c in margin:
		margin_set[c] = true
	var seen := region_set.merged(margin_set)
	seen.erase(cell)
	var geo := {"region": region, "region_set": region_set, "margin": margin,
		"margin_set": margin_set, "reach": _reading_order(seen)}
	by_cell[cell] = geo
	return geo


## O Dictionary guardado para o mapa inteiro de `level` (o mesmo cache de _cobra_geo). Chaves:
## Vector2i = geometria da Cobra naquela casa; MAE_AREA_KEY = áreas da Mãe-de-Ouro (_mae_area).
static func _map_slot(level: Dictionary) -> Dictionary:
	var rows: Array = level["map"]
	if rows == _last_rows:  # Array == compara o conteúdo
		return _last_by_cell
	var key := "|".join(PackedStringArray(rows))
	var by_cell: Dictionary = _cobra_cache.get(key, {})
	if by_cell.is_empty():
		if _cobra_cache.size() >= COBRA_CACHE_MAX:
			_cobra_cache.clear()
		_cobra_cache[key] = by_cell
	_last_rows = rows.duplicate()
	_last_by_cell = by_cell
	return by_cell


## (R sem a casa da Cobra) ∪ M, em ordem de leitura (RULES 4.9 item 9). Não lê `occ`.
static func reach_cobra(level: Dictionary, _occ, p: Dictionary) -> Array:
	var reach: Array = _cobra_geo(level, p["cell"])["reach"]
	return reach.duplicate()


## Puxa da margem para o rio (sem dano) e depois aperta R inteira com P. RULES 4.9.
static func act_cobra(st: ResolveState, p: Dictionary, _cells: Array) -> void:
	var geo := _cobra_geo(st.level, p["cell"])
	var region: Array = geo["region"]
	var region_set: Dictionary = geo["region_set"]
	# A lista do puxão é fixada antes de alguém se mover (RULES 4.9 item 3).
	for e in _land_enemies_in(st, geo["margin"]):
		_cobra_pull(st, e, region_set)
	var pw := st.power_of("cobra")
	for e in _land_enemies_in(st, region):
		st.damage(e, pw, "hit", "cobra")


## Destino = 1a vizinha em R (`region_set`) livre agora (cima, direita, baixo, esquerda); sem ela, nada.
static func _cobra_pull(st: ResolveState, e: Dictionary, region_set: Dictionary) -> void:
	var pos: Vector2i = e["pos"]
	for d in Grid.ORTHO:
		if region_set.has(pos + d) and st.is_free(pos + d):
			st.move(e, d, "pull")
			return


## Para o solucionador (contrato touch_<id>, ver o cabeçalho): casas cujos invasores act_cobra
## pode alterar, com o estado `st` do começo da ação: as dos terrestres vivos em R e as dos
## terrestres vivos e móveis em M. Prova (RULES 4.9): R e M só dependem do mapa e da casa (não da
## ocupação nem do estado). O puxão só move invasores da lista fixada no começo = terrestres vivos
## em M; o Tratorzão dessa lista só emite `firm` (não se move nem leva dano: 3.4.1) e continua em
## M, fora do aperto. O aperto só fere quem está em R depois dos puxões: quem já estava em R no
## começo (terrestre e vivo, ou não seria apertado) ou quem foi puxado de M (já contado). Drone
## (voa) não é puxado nem apertado. Ninguém de fora de R ∪ M entra em R durante a ação. Escudo
## perdido por um Influencer derrotado (5.2.5) não é dano, movimento nem derrota. Não lê `occ`.
static func touch_cobra(st: ResolveState, p: Dictionary) -> Array:
	var geo := _cobra_geo(st.level, p["cell"])
	var region_set: Dictionary = geo["region_set"]
	var margin_set: Dictionary = geo["margin_set"]
	var cells := []
	for e in st.enemies:
		if not e["alive"]:
			continue
		var row: Dictionary = Enemies.row_of(e)
		if row["flying"]:
			continue
		var pos: Vector2i = e["pos"]
		if region_set.has(pos) or (margin_set.has(pos) and not row["immovable"]):
			cells.append(pos)
	return cells


## Contrato max_dmg_<id> (cabeçalho): P no terrestre, 0 no drone (nem puxado nem apertado). Prova
## (RULES 4.9 itens 3 e 4): cada invasor aparece no máximo uma vez na lista do puxão e uma vez na do
## aperto (cada lista tem um invasor por casa). O puxão não fere: o destino é uma casa de Rio que
## is_free acabou de aprovar, então move() não dá Bateu; pegadas só são escritas por phase0_curupira
## nas casas de reach_curupira, que pula Rio, então não há Tonto; e fogo só existe em Mata/Trilha
## (RULES 3.4, nota do puxão; fogo só é escrito por act_mula, em Mata/Trilha), então não há Queimou; ao entrar no
## Rio o movimento acaba. O aperto é um damage(P).
static func max_dmg_cobra(power: int, etype: String) -> int:
	return 0 if Enemies.ENEMIES[etype]["flying"] else power


## Contrato act_class_<id> (cabeçalho): a 1a casa (ordem de leitura) de R. Prova: act_cobra ignora
## `cells` e só lê `p` em _cobra_geo(level, p["cell"]) e só usa dali R, o conjunto de R e M. R é a componente de Rio
## que contém a casa (a Cobra só fica em Rio), igual para toda casa dela (e identificada pela 1a casa, porque componentes
## diferentes não se tocam); R em ordem de leitura e M (calculada de R) saem iguais. O resto (Poder
## da Cobra, estado, occ.has) não depende da casa. reach_cobra não lê `occ`.
static func act_class_cobra(level: Dictionary, p: Dictionary) -> Vector2i:
	var region: Array = _cobra_geo(level, p["cell"])["region"]
	return region[0]


# ---------------------------------------------------------------- Boto (RULES 4.7)

## Casas a Manhattan 1 a 4 do Boto, dentro do grid e sem Pedra, em ordem de leitura.
## Depende só do mapa e da casa dele (não lê `occ`).
static func reach_boto(level: Dictionary, _occ, p: Dictionary) -> Array:
	return _manhattan_zone(level, p["cell"], 4)


## Casas a Manhattan 1 a `radius` de `cell`, dentro do grid e sem Pedra, em ordem de leitura.
static func _manhattan_zone(level: Dictionary, cell: Vector2i, radius: int) -> Array:
	var cells := []
	for y in range(cell.y - radius, cell.y + radius + 1):
		var rem: int = radius - abs(y - cell.y)
		for x in range(cell.x - rem, cell.x + rem + 1):
			var c := Vector2i(x, y)
			if c != cell and Grid.inside(c) and Grid.tile(level, c) != Grid.PEDRA:
				cells.append(c)
	return cells


## Alvo = terrestre mais próximo (Manhattan <= 3, empate: ordem de leitura), ou {}.
static func _boto_target(st: ResolveState, cell: Vector2i) -> Dictionary:
	var best := {}
	var best_d := 4
	for e in st.enemies:
		if not e["alive"] or Enemies.row_of(e)["flying"]:
			continue
		var pos: Vector2i = e["pos"]
		var d: int = abs(pos.x - cell.x) + abs(pos.y - cell.y)
		if d < best_d or (d == best_d and not best.is_empty()
				and (pos.y < best["pos"].y or (pos.y == best["pos"].y and pos.x < best["pos"].x))):
			best = e
			best_d = d
	return best


## Vizinhas ortogonais do alvo dentro do grid e sem Pedra, em ordem de leitura (cima, esquerda,
## direita, baixo) = as casas que o encantado olha. Usada por act_boto e por touch_boto.
static func _boto_charm_cells(level: Dictionary, tpos: Vector2i) -> Array:
	var free := []
	for c in [tpos + Vector2i(0, -1), tpos + Vector2i(-1, 0), tpos + Vector2i(1, 0), tpos + Vector2i(0, 1)]:
		var cc: Vector2i = c
		if Grid.inside(cc) and Grid.tile(level, cc) != Grid.PEDRA:
			free.append(cc)
	return free


## Encanta o mais próximo; ele fere P cada invasor terrestre nas 4 vizinhas (cima, esquerda,
## direita, baixo), com o estado do momento. O alvo não leva dano. RULES 4.7.
static func act_boto(st: ResolveState, p: Dictionary, _cells: Array) -> void:
	var cell: Vector2i = p["cell"]
	var t := _boto_target(st, cell)
	if t.is_empty():
		return
	var tpos: Vector2i = t["pos"]
	var free := _boto_charm_cells(st.level, tpos)
	st.emit("charm", {"id": t["id"], "pos": tpos, "cell": cell, "cells": free})
	var pw := st.power_of("boto")
	for c in free:
		var e := st.enemy_at(c)
		if not e.is_empty() and not Enemies.row_of(e)["flying"]:
			st.damage(e, pw, "hit", "boto")


## Para o solucionador (contrato touch_<id>, ver o cabeçalho): casas cujos invasores act_boto
## pode alterar, com o estado `st` do começo da ação. Prova: act_boto escolhe o alvo com
## _boto_target(st, casa) (mesma chamada, mesmo estado) e só fere invasores que estão, no
## momento do golpe, numa das casas de _boto_charm_cells (as mesmas). Ninguém se move durante
## a ação, então quem está fora dessas casas no começo continua fora: não leva dano. Um
## Influencer derrotado tira escudos (5.2.5) de outros, mas escudo não é dano, movimento nem
## derrota. Não lê `occ` (a ação também não).
static func touch_boto(st: ResolveState, p: Dictionary) -> Array:
	var t := _boto_target(st, p["cell"])
	if t.is_empty():
		return []
	return _boto_charm_cells(st.level, t["pos"])


## Para o solucionador (contrato never_clears_<id>, ver o cabeçalho): act_boto nunca deixa todos
## os invasores derrotados se algum estava vivo no começo. Prova (RULES 4.7): sem alvo, a ação
## não faz nada e quem estava vivo continua vivo; com alvo, ele é um invasor vivo e só são
## feridos invasores nas casas de _boto_charm_cells(alvo), que são vizinhas e nunca a casa do
## próprio alvo; ninguém se move na ação, então o alvo termina vivo. Mudou act_boto? Revise.
static func never_clears_boto() -> bool:
	return true


## Contrato max_dmg_<id> (cabeçalho): P no terrestre, 0 no drone. Prova: há no máximo um encantado
## por ação e ele dá um damage(P) em cada uma das 4 vizinhas (casas distintas), pulando quem voa;
## ninguém se move na ação, então cada invasor leva no máximo um golpe.
static func max_dmg_boto(power: int, etype: String) -> int:
	return 0 if Enemies.ENEMIES[etype]["flying"] else power


# ---------------------------------------------------------------- ET de Varginha (RULES 4.13)

const ET_RADIUS := 3


## Zona = casas a Manhattan 1 a 3, dentro do grid e sem Pedra, em ordem de leitura (a mesma zona
## de encanto do Boto, com raio 3). Só mapa e casa: não lê `occ`, invasores nem o alvo (4.13.9).
static func reach_et_varginha(level: Dictionary, _occ, p: Dictionary) -> Array:
	return _manhattan_zone(level, p["cell"], ET_RADIUS)


## Alvo válido (4.13.2, 2.7): `target` presente e na zona do ET em `cell`. Mesmo teste de
## reach_et_varginha, sem montar a lista.
static func _et_target_ok(level: Dictionary, cell: Vector2i, target) -> bool:
	if not target is Vector2i:
		return false
	var t: Vector2i = target
	var d: int = abs(t.x - cell.x) + abs(t.y - cell.y)
	return d >= 1 and d <= ET_RADIUS and Grid.inside(t) and Grid.tile(level, t) != Grid.PEDRA


## Abduzido (4.13.3): o invasor vivo de qualquer tipo mais perto (Manhattan <= 3; empate: ordem
## de leitura da casa atual), ou {} se não há ninguém ou o alvo falta/é inválido. Única definição,
## usada por act_et_varginha e por touch_et_varginha. Não lê `occ`.
static func et_pick(st: ResolveState, p: Dictionary) -> Dictionary:
	var cell: Vector2i = p["cell"]
	if not _et_target_ok(st.level, cell, p.get("target")):
		return {}
	var best := {}
	var best_d := ET_RADIUS + 1
	for e in st.enemies:
		if not e["alive"]:
			continue
		var pos: Vector2i = e["pos"]
		var d: int = abs(pos.x - cell.x) + abs(pos.y - cell.y)
		if d < best_d or (d == best_d and not best.is_empty()
				and (pos.y < best["pos"].y or (pos.y == best["pos"].y and pos.x < best["pos"].x))):
			best = e
			best_d = d
	return best


## Para o solucionador (RULES 4.13.10, alvos que não mudam nada): classe do alvo `to` do ET quando o
## abduzido é `e` ({} = ninguém; vem de et_pick) e `guards` são as casas dos guardiões já posicionados.
## "P" = parado: o estado final é o do começo (sem abduzido, firme, alvo = casa dele, ou drone com o
## alvo ocupado). "H" = fica e leva 1: terrestre que se move com o alvo ocupado (guardião ou invasor
## vivo) leva 1 na casa de origem (Bateu). "" = entra (ou tem pegada, que o solucionador não classifica:
## depende dos guardiões de fases 0): cada alvo é único. Só vale quando o estado dos invasores no
## começo da ação não depende dos guardiões que ainda vão ser posicionados (1o a agir). Mesmos
## testes de act_et_varginha; guardiões posicionados depois só ocupariam alvos que entram.
static func et_target_class(st: ResolveState, e: Dictionary, to: Vector2i, guards: Dictionary) -> String:
	if e.is_empty():
		return "P"
	var row: Dictionary = Enemies.row_of(e)
	if row["immovable"] or to == e["pos"]:
		return "P"
	var busy: bool = guards.has(to) or not st.enemy_at(to).is_empty()
	if row["flying"]:
		return "P" if busy else ""
	return "H" if busy else ""


## Abduz o mais perto e o solta no alvo (4.13.4 e 4.13.5). O raio não fere: só o dano de ambiente
## da soltura (no máximo 1). Quem ocupa o alvo não muda.
static func act_et_varginha(st: ResolveState, p: Dictionary, _cells: Array) -> void:
	var e := et_pick(st, p)
	if e.is_empty():
		return
	var to: Vector2i = p["target"]
	var from: Vector2i = e["pos"]
	st.emit("abduct", {"id": e["id"], "pos": from, "cell": p["cell"], "to": to})
	var row: Dictionary = Enemies.row_of(e)
	if row["immovable"]:  # 4.13.4.1
		st.emit("firm", {"id": e["id"], "pos": from})
		return
	if to == from:  # 4.13.4.2
		return
	if row["flying"]:  # 4.13.4.3: voa; ignora pegada, fogo, trilha e rio
		if st.is_free(to):
			st.emit("drop", {"id": e["id"], "from": from, "to": to})
			e["pos"] = to
		return
	st.drop(e, to)  # 4.13.5


## Para o solucionador (contrato touch_<id>, ver o cabeçalho): [casa do abduzido] com o estado do
## começo da ação, ou [] sem ninguém a <= 3 (ou sem alvo válido). Mesma escolha de act_et_varginha.
## Prova (RULES 4.13.10): só o abduzido muda (casa, vida, escudo, vivo); quem ocupa o alvo não
## muda; escudo perdido de um Influencer derrotado (5.2.5) não é dano, movimento nem derrota.
static func touch_et_varginha(st: ResolveState, p: Dictionary) -> Array:
	var e := et_pick(st, p)
	if e.is_empty():
		return []
	return [e["pos"]]


## Contrato max_dmg_<id> (cabeçalho): 1 no terrestre que se move, 0 no Tratorzão (firme) e no
## drone. Prova (RULES 4.13.10): só o abduzido muda; a soltura tem um único passo de entrada em
## que no máximo um entre Bateu, Tonto e Queimou acontece (Bateu e Tonto encerram sem entrar;
## Queimou só depois de entrar); o raio não emite `hit`.
static func max_dmg_et_varginha(_power: int, etype: String) -> int:
	var row: Dictionary = Enemies.ENEMIES[etype]
	return 0 if row["immovable"] or row["flying"] else 1


# ---------------------------------------------------------------- Boitatá (RULES 4.5)

## F: trilhas ligadas por Trilha às brasas (vizinhas ortogonais), em ordem de leitura.
## Depende só do mapa (nem `occ` nem invasores contam).
static func reach_boitata(level: Dictionary, _occ, p: Dictionary) -> Array:
	var seen := {}
	var stack: Array = []
	for d in Grid.ORTHO:
		var b: Vector2i = p["cell"] + d
		if Grid.inside(b) and Grid.tile(level, b) == Grid.TRILHA and not seen.has(b):
			seen[b] = true
			stack.append(b)
	while not stack.is_empty():
		var c: Vector2i = stack.pop_back()
		for d in Grid.ORTHO:
			var n: Vector2i = c + d
			if Grid.inside(n) and Grid.tile(level, n) == Grid.TRILHA and not seen.has(n):
				seen[n] = true
				stack.append(n)
	return _reading_order(seen)


## Cada invasor terrestre em F leva 2 x P, em ordem de leitura; não move nem deixa fogo.
static func act_boitata(st: ResolveState, _p: Dictionary, cells: Array) -> void:
	if cells.is_empty():
		return
	st.emit("blaze", {"cells": cells})
	var pw := st.power_of("boitata")
	for c in cells:
		var e := st.enemy_at(c)
		if e.is_empty() or Enemies.row_of(e)["flying"]:
			continue
		st.damage(e, 2 * pw, "hit", "boitata")


## Contrato max_dmg_<id> (cabeçalho): 2 x P no terrestre, 0 no drone. Prova: as casas de F são
## distintas, ninguém se move na ação e cada casa dá um damage(2P) no terrestre dela; quem voa é pulado.
static func max_dmg_boitata(power: int, etype: String) -> int:
	return 0 if Enemies.ENEMIES[etype]["flying"] else 2 * power


# ---------------------------------------------------------------- Curupira (RULES 4.3)

## Pegadas: 3 casas à frente; para (sem marcar) em borda, pedra ou guardião; rio conta
## para o limite mas não recebe pegada. Perto -> longe. Depende só de mapa, casa, direção e guardiões.
static func reach_curupira(level: Dictionary, occ, p: Dictionary) -> Array:
	var cells := []
	var d: Vector2i = Grid.DIRS[p.get("dir", 0)]
	var c: Vector2i = p["cell"]
	for _k in 3:
		c += d
		if not Grid.inside(c) or Grid.tile(level, c) == Grid.PEDRA or occ.has(c):
			break
		if Grid.tile(level, c) != Grid.RIO:
			cells.append(c)
	return cells


## Fase 0: marca as pegadas e emite sempre um `pegadas` (mesmo vazio).
static func phase0_curupira(st: ResolveState, p: Dictionary) -> void:
	var cells: Array = reach_curupira(st.level, st.occ, p)
	for c in cells:
		st.pegadas[c] = true
	if st.record_events:
		st.emit("pegadas", {"cell": p["cell"], "cells": cells})


## Contrato max_dmg_<id> (cabeçalho), para o passivo: phase0_curupira só escreve pegadas e emite
## evento; não chama damage. O Tonto de uma pegada acontece depois, dentro da ação de quem move o
## invasor, e conta no teto dela.
static func max_dmg_curupira(_power: int, _etype: String) -> int:
	return 0


# ---------------------------------------------------------------- Rio sujo (RULES 5.1)

## Casas de rio que um Garimpeiro com início em `start` suja na fase 0: a própria casa (se for
## rio) e as vizinhas ortogonais de rio, em ordem de leitura. Só depende do mapa.
static func garimpeiro_cells(level: Dictionary, start: Vector2i) -> Array:
	var cells := []
	for c in [start + Grid.ORTHO[0], start + Grid.ORTHO[3], start, start + Grid.ORTHO[1], start + Grid.ORTHO[2]]:
		var cc: Vector2i = c
		if Grid.inside(cc) and Grid.tile(level, cc) == Grid.RIO:
			cells.append(cc)
	return cells  # cima, esquerda, ele, direita, baixo = ordem de leitura


## S0 (RULES 5.1): união das casas sujas na fase 0 por todos os Garimpeiros da fase.
## Depende só do mapa e do início dos Garimpeiros.
static func s0(level: Dictionary) -> Dictionary:
	var out := {}
	for e in level["enemies"]:
		if Enemies.row_of(e)["dirties_river"]:
			for c in garimpeiro_cells(level, Vector2i(e["x"], e["y"])):
				out[c] = true
	return out


## Fase 0 do Garimpeiro: suja as casas dele; `dirty` só com as casas novas, nada se não há.
static func phase0_enemy_garimpeiro(st: ResolveState, e: Dictionary) -> void:
	var fresh := []
	for c in garimpeiro_cells(st.level, e["pos"]):
		if not st.sujo.has(c):
			st.sujo[c] = true
			fresh.append(c)
	if not fresh.is_empty():
		st.emit("dirty", {"id": e["id"], "pos": e["pos"], "cells": fresh})


# ---------------------------------------------------------------- Influencer (RULES 5)

## Fase 0: invasores vivos ortogonalmente vizinhos ao início dele ganham escudo 1 (`shield`).
static func phase0_enemy_influencer(st: ResolveState, e: Dictionary) -> void:
	var pos: Vector2i = e["pos"]
	for o in st.enemies:
		var op: Vector2i = o["pos"]
		if o["alive"] and o["id"] != e["id"] and abs(op.x - pos.x) + abs(op.y - pos.y) == 1 				and st.escudos.get(o["id"], 0) == 0:
			st.escudos[o["id"]] = 1
			st.shield_by[o["id"]] = e["id"]
			st.emit("shield", {"id": o["id"], "pos": op})


# ---------------------------------------------------------------- Iara (RULES 4.6)

## Rios fora de S0 (menos o da Iara; os de S0 colados nela ficam como vizinhas), em ordem de
## leitura, depois vizinhos ortogonais que não sejam pedra (RULES 4.6 item 5).
static func reach_iara(level: Dictionary, _occ, p: Dictionary) -> Array:
	var cells := []
	var cell: Vector2i = p["cell"]
	var rows: Array = level["map"]
	var dirty0 := s0(level)
	for y in Grid.SIZE:
		# Mesmo que testar Grid.tile casa a casa, mas a busca pelo "~" roda em C++ (P04).
		var row: String = rows[y]
		var x := row.find(Grid.RIO)
		while x != -1 and x < Grid.SIZE:
			var c := Vector2i(x, y)
			if c != cell and not dirty0.has(c):
				cells.append(c)
			x = row.find(Grid.RIO, x + 1)
	for d in Grid.ORTHO:
		var c: Vector2i = cell + d
		if Grid.inside(c) and Grid.tile(level, c) != Grid.PEDRA and not cells.has(c):
			cells.append(c)
	return cells


## Invasor terrestre em rio limpo leva 2 x P (Afogou); senão, ortogonalmente colado (terra ou
## rio sujo) leva P. Rio sujo é terra para a Iara. Drone (voa): nada. RULES 4.6.
static func act_iara(st: ResolveState, p: Dictionary, _cells: Array) -> void:
	var pw := st.power_of("iara")
	var cell: Vector2i = p["cell"]
	for e in st.enemies:
		if not e["alive"] or Enemies.row_of(e)["flying"]:
			continue
		var pos: Vector2i = e["pos"]
		if Grid.tile(st.level, pos) == Grid.RIO and not st.sujo.has(pos):
			st.damage(e, pw * 2, "drown", "iara")
		elif abs(pos.x - cell.x) + abs(pos.y - cell.y) == 1:
			st.damage(e, pw, "hit", "iara")


## Contrato max_dmg_<id> (cabeçalho): 2 x P no terrestre, 0 no drone. Prova: um laço pela lista de
## invasores, ninguém se move, e cada terrestre leva no máximo um damage (2P afogado ou P colado).
static func max_dmg_iara(power: int, etype: String) -> int:
	return 0 if Enemies.ENEMIES[etype]["flying"] else 2 * power


# ---------------------------------------------------------------- Lobisomem (RULES 4.10)

## Vizinhas (Chebyshev 1) dentro do grid que não são Pedra, em ordem de leitura. Só mapa e casa.
static func reach_lobisomem(level: Dictionary, _occ, p: Dictionary) -> Array:
	var cells := []
	var cell: Vector2i = p["cell"]
	for dy in range(-1, 2):
		for dx in range(-1, 2):
			if dx == 0 and dy == 0:
				continue
			var c := cell + Vector2i(dx, dy)
			if Grid.inside(c) and Grid.tile(level, c) != Grid.PEDRA:
				cells.append(c)
	return cells


## Terrestre vivo em cada vizinha, no momento, leva P de dia e 3 x P à noite (RULES 4.10, 6).
static func act_lobisomem(st: ResolveState, _p: Dictionary, cells: Array) -> void:
	var dmg := st.power_of("lobisomem") * (3 if st.period == "noite" else 1)
	for c in cells:
		var e := st.enemy_at(c)
		if not e.is_empty() and not Enemies.row_of(e)["flying"]:
			st.damage(e, dmg, "hit", "lobisomem")


## Contrato max_dmg_<id> (cabeçalho): 3 x P no terrestre, 0 no drone, valendo em qualquer período
## (3P >= P). Prova: ninguém se move, as casas de reach_lobisomem são distintas e cada terrestre
## leva no máximo um damage(D) com D <= 3P.
static func max_dmg_lobisomem(power: int, etype: String) -> int:
	return 0 if Enemies.ENEMIES[etype]["flying"] else 3 * power


# ---------------------------------------------------------------- Mãe-de-Ouro (RULES 4.11)

## Área: Chebyshev 1 a 2, dentro do grid, sem Pedra, em ordem de leitura (itens 1 e 10).
## Só mapa e casa. Devolve uma cópia (quem recebe pode guardar no evento `act`).
static func reach_mae_de_ouro(level: Dictionary, _occ, p: Dictionary) -> Array:
	var area: Dictionary = _mae_area(level, p["cell"])
	var cells: Array = area["cells"]
	return cells.duplicate()


const MAE_AREA_KEY := "mae_de_ouro"


## {cells: Array em ordem de leitura, set: casa -> true} da Área numa casa. Só lê level["map"] e a
## casa; guardar por (mapa inteiro, casa) em _map_slot não muda nada (mesma entrada, mesma saída):
## é só desempenho (P15: o solucionador pede a Área centenas de milhares de vezes). Só leitura.
static func _mae_area(level: Dictionary, cell: Vector2i) -> Dictionary:
	var slot := _map_slot(level)
	var by_cell: Dictionary = slot.get(MAE_AREA_KEY, {})
	if by_cell.is_empty():
		slot[MAE_AREA_KEY] = by_cell
	if by_cell.has(cell):
		return by_cell[cell]
	var cells := []
	var cell_set := {}
	for dy in range(-2, 3):
		for dx in range(-2, 3):
			if dx == 0 and dy == 0:
				continue
			var c := cell + Vector2i(dx, dy)
			if Grid.inside(c) and Grid.tile(level, c) != Grid.PEDRA:
				cells.append(c)
				cell_set[c] = true
	var area := {"cells": cells, "set": cell_set}
	by_cell[cell] = area
	return area


## Elegíveis (item 2): terrestres vivos nas casas de `cells` com vida atual <= `pw`, na ordem
## das casas. Única definição da lista de alvos (act_mae_de_ouro); touch_mae_de_ouro devolve um
## superconjunto das casas dela.
static func _mae_de_ouro_targets(st: ResolveState, cells: Array, pw: int) -> Array:
	var out := []
	for e in _land_enemies_in(st, cells):
		if _mae_eligible(e, pw):
			out.append(e)
	return out


## Elegibilidade (RULES 4.11 item 2): terrestre vivo com vida atual <= `pw`. Única definição, usada
## por _mae_de_ouro_targets (ação) e touch_mae_de_ouro (solucionador).
static func _mae_eligible(e: Dictionary, pw: int) -> bool:
	var hp: int = e["hp"]
	return e["alive"] and hp <= pw and not Enemies.row_of(e)["flying"]


## Cada elegível leva P (escudo pela regra geral); cada derrota dela gera `gold` depois do
## `defeat` e dos `shield_lost` (item 6). A lista pode ser fixada no começo: ninguém se move e a
## vida dos outros não muda durante a ação (item 5).
static func act_mae_de_ouro(st: ResolveState, _p: Dictionary, cells: Array) -> void:
	var pw := st.power_of("mae_de_ouro")
	for e in _mae_de_ouro_targets(st, cells, pw):
		st.damage(e, pw, "hit", "mae_de_ouro")
		if not e["alive"] and st.record_events:
			st.emit("gold", {"id": e["id"], "pos": e["pos"]})


## Para o solucionador (contrato touch_<id>, ver o cabeçalho): as casas de todo terrestre vivo com
## vida <= P na Área (o conjunto da mesma _mae_area de reach_mae_de_ouro), no começo da ação. Os
## alvos de _mae_de_ouro_targets saem desses mesmos invasores (um por casa), então é superconjunto
## das casas deles; a ordem não importa (as podas usam como conjunto). Prova (RULES 4.11 item 5):
## reach não lê a ocupação, ninguém se move e a vida só muda em quem é acertado; escudo perdido
## (5.2.5) não é dano, movimento nem derrota. Não lê a ocupação nem escreve no estado. (P15,
## solucionador: percorre os invasores com o conjunto guardado, sem montar a lista da ação.)
static func touch_mae_de_ouro(st: ResolveState, p: Dictionary) -> Array:
	var cells := []
	var pw := st.power_of("mae_de_ouro")
	var area: Dictionary = _mae_area(st.level, p["cell"])
	var in_area: Dictionary = area["set"]
	for e in st.enemies:
		if in_area.has(e["pos"]) and _mae_eligible(e, pw):
			cells.append(e["pos"])
	return cells


## Contrato max_dmg_<id> (cabeçalho): P no terrestre, 0 no drone. Prova: ninguém se move, as
## casas da Área são distintas e cada terrestre leva no máximo um damage(P).
static func max_dmg_mae_de_ouro(power: int, etype: String) -> int:
	return 0 if Enemies.ENEMIES[etype]["flying"] else power


## Contrato max_target_hp_<id> (cabeçalho): P. Prova (RULES 4.11 itens 2 e 5): a lista de alvos é
## fixada no começo da ação por _mae_de_ouro_targets (vida atual <= P); damage só é chamado para
## eles; ninguém se move; a vida dos outros não muda na ação (só quem é acertado perde vida, e
## escudo perdido de 5.2.5 não é dano, movimento nem derrota). Drone: nunca é alvo (vale qualquer valor).
static func max_target_hp_mae_de_ouro(power: int, _etype: String) -> int:
	return power


## Contrato targets_only_<id> (cabeçalho). Prova: reach_mae_de_ouro só lê mapa e casa. A ação não lê
## `p`, nem a ocupação (damage não pergunta occ; nada se move); só passa `cells` a
## _mae_de_ouro_targets, que fica com os terrestres vivos dessas casas (_land_enemies_in: casas sem
## invasor vivo não contam) com vida <= P, na ordem das casas. reach está em ordem de leitura, então
## a lista de alvos (e a ordem dos golpes) só depende do conjunto de casas do alcance com invasor
## vivo. Mudou reach/act/_mae_de_ouro_targets? Revise esta função.
static func targets_only_mae_de_ouro() -> bool:
	return true


# ---------------------------------------------------------------- Galafuz (RULES 4.8)

## Todo rio do mapa menos a casa dele, em ordem de leitura. Depende só do mapa e da casa.
static func reach_galafuz(level: Dictionary, _occ, p: Dictionary) -> Array:
	var cells := []
	var rows: Array = level["map"]
	for y in Grid.SIZE:
		var row: String = rows[y]
		var x := row.find(Grid.RIO)
		while x != -1 and x < Grid.SIZE:
			var c := Vector2i(x, y)
			if c != p["cell"]:
				cells.append(c)
			x = row.find(Grid.RIO, x + 1)
	return cells


## Invasor terrestre em qualquer rio (sujo ou não) leva P; na ordem da lista. Drone: nada.
static func act_galafuz(st: ResolveState, p: Dictionary, _cells: Array) -> void:
	var pw := st.power_of("galafuz")
	for e in st.enemies:
		if not e["alive"] or Enemies.row_of(e)["flying"]:
			continue
		var pos: Vector2i = e["pos"]
		if pos != p["cell"] and Grid.tile(st.level, pos) == Grid.RIO:
			st.damage(e, pw, "hit", "galafuz")


## Contrato max_dmg_<id> (cabeçalho): P no terrestre, 0 no drone. Prova: um laço pela lista de
## invasores, ninguém se move, e cada terrestre em rio leva no máximo um damage(P).
static func max_dmg_galafuz(power: int, etype: String) -> int:
	return 0 if Enemies.ENEMIES[etype]["flying"] else power


# ---------------------------------------------------------------- Cuca (RULES 4.14)

const ZONE_RADIUS := 3  # Cuca e Caipora: Manhattan 1 a 3
## Invasores com regra especial: só eles viram sapo (4.14.2).
const FROG_TYPES := ["trator", "turista", "garimpeiro", "influencer", "drone"]


static func _manhattan(a: Vector2i, b: Vector2i) -> int:
	return absi(a.x - b.x) + absi(a.y - b.y)


## `a` vem antes de `b` em ordem de leitura.
static func _reads_before(a: Vector2i, b: Vector2i) -> bool:
	return a.y < b.y or (a.y == b.y and a.x < b.x)


## Zona da Cuca: só mapa e casa (4.14.11).
static func reach_cuca(level: Dictionary, _occ, p: Dictionary) -> Array:
	return _manhattan_zone(level, p["cell"], ZONE_RADIUS)


## Alvo (4.14.2): o especial vivo que ainda não é sapo, mais perto (≤ 3; empate: leitura), ou {}.
static func cuca_pick(st: ResolveState, cell: Vector2i) -> Dictionary:
	var best := {}
	var best_d := ZONE_RADIUS + 1
	for e in st.enemies:
		if not e["alive"] or e.has("frog") or not e["type"] in FROG_TYPES:
			continue
		var d := _manhattan(e["pos"], cell)
		if d < best_d or (d == best_d and not best.is_empty() and _reads_before(e["pos"], best["pos"])):
			best = e
			best_d = d
	return best


## Vira sapo (4.14.4 e 4.14.5): sem dano e sem mover ninguém.
static func act_cuca(st: ResolveState, p: Dictionary, _cells: Array) -> void:
	var e := cuca_pick(st, p["cell"])
	if e.is_empty():
		return
	e["frog"] = true
	st.emit("frog", {"id": e["id"], "pos": e["pos"], "cell": p["cell"]})
	if e["type"] == "influencer":
		st.drop_shields(e)


## Contrato touch_<id>: a casa do alvo (mesma escolha de act_cuca), ou nada.
static func touch_cuca(st: ResolveState, p: Dictionary) -> Array:
	var e := cuca_pick(st, p["cell"])
	return [] if e.is_empty() else [e["pos"]]


## Contrato max_dmg_<id>: o feitiço nunca fere. Quem vira sapo muda o teto dos OUTROS guardiões:
## quem cuida disso é Rules._fill_caps (pior caso entre o tipo e o terrestre comum).
static func max_dmg_cuca(_power: int, _etype: String) -> int:
	return 0


## Contrato never_clears_<id>: sem dano e sem mover, quem estava vivo continua vivo.
static func never_clears_cuca() -> bool:
	return true


# ---------------------------------------------------------------- Caipora (RULES 4.15)

static func reach_caipora(level: Dictionary, _occ, p: Dictionary) -> Array:
	return _manhattan_zone(level, p["cell"], ZONE_RADIUS)


## Marcado (4.15.3): terrestre vivo sem marca, na zona, de maior vida; empate: distância, leitura.
static func caipora_pick(st: ResolveState, cell: Vector2i) -> Dictionary:
	var best := {}
	var best_d := 0
	for e in st.enemies:
		if not e["alive"] or e.has("mark") or Enemies.row_of(e)["flying"]:
			continue
		var d := _manhattan(e["pos"], cell)
		if d > ZONE_RADIUS:
			continue
		if best.is_empty() or e["hp"] > best["hp"] or (e["hp"] == best["hp"] and (d < best_d
				or (d == best_d and _reads_before(e["pos"], best["pos"])))):
			best = e
			best_d = d
	return best


## Só escreve a marca (casa, vida e escudo não mudam); não pergunta `occ`.
static func phase0_caipora(st: ResolveState, p: Dictionary) -> void:
	var e := caipora_pick(st, p["cell"])
	if e.is_empty():
		st.emit("mark", {"id": -1, "pos": p["cell"], "cell": p["cell"]})
		return
	e["mark"] = true
	st.emit("mark", {"id": e["id"], "pos": e["pos"], "cell": p["cell"]})


static func max_dmg_caipora(_power: int, _etype: String) -> int:
	return 0


# ---------------------------------------------------------------- Boi-bumbá (RULES 4.16)

static func diagonals(cell: Vector2i) -> Array:
	var out := []
	for d in [Vector2i(-1, -1), Vector2i(1, -1), Vector2i(-1, 1), Vector2i(1, 1)]:
		var c: Vector2i = cell + d
		if Grid.inside(c):
			out.append(c)
	return out


## As diagonais onde pode haver guardião (nem Pedra nem Trilha), em ordem de leitura (4.16.11).
static func reach_boi_bumba(level: Dictionary, _occ, p: Dictionary) -> Array:
	return diagonals(p["cell"]).filter(func(c: Vector2i) -> bool:
		return not Grid.tile(level, c) in [Grid.PEDRA, Grid.TRILHA])


## Abre a roda: quem agir de uma dessas casas bate 1 a mais (4.16.4; Rules._act_with). Não altera
## invasor e não pergunta `occ`; os pares só entram no evento.
static func phase0_boi_bumba(st: ResolveState, p: Dictionary) -> void:
	var diag := diagonals(p["cell"])
	for c in diag:
		st.dance[c] = true
	if st.record_events:
		st.emit("dance", {"cell": p["cell"], "cells": st.acting_cells(diag)})


static func max_dmg_boi_bumba(_power: int, _etype: String) -> int:
	return 0
