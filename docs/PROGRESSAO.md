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
Energia (MD6, 2026-12-09): §19, a implementar no P42. Nível do herói, ★ da carta e habilidade
(pedido do Marco, 2026-12-09, sobre a PROPOSTA_EVOLUCAO_COLECAO aprovada): §20, a implementar
do P43 ao P45. **P43 (2026-12-18) escreveu a MUDANÇA DE REGRA do M1** nos §2, §3, §6, §8, §10 e
§12 (o Poder sai do nível; `Evoluir` e o nível comprado saem; entra a `Ajuda: Poder 2`): cada
seção traz o bloco "a partir do P43b" e, embaixo, o texto que o código segue **até o P43b**. Treino (o antigo Protótipo fora
do caminho principal, D4, P32b): §21. Estrelas do guardião e categoria da carta (Fase J): §22,
**aprovada no OK-P46 (Marco, 2026-12-11)**, a implementar no P46b; substitui partes da §20
(lista no §22.10). Mapa em trilha (P52, só interface; substitui a tela Capítulos e a lista de
fases dos capítulos): §23.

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
| `PRICE_LABELS` | `{"curupira": "R$ 4,90"}` | preço **só de exibição**, nunca cobrado (§15.5; MD4: Curupira **R$ 4,90**, confirmado pelo Marco em 2026-12-18; a Cuca entra com `"R$ 14,90"` no P64, §15.1) |

## 2. Nível → Poder (`power_for_level`)

> **MUDANÇA DE REGRA (P43, M1) — vale a partir do P43b:** **nenhum Poder vem de nível**, de ★ da
> carta, de moeda ou de compra. `power_for_level` sai do jogo (sem chamador; o P43b a remove do
> `economy.gd` ou a deixa só para teste antigo reescrito). As fontes de Poder ficam no §8. O
> texto abaixo vale **até o P43b**.

| Nível | Poder |
| --- | --- |
| ≤ 9 (inclui valores < 1) | 1 |
| 10–19 | 2 |
| ≥ 20 (inclui valores > 30) | 3 |

Fora da faixa 1–30 a função **satura** (não dá erro). O Poder máximo continua 3 (RULES 3.3).
Decisão em `docs/DECISOES.md` (o GDD dizia +1 a cada 5 níveis).

## 3. Custo de nível (`level_cost`)

> **MUDANÇA DE REGRA (P43, M1) — vale a partir do P43b:** **o nível comprado sai.** Moeda nunca
> mais compra nível nem Poder. `level_cost`, `total_cost`, `COST_PER_LEVEL` e `MAX_LEVEL` ficam
> **só para o reembolso** da migração v5 → v6 (§20.6, M6): `moedas += total_cost(1, nivel)`.
> Nenhuma tela mostra custo de nível. O texto abaixo vale **até o P43b** (e as fórmulas continuam
> sendo as do reembolso).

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
   | 0 | Treino (Protótipo, §21) | `saci`, `iara` |
   | 1 | A Mata | `saci`, `batatao`, `boitata` (o `curupira` saiu: é pago, §15) |
   | 2 | O Rio | `iara`, `cobra`, `boto`, `galafuz` |
   | 3 | O Interior | `mula`, `lobisomem`, `mae_de_ouro` |
   | outro | — | `[]` |

   Vale ao **vencer (≥ 1★) a última fase** daquele capítulo no modo Progressão (como as fases
   liberam em sequência, isso implica ter vencido todas). Caramelo + as linhas 1–3 (sem
   repetir) + `PAID_GUARDIANS` = os 12: o caminho principal sozinho dá todos os grátis. O Treino
   (linha 0) só **adianta** Saci e Iara (P32b, §21.5); quem já é dono não é anunciado de novo.
3. **Por fragmentos**: guardião bloqueado **e não pago** com `fragmentos ≥ 10` é desbloqueado
   na hora. Desbloquear **não gasta** fragmentos (só a estrela gasta, §22.3–§22.4) e eles
   continuam acumulando depois do desbloqueio. Guardião pago acumula fragmentos, mas eles
   **nunca** o desbloqueiam (§15.2).
4. Ordem ao aplicar uma vitória (seção 7): a lista `unlocked` traz **primeiro** os
   desbloqueados por fragmentos, **depois** os desbloqueados pelo capítulo. Dentro de cada
   grupo, a ordem é a da "ordem fixa" abaixo. Um guardião aparece uma vez só: se ele cumpre
   os dois na mesma vitória, entra no grupo dos fragmentos. Ex.: vencer c1-20 com a Cobra
   chegando a 10 fragmentos → `["cobra", "batatao", "boitata"]` se o Saci já era seu;
   `["cobra", "saci", "batatao", "boitata"]` se não era.
   **Ordem fixa dos guardiões** (`Economy.GUARDIAN_ORDER`, usada aqui, na tela "Guardiões" e
   no arquivo): `caramelo, saci, iara, curupira, batatao, boitata, cobra, boto, galafuz, mula,
   lobisomem, mae_de_ouro` (Caramelo e depois as linhas da tabela acima, em ordem). A partir do
   P64 a **Cuca** entra no **fim**: `…, mae_de_ouro, cuca` (§15.1).

## 6. Evoluir (gastar moedas)

> **MUDANÇA DE REGRA (P43, M1) — vale a partir do P43b:** **`Evoluir` sai**: `Profile.evolve`, o
> botão `Evoluir (C)`/`Máximo` (tela Guardiões e carta grande do P48) e as mensagens `… subiu
> para o Nv N!` deixam de existir. **Fica** só o texto do item 1 (`O Saci ainda está
> bloqueado.`, `A Iara ainda está bloqueada.`, gênero pelo `article`), que o `raise_star` usa
> (§22.3 item 3) e o §15.3 cita. As moedas passam a comprar só dicas (§13) e, quando existirem,
> estilos visuais (PROPOSTA §4.5). O texto abaixo vale **até o P43b**.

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

> **MUDANÇA DE REGRA (P43, M1) — vale a partir do P43b.** O Poder é sempre um **número único**,
> igual para todos os guardiões da fase:
>
> | Onde | Poder |
> | --- | --- |
> | Modo Teste (campanha, Treino, sandbox) | 1, 2 ou 3 da fileira `Poder: Nv1 Nv2 Nv3` (como hoje) |
> | Progressão: campanha, Treino, sandbox | **1**; **2** com a `Ajuda: Poder 2` ligada |
> | Modo Infinito (qualquer modo, INFINITO §8) | **1**; **2** com a Ajuda ligada |
> | Desafio do Dia | **1** sempre (`Daily.POWER`; a Ajuda nunca aparece) |
> | Prova (P45) | o `power` do JSON da fase, igual para todos que entram |
>
> **Ajuda: Poder 2** (M1; tela no §12):
> 1. **Contador**: `defeats[id]` = derrotas desta fase (`id` da fase; no Infinito, `inf-NNNN`) na
>    **sessão**, só em memória (zera ao fechar o app; nunca vai para o perfil nem para a nuvem).
>    Soma 1 a cada RESOLVER que termina em derrota. Vitória não zera.
> 2. **Aparece** quando `defeats[id] ≥ 2`, na Progressão (campanha, Treino, sandbox) e no
>    Infinito. **Nunca** no Desafio, no modo Teste (lá já existe a fileira de Poder), em Prova ou
>    no `Monte a equipe`.
> 3. **Ligada**: todo guardião posicionado resolve em **Poder 2** (`_resolve_power()` = 2). Poder 3
>    só existe no modo Teste.
> 4. **Desliga** ao abrir qualquer fase (outra fase, `Próxima`, a mesma fase pela trilha); o
>    contador continua. Não desliga sozinha com `Limpar` nem com `Tentar de novo`.
> 5. **Estrelas**: `Rules.stars` com `Economy.power_in_use(2, placements)` → **no máximo ★** (RULES
>    7.1, sem mudança). Recompensas, fragmentos e feitos (§20.8) seguem as regras de sempre com
>    essas estrelas. A dica (§13) continua mostrando a solução em Poder 1.
> 6. Igual para todos e grátis: nada pago liga, adianta ou dispensa a Ajuda.
>
> Saem: `Profile.power_dict`, `evolution`, o botão `Evolução` e a linha de Poder da mão. Fica
> `Economy.power_in_use` (as estrelas). `Rules.resolve`/`Rules.solve` não mudam (recebem número).
> O texto abaixo vale **até o P43b**.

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
| `liberadas` | Array[String] (ids, em ordem de liberação) | `[primeira fase do jogo]` (`p01`); a interface acrescenta `c1-01` ao carregar (§21.3) |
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

### 9.2 Arquivo `user://perfil.cfg` (ConfigFile), versão 6

`save_to` grava sempre `versao=6` (2026-12-31). A v6 acrescenta os convidados e a Cuca em
`[guardioes]` (`Economy.ROSTER`, 16) e as seções `[loja]`, `[presente]`, `[missoes]` e `[passe]`
(fim do bloco). Arquivo v5 ou mais antigo carrega com elas vazias, sem perder nada; valor ruim é
descartado (`LiveState.read`). A v5 trouxe a energia (§19). O bloco começa como na v4: A v3 era igual, sem a seção `[infinito]`; a v2, também sem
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

[loja]
compras=["passe_s1", "apoiador"]
enfeites=["lenco_azul"]
em_uso={"lenco": "lenco_azul", "pelo": "", "borda": ""}
curingas=12

[presente]
ultimo="2027-01-05"
recebidos=3

[missoes]
data="2027-01-05"
ids=["vencer", "sem_dica", "com_saci"]
feito={"vencer": 2}
recebidas=[]

[passe]
temporada="s1"
xp=140
gratis=[1]
premium=[]
extras={"free": 0, "premium": 0}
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

### 9.4 Gravar sem perder o progresso (P71)

- `save_to(path)` grava em `path + ".tmp"`, confere se o arquivo lê de volta com `versao` e só então
  troca pelo definitivo; o anterior bom fica em `path + ".bak"`. Em nenhum momento falta um arquivo
  inteiro no disco. Falhou no meio: o definitivo antigo continua valendo.
- Ao abrir: `.tmp` completo sem definitivo termina a troca (`finish_swap`). `perfil.cfg` ilegível ou sem
  versão válida: recupera o `.bak` (`recover_from`) e avisa `Recuperei seu progresso da última cópia boa.`
  no lugar das mensagens de perfil ilegível da §9.3; sem `.bak` bom, vale a §9.3.
- `read_only` (versão mais nova) continua sem tocar em nada.
- Gravação que falha aparece no Início (`Não consegui salvar seu progresso. Libere espaço no celular.`) até uma gravação dar certo.
- Testes: `tests/test_perfil_seguro.gd`.

## 10. Jogador sem gastar (simulação para o validador)

> **MUDANÇA DE REGRA (P43, M1) — vale a partir do P43b:** como nenhum Poder vem de nível, o
> jogador sem gastar joga **tudo em Poder 1** e **não gasta moedas em nada** (sem `Evoluir`; dica
> e Ajuda ficam fora da simulação, como hoje). `simulate_free_player(entries)` continua pura e
> com a mesma entrada; muda:
> 1. item 1: `power[g] = 1` para todo tipo da mão; `min_power = 1`; sai `levels`;
> 2. item 4 (gastar) **sai**: `coins` só acumula;
> 3. saída: as chaves `id`, `coins`, `power`, `min_power`, `unlocked`, `stars`, `three_stars`
>    (sem `levels`);
> 4. a tabela das 70 fases abaixo deixa de valer (não há Nível); `min_power = 1` em toda fase;
> 5. validador (§11 item 5): a linha de resumo passa a ser
>    `Jogador sem gastar: 3★ em X/Y fases.` (sem `Caramelo NvN (Poder P)` e sem `Poder 2 a partir
>    de`); o item 6 continua igual (com `min_power = 1`, lista toda fase com `boost_power ≥ 2`). A
>    checagem 10.6 e as tags do item 4 não mudam; nenhuma fase muda de resultado.
> O texto abaixo vale **até o P43b**.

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
O Treino (P32b, §21.9) **continua na simulação**, na mesma posição (fases 1–10): ela modela quem
joga o Treino primeiro. Quem pula o Treino tem 300 moedas a menos e o Caramelo chega ao Poder 2
em c2-19, não em c2-09; só informativo (§11 item 7: a checagem 10.6 não reprova por isso).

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
   atuais, espera-se que sejam as 36 fases do jogo com `boost_power` 2: o Caramelo de quem não
   gasta só chega a Poder 2 em c2-09, e todos os outros ficam em Poder 1.
7. **Honestidade sobre a regra 10.6**: enquanto as 3★ exigirem Poder 1 em todo guardião
   posicionado (RULES 7) e toda fase precisar de solução em Poder 1 (RULES 10.1/10.2), a
   checagem do item 4 **nunca reprova uma fase que passou na regra 1**: `recommended_power` é
   1 e `min_power` é ≥ 1. Ela fica como trava para quando uma fase puder exigir Poder > 1
   (ex.: chefes, P21). Quem quiser saber "onde o Poder ajuda" olha o item 6.

## 12. Interface (sem arte)

> **MUDANÇA DE REGRA (P43, M1) — vale a partir do P43b.** Textos exatos:
> - **Tela de jogo, Progressão e Infinito**: saem o botão `Evolução: desligada`/`Evolução: ligada`
>   e a linha de Poder da mão (`C P2 · S P1`; `hand_power_label`). No lugar (mesma fileira
>   `evo_row`), o botão **`Ajuda: Poder 2`**, **invisível** até `defeats[id] ≥ 2` (§8). Alvo de
>   toque ≥ 72 px. Tocar alterna:
>   - liga: botão `Ajuda ligada: Poder 2` (destacado); mensagem
>     `Ajuda ligada: todos em Poder 2, vale 1★ no máximo.`
>   - desliga: botão `Ajuda: Poder 2`; mensagem `Ajuda desligada: todos em Poder 1, vale 3★.`
>   - ao aparecer pela 1ª vez na fase (2ª derrota), a linha de mensagem diz
>     `Travou? A Ajuda: Poder 2 está liberada.`
>   O aviso de Poder do P36 (CARTOES §5.6) passa a ser `Ajuda ligada: vale no máximo ★.`, com a
>   condição "Ajuda ligada **e** algum guardião posicionado".
> - **Resultado**: a linha `Venceu com guardião evoluído. Desligue a evolução para mais estrelas.`
>   vira `Venceu com a Ajuda. Sem ela, vale até 3★.` (vitória com a Ajuda ligada). A linha de
>   recompensa não muda. Feitos e parcerias novos ganham linhas próprias (§20.8).
> - **Modo Teste**: igual a hoje (fileira `Poder: Nv1 Nv2 Nv3`, nada salvo). A mensagem da tela
>   Guardiões no Teste passa a ser `Modo Teste: só consulta.` (o verbo "evoluir" some).
> - **Tela Guardiões** (e carta grande do P48): a linha de dados vira só `Fragmentos F` (bloqueado
>   não pago: `Fragmentos F/10`); saem `Nv N` e `Poder P`. Sai o botão `Evoluir (C)`/`Máximo`:
>   o dono fica só com `Subir estrela (C)`/`Ultimate` (§22.7); bloqueado e pago continuam como no
>   §15.6 e no P48 (`Bloqueado` em texto, `Comprar`, `Emprestado`). O medalhão de Nível da carta
>   (P47/P48) sai; a categoria (★) fica.
> - **Moedas** continuam no topo (`Moedas: N`): servem para dicas (§13).
> O texto abaixo vale **até o P43b**.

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
  da seção 6; salva o perfil se deu certo. A partir do P46b, cada guardião ganha a linha da
  categoria e o dono ganha o botão `Subir estrela (C)` (§22.7, CARTOES §6).
  - **No modo Teste** a tela abre só para consulta, com os mesmos dados do perfil. Abaixo de
    `Moedas: N` aparece a linha `Modo Teste: evoluir só na Progressão.` O botão de cada
    guardião fica **desativado**, com o mesmo texto que teria na Progressão (`Evoluir (C)`,
    `Bloqueado`, `Máximo`, `Comprar` ou `Emprestado`). Tocar não chama `evolve` nem a compra,
    não gasta moedas e não salva nada.
  - **Guardião pago não comprado** (Curupira): linha própria, §15.6.
  - **P48 (Galeria)**: a lista de linhas vira grade de miniaturas + página da carta grande
    (`docs/CARTOES.md` §8). Dados, botões, mensagens e o modo Teste continuam os deste item, do
    §15.6 e do §22.7; só o bloqueado perde o botão desativado `Bloqueado`, que vira uma linha de
    texto `Bloqueado` na carta (DECISOES 2026-12-16).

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
| Última fase de capítulo | +1 por capítulo (4 no jogo atual: Treino, Mata, Rio, Interior; o Treino é opcional, §21.4) | `record_result` passo 5 (§7): vitória (≥ 1★) no modo Progressão, `chapter_done ≥ 0` e `best_stars == 0` antes (primeira vitória). Rejogar não dá de novo. Teste e Desafio do Dia nunca dão. |
| Anúncio (falso, §13.4) | +1 por anúncio terminado | até 3 por data (`ADS_PER_DAY`) |
| Comprar com moedas (§13.3) | +1 por compra | 60 moedas cada |

Sem dica retroativa por capítulos vencidos antes do P25. No jogo atual, quem nunca vê anúncio
nem compra recebe **3 + 4 = 7** dicas grátis na campanha inteira com o Treino, **6** sem ele.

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
estrelas de guardião (1–5★) além do visual (§22.2), recompensa de capítulo em moedas. (O
custo em fragmentos para subir estrela saiu desta lista no OK-P46: §22.) (A recompensa diária saiu desta lista no
P18: o Desafio do Dia dá 10 moedas por estrela, uma vez por data — `docs/DESAFIO.md` §5. As
dicas saíram no P25: §13.) O formato do perfil já guarda `fragmentos` e `estrelas` por
guardião para isso.

## 15. Guardiões pagos (Curupira; Cuca a partir do P64) — Marco, 2026-12-07 e 2026-12-18

"Emprestado nas fases": quem não paga joga **toda** fase que tem o Curupira (ou a Cuca) na mão;
pagar deixa o guardião **seu** (evoluir e coleção). Nenhuma fase exige pagamento. A compra é
**falsa** (§15.5): sem dinheiro, sem rede, só no debug. Nada aqui muda `scripts/rules*.gd` nem
a RULES.

### 15.1 Quais guardiões

- `Economy.PAID_GUARDIANS = ["curupira", "cuca"]` (a Cuca entrou em 2026-12-31, §15.10); `Economy.is_paid(gid) -> bool`
  (`gid in PAID_GUARDIANS`).
- O Curupira continua na ordem fixa (§5.4), no mesmo lugar, e no perfil como os outros.
- **Cuca** (aprovada pelo Marco em 2026-12-18: RULES 4.14 "Vira sapo!"; entra no **P64**, junto
  com a regra e as fases sandbox dela):
  - `PAID_GUARDIANS = ["curupira", "cuca"]`.
  - `GUARDIAN_ORDER` = os 12 de hoje + `cuca` **no fim** (depois de `mae_de_ouro`). Motivo: a
    lista é "Caramelo + linhas de capítulo" e ela não é de capítulo; no fim, as posições dos 12
    não mudam (ordem de `unlocked`, galeria, arquivo).
  - `PRICE_LABELS["cuca"] = "R$ 14,90"` (MD4; só texto de exibição da compra falsa, §15.5).
  - No build de lançamento fica escondida (`LAUNCH_HIDDEN`) enquanto as fases dela não
    estiverem nele (como O Interior, §18.2): nem galeria, nem cartas da Início, nem desbloqueio.
  - Sem arte aprovada, a interface usa letra e cor (`CC`, azul do capuz; RULES 4.14.13), como
    os guardiões antes do P29. A arte, quando vier, é desenho **original do folclore**, nunca o
    do Sítio do Picapau Amarelo, e só pelo `/gerar-arte`.

### 15.2 Como fica dono

- **Só por compra** (§15.4). Não desbloqueia por capítulo (saiu da tabela §5.2) nem por
  fragmentos (§5.3), mesmo com `fragmentos ≥ 10`.
- Dono = `unlocked == true`, o mesmo campo dos outros guardiões. Não há campo novo.
- Vencer c1-20 anuncia só `Saci desbloqueado!` (se o Saci ainda não era seu, §21.5),
  `Batatão desbloqueado!` e `Boitatá desbloqueado!`. Nenhuma linha sobre o Curupira no resultado.
- O mesmo vale para a Cuca (P64): nenhum capítulo a desbloqueia e fragmentos também não.

### 15.3 Emprestado (não comprado)

- Na mão de qualquer fase: igual a todo bloqueado (§5): **Poder 1 sempre** (`power_dict` → 1),
  com evolução ligada ou não.
- **Rende fragmentos** como qualquer guardião (`rewards_for` não muda; também no Desafio e no
  Infinito, §22.5); eles acumulam e ficam com ele depois da compra. Nunca desbloqueiam.
- **Não sobe de estrela** emprestado: `raise_star("curupira")` devolve `O Curupira está
  emprestado: só sobe de estrela quando for seu.`; depois da compra gasta o que juntou, uma
  estrela por toque (§22.3–§22.4).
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
- Preço de exibição: `Economy.PRICE_LABELS[gid]` (texto; MD4: Curupira **`R$ 4,90`**, confirmado
  pelo Marco em 2026-12-18 e igual ao código; Cuca `R$ 14,90`, §15.1).
  Nunca é cobrado nem enviado a lugar nenhum.

**P71, preparação para a compra real** (a base continua sem fazer nada):
- `restore(on_done: Callable)`: devolve por `on_done(Array)` os ids já comprados. `main` chama ao abrir e
  marca cada um como `unlocked`. É o que devolve o Curupira a quem reinstala.
- `price_label(gid) -> String`: preço que a loja informa; base = `Economy.PRICE_LABELS[gid]`.
- `is_test() -> bool` (base `true`): só com `true` a linha mostra `(compra de teste)`.
- Falta só o provedor da Google Play (plugin de cobrança e produto cadastrado na Play Console).

### 15.6 Tela "Guardiões"

Linha do Curupira (as outras linhas não mudam, §12):

| Situação | Linha de dados | Linha extra | Botão |
| --- | --- | --- | --- |
| comprado (`unlocked`) | `Nv N · Poder P · Fragmentos F` (§12) | — | `Evoluir (C)` ou `Máximo` (§12) |
| não comprado, `is_available()` | `Nv N · Poder 1 · Fragmentos F` (**sem** `/10`) | `Emprestado nas fases · R$ 4,90 (compra de teste)` | `Comprar` (ativo só na Progressão) |
| não comprado, sem provedor | `Nv N · Poder 1 · Fragmentos F` | `Emprestado nas fases` | `Emprestado` (desativado) |

A Cuca (P64) usa as mesmas linhas com o preço dela (`Emprestado nas fases · R$ 14,90 (compra de
teste)`) e os textos no feminino pelo `article` (§6): `A Cuca agora é sua! Já pode evoluir.`,
`A Cuca já é sua.`, `A Cuca está emprestada: só sobe de estrela quando for sua.`; a etiqueta
da miniatura (CARTOES §8.2) continua `Emprestado` (texto fixo do P48).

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
- **Cuca** (P64): sem mudança de formato nem versão nova. O perfil passa a ter
  `[guardioes] cuca` porque grava por `GUARDIAN_ORDER`; arquivo antigo sem a linha carrega com o
  padrão (bloqueada, Nv 1, 1★, 0 fragmentos), em silêncio. O P64 confere os testes que comparam
  `to_dict()` ou a lista de guardiões do arquivo (§15.9).

### 15.9 Cuca, Caipora e Boi-bumbá no meta-jogo (Marco, 2026-12-18; P64–P66)

| | Cuca (P64) | Caipora (P65) | Boi-bumbá (P66) |
| --- | --- | --- | --- |
| Regra | RULES 4.14 | RULES 4.15 | RULES 4.16 |
| Tipo | paga (§15.1) | temporada | temporada |
| `GUARDIAN_ORDER` | sim, no fim | não (como o ET, RULES 4.13.11) | não |
| `PAID_GUARDIANS` / preço | sim / `R$ 14,90` | não | não |
| Poder na Progressão | 1 emprestada; dona = Poder do perfil (sem efeito, RULES 4.14.6) | sempre 1 (emprestada) | sempre 1 (emprestado) |
| Onde aparece | só `data/levels/sandbox/cuca_*.json` | só `sandbox/caipora_*.json` | só `sandbox/boi_bumba_*.json` |
| Campanha, Treino, Infinito, Desafio do Dia, banco (`Monte a equipe`) | nunca | nunca | nunca |
| Cartão | CARTOES §2.1 | CARTOES §2.1 | CARTOES §2.1 |

- O Poder dos três não muda nada na resolução; posicionar um deles com Poder > 1 continua
  limitando a ★ (RULES 7.1), como o Curupira e o ET.
- Sandbox não grava nada (estrelas, moedas, fragmentos), então enquanto só existirem lá
  nenhum dos três rende fragmento. A simulação do jogador sem gastar (§10) e o validador não
  mudam: sandbox não entra na simulação.
- Caipora e Boi-bumbá **não** entram em `guardians_screen`, cartas da Início nem perfil antes de
  uma temporada agendada (MD1 C, sorteio diário grátis): esse prompt de temporada é outro.
- Testes que mudam no P64 por causa do `GUARDIAN_ORDER` (sem apagar caso, sem afrouxar;
  registro em DECISOES): `test_economia::test_caramelo_mais_desbloqueios_sao_os_12_guardioes`
  (a união passa a ter 13, com `PAID_GUARDIANS`), `test_galeria` P48-01 (`grid_ids` com `cuca` no
  fim) e P48-02 (lançamento sem `cuca`), `test_guardiao_pago` (Cuca paga, textos femininos),
  e conferir `test_tela_inicial` (as 3 cartas nunca mostram pago emprestado), `test_estrelas`,
  `test_p29_ajustes` (retrato de cada gid da grade: a Cuca sem arte), `test_carta_animada`
  (`ART`), `test_perfil`/`test_salvar_carregar` (`[guardioes] cuca`) e `tools/simulate_stars.gd`.

### 15.10 Como ficou (2026-12-31, jogo completo)

Vale por cima do §15.1 e do §15.9 onde diferem:

- `GUARDIAN_ORDER` continua com os **12** da campanha. A ordem de tela e de perfil é
  `Economy.ROSTER` = os 12 + `cuca, et_varginha, caipora, boi_bumba` (`GUEST_GUARDIANS`).
- Os quatro têm fases próprias (§27) em vez de sandbox, então rendem fragmentos, aparecem na tela
  Guardiões e, donos, evoluem. ET, Caipora e Boi-bumbá ficam do jogador por fragmentos ou pelo
  passe; a Cuca, só por compra. Continuam fora de campanha, Treino, Infinito e Desafio.
- A compra passa pela porta dos responsáveis (MONETIZACAO §5); com a loja desligada vale o caminho
  antigo do §15.5.
- Na versão de lançamento nenhum dos quatro existe.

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

A partir do P42, entre os passos 2 e 3 entra o gasto de 1 energia por entrada (§19.7); os
passos 1 e 2 nunca gastam.

P51 (CARTOES §9): a Início muda de forma; o botão continua `Modo Infinito`, com os passos acima
sem mudança, logo depois da faixa `Desafio do Dia` e antes de `Guardiões` (agora na barra de
baixo). Trancado, a linha de estado do botão mostra o `lock_message` (CARTOES §9.5).

### 16.2 Tela de jogo no Infinito

- Título: `Infinito · Fase N` (N = número da fase aberta).
- Como na Progressão: faixa do período, `Evolução: ligada/desligada`, linha de Poder da mão
  (`C P2 · S P1`), `Recorde` (de `inf_stars`), `Dica (N)` (§13.5), posicionar/girar/tirar.
- Some: seletor de modo, fileira de Nv do Teste, ◀ ▶ e qualquer acesso à lista de fases.
- Igual em qualquer modo (Progressão ou Teste): INFINITO §8.

### 16.3 RESOLVER e resultado

- Vitória: `Infinite.record_win(profile, N, stars, used)` (`used` = tipos posicionados) e
  **salva antes da animação** (fechar o app no meio não perde a vitória; no `read_only`, só em
  memória). Derrota: nada muda, nada é salvo. `record_result` da campanha **nunca** é chamado
  no Infinito (estrelas, liberadas, ouro e desbloqueio por capítulo da campanha não mudam); os
  fragmentos e o desbloqueio por fragmentos vêm só do `record_win` (§22.5).
- **Vitória** — título = estrelas (como na campanha). Linhas, nesta ordem, cada uma só se
  valer:
  1. `Fase N vencida!`
  2. `+5 moedas` (só se `first`), com a parte dos fragmentos quando houver: `+5 moedas · +1
     fragmento (Caramelo, Saci)` (§22.7 item 1); logo depois, `<Nome> desbloqueado!` /
     `desbloqueada!` por id de `unlocked` e `<Nome> pode subir para <Categoria>!` (§22.7 itens
     2 e 3)
  3. `Venceu com guardião evoluído. Desligue a evolução para mais estrelas.` (como §12)
  4. `Você venceu as 300 fases do Infinito!` (`N == TOTAL` e `first`)
  5. `lock_message(profile, N + 1, last_ids)` (`N < TOTAL` e a próxima trancada)

  Botões: `Próxima` (só se `N < TOTAL` e a próxima liberada; abre `N + 1`), `Jogar de novo`
  (mesma fase; não paga de novo, só pode subir o recorde de estrelas), `Voltar`.
- **Derrota** — título `Invadiram a vila!`, linha `Sobrou 1 invasor de pé.` /
  `Sobraram K invasores de pé.` (CARTOES §7.8, P68). Botões: `Tentar de novo` (mesma fase, como na campanha) e `Voltar`.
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
  estrelas mínimas **somadas no capítulo anterior** (`b − 1`). Os dois primeiros (`cap0_prototipo`,
  o Treino, e `cap1_mata`) estão sempre abertos (§21.3): a chave `cap0_prototipo`, se houver, é
  ignorada; a `cap1_mata` continua lida por `load_min_stars`, mas **não tem efeito** e o
  validador só a aceita com valor 0.
- `LevelLoader.load_min_stars(chapters: Array, path := "res://data/capitulos.json") -> Array`:
  um int por capítulo de `chapters` (a lista de `LevelLoader.game_chapters()`, §18), índice =
  `book`; índice 0 sempre 0. Leniente (o jogo nunca trava por este arquivo): arquivo ausente,
  JSON inválido, `format != 1` ou `min_stars` que não é Dictionary → todos 0; chave ausente →
  0; valor que não é número inteiro (o `2.0` do JSON vale 2) ou negativo → 0. Chave de
  capítulo que não está em `chapters` (ex.: `cap3_interior` no lançamento) é ignorada.
- **Validador** (`godot.sh validate`): confere o arquivo — existe, `format` 1, chaves só de
  pastas de `GAME_CHAPTERS` com `b ≥ 1`, valores inteiros de 0 a `3 × nº de fases do capítulo
  b − 1`; `cap1_mata` só com 0 (P32b; motivo `cap1_mata não tem efeito (A Mata abre sempre); use
  0`). Erro = linha `data/capitulos.json: <motivo>` e `RESULTADO: HA PROBLEMAS`.

### 17.2 Regra

Capítulo `b ≥ 1` **aberto** = a primeira fase dele está em `liberadas`. A Mata (`b = 1`) está
sempre aberta desde o P32b (§21.3); para ela as condições abaixo nunca chegam a ser usadas
(`c1-01` já está em `liberadas`). Os outros capítulos abrem quando valem as duas condições:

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
  4. (P32b) antes de `open_chapters`, nos dois momentos acima, `ensure_open` abre a A Mata
     (§21.3).

  Com todos os mínimos 0, `liberadas` fica **idêntica à de antes do P28**, na mesma ordem: a
  primeira fase do capítulo seguinte entra logo depois da vitória na última, como antes (desde o
  P32b, com `c1-01` já na segunda posição, §21.3).

### 17.4 Interface (sem arte)

A partir do P52 a tela Capítulos sai: a mesma linha vai para a faixa do capítulo na trilha e o
portão ganha desenho próprio (§23.3).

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

Build com **2 capítulos e 9 guardiões** (A Mata, O Rio), **mais o Treino** (§21.7). O Interior
vira atualização. Desligado = tudo igual a hoje.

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
| Desbloqueios e mensagens | `unlocks_after(3)` nunca é chamado (não há cap. 3). No lançamento, `apply_unlocks` **não desbloqueia** os 3 escondidos (nem por fragmentos) e a tela de resultado só anuncia guardiões de `visible_guardians()`. Vencer c2-20 anuncia só o que o §5 já dá (`Iara`, se ainda não era sua, `Cobra Grande`, `Boto`, `Galafuz`) e nenhum texto sobre outro capítulo. |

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

## 19. Energia (MD6, Marco 2026-12-09) — especificada, implementar no P42

"Energia de forma correta" aqui quer dizer: um limite leve para **entrar** no Modo Infinito,
que nunca corta uma partida no meio, nunca toca na campanha e nunca vira venda. Restrição do
Marco, inegociável: **a campanha e o Treino nunca gastam energia.**

Determinismo: todas as funções são puras. O tempo entra por parâmetro (`now`, segundos Unix,
inteiro) e a data também (`"AAAA-MM-DD"`, a mesma do Desafio). Só a interface (`main.gd` ou a
tela) lê `Time.get_unix_time_from_system()` e `Time.get_date_string_from_system()`. Nada de
energia em `scripts/rules*.gd`, `level_loader.gd`, solucionador, gerador ou validador.

### 19.1 Onde gasta

| Onde | Custo |
| --- | --- |
| Campanha (`Jogar`), em qualquer modo (Progressão ou Teste) | **0, nunca** |
| Treino (Protótipo, P32b, §21) | **0, nunca** |
| Monte a equipe (P39; antes "Treino de equipe", §21.10) e Provas (§20.5) | 0 |
| Sandbox e Debug | 0 |
| Desafio do Dia | **0, nunca** (`ENERGY_COST_DAILY`; confirmado pelo Marco em 2026-12-09) |
| **Modo Infinito** | **1 por entrada** (`ENERGY_COST_INFINITE`), não por fase (§19.7) |

Por que o Desafio fica fora: ele já tem **uma tentativa por data** (DESAFIO §5). Energia ali não
limita nada; só faria quem gastou a energia no Infinito perder a tentativa do dia, a sequência
(DESAFIO §4) e o sorteio diário que nasce dela (MD1, opção C).

### 19.2 Constantes (`scripts/progress/energy.gd`, `class_name Energy`)

| Constante | Valor | Uso |
| --- | --- | --- |
| `ENERGY_MAX` | 5 | teto; toda soma **satura** em 5 |
| `ENERGY_REGEN_SECONDS` | 1800 | +1 a cada 30 min |
| `ENERGY_COST_INFINITE` | 1 | por entrada no Infinito |
| `ENERGY_COST_DAILY` | 0 | Desafio do Dia (§19.8) |
| `ENERGY_ADS_PER_DAY` | 2 | anúncios de energia por data |
| `ENERGY_PER_AD` | 1 | energia por anúncio terminado |

### 19.3 Estado no perfil

| Campo | Tipo | Padrão |
| --- | --- | --- |
| `energy` | int 0–5 | 5 |
| `energy_anchor` | int ≥ 0 (segundos Unix de onde conta a próxima recarga; 0 = ainda sem relógio) | 0 |
| `energy_ad_date` | String `"AAAA-MM-DD"` ou `""` | `""` |
| `energy_ad_count` | int 0–2 (anúncios de energia na data `energy_ad_date`) | 0 |

O contador de anúncios de energia é **separado** do das dicas (`ad_date`/`ad_count`, §13.4).

### 19.4 Recarga — `Energy.refresh(energy: int, anchor: int, now: int) -> Dictionary`

Devolve `{"energy": int, "anchor": int}`, nesta ordem (a primeira que valer):

1. `now ≤ 0` (relógio inválido): nada muda.
2. `energy ≥ 5`: `energy = 5`, `anchor = now`.
3. `anchor == 0` ou `now < anchor` (sem relógio ainda, ou **relógio voltou**): `anchor = now`,
   energia igual (nada ganha, nada perde).
4. `k = (now − anchor) / 1800` (divisão inteira). Se `energy + k ≥ 5`: `energy = 5`,
   `anchor = now`. Senão `energy += k`, `anchor += k × 1800` (guarda a fração de 30 min já
   passada).

Propriedades (testadas): nunca diminui a energia; nunca passa de 5; **idempotente**
(`refresh` duas vezes com o mesmo `now` = uma vez); a ordem das chamadas no meio do caminho não
muda o resultado final.

`Energy.seconds_to_next(energy, anchor, now) -> int`: aplica `refresh`; com 5 → `0`; senão
`1800 − (now − anchor)` (de 1 a 1800).

### 19.5 Gastar e ler (`Profile`)

- `Profile.energy_now(now) -> int`: aplica `refresh` e grava no perfil; devolve `energy`.
- `Profile.spend_energy(now, cost) -> bool`, nesta ordem: (1) `refresh` e grava; (2) `cost ≤ 0`
  → `true`, nada mais muda; (3) `energy < cost` → `false`, nada mais muda; (4) `energy -= cost`,
  `true`. Gastar com 5 já começa a contar a recarga a partir de agora (o passo 2 do §19.4 pôs
  `anchor = now`).
- A interface salva o perfil logo depois de gastar (no `read_only`, só em memória).

### 19.6 Anúncio com recompensa (só o ponto de entrada falso do P25)

- `Energy.can_watch_ad(profile, date_str, now) -> bool` = verdadeiro **só se** todas valem:
  (1) `Calendar.is_valid(date_str)`; (2) a energia depois do `refresh` é < 5; (3)
  `date_str > energy_ad_date` (texto; `""` é menor que qualquer data) **ou** `date_str ==
  energy_ad_date` e `energy_ad_count < 2`. Data anterior à gravada → falso (relógio voltou:
  não zera o limite).
- `Profile.reward_energy_ad(date_str, now) -> String`: aplica `refresh`. Energia 5 →
  `Energia cheia.`; senão, `can_watch_ad` falso → `Anúncios de energia de hoje acabaram.`; nos
  dois casos nada muda. Senão: data diferente da gravada → `energy_ad_date = date_str`,
  `energy_ad_count = 0`; depois `energy_ad_count += 1`, `energy = min(5, energy + 1)`; se chegou
  a 5, `anchor = now` (senão a âncora fica: a fração já passada não se perde); devolve `""`.
- A interface só chama depois de `on_done(true)` do `AdProvider`; `on_done(false)` →
  `Anúncio não terminou: sem energia.` e nada muda. `is_available()` é falso fora do Debug em
  build de debug (§13.4): **no build de lançamento só existe a recarga natural.**

### 19.7 Interface (sem arte nova)

**Tela Início.** Logo abaixo do botão `Modo Infinito`, uma linha: `Energia N/5` (cheia) ou
`Energia N/5 · +1 em M min` (M = `ceil(seconds_to_next / 60)`, de 1 a 30). A linha some
enquanto o Infinito está trancado (`lock_message ≠ ""`). Atualiza ao mostrar a Início e a cada
30 s (um `Timer` da interface). Texto parado: sem segundos, sem vermelho, sem piscar, sem som,
sem notificação e sem selo no ícone do app. Desde o P51 a linha é o rótulo de estado dentro do
botão `Modo Infinito` (CARTOES §9.5); o mesmo `Timer` também atualiza a faixa do Desafio.

**Tocar em `Modo Infinito`** (§16.1), nesta ordem:
1. `lock_message ≠ ""` → como hoje; **não gasta**.
2. `load_infinite` com erro → como hoje; **não gasta**.
3. `spend_energy(now, 1)`: `false` → abre o painel `Sem energia` (não abre o tabuleiro);
   `true` → salva o perfil e abre a fase `inf_current`. Começa a **sessão do Infinito**.

**Sessão do Infinito** = do passo 3 até a tela de jogo do Infinito voltar para a Início
(botão `Voltar`, Esc ou Voltar do Android) ou o processo do app acabar. Dentro da sessão nada
gasta: `Próxima`, `Jogar de novo`, `Tentar de novo`, dica, Ajustes, mandar o app para segundo
plano e voltar. A sessão não é gravada: fechar o app (ou o sistema matar o app em segundo plano)
encerra a sessão, e a próxima entrada gasta 1. Derrota não devolve energia; vitória não dá.

**Painel `Sem energia`** (na Início), de cima para baixo:
1. título `Sem energia`;
2. `Energia 0/5 · +1 em M min`;
3. `A campanha e o Desafio do Dia não gastam energia.`;
4. botão `Ver anúncio: +1 energia`, **só se** `ad_provider.is_available()`; com
   `can_watch_ad` falso, fica **desativado** com o texto `Anúncios de energia de hoje acabaram`;
5. botão `Voltar`.

Anúncio que deu certo: salva, **fecha o painel** e mostra `Você ganhou 1 energia. Toque em Modo
Infinito para jogar.`; **não** entra sozinho. O painel não tem gemas, moedas, preço nem compra.

### 19.8 Variante não adotada (registro)

O Marco confirmou o Desafio sem energia (DECISOES 2026-12-09). **Não implementar** o texto
abaixo; ele fica só para o caso de a decisão mudar um dia.

`ENERGY_COST_DAILY = 1`, com três regras: (a) gasta no **primeiro toque em RESOLVER** do dia,
junto do `record_attempt` e salvo antes da animação (abrir e sair sem resolver não gasta); (b)
**energia 0 não bloqueia**: a tentativa acontece de graça, com a linha `Sem energia: a
tentativa de hoje é de graça.`; (c) o painel `Sem energia` nunca abre a partir do Desafio. Sem
(b), a variante quebraria a sequência de quem jogou o Infinito antes; por isso a recomendação
é 0.

### 19.9 Relógio, offline e casos de borda

| Caso | Regra |
| --- | --- |
| Sem rede | nada muda: tudo é local, a recarga conta pelo relógio do aparelho |
| Relógio adiantado | enche até 5 na hora. **Aceito**: teto 5, nada pago, nada a ganhar além de entrar no Infinito |
| Relógio atrasado (`now < anchor`) | nada ganha, nada perde; `anchor = now` (quem corrige um relógio que estava adiantado espera no máximo 30 min, nunca dias) |
| Relógio inválido (`now ≤ 0`) | `refresh` não muda nada; o gasto usa a energia que está gravada |
| Data do anúncio voltou | não zera o limite (§19.6) |
| App fechado no meio da sessão | a energia já foi salva no gasto; a sessão acaba (§19.7) |
| Perfil `read_only` | tudo funciona em memória; `save_to` já recusa |
| Dois aparelhos | cada um tem a sua energia (§19.10); aceito |

### 19.10 Perfil, migração e conta

- Seção nova `[energia]`: `atual`, `ancora`, `anuncio_data`, `anuncio_qtd`, na **próxima
  versão livre** do `FORMAT_VERSION` quando o P42 entrar (v5 se vier antes da Coleção, que é o
  recomendado; DECISOES 2026-12-09).
- Migração da versão anterior: **silenciosa**, `atual = 5`, `ancora = 0`, `anuncio_data = ""`,
  `anuncio_qtd = 0`; nenhum outro campo muda (o `to_dict()` do migrado só difere do lido nesses 4).
- Ao carregar: `atual` não int → 5, satura 0–5; `ancora` não int ou < 0 → 0; `anuncio_data`
  não String ou data inválida → `""`; `anuncio_qtd` não int → 0, satura 0–2; se `anuncio_data`
  ficou `""`, `anuncio_qtd = 0`. Carregar **não** aplica `refresh` (a carga continua pura; a
  primeira leitura da interface aplica).
- `to_dict()` inclui os 4 campos.
- Conta (CONTA §4.4): `[energia]` é **"do aparelho"**, fora do `syncable` (não sobe, não junta).

### 19.11 Dinheiro e outras fontes

- **Gemas nunca compram energia** (PLANO_MONETIZACAO §6.4 continua valendo; e gemas só existem
  na F3b). Recarga com gemas seria "pagar para jogar mais", num jogo de acesso provável por
  crianças.
- **Moedas não compram energia.** Passe, sorteio, presente do dia, nível do herói, feitos e
  compras não dão energia.
- **Caramelo Apoiador** (F3a, quando houver ordem): o botão vira `Pegar: +1 energia`, sem
  anúncio, **com o mesmo limite de 2 por data**. Não passa do teto que o jogador grátis alcança
  vendo anúncio.

### 19.12 Validador e jogador sem gastar

Nada muda: a simulação (§10) não usa o Infinito, e nenhuma fase passa a depender de energia.

### 19.13 Casos de teste mínimos (P42, ≥ 18)

Notação: `(energia, âncora, now) → (energia, âncora)`; `R = 1800`.

1. **Recarga básica**: `(2, 1000, 4600)` → `(4, 4600)`; `(2, 1000, 4599)` → `(3, 2800)`.
2. **Enche e para**: `(3, 1000, 1000 + 10R)` → `(5, 1000 + 10R)`.
3. **Cheia reinicia a âncora**: `(5, 50, 9000)` → `(5, 9000)`; gastar 1 → `(4, 9000)`;
   `now = 10799` → 4; `now = 10800` → 5.
4. **Relógio atrasado**: `(1, 10000, 5000)` → `(1, 5000)`; depois `now = 6800` → `(2, 6800)`.
5. **Relógio adiantado**: `(0, 10000, 96400)` → `(5, 96400)`.
6. **Idempotente**: `refresh(refresh(x, t), t) == refresh(x, t)` para os casos 1–5.
7. **Âncora 0 (migrado ou editado)**: `(5, 0, 7000)` → `(5, 7000)`; `(3, 0, 7000)` → `(3, 7000)`.
8. **Relógio inválido**: `(2, 1000, 0)` → `(2, 1000)`.
9. **Gastar sem energia**: `(0, t − 100)`, `spend_energy(t, 1)` → `false`, energia 0, âncora
   `t − 100`.
10. **`seconds_to_next`**: `(3, 1000, 1060)` → 1740 (`Energia 3/5 · +1 em 29 min`); `(3, 1000,
    2799)` → 1 (`+1 em 1 min`); cheia → 0 (`Energia 5/5`).
11. **Cinco entradas**: perfil novo, Infinito liberado: 5 entradas abrem a fase; a 6ª abre `Sem
    energia`; `Próxima`, `Jogar de novo` e `Tentar de novo` na mesma sessão não gastam.
12. **Campanha, Treino e Desafio nunca gastam**: com energia 0, `Jogar`, a fase do Treino e o
    `Desafio do Dia` abrem e resolvem normalmente; a energia continua 0.
13. **Trancado ou com erro não gasta**: A Mata não vencida → mensagem de hoje, energia igual;
    `load_infinite` com erro → mensagem de hoje, energia igual.
14. **Anúncio**: energia 0, data D: 1º e 2º anúncios → 1 e 2; o 3º → `Anúncios de energia de
    hoje acabaram.`; data D − 1 → recusa; data D + 1 → aceita; energia 5 → `Energia cheia.`;
    anúncio com energia 3 e âncora a 1000 s atrás não mexe na âncora. O limite das dicas
    (`ad_count`) não muda.
15. **Migração**: perfil da versão anterior → `[energia]` com `5, 0, "", 0`; `to_dict()` só
    difere nesses 4; a mesma entrada dá o mesmo perfil.
16. **Carga com valores ruins**: `atual=9` → 5; `atual="x"` → 5; `ancora=-3` → 0;
    `anuncio_qtd=7` → 2; `anuncio_data="2027-13-40"` → `""` e `anuncio_qtd = 0`.
17. **`read_only`**: gastar e ganhar mudam só a memória; o arquivo fica intacto.
18. **Varredura**: `scripts/progress/energy.gd` não contém `Time`, `randi` nem rede;
    `scripts/rules*.gd` não contém `energy`/`energia`; nenhum arquivo de compra, gema ou loja
    chama `spend_energy`, `reward_energy_ad` ou escreve `energy`.
19. **Lançamento**: com `launch_chapters` ligado e sem provedor de anúncio, o painel mostra só a
    contagem, a linha da campanha e `Voltar`.

### 19.14 Energia desligada na versão da loja (P71)

`main.energy_on()` = `not feature_check.call("lancamento")`. Sem anúncio real, a energia só faria a
pessoa esperar, sem nada em troca. Desligada: entrar no Infinito não gasta, o painel não abre, e a
linha do botão mostra `Fase N de 200`. O perfil guarda a energia como antes. O caso 19 da §19.13 vale
de novo quando a energia voltar.

## 20. Nível do herói, ★ da carta e habilidade — regra em vigor a partir do P43b (texto do P43, 2026-12-18), com a §22 por cima

> **Estado (P43, 2026-12-18):** esta seção deixa de ser "especificada" e passa a ser **regra em
> vigor a partir do P43b**, **depois de aplicada a §22.10** (a §22 substitui a §20 onde conflitam,
> decisão do Marco de 2026-12-10). O que vale no P43b, item por item:
> - **Vale**: princípio 1 (só jogar dá fragmento, ★ e porta de Prova; dinheiro nunca); princípio 2
>   (tudo em Poder 1, exceto a `Ajuda: Poder 2`, §8); 20.1 (fontes; Infinito e Desafio já entraram
>   no P46b, §22.5); **feitos e parcerias** (§20.8, lista exata); 20.5 nos pontos "onde vale" e
>   "nunca vale"; 20.6 (perfil v6: `feitos`, `parcerias`, reembolso do `nivel`, `evolucao`
>   descartada); 20.7 casos 8, 9 (a Prova abre no Ouro), 10 (sem o "Nv calculado 15": fica
>   `nivel` reembolsado, 1.750 moedas, `feitos = {}`, `parcerias = []`), 11 e 12 (sem
>   `level_ups`).
> - **Não vale (caiu na §22.10)**: princípio 3 ("fragmentos nunca gastos"); 20.2 (`hero_level`,
>   tabela de Nv); 20.3 (`level_ups`, `COINS_PER_HERO_LEVEL`); 20.4 (★ calculada,
>   `card_stars`); 20.5 `ability_level`/"Habilidade N" (a porta da Prova é a categoria: Ouro abre
>   Poder 2, Platina abre Poder 3, D3 do §22.12); 20.7 casos 1–7 (reescritos na §22.8).
> - Com o M1 e a §22 juntos **não existe mais Nível** de guardião (nem comprado, nem calculado): a
>   carta mostra a categoria (★) e os fragmentos. "Nível do herói" fica só como nome histórico do
>   P43.
> - A habilidade continua **valendo só nas Provas** (P45). Curupira, ET, Cuca (e, no sandbox,
>   Caipora e Boi-bumbá): o Poder não muda nada na regra deles; a carta diz
>   `O golpe do <Nome> é o mesmo em toda categoria.` (CARTOES §11).

Pedido do Marco (2026-12-09): "ter nivel que hero vai ganhando e tal, upar habilidade tbm".
Encaixe na `docs/PROPOSTA_EVOLUCAO_COLECAO.md` **aprovada** (C + B2 agora, D depois; M1: o
Poder sai do nível e vira a "Ajuda: Poder 2"). Esta seção acrescenta o **nível que sobe
jogando** e a **habilidade que sobe**, sem mudar a resolução. **Até o P43b entrar, valem os §2,
§3, §6 e §8 como estão.**

> **Fase J (decisão do Marco, 2026-12-10):** a §22 (aprovada no OK-P46, 2026-12-11) substitui esta
> seção onde as duas conflitam: fragmentos passam a ser gastos, o nível calculado (20.2–20.3) e a ★
> calculada (20.4) caem. O que cai, fica ou muda, item por item: §22.10.

Princípios (não mudam):
1. Nível, ★ da carta e habilidade vêm **só de jogar**. Dinheiro, gemas, moedas, anúncio,
   passe, sorteio e compra de guardião **nunca** dão fragmento, nível, ★ de carta ou habilidade.
2. Nada disso muda campanha, Treino, Monte a equipe, Infinito ou Desafio: lá todo guardião
   posicionado resolve em **Poder 1**, exceto a "Ajuda: Poder 2" do M1 (igual para todos,
   depois de 2 derrotas, vale no máximo ★). Goldens, as 70 fases, solucionador e validador
   ficam intocados.
3. **Nenhuma moeda nova**: o nível é **calculado** dos fragmentos do guardião, que já existem,
   nunca são gastos e já têm regra de merge (CONTA §4.2).

### 20.1 Experiência = fragmentos

| Fonte (só o que é novo paga) | Fragmentos | Para quem |
| --- | --- | --- |
| Estrela nova numa fase da campanha ou do Treino | 1 por estrela nova | cada tipo posicionado (§4, já existe) |
| Fase nova vencida no Infinito | 1 | cada tipo posicionado (M7, novo) |
| Feito novo, em qualquer vitória (campanha, Treino, Infinito, Desafio) | bronze 2 · prata 3 · ouro 5 | o guardião do feito (M8, novo; o DESAFIO §5 ganha esta exceção na C1) |
| Parceria nova do Álbum | 2 + 2 | o Caramelo e o parceiro (PROPOSTA §4.3) |

Rejogar sem nada novo não dá nada. Guardião emprestado (bloqueado ou pago não comprado) ganha
igual (M4). O desbloqueio por 10 fragmentos (§5.3) não muda.

### 20.2 Nível — `Economy.hero_level(fragments: int) -> int`

Custo para subir do nível `n` ao `n + 1`: **2** (n = 1–4), **3** (n = 5–14), **4** (n = 15–29).
Acumulado `Economy.fragments_for_level(n)`:

| Nv | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 | 10 | 11 | 12 | 13 | 14 | 15 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| Fragmentos | 0 | 2 | 4 | 6 | 8 | 11 | 14 | 17 | 20 | 23 | 26 | 29 | 32 | 35 | 38 |

| Nv | 16 | 17 | 18 | 19 | 20 | 21 | 22 | 23 | 24 | 25 | 26 | 27 | 28 | 29 | 30 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| Fragmentos | 42 | 46 | 50 | 54 | 58 | 62 | 66 | 70 | 74 | 78 | 82 | 86 | 90 | 94 | 98 |

`hero_level(f)` = maior `n` de 1 a 30 com `fragments_for_level(n) ≤ f`; `f < 0` → 1; acima de
98 → 30 (satura). Ritmo: uma fase nova em 3★ dá 3 fragmentos a cada tipo usado ≈ 1 nível no
começo. A tabela é ponto de partida: a ferramenta da C4 (P43c) calibra para que **todo
guardião chegue ao Nv 30 sem pagar** na campanha + Infinito (no lançamento, caps. 0–2 + 200
fases), Curupira emprestado incluído; a mudança de número vai para DECISOES.

### 20.3 Subiu de nível

- Toda função que soma fragmentos (`record_result`, `Infinite.record_win`, feitos, parcerias)
  compara `hero_level` antes e depois, por guardião, e devolve `level_ups: Array` de
  `{gid, from, to}` na ordem fixa (§5.4).
- **`COINS_PER_HERO_LEVEL = 10`**: `coins += 10 × (to − from)` para cada item. Sem moedas
  retroativas: na migração o nível aparece calculado, sem pagar os níveis que já tinha.
- Tela de resultado, uma linha por guardião que subiu: `Saci subiu para o Nv 7! +10 moedas`
  (subiu 2: `Saci subiu para o Nv 9! +20 moedas`). Com ★ de carta nova, linha a mais:
  `Carta do Saci: ★3! Habilidade 2 aprendida.`
- Merge (CONTA): moedas pelo livro; o mesmo nível subido em dois aparelhos offline paga duas
  vezes (a favor do jogador, aceito como o resto da CONTA §4.5).

### 20.4 ★ da carta (substitui os 10/30/60/100 do M8 como ponto de partida)

| ★ | Exige (acumulado) | Desbloqueia (só visual ou som, PROPOSTA §4.3) |
| --- | --- | --- |
| 1 | carta existe | golpe base completo |
| 2 | **Nv 5** | moldura de prata + pose de vitória |
| 3 | **Nv 10** + feito bronze | golpe caprichado + **Habilidade 2** |
| 4 | **Nv 20** + feito prata | grito com voz + 2º estilo de cor + **Habilidade 3** |
| 5 | **Nv 30** + feito ouro | moldura lendária animada + finalizador |

`Economy.card_stars(fragments, feats: Array) -> int` = maior ★ cujas exigências e as de todas
as ★ abaixo valem. O resultado é gravado no campo `estrelas` do guardião (recalculado ao
carregar e depois de cada ganho).

### 20.5 Habilidade

- `Economy.ability_level(card_stars) -> int` = 1 (★1–2), 2 (★3), 3 (★4–5).
- **O que é**: o Poder da RULES 3.3 daquele guardião (dano de guardião = multiplicador ×
  Habilidade; dano de ambiente continua 1). A resolução não sabe de habilidade: recebe Poder,
  como hoje.
- **Onde vale: só nas Provas daquele guardião** (modelo D, PROPOSTA §2). A Prova traz o Poder no
  JSON (`"power": {"saci": 2}`), igual para todo mundo que entra, e só abre para quem tem a
  habilidade: Provas 1 e 2 com Habilidade 2 (Poder 2), Prova 3 com Habilidade 3 (Poder 3). As
  estrelas da Prova comparam com o Poder **da fase** (ajuste da RULES 7 escrito na C6, com
  "MUDANÇA DE REGRA").
- **Quando** (Marco, 2026-12-09): piloto com **3 Provas do Caramelo logo depois da tela Coleção**
  (P45), sem esperar o banco. As Provas dos outros guardiões esperam o relatório do piloto e o
  banco (M5).
- **Nunca vale** na campanha, no Treino, no Monte a equipe, no Infinito nem no Desafio.
- Curupira, ET e Cuca: o Poder não muda nada na regra deles; a habilidade é a mesma em todo nível
  (e em toda categoria). A carta diz com franqueza, pelo texto do §22.10 (P43):
  `O golpe do Curupira é o mesmo em toda categoria.` (ET e Cuca iguais, `do`/`da` pelo `article`;
  Caipora e Boi-bumbá também, no sandbox); as Provas deles são só quebra-cabeças difíceis.
- Antes das Provas existirem, a carta mostra no verso a frase do que a habilidade faz na Prova
  (CARTOES §11); `Habilidade 2 aprendida.` caiu com o `ability_level` (§22.10). O botão `Provas`
  só aparece no guardião que tem Provas no jogo.

### 20.6 Perfil

- Nível **não é gravado** (calculado). O campo `nivel` (comprado, §3) sai na migração da
  Coleção com **reembolso exato** `total_cost(1, nivel)` em moedas (M6); `nivel+` sai do livro
  da CONTA na mesma migração.
- `feitos` (Dictionary gid → Array de ids) entra na mesma migração, na próxima versão livre
  depois da energia (DECISOES 2026-12-09).
- `evolucao` é descartada (vira a Ajuda do M1, que vive só em memória).
- **Exato para o P43b (P43, 2026-12-18)**: `FORMAT_VERSION` 5 → **6**; migração v5 → v6
  (`_migrate_v5_to_v6`, silenciosa, em cadeia depois da v4 → v5):
  1. para cada guardião com `nivel > 1`: `coins += Economy.total_cost(1, nivel)` (ex.: Nv 12 →
     +1.650); depois o campo some. `guardians[gid]` passa a ser `{unlocked, fragments, stars}`;
  2. `evolution`/`evolucao` some do modelo e do arquivo (a Ajuda vive em memória, §8);
  3. entram `feitos` (Dictionary gid → Array de graus `"bronze"`, `"prata"`, `"ouro"`, nessa
     ordem, sem repetir; padrão `{}`) e `parcerias` (Array de gids na ordem fixa, sem repetir;
     padrão `[]`), na seção nova `[colecao]` do arquivo (`feitos={...}`, `parcerias=[...]`);
  4. nenhum feito retroativo, nenhuma estrela muda, nada é avisado; `versao > 6` fica somente
     leitura (§9.3). Carga leniente: gid desconhecido, grau desconhecido ou valor de tipo errado
     → descartado.
  O arquivo só vira v6 no próximo `save_to`. Os testes de versão "5" passam a "6" (DECISOES).

### 20.7 Casos de teste mínimos (P43b, além dos 12 da PROPOSTA §6)

1. **Tabela**: `hero_level` de 0 → 1; 7 → 4; 8 → 5; 22 → 9; 23 → 10; 37 → 14; 38 → 15; 57 →
   19; 58 → 20; 97 → 29; 98 → 30; 500 → 30; −5 → 1.
2. **Sobe na campanha**: Saci com 7 fragmentos (Nv 4), primeira vitória 3★ com Saci e Caramelo
   → Saci 10 (Nv 5): `level_ups` tem `{saci, 4, 5}`; moedas = 30 (estrelas) + 10 = 40 (+10 por
   nível do Caramelo, se ele também subiu).
3. **Sobe 2 de uma vez**: Iara com 21 (Nv 9) ganha 3 (estrelas) + 3 (feito prata) = 27 → Nv 11:
   `Iara subiu para o Nv 11! +20 moedas`.
4. **Rejogar não sobe**: mesma fase, mesmo resultado → 0 fragmentos, `level_ups = []`, 0 moedas.
5. **Infinito**: Boto com 57 (Nv 19) vence fase nova do Infinito → 58 (Nv 20): moedas 5 + 10 =
   15; carta ★4 só se tiver bronze e prata.
6. **★ e habilidade**: Nv 10 sem bronze → ★2, Habilidade 1; Nv 10 + bronze → ★3, Habilidade 2;
   Nv 25 + bronze + prata → ★4, Habilidade 3; Nv 30 + bronze + prata, sem ouro → ★4; com ouro →
   ★5, Habilidade 3.
7. **Emprestado**: Curupira não comprado ganha fragmentos e nível; `buy_guardian` não muda
   fragmentos, nível, ★ nem habilidade.
8. **Campanha continua em Poder 1** (mapa abaixo): Caramelo Nv 30, ★5, Habilidade 3, numa fase
   da campanha → `Rules.resolve` recebe Poder 1: `act caramelo` · `hit G1 dmg 1` (vida 2 → 1) ·
   `move G1 (3,2)→(4,2)`; derrota com 1 invasor de pé. Mesmo resultado no Infinito e no
   Desafio.
   ```
       x 0 1 2 3 4 5
   y 0   . . . . . .
   y 1   . . . . . .
   y 2   C . . G . #     C = Caramelo (0,2), dir 1 · G = Grileiro (3,2), vida 2
   y 3   . . . . . .
   y 4   . . . . . .
   y 5   . . . . . .
   ```
9. **Prova (C6)**: o mesmo mapa como Prova do Caramelo com `"power": {"caramelo": 2}` →
   `hit G1 dmg 2` · `defeat G1`; vitória. Jogador com Habilidade 1 não vê a Prova aberta.
10. **Migração da Coleção**: Caramelo `nivel=12`, 100 moedas, 40 fragmentos → 1.750 moedas
    (100 + 25 × 66), Nv calculado 15, nenhuma moeda de nível retroativa, `feitos = {}`.
11. **Fronteira do dinheiro**: nenhum arquivo de `scripts/purchases/`, `scripts/ads/` ou loja
    escreve `fragments`/`feitos`; anúncio, compra e passe não mudam `hero_level` de ninguém.
12. **Determinismo**: o mesmo perfil + o mesmo resultado dá o mesmo perfil e os mesmos
    `level_ups`; `economy.gd` sem `Time` e sem `randi`.

### 20.8 Feitos e parcerias — lista exata com ids (P43; implementar no P43b)

Base: PROPOSTA_EVOLUCAO_COLECAO §4.3, sem mudar nenhum feito de lá (só precisões marcadas com *).
Funções puras em `scripts/progress/feats.gd` (`extends RefCounted`, só `static`, sem `Time` nem
`randi`).

**Ids.** Feito = `"<gid>:<grau>"`, grau ∈ `bronze`, `prata`, `ouro` (ex.: `"iara:ouro"`).
Parceria = `"parceria:<gid>"` (ex.: `"parceria:iara"`). No perfil: `feitos[gid]` guarda os graus,
`parcerias` guarda os gids (§20.6).

**Vocabulário.**
- **Posicionado**: o tipo aparece em `placements`.
- **Trecho de X**: os eventos entre um `act` com `guardian == X` e o `act` seguinte (ou o fim da
  lista); com dois X, a união dos dois trechos. Passivos (Curupira, Caipora, Boi-bumbá) não têm
  trecho: os feitos deles olham a lista inteira.
- **Drone**: `level.enemies[id].type == "drone"` (o tipo de início; drone sapo continua contando
  como drone).
- **"Seguido de"**: o próximo evento da lista com o mesmo `id` de invasor.
- **Antes**: em qualquer ponto anterior da lista, nesta resolução.

**Feitos** (bronze é sempre "vencer com X posicionado"; tudo só em vitória):

| Guardião (gid) | Prata (`<gid>:prata`) | Ouro (`<gid>:ouro`) |
| --- | --- | --- |
| caramelo | `bump` no trecho dele | `parcerias` com ≥ 3 gids, contando as desta vitória (* lido do perfil, item 3 abaixo) |
| saci | `defeat` de drone no trecho dele | 3 `defeat` no trecho dele |
| iara | `drown` seguido de `defeat` do mesmo invasor | `drown` de um invasor que teve `splash` antes |
| curupira | um `tonto` | 2 `tonto` |
| batatao | `hit` depois do `ricochet`, no trecho dele | `defeat` de drone depois do `ricochet`, no trecho dele |
| boitata | `defeat` no trecho dele | `defeat` no trecho dele de invasor que teve `move` antes |
| cobra | um `pull` | invasor que teve `pull` sofre `defeat` no trecho de `iara` ou `galafuz` |
| boto | um `charm` | 2 `defeat` no trecho dele |
| galafuz | `hit` com `source: "galafuz"` numa casa de rio sujo (* casa que apareceu em algum `dirty.cells` antes do `hit`) | 3 `hit` no trecho dele |
| mula | um `burn` | `burn` seguido de `defeat` do mesmo invasor |
| lobisomem | vencer com ele numa fase `period == "noite"` | 3 `defeat` no trecho dele |
| mae_de_ouro | um `gold` | 3 `gold` |
| et_varginha | um `drop` | no trecho dele, `bump`, `tonto` ou `burn` como desfecho da soltura (* logo depois do `abduct`, ou do `drop` no caso do fogo, RULES 8) |
| cuca | um `frog` | invasor que teve `frog` sofre `defeat` |
| caipora (sandbox) | o marcado (`mark` com `id ≥ 0`) sofre `defeat` (* novo) | o marcado leva `hit` ou `drown` que deixa `hp == 0` (o +1 decidiu) (* novo) |
| boi_bumba (sandbox) | `dance` com `cells` não vazio (* novo) | o último `defeat` da resolução está no trecho de um par (casa em algum `dance.cells`) (* novo) |

**Parcerias (Álbum do Caramelo).** Só com o Caramelo posicionado, em vitória. `parceria:X` (X ≠
`caramelo`, X posicionado) quando um invasor tem `move` no trecho do Caramelo e, **depois**,
`defeat` no trecho de X. Casos especiais: `parceria:curupira` = `tonto` no trecho do Caramelo;
`parceria:mula` = `burn` no trecho do Caramelo. Caipora e Boi-bumbá (passivos sem trecho) não têm
parceria.

**Funções e ordem.**
1. `Feats.evaluate(level: Dictionary, placements: Array, events: Array, win: bool) -> Array` = ids
   cumpridos nesta resolução, sem olhar o perfil. `win == false` → `[]`. Ordem: feitos por gid na
   ordem fixa (§5.4), depois `et_varginha`, `caipora`, `boi_bumba`; dentro do gid, bronze → prata
   → ouro; depois as parcerias na ordem fixa. `caramelo:ouro` **nunca** sai daqui (depende do
   perfil).
2. `Profile.record_feats(ids: Array) -> Dictionary`: grava só o que é novo (feito já tido ou
   parceria já tida não paga de novo); fragmentos **bronze 2 · prata 3 · ouro 5** ao gid do feito;
   **parceria 2 + 2** ao Caramelo e ao parceiro; depois, se `parcerias.size() ≥ 3` e não tem
   `caramelo:ouro`, grava e paga 5 ao Caramelo; depois `unlocked =
   Economy.apply_unlocks(guardians, -1)`. Devolve `{"new": Array de ids (na ordem do item 1, com
   caramelo:ouro por último), "fragments": Dictionary (chaves em ordem alfabética, sem 0),
   "unlocked": Array}`. Só soma fragmentos de gid de `GUARDIAN_ORDER` (como `fragments_for`):
   feito do ET, da Caipora ou do Boi é gravado mas não paga.
3. **Quem chama**: a tela, em toda **vitória** que grava progresso, depois da função de sempre:
   campanha e Treino só na Progressão (depois de `record_result`); Desafio depois de
   `record_attempt` (qualquer modo, só se a tentativa foi gravada); Infinito depois de
   `record_win` (qualquer modo; primeira vitória **ou não**: feito é uma vez por perfil, então
   rejogar não dá farm). **Nunca** no sandbox, no modo Teste da campanha nem em perfil
   `read_only` fora da memória. Com a Ajuda ligada, conta igual (Ajuda é grátis e igual para todos).
   O retorno de `record_result`, `record_attempt` e `record_win` **não muda**.
4. **Resultado** (uma linha por item novo, depois das linhas de desbloqueio; no máximo 3 e depois
   `E mais N feitos.`): feito `Feito novo: <Nome> (<grau>) +F fragmentos` (ex.:
   `Feito novo: Iara (ouro) +5 fragmentos`); parceria
   `Parceria nova: Caramelo + <Nome> (+2 fragmentos cada)`. Os desbloqueios que o `record_feats`
   trouxer usam a linha de sempre (`<Nome> desbloqueado!`), sem repetir quem já saiu.
5. Nada pago (compra, anúncio, gemas, passe, sorteio, dica, energia) escreve `feitos`,
   `parcerias` ou fragmentos (§22.5, última linha).
6. **Casos de teste** (P43b): os 12 da PROPOSTA §6 (o 11 com v5 → v6; o 12 caiu na §22.10, troca
   por: `G[saci] = (sim, 2, 0)` faz `saci:prata` → `(sim, 2, 3)`, a ★ não muda sozinha) e mais:
   (a) `caramelo:ouro` na 3ª parceria nova, com 5 fragmentos; (b) feito do ET em resolução
   direta: gravado, `fragments {}`; (c) Desafio vencido com `iara:prata` novo: `record_attempt`
   igual ao de hoje e `record_feats` dá `{"iara": 3}`; (d) Infinito rejogado com feito novo:
   `record_win` com `first false` e o feito pago; (e) Ajuda ligada + vitória com feito: feito
   pago, estrela no máximo 1.

## 21. Treino (P32b, D4)

O Protótipo vira o **Treino**: opcional, fora do caminho principal. Quem abre o jogo começa em
c1-01. As 10 fases (`p01`–`p10`) não mudam (nem arquivo, nem id, nem hash, nem golden). Nenhuma
regra de resolução muda. **MUDANÇA DE REGRA (progressão/interface)** registrada em DECISOES
(2026-12-10).

### 21.1 O que é, por dentro

- Continua sendo o `book` 0 (`cap0_prototipo`), na mesma posição de `GAME_CHAPTERS`,
  `load_game()`, `game_chapters()`, `chapter_last_ids()`, migração v0 e playtest. **Nenhum índice
  muda.** Só o nome visível: `GAME_CHAPTERS[0]["name"] = "Treino"` (o `win`, `A mata está a
  salvo!`, fica).
- As fases do Treino liberam em sequência como hoje (`p02` ao vencer `p01` etc.).
- "Protótipo" sai de todo texto de interface; continua só em nome de pasta, documento e teste.

### 21.2 Onde fica (tela Capítulos)

A partir do P52 o Treino é o botão `treino_btn` no pé da trilha, com o mesmo texto e o mesmo
destino (§23.7); a ordem de botões abaixo vale até lá.

- **Ordem na tela**: `Cap. 1`, `Cap. 2`, (`Cap. 3`), **`Treino`**, (`Sandbox`, só no Debug).
  `chapters.buttons` continua **indexado por `book`** (`buttons[0]` é o Treino); só a posição na
  lista muda.
- Botão: 1ª linha `Treino` (sem "Cap. 0"); 2ª linha igual à dos capítulos,
  `D/10 fases · S/30 ★`. Mesma vinheta de arte do `book` 0 de hoje (sem arte nova).
- **Sempre aberto**, em perfil novo e antigo, em qualquer modo (`p01` já está sempre em
  `liberadas`, §9.2).
- **Nunca é o botão destacado**: o destacado (`Kit.PRIMARY`) é o capítulo de `book ≥ 1` mais
  adiante já aberto. Perfil novo → `Cap. 1 · A Mata`.
- Lista de fases: título `Treino`; tela de jogo: `Treino · Fase N` / nome da fase. `Voltar` da
  fase → lista do Treino → Capítulos (como hoje).
- `Próxima fase` depois de vencer `p10` abre `c1-01` (já aberta), como hoje.

### 21.3 A Mata aberta desde o começo

- `Profile.ensure_open(ids: Array) -> Array` (pura): acrescenta ao **fim** de `liberadas` cada id
  de `ids` que ainda não está lá, na ordem de `ids`; devolve os acrescentados. Não mexe em mais
  nada (`to_dict()` só difere em `liberadas`).
- `main.open_due_chapters()`: primeiro `added = profile.ensure_open([primeira fase do book 1])`,
  depois `open_chapters` como hoje. Devolve `[1] + abertos` se `added` não é vazio, senão só os
  abertos. Ela já roda ao carregar o perfil e depois de cada `record_result` (§17.3); ao carregar,
  devolver algo → salva (no `read_only`, só em memória).
- `Profile.fresh` e `Profile.load_from` **não mudam** (continuam pondo só `level_ids[0]`).
- Perfil novo, depois de abrir o jogo: `liberadas = ["p01", "c1-01"]`, salvo.
- Chave de estrelas (§17): `cap2_rio` e `cap3_interior` sem mudança de efeito; `cap1_mata` sem
  efeito (§17.1). `_chapter_lines` nunca anuncia `Capítulo aberto: A Mata!` (o `1` só volta de
  `open_due_chapters` ao carregar, quando não há tela de resultado).

### 21.4 O que o Treino dá

Tudo como o Protótipo dava, no modo Progressão: estrelas, moedas (§4), fragmentos (§4), ouro (as
fases não têm), **+1 dica** na primeira vitória em `p10` (§13.2) e Saci + Iara ao vencer `p10`
(§21.5). Teste, Debug e o resto do §12 iguais. Energia: 0, nunca (§19.1). Rejogar não paga de
novo (§4). As estrelas do Treino **não abrem nada** (nenhuma chave lê o Treino).

### 21.5 Saci e Iara

| | Saci | Iara |
| --- | --- | --- |
| Quem ensina no caminho principal | `c1-04` (tutorial) | `c2-01` (tutorial) |
| Quem ensina no Treino | `p04` | `p06` |
| Fica do jogador ao (o que vier primeiro) | vencer `p10` · vencer `c1-20` · 10 fragmentos | vencer `p10` · vencer `c2-20` · 10 fragmentos |

Tabela do §5.2: linha 1 ganha `saci`, linha 2 ganha `iara`; linha 0 igual. "Cada guardião é seu
ao fim do capítulo que o ensina"; o Treino só adianta. `apply_unlocks` já pula quem é dono: nada
é anunciado duas vezes. Sem Treino, o resultado de `c1-20` num perfil sem o Saci mostra
`Saci desbloqueado!`, `Batatão desbloqueado!`, `Boitatá desbloqueado!`, nesta ordem.

### 21.6 Perfis antigos

- **Sem mudança de formato**: `FORMAT_VERSION` igual; nenhuma `_migrate_vN`.
- Ao carregar, `ensure_open` acrescenta `c1-01` se faltar: **silencioso** (sem mensagem). Nada é
  removido nem zerado: estrelas, ouro, moedas, fragmentos, níveis, desbloqueios, dicas, desafio,
  Infinito, energia e `liberadas` ficam.
  - Venceu o Protótipo: `c1-01` já estava; o perfil não muda.
  - No meio do Protótipo (ex.: `liberadas = [p01..p05]`): fica tudo e ganha `c1-01` no fim.
  - Legado v0 (`progresso.cfg`): cadeia de hoje (§9.3), depois `ensure_open`.
- Saci e Iara já desbloqueados continuam; quem não tinha ganha pelo §21.5 quando acontecer.

### 21.7 Versão de lançamento

O Treino **entra** (`book` 0 de `game_chapters()`, como hoje): 50 fases, sem mudança no §18.
Tela Capítulos no lançamento: `Cap. 1`, `Cap. 2`, `Treino`.

### 21.8 Desafio do Dia, Infinito, Teste, Debug, telemetria

Sem mudança. O Desafio não lê o perfil; o Infinito abre com `c1-20` vencida (INFINITO §6); Teste e
Debug navegam tudo; a telemetria registra `p01`–`p10` pelo id, como hoje.

### 21.9 Jogador sem gastar e validador

Simulação do §10 igual (Treino incluído, nota no §10); saída do `validate` igual com os dados de
hoje. Única regra nova do validador: `cap1_mata` só com 0 (§17.1).

### 21.10 Nomes (fixos)

| Nome na interface | É | Nunca chamar de |
| --- | --- | --- |
| `Treino` | as 10 fases do antigo Protótipo (P32b) | Protótipo, Tutorial |
| `Monte a equipe` | o modo com banco de guardiões do P39/P39b (`piloto_banco`) | Treino de equipe, Treino |

"Treino" sozinho só nomeia o P32b. O P39 já nasce com `Monte a equipe` (título, botão e textos).
`docs/PROMPTS.md`, `PLANO_EVOLUCAO.md` e `STATUS.md` ainda dizem "Treino de equipe" como nome de
trabalho; o `doc-keeper` troca quando o P39 entrar.

**Pendente do Marco (dinheiro):** o "uso livre no Treino" que o PLANO_MONETIZACAO (§ "O que a
compra de Curupira ou Cuca entrega") e a PROPOSTA_SORTEIO prometem ao dono **não é este Treino**:
aqui a mão é a da fase, o Curupira não aparece em `p01`–`p10` e há estrelas. Essa promessa não pode
ir para ficha de loja citando "Treino" até o Marco decidir a que modo ela se refere (DECISOES
2026-12-10).

### 21.11 O que muda no código (para `dev-gdscript`)

| Arquivo | Mudança |
| --- | --- |
| `scripts/level_loader.gd` | `GAME_CHAPTERS[0]["name"]` → `"Treino"` |
| `scripts/progress/economy.gd` | `CHAPTER_UNLOCKS[1]` → `["saci", "batatao", "boitata"]`; `[2]` → `["iara", "cobra", "boto", "galafuz"]` |
| `scripts/progress/profile.gd` | nova `ensure_open(ids)` |
| `scripts/main.gd` | `open_due_chapters` chama `ensure_open` antes (§21.3) |
| `scripts/ui/chapters_screen.gd` | ordem (Treino depois dos capítulos); cabeçalho `Treino`; destaque só em `book ≥ 1` |
| `tools/validate_levels.gd` | `cap1_mata` ≠ 0 reprova (§17.1) |
| `docs/TESTE_HUMANO.md` | preparação começa em c1-01 (feito no P32b pelo designer) |

Não mudam: `scripts/rules*.gd`, `data/levels/**`, `data/capitulos.json`, goldens,
`Profile.fresh/load_from/open_chapters/record_result`, `simulate_free_player`, `Infinite`, `Daily`.

### 21.12 Casos de teste (≥ 8)

Notação de perfil: `L` = `liberadas`, `S` = `stars`, `D` = guardiões desbloqueados.

1. **Perfil novo oferece c1-01 primeiro.** Sem arquivos; abrir o jogo → `L = ["p01", "c1-01"]`,
   salvo; `D = [caramelo]`. `Jogar` → Capítulos: 1º botão da lista = `buttons[1]`, texto
   `Cap. 1 · A Mata\n0/20 fases · 0/60 ★`, ativo e destacado (`PRIMARY`); `buttons[2]`
   (`Cap. 2 · O Rio\nbloqueado`) desativado; Treino depois do último capítulo, ativo, texto
   `Treino\n0/10 fases · 0/30 ★`, não destacado. Lista do Cap. 1: `c1-01` aberta, `c1-02`
   fechada.
2. **Treino abre e joga p01–p10.** Perfil novo; Capítulos → Treino → `p01` aberta, `p02`
   fechada; vencer `p01`..`p10` em sequência com o `example` do solucionador (Poder 1) → cada
   vitória libera a seguinte; título da tela de jogo `Treino · Fase 1`; depois de `p10`:
   `+1 dica` no resultado (saldo 3 → 4); as linhas `Saci desbloqueado!` e `Iara desbloqueada!`
   saem exatamente uma vez cada durante o Treino (com 3★ em sequência, já na `p09`, pelos
   fragmentos, §5.3), e os dois são do jogador ao fim;
   `Próxima fase` abre `c1-01`. Energia não muda.
3. **Perfil antigo com o Protótipo vencido.** v-atual com `L = [p01..p10, c1-01, c1-02]`,
   `S` 3★ em p01–p10, 412 moedas, `D = [caramelo, saci, iara]`, 4 dicas → carregar: `to_dict()`
   **idêntico** ao gravado (nada acrescentado, nada salvo de novo por causa disso).
4. **Perfil antigo no meio do Protótipo.** `L = [p01..p05]`, `S = {p01: 3, p02: 2, p03: 1,
   p04: 3}`, 90 moedas, Saci 9 fragmentos → carregar: `L = [p01..p05, c1-01]`; `to_dict()` só
   difere em `liberadas`; sem mensagem. Depois, vencer `p05` libera `p06` (o Treino continua de
   onde parou).
5. **Saci e Iara sem Treino.** Perfil novo; vencer `c1-20` (L com c1-20, Saci e Iara bloqueados,
   0 fragmentos) → `unlocked = ["saci", "batatao", "boitata"]`, Iara continua bloqueada,
   Curupira emprestado; resultado com 3 linhas `... desbloqueado!` nessa ordem. Vencer `c2-20` →
   `["iara", "cobra", "boto", "galafuz"]`.
6. **Saci e Iara com Treino.** Mesmo perfil, mas com `p10` vencida antes → `c1-20` dá
   `["batatao", "boitata"]`; `c2-20` dá `["cobra", "boto", "galafuz"]` (ninguém anunciado duas
   vezes). Sem Treino, mas com o Saci já desbloqueado por 10 fragmentos numa fase anterior →
   `c1-20` dá `["batatao", "boitata"]`.
7. **Tabela inteira.** `unlocks_after(0) = [saci, iara]`, `(1) = [saci, batatao, boitata]`,
   `(2) = [iara, cobra, boto, galafuz]`, `(3)` igual; Caramelo + união **sem repetição** das
   linhas 1–3 + `PAID_GUARDIANS` = as 12 chaves de lançamento.
8. **Desafio do Dia e Infinito como antes.** Perfil novo: `Desafio do Dia` abre o desafio da
   data; `Modo Infinito` mostra `Vença A Mata na campanha para abrir o Modo Infinito.` e não gasta
   energia; com só `p10` vencida, a mesma mensagem; com `c1-20` vencida (sem Treino), abre a
   fase 1 e gasta 1 energia.
9. **`launch_chapters` desligado e ligado.** Desligado: `game_chapters()` com nomes
   `["Treino", "A Mata", "O Rio", "O Interior"]`, 70 fases, tela com `Cap. 1`, `Cap. 2`, `Cap. 3`,
   `Treino` (4 botões; 5 no Debug, Sandbox por último). Ligado: `["Treino", "A Mata", "O Rio"]`,
   50 fases, tela `Cap. 1`, `Cap. 2`, `Treino`; `chapter_last_ids() = ["p10", "c1-20", "c2-20"]`;
   perfil novo também com `L = ["p01", "c1-01"]`.
10. **Goldens e hash do cap0 inalterados.** `test_golden` e `test_prototipo` passam sem mudança;
    `data/levels/cap0_prototipo/*.json` com os mesmos bytes (hash registrado igual);
    `levels[0..9]` = `p01`..`p10` com `book` 0 (`test_capitulos`).
11. **Chave de estrelas sem mudança de efeito.** `min_stars = [0, 10, 50, 0]`, perfil novo:
    Cap. 1 aberto (o 10 não vale). Com `c1-01`..`c1-19` em 2★ e `c1-20` liberada, vencer `c1-20`
    com 2★ (40 somadas) → Cap. 2 fechado, botão `Cap. 2 · O Rio\n★ 40/50 para abrir`, resultado
    com `Faltam 10 ★ em A Mata para abrir O Rio.`; nunca aparece `Capítulo aberto: A Mata!`.
12. **Validador.** `data/capitulos.json` com `"cap1_mata": 3` → linha `data/capitulos.json:
    cap1_mata não tem efeito (A Mata abre sempre); use 0` e `RESULTADO: HA PROBLEMAS`; com o
    arquivo de hoje (`cap1_mata: 0`), saída do `validate` igual à de antes do P32b.
13. **`ensure_open` puro.** `L = ["a1"]`; `ensure_open(["b1", "a1", "c1"])` → devolve
    `["b1", "c1"]`, `L = ["a1", "b1", "c1"]`; de novo → `[]`, `L` igual; `to_dict()` só difere em
    `liberadas`. Perfil `read_only`: acrescenta em memória, arquivo intacto.
14. **Nomes.** Nenhum texto visível em Capítulos, lista de fases, tela de jogo e resultado
    contém `Protótipo` nem `Treino de equipe`.

## 22. Estrelas do guardião e categoria da carta (P46) — aprovada no OK-P46 (2026-12-11), a implementar no P46b

> **MUDANÇA DE REGRA (progressão):** aprovada pelo Marco no OK-P46 (2026-12-11, DECISOES), com os
> custos 10/30/80/200 (D2). Decisão do Marco (2026-12-10, DECISOES): subir estrela **gasta
> fragmentos** e isso substitui a §20 onde as duas conflitam (lista exata no §22.10). Com o P46b:
> 1. **Fragmento passa a ser gasto**, só para subir estrela (§22.3). O desbloqueio por 10 (§5.3)
>    continua **sem gastar**.
> 2. **Desafio do Dia dá fragmentos** e desbloqueia por fragmentos (hoje DESAFIO §5 item 3: "Sem
>    fragmentos, sem desbloqueio"). O retorno de `record_attempt` ganha `fragments` e `unlocked`.
> 3. **Modo Infinito dá fragmentos** e desbloqueia por fragmentos (hoje INFINITO §7: "Sem
>    fragmentos, sem dica, sem desbloqueio"). `Infinite.record_win` ganha o parâmetro `used` e o
>    retorno ganha `fragments` e `unlocked`.
> 4. **Tela Guardiões** mostra a categoria e o botão `Subir estrela (N)` (hoje o §12 diz "Estrelas
>    de guardião não aparecem").
> 5. Saem da §20 os itens marcados "cai" no §22.10.
>
> **Não muda:** `scripts/rules*.gd`, `docs/RULES.md`, goldens, hash das fases, as 70 fases,
> `simulate_free_player` (§10), saída do `validate`, Nível, moedas e Poder (§2, §3, §6, §8),
> dicas (§13), energia (§19) e o formato do perfil (**`FORMAT_VERSION` continua 5, sem
> migração**, §22.6).
>
> **Código no P46b:** `economy.gd` (`STAR_COSTS`, `card_tier`, `tier_name`, `star_cost`,
> `fragments_for`); `profile.gd` (`raise_star`); `daily.gd` (`record_attempt`, passo 3);
> `infinite.gd` (`record_win` com `used`); tela de jogo (passa os tipos posicionados ao
> `record_win`; linhas novas no resultado do Desafio e do Infinito); tela Guardiões (linha de
> categoria e segundo botão); `tools/simulate_stars.gd` (troca as cópias locais pelas funções da
> `Economy`, §22.9).
>
> **Testes existentes a reescrever no P46b (sem apagar caso, sem afrouxar; registrar em DECISOES):**
> `tests/test_desafio.gd::test_uma_tentativa_por_dia_grava_entrada_e_moedas_uma_vez` (retorno com
> `fragments`/`unlocked`; o perfil ganha os fragmentos da tentativa);
> `tests/test_infinito.gd::test_primeira_vitoria_paga_5_moedas_e_avanca_sem_mexer_no_resto`,
> `test_rejogar_nao_paga_e_so_sobe_o_recorde_de_estrelas`,
> `test_record_win_invalido_ou_pulando_fase_nao_muda_nada`,
> `test_fase_300_para_na_300_e_estrelas_param_em_3` (retorno com `fragments: {}` e `unlocked: []`
> quando `used` é vazio; o `to_dict()` esperado não muda com `used = []`) e
> `test_vencer_paga_5_moedas_grava_a_proxima_e_nao_toca_na_campanha` (pela tela os fragmentos dos
> posicionados sobem; estrelas, liberadas, ouro e desbloqueio por capítulo da campanha continuam
> intocados). **Conferir** (podem ler linhas ou `to_dict()` que mudam):
> `test_infinito.gd::test_curupira_emprestado_joga_em_poder_1_com_3_estrelas`,
> `tests/test_guardiao_pago.gd` (linhas e botões da tela Guardiões), `tests/test_clareza.gd` e
> `tests/test_interface_arte.gd` (tela Guardiões), capturas do playtest da tela Guardiões.
> **Não podem mudar:** `test_golden`, `test_prototipo`, `test_economia` e `test_perfil` (só ganham
> casos), `test_energia`, hash de `determinism`.
>
> **Textos trocados no OK-P46 (feito em 2026-12-11 pelo `designer-regras`):** DESAFIO §5
> item 3 e §7 (linha de recompensa); INFINITO §7 (passo 3 e o parágrafo "Só 5 moedas…") e a
> PROGRESSAO §16.3 (linha 2); PROGRESSAO §5.3 (o parêntese "ficam para as estrelas de guardião no
> futuro" vira "só a estrela gasta, §22"), §12 (última frase da tela Guardiões), §14 (sai "custo
> em fragmentos para subir estrela"), §15.3 (acumula emprestado, não sobe, §22.4).

### 22.1 Categoria = estrelas do guardião

Campo que o perfil já guarda: `guardians[gid]["stars"]` (no arquivo, `estrelas`), int 1–5,
padrão 1. O **Nível** (1–30, moedas, Poder; §2, §3, §6) é outra coisa e não muda aqui.

| ★ | `card_tier` | Nome na tela | Custo para subir à próxima (`star_cost`) | Fragmentos gastos até aqui |
| --- | --- | --- | --- | --- |
| 1 | `"bronze"` | Bronze | 10 | 0 |
| 2 | `"prata"` | Prata | 30 | 10 |
| 3 | `"ouro"` | Ouro | 80 | 40 |
| 4 | `"platina"` | Platina | 200 | 120 |
| 5 | `"ultimate"` | Ultimate | — (máximo) | 320 |

- `Economy.STAR_COSTS = [10, 30, 80, 200]` (índice = `stars − 1`). Escolha do Marco no OK-P46
  (2026-12-11, D2 do §22.12), pela simulação do §22.9.1; mudar só com DECISOES.
- `Economy.star_cost(stars: int) -> int` = `STAR_COSTS[stars − 1]` para `stars` de 1 a 4; `-1`
  para `stars ≥ 5` ou `stars < 1`.
- `Economy.card_tier(stars: int) -> String` e `Economy.tier_name(stars: int) -> String`
  (`"Bronze"` … `"Ultimate"`): **saturam** como o `power_for_level` (§2): `< 1` → bronze, `> 5`
  → ultimate.

### 22.2 O que a estrela faz (e o que nunca faz)

- **Só coleção e visual**: moldura, luz e efeitos da carta (`docs/CARTAS_GUARDIOES.md` §1) e os
  enfeites que a PROPOSTA_EVOLUCAO_COLECAO §4.3 já ligava às ★ (Prata: pose de vitória; Ouro: golpe
  caprichado; Platina: grito com voz e 2º estilo de cor; Ultimate: finalizador). Os enfeites só
  existem quando o P47/P48 e a arte entrarem; até lá a estrela é só o texto da categoria.
- **Nunca** muda Poder, dano, alcance, regra, estrelas de fase, solução, dica, energia, moedas
  ganhas ou desbloqueio. `hand_power`, `power_dict`, `power_in_use`, `Rules.*`, `Daily.POWER` e o
  Infinito não leem `stars`. Campanha, Treino, Monte a equipe, Infinito e Desafio resolvem igual
  com 1★ ou 5★.
- Única porta que a categoria abre: as **Provas** do P45 (se o Marco aprovar o D3 do §22.12). A
  Prova traz o Poder no JSON, igual para todos que entram; a estrela só abre a porta.

### 22.3 Subir estrela — `Profile.raise_star(gid: String) -> String`

Texto vazio = deu certo. Checagens, nesta ordem, com os textos exatos (artigo e nome de
`guardians.gd`; gênero pelo campo `article`, critério do §6):

1. `gid` fora de `Economy.visible_guardians()` (inclui id desconhecido e os 3 escondidos no
   lançamento): `Guardião desconhecido.`
2. `Economy.is_paid(gid)` e não `unlocked`: `O Curupira está emprestado: só sobe de estrela quando
   for seu.` (feminino: `A <Nome> está emprestada: só sobe de estrela quando for sua.`).
3. não `unlocked`: o texto do §6 item 1 (`O Saci ainda está bloqueado.`, `A Iara ainda está
   bloqueada.`).
4. `stars ≥ 5`: `Já é Ultimate.`
5. `fragments < star_cost(stars)`: `Faltam N fragmentos.` (N = custo − fragmentos; com N = 1:
   `Falta 1 fragmento.`).
6. senão: `fragments -= star_cost(stars)`, `stars += 1`, devolve `""`.

- Um toque = uma estrela. Nada mais muda: moedas, nível, desbloqueio, dicas, energia, fases
  (`to_dict()` só difere em `guardians[gid].fragments` e `guardians[gid].stars`).
- Só no modo **Progressão**. No modo Teste a tela só consulta (§12): botão desativado, a
  função não é chamada. Perfil `read_only`: muda só a memória. Deu certo: a interface salva.
- Pura e determinística (sem `Time`, sem `randi`), no estilo do `evolve` (§6).

### 22.4 Bloqueado, pago e lançamento

- **Bloqueado (não pago)**: acumula fragmentos e **não sobe**. Como não pode gastar, o saldo dele
  é tudo o que ganhou, e o §5.3 (`fragmentos ≥ 10` → desbloqueia) vale como hoje. **Desbloquear
  não gasta**: os 10 que desbloquearam podem pagar a Prata logo em seguida.
- **Pago não comprado (Curupira)**: acumula fragmentos emprestado (§15.3), eles nunca o
  desbloqueiam (§15.2) e ele **não sobe** de estrela (`raise_star` item 2). Depois de
  `buy_guardian`, ele pode gastar tudo o que acumulou, uma estrela por toque. `buy_guardian`
  continua sem mexer em fragmentos e estrelas (§15.4 item 3).
- **Lançamento** (§18): Mula, Lobisomem e Mãe-de-Ouro não aparecem e `raise_star` responde
  `Guardião desconhecido.`.
- Arquivo editado com `estrelas > 1` num guardião bloqueado: carrega como está (já satura em
  1–5, §9.2) e só volta a subir quando ele for do jogador.

### 22.5 Fontes de fragmento ("só o que é novo paga")

| Onde | Quanto | Quando (uma vez só) | Para quem | Onde no código |
| --- | --- | --- | --- | --- |
| Campanha e Treino (já existe, §4) | 1 por estrela **nova** | `best_stars` sobe | cada tipo distinto posicionado | `rewards_for` (sem mudança) |
| **Desafio do Dia** (novo) | 1 por estrela da tentativa (1–3); derrota 0 | a tentativa da data (DESAFIO §5 item 1: data já jogada → nada) | cada tipo distinto posicionado | `Daily.record_attempt` |
| **Modo Infinito** (novo, M7) | 1 | primeira vitória da fase (`first == true`, `n == inf_best + 1`); rejogar dá 0 | cada tipo distinto posicionado | `Infinite.record_win` |
| Feitos e parcerias (P43b, se ficar; §22.10) | 2/3/5 e 2 + 2 | feito ou parceria nova | o guardião do feito; o Caramelo e o parceiro | P43b |

- **`Economy.fragments_for(used: Array, amount: int) -> Dictionary`** (pura): cada tipo
  **distinto** de `used` que está em `GUARDIAN_ORDER` (o ET fica de fora) ganha `amount`; chaves
  em ordem alfabética; `amount ≤ 0` ou nenhum tipo válido → `{}` (nunca chave com 0). O
  `rewards_for` pode usá-la por dentro (a saída dele não muda).
- **Desafio** (`DAILY_FRAGMENTS_PER_STAR = 1` em `daily.gd`): no passo 3 do DESAFIO §5, depois das
  moedas, `fragments = Economy.fragments_for(tipos de result.placements, result.stars)` se
  `result.win`, senão `{}`; soma no perfil (`Economy.add_fragments`); depois
  `unlocked = Economy.apply_unlocks(guardians, -1)`. O retorno ganha `"fragments"` e
  `"unlocked"` (também na recusa do passo 1: `{}` e `[]`). Para jogar, o Desafio continua sem ler
  o perfil (Poder igualado, DESAFIO §2); ele só grava.
- **Infinito** (`Infinite.FRAGMENTS_PER_WIN = 1`):
  `record_win(profile, n: int, stars: int, used: Array = []) -> Dictionary`. Só no ramo
  `first` do passo 3 do INFINITO §7: soma `fragments_for(used, 1)` e chama
  `apply_unlocks(guardians, -1)`. O retorno ganha `"fragments"` e `"unlocked"` (`{}` e `[]` nos
  outros ramos). `used` vazio = comportamento de hoje (os chamadores antigos continuam valendo).
  A interface passa os tipos posicionados.
- **Desbloqueio**: o mesmo do §5.3–§5.4 (nunca o pago, nunca os escondidos do lançamento),
  com `chapter_done = -1`. Um guardião pode passar a ser do jogador pelo Desafio antes do capítulo
  que o ensina; aceito ("juntou 10, é seu", a mesma frase em todo lugar).
- **Modo**: Desafio e Infinito dão fragmentos em qualquer modo, como já dão moedas (DESAFIO §5,
  INFINITO §8). A campanha no modo Teste continua não dando nada. A linha `<Nome> pode subir
  para <Categoria>!` (§22.7 item 3) aparece também no Teste; lá o botão `Subir estrela` fica
  desativado e o motivo é a linha de Teste da tela Guardiões (§12).
- **Energia (§19)**: entrar no Infinito gasta 1 energia; o fragmento vem por **fase nova**, nunca
  por entrada. A energia muda só o **ritmo**; o total do Infinito é fixo: 650 fragmentos nas 300
  fases jogando no `par` (75 × 1 + 100 × 2 + 125 × 3, pela curva do INFINITO §2), até 800 com a
  mão inteira (50 × 1 + 75 × 2 + 100 × 3 + 75 × 4); 350 nas 200 do lançamento (até 425). O
  anúncio de energia não dá fragmento: só adianta uma entrada.
- **Desafio**: no máximo 9 por data (3 guardiões × 3★).
- **Nunca dão fragmento nem estrela**: moedas, produto avulso da loja, gemas, anúncio, sorteio,
  compra de guardião, dica, energia, modo Teste, Debug, sandbox.
- **Passe (só no jogo completo, 2026-12-31)**: dá curingas nas duas trilhas, e a premium dobra os
  fragmentos das vitórias (§26). Até 2026-12-30 o passe estava na lista de cima; mudou a pedido do
  Marco (`DECISOES.md`).

### 22.6 Perfil

- **Sem formato novo**: `FORMAT_VERSION` continua **5**. `estrelas` e `fragmentos` já existem em
  `[guardioes]` e a carga já satura `estrelas` em 1–5 e `fragmentos` em ≥ 0 (§9.2).
- **Sem migração**: perfil antigo segue com 1★ em todos e com os fragmentos que juntou, que agora
  podem ser gastos. Sem estrela retroativa, sem aviso.
- Nenhum campo de "fragmentos gastos" ou "total ganho". Se o MD5 ou a carreira da carta
  precisarem, entra na próxima versão livre, com migração silenciosa.
- **Conta (Fase M, pendência)**: no livro de saldos da CONTA §4.2, gastar estrela vira
  `fragmentos-` por aparelho e `estrelas` junta pelo máximo. A mesma estrela subida em dois
  aparelhos offline cobraria duas vezes; a Fase M decide como evitar. Nada a fazer agora.

### 22.7 Interface (P46b; sem arte, a carta é o P47/P48)

Textos exatos no `docs/CARTOES.md` §6.

- **Tela Guardiões**, cada guardião visível: uma linha nova **abaixo** da linha de dados de hoje
  (que não muda): `<S>★ <Categoria>` (ex.: `2★ Prata`).
- **Segundo botão**, só para quem é dono (`unlocked`): `Subir estrela (C)` com
  `C = star_cost(stars)`, sempre ativo na Progressão (tocar sem fragmentos mostra `Faltam N
  fragmentos.`, como o `Evoluir`); em 5★, `Ultimate` desativado. Bloqueado e pago não comprado
  **não** têm o segundo botão (o botão de hoje, `Bloqueado`, `Comprar` ou `Emprestado`, fica).
  Modo Teste: desativado, mesmo texto, nada é chamado. Alvo de toque ≥ 72 px.
- Tocar: `raise_star`. Deu certo: salva, mostra `<Nome> agora é <Categoria> (<S>★)!` e
  redesenha. Erro: mostra o texto do §22.3.
- **Resultado** (campanha, Treino, Desafio e Infinito), cada linha só se valer:
  1. Desafio e Infinito ganham a parte dos fragmentos na linha de recompensa, na mesma forma da
     campanha (§12): `+30 moedas · +3 fragmentos (Iara, Saci)`; `+5 moedas · +1 fragmento
     (Caramelo, Saci)`.
  2. `<Nome> desbloqueado!` / `desbloqueada!` para cada id de `unlocked` (como §12).
  3. `<Nome> pode subir para <Categoria>!`, uma por guardião, na ordem fixa (§5.4), quando,
     depois desta recompensa, ele é dono, tem menos de 5★ e os fragmentos **cruzaram** o custo
     (antes `< star_cost`, depois `≥ star_cost`). Não repete enquanto ele não gastar. **Aparece
     também no modo Teste** (Desafio e Infinito dão fragmentos em qualquer modo, §22.5), com o
     mesmo texto; na tela Guardiões do Teste o `Subir estrela (C)` fica desativado e o motivo é
     a linha `Modo Teste: evoluir só na Progressão.` (§12, sem texto novo).

### 22.8 Casos de teste (P46b, ≥ 16)

Notação: `G[gid] = (dono?, ★, fragmentos)`.

1. **Categoria**: `card_tier` 1–5 → `bronze, prata, ouro, platina, ultimate`; `tier_name` →
   `Bronze … Ultimate`; 0 e −3 → bronze; 6 e 99 → ultimate.
2. **Custo**: `star_cost` 1 → 10, 2 → 30, 3 → 80, 4 → 200, 5 → −1, 0 → −1, 9 → −1;
   `STAR_COSTS == [10, 30, 80, 200]`.
3. **Sobe**: `G[saci] = (sim, 1, 14)` → `""`, `(sim, 2, 4)`; `to_dict()` só difere nesses 2 campos;
   moedas e `nivel` iguais.
4. **Falta**: `(sim, 2, 29)` → `Falta 1 fragmento.`; `(sim, 2, 3)` → `Faltam 27 fragmentos.`; nada
   muda.
5. **Exato**: `(sim, 2, 30)` → `(sim, 3, 0)`.
6. **Máximo**: `(sim, 5, 999)` → `Já é Ultimate.`; nada muda.
7. **Bloqueado** (estado montado, sem `apply_unlocks`: o jogo não produz bloqueado com ≥ 10,
   §5.3): `G[iara] = (não, 1, 40)` → `A Iara ainda está bloqueada.`; `G[saci] = (não, 1, 0)` →
   `O Saci ainda está bloqueado.`; nada muda.
8. **Pago**: `G[curupira] = (não, 1, 65)` → `O Curupira está emprestado: só sobe de estrela
   quando for seu.`; `buy_guardian` → `(sim, 1, 65)`; 3 toques → `""` (2★, 55), `""` (3★, 25),
   `Faltam 55 fragmentos.`
9. **Desbloqueio não gasta**: `G[boto] = (não, 1, 8)`; primeira vitória 3★ de uma fase com o Boto
   → `(sim, 1, 11)`, `unlocked` tem `boto`, linhas `Boto desbloqueado!` e `Boto pode subir para
   Prata!`; `raise_star` → `(sim, 2, 1)`.
10. **Desafio uma vez**: perfil novo; tentativa da data D, 3★, posicionados Saci e Iara →
    `coins 30`, `fragments {"iara": 3, "saci": 3}`, `unlocked []` (3 < 10); de novo na data D →
    `recorded false`, `fragments {}`, perfil igual; derrota na data D+1 → `fragments {}`.
11. **Desafio desbloqueia**: `G[mula] = (não, 1, 8)`; vitória 2★ no Desafio com a Mula →
    `(sim, 1, 10)`, `unlocked ["mula"]`. Com `launch_override = 1` e a mesma entrada: Mula fica
    bloqueada (escondida).
12. **Infinito**: `record_win(p, 1, 2, ["caramelo", "saci"])` → `coins 5`, `first true`,
    `fragments {"caramelo": 1, "saci": 1}`; de novo a fase 1 → `fragments {}`;
    `record_win(p, 2, 3)` (sem `used`) → `fragments {}`, `to_dict()` como hoje; pular para a 5 →
    nada.
13. **Infinito com pago**: `G[curupira] = (não, 1, 9)`, fase nova com Curupira e Saci → Curupira
    10, continua `não` (pago nunca desbloqueia por fragmentos), sem linha `pode subir`.
14. **Estrela não muda Poder** (mapa da §20.7 caso 8, Progressão, evolução desligada):
    ```
        x 0 1 2 3 4 5
    y 0   . . . . . .
    y 1   . . . . . .
    y 2   C . . G . #     C = Caramelo (0,2), dir 1 · G = Grileiro (3,2), vida 2
    y 3   . . . . . .
    y 4   . . . . . .
    y 5   . . . . . .
    ```
    Caramelo `(sim, 5, 0)`, Nv 1: `act caramelo` · `hit G1 dmg 1` (2 → 1) · `move G1 (3,2)→(4,2)`;
    derrota. Evolução ligada, Nv 1: `power_dict` = `{"caramelo": 1}`, o mesmo resultado; Nv 10:
    `{"caramelo": 2}` com 1★ ou 5★ (só o Nível conta). Desafio com a mesma mão: `POWER` 1.
15. **Modo Teste e `read_only`**: no Teste o botão `Subir estrela (10)` fica desativado e tocar não
    muda `to_dict()` nem o arquivo; no `read_only`, `raise_star` muda só a memória.
16. **Sem migração**: perfil v5 salvo antes do P46b com `G[saci] = (sim, 1, 42)` → carrega com
    `to_dict()` idêntico; 2 toques → `(sim, 3, 2)`.
17. **"Pode subir" não repete**: `G[saci] = (sim, 1, 8)`; vitória nova 3★ com o Saci → 11 e a
    linha; outra vitória nova com +3 (14) → sem a linha.
18. **Fronteira e determinismo**: `economy.gd`, `profile.gd`, `daily.gd`, `infinite.gd` sem
    `Time`/`randi`; nenhum arquivo de `scripts/purchases/`, `scripts/ads/` ou loja escreve
    `fragments` ou `stars` de guardião nem chama `raise_star`; `Rules.resolve`, goldens, hash de
    `determinism`, `simulate_free_player` e a saída do `validate` iguais.

### 22.9 Simulação (P46, `solver-engineer`) — o que medir e onde

**Onde**: `tools/simulate_stars.gd` (`extends SceneTree`, `_initialize()`, termina com
`quit(código)`), chamada pelo wrapper (`bash tools/godot.sh stars …`, subcomando novo) ou direto
com `--headless -s`. **Fora do validador e do gate**: não reprova nada. Relatório em
`reports/p46/estrelas_<build>_<custos>.md` (mais um `.csv` com as mesmas colunas), sem data nem
tempo no corpo. Parâmetros: `--launch`, `--costs 10,25,50,100`, `--days`, `--inf`,
`--camp-per-day`, `--inf-per-day`.

**Jogador**: não paga dinheiro (Curupira sempre emprestado), nunca vê anúncio, não usa dica nem
Ajuda, vence tudo com o exemplo em Poder 1 (3★ quando o exemplo tem `par` guardiões). Moedas e
Nível não entram na conta (não mexem em estrela).

**Dados (do jogo, nada inventado)**:
- Campanha: `LevelLoader.load_game()` (70 fases; 50 no lançamento), na ordem, Treino primeiro
  (como o §10); exemplo `Rules.solve(lv, 1)["example"]` (a mesma chamada do validador para o
  `simulate_free_player`); estrelas `Rules.stars(true, 1, example.size(), par)`.
- Desafio: dia `d` → data `Calendar.add_days("2027-01-01", (d − 1) % 90)` e
  `LevelLoader.load_daily(data)` (no lançamento, o `_lancamento`); exemplo
  `Rules.solve(lv, 1)["example"]`; estrelas como acima. O ciclo de 90 dias existe só porque o
  arquivo tem 90 dias; o relatório diz isso.
- Infinito: `LevelLoader.load_infinite(n)` e `meta.example` (nunca `Rules.solve`), `n = 1, 2, …`;
  só joga a fase se `Infinite.required_book(n)` já foi vencido na campanha simulada; teto
  `Infinite.total()`.

**Dia simulado** (constantes do relatório): (1) o Desafio da data; (2) até `CAMP_PER_DAY = 5`
fases novas da campanha; (3) até `INF_PER_DAY = 5` fases novas do Infinito (uma entrada de
energia, §19), se liberado; (4) no fim do dia, para cada guardião na ordem fixa, sobe estrela
enquanto `raise_star` daria certo (o dia registrado é o mais cedo possível). Desbloqueio pela
`Economy.apply_unlocks` depois de cada recompensa, com `chapter_done` na última fase de cada
capítulo (como o §10) e `-1` no Desafio e no Infinito.

**Cenários**, cada um no build normal e no de lançamento, com os custos `10,25,50,100`
(proposta inicial) e `10,30,80,200` (candidata; a escolhida no OK-P46, §22.12 D2):
- **A (pedido do P46)**: campanha inteira + 60 dias de Desafio + 100 fases do Infinito.
- **B (meta da Ultimate)**: 365 dias jogando todo dia: campanha, Desafio todo dia, Infinito até
  `total()`.

**Saída**:
1. Cabeçalho: build, custos, constantes do dia, dia em que a campanha acaba, dia em que o
   Infinito abre, fases do Infinito jogadas.
2. Tabela por guardião visível, na ordem fixa: `Guardião | Frag. campanha | Frag. Desafio | Frag.
   Infinito | Total ganho | ★ no fim da campanha | Dia Prata | Dia Ouro | Dia Platina | Dia
   Ultimate | ★ no fim`; `—` = não chega no horizonte. Curupira: colunas de dia com `emprestado`
   e uma nota `★ se comprasse no último dia: S`.
3. Metas (só informam, `OK`/`FALHA`):
   - **Meta 1**: Caramelo ≥ Ouro (3★) no dia em que a campanha acaba (A).
   - **Meta 2**: todo guardião grátis visível ≥ Prata no dia 60 (A).
   - **Meta 3**: nenhum guardião em Ultimate antes do dia 90 (B) e o Caramelo em Ultimate até o
     dia 365 (B).
   - Informativo: quem não chega a Ultimate em 365 dias (B).

**Funções e constantes que a simulação usa** (as do jogo, sem copiar):
`Economy.fresh_guardians`, `rewards_for`, `add_fragments`, `apply_unlocks`, `GUARDIAN_ORDER`,
`visible_guardians`, `is_paid`, `GUARDIAN_STARS_MAX`, `MODE_PROGRESSION`;
`Rules.solve`, `Rules.stars`; `LevelLoader.load_game`, `load_daily`, `load_infinite`,
`launch_override`; `Infinite.required_book`, `Infinite.total`; `Calendar.add_days`. O fim de
capítulo (`chapter_done`) vem da troca de `book` entre fases seguidas, não de uma lista. O que ainda não existe no código (§22.1, §22.3, §22.5) entra na ferramenta
como cópia local com o mesmo nome (`_star_cost`, `_fragments_for`, `_can_raise`) e o comentário
`# P46b: trocar por Economy.<nome>`; nada novo em `economy.gd` no P46. O P46b troca as cópias e
um teste confere que elas sumiram. Pode usar `Profile.fresh` + `record_result` em vez do
dicionário de guardiões, desde que os números sejam os mesmos.

**Testes da ferramenta (≥ 4)**: duas execuções = o mesmo relatório; `--costs` muda só as colunas
de dia; antes do Rio vencido, Cobra, Boto e Galafuz têm 0 fragmento do Infinito (`required_book`);
o Curupira nunca sobe; em toda linha, dia Prata ≤ Ouro ≤ Platina ≤ Ultimate.

#### 22.9.1 Resultado da simulação (2026-12-11)

`bash tools/godot.sh stars` (≈ 6 s, os dois builds e as duas tabelas; relatório completo em
`reports/p46/simulacao.md` e `reports/p46/estrelas_<build>_<custos>.md`/`.csv`, fora do git).
Testes da ferramenta: `bash tools/godot.sh stars --selftest` (os 4 casos acima + "dois relatórios
iguais", 106 verificações, 0 falhas; fora do gate, não ficam em `tests/`). Duas execuções seguidas
dão arquivos idênticos.

Constantes: 5 fases da campanha e 5 do Infinito por dia; Desafio de 2027-01-01 em ciclo de 90 dias
(o arquivo tem 90). Campanha acaba no **dia 14** (normal, 70 fases) e no **dia 10** (lançamento,
50); o Infinito abre no **dia 6** (fim d'A Mata). A = 60 dias + 100 fases do Infinito; B = 365 dias
+ Infinito inteiro (300 / 200).

| Build | Custos (total até Ultimate) | Meta 1 | Meta 2 | Meta 3 |
| --- | --- | --- | --- | --- |
| normal | 10/25/50/100 (185) | OK | OK | **FALHA** (Ultimate antes do dia 90: Caramelo 19, Iara 50, Saci 51, Cobra 63, Lobisomem 71) |
| normal | 10/30/80/200 (320) | OK | OK | OK (Caramelo Ultimate no dia 96) |
| lançamento | 10/25/50/100 (185) | OK | OK | **FALHA** (Caramelo 24, Iara 56, Saci 70, Cobra 84) |
| lançamento | 10/30/80/200 (320) | OK | OK | OK (Caramelo Ultimate no dia 96) |

Por guardião. As colunas de custo são do **cenário B**: célula = `★ no fim da campanha · dia
Prata/Ouro/Platina/Ultimate` (`—` = não chega em 365 dias). "★ no dia 60 (cenário A)" = `★ no fim`
do cenário A (60 dias, Infinito parado em 100 fases), na forma `10/25/50/100 · 10/30/80/200`
(Curupira: 1★, emprestado). "Ganho em 365 d" é do B e não depende do custo.

**Build normal**

| Guardião | B: 10/25/50/100 | B: 10/30/80/200 | ★ no dia 60 (cenário A) | Ganho em 365 d (campanha + Desafio + Infinito) |
| --- | --- | --- | --- | --- |
| Caramelo | 4★ · 1/3/7/19 | 4★ · 1/4/9/96 | 5★ · 4★ | 552 (138 + 315 + 99) |
| Saci | 4★ · 2/5/14/51 | 3★ · 2/6/28/163 | 4★ · 4★ | 514 (75 + 363 + 76) |
| Iara | 4★ · 2/7/13/50 | 3★ · 2/7/25/140 | 4★ · 4★ | 583 (57 + 438 + 88) |
| Curupira | emprestado (comprando no dia 365: 2★) | emprestado (2★) | 1★ · 1★ | 21 (21 + 0 + 0) |
| Batatão | 2★ · 6/21/65/283 | 2★ · 6/24/141/— | 3★ · 3★ | 223 (24 + 156 + 43) |
| Boitatá | 3★ · 5/11/44/155 | 3★ · 5/13/68/334 | 3★ · 3★ | 358 (27 + 279 + 52) |
| Cobra Grande | 3★ · 9/14/32/63 | 3★ · 9/14/42/179 | 4★ · 3★ | 537 (27 + 423 + 87) |
| Boto | 2★ · 10/—/—/— | 2★ · 10/—/—/— | 2★ · 2★ | 27 (15 + 0 + 12) |
| Galafuz | 2★ · 8/17/36/122 | 2★ · 8/24/52/287 | 3★ · 3★ | 385 (18 + 306 + 61) |
| Mula sem Cabeça | 2★ · 11/23/61/204 | 2★ · 11/30/93/— | 3★ · 3★ | 292 (24 + 234 + 34) |
| Lobisomem | 3★ · 6/13/46/71 | 3★ · 6/14/55/201 | 4★ · 3★ | 479 (33 + 369 + 77) |
| Mãe-de-Ouro | 2★ · 13/52/198/— | 2★ · 13/54/329/— | 3★ · 2★ | 123 (18 + 84 + 21) |

**Build de lançamento**

| Guardião | B: 10/25/50/100 | B: 10/30/80/200 | ★ no dia 60 (cenário A) | Ganho em 365 d (campanha + Desafio + Infinito) |
| --- | --- | --- | --- | --- |
| Caramelo | 4★ · 1/3/7/24 | 4★ · 1/4/9/96 | 5★ · 4★ | 668 (117 + 471 + 80) |
| Saci | 3★ · 2/6/18/70 | 3★ · 2/6/31/171 | 4★ · 4★ | 557 |
| Iara | 3★ · 2/7/11/56 | 3★ · 2/7/23/153 | 4★ · 4★ | 607 |
| Curupira | emprestado (comprando no dia 365: 3★) | emprestado (3★) | 1★ · 1★ | 42 (18 + 24 + 0) |
| Batatão | 3★ · 4/9/58/192 | 2★ · 4/12/98/— | 3★ · 3★ | 297 |
| Boitatá | 3★ · 4/10/30/106 | 2★ · 4/12/45/218 | 4★ · 4★ | 496 |
| Cobra Grande | 2★ · 8/16/35/84 | 2★ · 8/19/42/186 | 4★ · 3★ | 552 |
| Boto | 2★ · 10/145/—/— | 2★ · 10/224/—/— | 2★ · 2★ | 55 |
| Galafuz | 2★ · 8/26/39/137 | 2★ · 8/26/64/294 | 3★ · 3★ | 382 |

Leitura (só informa; o Marco escolheu 10/30/80/200 no OK-P46, D2):
- **10/25/50/100 falha a Meta 3** nos dois builds (a conta de mão do D2 se confirma: Caramelo
  Ultimate em 19–24 dias). **10/30/80/200 cumpre as três metas** nos dois builds; não foi preciso
  propor uma terceira tabela. A folga da Meta 3 é pequena (Caramelo no dia 96, limite 90).
- O ritmo da Ultimate é ditado pelo **Desafio** (72% dos fragmentos ganhos em 365 dias no build
  normal; 57% no Caramelo), que é 1 por dia:
  com 10 fases da campanha e 10 do Infinito por dia (rodada extra, fora do relatório), o Caramelo
  continua na Ultimate no dia 96 com 10/30/80/200. Só Prata, Ouro e Platina adiantam.
- O Caramelo termina a campanha em **Platina (4★)** com as duas tabelas (Meta 1 pede só Ouro).
- **Boto**: nunca passa de Prata no build normal (27 fragmentos em 365 dias): está em 3 mãos do
  Desafio e em 27 do Infinito, mas o exemplo do solucionador o usa em nenhum Desafio e em só 12
  fases do Infinito. **Curupira**:
  o exemplo nunca o usa no Desafio normal nem no Infinito. Mãe-de-Ouro, Batatão e Mula também
  ficam sem Ultimate com 10/30/80/200. Isso é de **conteúdo** (quem aparece nos exemplos), não de
  custo; o jogador real pode escolher soluções com eles.

### 22.10 Reconciliação com a §20 (o que cai, o que fica)

| Item | Destino | Como fica |
| --- | --- | --- |
| Princípio 1 (só jogar dá fragmento, ★ e habilidade; dinheiro nunca) | **fica** | ampliado no §22.5: estrela só com fragmento; nada pago dá fragmento |
| Princípio 2 (tudo em Poder 1; "Ajuda: Poder 2" do M1) | **fica** a parte do Poder 1; a Ajuda vai ao **D1** | a ★ nunca muda Poder (§22.2) |
| Princípio 3 (nenhuma moeda nova; nível calculado; fragmentos **nunca gastos**) | **cai** | fragmento é gasto na estrela; "nenhuma moeda nova" continua verdade |
| 20.1 estrela nova na campanha e no Treino | **fica** | é o §4 de hoje |
| 20.1 fase nova do Infinito, 1 por tipo (M7) | **fica**, passa do P43b para o P46b | §22.5 |
| 20.1 feito novo (2/3/5) e parceria do Álbum (2 + 2) | **fica** (P43b) | só fonte de fragmento e enfeite; **não** é condição de estrela |
| 20.1 "o desbloqueio por 10 não muda" | **fica** | §22.4 |
| 20.2 `hero_level`, `fragments_for_level`, tabela de Nv | **cai** | o Nível é o comprado com moedas (§3), ou some se o D1 mantiver o M1 |
| 20.3 `level_ups`, `COINS_PER_HERO_LEVEL`, `Saci subiu para o Nv 7! +10 moedas` | **cai** | no lugar: `Saci pode subir para Prata!` (§22.7) |
| 20.4 ★ calculada (Nv 5 / 10 + bronze / 20 + prata / 30 + ouro) e `Economy.card_stars` | **cai** | ★ gravada, sobe por `raise_star`; `card_tier`, `star_cost` |
| 20.4 coluna "Desbloqueia" (pose, golpe caprichado, voz, finalizador) | **fica** (visual) | por categoria (§22.2) |
| 20.5 `ability_level` e "Habilidade N" | **muda** (D3) | sai o número; Prova de Poder 2 abre no Ouro (3★), de Poder 3 no Platina (4★) |
| 20.5 frase do Curupira, ET e Cuca | **muda o texto** | `O golpe do Curupira é o mesmo em toda categoria.` (P43, CARTOES) |
| 20.6 "nível não é gravado" | **cai** | `nivel` continua gravado (§9) |
| 20.6 reembolso do `nivel` (M6) e `evolucao` descartada | **D1** | só se o M1 ficar |
| 20.6 `feitos` no perfil | **fica** (P43b, próxima versão livre: v6) | — |
| 20.6 ★ recalculada ao carregar | **cai** | estrela só muda por `raise_star` |
| 20.7 casos 1–5 (tabela e subida de nível) | **cai** | — |
| 20.7 casos 6 e 7 (★, habilidade, emprestado) | **reescritos** | §22.8 casos 1–2, 8 e 13 |
| 20.7 caso 8 (campanha em Poder 1) | **fica** | §22.8 caso 14, com 5★ |
| 20.7 caso 9 (Prova) | **fica** | a Prova abre no Ouro (P45) |
| 20.7 caso 10 (migração da Coleção) | **D1** | — |
| 20.7 casos 11 e 12 (dinheiro, determinismo) | **fica** | §22.8 caso 18 |
| §4 e §5.3 (fragmentos não gastos no desbloqueio) | **fica** | desbloquear não gasta; só a estrela gasta |
| §14 ("custo em fragmentos para subir estrela" fora do escopo) | **cai** no P46b | — |
| §15.2–§15.3 e M4 (★ da carta paga sobem emprestada) | **muda** | acumula emprestado; sobe só depois da compra (§22.4) |
| MD5 (Curupira grátis pela ★5 emprestado) | **muda** (D4) | a ★5 emprestada deixa de existir |
| PROPOSTA §4.3 ("continuam não sendo gastos", ★ por 10/30/60/100) e M8 (números) | **substituídos** | §22.1; bronze 2, prata 3, ouro 5 ficam |
| PROPOSTA M1 (nível deixa de dar Poder; Ajuda) | **D1** | — |
| PROPOSTA M10 (tela `Coleção`) | **muda** | a Galeria do P48 é a coleção; o nome vai ao D5 |

### 22.11 Efeito nos prompts da Fase I

| Prompt | Efeito | O que sai | O que fica |
| --- | --- | --- | --- |
| P43 | encolhe | §20.2–§20.4, nível do herói, INFINITO §7 (vai para o P46b) | ids dos feitos, exceção de feito no DESAFIO §5, verso da carta no CARTOES; se o D1 mantiver o M1, a MUDANÇA dos §2/§3/§6/§8/§10/§12 e a Ajuda |
| P43b | encolhe; passa a depender também do P46b (`fragments_for`) | `hero_level`, `fragments_for_level`, `card_stars`, `ability_level`, `COINS_PER_HERO_LEVEL`, `level_ups`, ★ recalculada, linha `Nv N · F/G · ★S · Habilidade H`, fragmento do Infinito | `feats.gd`, parcerias, `feitos` no perfil (v6); com o M1, Ajuda e reembolso. Testes: casos 1–9 da PROPOSTA §6 (10 e 11 só com o M1; o 12 caiu) e os casos 8, 11 e 12 da §20.7 (mais o 10 com o M1) |
| P43c | muda de objetivo | calibrar o Nv 30 e a ★5 (agora é a simulação do P46) | "todo feito alcançável em Poder 1" no validador; rodar de novo a simulação do §22.9 com feitos e parcerias; custo só muda com DECISOES |
| P44 | absorvido pelo P47 + P48 (D5) | festa de nível; tela `Coleção` separada | verso (frase, 3 feitos, carreira, Álbum, `Sua`/`Emprestada`), enfeites desligáveis e estilos com moedas viram item do P48 (ou um P48b depois do P43b) |
| P45 | ajuste | "abre na Habilidade 2/3"; dependência do P44 | 3 Provas do Caramelo com Poder no JSON; abrem no Ouro e no Platina (D3); dependem do P46b e da tela com o botão `Provas` (P48, ou a tela Guardiões atual se o Marco quiser o piloto antes) |

### 22.12 Decisões para o Marco no OK-P46

OK-P46 dado em 2026-12-11. Registrado aqui só o que o Marco decidiu de forma explícita (D2); as
demais ficam como estavam até ele dizer.

- **D1 — Nível e o M1.** A Fase J diz "o Nível (1–30, moedas, Poder) continua separado e não
  muda", com `Evoluir` no P48 e medalhão de Nível na carta; o M1 aprovado em 2026-12-09 tirava o
  Poder do Nível e punha a `Ajuda: Poder 2`. **Recomendo**: o Nível de moedas fica como hoje
  (§2, §3, §6, §8, já testados) e o M1 sai do P43/P43b, registrado para voltar antes da Fase L
  (quando moeda puder ser vendida, o caminho "moeda → Poder" volta a pesar). Alternativa: manter o
  M1; aí o medalhão de Nível e o `Evoluir` saem do P47/P48.
- **D2 — Custos. DECIDIDO (Marco, OK-P46, 2026-12-11): 10/30/80/200 (320 no total).** Registro:
  a proposta inicial era 10/25/50/100 (185); conta de mão e simulação (§22.9.1) mostraram o
  Caramelo em Ultimate em 19–24 dias, o que **falha a Meta 3**; 10/30/80/200 cumpre as três metas
  nos dois builds (Caramelo Ultimate no dia 96).
- **D3 — Habilidade vira porta da Prova.** Sem o número "Habilidade": Prova de Poder 2 abre no
  Ouro (3★), de Poder 3 no Platina (4★). A estrela abre a porta; o Poder é o da fase, igual para
  todos.
- **D4 — Curupira.** Emprestado acumula e não sobe; depois da compra gasta o que juntou (muda o
  M4). O MD5 ("seu pela ★5 emprestado") precisa de outro gatilho; proposta: "juntou o custo total
  até a Ultimate emprestado" (320 com os custos aprovados), só quando a F1 for escrita.
- **D5 — P44.** Absorvido pelo P47 + P48 (a Galeria é a coleção). Nome da tela: `Guardiões`
  (como no P48) ou `Coleção` (M10).
- **D6 — Desbloqueio fora da campanha.** Fragmento do Desafio e do Infinito também desbloqueia
  (pode dar a Mula antes do Interior). Recomendo sim: uma regra só, "juntou 10, é seu".
- **Pendência registrada, fora da Fase J**: o PLANO_MONETIZACAO (MD1 opção C e passe grátis) dá
  fragmentos por sorteio e por passe, o que contradiz o princípio 1; fica para a Fase L.

## 23. Mapa em trilha (P52)

> **MUDANÇA DE INTERFACE (testada):** a tela Capítulos (§21.2, §17.4) e a lista de fases dos
> capítulos 1 a 3 saem; entra uma **trilha única**, de baixo para cima. A lista de fases continua
> só para o Treino e o Sandbox. Testes reescritos (sem apagar caso, sem afrouxar) no 23.13;
> DECISOES 2026-12-16 (P52).

Só interface e dados de apresentação. **Nenhuma regra muda**: `docs/RULES.md`,
`scripts/rules*.gd`, goldens, hash de `determinism`, fases, `Profile` (formato **e** funções),
`Economy`, `record_result`, `open_chapters`, `ensure_open`, `Daily`, `Infinite`, `Energy`. A
trilha só **lê** `profile.liberadas`, `profile.stars` e a chave de estrelas (`app.chapter_key`,
§17.3); nunca chama `save`, `record_result`, `ensure_open`, `open_chapters`, `spend_*`. **Nenhum
campo novo no perfil** (`user://perfil.cfg` igual, `FORMAT_VERSION` igual): todo estado sai do
perfil salvo; o único dado novo de sessão (o "andar" do token, 23.5) fica **em memória** no `main`
e se perde ao fechar o app sem perda de progresso. Escrito em 2026-12-16 sobre a proposta C
(`docs/analise/C_proposta_trilha.md`), conferido contra `scripts/main.gd`, `chapters_screen.gd`,
`levels_screen.gd`, `game_screen.gd` (`_record`, `_has_next`, `go_back`), `trail_state.gd` (P51),
`level_loader.gd`, `art_catalog.gd`, `data/arte.json` e `art/manifesto.json`. Textos de tela:
CARTOES §10.

**Fica de fora do P52** (proposta C, para um P52b com o Marco): hora do dia por degradê, adornos
"ferido/curado", cameos de guardião, partículas, chips de capítulo, balão da fase (o toque joga
direto), ramal do Desafio do Dia (a Início já tem a faixa, CARTOES 9.4), Infinito na trilha,
`data/trilha_cenario.json`, opção `reduzir_animacao`, nó "chefe" (P40 bloqueado: a última fase é
`prova`).

### 23.1 Contratos (nomes fixos; código em inglês)

- `scripts/map/trail_state.gd` (existe, P51; continua puro: só `static`, sem `Node`, `Time`,
  `randi`, `randf`, arquivo nem `ProjectSettings`). Acrescenta: `const FOCUS_RATIO := 0.62`,
  `const FAR_RATIO := 0.6`, `trail_ids(levels, launch) -> Array` (23.2), `node_states(levels,
  profile, launch, all_open) -> Dictionary` (23.2), `token_id(levels, profile, launch) -> String`
  (23.4), `portal_states(levels, profile, launch, min_stars: Array, all_open) -> Dictionary`
  (23.3), `walk_plan(levels, launch, from_id, to_id) -> Dictionary` (23.5), `focus_scroll(up: int,
  content_h: int, view_h: float, ratio := FOCUS_RATIO) -> int` e `far_from_view(up, content_h,
  scroll: float, view_h: float) -> bool` (23.6), `marco_stars(levels, profile, id) -> Array`
  (23.8). `continue_target` não muda.
- `scripts/map/trail_map.gd` (**novo**, `extends RefCounted`, só `static`; puro salvo
  `load_map`, que lê arquivo): constantes de 23.9, `build(levels: Array) -> Dictionary`,
  `to_text(data: Dictionary) -> String`, `load_map(path: String, levels: Array) -> Dictionary`,
  `content_height(data: Dictionary, chapters: int) -> int`, com `chapters` = **número de capítulos
  visíveis na trilha** (`n − 1`: 3 no build completo → 10.540; 2 no lançamento → 7.120) =
  `up` do portal de `data.chapters[chapters − 1]` `+ top_pad`; `chapters` acima do tamanho da
  lista satura no tamanho; `chapters ≤ 0` → `top_pad + BASE_FIRST` (só defesa; não acontece). A
  tela chama `content_height(map, app.game_chapter_count() − 1)`.
- `scripts/map/trail_art.gd` (**novo**, só `static`): `const SLOTS` (23.11), `path(slot) ->
  String`, `texture(slot) -> Texture2D`.
- `tools/gen_mapa.gd` (**novo**, `extends SceneTree`, `_initialize()`, `quit(código)`) e a linha
  `mapa) headless --script res://tools/gen_mapa.gd -- "$@" ;;` em `tools/godot.sh` (23.9).
- `tools/validate_levels.gd`: confere `data/mapa.json` (23.9).
- `scripts/ui/trail_screen.gd` (**novo**, `extends Control`): `setup(main)`, `refresh(focus_id
  := "")`, `apply_focus()`, `advance_trail(dt: float)`, `skip_walk()`, `press_node(id)`,
  `press_portal(book)`, `go_current()`, `set_msg(text)`, `node_state(id) -> String`,
  `chapter_locked(book) -> bool`, `node_center(id) -> Vector2`, `token_position() -> Vector2`;
  membros `scroll` (`ScrollContainer`), `world` (`Control`), `nodes` (id → `Button`),
  `banner_labels` (book → `Label`), `portals` (book → `Control`), `treino_btn`, `sandbox_btn`,
  `current_btn`, `msg_label`, `token` (`Control`), `token_id`, `focus_id`, `states`,
  `portal_info`, `map`, `content_h`, `walk` (Dictionary), `walk_t`, `walking`, `trail_t`;
  constantes `WALK_STEP := 0.8`, `WALK_PORTAL := 1.2`, `POP := 0.3`, `RING_PERIOD := 1.6`,
  `HOPS := 3`, `HOP_H := 14.0`, `SHAKE := 0.25`.
- `scripts/main.gd` (alterado): `var trail: Control`, tela `"trail"` em `screens` (sai
  `"chapters"`), `var trail_walk_from := ""`, `func open_trail(focus_id := "")`;
  `open_chapters()` vira uma linha: `open_trail()` (o nome fica para quem já chama: Início,
  `continue_game`, playtest). `open_levels(book)` com `1 ≤ book < game_chapter_count()` →
  `open_trail(<primeiro id de book>)`; com `book` 0 (Treino) ou Sandbox, a lista como hoje.
  `go_back`: `"trail"` → `open_home()`; `"levels"` → `open_trail()`; `"game"` (campanha, fora de
  desafio/Infinito): `book ≥ 1` e não Sandbox → `open_trail(level["id"])`, senão
  `open_levels(book)` como hoje.
- `scripts/ui/game_screen.gd` (alterado): em `_record`, depois de `record_result`, se
  `level_result["win"]`, `level_result["best_stars"] == 0` (era 0 antes desta vitória: vitória
  **nova**) e `int(level["book"]) ≥ 1` → `app.trail_walk_from = id`. `list_btn.text` = `Trilha`
  quando `1 ≤ book < app.game_chapter_count()`, senão `Lista de fases` (Treino, Sandbox).
- `scripts/ui/chapters_screen.gd`: **apagado** (a linha de capítulo fechado, `_locked_line`, vai
  para `trail_screen.gd` com o mesmo texto). `levels_screen.gd` e `chapter_art.gd` ficam.

### 23.2 Nós e estados (`node_states`)

**Nós da trilha** = `trail_ids(levels, launch)`: ids de `levels` com `1 ≤ book < n`, na ordem de
`levels`, com `n = LevelLoader.LAUNCH_CHAPTERS` se `launch`, senão `GAME_CHAPTERS.size()` (mesmas
candidatas do `continue_target`, CARTOES 9.3). Fora: Treino (`book` 0, 23.7), Sandbox e, no
lançamento, O Interior.

`node_states(levels, profile, launch, all_open)` devolve, para cada nó, `{"state": String,
"stars": int}` com `stars = clampi(profile.stars.get(id, 0), 0, 3)` e, nesta ordem:

| Estado | Quando | O que mostra |
| --- | --- | --- |
| `vencida` | `stars ≥ 1` | 1–3 estrelas cheias e o resto vazias |
| `atual` | `t = continue_target(levels, profile, "progressao", launch)` tem `kind == "continue"` e `id == t["id"]` | anel dourado; sem estrelas |
| `aberta` | `liberadas` tem o id, **ou** `all_open` | 3 estrelas vazias (é o "vencida com 0★" do pedido: liberada, sem estrela, e não é a atual; acontece em perfil migrado e no Teste/Debug) |
| `bloqueada` | o resto | cadeado; toque só avisa (23.10) |

- No máximo **um** nó `atual`. Tudo vencido, ou capítulo seguinte preso na chave: nenhum `atual`.
- `all_open` = `app.testing() or app.settings.debug`: nada aparece como `bloqueada` (como a
  lista de hoje no Teste e no Debug), mas `atual`, estrelas e token continuam os do **perfil
  salvo** (o Teste não muda o perfil, §12). `mode` não entra em nada (CARTOES 9.3).
- Estrela fora de 0–3 no perfil já foi saturada ao carregar (§9.2); a função satura de novo.

### 23.3 Portão (chave de estrelas, §17) e fim de capítulo (`portal_states`)

Cada capítulo da trilha `b` (`1 ≤ b < n`) termina num **portal**. `portal_states(...)` devolve
book → `{"state", "have", "need", "done"}`, com `ids_b` = ids do capítulo `b` na ordem, `done =
stars.get(ids_b.back(), 0) ≥ 1`, `have = Economy.chapter_stars(stars, ids_b)`, `need =
clampi(min_stars[b + 1], 0, 3 × ids_b.size())` (`need = have = 0` no último capítulo visível):

| Estado | Quando (primeira linha que vale) | Desenho | Placa | Toque |
| --- | --- | --- | --- | --- |
| `em_breve` | `b == n − 1` e `launch` | portal fechado (cipó + cadeado) | `<win de b>` (só se `done`) e `Em breve.` | nada |
| `fim` | `b == n − 1` (build completo) | aberto se `done`, senão fechado sem cadeado | `<win de b>` só se `done` | nada |
| `aberto` | a 1ª fase de `b + 1` está em `liberadas`, ou `all_open` | aberto | `<win de b>` só se `done` | nada |
| `chave` | `done` (a última de `b` vencida; só a chave segura `b + 1`) | fechado + cadeado | `★ <have>/<need>` | mensagem de chave (23.10) |
| `fechado` | o resto | fechado + cadeado | nenhuma | `Vença as fases anteriores para abrir.` |

`<win de b>` = `GAME_CHAPTERS[b]["win"]` (`A mata está a salvo!`, `O rio está a salvo!`, `O
interior está a salvo!`). Com todos os mínimos 0 (hoje), `chave` nunca acontece: `open_due_chapters`
abre `b + 1` na mesma vitória. A função **não abre** nada (não mexe em `liberadas`).

**Começo de capítulo**: acima do portal de `b − 1` (e, para a Mata, acima do Treino) fica a
**faixa do capítulo** `banner_labels[b]` (painel 480×100, não é botão), com o mesmo texto do botão
da tela Capítulos de hoje:

- aberto (`app.is_open(<índice da 1ª fase de b>)`): `Cap. <b> · <nome>\n<D>/<T> fases · <S>/<3T> ★`
  (`D` = fases de `b` com ≥ 1★, `S` = soma das estrelas, `T` = nº de fases de `b`);
- fechado: `Cap. <b> · <nome>\n★ <have>/<need> para abrir` se `need > 0` e `have < need`
  (`app.chapter_key(b)`), senão `Cap. <b> · <nome>\nbloqueado`.

`chapter_locked(b)` = fechado. O `Label` da faixa do capítulo do token usa a variação
`GoldLabel`; os outros, `CardTitle`. Sem token, nenhuma faixa em `GoldLabel`.

### 23.4 Token do Caramelo (`token_id`)

`t = continue_target(levels, profile, "progressao", launch)`:

| `t.kind` | Token fica em |
| --- | --- |
| `continue` | `t.id` (o nó `atual`) |
| `gate` | a **última** fase do capítulo `t.gate_book − 1` (ao pé do portal fechado pela chave) |
| `replay` | `t.id` (a última vencida da trilha: `c3-20`, ou `c2-20` no lançamento) |
| `none` | `""`: sem token |

O token nunca vai para o Treino nem para o Sandbox. Desenho: ao lado do nó, centro = centro do
nó + `(d × 72, −24)`, `d = −1` se `x ≥ 360`, senão `+1` (lado de dentro da serpentina), 88×88,
`mouse_filter = IGNORE`. Com arte (`Kit.art_on()` e `Kit.catalog().has_art("caramelo")`):
`caramelo_idle_v3` por `AtlasTexture`, região `frame_region("caramelo", trail_t)` (12 quadros,
8 fps, em laço, como CARTOES 9.6). Sem arte: círculo de raio 36 na cor do Caramelo
(`guardians.gd`) com a letra `C`.

### 23.5 O token anda só depois de vitória NOVA

- **Marca** (em memória, `main.trail_walk_from`): só o `_record` grava, só quando a vitória é a
  **primeira** daquela fase (`best_stars` era 0) e a fase é de `book ≥ 1` (23.1). Rejogar fase
  vencida (mesmo subindo estrela), derrota, Teste, Sandbox, Treino, Desafio e Infinito **não**
  marcam. Vitórias novas seguidas (`Próxima fase`) sobrescrevem: vale a última.
- **Consumo**: todo `refresh` da trilha lê a marca e a zera (`app.trail_walk_from = ""`) **antes**
  de desenhar, ande ou não. Reabrir a trilha nunca repete a caminhada. Fechar o app perde só a
  animação.
- `walk_plan(levels, launch, from_id, to_id)`, com `to_id = token_id(...)` e `order =
  trail_ids(levels, launch)`: devolve `{"walk": true, "from", "to", "portal": book(from) !=
  book(to)}` se `from_id != ""`, os dois estão em `order` e `order.find(to_id) ==
  order.find(from_id) + 1`; senão `{"walk": false, "from": from_id, "to": to_id, "portal":
  false}`. Ex.: venceu `c1-07` pela 1ª vez → `c1-07 → c1-08`; venceu `c1-20` e O Rio abriu →
  `c1-20 → c2-01` com `portal`; venceu `c1-20` e a chave segurou O Rio → token em `c1-20`, sem
  caminhada.
- **Caminhada** (`walking = true`, relógio `walk_t` em `advance_trail(dt)`, sem `Tween`):
  duração `T = WALK_PORTAL` (1,2 s) com `portal`, senão `WALK_STEP` (0,8 s). Posição: reta de
  `from` até `to` (com `portal`: `from` → centro do portal em `T/2` → `to`), `u = walk_t / T`
  saturado em 0–1; com `portal`, a 1ª metade (`u < 0,5`) vai de `from` ao portal e a 2ª do portal
  a `to`, cada uma em reta com o próprio `u` dobrado. Sobre esse ponto do caminho somam-se:
  o **deslocamento lateral** de 23.4, interpolado `lerp(desl(from), desl(to), u) × (1 − sin(π ×
  u))` (vale `desl(from)` em `u = 0` e `desl(to)` em `u = 1`, sem salto, e 0 em `u = 0,5`), e os
  pulinhos `offset_y = −HOP_H × |sin(HOPS × π × u)|`. Consequência exata (testada): com
  `portal`, em `walk_t = T/2` (`u = 0,5`) `token_position()` = centro do portal `+ (0, −HOP_H)`
  (x exato; y 14 px acima, porque `|sin(1,5π)| = 1`). No fim (`u = 1`): token no
  lugar de 23.4, `walking = false`, e o nó `to` (e, com `portal`, a faixa do capítulo novo) dá um
  "pop" de escala `1 + 0,12 × sin(π × p / POP)` por `POP` (0,3 s), `p` = tempo desde o fim da
  caminhada (depois, escala 1). Durante a caminhada o anel do
  `atual` já aparece em `to`; o caminho pisado (23.8) só cresce até `to` no fim.
- **Pular**: qualquer toque na trilha durante a caminhada (nó, portal ou fundo do `world`) chama
  `skip_walk()` (token no fim, `walking = false`, sem pop) e **nunca** abre fase nem rola.
  Exceção só de aviso: se o toque foi num nó `bloqueada` ou num portal `chave`/`fechado`, depois
  do `skip_walk()` vale também a reação de 23.10 (tremida do nó e `set_msg(...)`), que não muda
  estado nem navega. Toque em nó `atual`/`aberta`/`vencida` ou em qualquer outro lugar: só o
  `skip_walk()` (e `msg_label` não muda).
- Animações ao mesmo tempo: token parado (8 fps), anel do `atual` e, só durante a caminhada, o
  token andando e um pop. `_process` só roda com a trilha visível.

### 23.6 Rolagem inicial e "Fase atual"

Coordenadas: o mundo da trilha tem altura `content_h` (23.9) e `up` medido **de baixo para
cima**; no `world`, `y = content_h − up` e `x = x_mapa × world.size.x / 720`.

- **Foco** ao abrir (`refresh(focus_id)` e depois `apply_focus()`, assim que `scroll.size` está
  pronto):
  1. caminhada pendente → o **ponto médio** entre `from` e `to` no meio da vista:
     `focus_scroll(up_médio, content_h, view_h, 0.5)`;
  2. senão `focus_id` (o `go_back` do jogo passa a fase que acabou de jogar), se for nó da trilha;
  3. senão o nó do token; 4. sem token, o primeiro nó (`c1-01`).
  `focus_scroll(up, content_h, view_h, ratio) = clampi(roundi(content_h − up − ratio × view_h),
  0, max(0, content_h − roundi(view_h)))`: o nó fica a 62% da altura da vista **contando do topo**
  (mais espaço acima, onde está o que vem), salvo nas pontas. `view_h = scroll.size.y`.
  **Pontas (exato)**: a altura do nó na vista é `y = (content_h − up) − scroll_vertical` e vale:
  - `y = 0,62 × view_h` quando `up ≥ 0,38 × view_h` **e** `content_h − up ≥ 0,62 × view_h`;
  - na ponta de baixo (`up < 0,38 × view_h`; rolagem no máximo, `content_h − view_h`): `y =
    view_h − up` (o nó fica `up` px acima do pé da vista, mais baixo que 62%);
  - na ponta de cima (`content_h − up < 0,62 × view_h`; rolagem 0): `y = content_h − up`.
  Fórmula única para teste: `y = max(0,62 × view_h, view_h − up)` fora da ponta de cima (± 2 px,
  arredondamento). Com as fases de hoje: `c1-01` (`up` 430) só fica a 62% com `view_h ≤ 1131`
  (`430 / 0,38`); `c1-07` (`up` 1330) fica a 62% com `view_h ≤ 3500`; `c3-20` e `c2-20`
  (lançamento) caem na ponta de cima (rolagem 0).
- **`current_btn` ("Fase atual")**: visível só com token e `far_from_view(up_token, content_h,
  scroll_vertical, view_h)` = `|(content_h − up_token − scroll) − view_h / 2| > FAR_RATIO ×
  view_h`; recalcula **na hora (síncrono)** a cada mudança de `scroll_vertical`, inclusive por
  código (sinal `value_changed` da barra vertical; depois de `scroll.scroll_vertical = v`, na
  linha seguinte `current_btn.visible` já está certo, sem esperar quadro), e no fim de
  `apply_focus()` e `go_current()`. Toque (`go_current()`): `scroll_vertical =
  focus_scroll(up_token, …, FOCUS_RATIO)` na hora (sem animação) e o botão some. Canto de baixo à
  direita, sobre a rolagem, 24 px acima da borda. Com arte: `ui_botao_redondo` 96×96 com a pata
  desenhada por código (23.11); sem arte: botão de texto `Fase atual`, 160×72.
- A rolagem é a do `ScrollContainer` (vertical; `horizontal_scroll_mode = DISABLED`,
  `scroll_deadzone = 10`): arrastar mais de 10 px não conta como toque no nó (os nós reagem ao
  soltar, `ACTION_MODE_BUTTON_RELEASE`).

### 23.7 Treino (P32b) fora da trilha

- `treino_btn`: botão 320×100 no pé do mundo (`up` 110, centrado), **sem** caminho ligando-o à
  trilha. Texto igual ao botão de hoje: `Treino\n<D>/10 fases · <S>/30 ★`. Sempre ativo; tocar →
  `app.open_levels(0)` (a lista do Treino como hoje). `Voltar` da lista → trilha.
- As fases do Treino não são nós, não têm token, não marcam caminhada e não mudam nenhum estado da
  trilha (§21.4: as estrelas do Treino não abrem nada).
- **Sandbox** (só com Debug): `sandbox_btn` `Sandbox` à direita do cabeçalho →
  `app.open_levels(<book do sandbox>)`; invisível sem Debug.

### 23.8 Caminho, nós e marcos (desenho)

- **Caminho**: linha poligonal pelos centros, na ordem: nós de `b = 1`, portal 1, nós de `b = 2`,
  portal 2, … até o portal do último capítulo visível. **Pisado** = do primeiro ponto até o nó do
  token (inclusive os portais antes dele): `Line2D` largura 40 com a textura da vaga `caminho`
  (`trilha_1_v3`, aprovada, `texture_mode = TILE`); sem arte, cor `#B5895A`, largura 24. **À
  frente**: bolinhas de raio 6 a cada 28 px, `#B5895A` com alfa 0,7, num único `_draw`
  (redesenha só quando o estado muda). Sem token: tudo "à frente".
- **Nó** (`Button` `flat`, `focus_mode = NONE`, nome = id; raio 52, `prova` 72; alvo de toque =
  o quadrado do círculo: 104×104 e 144×144). Número da fase em 34 (`prova` 40), cor `#2A1C12`;
  em `bloqueada`, `#4A4640`. Sem as vagas aprovadas (23.11), formas por código:

  | Estado | Disco | Por cima |
  | --- | --- | --- |
  | `bloqueada` | `#6E6A60`, contorno `#3A2A20` 4 px | `ui_cadeado` 40×40 embaixo do número; sem arte, cadeado desenhado (arco + retângulo `#3A2A20`) |
  | `aberta` | `#D8BE8A`, contorno 4 px | 3 estrelas vazias embaixo |
  | `atual` | `#D8BE8A`, contorno 4 px | anel `#E8B64A` de 8 px no raio + 8, escala `1 + 0,025 × (1 − cos(2π × trail_t / RING_PERIOD))` (1,00 → 1,05) |
  | `vencida` | `#7FA35A`, contorno 4 px | 1–3 estrelas cheias + vazias embaixo |

  Estrelas: fileira centrada 28 px abaixo da borda do disco (`Kit.stars_row(28)` com arte;
  `Kit.stars_text(s)` sem arte). Os 4 estados diferem por **valor e forma** (cinza escuro com
  cadeado < claro < claro com anel < verde com estrelas), não só por cor.
- **`prova`** (última fase do capítulo): disco de raio 72 e três "chifres de raiz" (triângulos
  `#3A2A20`) acima do disco, em todos os estados.
- **`marco`** (fases 5, 10 e 15 de cada capítulo): poste 12×64 e plaquinha 72×36 ao lado de fora
  da serpentina (centro do nó + `(e × 84, −8)`, `e = +1` se `x ≥ 360`, senão `−1`;
  `mouse_filter = IGNORE`) com `<S>/<M> ★`, `[S, M] = marco_stars(levels, profile, id)`: `S` =
  soma das estrelas das fases do mesmo capítulo com número 1 até o do marco, `M = 3 ×` esse
  número. Só leitura; não é mecânica.
- **Portal** (240×160, centrado em `x = 360`): dois pilares 28×140 `#5B3A22` e um arco por cima;
  fechado = três cipós ondulados `#3F6B2E` entre os pilares + `ui_cadeado` 48×48 (sem cadeado no
  `fim`). Placa (23.3) logo abaixo do arco, `CardText` 22, até 2 linhas.
- **Fundo**: cada capítulo visível ocupa a faixa de `up` de `lo` (0 para a Mata; `base_b` para os
  outros) até `base_{b+1}` (o último, até `content_h`), dividida em **3 bandas iguais** (divisão
  inteira; a de cima fica com o resto), de baixo para cima `f1`, `f2`, `f3`, cada uma um
  `TextureRect` `KEEP_ASPECT_COVERED`, `modulate` (0,82, 0,82, 0,82). Textura = a vaga de 23.11;
  vaga não aprovada → a vaga **aprovada** do mesmo capítulo (`fundo_mata_f1` na Mata,
  `fundo_rio_f2` no Rio), com `flip_h` nas bandas `f2`; O Interior não tem vaga aprovada: cor
  `#22325A`. Sem arte: cores `#2F5D2A` (Mata), `#1F5F6B` (Rio), `#22325A` (Interior). Em cada
  divisa de banda, uma névoa por código (`GradientTexture2D` vertical de 160 px, `#CDEFEA` com
  alfa 0 → 0,5 → 0).

### 23.9 `data/mapa.json` e o gerador

**Geometria** (`TrailMap`, em px lógicos; `x` de 0 a 720, `up` de baixo para cima; nenhum
aleatório, nenhuma semente, nenhum seno):

| Constante | Valor | Uso |
| --- | --- | --- |
| `WIDTH` | 720 | largura de referência de `x` |
| `X_CYCLE` | `[360, 480, 530, 480, 360, 240, 190, 240]` | `x` da fase de número `k` = `X_CYCLE[(k − 1) % 8]` |
| `TRAINING_UP` | 110 | `up` do `treino_btn` (`x` 360) |
| `BASE_FIRST` | 200 | `base` do capítulo 1 |
| `BANNER_OFF` | 80 | faixa do capítulo em `base + 80` (`x` 360) |
| `FIRST_OFF` | 230 | fase 1 em `base + 230` |
| `STEP` | 150 | fase `k` em `base + 230 + 150 × (k − 1)` |
| `PORTAL_OFF` | 200 | portal em `up` da última fase `+ 200` (`x` 360) |
| `NEXT_BASE_OFF` | 140 | `base` do capítulo seguinte = `up` do portal `+ 140` |
| `TOP_PAD` | 220 | `content_height` = `up` do portal do último capítulo visível `+ 220` |
| `MARCOS` | `[5, 10, 15]` | `kind = "marco"` (se não for a última) |

`kind`: `"prova"` para a última fase do capítulo, `"marco"` para os números de `MARCOS`, senão
`"comum"`. Com as fases de hoje (20 por capítulo): `c1-01` (360, 430), `c1-03` (530, 730),
`c1-05` marco (360, 1030), `c1-20` prova (480, 3280), portal 1 (360, 3480), faixa 2 em 3700,
`c2-01` (360, 3850), `c2-20` (480, 6700), portal 2 em 6900, faixa 3 em 7120, `c3-01` (360, 7270),
`c3-20` (480, 10120), portal 3 em 10320; `content_height` = **10.540** no build completo e
**7.120** no lançamento. Entre fases seguidas a distância é ≥ 150 (alvos de 104 com ≥ 46 de folga).

**Formato** (format 1; chaves em inglês, ordem fixa como abaixo):

```json
{"format": 1, "generator": "tools/gen_mapa.gd", "width": 720, "top_pad": 220,
 "training": {"book": 0, "x": 360, "up": 110, "ids": ["p01", "p02", "...", "p10"]},
 "chapters": [
  {"book": 1, "dir": "cap1_mata", "base": 200, "banner": {"x": 360, "up": 280},
   "nodes": [{"id": "c1-01", "number": 1, "x": 360, "up": 430, "kind": "comum"}, "..."],
   "portal": {"x": 360, "up": 3480}},
  {"book": 2, "...": "..."}, {"book": 3, "...": "..."}]}
```

- `TrailMap.build(levels)`: `levels` = `LevelLoader.load_game()` (com `book`/`number`); `training`
  = ids de `book` 0; um item de `chapters` por `book ≥ 1` presente, em ordem; `dir` = último
  trecho de `GAME_CHAPTERS[b].dir`. `to_text(data)` = `JSON.stringify(data, "  ", false) + "\n"`
  (mesma entrada = mesmos bytes).
- **Gerador** `bash tools/godot.sh mapa`: põe `LevelLoader.launch_override = 0` (o arquivo cobre o
  build completo; o lançamento filtra ao ler), `build(load_game())`, grava
  `res://data/mapa.json`, imprime `data/mapa.json: gravado (<N> fases)` e sai com 0; volta o
  `launch_override` para −1. Com `--check`, não grava: igual → `data/mapa.json: OK` (0);
  diferente ou ausente → a linha de erro abaixo (1). Rodar quando entrar, sair ou mudar de id uma
  fase de capítulo (o `level-designer` roda junto com o `validate`).
- **Validador** (`godot.sh validate`): compara o arquivo com `to_text(build(load_game()))` do build
  completo. Ausente → `data/mapa.json: não existe; rode bash tools/godot.sh mapa`; diferente →
  `data/mapa.json: desatualizado; rode bash tools/godot.sh mapa`; os dois dão `RESULTADO: HA
  PROBLEMAS`. Arquivo certo: saída do `validate` igual à de antes do P52.
- **Leitura no jogo** `load_map(path, levels)` (leniente, nunca trava): vale o arquivo se o JSON é
  objeto, `format == 1`, `training.ids` = ids de `book` 0 de `levels` e, para cada `book` b de 1 a
  `n − 1` presente em `levels`, `chapters[b − 1].nodes` tem exatamente os ids de `b`, na ordem, com
  `x`/`up` inteiros. Senão devolve `build(levels)` e dá um `push_warning` (uma vez). Capítulos do
  arquivo além de `n − 1` (O Interior no lançamento) são ignorados.

### 23.10 Toques e navegação

| Onde | Toque |
| --- | --- |
| qualquer lugar, durante a caminhada | `skip_walk()`; nunca abre fase nem rola. Só em nó `bloqueada` ou portal `chave`/`fechado` vem também a tremida/mensagem da linha deles (23.5) |
| nó `atual`, `aberta` ou `vencida` | `app.play_level(<índice>)` (1 toque, sem balão; rejogar é igual a hoje na lista) |
| nó `bloqueada` | fica na trilha, nó treme (`SHAKE` 0,25 s, ±6 px em x) e `set_msg(...)`: `Faltam <N> ★ em <nome de b − 1> para abrir <nome de b>.` se o nó é do capítulo `b ≥ 2`, o portal `b − 1` está em `chave` e `N = need − have > 0`; senão `Vença as fases anteriores para abrir.` |
| portal `chave` / `fechado` | a mesma mensagem do nó bloqueado (`chave` com `N > 0`: a de estrelas) |
| portal `aberto`, `fim`, `em_breve`; faixas; marcos; token | nada (`mouse_filter = IGNORE`) |
| `treino_btn` / `sandbox_btn` / `current_btn` | 23.7 / 23.7 / 23.6 |
| `Voltar` (cabeçalho, Esc, Android) | Início |

- Entradas na trilha: `Jogar` da Início (`open_chapters` → `open_trail`), `Continuar` sem fase
  aberta (CARTOES 9.3), `Voltar` da lista do Treino/Sandbox, `Voltar` (ou `Trilha`) do resultado
  de fase de capítulo (`open_trail(id da fase)`).
- `msg_label` (`MsgLabel`, 22, até 2 linhas, embaixo da rolagem): limpa a cada `refresh` e a cada
  toque que não gere mensagem. Nenhuma mensagem salva nada.
- Cabeçalho: `Kit.header(col, "Trilha", app.go_back, sandbox_btn)`.
- `Próxima fase` no resultado continua indo direto para a fase seguinte (não passa pela trilha);
  a marca da caminhada espera a próxima abertura da trilha.

### 23.11 Arte: só o aprovado; vagas para o resto

Regra: a trilha só carrega textura com `Kit.art_on()` **e** vaga com `"approved": true` **e**
arquivo existente (`ResourceLoader.exists`). Aprovar uma vaga = o Marco aprova no manifesto, e o
`dev-gdscript` troca `false` por `true` naquela linha (registro em DECISOES). Nada é carregado das
outras, nem para pré-carregar. `TrailArt.SLOTS` (vaga → `{"path", "manifest", "approved"}`):

| Vaga | `manifest` (status em 2026-12-16) | `path` | `approved` | Reserva em código |
| --- | --- | --- | --- | --- |
| `fundo_mata_f1` | `fundo_cap1_v3` (aprovado) | `res://assets/backgrounds/mata/mata_manha_v3.png` | true | — |
| `fundo_mata_f2` | `trilha_mata_f2` (gerado) | `res://assets/backgrounds/trilha/trilha_mata_f2_v3.png` | false | `fundo_mata_f1` espelhada |
| `fundo_mata_f3` | `trilha_mata_f3` (refazer) | `res://assets/backgrounds/trilha/trilha_mata_f3_v3.png` | false | `fundo_mata_f1` |
| `fundo_rio_f1` | `trilha_rio_f1` (gerado) | `res://assets/backgrounds/trilha/trilha_rio_f1_v3.png` | false | `fundo_rio_f2` |
| `fundo_rio_f2` | `fundo_cap2` (aprovado) | `res://assets/backgrounds/rio/rio_tarde_v3.png` | true | — |
| `fundo_rio_f3` | `trilha_rio_f3` (gerado) | `res://assets/backgrounds/trilha/trilha_rio_f3_v3.png` | false | `fundo_rio_f2` |
| `caminho` | `tile_trilha` (aprovado) | `res://assets/tiles/trilha/trilha_1_v3.png` | true | linha `#B5895A` |
| `no_pedra` | `trilha_no_pedra` (gerado) | `res://assets/ui/trilha/no_pedra_v3.png` | false | disco 23.8 |
| `no_musgo` | `trilha_no_musgo` (gerado) | `res://assets/ui/trilha/no_musgo_v3.png` | false | disco verde 23.8 |
| `no_prova` | `trilha_no_prova` (gerado) | `res://assets/ui/trilha/no_prova_v3.png` | false | disco 72 + chifres |
| `marco` | `trilha_marco` (gerado) | `res://assets/ui/trilha/marco_v3.png` | false | poste + placa |
| `pegada` | `icone_pegada_atual` (pendente, sem arquivo) | `res://assets/ui/icones/pegada_atual_v3.png` | false | pata: 1 elipse 30×24 + 4 círculos de raio 7, `#3A2A20`, sobre `ui_botao_redondo` |
| `lanterna` | `icone_lanterna_desafio` (pendente, sem arquivo) | `res://assets/ui/icones/lanterna_desafio_v3.png` | false | **sem uso no P52** (ramal do Desafio fica de fora) |
| `portal_mata` | — (fora do manifesto) | `res://assets/ui/trilha/portal_mata_v3.png` | false | portal 23.8 (`b = 1`) |
| `portal_rio` | — (fora do manifesto) | `res://assets/ui/trilha/portal_rio_v3.png` | false | portal 23.8 (`b = 2`, também `em_breve`) |
| `cipo_fechado` | — (fora do manifesto) | `res://assets/ui/trilha/cipo_fechado_v3.png` | false | três cipós 23.8 |

- Também usados (já aprovados, pelo caminho de sempre): `caramelo_idle_v3` (token, `ArtCatalog`),
  `ui_cadeado`, `ui_estrela_cheia`/`ui_estrela_vazia` (`Kit`), `ui_botao_redondo`, `ui_painel`
  (faixas e placas), fontes do tema. O portal do Interior (`b = 3`) não tem vaga: sempre código.
- Atenção do manifesto: o `mata_manha_v3.png` é o destino de `estilo_v3_cenario_mata` (status
  `gerado`) **e** de `fundo_cap1_v3` (status `aprovado`, Marco 2026-12-06); a vaga aponta para o
  `fundo_cap1_v3`, que já é usado no tabuleiro (`data/arte.json`, `fundo.arquivo`).

### 23.12 Versão de lançamento (O Interior escondido)

Com `LevelLoader.is_launch()`: `n = 3`. Nós = `c1-*` e `c2-*` (40); O Interior não aparece (nem
nó, nem faixa, nem portal 3, nem fundo); `content_h = 7.120`. Portal 2 = `em_breve` (placa `Em
breve.`, com `O rio está a salvo!` antes se `c2-20` vencida), sem toque. Nenhum texto visível da
trilha contém `Interior`. Token com tudo vencido = `c2-20`. Uma fase de O Interior em `liberadas`
(perfil vindo do build completo) é ignorada, como no `continue_target`. O arquivo `data/mapa.json`
é o mesmo nos dois builds.

### 23.13 Testes existentes que mudam (sem apagar caso, sem afrouxar; registrar em DECISOES)

Troca mecânica, mesma intenção de cada caso:

| Antes | Depois |
| --- | --- |
| `app.current == "chapters"` (Jogar, Voltar da lista) | `"trail"` |
| `app.current == "levels"` depois do `Voltar` de fase de capítulo 1–3 | `"trail"` e `app.trail.focus_id == <id>` |
| `app.chapters.buttons[b].text` (`b ≥ 1`) | `app.trail.banner_labels[b].text` (mesmo texto) |
| `app.chapters.buttons[b].disabled` (`b ≥ 1`) | `app.trail.chapter_locked(b)` |
| `app.chapters.buttons[0]` (Treino: texto, `pressed`) | `app.trail.treino_btn` (mesmo texto, mesmo destino) |
| `app.chapters.buttons.size()` 4 / 5 no Debug | `banner_labels.size()` 3 + `treino_btn` + `sandbox_btn.visible` (falso / verdadeiro) |
| destaque `PRIMARY` do capítulo mais adiante | faixa do capítulo do token com `GoldLabel` |
| `app.open_levels(1)` + `level_list.buttons[k].disabled` | `app.trail.node_state(<id>) == "bloqueada"`; `nodes[id].pressed` em vez do botão da grade |
| `Lista de fases` no resultado de fase de capítulo | `Trilha` (no Treino e no Sandbox continua `Lista de fases`) |

Arquivos: `tests/test_navegacao.gd` (`Capítulos`, `Fases -> Capítulos`, bloqueio de `c2-01`, Teste
e Debug abertos, sandbox), `tests/test_treino.gd` (casos 1, 2, 9, 11 do §21.12 e a varredura de
textos), `tests/test_interface_arte.gd` (navegação e a vinheta da tela Capítulos: a vinheta fica
só na lista do Treino), `tests/test_clareza.gd` (§17.4: textos `Cap. 3 · O Interior\nbloqueado` e
`★ X/Y para abrir` nas faixas), `tests/test_tela_inicial.gd` (P51-01 e P51-12: `Jogar` →
`trail`; Voltar do jogo do `Continuar` → `trail`), `tests/test_infinito.gd` (Voltar da campanha →
`trail`), `tests/test_energia.gd` (`Jogar` da Início: `"chapters"` → `"trail"`, mesmo caso),
`tests/test_sensacao.gd` (fade da troca de tela depois de `open_chapters()`: `app.current ==
"trail"` e `app.trail.visible`, em vez da tela Capítulos). `tools/playtest.gd`: `open_levels(book)` de capítulo passa a cair na trilha; o jogo da
fase continua por `play_level`; capturas novas `trilha` (perfil novo), `trilha_meio` (c1-07),
`trilha_portao` (`min_stars` `[0, 0, 50, 0]`) e `trilha_lancamento`, em 720×1280 e 1080×2400.
**Não mudam**: `test_golden`, `test_prototipo`, `test_salvar_carregar`,
`test_galeria`, os testes de regra e a lista do Treino.

### 23.14 Casos de teste (P52, ≥ 8)

Notação de P51 (CARTOES 9.14): `L` = `liberadas`, `S` = `stars`; índices de `app.levels` fora do
lançamento: `p01`–`p10` = 0–9, `c1-01` = 10, `c1-07` = 16, `c1-20` = 29, `c2-01` = 30, `c2-20` =
49, `c3-01` = 50, `c3-20` = 69. Vista 720×1280. `launch_override` volta para −1 no fim de cada caso.

**P52-01 · Perfil novo (puro)**: `L = [p01, c1-01]`, `S = {}` → `node_states(..., false,
false)`: 60 entradas (nenhum `p*`), `c1-01` = `{"state": "atual", "stars": 0}`, `c1-02` a
`c3-20` `bloqueada`; `token_id == "c1-01"`; `portal_states`: 1 e 2 `fechado`, 3 `fim` com `done`
falso. `launch = true` → 40 entradas, nenhuma `c3-*`, portal 2 `em_breve`. Mesma entrada = mesma
saída; `trail_state.gd` e `trail_map.gd` sem `Time`, `randi`, `randf`.

**P52-02 · Meio do capítulo, 1–3★ e `aberta` (puro)**: (a) `L = [p01, c1-01..c1-07]`, `S =
{c1-01: 3, c1-02: 1, c1-03: 2, c1-04: 3, c1-05: 3, c1-06: 2}` → `c1-01..c1-06` `vencida` com
essas estrelas, `c1-07` `atual`, `c1-08` `bloqueada`; `marco_stars(c1-05) == [12, 15]`. (b) `L =
[p01, c1-01..c1-05]`, `S = {c1-01: 3, c1-02: 3, c1-04: 2}` → `c1-03` `atual`, `c1-04` `vencida`
2, `c1-05` `aberta` 0. (c) (a) com `all_open = true` → `c1-08..c3-20` `aberta`, `c1-07` ainda
`atual`, token `c1-07`. (d) `S[p01..p10] = 3` a mais em (a) → resultado idêntico.

**P52-03 · Portão da chave de estrelas**: `app.min_stars = [0, 0, 50, 0]`; `L = [p01,
c1-01..c1-20]`, `S` = 2★ em `c1-01..c1-20`. `portal_states[1] == {"state": "chave", "have": 40,
"need": 50, "done": true}`; `token_id == "c1-20"`; nenhum nó `atual`; `c2-01` `bloqueada`. Tela:
`banner_labels[2].text == "Cap. 2 · O Rio\n★ 40/50 para abrir"`, `chapter_locked(2)`, placa do
portal 1 `★ 40/50`; `press_portal(1)` e `press_node("c2-05")` → `msg_label.text == "Faltam 10 ★
em A Mata para abrir O Rio."`, `app.current == "trail"`; `L` sem `c2-01`. Sem `c1-20` vencida
(19 fases) → portal 1 `fechado`, toque → `Vença as fases anteriores para abrir.` Com `min_stars`
todo 0 e `app.open_due_chapters()` → portal 1 `aberto` com `A mata está a salvo!`, `c2-01`
`atual`. Modo Teste com o perfil do portão → portal 1 `aberto` (desenho), `c2-01` `aberta`.

**P52-04 · O token anda depois de vitória nova**: perfil do P52-02(a). Tocar `nodes["c1-07"]` →
`game` com `c1-07`; vencer com o `example` do solucionador (Poder 1) → `app.trail_walk_from ==
"c1-07"`; `app.go_back()` (o mesmo que o botão `Trilha` do resultado) → `app.current ==
"trail"`, `walking == true`,
`walk == {"walk": true, "from": "c1-07", "to": "c1-08", "portal": false}`,
`app.trail_walk_from == ""`; `advance_trail(0.4)` → `token_position()` estritamente entre os dois
nós; `advance_trail(0.5)` → `walking == false`, `token_id == "c1-08"`, `node_state("c1-08") ==
"atual"`. `app.open_home()` e `app.open_trail()` de novo → `walking == false`. Com caminhada
pendente, tocar qualquer nó → `skip_walk` (token em `c1-08`), `app.current` continua `trail`.

**P52-05 · O token não anda ao rejogar (nem fora da campanha)**: perfil do P52-02(a). Rejogar
`c1-03` (2★) e vencer com 3★ → `trail_walk_from == ""`, `S[c1-03] == 3`, trilha sem caminhada,
token em `c1-07`. Igual com: derrota em `c1-07`; vitória nova em `c1-07` no modo Teste; vitória
nova em `p02` (Treino); Desafio do Dia; Infinito. `walk_plan` puro: `("c1-07", "c1-08")` → walk;
`("c1-05", "c1-08")` → não; `("", "c1-08")` → não; `("p10", "c1-01")` → não; `("c1-20",
"c2-01")` → walk com `portal`.

**P52-06 · Transição de capítulo**: `L = [p01, c1-01..c1-20]`, `S` = 1★ em `c1-01..c1-19`;
vencer `c1-20` (nova) → `c2-01` em `L`, `trail_walk_from == "c1-20"`. Trilha: `walk.portal ==
true`; foco no meio (`focus_scroll((3280 + 3850) / 2, 10540, view_h, 0.5)`); `advance_trail(0.6)`
→ `token_position()` = centro do portal 1 `+ (0, −14)` (23.5: x ± 1 px; y entre o centro − 15 e o
centro + 1); `advance_trail(0.6)` → em `c2-01`, pop na faixa 2 e em
`c2-01` (escala > 1 em `advance_trail(0.15)`, 1 depois de mais 0,2 s). Placa do portal 1 `A mata
está a salvo!`; `banner_labels[2].text == "Cap. 2 · O Rio\n0/20 fases · 0/60 ★"`. **Outra vez**
(o perfil de **depois** da vitória em `c1-20`; o `_fim_da_mata` de antes da vitória não serve:
com `c1-20` liberada e sem estrela, `continue_target` dá `c1-20`, o token fica nela e
`walk_plan(c1-20, c1-20)` não anda): `L = [p01, c1-01..c1-20, c2-01]`, `S` = 1★ em
`c1-01..c1-20`, `app.trail_walk_from = "c1-20"`, `app.open_trail()` → `walking == true`, `walk ==
{"walk": true, "from": "c1-20", "to": "c2-01", "portal": true}`; `press_node("c1-01")`
(`vencida`) → `walking == false`, `token_id == "c2-01"`, `app.current == "trail"` (não abriu
fase), escala de `nodes["c2-01"]` e de `banner_labels[2]` = 1 (sem pop).

**P52-07 · Rolagem inicial e "Fase atual"**: puro: `focus_scroll(430, 10540, 1100) == 9428`;
`focus_scroll(10120, 10540, 1100) == 0`; `focus_scroll(430, 10540, 1000) == 9490`;
`focus_scroll(430, 900, 1100) == 0`. Tela (depois de `apply_focus()`), com `vh =
scroll.size.y` e `y(id) = node_center(id).y − scroll_vertical`: perfil novo →
`scroll.scroll_vertical == focus_scroll(430, content_h, vh)` e `y("c1-01") == max(0,62 × vh, vh −
430)` (± 2 px; regra das pontas, 23.6), `treino_btn` visível na vista; perfil do P52-02(a) →
`scroll_vertical == focus_scroll(1330, content_h, vh)` e `y("c1-07") == 0,62 × vh` (± 2 px); tudo
vencido → `c3-20` (rolagem 0); voltar do jogo de `c1-03` → `focus_id == "c1-03"`.
`current_btn` invisível no começo; `scroll_vertical = 0` → visível (síncrono, 23.6);
`go_current()` → invisível e `c1-07` a 62% de novo. Os mesmos asserts valem em **720×1280 e
720×1600**; o que muda é só o valor que a fórmula dá para `c1-01`: em 720×1280 (`vh ≤ 1131`) é
62% de `vh`; em 720×1600 (`vh` ≈ 1400 > 1131) é a ponta de baixo, `y = vh − 430` (≈ 970). O
`c1-07` fica a 62% exatos nos dois tamanhos.

**P52-08 · `data/mapa.json` cobre todas as fases**: o arquivo existe, `format` 1, e é igual
(texto) a `to_text(build(load_game()))` com `launch_override = 0`; gerar duas vezes → mesmos
bytes. Cada id de `load_game()` (70; e as 50 com `launch_override = 1`) aparece **uma** vez (`p*`
em `training.ids`, os outros em `nodes`) e nada além deles. Valores de 23.9 (`c1-01` (360, 430),
`c1-03` (530, 730), `c1-05` `marco`, `c1-20` (480, 3280) `prova`, portal 1 em 3480, `c2-01` (360,
3850), `c3-20` em 10120, `top_pad` 220); `content_height` 10.540 e 7.120 (lançamento). Toda
distância entre centros de nós seguidos ≥ 150; todo `x` em 190–530. `load_map` com arquivo
ausente, `"{"`, `format` 2, ou um id trocado → igual a `build(levels)`, sem erro. Validador com
um `x` mudado numa cópia → `data/mapa.json: desatualizado; rode bash tools/godot.sh mapa` e
`RESULTADO: HA PROBLEMAS`; ausente → `... não existe; ...`; `gen_mapa --check` sai 1 e 0.

**P52-09 · Lançamento**: `launch_override = 1`; `L` = `c1-*`, `c2-*` e `c3-01`, `S` = 2★ em
`c1-*` e `c2-*` → 40 nós, `token_id == "c2-20"`, `portal_states[2]` = `em_breve` com `done`;
tela: placa `O rio está a salvo!\nEm breve.`, `press_portal(2)` não muda `msg_label`, `content_h
== 7120`, nenhum `Label`/`Button` visível da trilha contém `Interior`, nenhum nó `c3-*`. Sem
`c2-20` vencida → placa `Em breve.`.

**P52-10 · Treino fora da trilha**: perfil novo: `treino_btn.text == "Treino\n0/10 fases · 0/30
★"`, ativo; tocar → `levels`, título `Treino`; jogar `p01`, `go_back()` → `levels`; `go_back()` →
`trail`. Com `p01..p10` em 3★: `treino_btn.text == "Treino\n10/10 fases · 30/30 ★"`; estados,
token e `current_btn` iguais aos do perfil sem Treino; resultado da fase do Treino com `Lista de
fases`.

**P52-11 · Navegação e textos**: Início `Jogar` → `trail` (`open_chapters()` também); `Voltar` →
`home`. Tocar o nó `atual` → `game` (`c1-01`); resultado da vitória com `list_btn.text ==
"Trilha"`; `go_back()` → `trail`. Nó `bloqueada` → `trail`, `msg_label.text == "Vença as fases
anteriores para abrir."`. `open_levels(2)` → `trail` com `focus_id == "c2-01"`. Debug:
`sandbox_btn.visible`, tocar → `levels` do Sandbox, `go_back()` → `trail`; sem Debug, invisível.
Teste: `c2-05` aberta, tocar → `game` com `c2-05`. Todo `Button` visível da trilha com
`get_combined_minimum_size()` ≥ 72×72 em 720×1280 e 720×1600; nós ≥ 104×104.

**P52-12 · Perfil intacto**: em Progressão, Teste e Debug: guardar `to_dict()` e os bytes de
`perfil.cfg`; `open_trail()`, caminhada inteira, `go_current()`, toques em nó bloqueado e portal,
`refresh()` → os dois iguais; `perfil.cfg` sem chave nova; `Economy.FORMAT_VERSION` igual;
`profile.gd`, `economy.gd`, `scripts/rules*.gd` sem diferença; goldens e hash iguais.

**P52-13 · Arte só aprovada**: `TrailArt.SLOTS` com `approved == true` só em `fundo_mata_f1`,
`fundo_rio_f2` e `caminho`; cada vaga aprovada tem, em `art/manifesto.json`, o `id` de `manifest`
com `status == "aprovado"`; toda vaga com outro status ou sem `manifest` tem `false`. Arte ligada:
nenhuma textura da árvore da trilha (`TextureRect`, `Line2D`, `AtlasTexture.atlas`) tem
`resource_path` igual a um `path` com `approved == false`; as bandas da Mata usam
`mata_manha_v3.png` (`f2` com `flip_h`), as do Rio `rio_tarde_v3.png`, O Interior nenhuma; token
com `caramelo_idle_v3.png`. Arte desligada: nenhuma textura de `res://assets/` na trilha; o
token é o círculo com `C`; `current_btn.text == "Fase atual"` quando visível.

## 24. Presente do dia (jogo completo, 2026-12-31)

`scripts/live/daily_gift.gd`. Roda de 7: 10 moedas, 15 moedas, 1 dica, 20 moedas, 2 fragmentos do
Caramelo, 25 moedas, 30 moedas + 1 dica. Um por data. Pular dias **não zera**: continua de onde
parou. Data igual ou menor que a última paga não paga (relógio voltado). Botão na tela Missões; a
Início mostra `Missões (n)` com o que espera.

## 25. Missões do dia (jogo completo, 2026-12-31)

`scripts/live/missions.gd`. Três por data, da lista fechada `LIST`, escolhidas por conta da data
(iguais em todo aparelho com os mesmos modos abertos). Cada uma: 10 moedas e 20 XP do passe.
`desafio` só entra com o Desafio do Dia existindo; `infinito`, com o Modo Infinito aberto. O
progresso conta em toda fase jogada, inclusive repetida, e para na meta. Na virada do dia, missão
pronta e não recebida é entregue sozinha.

## 26. Passe da temporada (jogo completo, 2026-12-31)

`scripts/live/season.gd` e `data/temporadas.json`.

- 30 níveis de 100 XP. Fase nova vencida 20 XP (campanha e convidados; repetir não rende), Desafio
  do Dia vencido 30, missão 20. Quem faz só as três missões e o Desafio chega ao 30 em 34 dias; a
  temporada tem 56.
- Trilha **grátis**: 475 moedas, 5 dicas, 10 fragmentos, 6 curingas, 2 enfeites e, no nível 30, o
  convidado da temporada. Trilha **premium** (paga): enfeites, dicas, 110 curingas e fragmentos em
  dobro (MONETIZACAO §1 e §4). Comprar no meio vale para os níveis já passados.
- **Fragmentos em dobro** (premium, enquanto a temporada durar): cada fragmento que uma vitória dá
  entra duas vezes (`LiveOps.on_result`), e o painel diz `em dobro`. Vitória repetida segue sem dar.
- **Curinga**: vira fragmento de um guardião que já é do jogador. O botão na página da carta usa de
  uma vez o que falta para a próxima estrela, nunca mais do que isso. Curinga não desbloqueia
  guardião, não expira e não é vendido avulso. De Bronze a Ultimate são 320 fragmentos: os 110 da
  premium adiantam cerca de um terço de uma carta.
- **Depois do nível 30**: a cada 200 XP, 10 moedas no grátis e 5 curingas na premium, sem limite.
- Uma temporada nova entrega o que faltava receber e zera o XP. Relógio voltado não reabre a
  antiga. A última do arquivo fica aberta até existir outra.
- Calendário: `s1` Noite em Varginha (28/12/2026 a 21/02/2027, ET), `s2` Roda do Boi (até
  18/04/2027, Boi-bumbá), `s3` Trilha da Caipora (até 13/06/2027, Caipora). **Temporada nova precisa
  entrar no arquivo antes de 13/06/2027.**

## 27. Fases dos Convidados (jogo completo, 2026-12-31)

20 fases em `data/levels/convidados/`: `et-1..5`, `cp-1..5` (Caipora), `bb-1..5` (Boi-bumbá) e
`cc-1..5` (Cuca), feitas por `tools/generate_guests.gd` e conferidas por `validate`; as da Cuca
passam na RULES 10.9.

- Abrem depois de vencer a última fase de A Mata; dentro de cada convidado, uma depois da outra.
- O convidado joga **emprestado**, em Poder 1. Cada vitória rende como fase de capítulo (§4). Com 10
  fragmentos, ET, Caipora e Boi-bumbá ficam do jogador (§5.3); a Cuca, só por compra.
- Não entram em `liberadas`, não abrem capítulo, não contam no token da trilha nem na simulação do
  jogador sem gastar.
