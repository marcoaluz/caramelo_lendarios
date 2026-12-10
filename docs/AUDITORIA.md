# Auditoria das fases — comando `audit` (P32)

2026-12-10 · `designer-regras` · Origem: `docs/PLANO_EVOLUCAO.md` §1.2–1.5, §5.1 e §6 (Etapa 1,
item 2). Porte de `reports/auditoria/metricas.gd` e `equipes.gd` para `tools/audit_levels.gd`.

O `audit` **mede**, nunca reprova: sai com 0 mesmo com avisos e **não entra no gate**
(`tools/check_all.sh` não o chama). Não muda regra, fase, solucionador nem validador. Mesma
entrada (fases + bloco de tipos da §7 + versão do Godot) = mesmos arquivos, byte a byte.

---

## 1. Uso e saída

```
bash tools/godot.sh audit [filtro] [--equipes]
```

| Filtro | Fases |
| --- | --- |
| (nenhum) ou `all` | as 70 (§2) |
| `cap0`, `cap1`, `cap2`, `cap3` | só as do capítulo |
| id de fase (`c1-12`, `p07`) | só essa |
| qualquer outra coisa | erro de uso: mensagem `ERRO: filtro desconhecido '<x>' (use all, cap0..cap3 ou um id).`, sai com **2**, não grava nada |

Argumento desconhecido (que não seja o filtro nem `--equipes`): mesma regra, mensagem
`ERRO: argumento desconhecido '<x>'.`, sai com 2. Mais de um filtro: o mesmo erro no segundo.

Arquivos, em `res://reports/auditoria/` (UTF-8 sem BOM, fim de linha `\n`, termina com `\n`):

| Situação | CSV | Resumo | Equipes (só com `--equipes`) |
| --- | --- | --- | --- |
| sem filtro / `all` | `audit.csv` | `audit_resumo.txt` | `audit_equipes.csv` |
| com filtro `<f>` | `audit_<f>.csv` | `audit_<f>_resumo.txt` | `audit_<f>_equipes.csv` |

Códigos de saída: **0** gravou (com ou sem avisos); **1** erro de leitura (fase com erro de
esquema, `docs/AUDITORIA.md` ausente, bloco de tipos inválido, falha ao gravar); **2** erro de
uso. Com 1 ou 2, nada é gravado (tudo é calculado antes de abrir o primeiro arquivo).

Saída no terminal: livre (uma linha por fase e uma final `AUDIT: <n> fases, <k> com aviso.`).
Nada de tempo, data ou caminho absoluto **dentro dos arquivos**.

## 2. Fases e ordem das linhas

- Lista completa = as fases de `res://data/levels/cap0_prototipo`, `cap1_mata`, `cap2_rio`,
  `cap3_interior`, **nesta ordem**, cada pasta na ordem de `LevelLoader.load_chapter`.
  Independe de `launch_chapters`, do Treino (P32b) e de `GAME_CHAPTERS`. Sandbox e pastas `_`
  ficam fora.
- `capitulo` = o `N` do nome da pasta `capN_…`; `numero` = posição 1-based na pasta.
- **Índice global** = posição 0-based na lista completa (p01 = 0, c1-01 = 10, c1-12 = 21,
  c3-20 = 69). Ele alimenta a semente da gulosa sorteada (4.5), então **o filtro não muda
  nenhum valor**: a linha de uma fase é idêntica com ou sem filtro.
- Linhas do CSV: as fases do filtro na ordem da lista completa. Listas de ids no resumo, também.

## 3. Termos comuns

- **Mão em ordem de ação**: `hand` ordenada por `Rules.order_index` (Curupira = 0), estável
  (tipos repetidos mantêm a ordem do JSON). Nenhuma das 70 fases repete tipo.
- **Opções de um guardião `g`**: casas `c` em ordem de leitura (y, depois x) com
  `Rules.placement_error(lv, [], g, c) == ""`; para cada casa, direções 0..3 se `g` é
  direcional, senão só 0. O ET (`targeted`) não aparece na campanha e não é auditado.
- **Solo** de uma opção = `Rules.resolve(lv, [{"type": g, "cell": c, "dir": d}], 1)`.
- **Vida tirada** de um invasor numa resolução = `hp_inicial − max(hp_final, 0)`, com
  `hp_inicial` = vida da tabela de invasores (escudo não é vida).
- **Lista de soluções** = `Rules.solutions(lv, 1)` (mão inteira, Poder 1), na ordem que ela
  devolve. "Primeira" = índice 0.
- **Formato de solução**: posicionamentos ordenados por (`order_index`, y, x), cada um
  `tipo(x,y)` mais, se direcional, o caractere `"^>v<"[dir]`; separados por um espaço.
  Ex.: `caramelo(3,0)v iara(4,2)` (igual ao `ex=` do `validate`).
- **Invasor no texto**: `tipo (x,y)` com a casa **inicial** do JSON. Ex.: `grileiro (3,1)`.

## 4. Métricas

### 4.1 Posicionamentos
Número de maneiras de pôr **todos** os guardiões da mão: uma opção (3) por guardião, na mão em
ordem de ação, sem repetir linha nem coluna (logo, sem repetir casa). Conta sequência
ordenada (tipo repetido contaria duas vezes, como `_count_placements` do script antigo).
Não depende de vencer. Ex.: c1-01 = 34 casas × 4 direções = **136**.

### 4.2 Soluções e conjuntos de casas
- `solucoes` = tamanho da lista de soluções. Em toda fase com `par` = tamanho da mão (as 70
  hoje) é igual a `meta.solutions_nv1` (= `Rules.solve(lv, 1)["count"]`).
- `conjuntos_de_casas` = nº de conjuntos distintos de pares (tipo, casa) entre as soluções
  (ignora a direção; mostra soluções que só diferem pela direção).

### 4.3 Chute
- `chute_pct` = `100 × solucoes / posicionamentos`, escrito com `"%.4f"`; `posicionamentos = 0`
  → `0.0000`.
- `um_em` = `(posicionamentos + floor(solucoes / 2)) / solucoes` em divisão inteira
  (arredonda meio para cima); `solucoes = 0` → `0`.
- Comparação do aviso (4.10) só com inteiros: chute ≥ 1 % ⇔ `100 × solucoes ≥ posicionamentos`.

### 4.4 Soma ("nenhuma ação muda o que a outra faz")
Uma solução é **soma** se ela vence **só somando o que cada guardião faria sozinho**: para
todo invasor `e`, `Σ_g vida_tirada_solo(g)[e] ≥ hp_inicial[e]`, com o solo de cada
posicionamento da solução (3). Ou seja: nenhuma vitória ali precisa de uma ação mudar outra.

Por fase (só mão ≥ 2 e `solucoes ≥ 1`):
- `soma_sols` = nº de soluções soma; `soma` = `sim` (todas), `parcial` (algumas), `não` (nenhuma).
- Mão de 1 ou sem solução: `soma_sols` e `soma` = `-` (não há "outra ação").
- `soma_exemplo` = a primeira solução soma, no formato (3); vazio se nenhuma.

Leituras que ficam assim de propósito (mesma definição do script antigo, que gerou a PLANO):
escudo quebrado por um e golpe de outro **não** é soma (cada solo gasta o escudo de novo);
"finalizar" da Mãe-de-Ouro não é soma; empurrão inútil (p08, c1-12) é soma.

### 4.5 Gulosa
"O golpe mais forte de cada um, isolado, resolve?" Guardiões na mão em ordem de ação; para cada
um, entre as opções (3) cuja casa não repete linha nem coluna das já escolhidas:
- **A** (total): valor = `Σ_e vida_tirada_solo[e]`.
- **B** (marginal): valor = `Σ_e min(falta[e], vida_tirada_solo[e])`; `falta` começa em
  `hp_inicial` e, depois de cada escolha, `falta[e] = max(0, falta[e] − vida_tirada_solo[e])`
  (contas só com os solos, nunca com a resolução conjunta).
- Escolhe o maior valor. **Empate: a primeira opção** na ordem (3) (leitura, direção 0..3).
  Nenhuma opção livre → a gulosa falha (não vence).
- `gulosa_a` / `gulosa_b` = `sim` se `Rules.resolve(lv, escolhas, 1)["win"]`, senão `não`.

**Gulosa sorteada** (`gulosa_a_pct`, `gulosa_b_pct`): o mesmo, mas o empate é sorteado com
gerador **de semente fixa** (pseudoaleatório reproduzível; nada disso entra em
`scripts/rules*.gd`):
- `rng = RandomNumberGenerator.new()`; `rng.seed = 424200 + 2 × índice_global + (0 para A, 1
  para B)`; sem `randomize()`; nada mais mexe no `state`.
- 3000 rodadas por variante. Em **todo** passo com lista de empatados não vazia (na ordem
  (3)), escolhe `empatados[rng.randi() % empatados.size()]` (sorteia mesmo com 1 empatado).
  Lista vazia: a rodada perde e passa à seguinte (sem chamar `randi`).
- `pct = 100 × vitórias / 3000`, escrito com `"%.1f"`. Pode guardar o resultado de cada
  posicionamento já resolvido (não muda o sorteio).
- É o algoritmo do script antigo, com o mesmo índice: os números antigos se repetem
  (c1-12: A `0.0`, B `56.5`).

### 4.6 O empurrão do Caramelo muda o resultado de outro guardião
Só em fase com Caramelo na mão, mão ≥ 2 e `solucoes ≥ 1`; senão as três colunas = `-`.

Para cada solução `S`:
1. `R` = `Rules.resolve(lv, S, 1)`.
2. `R'` = a mesma resolução com o **latido sem empurrão**: igual à RULES 4.1 (mesma linha, mesmos
   alvos, do mais distante ao mais próximo, drone ignorado, cada alvo leva `P` com `hit`
   `source: "caramelo"`), mas **sem o passo do empurrão** (sem `move`, `firm`, Bateu, Tonto,
   Queimou, `splash`, `dirty` vindos do latido). A ferramenta troca `Rules._act["caramelo"]`
   pela cópia sem empurrão só durante essa chamada e **devolve o original logo depois**;
   `scripts/rules*.gd` não muda.
3. **Livro de vida tirada por guardião** de uma resolução, por tipo de guardião e por invasor
   (`id`): percorra `events` em ordem guardando a vida atual de cada invasor (começa em
   `hp_inicial`). Um evento `act` abre o **trecho** do `guardian` dele (até o próximo `act`).
   Cada evento de dano (`hit`, `drown`, `bump`, `tonto`, `burn`) tira
   `vida_atual[id] − ev.hp` e atualiza `vida_atual[id] = ev.hp`; esse valor vai para:
   - `tonto` → **`curupira`** (a pegada é dele);
   - `burn` → **`mula`** (o fogo é dela);
   - qualquer outro → o guardião do trecho em que o evento está.
   `shield_block` não tira vida. (Dano antes do 1º `act` não existe na v1; se existir, ignore.)
4. O empurrão **muda o resultado de outro guardião** em `S` se, para algum tipo `g ≠ caramelo`
   e algum invasor `e`, `livro_R[g][e] > livro_R'[g][e]` (o outro tira **mais** vida com o
   empurrão do que sem ele).

Por que "mais" e não "diferente": empurrão que só rouba o alvo de outro (Bateu derruba quem o
Saci acertaria) não prepara jogada nenhuma e não conta (caso 9.F6). Por que Tonto e Queimou vão
para o Curupira e a Mula: é o empurrão levando o invasor até a casa que outro guardião preparou
(c1-08, c3-07). **Bateu nunca conta para outro guardião** (pedra, borda, invasor ou guardião como
parede é o próprio latido).

Por fase:
- `empurrao_muda_sols` = nº de soluções em que muda; `empurrao_muda` = `sim` (todas),
  `parcial` (algumas), `não` (nenhuma).
- `empurrao_exemplo` = na **primeira** solução em que muda: `<solução> | <guardião>: <invasor>`.
  `<guardião>` = o primeiro tipo `g ≠ caramelo` com aumento, por `order_index` (Curupira = 0
  vem primeiro); `<invasor>` = entre os invasores em que esse `g` aumentou, o primeiro por
  **ordem de leitura da casa inicial** (y, depois x), empate na mesma casa pelo menor `id`.
  Vazio se nenhuma solução muda.
  Ex. (p07): `caramelo(3,0)v iara(4,2) | iara: grileiro (3,1)`.

### 4.7 Empurrão necessário
`empurrao_necessario_sols` = nº de soluções com `R'.win == false` (a solução perde sem o
empurrão). Mesmo filtro de fase da 4.6 (senão `-`). É o `sols_que_exigem_empurrao` antigo.

### 4.8 Eventos
`ev_<kind>` = nº de soluções cuja lista `R.events` tem ao menos um evento daquele `kind`, para
os 16 kinds, nesta ordem: `bump`, `tonto`, `burn`, `splash`, `move`, `pull`, `charm`, `drown`,
`firm`, `shield_block`, `shield_lost`, `ricochet`, `blaze`, `fire_trail`, `dirty`, `gold`.

### 4.9 Repete
`repete` = ids das **outras** fases da lista completa (não só do filtro) com a mesma mão em ordem
de ação e o mesmo multiconjunto de tipos de invasor; separados por espaço, na ordem global;
vazio se nenhuma. Ex.: p05 ↔ c1-05, p02 ↔ c1-02, p01 ↔ c1-01, p06 ↔ c2-01.

### 4.10 Avisos (nunca reprovação)
Na coluna `avisos`, nesta ordem, separados por `; ` (vazio se nenhum):
1. `sem solução` — `solucoes = 0` (qualquer fase).
2. `par diferente da mão` — `par ≠ tam_mao` (qualquer fase; as métricas por solução seguem
   calculadas sobre a mão inteira).
3. `soma` — fase **não tutorial**, `soma` ∈ {`sim`, `parcial`} e `tipo ≠ R` (limite do plano:
   "sem soma fora de rápida declarada").
4. `chute` — fase **não tutorial**, `solucoes ≥ 1` e `100 × solucoes ≥ posicionamentos`
   (limite do plano: chute ≥ 1 %).

Tutoriais nunca recebem os avisos 3 e 4. Gulosa e empurrão não geram aviso (a meta do empurrão,
≥ 75 %, é do conjunto e aparece no resumo).

## 5. CSV

Delimitador `,`. Campo com `,`, `"` ou `\n` vai entre aspas duplas, com `"` interna dobrada
(a regra de `FileAccess.store_csv_line`). Booleanos `sim`/`não`. Inteiros sem zero à esquerda.
Primeira linha = cabeçalho exato:

```
id,capitulo,numero,nome,tutorial,tipo,periodo,mao,tam_mao,par,invasores,n_invasores,vida_total,posicionamentos,solucoes,conjuntos_de_casas,chute_pct,um_em,soma_sols,soma,soma_exemplo,gulosa_a,gulosa_b,gulosa_a_pct,gulosa_b_pct,caramelo_na_mao,empurrao_muda_sols,empurrao_muda,empurrao_exemplo,empurrao_necessario_sols,ev_bump,ev_tonto,ev_burn,ev_splash,ev_move,ev_pull,ev_charm,ev_drown,ev_firm,ev_shield_block,ev_shield_lost,ev_ricochet,ev_blaze,ev_fire_trail,ev_dirty,ev_gold,repete,avisos
```

| Coluna | Valor |
| --- | --- |
| `tipo` | `D`, `R`, `E`, `X` ou `-` (§7) |
| `periodo` | `dia` ou `noite` |
| `mao` | tipos na ordem de ação, separados por espaço |
| `invasores` | `tipo:n` em ordem alfabética do id do tipo, separados por espaço (`lenhador:2 trator:1`) |
| `vida_total` | soma de `hp_inicial` |
| as de 4.1–4.10 | como definido lá |

Fase com `solucoes = 0`: `soma*`, `empurrao*` = `-`; gulosas calculadas normalmente.

## 6. Resumo (`audit_resumo.txt`)

Modelo exato (`<ids>` = ids separados por espaço na ordem global, ou `-` se nenhum):

```
Caramelo e os Lendários · audit
formato: 1
filtro: <todas | cap1 | c1-12 …>
fases: <n> (tutoriais: <t>)
aviso soma: <k> (<ids>)
aviso chute: <k> (<ids>)
soma: sim <a>, parcial <b>, não <c> (mão >= 2, não tutorial)
empurrão muda outro guardião: sim <a>, parcial <b>, não <c> (<p> sim; meta 75%)
empurrão parcial: <ids>
empurrão não: <ids>
gulosa vence: A <a>, B <b> (de <m> não tutoriais)
capítulo <N>: fases <n>, soluções (mediana) <x>, chute (mediana) <y>%, aviso soma <s>, aviso chute <c>, empurrão sim <e> de <f>
fim
```

- `filtro`: `todas` sem filtro ou com `all`; senão o filtro como digitado.
- Linha `soma`: fases não tutoriais com mão ≥ 2 e `solucoes ≥ 1`.
- Linhas do empurrão: fases **não tutoriais** em que a 4.6 se aplica. `<p>` =
  `floor(100 × sim / (sim + parcial + não))` seguido de `%`; `-` se o total é 0.
- `gulosa vence`: `<m>` = fases não tutoriais com `solucoes ≥ 1`; `<a>`/`<b>` = quantas delas
  têm `gulosa_a`/`gulosa_b` = `sim`.
- Uma linha `capítulo` por capítulo presente no filtro, em ordem crescente. Medianas sobre
  **todas** as fases do capítulo no filtro (tutoriais inclusive): ordena; ímpar = a do meio; par =
  média das duas do meio. Soluções com `"%.1f"`, chute com `"%.4f"`. `<s>`/`<c>` = fases com o
  aviso; `<e> de <f>` = como na linha do empurrão, só no capítulo.
- Com `--equipes`, antes de `fim`, uma linha
  `equipes: <fases> fases, <execuções> equipes, <estouradas> estouradas`.

## 7. Tipos declarados

Fonte do `tipo` (D descoberta, R rápida, E estratégica, X desafio; `-` = não declarado), copiada
da PLANO §5.1. Quem refaz uma fase atualiza a linha dela aqui. A ferramenta lê **este arquivo**
(`res://docs/AUDITORIA.md`): as linhas entre a linha exata ` ```tipos ` e a próxima ` ``` `; cada
linha não vazia = `<id> <tipo>` separados por espaço. Linha com outro formato, tipo fora de
`D R E X -` ou id repetido = erro de leitura (sai 1). Fase fora do bloco = `-`.

```tipos
p01 D
p02 D
p03 D
p04 D
p05 E
p06 D
p07 D
p08 D
p09 E
p10 R
c1-01 D
c1-02 D
c1-03 R
c1-04 D
c1-05 R
c1-06 E
c1-07 D
c1-08 E
c1-09 X
c1-10 D
c1-11 E
c1-12 -
c1-13 D
c1-14 E
c1-15 -
c1-16 X
c1-17 -
c1-18 E
c1-19 X
c1-20 -
c2-01 D
c2-02 R
c2-03 E
c2-04 D
c2-05 D
c2-06 R
c2-07 R
c2-08 D
c2-09 E
c2-10 E
c2-11 D
c2-12 D
c2-13 E
c2-14 D
c2-15 E
c2-16 E
c2-17 E
c2-18 X
c2-19 X
c2-20 X
c3-01 D
c3-02 R
c3-03 -
c3-04 R
c3-05 D
c3-06 E
c3-07 E
c3-08 X
c3-09 D
c3-10 E
c3-11 E
c3-12 D
c3-13 E
c3-14 R
c3-15 X
c3-16 E
c3-17 R
c3-18 E
c3-19 X
c3-20 X
```

## 8. Equipes (`--equipes`, lento)

Porte de `equipes.gd`, sem tempo e sem arquivo parcial (`equipes.jsonl` deixa de existir).
- Fases do filtro com mão de 2 ou 3, na ordem global.
- `OUTROS` = `curupira, mula, cobra, boto, saci, batatao, boitata, galafuz, iara, lobisomem,
  mae_de_ouro` (os 11 da campanha além do Caramelo, em ordem de ação; sem ET).
- Equipes: mão 2 → `[caramelo, o]` para cada `o` de `OUTROS`; mão 3 → `[caramelo, o_i, o_j]`,
  `i < j`, na ordem de `OUTROS`.
- Cada equipe: cópia profunda da fase com `hand` = equipe;
  `r = Rules._solve(copia, 1, 99, 1, Rules.SEARCH_FAST, 3000000, true)`. Resolve =
  `r.par ≠ -1`; estourou = `r.over_cap` e não resolve; com menos = resolve e `r.par <` tamanho.
- Colunas: `id,tam,mao_original,equipes_testadas,resolvem,alternativas,com_menos_guardioes,estouradas,original_tem_caramelo,lista`.
  `mao_original` em ordem de ação; `alternativas` = `resolvem` menos 1 se a mão original
  (ordenada) é uma das equipes e resolve; `lista` = equipes que resolvem, cada uma com os tipos
  unidos por `+`, separadas por espaço, na ordem testada.

## 9. API para os testes (`tools/audit_levels.gd`)

Funções estáticas (o `_initialize` do `extends SceneTree` só chama `run`):

| Assinatura | Devolve |
| --- | --- |
| `static func select_levels(filtro: String) -> Dictionary` | `{"ok": bool, "erro": String, "entries": Array}`; entry = `{"level", "index", "capitulo", "numero"}`; `"all"` e `""` = todas |
| `static func parse_tipos(md_text: String) -> Dictionary` | `{"ok": bool, "erro": String, "tipos": {id: tipo}}` |
| `static func count_placements(lv: Dictionary) -> int` | 4.1 |
| `static func is_soma(lv: Dictionary, solution: Array) -> bool` | 4.4, uma solução |
| `static func push_change(lv: Dictionary, solution: Array) -> String` | 4.6, uma solução: `""` ou `"<guardião>: <invasor>"` |
| `static func needs_push(lv: Dictionary, solution: Array) -> bool` | 4.7, uma solução |
| `static func resolve_without_push(lv: Dictionary, solution: Array) -> Dictionary` | `R'` da 4.6, no formato de `Rules.resolve`; devolve o latido original antes de retornar |
| `static func greedy(lv: Dictionary, marginal: bool) -> Array` | 4.5 determinística: posicionamentos, `[]` se falhou |
| `static func fmt_solution(solution: Array) -> String` | formato (3) |
| `static func audit_row(entry: Dictionary, all_entries: Array, tipos: Dictionary) -> Dictionary` | chaves = colunas do CSV, valores já em `String` |
| `static func csv_text(rows: Array) -> String` | cabeçalho + linhas, como o arquivo |
| `static func summary_text(rows: Array, filtro: String) -> String` | como o arquivo |
| `static func run(args: PackedStringArray, out_dir: String) -> int` | grava em `out_dir`, devolve o código de saída (§1) |

O comando chama `run(args, "res://reports/auditoria")`. Os testes passam um `out_dir` em
`user://`. `push_change`, `needs_push` e `resolve_without_push` deixam `Rules._act["caramelo"]` igual ao de antes.

## 10. Relação com o relatório antigo (para o STATUS do P32)

Mesmos valores, com nome ou formato novo: `posicionamentos`, `solucoes`, `conjuntos_de_casas`,
`chute_pct` (agora 4 casas), `um_em` (agora inteiro), `soma_sols` (= `sols_sem_interacao`),
`soma_exemplo` (formato do `validate`), `gulosa_*` (`sim`/`não`; pct com 1 casa),
`empurrao_necessario_sols`, `ev_*` (15 antigos). Novos: `tipo`, `soma`, `empurrao_muda*`,
`ev_gold`, `repete`, `avisos`. Saem: `solucoes_distintas` (sempre igual a `solucoes`),
`pct_sem_interacao`, `resolve_sem_empurrao` (substituído por 4.6), `metricas.json`,
`fases_fracas.txt` (os pontos viram os avisos), `quase_iguais.json` (pares geométricos; só a
parte "mesma mão e invasores" continua, como `repete`), `resumo_equipes.txt`. `pedidos.txt` não é
saída do audit e fica.

Conferência de porte com as fases de hoje (não é teste: as fases do lote A vão mudar):
`soma: sim 15, parcial 0, não 35`; `aviso soma: 13 (p08 c1-12 c1-15 c1-17 c1-20 c2-03 c2-05
c2-09 c2-10 c2-11 c2-12 c2-18 c3-03)`; `aviso chute: 11 (c1-03 c2-03 c2-05 c2-07 c2-10 c2-15
c2-17 c2-20 c3-04 c3-16 c3-17)`; `gulosa vence: A 18, B 19 (de 52 não tutoriais)`;
empurrão necessário em todas as soluções em 32 das 34 fases em que a 4.7 se aplica (as 6 fases
com Caramelo e mão 1 ficam `-`), em nenhuma em p08 e c1-12.

## 11. Casos de teste (≥ 8)

Fixtures sintéticas: `map` com 6 linhas, `period` `dia`, `tutorial` false, `par` = tamanho da
mão. Fases vivas que o lote A vai refazer (c1-12) entram por **cópia congelada** em
`tests/fixtures/audit/` (copiar o JSON de hoje, carregar pelo `LevelLoader` como as fases
normais, para ter `tutorial`, `period` etc. preenchidos), com `index` 21, `capitulo` 1, `numero` 12. p07,
p09, c1-14, c1-08, c3-04, c3-07, c1-01 e c1-04 são "manter" (PLANO §5.1), mas a cópia também
é recomendada.

**F3 — Tonto vai para o Curupira** (`hand` curupira, caramelo; grileiro em (1,2))
```
  x 012345
y0  ......
y1  P.....     P = pegada (fase 0)
y2  PG.C..     G = grileiro, C = Caramelo (3,2) olhando para a esquerda
y3  P.....
y4  U.....     U = Curupira (0,4) olhando para cima
y5  ......
```
Solução `curupira(0,4)^ caramelo(3,2)<`. Latido: G leva 1 (vida 1), empurrado para (0,2) com
pegada: Tonto 1, derrotado; vence. `push_change` = `curupira: grileiro (1,2)`; `is_soma` =
false (solo do Caramelo tira 1 de 2); `needs_push` = true.

**F4 — Queimou vai para a Mula** (`hand` mula, caramelo; grileiro em (1,2))
```
  x 012345
y0  F.....     F = fogo (Mula, ordem 1, linha vazia de invasores)
y1  F.....
y2  FG.C..     C = Caramelo (3,2) para a esquerda
y3  F.....
y4  F.....
y5  M.....     M = Mula (0,5) para cima
```
Solução `mula(0,5)^ caramelo(3,2)<`. G leva 1, entra em (0,2) com fogo: Queimou 1, derrotado.
`push_change` = `mula: grileiro (1,2)`; `is_soma` = false; `needs_push` = true.

**F5 — o empurrão leva para a trilha do Boitatá** (`hand` caramelo, boitata; grileiro em (2,2))
```
  x 012345
y0  ......
y1  ......
y2  ==G.C.     C = Caramelo (4,2) para a esquerda
y3  .B....     B = Boitatá (1,3): brasa em (1,2); F = {(0,2),(1,2)}
y4  ......
y5  ......
```
Solução `caramelo(4,2)< boitata(1,3)`. G leva 1, vai para (1,2) (trilha); Boitatá tira 1 (2 de
dano, vida 1). Sem empurrão G fica em (2,2) e o Boitatá tira 0. `push_change` =
`boitata: grileiro (2,2)`; `is_soma` = false; `needs_push` = true.

**F6 — roubar o alvo não conta** (`hand` caramelo, saci; grileiro em (2,0))
```
  x 012345
y0  ..G...
y1  ......
y2  S.....     S = Saci (0,2): diagonais (1,1),(2,0),(1,3),(2,4)
y3  ......
y4  ..C...     C = Caramelo (2,4) para cima
y5  ......
```
Solução `caramelo(2,4)^ saci(0,2)`. G leva 1 e é empurrado para fora: Bateu 1, derrotado; o
Saci não acerta ninguém. Sem empurrão o Saci tira 1. Livro do Saci: 0 com, 1 sem → **não
aumenta**: `push_change` = `""`; `is_soma` = true (solo do Caramelo: 1 + Bateu 1 = 2);
`needs_push` = false. `count_placements(F6)` = **3400** (4 × (10 × 25 + 25 × 24)).

| # | Entrada | Esperado |
| --- | --- | --- |
| 1 | `run(["cap0"], dirA)` e `run(["cap0"], dirB)` | código 0 nos dois; `audit_cap0.csv` e `audit_cap0_resumo.txt` com bytes idênticos em A e B |
| 2 | `audit_row` da cópia de c1-12 | `soma` = `sim`, `soma_sols` = `5`, `soma_exemplo` = `caramelo(2,3)^ saci(0,0) batatao(1,2)>`, `avisos` = `soma` |
| 3 | `audit_row` de p09 e de c1-14 | `soma` = `não`, `soma_sols` = `0` nas duas |
| 4 | `audit_row` de p07 | `empurrao_muda` = `sim`, `empurrao_muda_sols` = `1`, `empurrao_exemplo` = o texto (A) abaixo, `empurrao_necessario_sols` = `1`, `soma` = `não`, `avisos` vazio |
| 5 | `audit_row` da cópia de c1-12 | `empurrao_muda` = `não`, `empurrao_muda_sols` = `0`, `empurrao_exemplo` vazio, `empurrao_necessario_sols` = `0` |
| 6 | as 70 fases: `Rules.solutions(lv, 1).size()` pelo caminho do audit | igual a `meta.solutions_nv1` em todas |
| 7 | texto de `tools/check_all.sh` | não contém `audit` |
| 8 | `FileAccess.file_exists("res://reports/.gdignore")` | true |
| 9 | `select_levels("cap1")`; `select_levels("c1-12")`; `run(["cap9"], dir)`; `run(["x"], dir)` | 20 entries `c1-01`…`c1-20` em ordem, `capitulo` 1, `index` 10…29; 1 entry `index` 21; os dois `run` devolvem 2 e `dir` continua vazio |
| 10 | linha de c1-05 do `audit_cap1.csv` × a mesma linha do `audit.csv` (ou `audit_row` com a lista completa) | idênticas (o filtro não muda valores) |
| 11 | F3, F4, F5, F6 com `push_change`, `is_soma`, `needs_push` | como nos blocos acima |
| 12 | `count_placements`: c1-01 e F6 | 136 e 3400 |
| 13 | c1-12 (cópia), solução `caramelo(2,3)^ saci(0,0) batatao(1,2)>`: `R.events` × `R'.events` | `R'` = `R` sem os eventos `firm` (prova que a cópia sem empurrão tem o mesmo dano); depois da chamada, `Rules._act["caramelo"]` é o original e `Rules.resolve` de um golden dá o mesmo resultado |
| 14 | `audit_row` de c3-04 (tipo R, chute 3,2 %) e de c1-04 (tutorial, chute 5,9 %) | c3-04: `avisos` = `chute`, `soma` = `não`; c1-04: `avisos` vazio, `soma` = `-`, `empurrao_muda` = `-` |
| 15 | cópia de c1-12 com `tipos = {"c1-12": "R"}` | `avisos` vazio (rápida declarada não avisa soma) |
| 16 | `audit_row` de c1-08 e de c3-07 | `empurrao_muda` = `sim` nas duas (Tonto → Curupira; Queimou → Mula); a parte depois da barra do `empurrao_exemplo` começa com `curupira:` e com `mula:` |
| 17 | `parse_tipos`: este arquivo; texto com `c1-12 Z`; texto com `p01 D` duas vezes; texto sem bloco | ok com 70 tipos; os três últimos `ok = false` |
| 18 | cópia de c1-12: `gulosa_a`, `gulosa_b`, `gulosa_a_pct`, `gulosa_b_pct`, `chute_pct`, `um_em`, `posicionamentos` | `não`, `sim`, `0.0`, `56.5`, `0.0050`, `20141`, `100704` |
| 19 | `csv_text([])` e `csv_text` de 1 linha com `nome` = `Escorrega, turista` | só o cabeçalho + `\n`; o nome sai como `"Escorrega, turista"` |
| 20 | `summary_text([linha da cópia de c1-12], "c1-12")` | o bloco abaixo, byte a byte |
| 21 | `data/levels/**` antes e depois de `run(["cap1"], dir)` | bytes iguais (goldens e hash das fases intactos) |

Texto (A), caso 4:
```
caramelo(3,0)v iara(4,2) | iara: grileiro (3,1)
```

Caso 20:
```
Caramelo e os Lendários · audit
formato: 1
filtro: c1-12
fases: 1 (tutoriais: 0)
aviso soma: 1 (c1-12)
aviso chute: 0 (-)
soma: sim 1, parcial 0, não 0 (mão >= 2, não tutorial)
empurrão muda outro guardião: sim 0, parcial 0, não 1 (0% sim; meta 75%)
empurrão parcial: -
empurrão não: c1-12
gulosa vence: A 0, B 1 (de 1 não tutoriais)
capítulo 1: fases 1, soluções (mediana) 5.0, chute (mediana) 0.0050%, aviso soma 1, aviso chute 0, empurrão sim 0 de 1
fim
```
(com `\n` depois de `fim`).
