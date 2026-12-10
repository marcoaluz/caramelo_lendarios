# Proposta — Caramelo na mão (P33: D1, D2, D11)

2026-12-10 · `designer-regras` · **Proposta para o OK-P33. Nada aqui está em vigor.**
`docs/RULES.md` (v1.11), fases, código e testes continuam como estão até o P33b.

**MUDANÇA DE REGRA:** (vale só depois do OK-P33, no P33b)
- **RULES**: 2.4 reescrita, 2.8 nova, seção 7 itens 5 e 6 novos, seção 9 (`tutorial` documentado,
  `lesson` novo), 10.2–10.4 precisadas **sem mudar o cálculo de hoje**, 10.7 e 10.8 novas;
  versão 1.11 → 1.12. Nenhuma ação de guardião, invasor ou terreno muda; o RESOLVER não ganha trava.
- **Testes que não mudam**: resolução, solucionador, goldens do cap0, `Rules.stars` (nenhum
  deles muda de comportamento).
- **Testes novos**: carregador (`lesson`), validador (10.7, 10.8), texto ★★ da tela de resultado.
- **Testes que podem mudar** (só se a fase mudar de exemplo; com o Caramelo no **fim** da mão,
  10.7.4, não mudam): `tests/test_dicas.gd` (`data/hint_examples.json`), `tests/test_economia.gd`
  (simulação do jogador sem gastar: nível do Caramelo em c2-08/c2-09/c3-20),
  `tests/test_lobisomem.gd` (`test_periodo_nao_muda_iara_cobra_galafuz_boto_cap2`, usa o exemplo
  da c2-15). `tests/test_caramelo_evoluido.gd` passa a incluir c2-15/c2-17 e vence sem o Caramelo.
  Hash do `determinism` muda se alguma fase mudar (registrar em DECISOES).
- **Fases afetadas**: **c2-15** e **c2-17** (medição aprovou as duas, seção 10.A); no JSON só
  `hand`, `lesson` e `meta`. Nenhuma outra fase muda de mão ou `par`.
- **Efeitos no `meta` e fora do JSON** (não quebram teste): `boost_power` 1 → 2 em c2-15 e c2-17;
  `par_nv2` da c2-15 3 → 2 (com Poder 2 vence com um guardião a menos, permitido pela 10.4);
  linha informativa do `validate` `Poder que facilita acima de quem não gasta` 36 → 38 fases;
  `reports/auditoria/` precisa ser regravado (seção 10.C).

---

## Resumo para o Marco

**O que muda para quem joga.** O Caramelo passa a estar na equipe de quase toda fase da campanha.
- Em **46 fases** ele já está e é peça obrigatória: **nada muda** nelas.
- Nas **11 fases que ensinam outro guardião sozinho** (ex.: "Canto da Iara"), ele **não** entra na
  mão, para a lição ficar clara. Ele aparece só no desenho da fase (isso fica para a etapa de arte).
- Em algumas fases do Rio ele entra **"a mais"**: dá para ganhar 3 estrelas sem ele. Se o jogador
  usar o Caramelo sem precisar, ganha **2 estrelas** e a tela diz
  `Solução pura. Dá para vencer com 3 guardiões.` O jogo nunca obriga a pôr o Caramelo.

**Quais fases mudam agora.** Só duas, já aprovadas no teste do computador (seção 10,
2026-12-10): **c2-15 "Puxa e queima"** e **c2-17 "Rio sem lei"** entram. A **c2-08 "Encanto do
Boto"** fica adiada: com o Caramelo, dá para vencer sem o Boto (C3 confirmado: 12 das 14
soluções de 2 guardiões não usam o Boto), e a fase existe para ensinar o Boto. As 10 fases do
Interior sem o Caramelo ficam para quando o Capítulo 3 voltar (ele está fora do lançamento). As
6 do Rio refeitas no P34 e as 4 da Mata do P35 já têm o Caramelo obrigatório.

**Onde aparece ★★.** Hoje ★★ nunca aparece. Depois do P33b, aparece só em c2-15 e c2-17, quando
o jogador usa o Caramelo sem precisar (as duas têm `par` 3).

**Efeito na auditoria (seção 10.C).** Em c2-15 e c2-17 **nenhuma solução de 3★ usa o Caramelo**:
ele é só isca para ★★, e a dica `Dica: tire o Caramelo do tabuleiro.` sempre se aplica quando ele
estiver posto. A auditoria mede a mão inteira (soluções ★★ também), por isso:
- "empurrão muda outro guardião", total das 70: **76 % → 73 %**, abaixo da meta de 75 %
  (c2-15 `parcial`, c2-17 `não` entram na conta); só no Rio: **78 % → 68 %**.
- a c2-15 ganha o aviso **`soma`** (23 de 100 soluções).
- O critério do P33b como escrito continua cumprido: nenhuma fase que hoje tem "empurrão muda =
  sim" piorou.

**Decisões que dependem de você** (todas com recomendação; nenhuma está tomada):

| # | Pergunta | Recomendo | Alternativas |
| --- | --- | --- | --- |
| Marco-1 | Aceitar "empurrão muda outro guardião" em **73 %** no total (Rio **68 %**), abaixo da meta de 75 %, com c2-15 e c2-17 entrando | **Aceitar**: a queda vem só das soluções ★★ (o Caramelo como isca); as soluções de 3★ das duas são as de hoje e nenhuma fase "sim" piorou | (a) medir a auditoria só nas soluções de tamanho `par` (muda o `audit` e `reports/auditoria/`; número não medido); (b) adiar c2-15 e c2-17 até serem refeitas com o Caramelo útil (★★ continua sem aparecer; lançamento com o Caramelo em 39 fases) |
| Marco-2 | Aceitar o aviso `soma` na c2-15 (23 de 100 soluções, todas ★★ com o Caramelo) | **Aceitar**: é aviso, não reprova; as 3 soluções de 3★ não mudam | adiar só a c2-15 (entra só a c2-17) |
| Marco-3 | Aprovar as decisões 1 a 7 abaixo | **Aprovar** as 7 | mudar alguma delas, uma a uma |
| Marco-4 | Confirmar a c2-08 adiada pela âncora (12 das 14 soluções de tamanho 2 vencem sem o Boto) | **Confirmar**: a fase existe para ensinar o Boto | refazer a c2-08 com o Caramelo agora (trabalho de fase, fora do P33) |
| 1 | Aprovar a regra: Caramelo sempre na mão da campanha, posicioná-lo é escolha do jogador; fora da mão só nos tutoriais de um guardião só | **Aprovar** o texto da seção 2 abaixo, sem mudar uma vírgula no P33b | — |
| 2 | Onde ele entra "a mais" agora | **Só c2-15 e c2-17** (medição aprovou as duas); c2-08 adiada (Marco-4) e Interior ficam para quando forem refeitas | — |
| 3 | E se uma fase reprovar no teste (soluções demais, ou o Caramelo vencer no lugar do guardião da lição)? | **Fica como está**, sem o Caramelo, até ser refeita. Não afrouxar as regras de qualidade | — |
| 4 | Texto das 2 estrelas | **O de hoje**, só corrigindo o "guardião(ões)": `Solução pura. Dá para vencer com N guardiões.` (`1 guardião` no singular). Sem frase especial para o Caramelo: ele vale como qualquer guardião a mais (sua decisão D11) | — |
| 5 | A dica pode dizer `Dica: tire o Caramelo do tabuleiro.` quando a solução de 3 estrelas não usa ele | **Manter**: é verdade e não gasta dica | — |
| 6 | Treino, Desafio do Dia, Infinito e sandbox | **Treino dentro** (nada muda: todas as fases dele já seguem a regra). **Desafio, Infinito e sandbox fora** | — |
| 7 | Caramelo evoluído (Poder 2 ou 3) às vezes derrota em vez de empurrar e a fase fica sem saída | Nas fases com o Caramelo "a mais" isso **deixa de importar** (basta não usá-lo). Nas fases em que ele é obrigatório, **só um aviso** do validador, não regra nova. Pela DECISOES de 2026-12-09 (habilidade evoluída vale só nas Provas; campanha em Poder 1), a armadilha some da campanha quando o P43 entrar (seção 5) | — |

---

## 1. Como a fase declara

| Ponto | Decisão | Motivo |
| --- | --- | --- |
| `hand` inclui `caramelo`? | **Sim, escrito na lista.** O carregador nunca acrescenta guardião | Validador, solucionador, `audit`, dica e playtest leem `hand`; injeção escondida mudaria todos |
| Campo novo para "Caramelo a mais"? | **Não.** Caramelo a mais ⇔ Caramelo na mão e mão = `par` + 1 | Já se lê de `hand` e `par` |
| Campo novo | **`lesson`** (texto, opcional): o guardião da lição (âncora, 10.8). Obrigatório quando o Caramelo é a mais | Sem ele não há como conferir que o Caramelo não toma o lugar da lição |
| `par` | Menor equipe vencedora em Poder 1 (10.1, 10.2). Com o Caramelo a mais, `par` = mão − 1 e **existe** solução de tamanho `par` sem ele (10.7.3) | "Opcional" precisa ser verdade: 3★ sem o Caramelo |
| Ordem na lista | Sem efeito em regra (a interface já ordena pela ordem de ação, `game_screen.gd`). Caramelo a mais vai **por último** | `Rules.solve` varre subconjuntos por máscara crescente: com o Caramelo no fim, o 1º subconjunto de tamanho `par` é a mão antiga, e o exemplo (dica, `hint_examples`, simulação) fica igual |
| Folga | Só o Caramelo pode sobrar; no máximo 1 | Uma regra só, fácil de conferir |

## 2. Texto exato para a RULES

### Cabeçalho (linha "Versão")
```
Versão: 1.12 (P33: Caramelo na campanha — 2.4, 2.8, 7.5–7.6, campos `tutorial` e `lesson` na seção 9, 10.2–10.4 precisadas, 10.7 e 10.8; P22: …
```
(o resto da linha atual continua igual depois de "P22:").

### Seção 2 — item 4 (substitui o atual) e item 8 (novo, depois do 7)
```
4. A mão (`hand`) define quais guardiões a fase oferece; usar todos é opcional. Nenhum tipo é
   obrigatório para resolver, nem o Caramelo: o RESOLVER nunca exige um guardião específico.
```
```
8. **Caramelo na campanha** (D1): nas fases do jogo (Treino e capítulos; não vale para sandbox,
   Desafio do Dia nem Infinito) a mão tem o Caramelo, com as exceções da regra 10.7. Quando ele
   é peça **a mais** (mão = `par` + 1), dá para vencer sem ele; posicioná-lo é escolha do jogador
   e usá-lo sem precisar vale ★★ (seção 7).
```

### Seção 7 — itens 5 e 6 (novos, depois do 4)
```
5. **Caramelo a mais** (2.8, 10.7): usar o Caramelo numa fase em que dava para vencer sem ele
   conta como qualquer guardião a mais: `used > par` → ★★. Não há exceção para o protagonista.
   Caramelo que fica na mão não conta (detalhe 1), nem evoluído.
6. **Texto da tela de resultado** (vitória): ★★★ `Solução pura e enxuta!`; ★★
   `Solução pura. Dá para vencer com N guardiões.` com N = `par` (N = 1: `1 guardião.`); ★ igual
   a hoje (PROGRESSAO §12).
```

### Seção 9 — três parágrafos novos, depois de "`meta` é preenchido pelas ferramentas…"
```
`hand` é a lista exata da fase: o Caramelo aparece nela quando está na fase (o carregador nunca
acrescenta guardião). A ordem da lista não muda nenhuma regra (a interface ordena pela ordem de
ação; convenção do Caramelo a mais em 10.7.4). `par` = menor número de guardiões que vence em
Poder 1 (10.1, 10.2); com o Caramelo a mais, `par` = tamanho da mão − 1.
`tutorial` (opcional, booleano; ausente = `false`): fase de ensino, isenta das regras 10.3 e
10.4 (o validador já faz assim desde a v1; P33 só documenta).
`lesson` (opcional, texto): id do guardião da lição (10.8). Precisa estar em `hand` e não pode
ser `caramelo`; senão o carregador recusa a fase com
`'lesson' precisa ser um guardião da mão, sem ser o Caramelo.`
```

### Seção 10 — texto completo novo
```
1. Existe ao menos uma solução em Poder 1 com `par` guardiões (validador).
2. Nenhuma solução em Poder 1 usa menos que `par` guardiões. Conta todo subconjunto da mão, com
   ou sem o Caramelo: se o Caramelo a mais faz vencer com menos, a fase reprova (`PAR ERRADO`).
3. Fases de capítulo (não tutorial): soluções em Poder 1 **de tamanho `par`** entre 1 e 6,
   somando todos os subconjuntos da mão desse tamanho. Com o Caramelo a mais, entram as que o
   usam no lugar de outro guardião; as de `par` + 1 guardiões não contam. Passou de 6: a fase
   não ganha o Caramelo a mais (10.7); esta regra não afrouxa.
4. **Teto de margem**: vitórias em Poder 2 ≤ `margin_cap` × vitórias em Poder 1
   (padrão 25), e Poder 2 economiza no máximo 1 guardião. "Vitórias" = soluções de todos os
   tamanhos com a mão inteira, no mesmo Poder para todos (com o Caramelo a mais, inclusive as de
   `par` + 1 guardiões).
5. Toda fase ensina ou combina algo, descrito em `meta.teaches`.
6. (texto atual da 10.6, sem mudança)
7. **Caramelo na campanha** (D1, D2). Vale para as fases do jogo (`cap0_prototipo` — o Treino —,
   `cap1_mata`, `cap2_rio`, `cap3_interior`); não vale para sandbox, Desafio do Dia nem Infinito.
   1. A mão tem o Caramelo, salvo:
      (a) **tutorial solo** de outro guardião: `tutorial: true` e mão de 1 guardião que não é o
      Caramelo (ele aparece só na arte da fase, sem ficha na mão);
      (b) **adiadas**, lista fechada (11): c2-08, c3-03, c3-04, c3-11, c3-12, c3-13, c3-14,
      c3-16, c3-17, c3-19, c3-20.
      Fora disso: `SEM CARAMELO`. Fase da lista que já tem o Caramelo: `ADIADA COM CARAMELO`
      (tirar da lista).
   2. Mão = `par` (Caramelo **necessário**) ou mão = `par` + 1 com o Caramelo (Caramelo
      **a mais**). Qualquer outra folga: `FOLGA (mão N, par P)`.
   3. Caramelo a mais: existe solução em Poder 1 de tamanho `par` **sem** o Caramelo (senão
      `SEM VITORIA SEM CARAMELO`) e a fase declara `lesson` (senão `FALTA LESSON`).
   4. Com o Caramelo a mais, ele é o **último** da lista `hand`: assim o exemplo do solucionador
      (dica, `data/hint_examples.json`, simulação do jogador sem gastar) é o mesmo da mão sem ele.
8. **Âncora** (guardião da lição). Fase com `lesson`: nenhuma solução em Poder 1 de tamanho
   `par` vence sem o guardião `lesson` (leitura estrita do Infinito, DECISOES 2026-12-07).
   Conferência: `Rules.solve` numa cópia da fase com a mão sem `lesson` e `max_size = par` dá
   `par = -1`; senão `ANCORA SOBRA (<lesson>)`. Obrigatória com o Caramelo a mais (10.7.3),
   tutorial ou não. Com mão = `par` é sempre verdadeira (toda solução usa a mão inteira).
```

## 3. Exceção D2 — tutoriais solo (mão de 1, Caramelo só na arte)

p04 (Saci), p06 (Iara), c1-04 (Saci), c1-10 (Batatão), c1-13 (Boitatá), c2-01 (Iara),
c2-04 (Galafuz), c2-14 (Cobra), c3-01 (Lobisomem), c3-05 (Mula), c3-09 (Batatão, ensina o
Influencer). **11 fases.** Os tutoriais em dupla **não** são exceção: c1-07 já tem o Caramelo
(necessário); c2-08 e c3-12 ficam na lista de adiadas. "Só na arte" é interface/arte (figura do
Caramelo no cenário ou no cartão da dica, sem ficha e sem casa); o P33b não faz isso, fica para a
etapa de arte (P37).

## 4. Regras 10.2, 10.3 e 10.4 com o Caramelo a mais

| Regra | O que passa a contar | Se falhar |
| --- | --- | --- |
| 10.2 | todo subconjunto da mão; Caramelo + menos guardiões vencendo baixa o `par` real | a fase não ganha o Caramelo (C5) |
| 10.3 | `by_size[par]` = o que o validador já conta (`r1.count`); entram as soluções com o Caramelo no lugar de outro | > 6: a fase não ganha o Caramelo (C6). Não há exceção nem teto maior |
| 10.4 | totais de todos os tamanhos (o que `validate_levels._total` já faz) | idem |

Nenhuma conta do validador muda: com mão = `par` os números são os de hoje, byte a byte.

## 5. A armadilha do Caramelo evoluído (achada no P34)

Com Poder 2 ou 3, o latido derruba quem tinha 2 ou 3 de vida **antes** do empurrão; uma fase
que depende do empurrão pode ficar sem vitória para quem joga com evolução ligada.
- **Caramelo a mais: deixa de importar.** A 10.7.3 garante solução de tamanho `par` sem ele, e o
  Poder de quem fica na mão não entra na resolução nem nas estrelas (RULES 7.1). Garantia exigida:
  só a 10.7.3 (o validador confere).
- **Caramelo necessário (46 fases): continua importando**, igual a hoje. Hoje só c2-09…c2-20
  têm a garantia (`tests/test_caramelo_evoluido.gd`). Proposta: **sem regra nova**; o validador
  mostra à parte, como informação (igual ao `boost_power` da 10.6), as fases com Caramelo
  necessário sem vitória com `{"caramelo": 2}` ou `{"caramelo": 3}` (medição 10.D: hoje nenhuma).
  Pela DECISOES de 2026-12-09 (Marco: habilidade evoluída vale **só nas Provas**; campanha,
  Treino, Infinito e Desafio jogam em Poder 1), a armadilha **some da campanha** quando o P43
  entrar; até lá vale o aviso acima. A recomendação não muda.

## 6. D11 — ★★ e tela de resultado

- Regra: seção 7 como está (`used > par` → ★★), sem exceção (DECISOES 2026-12-09, D11).
- Tela (P33b, `game_screen.gd`): `Solução pura. Dá para vencer com N guardiões.`, N = `par`,
  singular com 1. Hoje o texto é `…com %d guardião(ões).`; nenhum teste o confere.
- Dica: mira a solução de tamanho `par` (3★), como hoje. Se o Caramelo está no tabuleiro e o
  exemplo não o usa: `Dica: tire o Caramelo do tabuleiro.` (texto atual, não gasta dica).
- Nada de selo "a mais" na mão: a tela de resultado explica.

## 7. Treino, Desafio do Dia, Infinito e sandbox

| Modo | Dentro? | Motivo |
| --- | --- | --- |
| Treino (`cap0_prototipo`) | **Dentro** (10.7) | Já cumpre: p01–p03 só Caramelo; p04 e p06 tutoriais solo; p05, p07–p10 com Caramelo necessário. Nada muda |
| Desafio do Dia | **Fora** | Fases sorteadas por data (`docs/DESAFIO.md`); mudar o gerador refaz todos os arquivos e o "sem repetição"; o Caramelo já entra quando sorteado |
| Infinito | **Fora** | Bloco fixo por semente (`bloco_1.json`): mudar = regerar 300 fases e zerar estrelas por id; já tem folga e âncora próprias (`g1`); mão 4 → 5 estoura o `WORK_CAP` |
| Sandbox | **Fora** | Ferramenta de teste, mãos livres |
| Monte a equipe (P39) | já prevê "Caramelo + escolhidos, posicionar opcional" | Coerente; nada a fazer aqui |

## 8. As 70 fases

Categorias: **TS** tutorial solo (exceção D2) · **CS** Caramelo sozinho na mão · **JN** Caramelo
já necessário (mão = `par`) · **LA** lote A · **GA** ganha o Caramelo a mais agora (medição
aprovou, §10.A) · **AD** adiada.

| Fase | Nome | Mão hoje (ordem de ação) | Cat. | Motivo |
| --- | --- | --- | --- | --- |
| p01 | Primeiro latido | caramelo | CS | lição do latido |
| p02 | Bateu! | caramelo | CS | lição do Bateu |
| p03 | Escorrega, turista | caramelo | CS | lição do deslize |
| p04 | Redemoinho do Saci | saci | TS | tutorial do Saci |
| p05 | Late e gira | caramelo saci | JN | — |
| p06 | A voz da Iara | iara | TS | tutorial da Iara |
| p07 | Para o rio! | caramelo iara | JN | — |
| p08 | Tratorzão do Desmate | caramelo saci iara | JN | (ajustar B, PLANO) |
| p09 | Turista no rio | caramelo saci iara | JN | — |
| p10 | A mata em festa | caramelo saci iara | JN | (ajustar B, PLANO) |
| c1-01 | Late, Caramelo! | caramelo | CS | — |
| c1-02 | Pedra no caminho | caramelo | CS | — |
| c1-03 | Fila de lenhadores | caramelo | CS | — |
| c1-04 | Saci no redemoinho | saci | TS | tutorial do Saci |
| c1-05 | Empurra e roda | caramelo saci | JN | — |
| c1-06 | Selfie na beira | caramelo saci | JN | — |
| c1-07 | Pegadas do Curupira | curupira caramelo | JN | tutorial em dupla; âncora automática (mão = `par`) |
| c1-08 | Muro invisível | curupira caramelo | JN | — |
| c1-09 | Trio na pegada | curupira caramelo saci | JN | — |
| c1-10 | Bola de fogo | batatao | TS | tutorial do Batatão |
| c1-11 | Quina de pedra | caramelo batatao | JN | — |
| c1-12 | Trator não sai | caramelo saci batatao | LA | P35 refaz, Caramelo necessário |
| c1-13 | Trilha em chamas | boitata | TS | tutorial do Boitatá |
| c1-14 | Puxa pro fogo | caramelo boitata | JN | — |
| c1-15 | Trator na brasa | caramelo saci boitata | LA | P35 |
| c1-16 | Trilha sem saída | curupira caramelo boitata | JN | — |
| c1-17 | Trio em ordem | caramelo saci batatao | LA | P35 |
| c1-18 | Beira do rio em fogo | caramelo saci boitata | JN | — |
| c1-19 | Mata fechada | curupira caramelo saci boitata | JN | — |
| c1-20 | Prova da Mata | caramelo saci batatao boitata | LA | P35 |
| c2-01 | Canto da Iara | iara | TS | tutorial da Iara |
| c2-02 | Banho forçado | caramelo iara | JN | — |
| c2-03 | Roda na lagoa | caramelo iara | LA | P34 feito |
| c2-04 | Fogo de rio | galafuz | TS | tutorial do Galafuz |
| c2-05 | Água barrenta | caramelo iara | LA | P34 feito |
| c2-06 | Banho de lama | caramelo iara | JN | — |
| c2-07 | Lamaçal | caramelo galafuz iara | JN | (ajustar B, PLANO) |
| c2-08 | Encanto do Boto | boto saci | AD | tutorial em dupla; com o Caramelo, Caramelo + Saci vence sem o Boto (âncora reprova, C3). Entra se for refeita. **Medição: C3 confirmado, adiada** (§10.A) |
| c2-09 | Chega mais perto | caramelo boto batatao | LA | P34 feito |
| c2-10 | Baile na beira | caramelo boto iara | LA | P34 feito |
| c2-11 | Zum-zum no céu | caramelo saci | JN | — |
| c2-12 | Bola no ar | caramelo batatao iara | JN | — |
| c2-13 | Drone na lama | caramelo saci iara | JN | — |
| c2-14 | A Cobra acordou | cobra | TS | tutorial da Cobra |
| c2-15 | Puxa e queima | cobra saci galafuz | GA | mão 3 → 4, `lesson` cobra, Caramelo no fim. **Medição: passou, entra** (§10.A); ganha o aviso `soma` (Marco-2) |
| c2-16 | Abraço apertado | caramelo cobra iara | JN | — |
| c2-17 | Rio sem lei | cobra saci iara | GA | mão 3 → 4, `lesson` cobra (o Saci já é forçado pelo drone), Caramelo no fim. **Medição: passou, entra** (§10.A) |
| c2-18 | Boto, brasa e Cobra | caramelo cobra boto boitata | LA | P34 feito |
| c2-19 | Mata ciliar | curupira caramelo galafuz iara | JN | — |
| c2-20 | Prova do Rio | caramelo cobra saci iara | LA | P34 feito |
| c3-01 | Lua cheia | lobisomem | TS | tutorial do Lobisomem |
| c3-02 | Uivo e latido | caramelo lobisomem | JN | — |
| c3-03 | Sol de rachar | saci lobisomem | AD | Interior fora do lançamento; lote B refaz com Caramelo + Lobisomem (PLANO §5.2) |
| c3-04 | Puxão ao luar | cobra lobisomem | AD | Interior fora do lançamento |
| c3-05 | Mula sem Cabeça | mula | TS | tutorial da Mula |
| c3-06 | Pisou na brasa | mula caramelo | JN | — |
| c3-07 | Selfie na fogueira | mula caramelo | JN | — |
| c3-08 | Brasa ao luar | mula caramelo lobisomem | JN | — |
| c3-09 | Desliga a live | batatao | TS | tutorial (Batatão + Influencer) |
| c3-10 | Escudo de selfie | mula caramelo | JN | — |
| c3-11 | Live da madrugada | saci lobisomem | AD | Interior fora do lançamento |
| c3-12 | Brilho do garimpo | saci mae_de_ouro | AD | tutorial em dupla; volta com `lesson` mae_de_ouro |
| c3-13 | Resto é ouro | lobisomem mae_de_ouro | AD | Interior fora do lançamento |
| c3-14 | Ouro sem filtro | mula mae_de_ouro | AD | Interior fora do lançamento |
| c3-15 | Pegada ao luar | curupira caramelo lobisomem | JN | — |
| c3-16 | Lobisomem do rio | cobra iara lobisomem | AD | Interior fora do lançamento |
| c3-17 | Encanto dourado | boto galafuz mae_de_ouro | AD | Interior fora do lançamento |
| c3-18 | Trilha da Mula | mula caramelo boitata | JN | — |
| c3-19 | Rio assombrado | cobra galafuz lobisomem mae_de_ouro | AD | Interior; mão 4 → 5 com Lobisomem e Mãe-de-Ouro (solve caro, DECISOES P26) |
| c3-20 | Prova do Interior | mula saci lobisomem mae_de_ouro | AD | Interior; mão 4 → 5 com Mula, Lobisomem e Mãe-de-Ouro (idem) |

Totais: TS 11 · CS 6 · JN 30 · LA 10 (6 feitas no P34, 4 no P35) · GA 2 · AD 11 = **70**.
Das 13 sem Caramelo fora do lote A (11 AD + 2 GA), só 2 entram agora (PLANO §1.5: nunca todas de uma vez).
Lançamento (Treino + Mata + Rio, 50 fases): Caramelo em **41** (as duas GA passaram na medição,
§10.A; seriam 39 se o Marco escolher a alternativa (b) do Marco-1).

`audit` (não muda no P33b): fase com o Caramelo a mais recebe o aviso `par diferente da mão`
(AUDITORIA §4.10.2) e as colunas por solução medem a mão inteira (soluções ★★). Leitura do critério
"sem regressão na coluna do empurrão" do P33b: nenhuma fase que hoje tem `empurrao_muda = sim`
piora; c2-15/c2-17 entram no denominador e são relatadas à parte (hoje 30 de 39 = 76 %; depois
30 de 41 = 73 %, abaixo da meta de 75 %, decisão Marco-1). Medido (§10.C): nenhuma fase "sim"
piorou, então o critério como escrito continua cumprido.

## 9. Casos de teste (ASCII)

Vida: lenhador 1, grileiro 2. `L` lenhador, `G` grileiro, `D` drone, `~` rio, `#` pedra.
Fases sintéticas com `period` `dia`, `tutorial` false, salvo dito. Formato de posicionamento:
`tipo(x,y)` + `^>v<` nos direcionais.

**C1 — básico: ★★★ sem o Caramelo, ★★ com ele** (F1: `hand` [saci, caramelo], `par` 1, `lesson` saci)
```
  x 012345
y0  ......
y1  .L....
y2  ......      Saci só vence de (2,2): diagonais pegam (1,1) e (3,3)
y3  ...L..      O Caramelo sozinho não vence: os dois L não estão numa linha
y4  ......
y5  ......
```
- Validador: `par` 1, `count` 1, sem tags (10.7.2 mão = par + 1; 10.7.3 Saci sozinho vence;
  10.8: mão sem `saci` = [caramelo], `max_size` 1 → `par = -1`).
- `saci(2,2)`, Poder 1 → vence; `used` 1 → **★★★**; texto `Solução pura e enxuta!`.
  Eventos: `act` saci; 2× `hit` (`source` saci, `hp` 0) + `defeat`.
- `saci(2,2) caramelo(5,5)^`, Poder 1 → vence; `used` 2 > `par` 1 → **★★**; texto
  `Solução pura. Dá para vencer com 1 guardião.` Eventos: `act` caramelo com `cells`
  (5,4)…(5,0) e nenhum `hit`; depois os do Saci.

**C2 — combo, pedra, borda, rio: o Caramelo no lugar de quem não é a lição dá ★★★**
(F2: `hand` [saci, iara, caramelo], `par` 2, `lesson` saci; G no rio em (5,0))
```
  x 012345
y0  #...~G      rio (4,0),(5,0),(5,1); pedra (0,0) e (5,2)
y1  .L...~
y2  .....#      a pedra (5,2) corta o latido de baixo para cima na coluna 5
y3  ...L..
y4  ......
y5  ......
```
- Soluções de tamanho 2 (= 4, 10.3 ok): `saci(2,2) iara(4,0)`, `saci(2,2) iara(5,1)` (Iara afoga G,
  2 de dano) e `caramelo(1,0)> saci(2,2)`, `caramelo(3,0)> saci(2,2)` (latido 1 + Bateu na borda).
  Caramelo + Iara não vence (os L não estão numa linha). Âncora `saci` ok; solução sem Caramelo ok.
- `caramelo(3,0)> saci(2,2)`, Poder 1 → vence, `used` 2 = `par` → **★★★**. Eventos: `act`
  caramelo `cells` [(4,0),(5,0)]; `hit` G `dmg` 1 `hp` 1; `bump` G `dmg` 1 `hp` 0 (empurrado para
  fora do grid); `defeat` G; depois Saci derruba os dois L.
- `caramelo(3,0)> saci(2,2) iara(5,1)` → vence, `used` 3 → **★★** (a Iara não acha ninguém).
- Bloqueio por guardião: impossível com posicionamento válido (o latido corre na linha/coluna do
  Caramelo, onde não pode haver outro guardião, 2.1), como no Curupira (4.3.7).

**C3 — âncora reprova: cópia da c2-08 com o Caramelo** (`hand` [boto, saci, caramelo], `par` 2,
`lesson` boto, `tutorial` true)
```
  x 012345
y0  ....~.
y1  ...#~~
y2  ....LL      C em (0,2) virado para a direita: derruba (5,2) e (4,2)
y3  .....L      S em (4,4): a diagonal pega (5,3)
y4  ......
y5  ......
```
- `caramelo(0,2)> saci(4,4)`, Poder 1 → vence (2 guardiões, sem o Boto).
- Validador: mão sem `boto`, `max_size` 2 → `par` 2 ≠ -1 → **`ANCORA SOBRA (boto)`**. 10.2 ok
  (ninguém vence sozinho). Veredito: a c2-08 fica na lista de adiadas.

**C4 — Caramelo necessário disfarçado de "a mais"** (F2 com G em terra e rio só em (5,1);
`hand` [saci, iara, caramelo], `par` 2, `lesson` saci)
```
  x 012345
y0  #....G
y1  .L...~      a Iara só fica em (5,1): G é colado, leva 1 e sobra com 1
y2  .....#
y3  ...L..
y4  ......
y5  ......
```
- Soluções de tamanho 2: só `caramelo(x,0)> saci(2,2)`, x ∈ {1, 3, 4} (3). Saci + Iara não vence.
- Validador: **`SEM VITORIA SEM CARAMELO`** (mão sem `caramelo`, `max_size` 2 → `par = -1`).
  Âncora `saci` passa. Certo seria mão [saci, caramelo], `par` 2 (Caramelo necessário).

**C5 — o Caramelo baixa o `par` (10.2)** (`hand` [saci, iara, caramelo], `par` 2, `lesson` saci; `map` linhas
0–5: `....~.`, `......`, `......`, `......`, `......`, `......` — rio só em (4,0); L em (1,1) e
(4,1), os dois em terra)
```
  x 012345
y0  ....~.
y1  .L..L.      os dois L em terra. caramelo(0,1)> derruba os dois sozinho
y2  ......
y3  ......
y4  ......
y5  ......
```
- `caramelo(0,1)>`, Poder 1 → vence com 1 (linha (1,1)…(5,1), do mais longe ao mais perto).
- Validador: **`PAR ERRADO (declarado 2, real 1)`** (e as outras tags que couberem). A fase não ganha o Caramelo.

**C6 — contagem passa de 6 (10.3)** (F2 sem as pedras: linha 0 `....~~`, linha 2 `......`)
```
  x 012345
y0  ....~G
y1  .L...~
y2  ......
y3  ...L..
y4  ......
y5  ......
```
- Tamanho 2: Saci + Iara 2; `caramelo(0,0)>`, `(1,0)>`, `(3,0)>`, `(5,3)^`, `(5,4)^`, `(5,5)^` com
  `saci(2,2)` 6 → **8**. Validador: **`MUITAS SOLUCOES (8)`**. Comparar com C2: as pedras deixam 4.

**C7 — Poder 2** (F2 de C2)
- `caramelo(3,0)> saci(2,2)`, Poder `{"caramelo": 2}` → vence; `hit` G `dmg` 2 `hp` 0 →
  `defeat`, **sem** `move`/`bump` (derruba em vez de empurrar); `power_in_use` = {caramelo 2,
  saci 1} → **★**.
- `saci(2,2) iara(4,0)`, Poder `{"caramelo": 2}` → vence, `power_in_use` = {saci 1, iara 1} →
  **★★★** (Caramelo evoluído na mão não conta, 7.1).
- `Rules.solve(F2, {"caramelo": 2}, 99, 1).count > 0` e o mesmo com 3: verdade em toda fase com
  o Caramelo a mais (consequência da 10.7.3).

**C8 — drone (invasor especial): o Caramelo nunca substitui quem derruba o drone**
(F2 com `D` no lugar do L de (3,3); `hand` [saci, iara, caramelo], `par` 2, `lesson` iara)
```
  x 012345
y0  #...~G
y1  .L...~
y2  .....#
y3  ...D..      o latido passa pelo drone sem efeito (4.1)
y4  ......
y5  ......
```
- Caramelo + Iara não vence (o latido ignora D). `caramelo(3,0)> saci(2,2)` vence (Saci
  derruba L e D; Caramelo derruba G) → sem a Iara → **`ANCORA SOBRA (iara)`**. Com
  `lesson` saci: sem tags (4 soluções, como C2).

**C9 — 10.7 em fases reais** (validador, sem mudar fase)
- c2-04 (`tutorial` true, mão [galafuz]) → sem tag (tutorial solo).
- c3-04 (mão [cobra, lobisomem], na lista) → sem tag.
- cópia da c2-15 com `id` `c2-99` (fora da lista, sem Caramelo) → **`SEM CARAMELO`**.
- cópia da c2-08 com `id` `x-01` (`tutorial` true, mão de 2, fora da lista) → **`SEM CARAMELO`**
  (tutorial em dupla não é exceção).
- c3-04 com `caramelo` acrescentado → **`ADIADA COM CARAMELO`** (e as tags que couberem).
- fase do sandbox sem Caramelo → sem tag; arquivos de `data/daily/` e `data/infinite/` não passam
  pela 10.7.
- as 70 fases depois do P33b (c2-15 e c2-17 já com o Caramelo e `lesson` cobra; lista de
  adiadas com 11) → nenhuma tag nova. (As 70 de hoje, antes do P33b, dariam `SEM CARAMELO` em
  c2-15 e c2-17, que já não estão na lista.)

**C10 — folga e `lesson`**
- mão [saci, iara, caramelo], `par` 1 → **`FOLGA (mão 3, par 1)`**.
- mão [saci, iara, batatao], `par` 2 (sem Caramelo, fora da lista) → `SEM CARAMELO` e
  **`FOLGA (mão 3, par 2)`**.
- F1 sem `lesson` → **`FALTA LESSON`**.
- carregador: `"lesson": "cobra"` com mão sem Cobra; `"lesson": "caramelo"`; `"lesson": 3` →
  fase recusada com `'lesson' precisa ser um guardião da mão, sem ser o Caramelo.`
- F1 com `"lesson": "saci"` em fase de mão = `par` ([saci]) → carrega; 10.8 verdade.

**C11 — ordem da mão e exemplo** (c2-15 copiada, `hand` [cobra, saci, galafuz, caramelo])
- `Rules.solve(copia, 1, 99, 1).example` = `Rules.solve(c2-15, 1, 99, 1).example` (mesma dica,
  mesmo `hint_examples`). Com `caramelo` no começo da lista o exemplo **pode** mudar (por isso
  10.7.4).

**C12 — tela de resultado**
- `par` 2, ★★ → `Solução pura. Dá para vencer com 2 guardiões.`; `par` 1 →
  `… com 1 guardião.`; ★★★ → `Solução pura e enxuta!` (sem mudança).

## 10. Medições (para o `solver-engineer` preencher; cópias fora de `data/levels/`)

Cópias: `hand` + `"caramelo"` **no fim**, `lesson` como abaixo, `meta` recalculado.

**A. Candidatas** (obrigatório): c2-15 (`lesson` cobra), c2-17 (`lesson` cobra), c2-08
(`lesson` boto, só para confirmar o C3). Informação extra: repetir a âncora com `lesson` = cada
outro guardião da mão.

| Fase | `par` real | `by_size` P1 (par−1 / par / par+1) | `count` (≤ 6?) | soluções de tamanho `par` com Caramelo (nº, 1 exemplo) | solução sem Caramelo? | âncora (`lesson`) | outras âncoras | P2: `par`, vitórias, razão × `margin_cap` | exemplo igual ao de hoje? | veredito |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| c2-08 | 2 (= declarado) | 0 / 14 / 294 | 14 (tutorial: 10.3 não se aplica; hoje 2) | **12**, ex. `caramelo(0,2)> saci(4,4)` (o C3) | sim, 2 (`boto(5,0) saci(4,3)`, `boto(5,0) saci(3,4)`) | **`ANCORA SOBRA (boto)`**: mão sem `boto`, `max_size` 2 → `par` 2, `count` 12 | saci: ok (`par` −1) | `par` 2; 308 × 308 (P1 total) = 1,00 × 25 (tutorial: 10.4 não se aplica) | sim, `boto(5,0) saci(4,3)` | **adiada**: C3 confirmado (o Caramelo + Saci vence sem o Boto em 12 das 14 soluções de tamanho 2) |
| c2-15 | 3 (= declarado) | 0 / 3 / 100 | 3 (sim) | 0 | sim, 3 (as de hoje: `cobra(0,3) saci(3,0) galafuz(4,2)` e mais 2) | ok: mão sem `cobra`, `max_size` 3 → `par` −1 | saci: ok · galafuz: ok | `par` 2 (economiza 1, permitido; hoje 3); 522 (by_size 0/2/135/385) × 103 = 5,07 × 20 | sim, `cobra(0,3) saci(3,0) galafuz(4,2)` (limit 1 e `solve` completo) | **entra** |
| c2-17 | 3 (= declarado) | 0 / 1 / 44 | 1 (sim) | 0 | sim, 1 (a de hoje: `cobra(3,1) saci(2,3) iara(5,0)`) | ok: mão sem `cobra`, `max_size` 3 → `par` −1 | saci: ok · iara: ok | `par` 2 (economiza 1, igual a hoje); 242 (by_size 0/2/152/88) × 45 = 5,38 × 20 | sim, `cobra(3,1) saci(2,3) iara(5,0)` (limit 1 e `solve` completo) | **entra** |

Como foi medido (2026-12-10, `solver-engineer`): cópias em
`C:\Users\Marco Aurelio Luz\AppData\Local\Temp\claude\s\611745641222\scratchpad\p33_copias\`
(`hand` + `"caramelo"` no fim, `lesson` acima, `par` declarado de hoje, `meta` recalculado com a
lógica do `validate`/gerador), script `...\scratchpad\p33_medir.gd` (estende
`tools/generate_infinite.gd`; usa `Rules.solve`, `Rules.solve_work`, `_solutions_of_size`,
`audit_levels.gd`, `Econ` sem cópia de regra). Nada em `data/levels/` foi gravado.
- Validador de hoje (10.1–10.4) nas cópias: sem tag nas três (a c2-08 é tutorial). 10.2: `by_size[par−1]` = 0 nas três.
- `meta` recalculado: c2-15 `solutions_nv1` 3, `wins_nv2` 7 → 522, `par_nv2` 3 → **2**, `boost_power` 1 → **2**;
  c2-17 `solutions_nv1` 1, `wins_nv2` 4 → 242, `par_nv2` 2, `boost_power` 1 → **2**; `events` e
  `recommended_power` (1) iguais aos de hoje. (c2-08: `solutions_nv1` 14, `wins_nv2` 308.)
- Caramelo evoluído (C7, `test_caramelo_evoluido`): `Rules.solve(copia, {"caramelo": P}, 99, 1)` vence
  (`par` 3) com P = 2 e 3 nas duas; na c2-08, `par` 2.
- 10.6 (jogador sem gastar, com as cópias de c2-15/c2-17 no lugar): sem falha, 3★ em 70/70, Caramelo
  Nv13 no fim (igual a hoje). A linha informativa `Poder que facilita acima de quem não gasta` passa de
  36 para **38** fases (entram c2-15 e c2-17, efeito do `boost_power` 2; `min_power` delas continua 1).

**B. Tempo** (meta < 5 s por `solve` completo): pior `Rules.solve` P1 e P2 em ms, mão antiga × mão
com o Caramelo, nas 3 candidatas; diferença no tempo total do `validate`.

| Fase | P1 antes | P1 depois | P2 antes | P2 depois | `solve_work` depois |
| --- | --- | --- | --- | --- | --- |
| c2-08 | 3,3 | 54,0 | 3,5 | 54,0 | P1 519 · P2 519 (antes 3 · 3) |
| c2-15 | 11,5 | 215,4 | 12,5 | 253,3 | P1 3 914 · P2 4 635 (antes 169 · 175) |
| c2-17 | 8,8 | 82,6 | 3,7 | 84,0 | P1 657 · P2 851 (antes 9 · 13) |

Pior de 5 execuções seguidas, `Rules.solve` completo (Godot 4.7.2 console, PC de desenvolvimento, sem
outra carga). O 8,8 de c2-17 P1 antes é a 1ª execução (as outras: 3,0–3,2). Pior caso: c2-15 P2,
253 ms (5 % da meta). `validate`: custo do `_check` da fase (P1 + P2 + o P3 que `_recommended`/`_boost`
chamam), pior de 5: c2-15 34,9 → 495,2 ms, c2-17 10,7 → 191,8 ms; as duas juntas somam **+0,64 s**
ao `validate`, que hoje leva 64,1 s no total (fases + Infinito + Desafio) — cerca de +1 %. (A c2-08,
se entrasse, somaria mais 0,15 s.)

**C. `audit` cap2** (antes × depois, nas duas candidatas que passaram, c2-15 e c2-17): `soma`, `empurrao_muda`,
`chute_pct`, avisos; e a linha `empurrão muda outro guardião` do resumo.

Medido chamando as funções de `tools/audit_levels.gd` (`audit_row`, `summary_text`) com a cópia no
lugar da original na lista; `reports/auditoria/` não foi regravado. O resumo "antes" bate byte a
byte com o `audit_resumo.txt` de hoje.

| Fase | coluna | antes | depois |
| --- | --- | --- | --- |
| c2-15 | `posicionamentos` / `solucoes` | 234 / 3 | 6 704 / 100 (mão inteira: as ★★ de 4 guardiões) |
| c2-15 | `chute_pct` | 1,2821 | 1,4916 |
| c2-15 | `soma` (`soma_sols`) | não (0) | **parcial (23)**, ex. `caramelo(1,1)v cobra(0,2) saci(3,0) galafuz(5,3)` |
| c2-15 | `empurrao_muda` (`_sols`; necessário) | - | **parcial** (13 de 100; empurrão necessário em 22) |
| c2-15 | avisos | chute | par diferente da mão; **soma**; chute |
| c2-17 | `posicionamentos` / `solucoes` | 30 / 1 | 1 008 / 44 |
| c2-17 | `chute_pct` | 3,3333 | 4,3651 |
| c2-17 | `soma` (`soma_sols`) | não (0) | não (0) |
| c2-17 | `empurrao_muda` (`_sols`; necessário) | - | **não** (0 de 44; necessário em 0) |
| c2-17 | avisos | chute | par diferente da mão; chute |

Resumo, linha `empurrão muda outro guardião`:
- 70 fases: antes `sim 30, parcial 0, não 9 (76% sim; meta 75%)` → depois
  `sim 30, parcial 1, não 10 (73% sim; meta 75%)` (parcial: c2-15; não: + c2-17).
- só cap2: antes `sim 11, parcial 0, não 3 (78%)` → depois `sim 11, parcial 1, não 4 (68%)`.
- Nenhuma fase que hoje tem `empurrao_muda = sim` mudou (critério do P33b cumprido); o total cai
  abaixo da meta de 75 % só porque c2-15/c2-17 entram no denominador.
- Outras linhas que mudam: `aviso soma` 8 → 9 (+ c2-15); `soma: sim 10, parcial 0, não 40` →
  `sim 10, parcial 1, não 39`. `aviso chute` (7) e `gulosa vence` (A 15, B 17) não mudam.

**D. Armadilha do evoluído** (informativo, seção 5): nas 46 fases com Caramelo necessário
(categorias CS, JN, LA da tabela), `Rules.solve(lv, {"caramelo": P}, 99, 1).count` para P = 2 e 3.
Listar só as que dão 0.

| Fase | P2 | P3 |
| --- | --- | --- |
| nenhuma | — | — |

As 46 fases do jogo com `caramelo` na mão hoje (contadas pelo script: 46, batendo com CS 6 + JN 30 +
LA 10) dão `count` 1 (vitória achada, `limit` 1) em P2 e em P3. Pior tempo: c1-20, 195 ms para as
duas chamadas.

**E. Infinito**: `bash tools/godot.sh infinite --check` com as cópias no lugar (sem colisão de
"sem repetição").

O `--check` não lê as fases da campanha de um caminho configurável: o "sem repetição" usa
`_known_hashes()`, que chama `LevelLoader.load_game()` (só `data/levels/`). Para não tocar nas
originais, o script de medição estende `tools/generate_infinite.gd` e sobrescreve só
`_known_hashes()` (troca o hash de mapa+mão de c2-15 e c2-17 pelo das cópias) e roda o mesmo
`_check_block(1)` completo (sem `--quick`). Resultado: `INFINITO: 300 fases, TODAS OK`, nenhum
`REPETE`; pior solve inf-0241, P1 2 000 / P2 2 547 ms (no `validate` de hoje: 1 980 / 2 103 ms;
diferença de relógio, as fases do bloco não mudam).
Conferência direta: os hashes das 3 cópias (c2-08 `c2c88488`, c2-15 `edda55ba`, c2-17 `17529035`)
não colidem com nenhuma das 300 fases do bloco nem com a campanha. O `daily --check` não compara
com a campanha (não é afetado).

**Não medir agora**: as 10 do Interior (adiadas por escopo, não por número).
