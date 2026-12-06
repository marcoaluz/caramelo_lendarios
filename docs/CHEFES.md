# Chefes do lançamento — proposta (P21)

Proposta de design, **ainda não é regra**: `docs/RULES.md` continua sendo a fonte da verdade
e não muda até a aprovação. Quando aprovada, o `designer-regras` copia as seções C0–C3 para
a RULES (nova 5.4–5.7, mais as linhas indicadas em "Integração na RULES").

Base: RULES v1.10. Tudo aqui cabe em **uma resolução por fase** (fase 0 + ações + fim, 3.1),
sem turnos, sem sorte. Cada chefe = regras que já existem + **no máximo uma regra nova**.

---

## C0. Regras comuns aos chefes

1. **Chefe é um invasor**: tipo próprio na tabela de invasores, **terrestre** (não voa),
   ocupa **uma casa**, conta para a vitória como qualquer invasor. Todo guardião que acerta
   "invasor terrestre" o acerta (Boto pode escolhê-lo como alvo; Mãe-de-Ouro olha a vida dele).
2. **Vida 4** nos três (o Tratorzão comum tem 3).
3. **No máximo um chefe por fase.** Carregador: segundo chefe recusa a fase com
   `só pode haver um chefe por fase.`. A fase pode ter invasores comuns junto.
4. Escudo do Influencer vale para chefe como para qualquer invasor (5.2).
5. **Poder e estrelas**: seções 7 e 10 da RULES **sem exceção**. Fase de chefe precisa de
   solução em Poder 1 com `par` guardiões (10.1) e respeita 10.2–10.4. Nenhum chefe exige
   Poder > 1: a garantia do GDD (3★ sem gastar) continua, e a 10.6 continua redundante.
6. **Onde entram** (proposta para o `level-designer`): Rei no fim do cap. 1 (Mata), Draga no
   fim do cap. 2 (Rio), Coronel no fim do cap. 3 (Interior). As fases de exemplo usam só
   guardiões já liberados nesse ponto.
7. **Interface**: letra de 2 caracteres e cor provisória (tabela abaixo); a vida aparece como
   nos outros invasores. Fase de chefe mostra o nome do chefe no título.

| Chefe | Tipo (`id`) | Letra | Vida | Move? | Regra nova |
| --- | --- | --- | --- | --- | --- |
| Tratorzão Rei do Desmate | `trator_rei` | `RD` | 4 | Não (firme, 3.4.1) | **Couraça**: todo dano vira 1 |
| Draga Monstra | `draga` | `DM` | 4 | Não (firme, 3.4.1) | **Rio todo sujo**: suja a região de rio dela na fase 0 |
| Coronel Bigodão da Cerca | `coronel` | `CB` | 4 | Sim (comum, sem deslize) | **Cerca**: nenhum guardião nas 8 casas em volta do início dele |

---

## C1. Tratorzão Rei do Desmate (`trator_rei`)

Vida 4, terrestre, **firme**. Regra nova: **Couraça**.

1. **Firme**: igual ao Tratorzão (3.4.1 passa a valer para `trator` e `trator_rei`).
   Empurrão → `firm`, sem dano; puxão da Cobra com destino livre → `firm` (4.9.3.3); sem
   destino, nada. Nunca leva Bateu, Tonto nem Queimou. Quem é empurrado contra ele leva Bateu.
2. **Couraça**: todo dano que ele recebe, de qualquer origem, vira **1** antes do escudo:
   `d = min(d, 1)`. Depois o escudo absorve 1 normalmente (3.3): com escudo o golpe vira só
   `shield_block`, sem `hit`. Os eventos saem com `dmg: 1`.
   Vale para todos: latido, Saci, Batatão, Boto (encantado), Cobra (aperto), Galafuz, Mula,
   **Boitatá (`2P` → 1)**, **Iara (`drown` `2P` → 1; o evento continua `drown`)**,
   **Lobisomem à noite (`3P` → 1)**, Mãe-de-Ouro, qualquer Poder.
3. **Consequência** (vale sempre): todo guardião acerta cada invasor **no máximo uma vez por
   ação** (4.1–4.12), então cada ação tira no máximo 1 de vida do Rei. Ele precisa de
   **4 ações que o acertem**. O Poder não muda nada contra ele.
4. **Mãe-de-Ouro**: condição normal (vida atual ≤ `P`, 4.11.2); o dano vira 1. Com vida 1
   (sem escudo) ele cai e gera `gold`. Com `P ≥ 2` e vida 2..`P`: leva 1, **sobrevive**, sem
   `gold`. É a única exceção à frase "sem escudo, todo acertado é derrotado" (4.11.4).
5. Nada mais muda: sem fase 0, sem evento novo, sem efeito em pegada, fogo, rio ou trilha.

### Casos de teste (C1)

**R1 — latido em Poder 2 tira só 1 e dá `firm`**
```
y0 ......
y1 ......
y2 C..R..      C = Caramelo (0,2) dir 1 (direita) · R = Rei (3,2)
y3 ......
y4 ......
y5 ......
```
Poder 2. Linha (1,2)…(5,2). Rei: `hit {dmg 1, hp 3, source caramelo}` → `firm`. Fica em
(3,2) com 3. Derrota (vivo). Sem `bump`.

**R2 — escudo come o golpe; afogamento vira 1**
```
y0 ....I.      I = Iara (4,0) no rio
y1 ..N...      N = Influencer (2,1)
y2 ..R...      R = Rei (2,2) no rio limpo
y3 ......
y4 G.....      G = Galafuz (0,4) no rio
y5 ......
mapa: rio em (4,0), (2,2), (0,4); resto Mata
```
Invasores (ordem da lista): Rei, Influencer. Poder 1.
Fase 0: `shield` Rei. Galafuz (8): Rei no rio → 1 → escudo → `shield_block`, sem `hit`.
Iara (9): Rei em rio limpo → `2 × 1` → couraça 1 → `drown {dmg 1, hp 3}`; Influencer não
está colado → nada. Fim: Rei 3, Influencer 1. Derrota.

**R3 — Mãe-de-Ouro em Poder 2 não termina quem ainda tem 2**
```
y0 S.....      S = Saci (0,0)
y1 ......
y2 ..R...      R = Rei (2,2)
y3 ....M.      M = Mãe-de-Ouro (4,3)
y4 ......
y5 ..C...      C = Caramelo (2,5) dir 0 (cima)
```
Poder 2 (todos). Caramelo: Rei `hit 1` → 3, `firm`. Saci (diagonal (1,1),(2,2)): Rei 1 → 2.
Mãe (Chebyshev 2): vida 2 ≤ 2 → `hit {dmg 1, hp 1, source mae_de_ouro}`; **sem `defeat`,
sem `gold`**. Fim: Rei 1. Derrota. (Mesma fase em Poder 1: a Mãe não age nele, vida 2 > 1.)

### Fase de exemplo (C1) — "Couraça de lata" (fim do cap. 1)
```
y0 #.....
y1 ......
y2 .#....
y3 ...=..
y4 ...==.
y5 ......
```
Invasores: Rei (3,3) na Trilha · lenhador A (4,4) na Trilha · lenhador B (3,5).
Mão: caramelo, saci, batatao, boitata · `par` 4 · dia.
Dica: `O Rei só sente 1 por golpe: junte quatro golpes nele.`

Solução proposta (Poder 1):
- Caramelo (0,3) dir 1 · Saci (5,1) · Batatão (3,0) dir 2 · Boitatá (2,4).
- Caramelo (2): linha (1,3)…(5,3); Rei 4 → 3, `firm`.
- Saci (5): diagonal (4,2),(3,3); Rei → 2.
- Batatão (6): (3,1),(3,2),(3,3) Rei → 1, (3,4), (3,5) lenhador B → derrotado; borda.
- Boitatá (7): brasa (3,4); `F` = (3,3),(3,4),(4,4). Rei `2P` → 1 → derrotado; lenhador A → derrotado. **Vitória.**

Linhas/colunas: 3,1,0,4 / 0,5,3,2. Com 4 guardiões que acertam no máximo 1 cada, menos de 4
nunca vence (10.2 garantida pela couraça). Pedras a ajustar pelo `level-designer` até o
validador dar 1–6 soluções; Poder 2 quase não ajuda (só nos lenhadores): margem baixa.

### Solucionador (C1)
- Alcances, fase 0 e ações: nada muda.
- **Teto (otimização 9)**: contra `trator_rei` o teto de toda ação que acerta terrestre é
  `1` (inclusive Caramelo: `-1` vira `1`, porque o Rei nunca se move, então não há Bateu,
  Tonto nem Queimou nele); Curupira 0. Fazer **num lugar só** (`min(teto, 1)`, com `-1` → 1,
  lido de um campo `armor` do tipo), não em cada `max_dmg_<id>`. Prova: item 3.
- Efeito na busca: poda forte e gratuita — com vida 4, todo subconjunto com menos de 4
  guardiões que alcançam o Rei cai em `_hopeless`.
- `max_target_hp_mae_de_ouro` (= `P`) continua correto: ela só altera quem tem vida ≤ `P`.

### Risco (C1)
- **Baixo.** Um `min(d, 1)` no `damage` central, antes do escudo. Risco real: esquecer o
  clamp no teto do solucionador (perde poda, não solução) ou aplicar **depois** do escudo
  (com escudo e `P ≥ 2` daria `hit 1` em vez de só `shield_block`: teste R2 pega).
- Qualquer código que assuma "Mãe acertou sem escudo ⇒ derrotou" (4.11.4) quebra no R3.

---

## C2. Draga Monstra (`draga`)

Vida 4, terrestre (não voa), **firme**, **só começa em Rio**. Regra nova: **Rio todo sujo**.

1. **Firme**: igual ao Tratorzão (3.4.1). Nunca se move, nunca entra em outro rio.
2. **Início**: carregador recusa Draga fora do Rio com `a Draga Monstra só começa no rio.`.
3. **Rio todo sujo** (fase 0, etapa do rio sujo, 3.1): `R_D` = as casas de Rio ligadas à casa
   de início dela por Rio em vizinhança ortogonal (mesma geometria do `R` da Cobra, 4.9.1:
   só o mapa; guardiões, invasores e sujeira não cortam). Ela age **junto com os Garimpeiros,
   na ordem da lista (`id`)**: suja `R_D`; se alguma casa ficou suja agora, evento `dirty`
   (`id`, `pos` = início, `cells` = só as novas, ordem de leitura); sem casa nova, sem evento.
   `S0` (5.1.2) passa a incluir `R_D`.
4. **Efeito**: o mesmo rio sujo do Garimpeiro (5.1.5–6): só a Iara lê. Em `R_D` **ninguém é
   afogado**; a Iara só acerta quem está colado nela (`P`). Outras regiões de rio continuam
   limpas.
5. **Como invasor** (está sempre em `R_D`): Galafuz `P`; Cobra com `R` = `R_D`: aperto `P`
   (nunca é puxada: nunca está na margem); Iara: só se colada, `P`; latido: `P` + `firm`;
   Mula, Saci, Batatão, Boto, Lobisomem, Mãe-de-Ouro: normal; Boitatá: nunca (não fica em
   Trilha). Turista que desliza contra ela: Bateu.
6. **Interface**: `R_D` já aparece como rio sujo no posicionamento (como o `S0`); `dirty`
   mostra `Sujou!` como no Garimpeiro.

### Casos de teste (C2)

**D1 — a região dela fica suja; outro rio, não**
```
y0 g.....      g = Galafuz (0,0) no rio
y1 ......
y2 .~DG..      D = Draga (2,2) · G = Grileiro (3,2) no rio
y3 ......
y4 ......
y5 .....i      i = Iara (5,5) no rio
mapa: rio em (0,0), (1,2), (2,2), (3,2), (5,5)
```
Invasores: Draga, Grileiro. Poder 1.
Fase 0: `dirty {id draga, pos (2,2), cells [(1,2),(2,2),(3,2)]}` ((0,0) e (5,5) limpos).
Galafuz: Draga 4 → 3, Grileiro 2 → 1. Iara: ninguém colado, rio sujo → nada.
Fim: Draga 3, Grileiro 1. Derrota.

**D2 — empurrado para o rio dela não se afoga**
```
y0 ......
y1 ......
y2 C.G~D.      C = Caramelo (0,2) dir 1 · G = Grileiro (2,2) · D = Draga (4,2) no rio
y3 ......
y4 ...i..      i = Iara (3,4) no rio (outra região)
y5 ......
mapa: rio em (3,2), (4,2), (3,4)
```
Poder 1. Fase 0: `dirty` cells `[(3,2),(4,2)]`.
Latido (longe → perto): Draga `hit 1` → 3, `firm`; Grileiro `hit 1` → 1, `move` (2,2)→(3,2),
`splash` (já sujo: sem `dirty`). Iara: ninguém colado; (3,2) sujo → nada.
Fim: Draga 3, Grileiro 1. Derrota. (Sem a Draga, o Grileiro seria afogado.)

**D3 — Garimpeiro primeiro, Draga só suja o que sobrou; aperto da Cobra**
```
y0 ......
y1 M~K~D.      M = Garimpeiro (0,1) em Mata · K = Cobra (2,1) · D = Draga (4,1)
y2 ......
mapa: rio em (1,1)…(4,1)
```
Invasores (ordem): Garimpeiro, Draga. Poder 2.
Fase 0: `dirty {id garimpeiro, cells [(1,1)]}` → `dirty {id draga, cells [(2,1),(3,1),(4,1)]}`.
Cobra: puxão do Garimpeiro (0,1): cima fora de `R`, direita (1,1) livre → `pull`, `splash`
(sem `dirty`). Aperto em ordem de leitura de `R`: Garimpeiro `2` → derrotado; Draga `2` → 2.
Fim: Draga 2. Derrota.

### Fase de exemplo (C2) — "A draga no remanso" (fim do cap. 2)
```
y0 .....#
y1 .~~~..
y2 ......
y3 ......
y4 ~...#.
y5 ......
```
Invasores: Draga (2,1) · Grileiro (2,2) · Lenhador (1,1) no rio.
Mão: caramelo, saci, galafuz, iara · `par` 4 · dia.
Dica: `Rio sujo não afoga ninguém: a Iara só pega quem encosta nela.`

Solução proposta (Poder 1):
- Caramelo (2,5) dir 0 · Saci (4,3) · Galafuz (0,4) · Iara (3,1).
- Fase 0: `dirty` (1,1),(2,1),(3,1). (0,4) fica limpo.
- Caramelo (2): linha (2,4)…(2,0). Draga `hit 1` → 3, `firm`; Grileiro `hit 1` → 1, empurrado
  para (2,1): Draga viva → **Bateu** → derrotado.
- Saci (5): diagonal (3,2),(2,1): Draga → 2.
- Galafuz (8): Draga no rio → 1; Lenhador no rio → derrotado.
- Iara (9): Draga em rio sujo, **colada** → `hit 1` → derrotada. **Vitória.**

Linhas/colunas: 5,3,4,1 / 2,4,0,3. Sem a sujeira, a Iara afogaria a Draga (2) e 3 guardiões
bastariam: é a regra nova que fecha o `par`. Pedras a ajustar até 1–6 soluções.

### Solucionador (C2)
- `phase0_enemy_draga` depende só do mapa e do início dela: cumpre o contrato P10 (a) e roda
  **uma vez** no estado inicial (otimização 7). Usar a mesma função de região da Cobra
  (cache `_map_slot`).
- `reach_iara` exclui `S0` não colado: `S0` tem de vir da **mesma** função da fase 0 (com
  `R_D`); se vier sem `R_D`, ainda é superconjunto (só perde poda).
- Tetos: nada muda (Iara `2P` continua teto válido).
- Espaço de busca: igual a uma fase com Garimpeiro (sem custo novo).

### Risco (C2)
- **Médio, no gerador**: `_dirt_decides` (`tools/generate_levels.gd`) troca Garimpeiro por
  Grileiro no "gêmeo de rio limpo"; para a Draga não há tipo gêmeo (firme, vida 4, sem
  sujeira). Ou se cria um tipo interno só para o gêmeo, ou a fase da Draga é feita à mão e
  o gerador pula `_dirt_decides` quando há Draga.
- Ordem da etapa `dirty`: Draga e Garimpeiros juntos, por `id` (D3). Fazer a Draga numa etapa
  própria mudaria quais casas cada `dirty` lista.
- Carregador ganha a checagem "só no rio".

---

## C3. Coronel Bigodão da Cerca (`coronel`)

Vida 4, terrestre, **move-se normalmente** (não desliza, não é firme). Regra nova: **Cerca**,
que vale **só no posicionamento**.

1. **Cerca** = as casas a distância de Chebyshev 1 da casa de **início** do Coronel, dentro do
   grid (meio 8, borda 5, canto 3). Fixa: não acompanha o Coronel quando ele é empurrado.
2. **Posicionamento**: nenhum guardião (terrestre ou aquático) numa casa da cerca. Nova
   checagem na 2.6, **depois** de `Já tem invasor aí.` (3) e **antes** das de rio (4, 5):
   `Cerca do Coronel: não dá para ficar aí.`. Pedra e Trilha da cerca continuam com a
   mensagem delas (2); invasor na cerca: `Já tem invasor aí.`.
3. **Na resolução a cerca não existe**: não bloqueia linha, raio, bola, pegada, fogo, encanto,
   trilha nem movimento de invasor, e não gera evento. Pegadas e fogo podem cair nela.
4. **Como invasor**: terrestre comum de vida 4. Latido empurra (Bateu, Tonto, Queimou,
   `splash`), Cobra puxa, Iara afoga (`2P`), todos os outros normais.
5. **Consequência**: guardião de contato (Lobisomem, Iara colada, Boto colado) só o alcança
   se ele for **empurrado ou puxado** para perto antes (ordens 1–3).
6. **Interface**: a cerca aparece hachurada desde o posicionamento; tocar nela mostra a
   mensagem do item 2.

### Casos de teste (C3)

**B1 — posicionamento na cerca**
```
y0 ......
y1 .L....      L = Lenhador (1,1) (dentro da cerca)
y2 ..B...      B = Coronel (2,2) → cerca x 1–3, y 1–3
y3 ...~..      rio em (3,3)
y4 ......
y5 ......
```
Mão: caramelo, saci, iara. Cada tentativa sozinha:
Caramelo (3,1) → `Cerca do Coronel: não dá para ficar aí.` · Iara (3,3) → a mesma mensagem
(cerca vem antes de `A Iara só fica no rio.`/rio) · Saci (1,1) → `Já tem invasor aí.` ·
Saci (2,2) → `Já tem invasor aí.` · Saci (4,4) → aceito (Chebyshev 2).

**B2 — a cerca não anda: empurrado para perto do Lobisomem**
```
y0 ......
y1 ......
y2 C.B...      C = Caramelo (0,2) dir 1 · B = Coronel (2,2)
y3 ....W.      W = Lobisomem (4,3) (fora da cerca)
y4 ......
y5 ......
```
Noite, Poder 1. Latido: Coronel `hit 1` → 3, `move` (2,2)→(3,2). Lobisomem: (3,2) é vizinha
→ `hit 3` → derrotado. **Vitória.** De dia: `hit 1` → fica com 2, derrota.

**B3 — pegada dentro da cerca vale**
```
y0 ......
y1 ......
y2 C.B...      C = Caramelo (0,2) dir 1 · B = Coronel (2,2)
y3 ......
y4 ......
y5 ...U..      U = Curupira (3,5) dir 0 (cima)
```
Poder 1. Fase 0: `pegadas {cell (3,5), cells [(3,4),(3,3),(3,2)]}` ((3,3) e (3,2) na cerca:
permitido, pegada não é guardião). Latido: Coronel `hit 1` → 3, tenta (3,2) → `tonto` 1 → 2,
fica em (2,2). Derrota.

### Fase de exemplo (C3) — "Arame farpado" (fim do cap. 3)
```
y0 #.....
y1 ......
y2 ......
y3 ......
y4 ......
y5 .....#
```
Invasores: Coronel (2,2) · Grileiro (5,2) · Drone (0,4). Noite.
Mão: caramelo, saci, lobisomem · `par` 3.
Dica: `Ninguém chega perto do Coronel: traga ele até você.`

Solução proposta (Poder 1):
- Caramelo (0,2) dir 1 · Saci (1,5) · Lobisomem (4,3).
- Caramelo (2): linha (1,2)…(5,2), longe → perto. Grileiro `hit 1` → 1, empurrado para fora →
  **Bateu** → derrotado. Coronel `hit 1` → 3, `move` para (3,2).
- Saci (5): diagonal (0,4) → drone derrotado ((2,4),(3,3) vazias).
- Lobisomem (10, noite): vizinha (3,2) → `hit 3` → Coronel derrotado. **Vitória.**

Linhas/colunas: 2,5,3 / 0,1,4; nenhum na cerca (x 1–3, y 1–3). O Lobisomem nunca pode
começar colado no Coronel: só o empurrão fecha o combo. Pedras a ajustar até 1–6 soluções.

### Solucionador (C3)
- Só muda a lista de casas válidas por guardião: **menos** casas (até 8 a menos de 36).
  Busca menor; alcances, tetos e ações não mudam.
- Uma função única `fence_cells(level)` (só mapa + início do Coronel) usada por
  `placement_error`, solucionador, gerador e pré-visualização.

### Risco (C3)
- **Baixo a médio**: se o solucionador ou o gerador enumeram casas sem passar por
  `placement_error` (lista própria pré-calculada), aceitariam soluções impossíveis na tela.
  Teste: o validador nunca devolve guardião na cerca.
- **Margem**: vida 4 sem couraça; em Poder 2 o latido tira 2 e o ambiente soma: conferir
  10.4 (talvez `margin_cap` próprio, registrado em DECISOES).
- Testes que chamam a resolução direto não veem a cerca (correto: ela não existe na
  resolução).

---

## Resumo para o solucionador e o Poder

| Chefe | Muda espaço de busca | Muda contratos | Poder 2 ajuda? |
| --- | --- | --- | --- |
| Rei | Não (poda mais: teto 1 por ação) | Teto contra `armor` = 1 | Não contra o Rei |
| Draga | Não (fase 0 uma vez) | Nenhum novo | Sim (conferir 10.4) |
| Coronel | **Menor** (casas proibidas) | Nenhum | Sim (conferir 10.4) |

## Integração na RULES (quando aprovado)

Só **acréscimos**, sem MUDANÇA DE REGRA em comportamento testado (nenhuma fase atual tem
chefe; goldens intocados): tabela 5 (3 linhas), 3.4.1 (`trator_rei` e `draga` firmes),
3.3 (couraça), 3.1 e 5.1.2 (Draga na etapa `dirty` e no `S0`), 2.6 (checagem da cerca),
9 (carregador: um chefe por fase; Draga só no rio), 4.11.4 (exceção do Rei).
