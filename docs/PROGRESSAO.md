# Progressão — níveis, Poder, recompensas e desbloqueios (P17)

Especificação do meta-jogo. Fonte única da verdade para `scripts/progress/economy.gd`,
`scripts/progress/profile.gd`, a tela "Guardiões", o seletor de modo e a checagem
"jogador sem gastar" do validador. As regras do tabuleiro continuam na `docs/RULES.md`
(§3.3 Poder, §7 Estrelas, §10 qualidade). Só o `designer-regras` edita este arquivo.
**Fora do escopo:** loja, dinheiro real, rede/SDK de anúncios (o P25 só tem um ponto de
entrada falso, §13), compra real (o Curupira pago só tem um ponto de compra falso, §15),
efeitos das estrelas de guardião.
O Desafio do Dia (P18) está em `docs/DESAFIO.md`; aqui ficam só os campos dele no perfil (§9).
O Modo Infinito (P26) está em `docs/INFINITO.md`; aqui ficam os campos dele no perfil (§9) e a
tela (§16). Estrelas como chave de capítulo (P28): §17. Versão de lançamento (P28): §18.

Tudo aqui é **determinístico**: nenhuma função usa `randi`, `Time` ou estado global. Mesmo
perfil + mesmo resultado = mesmo perfil novo.

---

## 1. Constantes

| Constante | Valor | Uso |
| --- | --- | --- |
| `MAX_LEVEL` | 30 | nível máximo de um guardião |
| `COST_PER_LEVEL` | 25 | custo do nível `n → n+1` = `25 × n` |
| `COINS_PER_STAR` | 10 | moedas por estrela **nova** numa fase |
| `COINS_PER_GOLD` | 5 | moedas por evento `gold` **novo** numa fase (RULES 4.11.6) |
| `FRAGMENTS_TO_UNLOCK` | 10 | fragmentos que desbloqueiam um guardião |
| `GUARDIAN_STARS_MIN/MAX` | 1 / 5 | estrelas de guardião (só dado, sem efeito no P17) |
| `FORMAT_VERSION` | 4 | versão do arquivo `user://perfil.cfg` (P18: 1 → 2, seção `[desafio]`; P25: 2 → 3, seção `[dicas]`, §9 e §13; P26: 3 → 4, seção `[infinito]`, §9 e §16) |
| `HINTS_START` | 3 | saldo de dicas de um perfil novo ou migrado (§13) |
| `HINTS_MAX` | 99 | teto do saldo de dicas; somar acima **satura** (§13) |
| `HINT_PRICE` | 60 | moedas por 1 dica comprada (§13.3) |
| `ADS_PER_DAY` | 3 | dicas por anúncio por data (§13.4) |
| `PAID_GUARDIANS` | `["curupira"]` | guardiões pagos: só desbloqueiam por compra (§15) |
| `PRICE_LABELS` | `{"curupira": "R$ 4,90"}` | preço **só de exibição**, nunca cobrado (§15.5; valor a confirmar pelo Marco) |

## 2. Nível → Poder (`power_for_level`)

| Nível | Poder |
| --- | --- |
| ≤ 9 (inclui valores < 1) | 1 |
| 10–19 | 2 |
| ≥ 20 (inclui valores > 30) | 3 |

Fora da faixa 1–30 a função **satura** (não dá erro). O Poder máximo continua 3 (RULES 3.3).
Decisão em `docs/DECISOES.md` (o GDD dizia +1 a cada 5 níveis).

## 3. Custo de nível (`level_cost`)

`level_cost(n)` = moedas para ir do nível `n` ao `n+1`:

- `1 ≤ n ≤ 29` → `25 × n` (25, 50, 75, …, 725; cresce sempre).
- `n ≥ 30` ou `n < 1` → `-1` (não dá para evoluir).

Totais a partir do Nv1: Nv10 (Poder 2) = **1.125**; Nv20 (Poder 3) = **4.750**; Nv30 = **10.875**.
`total_cost(a, b)` (auxiliar) = soma de `level_cost(n)` para `a ≤ n < b`; `-1` se algum termo for `-1`.

## 4. Recompensas (`rewards_for(level_result) -> Dictionary`)

Entrada (`level_result`, não é alterado):

| Chave | Tipo | Significado |
| --- | --- | --- |
| `id` | String | id da fase |
| `mode` | String | `"progressao"` ou `"teste"` |
| `win` | bool | venceu |
| `stars` | int 0–3 | estrelas desta resolução (`Rules.stars`, RULES 7) |
| `best_stars` | int 0–3 | recorde anterior da fase no perfil |
| `used` | Array[String] | tipos dos guardiões posicionados (pode repetir) |
| `gold` | int ≥ 0 | nº de eventos `gold` desta resolução (`gold_count(events)`) |
| `best_gold` | int ≥ 0 | recorde anterior de `gold` da fase no perfil |

Saída: `{"coins": int, "fragments": Dictionary, "best_stars": int, "best_gold": int}`.

1. Se `mode != "progressao"` ou `win == false`: `coins = 0`, `fragments = {}`, `best_stars` e
   `best_gold` iguais aos da entrada.
2. `new_stars = max(0, stars − best_stars)`; `new_gold = max(0, gold − best_gold)`.
3. `coins = 10 × new_stars + 5 × new_gold`.
4. `fragments`: se `new_stars > 0`, cada tipo **distinto** de `used` ganha `new_stars`
   fragmentos (chaves em ordem alfabética); se `new_stars == 0`, `{}` (nunca chave com 0).
5. `best_stars = max(stars, best_stars)`; `best_gold = max(gold, best_gold)`.

"Só o que é novo paga": rejogar a mesma fase com o mesmo resultado não dá nada (sem farm).
Primeira vitória com 3★ = 30 moedas + 3 fragmentos por tipo usado. O ouro só conta em vitória.
Valores: o jogo inteiro (70 fases) dá **2.100 moedas** em 3★ + o ouro (só no cap. 3).

## 5. Desbloqueio de guardiões

**Desbloqueado** = o jogador é dono: pode evoluir e joga com o Poder do nível dele.
**Bloqueado** = "emprestado": a fase que o oferece na mão o usa **sempre em Poder 1**. Toda
fase é jogável com a mão inteira, desbloqueada ou não.

1. **Inicial**: só o Caramelo (sempre desbloqueado; o carregador força `true`).
2. **Por capítulo** — `unlocks_after(chapter: int) -> Array` (índice em
   `LevelLoader.GAME_CHAPTERS`; devolve cópia, nesta ordem):

   | `chapter` | Capítulo | Desbloqueia |
   | --- | --- | --- |
   | 0 | Protótipo | `saci`, `iara` |
   | 1 | A Mata | `batatao`, `boitata` (o `curupira` saiu: é pago, §15) |
   | 2 | O Rio | `cobra`, `boto`, `galafuz` |
   | 3 | O Interior | `mula`, `lobisomem`, `mae_de_ouro` |
   | outro | — | `[]` |

   Vale ao **vencer (≥ 1★) a última fase** daquele capítulo no modo Progressão (como as fases
   liberam em sequência, isso implica ter vencido todas). Caramelo + as 4 linhas +
   `PAID_GUARDIANS` = os 12.
3. **Por fragmentos**: guardião bloqueado **e não pago** com `fragmentos ≥ 10` é desbloqueado
   na hora. Fragmentos **não são gastos** (ficam para as estrelas de guardião no futuro) e
   continuam acumulando depois do desbloqueio. Guardião pago acumula fragmentos, mas eles
   **nunca** o desbloqueiam (§15.2).
4. Ordem ao aplicar uma vitória (seção 7): a lista `unlocked` traz **primeiro** os
   desbloqueados por fragmentos, **depois** os desbloqueados pelo capítulo. Dentro de cada
   grupo, a ordem é a da "ordem fixa" abaixo. Um guardião aparece uma vez só: se ele cumpre
   os dois na mesma vitória, entra no grupo dos fragmentos. Ex.: vencer c1-20 com a Cobra
   chegando a 10 fragmentos → `["cobra", "batatao", "boitata"]`.
   **Ordem fixa dos guardiões** (`Economy.GUARDIAN_ORDER`, usada aqui, na tela "Guardiões" e
   no arquivo): `caramelo, saci, iara, curupira, batatao, boitata, cobra, boto, galafuz, mula,
   lobisomem, mae_de_ouro` (Caramelo e depois as linhas da tabela acima, em ordem).

## 6. Evoluir (gastar moedas)

`Profile.evolve(gid) -> String` (texto vazio = deu certo). Checagens, nesta ordem, com estes
textos exatos (artigo + nome de `guardians.gd`):

1. bloqueado: artigo maiúsculo + nome + ` ainda está bloqueado.` ou ` ainda está bloqueada.`.
   O gênero vem do campo `article` de `guardians.gd`: `"a"` → `bloqueada`, senão `bloqueado`
   (o mesmo critério do "posicionada/nela" de `main.gd`). Ex.: `O Saci ainda está bloqueado.`,
   `A Iara ainda está bloqueada.`, `A Mula sem Cabeça ainda está bloqueada.`
2. nível 30: `Nível máximo.`
3. moedas < `level_cost(nivel)`: `Faltam N moedas.` (N = custo − moedas)
4. senão: `moedas -= custo`, `nivel += 1`, devolve `""`.

Mensagem da interface ao evoluir: `Caramelo subiu para o Nv 10! Poder 2.` quando o Poder
muda; `Caramelo subiu para o Nv 4.` quando não muda.

## 7. Aplicar um resultado (`Profile.record_result`)

`record_result(level_result, next_id: String, chapter_done: int) -> Dictionary` (só no
modo Progressão; no Teste não é chamado). `next_id` = id da próxima fase do jogo (`""` na
última); `chapter_done` = índice do capítulo se esta é a última fase dele, senão `-1`.

1. `r = Economy.rewards_for(level_result)`.
2. `moedas += r.coins`; soma `r.fragments`; grava `estrelas[id] = r.best_stars` (só se ≥ 1)
   e `ouro[id] = r.best_gold` (só se ≥ 1).
3. Se `win`: libera `next_id` (se não vazio e ainda não liberada).
4. Desbloqueio por fragmentos (nunca de guardião pago, §15.2), depois por capítulo (`win` e
   `chapter_done ≥ 0`).
5. Dica de capítulo (P25, §13.2): se `win`, `chapter_done ≥ 0` e `level_result.best_stars == 0`
   (primeira vitória), `hints = min(hints + 1, 99)`; `got = ` quanto subiu (0 ou 1).
6. Devolve `{"coins", "fragments", "unlocked": Array, "hints": got}` para a tela de resultado.

## 8. Poder usado na resolução

- **Teste (Nv fixo)**: Poder = número único 1, 2 ou 3 para todos (como hoje).
- **Progressão, evolução desligada** (padrão): Poder = `1` (número) — a solução pura, vale 3★.
- **Progressão, evolução ligada**: `Profile.power_dict(hand) -> Dictionary` com uma chave
  por tipo da mão: desbloqueado → `power_for_level(nivel)`; bloqueado → `1`.
- `Rules.resolve` e `Rules.solve` **já aceitam** Dictionary (`State.power_of`: chave ausente
  = 1). Nenhuma mudança em `scripts/rules*.gd`.
- Estrelas (RULES 7): contam só os guardiões **posicionados**. A interface passa para
  `Rules.stars` o resultado de `Economy.power_in_use(power, placements)`: com Dictionary,
  só as chaves dos tipos posicionados; com número, o próprio número. Um guardião evoluído
  que ficou na mão sem ser usado não tira estrela.

A evolução desligada é o que mantém a garantia do GDD para quem evoluiu com moedas:
desligar volta tudo a Poder 1 e as 3★ continuam possíveis.

## 9. Perfil (`scripts/progress/profile.gd`, `class_name Profile`)

### 9.1 Modelo

| Campo | Tipo | Padrão |
| --- | --- | --- |
| `coins` | int ≥ 0 | 0 |
| `mode` | `"progressao"` \| `"teste"` | `"progressao"` |
| `test_power` | int 1–3 | 1 |
| `evolution` | bool | false |
| `liberadas` | Array[String] (ids, em ordem de liberação) | `[primeira fase do jogo]` |
| `stars` | Dictionary id → 1–3 (só fases vencidas) | `{}` |
| `gold` | Dictionary id → int ≥ 1 (recorde de `gold`) | `{}` |
| `guardians` | Dictionary gid → `{unlocked: bool, level: 1–30, fragments: ≥ 0, stars: 1–5}` | os 12, só o Caramelo desbloqueado, todos Nv1, 0 fragmentos, 1★ |
| `daily` | Dictionary data `"AAAA-MM-DD"` → `{won: bool, stars: 0–3, combo: ≥ 0, text: String}` (P18, `docs/DESAFIO.md` §5) | `{}` |
| `streak` | int ≥ 0 (sequência do Desafio do Dia, DESAFIO §4) | 0 |
| `best_streak` | int ≥ 0 | 0 |
| `daily_last` | String `"AAAA-MM-DD"` ou `""` (último dia que contou na sequência) | `""` |
| `hints` | int 0–99 (saldo de dicas, P25 §13) | 3 |
| `hints_used` | int ≥ 0 (dicas gastas no total, nunca diminui) | 0 |
| `ad_date` | String `"AAAA-MM-DD"` ou `""` (data do último anúncio que deu dica) | `""` |
| `ad_count` | int 0–3 (dicas por anúncio na data `ad_date`) | 0 |
| `inf_seed` | int (semente do bloco do Modo Infinito a que o progresso se refere, P26) | `Infinite.SEED` (1) |
| `inf_current` | int 1–`Infinite.TOTAL` (fase do Infinito em que o jogador está) | 1 |
| `inf_best` | int 0–`Infinite.TOTAL` (maior fase do Infinito vencida) | 0 |
| `inf_stars` | Dictionary id `inf-NNNN` → 1–3 (recorde de estrelas, só fases vencidas) | `{}` |
| `read_only` | bool (não é salvo) | false |

Invariante do Infinito: `inf_current == min(inf_best + 1, Infinite.TOTAL)` (o jogo é em
sequência, sem lista de fases; INFINITO §7).

Funções: `static fresh(first_id) -> Profile`, `to_dict() -> Dictionary` (tudo menos
`read_only`, para comparar; inclui os 4 campos do desafio, os 4 das dicas e os 4 do Infinito), `save_to(path) -> Error`, `static load_from(path, level_ids,
legacy_path := "user://progresso.cfg") -> Dictionary`, `power_dict(hand)`, `evolve(gid)`,
`record_result(...)`, `spend_hint()`, `buy_hint()`, `reward_ad(date_str)` (§13). (Nomes `save_to`/
`load_from` e não `save`/`load` para não sombrear o `load()` global do GDScript.)

### 9.2 Arquivo `user://perfil.cfg` (ConfigFile), versão 4

`save_to` grava sempre `versao=4`. A v3 era igual, sem a seção `[infinito]`; a v2, também sem
a seção `[dicas]`; a v1, também sem a seção `[desafio]`.

```ini
[perfil]
versao=4
moedas=137
modo="progressao"
nivel_teste=1
evolucao=false

[fases]
liberadas=["p01", "p02", "p03"]
estrelas={"p01": 3, "p02": 1}
ouro={}

[guardioes]
caramelo={"desbloqueado": true, "nivel": 12, "fragmentos": 9, "estrelas": 1}
saci={"desbloqueado": false, "nivel": 1, "fragmentos": 4, "estrelas": 1}
; ... os 12, na ordem fixa (§5.4)

[desafio]
sequencia=2
melhor_sequencia=5
ultimo_dia="2027-01-05"
dias={"2027-01-04": {"venceu": true, "estrelas": 3, "combo": 2, "texto": "Caramelo #4  ★★★  2 guardiões\n..."}}

[dicas]
saldo=4
usadas=6
anuncio_data="2027-01-05"
anuncio_qtd=2

[infinito]
semente=1
atual=13
melhor=12
estrelas={"inf-0001": 3, "inf-0002": 2}
```

Ao carregar `[infinito]` (só na v4; seção ausente → os 4 padrões), nesta ordem:
1. `semente` não int → `Infinite.SEED`.
2. `melhor` não int → 0; satura 0–`Infinite.TOTAL`.
3. `estrelas` não Dictionary → `{}`; chave que não é `inf-` + 4 dígitos com número
   1–`TOTAL` → descartada; valor não int → descartado; satura 0–3 e 0 é removido.
4. `semente != Infinite.SEED` (o jogo trocou de bloco numa atualização): `semente = SEED`,
   `estrelas = {}`; `melhor` fica (a posição na curva é a mesma em qualquer bloco). Sem aviso.
5. `atual = min(melhor + 1, TOTAL)` sempre (o valor gravado só confere; diferente é
   corrigido sem aviso).

Ao carregar `[dicas]` (na v3 e na v4; seção ausente → os 4 padrões): `saldo` não int → 3, satura
0–99; `usadas` não int → 0, mínimo 0; `anuncio_data` não String ou data inválida
(`Calendar.is_valid`) → `""`; `anuncio_qtd` não int → 0, satura 0–3; se `anuncio_data` ficou
`""`, `anuncio_qtd = 0`.

Ao carregar `[desafio]` (na v2, na v3 e na v4): `dias` que não é Dictionary → `{}`; chave que não é data
válida (`Calendar.is_valid`) → descartada; entrada que não é Dictionary → descartada;
`venceu` não bool → false; `estrelas` não int → 0, satura 0–3, e vira 0 se `venceu` é false;
`combo` não int → 0, mínimo 0; `texto` não String → `""`. `sequencia`/`melhor_sequencia` não
int → 0, mínimo 0; `ultimo_dia` não String ou data inválida → `""` e `sequencia = 0`; por fim
`melhor_sequencia = max(melhor_sequencia, sequencia)`.

Ao carregar a v1 (e as seções comuns da v2, da v3 e da v4): valor de tipo errado → padrão do campo; número fora da faixa → satura
(nível 1–30, estrelas de guardião 1–5, estrelas de fase 0–3 e 0 é removido, moedas e
fragmentos ≥ 0, `nivel_teste` 1–3); `modo` desconhecido → `"progressao"`; guardião ausente →
padrão; id de guardião desconhecido → descartado; Caramelo sempre desbloqueado; a primeira fase
do jogo sempre em `liberadas`. Ids de fase desconhecidos são mantidos (sem efeito).

### 9.3 Carregar, migrar ou falhar

`load_from(path, level_ids, legacy_path := "user://progresso.cfg")` só lê arquivos;
devolve `{"ok": bool, "profile": Profile, "error": String, "migrated": bool}` (`profile`
nunca é nulo). `level_ids` = ids do jogo na ordem de `LevelLoader.load_game()`.
`legacy_path` = onde procurar o perfil legado "v0". Os testes passam caminhos próprios em
`user://` (ex.: `user://teste_perfil.cfg`, `user://teste_progresso.cfg`, apagados no começo
e no fim do teste) e **nunca** tocam em `user://perfil.cfg` nem em `user://progresso.cfg`.
Na tabela abaixo, "`progresso.cfg`" quer dizer "o arquivo em `legacy_path`".

| Situação | `ok` | `error` (texto exato) | Perfil devolvido |
| --- | --- | --- | --- |
| `perfil.cfg` não existe e `user://progresso.cfg` (legado, "v0") também não | true | `""` | novo |
| `perfil.cfg` não existe e `progresso.cfg` existe e é legível | true | `""` | **migrado** (`migrated: true`) |
| `perfil.cfg` não existe e `progresso.cfg` existe mas é ilegível (`ConfigFile.load` ≠ OK) | false | `Progresso antigo ilegível: começando um perfil novo.` | novo (`migrated: false`) |
| `versao == 1` | true | `""` | lido (9.2) e migrado v1 → v2 → v3 → v4: campos do desafio, das dicas e do Infinito no padrão (`migrated: false`; nada a avisar) |
| `versao == 2` | true | `""` | lido (9.2, inclusive `[desafio]`) e migrado v2 → v3 → v4: dicas e Infinito no padrão (`migrated: false`; nada a avisar) |
| `versao == 3` | true | `""` | lido (9.2, inclusive `[desafio]` e `[dicas]`) e migrado v3 → v4: Infinito no padrão (`migrated: false`; nada a avisar) |
| `versao == 4` | true | `""` | lido (9.2, inclusive `[desafio]`, `[dicas]` e `[infinito]`) |
| arquivo ilegível (`ConfigFile.load` ≠ OK) | false | `Perfil ilegível: começando um perfil novo.` | novo |
| sem `versao`, ou `versao` não inteira, ou `< 1` | false | `Perfil sem versão válida: começando um perfil novo.` | novo |
| `versao > 4` (`> FORMAT_VERSION`) | false | `Perfil de versão mais nova (vN); atualize o jogo. Nada será salvo nesta sessão.` | novo, `read_only = true` |

- **Migração v0 → v1** (`progresso.cfg` do P12b: `[progresso] liberada` = índice da maior fase
  liberada, `[estrelas] "<índice>"` = recorde): `liberadas` = `level_ids[0..liberada]`
  (índice saturado em `0..size−1`); `stars[level_ids[i]]` para cada índice válido com valor
  1–3 (outros descartados); `coins = 10 × soma das estrelas migradas` (como se tivessem sido
  ganhas); fragmentos e ouro = 0; desbloqueio por capítulo aplicado para todo capítulo cuja
  última fase tem estrela ≥ 1. O `progresso.cfg` **não é apagado nem alterado**; a interface
  salva o `perfil.cfg` logo depois e, daí em diante, o legado nunca mais é lido.
- **Falha** (`ok: false`): a interface mostra o `error` numa mensagem.
  - `Perfil ilegível` e `Perfil sem versão válida`: copia o `perfil.cfg` ruim para
    `user://perfil_antigo.cfg` (sobrescreve) antes de salvar o novo.
    Se a cópia falhar (`Profile.backup(path, backup_path)` devolve erro), o perfil fica
    `read_only` e a mensagem ganha a linha `Não foi possível guardar uma cópia do perfil antigo. Nada será salvo nesta sessão.`
  - `Progresso antigo ilegível`: não copia nada. O legado fica **intacto** (nunca é apagado
    nem alterado) e o `perfil.cfg` novo é salvo normalmente. Como agora o `perfil.cfg` existe,
    o legado nunca mais é lido.
  - `versao > 4`: com `read_only`, `save_to` devolve `ERR_UNAUTHORIZED` e não toca no arquivo.
- **Migração v1 → v2** (P18, `_migrate_v1_to_v2`): lê a v1 como antes e põe `daily = {}`,
  `streak = 0`, `best_streak = 0`, `daily_last = ""`. O arquivo só vira v2 no próximo
  `save_to`. A migração v0 → v1 continua e é seguida da v1 → v2 (cadeia).
- **Migração v2 → v3** (P25, `_migrate_v2_to_v3`, **silenciosa**): lê a v2 como antes e põe
  `hints = 3`, `hints_used = 0`, `ad_date = ""`, `ad_count = 0`. Nenhum outro campo muda
  (o `to_dict()` do migrado só difere do lido nesses 4). **Sem dica retroativa**: quem já
  venceu capítulos na v2 (ou no legado v0) recebe só as 3 iniciais. Cadeia completa:
  v0 → v1 → v2 → v3. O arquivo só vira v3 no próximo `save_to`.
- **Migração v3 → v4** (P26, `_migrate_v3_to_v4`, **silenciosa**): lê a v3 como antes e põe
  `inf_seed = Infinite.SEED`, `inf_current = 1`, `inf_best = 0`, `inf_stars = {}`. Nenhum outro
  campo muda (o `to_dict()` do migrado só difere do lido nesses 4). Sem Infinito retroativo:
  quem já venceu capítulos começa na fase 1 (a liberação é recalculada, INFINITO §6). Cadeia
  completa: v0 → v1 → v2 → v3 → v4. O arquivo só vira v4 no próximo `save_to`.
- Versão futura: cada mudança de formato soma 1 em `FORMAT_VERSION` e ganha uma função
  `_migrate_vN_to_vN+1`, aplicadas em cadeia.

## 10. Jogador sem gastar (simulação para o validador)

"Sem gastar" = **não paga dinheiro real**; gasta as moedas que ganha. Definição exata
(`Economy.simulate_free_player(entries: Array) -> Array`, pura, sem chamar `Rules`):

- Entrada: uma entrada por fase do jogo, na ordem de `load_game()`:
  `{id, book, last_of_book: bool, hand: Array, par: int, example: Array, gold: int}`, onde
  `example` = `Rules.solve(lv, 1)["example"]` (Array de posicionamentos `{type, cell, dir}`)
  e `gold` = `Economy.gold_count(Rules.resolve(lv, example, 1)["events"])` (o validador monta;
  o teste pode montar entradas falsas).
- **`Economy.gold_count(events: Array) -> int`** (pura, em `economy.gd`): quantos eventos têm
  `kind == "gold"`. A interface usa a mesma função para preencher `level_result.gold`.
- Para cada fase, em ordem:
  1. **Antes de jogar**, registra `power[g]` para cada tipo da mão (desbloqueado →
     `power_for_level(nivel)`; bloqueado → 1), `min_power` = menor deles, `levels` (nível de
     todos os 12), `coins` e `unlocked`.
  2. Joga **uma vez**, com evolução **desligada** (Poder 1), o `example`: vence com
     `stars = Rules.stars(true, 1, example.size(), par)` (3★ quando `example.size() == par`).
     `example` vazio: `stars = 0`, sem recompensa, `three_stars = false`.
  3. `record_result` com `best_stars = 0`, `best_gold = 0`, `used` = tipos do `example`.
  4. **Gasta**: enquanto o Caramelo tiver nível < 30 e `coins ≥ level_cost(nivel)`, evolui o
     Caramelo. Nunca evolui outro guardião (o Caramelo é o único dono garantido desde o início;
     concentrar dá o **maior** Poder que um jogador sem gastar alcança).
- Saída: Array com uma linha (Dictionary) por fase, na ordem da entrada. Estado do item 1 e
  resultado do item 2:

  | Chave | Tipo |
  | --- | --- |
  | `id` | String |
  | `coins` | int: moedas antes de jogar a fase |
  | `levels` | Dictionary id → nível (int), com os **12** guardiões |
  | `power` | Dictionary id → Poder (int), **só** com os tipos distintos da mão |
  | `min_power` | int: menor valor de `power` (1 se a mão estiver vazia) |
  | `unlocked` | Array de ids desbloqueados antes de jogar, na ordem fixa (§5.4) |
  | `stars` | int 0–3 |
  | `three_stars` | bool (`stars == 3`) |

**Tabela com as 70 fases atuais** (30 moedas por fase; ouro só no cap. 3; Nv no começo da fase):

| Fases | Caramelo | Poder do Caramelo |
| --- | --- | --- |
| p01 | Nv1 | 1 |
| p02–p03 · p04–p05 · p06–p09 | Nv2 · Nv3 · Nv4 | 1 |
| p10–c1-03 · c1-04–c1-08 · c1-09–c1-14 · c1-15–c1-20 | Nv5 · Nv6 · Nv7 · Nv8 | 1 |
| c2-01–c2-08 | Nv9 | 1 |
| c2-09–c2-16 · c2-17–c3-05 | Nv10 · Nv11 | **2** |
| c3-06–c3-15 · c3-16–c3-20 | Nv12 · Nv13 | 2 |

Fim do cap. 3: Caramelo Nv13 (Poder 2), 2.100 moedas ganhas + ouro. O ouro (5 por `gold`) só
pode adiantar o Nv13 de c3-16 para c3-15; nunca muda o Poder (Nv20 custa 4.750). Todos os
outros guardiões ficam em Poder 1 em todas as fases; logo `min_power = 1` em toda fase que
tem outro guardião na mão. Se o número de fases mudar, a tabela é recalculada pela ferramenta.
O jogador sem gastar **nunca compra** (§15.7): o Curupira fica emprestado em Poder 1 em todas as
fases e não aparece em `unlocked`; a tabela acima e o `min_power` de cada fase não mudam.
O Modo Infinito (P26) **não entra** na simulação: ela só joga as fases de `load_game()` e não
ganha as moedas do Infinito (INFINITO §7). A tabela acima não muda.

## 11. Validador (`tools/validate_levels.gd`)

1. **`meta.recommended_power` muda de sentido**: passa a ser o **menor Poder P ∈ {1, 2, 3}
   em que a fase tem alguma vitória** (`Rules.solve(lv, P)["par"] != -1`); `0` se nenhum.
   Pela RULES 10.1 é `1` em toda fase válida.
2. A medida antiga (menor P com vitórias ≥ 5× as do Poder 1; senão 1) vira
   **`meta.boost_power`** ("Poder que facilita"): só informativa, não reprova nada; serve para
   balancear a futura loja.
3. `--write-meta` grava `solutions_nv1`, `recommended_power` (item 1) e `boost_power` (item 2).
4. **Checagem nova (RULES 10.6)**, só nas fases do jogo (`GAME_CHAPTERS`; sandbox fica fora).
   A decisão fica numa função pura de `economy.gd`; o validador só monta as entradas e
   imprime:

   `Economy.free_player_failures(rows: Array, recommended: Dictionary) -> Array`
   - `rows` = saída de `simulate_free_player`; `recommended` = id → `meta.recommended_power`
     (int; id ausente vale 1).
   - Devolve um Array de `{"id": String, "tag": String}`, na ordem de `rows`. Cada linha pode
     gerar até duas entradas, nesta ordem:
     1. se `three_stars == false`: tag `SEM 3 ESTRELAS NO PODER 1`;
     2. se `recommended[id] > min_power`: tag
        `PODER ACIMA DE QUEM NAO GASTA (recomendado R, sem gastar S)`, com R e S inteiros.
   - Nada a reprovar: `[]`.
   A simulação precisa de todas as fases antes de decidir, então o validador **não** põe essas
   tags na linha de cada fase. Depois da última linha de fase, imprime uma linha por entrada,
   na ordem devolvida: `Fase <id>  [<tag>]`. Cada fase com alguma entrada conta como
   reprovada (`RESULTADO: HA PROBLEMAS`). A linha da fase continua com as regras 1–4 como hoje.
5. Depois dessas linhas, imprime o resumo:
   `Jogador sem gastar: 3★ em X/Y fases; Caramelo NvN (Poder P) no fim; Poder 2 a partir de <id>.`
   (ou `nunca`).
6. **Linha só informativa** (não reprova): logo depois do resumo, imprime
   `Poder que facilita acima de quem não gasta: N fases (<ids separados por espaço>).`
   (`N = 0` → só `... : 0 fases.`). A lista vem da função pura
   `Economy.boost_above_free(rows: Array, boost: Dictionary) -> Array`: os ids, na ordem de
   `rows`, em que `boost[id] > min_power` (`boost` = id → `meta.boost_power`; id ausente vale 1).
   Mostra onde o Poder mais ajudaria quem paga, para balancear a futura loja. Com as fases
   atuais, espera-se que sejam as 35 fases do jogo com `boost_power` 2: o Caramelo de quem não
   gasta só chega a Poder 2 em c2-09, e todos os outros ficam em Poder 1.
7. **Honestidade sobre a regra 10.6**: enquanto as 3★ exigirem Poder 1 em todo guardião
   posicionado (RULES 7) e toda fase precisar de solução em Poder 1 (RULES 10.1/10.2), a
   checagem do item 4 **nunca reprova uma fase que passou na regra 1**: `recommended_power` é
   1 e `min_power` é ≥ 1. Ela fica como trava para quando uma fase puder exigir Poder > 1
   (ex.: chefes, P21). Quem quiser saber "onde o Poder ajuda" olha o item 6.

## 12. Interface (sem arte)

- **Seletor de modo** no topo da tela de jogo: dois botões `Progressão` e `Teste (Nv fixo)`
  (o ativo destacado); salvo em `modo`.
  - **Teste**: mostra a fileira `Poder: Nv1 Nv2 Nv3` (como hoje, mesmas mensagens); todas as
    fases navegáveis; **nada do progresso é salvo** (estrelas, moedas, fragmentos, níveis,
    liberação). Só as preferências `modo` e `nivel_teste` são gravadas. Mensagem ao entrar:
    `Modo Teste: tudo aberto, nada é salvo.`
  - **Progressão**: no lugar da fileira de Nv, o botão `Evolução: desligada` /
    `Evolução: ligada` (salvo em `evolucao`) e uma linha com o Poder da mão, ex.:
    `C P2 · S P1` (letras de `guardians.gd`). Ao ligar: `Evolução ligada: guardião com Poder 2+
    vale 1★ no máximo.` Ao desligar: `Evolução desligada: todos em Poder 1, vale 3★.`
    Fases navegáveis = `liberadas`. Topo mostra `Moedas: N`.
- **Resultado** (Progressão): linha de recompensa `+20 moedas · +2 fragmentos (Caramelo, Saci)`
  (omite partes zeradas; nada novo → `Sem recompensa nova.`; a dica de capítulo entra no fim,
  `· +1 dica`, §13.2); uma linha `Saci desbloqueado!`
  por guardião novo. Vitória com evoluído: `Venceu com guardião evoluído. Desligue a evolução
  para mais estrelas.`
- **Tela "Guardiões"** (botão `Guardiões` na tela de jogo; `Voltar` retorna): `Moedas: N` no
  topo; uma linha por guardião, na ordem fixa (§5.4): quadrado com a
  letra e a cor, nome, `Nv N`, `Poder P`, fragmentos (`Fragmentos F/10` se bloqueado,
  `Fragmentos F` se desbloqueado) e botão: `Evoluir (C)` (C = `level_cost`), `Bloqueado`
  (desativado) ou `Máximo` (desativado). Tocar `Evoluir` chama `evolve` e mostra a mensagem
  da seção 6; salva o perfil se deu certo. Estrelas de guardião não aparecem no P17.
  - **No modo Teste** a tela abre só para consulta, com os mesmos dados do perfil. Abaixo de
    `Moedas: N` aparece a linha `Modo Teste: evoluir só na Progressão.` O botão de cada
    guardião fica **desativado**, com o mesmo texto que teria na Progressão (`Evoluir (C)`,
    `Bloqueado`, `Máximo`, `Comprar` ou `Emprestado`). Tocar não chama `evolve` nem a compra,
    não gasta moedas e não salva nada.
  - **Guardião pago não comprado** (Curupira): linha própria, §15.6.

## 13. Dicas (P25)

A dica é a casa (e a direção, se direcional) de **1 guardião** de uma solução, como no P19
(`game_screen.use_hint`). O P25 troca "3 dicas por sessão, em memória" por um **saldo no
perfil**. Todas as funções abaixo são puras e determinísticas; a data entra **por parâmetro**
(`"AAAA-MM-DD"`, a mesma do Desafio do Dia); nada de `Time` em `economy.gd`/`profile.gd`.
`HINTS_PER_SESSION` e `hints_left` **saem** do `main.gd`; a interface lê `app.profile.hints`.

### 13.1 Saldo

- Perfil novo: `hints = 3`. Perfil migrado (v0, v1 ou v2): `hints = 3` (§9.3).
- Faixa 0–99. Toda soma **satura** em 99 (o excedente se perde, sem mensagem de erro); o saldo
  nunca fica negativo.
- O saldo é do perfil: vale na campanha (Progressão) e no Modo Infinito (P26, INFINITO §8).

### 13.2 Como ganhar

| Fonte | Quanto | Regra exata |
| --- | --- | --- |
| Última fase de capítulo | +1 por capítulo (4 no jogo atual: Protótipo, Mata, Rio, Interior) | `record_result` passo 5 (§7): vitória (≥ 1★) no modo Progressão, `chapter_done ≥ 0` e `best_stars == 0` antes (primeira vitória). Rejogar não dá de novo. Teste e Desafio do Dia nunca dão. |
| Anúncio (falso, §13.4) | +1 por anúncio terminado | até 3 por data (`ADS_PER_DAY`) |
| Comprar com moedas (§13.3) | +1 por compra | 60 moedas cada |

Sem dica retroativa por capítulos vencidos antes do P25. No jogo atual, quem nunca vê anúncio
nem compra recebe **3 + 4 = 7** dicas grátis na campanha inteira.

### 13.3 Comprar com moedas (`Profile.buy_hint() -> String`)

Texto vazio = deu certo. Checagens, nesta ordem, com estes textos exatos:

1. `hints ≥ 99`: `Limite de 99 dicas.`
2. `coins < 60`: `Faltam N moedas.` (N = 60 − moedas; mesmo texto do evoluir, §6)
3. senão: `coins -= 60`, `hints += 1`, devolve `""`.

Só no modo Progressão (no Teste a dica é grátis e o painel não abre). Não muda `hints_used`.

**Por que 60 (conferido contra a curva do P17):** 60 moedas = **2 fases em 3★** (30 cada) e
≈ 2,9 % das 2.100 moedas da campanha. Cada dica comprada atrasa o Poder 2 do Caramelo (Nv10,
1.125 moedas, hoje em c2-09, §10) em 2 fases; 7 dicas compradas = 420 moedas (14 fases). Isso **não trava** quem não paga porque: (a) nenhuma fase precisa de dica nem de
evolução (RULES 10.1: solução em Poder 1; as 3★ exigem Poder 1); (b) a simulação do jogador sem
gastar (§10) **não compra dicas**, então a tabela do §10, a checagem 10.6 e o validador não
mudam; (c) a compra é sempre opcional e só aparece com saldo 0. 30 (1 fase) deixaria o anúncio
sem sentido; 100+ passaria do custo de um nível no começo do jogo (Nv2→3 = 50, Nv3→4 = 75).

### 13.4 Anúncio com recompensa (ponto de entrada falso, sem rede)

- `Economy.can_watch_ad(profile, date_str) -> bool` = verdadeiro **só se** todas valem:
  1. `date_str` é data válida (`Calendar.is_valid`);
  2. `profile.hints < 99`;
  3. `date_str > ad_date` (comparação de texto `AAAA-MM-DD`; `""` é menor que qualquer data),
     **ou** `date_str == ad_date` e `ad_count < 3`.
  Data **anterior** a `ad_date` → falso (relógio voltou: não zera o limite).
- `Profile.reward_ad(date_str) -> String`: se `can_watch_ad` é falso, devolve
  `Anúncios de hoje acabaram.` e não muda nada; senão, se `date_str != ad_date` faz
  `ad_date = date_str`, `ad_count = 0`; depois `ad_count += 1`, `hints += 1`, devolve `""`.
  A interface só chama depois de `on_done(true)`; `on_done(false)` → mensagem
  `Anúncio não terminou: sem dica.` e nada muda.
- O provedor (`AdProvider`/`FakeAdProvider`, P25 tarefa 3) **não faz rede**: `is_available()`
  é falso fora do modo debug; no debug, `show_rewarded` chama `on_done(true)` na hora. Logo, no
  build de lançamento o botão de anúncio **não aparece** e as fontes de dica são só capítulo e
  compra.

### 13.5 O que gasta

`Profile.spend_hint() -> bool`: se `hints ≥ 1`, `hints -= 1`, `hints_used += 1`, `true`;
senão `false` e nada muda. A interface salva o perfil logo depois de gastar (se não é
`read_only`; no `read_only` gasta só em memória).

Ordem em `use_hint` (as checagens 1–4 já existem no P19; nenhuma delas gasta):

| # | Situação | Gasta? | Resultado |
| --- | --- | --- | --- |
| 1 | ocupado, painel aberto ou Desafio do Dia | não | nada (no Desafio o botão nem aparece) |
| 2 | sem exemplo | não | `Sem dica para esta fase.` |
| 3 | um guardião posicionado atrapalha a solução | não | `Dica: tire o X do tabuleiro.` |
| 4 | tudo no lugar | não | `Tudo no lugar: aperte RESOLVER.` |
| 5 | modo Teste | **não (grátis)** | marca a casa |
| 6 | a marca já está no tabuleiro com **o mesmo alvo** (`board.hint == alvo`) | não | repete a mensagem da dica |
| 7 | Progressão, `hints == 0` | não | **não marca**; abre o painel `Sem dicas` (§13.6) |
| 8 | Progressão, `hints ≥ 1` | **1** | `spend_hint()`, salva, marca a casa |

**Modo Infinito** (P26): segue as linhas 1–4 e 6–8 como a Progressão, em qualquer modo (a
linha 5 não vale: no Infinito a dica nunca é grátis). O exemplo vem de `meta.example` da fase
(INFINITO §5.1), nunca de `Rules.solve` no aparelho. Botão `Dica (N)`.

### 13.6 Interface (sem arte)

- Botão: `Dica (N)` na Progressão (N = `hints`), `Dica (grátis)` no Teste, escondido no
  Desafio do Dia (como hoje).
- Painel `Sem dicas` (só na Progressão, só com saldo 0), de cima para baixo: título
  `Sem dicas`; linha `Moedas: N`; botão `Comprar 1 dica (60 moedas)` (sempre ativo; tocar chama
  `buy_hint` e, se falhar, mostra o texto de §13.3 no painel); botão `Ver anúncio: +1 dica`
  **só se** `is_available()` (se `can_watch_ad` é falso, fica **desativado** com o texto
  `Anúncios de hoje acabaram`); botão `Voltar`.
- Compra ou anúncio que deu certo: salva o perfil, **fecha o painel** e mostra
  `Você ganhou 1 dica. Toque em Dica para usar.`; **não** gasta a dica automaticamente.

### 13.7 Pular fase — **desenhado, não implementado**

Só desenho, para o P25 não fechar portas. Nada disto entra em código, teste ou perfil agora.

- **Onde**: só na campanha, modo Progressão, numa fase **liberada e ainda não vencida**, depois
  de **1 derrota** nela na sessão (contador em memória). Nunca no Teste, no Desafio do Dia nem
  no Modo Infinito.
- **Custo**: **3 dicas** do saldo (botão `Pular fase (3 dicas)`; com menos de 3, desativado).
  Não vende por moedas direto: quem não tem dica compra dica (§13.3), 180 moedas no total.
- **Última fase de capítulo não pula** (o botão não aparece). Assim o desbloqueio de guardiões
  por capítulo (§5.2) e a dica de capítulo (§13.2) continuam exigindo vencer.
- **Efeito**: libera a próxima fase (como `record_result` passo 3) e marca a fase como
  **pulada**. Estrelas 0, sem moedas, sem fragmentos, sem ouro, sem desbloqueio, não conta para
  `hints_used`.
- **Lista de fases**: a pulada aparece com `»` (no lugar das estrelas) e continua jogável.
  Vencer depois paga **tudo como primeira vitória** (`best_stars == 0`) e tira a marca.
- **Perfil (quando implementar)**: `[fases] puladas=[ids]`, no próximo `FORMAT_VERSION` livre
  (a v4 é do P26, então a v5), com migração silenciosa (`puladas = []`).
- **Simulação do §10 e validador**: o jogador sem gastar nunca pula; nada muda.

## 14. Fora do P17 (fica registrado)

Loja, compra de moedas, compra real de guardião (§15 só tem o ponto falso), efeitos das
estrelas de guardião (1–5★), custo em fragmentos para
subir estrela, recompensa de capítulo em moedas. (A recompensa diária saiu desta lista no
P18: o Desafio do Dia dá 10 moedas por estrela, uma vez por data — `docs/DESAFIO.md` §5. As
dicas saíram no P25: §13.) O formato do perfil já guarda `fragmentos` e `estrelas` por
guardião para isso.

## 15. Guardiões pagos (Curupira; Cuca só registrada) — Marco, 2026-12-07

"Emprestado nas fases": quem não paga joga **toda** fase que tem o Curupira na mão; pagar deixa
o guardião **seu** (evoluir e coleção). Nenhuma fase exige pagamento. A compra é **falsa**
(§15.5): sem dinheiro, sem rede, só no debug. Nada aqui muda `scripts/rules*.gd` nem a RULES.

### 15.1 Quais guardiões

- `Economy.PAID_GUARDIANS = ["curupira"]`; `Economy.is_paid(gid) -> bool` (`gid in PAID_GUARDIANS`).
- O Curupira continua na ordem fixa (§5.4), no mesmo lugar, e no perfil como os outros.
- **Cuca**: também é paga, mas **não existe no jogo** (RULES: guardiã de temporada fora da v1).
  Não entra em `PAID_GUARDIANS`, `GUARDIAN_ORDER`, `guardians.gd` nem no perfil até ter
  habilidade (RULES), fases e arte. A arte, quando vier, é desenho **original do folclore**,
  nunca o do Sítio do Picapau Amarelo. Preço: a definir quando ela existir.

### 15.2 Como fica dono

- **Só por compra** (§15.4). Não desbloqueia por capítulo (saiu da tabela §5.2) nem por
  fragmentos (§5.3), mesmo com `fragmentos ≥ 10`.
- Dono = `unlocked == true`, o mesmo campo dos outros guardiões. Não há campo novo.
- Vencer c1-20 anuncia só `Batatão desbloqueado!` e `Boitatá desbloqueado!`. Nenhuma linha
  sobre o Curupira no resultado.

### 15.3 Emprestado (não comprado)

- Na mão de qualquer fase: igual a todo bloqueado (§5): **Poder 1 sempre** (`power_dict` → 1),
  com evolução ligada ou não.
- **Rende fragmentos** como qualquer guardião (`rewards_for` não muda); eles acumulam e ficam
  com ele depois da compra. Nunca desbloqueiam.
- **Não evolui**: `evolve("curupira")` devolve `O Curupira ainda está bloqueado.` (§6 item 1,
  sem texto novo); nível fica 1.
- Modo Teste: igual hoje (Poder fixo 1–3 para todos, inclusive o Curupira não comprado).
  Desafio do Dia: igual hoje (ignora desbloqueio, sempre Poder 1, DESAFIO). Modo Infinito
  (P26): mesmo empréstimo, Poder 1 com evolução ligada ou não (INFINITO §3 regra 2 e §8); nenhuma
  fase do Infinito exige a compra.

### 15.4 Comprar (`Profile.buy_guardian(gid) -> String`)

Pura, sem dinheiro: o provedor (§15.5) decide se "pagou"; esta função só registra. Texto vazio
= deu certo. Checagens, nesta ordem, com estes textos exatos:

1. `not Economy.is_paid(gid)` (inclui id desconhecido): `Este guardião não está à venda.`
2. já `unlocked`: artigo maiúsculo + nome + ` já é seu.` (ou ` já é sua.` se `article == "a"`,
   critério do §6). Ex.: `O Curupira já é seu.`
3. senão: `unlocked = true`, devolve `""`. Nível, fragmentos, estrelas, moedas e todo o resto
   **não mudam**.

### 15.5 Provedor de compra (ponto de entrada falso, sem rede)

Mesmo padrão do `AdProvider` (§13.4):

- `PurchaseProvider` (`scripts/purchases/purchase_provider.gd`, `extends RefCounted`):
  `is_available() -> bool` (base: `false`); `purchase(gid: String, on_done: Callable)` (base:
  não faz nada). `on_done(bool)`: `true` = compra concluída.
- `FakePurchaseProvider extends PurchaseProvider` (`fake_purchase_provider.gd`, mesma pasta):
  `var debug := false`; `is_available()` = `debug`; `purchase` chama `on_done(true)` na hora
  **só se** `debug`.
- `main.purchase_provider: PurchaseProvider = FakePurchaseProvider.new()` (injetado, como
  `ad_provider`). Ao abrir a tela Guardiões: `fake.debug = app.settings.debug and
  OS.is_debug_build()`. Resultado: só funciona com **Debug ligado num build de debug**.
- Sem rede, sem SDK, sem plugin, sem permissão Android nova, sem dinheiro; nenhum dado sai do
  aparelho.
- Preço de exibição: `Economy.PRICE_LABELS[gid]` (texto; proposta **`R$ 4,90`**, a confirmar).
  Nunca é cobrado nem enviado a lugar nenhum.

### 15.6 Tela "Guardiões"

Linha do Curupira (as outras linhas não mudam, §12):

| Situação | Linha de dados | Linha extra | Botão |
| --- | --- | --- | --- |
| comprado (`unlocked`) | `Nv N · Poder P · Fragmentos F` (§12) | — | `Evoluir (C)` ou `Máximo` (§12) |
| não comprado, `is_available()` | `Nv N · Poder 1 · Fragmentos F` (**sem** `/10`) | `Emprestado nas fases · R$ 4,90 (compra de teste)` | `Comprar` (ativo só na Progressão) |
| não comprado, sem provedor | `Nv N · Poder 1 · Fragmentos F` | `Emprestado nas fases` | `Emprestado` (desativado) |

- Modo Teste: mesmos textos, botão sempre desativado; nada é chamado (§12).
- Tocar `Comprar`: `purchase_provider.purchase(gid, on_done)`.
  - `on_done(true)` → `buy_guardian(gid)`. Deu certo: salva o perfil (no `read_only`, só em
    memória), mostra `O Curupira agora é seu! Já pode evoluir.` (feminino: `... agora é sua!
    ...`) e redesenha (a linha vira a de comprado). Erro: mostra o texto do §15.4 como erro.
  - `on_done(false)` → `Compra não concluída: nada mudou.`; nada muda.
  - Sem tela de confirmação (compra falsa; a loja real terá a dela).
- **Build de lançamento** (ou Debug desligado): sem preço, sem botão de compra, nenhuma menção
  a dinheiro; o Curupira aparece `Emprestado` e continua jogável em todas as fases dele.

### 15.7 Jogador sem gastar e validador

- Fases com o Curupira na mão: c1-07, c1-08, c1-09, c1-16, c1-19, c2-19, c3-15 (e sandbox
  `curupira_1`, `curupira_2`). Todas jogáveis com ele emprestado em Poder 1; toda fase tem
  solução em Poder 1 com 3★ (RULES 7, 10.1, 10.2). **Nenhuma fase exige pagamento.**
- `simulate_free_player` **nunca compra**. Única diferença: o Curupira não entra em `unlocked`
  das linhas (antes entrava a partir de c2-01). `power["curupira"]` = 1 antes e depois (a
  simulação nunca o evoluía), então `min_power`, `three_stars`, a tabela do §10, a checagem
  10.6 e a saída de `godot.sh validate` ficam **iguais**.

### 15.8 Perfil

- **Sem mudança de formato** no P-Curupira: `FORMAT_VERSION` ficou 3 (a v4 veio depois, do
  P26, só com `[infinito]`, §9).
  Comprado = `desbloqueado=true` em `[guardioes] curupira`.
- Quem já tinha o Curupira desbloqueado (por c1-20 ou por fragmentos), evoluído ou não:
  **continua dono**, com nível, fragmentos e estrelas, sem migração e sem aviso. O carregador
  não força nada no Curupira (só o Caramelo é forçado).
- Migração v0 → v1 (§9.3): o desbloqueio por capítulo usa a tabela nova; legado com o cap. 1
  vencido **não** recebe o Curupira (o v0 não guardava guardiões; nada se perde).
- Perfil novo: Curupira bloqueado (emprestado), como hoje.

## 16. Modo Infinito na interface (P26)

Regras do bloco, liberação e recompensa em `docs/INFINITO.md`. Aqui só a tela. Sem arte.
`last_ids` = id da última fase de cada capítulo de `GAME_CHAPTERS` (de `load_game()`).

### 16.1 Botão na tela Início

`Modo Infinito`, entre `Desafio do Dia` e `Guardiões` (ordem: `Jogar`, `Desafio do Dia`,
`Modo Infinito`, `Guardiões`, `Ajustes`; a mesma posição relativa do P29). Sempre visível e
ativo. Ao tocar, nesta ordem:

1. `m = Infinite.lock_message(profile, inf_current, last_ids)`; `m != ""` → mostra `m` na
   linha de mensagem da Início e fica nela.
2. `LevelLoader.load_infinite(inf_current)` com erro → mostra
   `Modo Infinito indisponível. Atualize o jogo.` (o `error` vai só para o log) e fica.
3. Senão abre a tela de jogo na fase `inf_current`.

### 16.2 Tela de jogo no Infinito

- Título: `Infinito · Fase N` (N = número da fase aberta).
- Como na Progressão: faixa do período, `Evolução: ligada/desligada`, linha de Poder da mão
  (`C P2 · S P1`), `Recorde` (de `inf_stars`), `Dica (N)` (§13.5), posicionar/girar/tirar.
- Some: seletor de modo, fileira de Nv do Teste, ◀ ▶ e qualquer acesso à lista de fases.
- Igual em qualquer modo (Progressão ou Teste): INFINITO §8.

### 16.3 RESOLVER e resultado

- Vitória: `Infinite.record_win(profile, N, stars)` e **salva antes da animação** (fechar o
  app no meio não perde a vitória; no `read_only`, só em memória). Derrota: nada muda, nada
  é salvo. `record_result` da campanha **nunca** é chamado no Infinito (estrelas, liberadas,
  ouro, fragmentos e desbloqueios da campanha não mudam).
- **Vitória** — título = estrelas (como na campanha). Linhas, nesta ordem, cada uma só se
  valer:
  1. `Fase N vencida!`
  2. `+5 moedas` (só se `first`)
  3. `Venceu com guardião evoluído. Desligue a evolução para mais estrelas.` (como §12)
  4. `Você venceu as 300 fases do Infinito!` (`N == TOTAL` e `first`)
  5. `lock_message(profile, N + 1, last_ids)` (`N < TOTAL` e a próxima trancada)

  Botões: `Próxima` (só se `N < TOTAL` e a próxima liberada; abre `N + 1`), `Jogar de novo`
  (mesma fase; não paga de novo, só pode subir o recorde de estrelas), `Voltar`.
- **Derrota** — título `Invadiram a vila!`, linha `Sobrou K invasor(es) de pé.` (texto da
  campanha). Botões: `Tentar de novo` (mesma fase, como na campanha) e `Voltar`.
- `Voltar` (botão, Esc ou Voltar do Android) na tela de jogo do Infinito → tela Início.

### 16.4 Fechar e abrir

O botão `Modo Infinito` sempre abre `inf_current` (§16.1). Depois de vencer a fase N pela
primeira vez, `inf_current = N + 1` já está salvo: fechar e abrir volta na próxima fase não
vencida. Depois da fase 300, abre a 300 (só para rejogar).

Versão de lançamento (§18): onde esta seção e a INFINITO dizem `TOTAL` para o jogo (300 nas
linhas 4–5 do §16.3, no botão `Próxima` e acima), vale `Infinite.total()` (INFINITO §9): 300 no
build normal (texto igual ao de hoje), 200 no lançamento.

## 17. Estrelas como chave de capítulo (P28)

**Padrão: todos os mínimos 0 = a progressão de hoje.** Os valores reais ficam para o Marco
decidir depois do teste com pessoas (só muda o arquivo de dados, sem código).

### 17.1 Dados — `data/capitulos.json`

```json
{"format": 1, "min_stars": {"cap1_mata": 0, "cap2_rio": 0, "cap3_interior": 0}}
```

- Chave = pasta do capítulo que **abre** (último trecho de `GAME_CHAPTERS[b].dir`); valor =
  estrelas mínimas **somadas no capítulo anterior** (`b − 1`). O primeiro capítulo
  (`cap0_prototipo`) está sempre aberto: chave dele, se houver, é ignorada.
- `LevelLoader.load_min_stars(chapters: Array, path := "res://data/capitulos.json") -> Array`:
  um int por capítulo de `chapters` (a lista de `LevelLoader.game_chapters()`, §18), índice =
  `book`; índice 0 sempre 0. Leniente (o jogo nunca trava por este arquivo): arquivo ausente,
  JSON inválido, `format != 1` ou `min_stars` que não é Dictionary → todos 0; chave ausente →
  0; valor que não é número inteiro (o `2.0` do JSON vale 2) ou negativo → 0. Chave de
  capítulo que não está em `chapters` (ex.: `cap3_interior` no lançamento) é ignorada.
- **Validador** (`godot.sh validate`): confere o arquivo — existe, `format` 1, chaves só de
  pastas de `GAME_CHAPTERS` com `b ≥ 1`, valores inteiros de 0 a `3 × nº de fases do capítulo
  b − 1`. Erro = linha `data/capitulos.json: <motivo>` e `RESULTADO: HA PROBLEMAS`.

### 17.2 Regra

Capítulo `b ≥ 1` **aberto** = a primeira fase dele está em `liberadas`. Ele abre quando valem
as duas condições:

1. a **última fase** do capítulo `b − 1` foi vencida (`stars` tem o id, ≥ 1★, como §5.2);
2. `X ≥ Y`, com `X` = soma das estrelas (`stars[id]`, 1–3) das fases do capítulo `b − 1` e
   `Y = clamp(min_stars[b], 0, 3 × nº de fases de b − 1)` (mínimo impossível satura no máximo).

Abrir = acrescentar a primeira fase de `b` ao fim de `liberadas`. As fases seguintes de `b`
continuam liberando em sequência (§7 item 3).

- **Nunca tranca**: nada remove de `liberadas`. Subir um mínimo numa atualização não fecha
  capítulo já aberto; baixar abre na próxima checagem (ao carregar o perfil).
- **Pode abrir depois**: rejogar fases de `b − 1` e subir estrelas abre `b` assim que `X ≥ Y`
  (com a última já vencida), na mesma vitória.
- Ordem: `b = 1, 2, …` numa passada só.
- Só a **Progressão** grava. Modo Teste e Debug: tudo navegável como hoje (§12); a chave não
  aparece.
- **Não olham a chave** (continuam valendo ao vencer a última fase): desbloqueio por capítulo
  (§5.2), dica de capítulo (§13.2), liberação do Infinito (INFINITO §6), simulação do jogador
  sem gastar (§10).

### 17.3 Funções

- `Economy.chapter_stars(stars: Dictionary, ids: Array) -> int` (pura): soma de
  `stars.get(id, 0)` de cada id, cada termo saturado em 0–3.
- `Economy.chapter_key_ok(stars: Dictionary, prev_ids: Array, min_stars: int) -> bool` (pura):
  `prev_ids` não vazio **e** `stars.get(prev_ids.back(), 0) ≥ 1` **e**
  `chapter_stars(stars, prev_ids) ≥ clamp(min_stars, 0, 3 × prev_ids.size())`.
- `Profile.open_chapters(chapters: Array, min_stars: Array) -> Array`: `chapters[b]` = ids do
  capítulo `b`, na ordem de `load_game()`. Para `b = 1 … chapters.size() − 1`, em ordem: se
  `chapters[b]` não é vazio, a primeira fase dele não está em `liberadas` e
  `chapter_key_ok(stars, chapters[b − 1], min_stars[b])` → acrescenta a primeira fase a
  `liberadas`. Devolve os `b` abertos, em ordem. Não mexe em mais nada.
- `record_result` **não muda** (assinatura e passos do §7). Muda só o chamador (interface,
  modo Progressão):
  1. na **última fase de um capítulo** passa `next_id = ""` (quem libera a primeira fase do
     capítulo seguinte passa a ser `open_chapters`);
  2. logo depois de todo `record_result`, chama `open_chapters`;
  3. também ao carregar o perfil (depois de `load_from`, antes da primeira tela; no
     `read_only` fica só em memória).

  Com todos os mínimos 0, `liberadas` fica **idêntica à de hoje**, na mesma ordem: a primeira
  fase do capítulo seguinte entra logo depois da vitória na última, como antes.

### 17.4 Interface (sem arte)

- **Capítulos** (Progressão, sem Debug), capítulo fechado: a 2ª linha do botão é
  `★ X/Y para abrir` quando `Y > 0` e `X < Y`; senão `bloqueado` (como hoje). Ex.:
  `Cap. 2 · O Rio` / `★ 12/40 para abrir`.
- **Resultado** (Progressão, vitória): linhas novas no fim, cada uma só se valer:
  1. `Capítulo aberto: <nome>!` para cada `b` que `open_chapters` abriu nesta vitória **com
     `Y > 0`** (com `Y = 0` nada novo aparece: igual a hoje).
  2. `Faltam N ★ em <nome de b − 1> para abrir <nome de b>.` quando, depois da vitória, a fase
     é do capítulo `b − 1`, a última de `b − 1` está vencida e `b` existe e continua fechado
     (`N = Y − X`). Ex.: `Faltam 8 ★ em A Mata para abrir O Rio.`
- Lista de fases e tela de jogo: sem mudança.

## 18. Versão de lançamento — `launch_chapters` (P28)

Build com **2 capítulos e 9 guardiões** (Protótipo, A Mata, O Rio). O Interior vira
atualização. Desligado = tudo igual a hoje.

### 18.1 Onde liga (um lugar só)

- `project.godot`: `caramelo/launch_chapters` (bool, padrão `false`); ou a feature tag
  `lancamento` da exportação.
- `LevelLoader.is_launch() -> bool`: se `LevelLoader.launch_override >= 0` (static var, padrão
  `-1`; só testes mudam, e voltam para `-1` no fim), devolve `launch_override == 1`; senão
  `ProjectSettings.get_setting("caramelo/launch_chapters", false) or OS.has_feature("lancamento")`.
  Nenhum outro arquivo lê a configuração nem a tag.

### 18.2 O que some (ligado)

| O quê | Como |
| --- | --- |
| Capítulo **O Interior** | `LevelLoader.game_chapters() -> Array` = `GAME_CHAPTERS` sem o índice 3. `load_game()`, tela Capítulos, lista de fases, ◀ ▶, `chapter_last_ids()`, `load_min_stars` e o playtest `all` usam `game_chapters()`. Os índices 0–2 (`book`) não mudam. |
| **ET** e sandbox | o sandbox continua só no Debug (como hoje); o playtest `all` no lançamento é só caps. 0–2 (50 fases), sem sandbox. |
| **Mula, Lobisomem, Mãe-de-Ouro** | `Economy.LAUNCH_HIDDEN = ["mula", "lobisomem", "mae_de_ouro"]`; `Economy.visible_guardians() -> Array` = `GUARDIAN_ORDER` sem eles no lançamento (9, na ordem fixa), igual a `GUARDIAN_ORDER` fora dele. A tela Guardiões mostra só `visible_guardians()`. |
| Desbloqueios e mensagens | `unlocks_after(3)` nunca é chamado (não há cap. 3). No lançamento, `apply_unlocks` **não desbloqueia** os 3 escondidos (nem por fragmentos) e a tela de resultado só anuncia guardiões de `visible_guardians()`. Vencer c2-20 anuncia só o que o §5 já dá (`Cobra Grande`, `Boto`, `Galafuz`) e nenhum texto sobre outro capítulo. |

### 18.3 O que muda (ligado)

- **Última fase do jogo** = c2-20: vale o comportamento de hoje para a última fase do jogo
  (`next_id = ""`), sem texto sobre O Interior.
- **Desafio do Dia**: arquivo `data/daily/<AAAA>_lancamento.json` (DESAFIO §8).
- **Modo Infinito**: 200 fases, as fases 1–200 do mesmo `bloco_1.json` (INFINITO §9).
- **Perfil**: formato v4 igual, sem migração; continua guardando os 12 guardiões. Ao atualizar
  para o build completo, o perfil segue: `open_chapters` (§17.3) abre O Interior ao carregar
  se c2-20 está vencida e a chave vale; o Infinito continua da fase em que estava.
- **Validador e jogador sem gastar**: sem mudança; o validador sempre confere tudo (inclusive
  cap. 3, sandbox e os arquivos do lançamento).

### 18.4 Arquivos do lançamento

| Arquivo | Quem gera |
| --- | --- |
| `data/daily/2027_lancamento.json` | `solver-engineer` (DESAFIO §8) |
| — (Infinito usa `bloco_1.json`, fases 1–200) | nada a gerar; só a conferência da INFINITO §9 |
| `data/capitulos.json`, `data/cartoes.json` | os mesmos nos dois builds |
