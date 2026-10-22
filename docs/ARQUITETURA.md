# Arquitetura do motor de regras (alvo do P02)

Meta: motor por dados para 12+ guardiões **sem mudar resultado** (goldens e `validate`/`margin` idênticos).

## 1. Arquivos e dependências (seta = quem faz `preload` de quem)
```
scripts/data/{guardians,enemies,terrain}.gd   só const, nenhuma lógica
  <- scripts/rules/grid.gd     SIZE, DIRS, DIAGS, ORTHO, MATA/RIO/PEDRA/TRILHA, inside(), tile()
  <- scripts/rules/state.gd    class_name ResolveState
  <- scripts/rules/actions.gd  reach_<id>, act_<id>, phase0_<id>
  <- scripts/rules.gd          fachada  <- main.gd, board.gd, tools/, tests/
```
Nada abaixo da fachada faz preload de `rules.gd` (evita ciclo); a fachada usa `const State
= preload(...)` (não redeclarar `ResolveState`). Tudo puro: sem `randi`, `Time`, Node, cena.

## 2. Tabelas (`scripts/data/*.gd`)
`GUARDIANS[id] = {name, article ("o"|"a"), order, aquatic, directional, passive, letter,
color, shout, enabled}`; `order` = coluna "Ordem" da RULES 3.2 (Curupira = 0, mostra "P").
Formato abaixo: `id order letra [flags]`; A = aquático, D = direcional, P = passivo.
- `enabled: true`: `caramelo 2 C [D]`, `saci 5 S`, `iara 9 I [A]`.
- `enabled: false`: `curupira 0 CU [D,P]`, `mula 1 MU [D]`, `cobra 3 CO [A]`, `boto 4 BO`,
  `batatao 6 BA [D]`, `boitata 7 BT`, `galafuz 8 GA [A]`, `lobisomem 10 LO`, `mae_de_ouro 11 MO`.

`ENEMIES[id] = {name, hp, slides, immovable, flying, letter, color, enabled}`: com `enabled`
lenhador 1 L, grileiro 2 G, turista 2 T (slides), trator 3 TR (immovable); com
`enabled: false` garimpeiro 2 GA, drone 1 DR (flying), influencer 1 IN.

`TERRAIN[símbolo] = {name, land_guardian, water_guardian, enemy, color, deny}`: `.` Mata
(terrestre); `~` Rio (aquático; `deny` "Só a Iara fica no rio."); `#` Pedra (ninguém; `deny`
"Pedra não dá para ocupar."); `=` Trilha (só invasor; `deny` "Trilha não dá para ocupar.",
texto a confirmar no P05). Cores/letras de hoje vêm de `board.gd`; as novas são provisórias.

## 3. `ResolveState` (`scripts/rules/state.gd`, RefCounted)
```gdscript
var level: Dictionary; var placements: Array; var power     # int | Dictionary
var enemies: Array    # [{id, type, pos: Vector2i, hp, alive}], mesmo formato de hoje
var occ = {}          # Vector2i -> true (guardiões); no solucionador, OccView (P04): só occ.has(c)
var pegadas := {}; var fogo := {}; var sujo := {}; var escudos := {}  # escudos: id -> int
var period := "dia"; var events := []; var combo := 0
func _init(level: Dictionary, placements: Array, power) -> void
func power_of(gid: String) -> int          # int vale para todos; Dictionary: .get(gid, 1)
func enemy_at(c: Vector2i) -> Dictionary   # só vivos; {} se vazio
func is_free(c: Vector2i) -> bool          # dentro, não pedra, sem guardião, sem invasor vivo
func emit(kind: String, data: Dictionary) -> void
func damage(e: Dictionary, dmg: int, kind: String, source: String) -> void
func move(e: Dictionary, dir: Vector2i, kind := "move") -> void
```
- `damage`: escudo absorve 1 (`shield_block`); `hp -= dmg`; evento `kind` com `id, dmg,
  hp: max(hp, 0), pos` (+ `source` só em `hit`, RULES 8); `combo += 1` (hoje todo dano
  soma 1: manter); se `hp <= 0`: `alive = false` + `defeat`.
- `move` (RULES 3.4, nesta ordem): immovable -> `firm` (flying: nada); bloqueado -> `bump` 1;
  pegada -> `tonto` 1; `move`/`pull`; fogo -> `burn` 1 (morreu: para); rio -> `splash`
  (garimpeiro suja) e para; `slides` -> repete. Pegada/fogo/sujo/escudo: inertes se vazios.

## 4. Ações (`scripts/rules/actions.gd`) e despacho
```gdscript
static func reach_<id>(level: Dictionary, occ, p: Dictionary) -> Array  # occ: Dictionary ou OccView
static func act_<id>(st: ResolveState, p: Dictionary, cells: Array) -> void
static func phase0_<id>(st: ResolveState, p: Dictionary) -> void        # Curupira
static func phase0_enemy_<id>(st: ResolveState, e: Dictionary) -> void  # garimpeiro, influencer
static func idle_<id>(level: Dictionary, enemy_cells: Dictionary, p: Dictionary) -> bool  # opcional (P04)
```
Contrato do solucionador (P04): ações e alcances só veem outros guardiões por `occ.has(c)`
(nunca `st.placements` nem o `dir` de outro); `idle_<id>` = true só se a ação com certeza não
faz nada com os invasores em `enemy_cells` (prova ao lado da ação; `tests/test_solver.gd`).
Batatão (P07): depois do ricochete a bola pergunta `occ.has` fora da linha/coluna dele, onde
um guardião posicionado depois pode cair: aí `_search_inc` refaz as ações com `_replay`
(caminho (b), que deixa de ser só teórico; atualizar o comentário "Hoje isso não acontece").
`idle_batatao` = caminho com `occ` vazio sem casa de início de invasor (com guardiões o
caminho é prefixo dele: guardião só encerra, nunca causa giro).
`act` recebe `cells` pronto (o `reach` roda uma vez por guardião, como hoje). A ordem das
casas é contrato: Caramelo perto->longe (a ação itera de trás para frente); Saci na ordem
de `DIAGS`, k = 1, 2; Iara: rios em ordem de leitura, depois vizinhos `ORTHO`; Iara itera
invasores por `id`. Despacho montado uma vez em `rules.gd` (testado no Godot 4.7.2):
`static var _act := {}` (id -> `Callable(Actions, "act_" + id)`, só ids `enabled` que têm o
método), `_reach` idem, `_order: Array` (ids `enabled` não passivos, por `order`). Nomes dos
métodos: `var s: Script = Actions; s.get_script_method_list()`.

## 5. Fachada `scripts/rules.gd` (assinaturas de hoje; `power` vira Variant)
```gdscript
const SIZE/DIRS/DIAGS/ORTHO/MATA/RIO/PEDRA = Grid.*      # board.gd não muda
static func inside(p) -> bool;  static func tile(level, p) -> String
static func order_index(gtype: String) -> int            # GUARDIANS[g].order; -1 se não existe
static func relative_order(hand: Array, gtype: String) -> String   # "P", "1", "2"... (novo)
static func enemy_start_cells(level) -> Dictionary;  static func new_enemies(level) -> Array
static func placement_error(level, placements: Array, gtype: String, cell: Vector2i, ignore_index := -1) -> String
static func reach_cells(level: Dictionary, placements: Array, p: Dictionary) -> Array
static func resolve(level: Dictionary, placements: Array, power) -> Dictionary  # {win, events, combo, enemies}
static func stars(win: bool, power, used: int, par: int) -> int  # Dictionary: algum > 1 -> 1★
static func solve(level: Dictionary, power = 1, max_size := 99, limit := 0) -> Dictionary  # {par, count, example, by_size, complete} (P04)
static func solutions(level: Dictionary, power = 1) -> Array  # todas as soluções com a mão inteira (P04)
```
`placement_error` mantém ordem e textos exatos: fora do mapa -> `deny` do terreno onde
ninguém fica -> invasor -> aquático fora do rio (artigo + nome: "A Iara só fica no rio.")
-> terrestre no rio (`deny` do `~`) -> linha/coluna. `resolve`: `State.new` -> fase 0
(vazia hoje) -> `for gid in _order: for p in placements: if p.type == gid` ->
`emit("act", {guardian, cell, cells})` -> `_act[gid].call(st, p, cells)`, dano com
`st.power_of(gid)`. **Não** ordenar `placements` com `sort_custom` (não é estável).
`ORDER` e `ENEMY_HP` saem (nenhum uso fora de `rules.gd`).
**Interface**: `main.gd`/`board.gd` leem `name`, `article` ("posicionado/a"), `shout`,
`letter`, `color` das tabelas (somem `GUARD_NAME`, `PLACED_WORD`, `GUARD_*`, `ENEMY_*`);
seta quando `directional`; número = `Rules.relative_order(level.hand, id)`.

## 6. Migração (cada passo: `test` verde, `git diff --exit-code tests/golden/`, mesmo `validate`)
0. **Linha de base**: saída e tempo de `validate` e `margin` em `reports/p02_base/` (comparar a cada passo).
1. **Golden por replay** (pendência (b) do STATUS; JSON intocado). Em `make_golden.gd`:
   `static func entry(lv, id, placements, power) -> Dictionary` (o `resolve` + serialização
   de hoje); `build()` = `solve` + `entry` (só para regenerar, com registro em DECISOES);
   `static func replay(golden: Array) -> Array` acha a fase pelo `id` (`proto-NN` -> índice
   NN-1), converte `x, y, dir, power` com `int()` (JSON dá float) e chama `entry`.
   `test_golden` compara `replay(esperado)` com `esperado` pelo mesmo `_diff`. Fazer **antes**
   de mexer no motor: diff vazio. Uma linha em `docs/DECISOES.md` registra a troca.
2. **Tabelas**: `data/*.gd` + `tests/test_dados.gd` (campos obrigatórios, `order` e letras
   únicas); ninguém as usa ainda.
3. **grid.gd**: constantes, `inside`, `tile`; a fachada reexporta.
4. **Leituras simples**: `new_enemies` usa `ENEMIES.hp`; `order_index` usa `order`; `_order`
   substitui `ORDER`; criar `relative_order` e usar em `main.gd:284` e `board.gd:219`.
5. **`placement_error` por tabela** (terreno + `aquatic`), textos idênticos.
6. **ResolveState**: `resolve` cria o estado; `_damage`/`_push`/`_free`/`_enemy_at` viram
   `damage`/`move`/`is_free`/`enemy_at`. O `match` ainda fica em `rules.gd`.
7. **actions.gd + despacho**: mover cada ramo do `match` (de `reach_cells` e de `resolve`)
   para `reach_<id>`/`act_<id>`, um guardião por vez, `test` após cada um. No fim,
   `grep -n "match" scripts/rules.gd scripts/rules/` não acha `match` de tipo.
8. **Poder Dictionary**: `power_of`, `stars`, `solve`; `test_dados`: Dictionary uniforme = int;
   um guardião em Poder 2 muda só o dano dele; todo `enabled` tem `act_` ou `phase0_`.
9. **Interface por tabela** (fim da seção 5) + `playtest all reports/shots`, olhar capturas.
10. **Fechamento**: `check_all.sh` = `GATE: OK`; tempos vs. passo 0 (pior que 2x: anotar p/ P04).

Riscos: `class_name` novo exige `godot.sh import` antes do `test`; guardião repetido segue a
ordem de `placements`; `relative_order` muda o número em mãos sem Caramelo (RULES 3.2).

## Pendências para P09–P11
- act_iara/act_drone/rio sujo: a Iara ainda não distingue rio sujo; o Caçador de Drone (voa, só Saci/Batatão o ferem) não tem filtro de dano em `act_*`.
- Texto de recusa do rio (placement_error) ainda fixo; mover para a tabela de terreno/guardião.
