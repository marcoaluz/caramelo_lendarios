# Análise B: diversão e gameplay (visão de lançamento na Google Play)

2026-12-15 · `designer-regras` em **modo análise**. Nenhum arquivo do jogo foi alterado e nada foi
executado (nem Godot, nem `tools/*.sh`). Base: `CLAUDE.md`, `docs/RULES.md` v1.12, `docs/PROGRESSAO.md`,
`docs/DESAFIO.md`, `docs/INFINITO.md`, `docs/PLANO_PRODUTO.md`, `docs/PLANO_EVOLUCAO.md`,
`docs/ANALISE_JOGABILIDADE.md`, `docs/TESTE_HUMANO.md`, `docs/STATUS.md`, os JSON de `data/levels/`
e o último `audit` gravado em `reports/auditoria/audit.csv` e `audit_resumo.txt`.

**Marcas.** **[FATO]** = comprovado por código, dado ou regra citada. **[HIPÓTESE]** = inferência; vem
com o jeito de validar com jogadores reais.

**Limites desta análise.**
- **Não existe relatório de teste humano.** `docs/TESTE_HUMANO.md` tem as tabelas vazias e
  `reports/teste_humano/` não existe; a R1 está `[ ]` (`docs/STATUS.md:123`). Tudo o que diz "diverte"
  ou "frustra" é hipótese.
- O `audit.csv` bate com as mãos atuais (ex.: c2-15 com mão 4 e `par` 3, c2-05 com Caramelo + Iara,
  pós-P33b/P34), mas não reexecutei o comando. Os números de "chute" medem posicionamento
  **ao acaso**, não um humano pensando: servem para comparar fases, não para dizer quanto uma pessoa sofre.
- Não vi o jogo rodando nem em aparelho. Tempos de tela vêm das constantes e da medição do P37.

---

## 0. Resumo em 10 linhas

1. O núcleo tem decisão real: posicionar (casa, direção e linha/coluna) e depois assistir a uma
   resolução determinística com empurrão, terreno e ordem fixa. Em ~20 fases o empurrão muda o resultado
   de outro guardião e a gulosa não vence. O sistema funciona; o problema está em volta dele.
2. **Ninguém jogou ainda.** Esse é o maior risco, e vem antes de arte, cartas e monetização.
3. **As estrelas de fase não medem nada:** em 68 das 70 fases toda vitória em Poder 1 vale ★★★, e
   recompensa só paga o que é novo. Sobra **zero motivo mecânico para rejogar**, e a meta "Repete por
   vontade" do roteiro da R1 não tem como ser atingida.
4. **O Capítulo 1 é o primeiro, o mais carregado e o de picos mais altos:** 4 das 6 fases mais
   difíceis de acertar no chute da campanha inteira estão nele, há 8 conceitos novos entre c1-06 e
   c1-13, e Turista, rio e Tratorzão estreiam dentro de fases de combinação (as aulas deles ficaram no
   Treino opcional).
5. Quatro fases do Cap. 1 continuam "de soma", difíceis só pela combinatória: c1-12, c1-15, c1-17 e
   c1-20, que é a prova final. O P35, que as refaz, espera a R1.
6. **A coleção não muda o jogo.** Desbloquear não muda nada, porque o guardião já vem emprestado.
   Evoluir só serve para perder estrelas, e subir estrela é só visual, com um visual que ainda não
   aparece em tela nenhuma. Há três sentidos diferentes de "★".
7. Os primeiros minutos têm jargão e controles de sistema na tela: Evolução, Poder, Recorde, Dia e
   "Modo: Progressão". O objetivo "derrube todos" nunca é dito, o invasor não tem explicação, e tocar
   num guardião já posicionado às vezes gira e às vezes devolve para a mão.
8. O ritmo da resolução está bom: pior caso medido de 4,58 s em 1× (c2-20), com 2×, pular, e um toque
   para a próxima fase. O que dá para cortar é texto, não animação.
9. Não há chefes. A troca de capítulo não tem nenhum momento: a chave de estrelas está em 0, então a
   linha "Capítulo aberto" nunca aparece.
10. O que dá para fazer com pouco: rodar a R1 já, com a métrica corrigida; dar sentido à ★★★ com a regra
    10.7, que já existe; desinflar a tela do novato; e simplificar a coleção para um eixo só, visível
    e celebrado.

---

## 1. Ciclo principal

### 1.1 Como é o ciclo hoje

Fase com mão fixa, posicionar (um por linha e por coluna, RULES 2.1), RESOLVER, uma resolução
determinística (fase 0, ações na ordem global, fim; RULES 3.1–3.2), e vitória se nenhum invasor ficar
vivo. **[FATO]**

### 1.2 Há decisão estratégica real?

| Achado | Evidência | Marca |
| --- | --- | --- |
| Sim, nas melhores fases: soma "não", empurrão muda o resultado de outro guardião, gulosa A/B 0 % ou perto, chute < 0,2 % | `audit.csv`: c1-14, c1-16, c1-18, c1-19, c2-05, c2-09, c2-10, c2-13, c2-18, c2-19, c2-20, c3-06, c3-07, c3-08, c3-15 | FATO |
| Chutar não resolve: depois da c1-06, toda fase não tutorial do Cap. 1 vence ao acaso em menos de 1 em 570 | `audit.csv`, coluna `um_em` (c1-06 616 … c1-19 201.024) | FATO |
| Mas há "planejamento de mentira" em parte das fases: a gulosa (cada guardião onde a prévia mostra mais dano) vence em 15 (A) ou 17 (B) de 52 não tutoriais | `audit_resumo.txt:11`; ex.: c1-05 (A 100 %), c1-11, c2-02, c2-06 | FATO |
| E há fases em que a dificuldade é só combinatória, sem interação: soma "sim" e empurrão "não muda" | `audit_resumo.txt:5,10`: p08, c1-12, c1-15, c1-17, c1-20, c2-11, c2-12, c2-15 (parcial), c3-03 | FATO |
| Para o jogador, a combinatória vira tentativa e erro guiada pela prévia "Sozinho, faria isto" | `game_screen.gd:35,1297-1302`; a prévia da cadeia inteira foi recusada de propósito (PLANO_EVOLUCAO §4) | FATO (mecanismo) / HIPÓTESE (efeito) → validar: nota 1–5 de "senti que decidi" (TESTE_HUMANO §4, pergunta 5) por fase "soma" × fase "não soma" |

### 1.3 O jogador entende por que funcionou ou falhou?

- **Derrota [FATO]:** o título diz quem faltou derrubar e com quanta vida (`defeat_text.gd:76-81`), o
  corpo mostra o total que faltou e até 3 diagnósticos ("levou 1 de 2", "ninguém acertou", "o escudo
  segurou"; `:63-72,85-101`), os sobreviventes piscam (`game_screen.gd:1845-1853`) e há "Ver passo a
  passo" (`:433`). É uma boa base. O que falta: dizer **qual guardião poderia ter alcançado** o
  sobrevivente. A frase final é genérica: "Mude onde os guardiões ficam." (`defeat_text.gd:10`).
  **[HIPÓTESE]** Isso basta para quem já entendeu as habilidades e não basta para quem não entendeu.
  Validar: pergunta 1 da R1 ("O que aconteceu aí?"), separando as respostas por "entende habilidades"
  sim ou não.
- **Vitória [FATO]:** o texto é a frase do capítulo, mais "Solução pura e enxuta!", mais
  `Combo: N golpes.` (`game_screen.gd:2061`). Esse "Combo" conta **todo dano**, não cadeia
  (`rules/state.gd:142`), e o som `combo` toca a cada 2º dano de qualquer origem (`game_screen.gd:1697`).
  O "Cadeia!" honesto do P36 existe só no tabuleiro. **[HIPÓTESE]** A vitória não reforça qual foi o
  truque. Validar: "Qual foi a jogada mais legal?" e conferir se a resposta é uma fase com cadeia.

### 1.4 As derrotas ensinam?

Em parte. **[FATO]** O diagnóstico existe. **[FATO]** "Tentar de novo" mantém os guardiões no lugar
(`game_screen.gd:2127-2134`). Isso favorece o ajuste fino, que é o comportamento certo para puzzle.
**[HIPÓTESE]** Nas fases "soma", a derrota ensina conta ("faltou 1 no trator"), não ideia. Validar:
derrotas por fase (telemetria `derrota na tentativa N:`) em c1-12, c1-15, c1-17 e c1-20 contra c1-14,
c1-16 e c1-18.

### 1.5 Há motivo para rejogar? Não, por construção. **[FATO]**

- RULES 7: ★★★ = Poder 1 e guardiões ≤ `par`. Em **68 das 70** fases a mão tem exatamente `par`
  guardiões (`audit.csv`, `tam_mao` = `par`, exceto c2-15 e c2-17, onde mão = `par` + 1 pela RULES 10.7).
  Logo, **toda vitória em Poder 1 é ★★★** e ★★ só aparece em duas fases (o P20 já tinha notado, em
  `STATUS.md:51`).
- Moedas e fragmentos só pagam estrela **nova** (PROGRESSAO §4, item 2 e "só o que é novo paga"). Não
  há placar, coleção de soluções nem medalha.
- Com Poder > 1 a vitória vale ★ (RULES 7.1). Mas Poder 2 exige o Nv10 (1.125 moedas, PROGRESSAO §3) e
  a "Evolução" ligada. Ninguém chega lá na primeira hora.
- **Consequência para o teste:** a meta "Repete por vontade ≥ 3 de 8" (`TESTE_HUMANO.md:170`) usa
  `repetiu por estrelas` (o campo `subiu`), que só cresce quando a vitória melhora a estrela. No Cap. 1
  isso não acontece. **A meta é inalcançável na R1, e quase na R2.** **[FATO]**

### 1.6 Variedade e dificuldade por capítulo (dados do validador e do `audit`)

"1 em N" = chance de vencer posicionando ao acaso. T = tutorial. Soma/empurrão = colunas do `audit`.

**Capítulo 1, A Mata**

| Fase | Mão | Soluções | 1 em N | Soma | Empurrão muda | Conceito novo |
| --- | --- | --- | --- | --- | --- | --- |
| c1-01 T | 1 | 3 | 45 | – | – | latido |
| c1-02 | 1 | 1 | 128 | – | – | Bateu |
| c1-03 | 1 | 2 | 60 | – | – | (aviso chute) |
| c1-04 T | 1 | 2 | 17 | – | – | Saci |
| c1-05 | 2 | 4 | 708 | não | sim (gulosa A 100 %) | combo; repete p05 |
| c1-06 | 2 | 4 | 616 | não | sim | **Turista + rio** |
| c1-07 T | 2 | 5 | 2.400 | não | sim | **Curupira (pago)** |
| c1-08 | 2 | 4 | 2.648 | não | sim | — |
| c1-09 | **3** | 4 | **32.496** | não | sim | 1ª mão de 3 |
| c1-10 T | 1 | 3 | 43 | – | – | Batatão |
| c1-11 | 2 | 2 | 5.312 | não | sim | ricochete |
| c1-12 | 3 | 5 | 20.141 | **sim** | **não** | **Tratorzão** |
| c1-13 T | 1 | 5 | 7 | – | – | Boitatá + trilha |
| c1-14 | 2 | 4 | 570 | não | sim | — |
| c1-15 | 3 | 3 | 7.352 | **sim** | **não** | — |
| c1-16 | 3 | 4 | 13.272 | não | sim | — |
| c1-17 | 3 | 3 | 29.536 | **sim** | **não** | — |
| c1-18 | 3 | 4 | 5.772 | não | sim | — |
| c1-19 | 4 | 2 | **201.024** | não | sim | — |
| c1-20 | 4 | 2 | **81.024** | **sim** | **não** | prova final |

**Capítulo 2, O Rio**

| Fase | Mão | Soluções | 1 em N | Soma | Empurrão muda | Observação |
| --- | --- | --- | --- | --- | --- | --- |
| c2-01 T | 1 | 1 | 3 | – | – | Iara |
| c2-02 | 2 | 1 | 184 | não | sim | C+I, gulosa vence |
| c2-03 | 2 | 2 | 246 | não | sim | C+I |
| c2-04 T | 1 | 3 | **1** | – | – | Galafuz: **qualquer casa vence** |
| c2-05 | 2 | 1 | 416 | não | sim | C+I; `repete` c2-06 |
| c2-06 | 2 | 2 | 132 | não | sim | C+I; `repete` c2-05 |
| c2-07 | 3 | 2 | 64 | sim | não | aviso chute |
| c2-08 T | 2 | 2 | 286 | – | – | Boto (sem Caramelo, adiada) |
| c2-09 | 3 | 3 | **27.200** | não | sim | pico logo depois do tutorial do Boto |
| c2-10 | 3 | 1 | 4.528 | não | sim | — |
| c2-11 | 2 | 3 | 605 | **sim** | não | drone |
| c2-12 | 3 | 1 | 3.264 | **sim** | não | — |
| c2-13 | 3 | 2 | 556 | não | sim | — |
| c2-14 T | 1 | 1 | 3 | – | – | Cobra |
| c2-15 | 4 (par 3) | 3 de tamanho `par`; 100 com a mão cheia | 67 | parcial | parcial | Caramelo a mais |
| c2-16 | 3 | 1 | 464 | não | sim | — |
| c2-17 | 4 (par 3) | 1 de tamanho `par`; 44 no total | **23** | não | não | aviso chute |
| c2-18 | 4 | 3 | 2.016 | não | sim | — |
| c2-19 | 4 | 2 | 2.720 | não | sim | — |
| c2-20 | 4 | 1 | 4.608 | não | sim | prova final (refeita no P34) |

**Capítulo 3, O Interior (fora do lançamento):** só c3-03 é "soma"; o empurrão muda o resultado nas
7 fases com Caramelo; os picos são c3-08 (1 em 52.944) e c3-15 (1 em 33.536); 11 fases ficaram sem
Caramelo (lista fechada da RULES 10.7.1b). **[FATO]**, `audit_resumo.txt:15`.

**Treino (p01–p10, opcional desde o P32b):** p01/c1-01, p02/c1-02 e p05/c1-05 se repetem (`audit`,
coluna `repete`); p08 é "soma". Ele traz as **únicas aulas dedicadas** do Turista (p03) e do Tratorzão
(p08). **[FATO]**

### 1.7 Fases candidatas a prejudicar a experiência

| Fase | Problema | Dado que aponta | Marca |
| --- | --- | --- | --- |
| c1-06 | estreia Turista (desliza) **e** rio na mesma fase de combinação; a dica não fala do deslize | é a 1ª fase do Cap. 1 com `~` e com `turista` (varredura dos JSON); hint em `c1-06.json:5` | FATO (dado) / HIPÓTESE (confusão) |
| c1-07 a c1-09 | três fases seguidas com o Curupira, que **nunca** será do jogador sem pagar; c1-09 já é mão de 3 | PROGRESSAO §15; `audit` c1-09 1 em 32.496 | FATO / HIPÓTESE (sensação de isca de compra) |
| c1-09 | pico: 1ª mão de 3, na 9ª fase | o 5º maior "1 em N" da campanha | HIPÓTESE → telemetria: derrotas e dicas |
| c1-12 | estreia o Tratorzão dentro de uma fase de 3 guardiões e "soma" | `audit` soma sim, empurrão não | FATO / HIPÓTESE (trava) |
| c1-15, c1-17 | "soma"; c1-17 se chama "Trio em ordem" e a ordem não importa | `audit`; STATUS P08 (a) | FATO |
| c1-19, c1-20 | as duas fases mais difíceis de chutar de **todo o jogo** fecham o 1º capítulo; c1-20 é "soma" | `audit` | FATO (dado) / HIPÓTESE (abandono no fim do Cap. 1) |
| c2-04 | tutorial sem escolha: as 3 casas vencem | `audit` `chute_pct` 100; RULES 4.8.2 | FATO |
| c2-05, c2-06 | mesma mão, mesmos 3 invasores, mesma lição, uma depois da outra | `audit` `repete`; JSON | FATO |
| c2-02 a c2-07 | Caramelo + Iara em 5 das 7 primeiras fases do capítulo | `audit` coluna `mao` | FATO / HIPÓTESE (monotonia) |
| c2-09 | pico no meio do capítulo, maior que o da prova final c2-20 | 27.200 contra 4.608 | HIPÓTESE → telemetria |
| c2-11, c2-12 | "soma" | `audit_resumo.txt:5` | FATO |
| c2-15, c2-17 | vencer com a mão cheia é fácil (1 em 67 e 1 em 23); a ★★★ é que é difícil | `audit` | FATO; pode ser bom (ver §6) |

---

## 2. Ritmo

### 2.1 Tempos que o código fixa

| Momento | Tempo | Evidência | Marca |
| --- | --- | --- | --- |
| Assinatura de cada guardião | ≤ 0,6 s em 1× | `signatures.gd:16` | FATO |
| Espera depois do `act` / por dano / no `defeat` | 0,24 / 0,15 / 0,08 s | `signatures.gd:23-25` | FATO |
| Pausa de impacto (só no Bateu) | 0,07 s | `signatures.gd:20-21` | FATO |
| Deslize / voo do derrotado | 0,14 s / 0,5 s (em paralelo) | `game_screen.gd:28,1958-1969` | FATO |
| Fase de 4 guardiões (pior caso medido) | 4,58 s em 1×; teto 5 s | `STATUS.md:146`; `signatures.gd:19` | FATO |
| Vitória (pulo) | 0,45 s | `signatures.gd:27` | FATO |
| Derrota (susto ou pisca) | 0,5 a 0,8 s | `game_screen.gd:31,1886-1898` | FATO |
| Resultado animado (estrelas, moedas, fragmentos) | ≤ 2,5 s; um toque pula | `result_fx.gd:20`; `game_screen.gd:2784-2788` | FATO |
| Vitória → próxima fase | 1 toque em "Próxima fase", sem confirmação | `game_screen.gd:2051,2116-2124` | FATO |
| Início → primeira fase | Jogar → Capítulos → Cap. 1 → número da fase (4 toques) | `home_screen.gd:74`, `main.gd:270-286` | FATO |

**Estimativas [HIPÓTESE]:** a resolução de 2 guardiões leva uns 2 s em 1×, e da RESOLVER até poder
tocar em "Próxima" passam ~4 a 7 s. A partida inteira é dominada pelo tempo de pensar: chuto 1 a 2 min
nas fases de mão 1 e 2, e 3 a 8 min nas de mão 3 e 4 com picos (c1-09, c1-19, c1-20, c2-09).
Validar: telemetria `segundos` e `tentativas` por fase (TESTE_HUMANO T3).

### 2.2 O que cortar sem tirar a satisfação

| Cortar ou mudar | Por quê | Evidência | Marca |
| --- | --- | --- | --- |
| Linha `Combo: N golpes.` no resultado e o som `combo` a cada 2º dano | conta golpe, não combo; contradiz o "Cadeia!" honesto | `game_screen.gd:1697,2061`; `state.gd:142` | FATO |
| Texto empilhado no resultado (frase do capítulo, estrelas, combo, recompensa, desbloqueio, "pode subir para Prata") | o painel vira leitura; o desbloqueio de um guardião vira **uma linha** | `game_screen.gd:2061-2073,2198-2220` | FATO / HIPÓTESE (ninguém lê) |
| 2 toques no resultado se a pessoa toca durante a animação (o 1º é engolido) | atrito pequeno e repetido | `game_screen.gd:2784` | FATO |
| 4 toques para voltar a jogar | sem "Continuar" na Início (o P51 já planeja) | `home_screen.gd:73-96` | FATO |
| Fileira "Evolução: desligada" e linha de Poder em **toda** fase | controle de sistema que o novato não precisa; tocar ali só avisa que vale menos estrela | `game_screen.gd:325-340,641-649,1143-1153` | FATO |
| **Não cortar:** pulo, voo, "Cadeia!", tremor, pausa de impacto | é o "suco" da resolução e já está enxuto | P37 aprovado em vídeo (`STATUS.md:148`) | FATO |

A resolução não é o gargalo. **[HIPÓTESE]** Se houver espera ruim, ela está em ler e em navegar.
Validar: telemetria `pular animação` (se ≥ 30 % das resoluções forem puladas, aí sim encurtar).

---

## 3. Dificuldade e progressão

### 3.1 Curva

- **[FATO]** Cada capítulo recomeça na dificuldade 1 e sobe até 5 (`meta.difficulty` nos JSON: c1-01 1 …
  c1-20 5; c2-01 1 … c2-20 5). É um serrote, o que é normal.
- **[FATO]** Pelo chute, o Cap. 1 é o mais difícil do lançamento: mediana de 0,0397 % contra 0,2950 % no
  Cap. 2 (`audit_resumo.txt:13-14`). Das 6 fases com o maior "1 em N" da campanha, **4 são do Cap. 1**
  (c1-19, c1-20, c1-09, c1-17); as outras duas são c3-08 e c3-15.
- **[HIPÓTESE]** A curva do lançamento sobe rápido no capítulo que o novato encontra e afrouxa no
  seguinte. Validar com a telemetria: derrotas e dicas por fase, e onde a sessão termina sem vitória.

### 3.2 Uma ideia por fase?

- **Cap. 1 [FATO]:** conceito novo em c1-06 (Turista e rio), c1-07 (Curupira), c1-09 (1ª mão de 3),
  c1-10 (Batatão), c1-11 (ricochete), c1-12 (Tratorzão e firme), c1-13 (Boitatá e trilha). São 7 fases
  de 8 com novidade, e duas delas (c1-06, c1-12) estreiam a novidade **dentro** de uma fase de
  combinação. O P32b tirou o Treino do caminho (`STATUS.md:119-120`), mas o Cap. 1 não ganhou as aulas
  que só o Treino tinha (p03 Turista, p08 Tratorzão).
- **Cap. 2 [FATO]:** um conceito a cada ~3 fases (c2-01 Iara, c2-04 Galafuz, c2-05 Garimpeiro, c2-08 Boto,
  c2-11 drone, c2-14 Cobra), sempre com tutorial antes. Está mais bem espaçado que o Cap. 1.
- **Invasores sem explicação [FATO]:** tocar num invasor não abre nada (`tap_cell`,
  `game_screen.gd:1202-1232`; a casa de invasor só responde "Já tem invasor aí.") e `cartoes.json` só tem
  guardiões. O deslize do Turista, o "não se mexe" do Tratorzão, o voo do drone, o rio sujo e o escudo
  dependem da dica da fase ou da prévia.

### 3.3 Chefes

**Não existem [FATO].** `docs/CHEFES.md` é proposta (P21) e o P40 está bloqueado até a R2
(`STATUS.md:157`). As provas finais: c1-20 é "soma" (difícil só pela quantidade); c2-20 foi refeita e
tem interação, mas nenhuma apresentação de clímax; c3-20 (6 soluções, gulosa 0 %) é a melhor e fica fora
do lançamento. **[HIPÓTESE]** O fim de capítulo não marca nada. Validar com a tarefa T3 (§8).

### 3.4 Sentido da progressão entre capítulos

- **[FATO]** A Mata ensina movimento e terreno, o Rio ensina água, sujeira, voo e puxão, e o Interior
  ensina noite, fogo, escudo e ouro. O tema e as mecânicas andam juntos, e isso é ponto forte.
- **[FATO]** A troca de capítulo não tem evento. `min_stars` é 0 nos três (`data/capitulos.json`),
  então `_chapter_lines` nunca escreve "Capítulo aberto" (`game_screen.gd:2152-2159`). "Próxima fase" na
  c1-20 abre a c2-01 direto (`:2109-2124`). O que muda é fundo, música e título.
- **[FATO]** O lançamento (`launch_chapters`) termina no Cap. 2 e esconde Mula, Lobisomem, Mãe-de-Ouro e o
  Cap. 3 (`economy.gd:35`; PROGRESSAO §18).

---

## 4. Guardiões e coleção

### 4.1 Função de cada um (no jogo atual)

| Guardião | Função clara? | O que pesa na prática | Fases no lançamento | Marca |
| --- | --- | --- | --- | --- |
| Caramelo | sim: linha, dano e empurrão (Bateu, rio, trilha, pegada) | centro do jogo; está em 33 de 40 fases do lançamento | 33 | FATO (`audit` `mao`) |
| Saci | sim: X de 2 casas, antidrone | generalista forte | 16 | FATO |
| Iara | sim: afoga em rio limpo, fere quem está colado | **a casa dela quase não importa**: afoga em qualquer rio limpo do mapa (RULES 4.6.1) | 13 | FATO |
| Galafuz | parcial | **a posição nunca muda o efeito** (RULES 4.8.1–2); só ocupa linha e coluna | 4 | FATO |
| Cobra | sim: puxa para o rio e aperta | complementa a Iara | 6 | FATO |
| Boto | sim, mas o alvo é difícil de prever | "o mais perto até 3" (4.7.1); a prévia marca a zona | 4 | FATO / HIPÓTESE (leitura) |
| Batatão | sim: linha com um giro | | 7 | FATO |
| Boitatá | sim: trilha | especialista de mapa | 8 | FATO |
| Curupira | sim: parede invisível | **pago**; nunca é do jogador no build publicado | 6 | FATO (PROGRESSAO §15; `STATUS.md:91` item 3) |
| Mula, Lobisomem, Mãe-de-Ouro | sim | fora do lançamento | 0 | FATO |

### 4.2 Redundâncias

- **Galafuz contra Iara [FATO]:** em rio limpo, a Iara faz `2P` e o Galafuz faz `P` em todo rio; o
  Galafuz só ganha no rio sujo. A auditoria de equipes deu 5 de 47 a ele (ANALISE_JOGABILIDADE §4.3). Com
  a mão fixa isso não incomoda: ele vira um "posicione em qualquer água". **[HIPÓTESE]** O jogador não
  vai perceber o Galafuz como personagem distinto. Validar com a pergunta 3 da R1, quando ele for o mais
  usado.
- **Linha ×3 (Caramelo, Batatão, Mula):** são complementares (empurra; gira na pedra; deixa fogo). Não é
  defeito. **[FATO]**, RULES 4.1, 4.4 e 4.12.
- **Contato (Lobisomem, Mãe-de-Ouro):** só no Cap. 3. A dupla é dominante numa equipe livre
  (ANALISE_JOGABILIDADE §1.6), mas com mão fixa não pesa.

### 4.3 Bronze, Prata, Ouro, Platina, Ultimate: o que significam no jogo

| Pergunta | Resposta | Evidência | Marca |
| --- | --- | --- | --- |
| A categoria muda alguma coisa no tabuleiro? | **Não.** "Só coleção e visual"; nunca muda Poder, dano, regra, estrela, dica ou desbloqueio | PROGRESSAO §22.2 | FATO |
| Os visuais da categoria existem? | **Ainda não.** Pose, golpe caprichado, voz e finalizador dependem do P47/P48 e da arte; a carta animada só é usada na prévia e nos testes, **nenhuma tela do jogo a mostra** | PROGRESSAO §22.2; busca por `guardian_card` (só `card_preview.gd`, `tools/shot_cards.gd`, testes); P48 `[ ]` (`STATUS.md:189`) | FATO |
| Como aparece hoje? | uma linha de texto `1★ Bronze` e o botão `Subir estrela (10)` na tela Guardiões | `guardians_screen.gd:149,203-211` | FATO |
| Ritmo | 10/30/80/200 fragmentos; Caramelo em Ultimate por volta do dia 96 | `economy.gd:16`; PROGRESSAO §22.9 | FATO |
| "Raridade" (Raro, Épico, Lendário) | só na tabela da RULES 3.2; não aparece na interface | busca em `scripts/` sem resultado | FATO |

### 4.4 O que é diferente na prática e o que é só visual

| Sistema | Efeito real no jogo | Marca |
| --- | --- | --- |
| **Desbloquear** guardião | **nenhum** em campanha, Treino ou Desafio: o bloqueado já joga emprestado em Poder 1 (PROGRESSAO §5) e o Desafio não lê o perfil (DESAFIO §2). Só libera Evoluir e Subir estrela | FATO |
| **Evoluir** (moedas → Nível → Poder) | só vale com a "Evolução" ligada, e aí a vitória vale **no máximo ★** (`game_screen.gd:32`; RULES 7.1). É um modo fácil com nome de progresso | FATO |
| **Subir estrela** (fragmentos → categoria) | só visual, e o visual ainda não existe | FATO |
| Moedas | Evoluir (efeito acima) e dica (60) | FATO (PROGRESSAO §1) |

**Três sentidos de "★" na mesma tela de jogo [FATO]:** a estrela da fase (★★★ na faixa e no resultado),
a estrela do guardião (`2★ Prata`, `guardians_screen.gd:149`) e o "Nv/Poder", que vive ao lado
(`:162-172`). **[HIPÓTESE]** O jogador mistura "subir estrela do Caramelo" com "fazer 3★". Validar com a
tarefa T7 (§8).

**Sensação de conquista [HIPÓTESE]:** hoje desbloquear é uma linha no fim do painel
(`game_screen.gd:2215-2218`), sem carta, sem som próprio e sem mudança no jogo. É difícil sentir
conquista. Validar: após a 1ª linha "desbloqueado!", perguntar o que a pessoa ganhou (T7).

---

## 5. Jogador novo (primeiros minutos)

### 5.1 O que ele vê [FATO]

1. Início com Jogar, Desafio do Dia, Modo Infinito (trancado até vencer A Mata), Guardiões,
   Configurações, Sobre e Sair, mais uma plaqueta **"Modo: Progressão"** (`home_screen.gd:73-96,176-177`).
   Não há tela de "como jogar" nem Ajuda: `about_screen.gd` só tem créditos, e a busca por "Ajuda" ou
   "Como jogar" em `scripts/` não acha nada.
2. Jogar → Capítulos (A Mata destacada; o Treino aparece no fim) → lista → c1-01 (`chapters_screen.gd:62-75,109-114`).
3. Na fase abre sozinho o balão do objetivo: `Dia · Recorde ☆☆☆ · Para 3★: vença com 1 guardião no
   Poder 1` mais a dica "O latido empurra todo mundo da linha. Alinhe os lenhadores!"
   (`game_screen.gd:812,820`; `c1-01.json:5`). **A regra de vitória (derrubar todos os invasores) não é
   dita**; a faixa fala de estrela, recorde, poder e período.
4. Embaixo: a mão, a fileira "Evolução: desligada" com a linha de Poder, e Limpar, Dica e RESOLVER
   (`game_screen.gd:325-352`).
5. Ao posicionar, a prévia "Sozinho, faria isto" mostra casas, setas e dano (`:1297-1302`), e a direção
   inicial já aponta para onde há mais invasores (`_best_dir`, `:1445-1459`). Isso ajuda bastante o
   primeiro acerto.

### 5.2 Primeira derrota

O painel "Faltou derrubar: X (N de vida)", o diagnóstico, o pisca-pisca, "Tentar de novo" com os
guardiões no lugar e "Ver passo a passo" (§1.3). **[FATO]** É bom para uma primeira derrota.

### 5.3 Depois de vencer

Estrelas caindo, moedas e fragmentos voando, e "Próxima fase" em destaque (`game_screen.gd:2096-2098`).
**[FATO]** Há recompensa inicial clara (30 moedas e 3 fragmentos por fase em 3★), mas o jogador ainda
não sabe para que servem (§4.4).

### 5.4 O que pode causar abandono nos primeiros minutos

| # | Risco | Evidência | Marca |
| --- | --- | --- | --- |
| 1 | Objetivo não dito; faixa com jargão (Recorde, Poder 1, 3★, Dia) | `game_screen.gd:812-820`; `goal_strip.gd:12-22` | FATO / HIPÓTESE (efeito) → R1: tempo até o 1º RESOLVER e intervenções |
| 2 | "Evolução: desligada" e Poder em toda fase; "Modo: Progressão" na Início | `game_screen.gd:641-649`; `home_screen.gd:176-177` | FATO / HIPÓTESE |
| 3 | **Gesto inconsistente:** tocar no guardião posicionado **gira** se ele é o selecionado e **devolve para a mão** se não é. Depois de posicionar, a seleção pula para o próximo guardião, então tocar logo em seguida no recém-posicionado o devolve | `game_screen.gd:1211-1225,1255-1260` | FATO (código) / HIPÓTESE (confusão) → R1: contar "voltou para a mão" sem querer na gravação |
| 4 | Turista e rio (c1-06) e Tratorzão (c1-12) estreiam em fase de combinação, sem aula | §3.2 | FATO / HIPÓTESE |
| 5 | Invasor sem explicação ao toque | §3.2 | FATO |
| 6 | Pico em c1-09 (fase 9, mão de 3, 1 em 32.496) com guardião pago | §1.6 | HIPÓTESE → telemetria `onde travou` |
| 7 | **Desafio do Dia aberto desde o 1º minuto:** 1 tentativa, sem "Tentar de novo", mão de 3 sorteada entre 9 guardiões (pode ter Boto, Cobra e Galafuz, ainda nunca vistos) | `main.gd:290-301` sem trava; DESAFIO §6–§7, §8.1 | FATO / HIPÓTESE (frustração) |
| 8 | **Desafio indisponível:** antes de 01/01/2027 diz "O Desafio do Dia começa em 01/01/2027."; depois de 31/03/2027 diz "Atualize o jogo." (só há 90 dias gerados) | `daily.gd:31-32`; `data/daily/2027.json` sem datas de abril em diante | FATO; **afeta a R1 se ela acontecer em dezembro** |
| 9 | Curupira "emprestado" na 7ª fase, com botão `Emprestado` desativado no build sem loja | `guardians_screen.gd:175-178,214-216` | FATO / HIPÓTESE (lê como isca de compra) |

---

## 6. Vontade de continuar

### 6.1 Avaliação por sistema

| Motivo | Hoje | Marca |
| --- | --- | --- |
| Jogar 5 fases seguidas | "Próxima" em 1 toque e resolução curta ajudam; picos (c1-09, c1-12, c1-19, c1-20) e mão fixa com Caramelo em quase toda fase podem cansar | FATO (fluxo) / HIPÓTESE (cansaço) |
| Voltar amanhã | o Desafio do Dia é o único gancho diário (sequência e compartilhar em texto); só tem 90 dias de dados e 1 tentativa | FATO |
| Desbloquear um guardião | não muda o jogo (§4.4) | FATO |
| Completar um capítulo | a troca não tem momento; não há chefe; o Infinito abre no fim da Mata | FATO |
| Rejogar por estrelas | impossível em 68 de 70 fases (§1.5) | FATO |
| Infinito | 300 fases geradas (200 no lançamento), energia por entrada (5 máx., +1 a cada 30 min; `energy.gd:8-13`; INFINITO §8) | FATO; o efeito da energia é HIPÓTESE |
| Diferenciar de outros puzzles | **forte**: folclore brasileiro com personagens próprios, resolução de um toque que vira um espetáculo em cadeia, empurrão + terreno ("joga no rio e a Iara afoga") | FATO (regras) / HIPÓTESE (atração) → teste de ficha da loja (fora deste documento) |
| Recomendar | o compartilhamento do Desafio existe, só em texto; sem dado | HIPÓTESE |

### 6.2 Poucas coisas, bem feitas (sem sistema novo por quantidade)

1. **Dar sentido à ★★★ com o que já existe.** A RULES 10.7 (Caramelo a mais, mão = `par` + 1) já
   produz "vencer é acessível, 3★ pede enxugar" (c2-15: 100 vitórias com a mão cheia contra 3 de tamanho
   `par`). Aplicar em fases de meio e fim de capítulo, de preferência nos picos (c1-09, c1-19, c2-09),
   também alivia a dificuldade para o casual sem afrouxar a ★★★. **Não** precisa de medalha nem de placar.
2. **Primeira hora limpa:** objetivo dito, invasor explicado, um gesto para girar e outro para tirar,
   menos chrome. Custo baixo e efeito direto na R1.
3. **Coleção com um eixo só, visível e celebrado:** a carta aparece quando o guardião é desbloqueado e
   a categoria aparece na carta. Nível, Poder e Evoluir saem da vitrine (ou viram "Ajuda de Poder"
   oferecida depois de várias derrotas). Hoje há dois recursos e duas barras para um efeito que o
   jogador não vê.
4. **Capítulo com começo e fim:** um cartão de abertura de capítulo (a arte já existe, em
   `chapter_art.gd`) e, depois da R2, um chefe por capítulo (CHEFES.md; a Draga dá ao Rio o clímax que
   falta).
5. **Desafio do Dia confiável:** dados para 12 meses, abrir só depois de a pessoa conhecer as regras e
   mostrar os cartões dos 3 guardiões antes da tentativa única.

**Não recomendo antes da R2:** missões, calendário de 7 dias, passe e loja (Fase L). Eles empurram para
voltar, mas não consertam o motivo de jogar; num puzzle que ainda não foi validado, só escondem o
problema. **[HIPÓTESE]**, mas é o risco mais caro de errar.

---

## 7. Priorização

Risco técnico: B baixo, M médio, A alto. "Arquivos" lista o que provavelmente muda; regra muda primeiro
na RULES ou PROGRESSAO (só o designer), depois testes, depois código.

| P | Problema | Evidência | Impacto | Solução recomendada | Arquivos / sistemas | Risco | Como testar | Marca |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| **P0** | Nenhuma pessoa jogou | `STATUS.md:123`; tabelas vazias em `TESTE_HUMANO.md` | todo o resto é palpite | rodar a R1 com o build atual **antes** de mais cartas, arte e Fase L | `docs/TESTE_HUMANO.md` | B | R1 | FATO |
| **P0** | Meta "Repete por vontade" inalcançável na R1 | §1.5; `TESTE_HUMANO.md:170` | a R1 mede errado e dá "falha" falsa | trocar a fonte por `após vencer ≥ 1` (RESOLVER numa fase já vencida; T3 da telemetria) ou marcar a meta como "não medida na R1" | `docs/TESTE_HUMANO.md` §7 | B | conferir a linha na exportação | FATO |
| **P0** | Desafio indisponível em dezembro de 2026 e depois de março de 2027 | `daily.gd:31-32`; `2027.json` | testador toca e recebe erro; no lançamento, o gancho diário some | avisar quem conduz a R1; gerar 12 meses antes da loja; processo de renovação | `data/daily/`, `tools/generate_daily.gd` | B | `daily --check` | FATO |
| **P0** | Cap. 1 carregado e com os maiores picos, mais 4 fases "soma" | §1.6, §3.1–3.2; `audit_resumo.txt:5,13` | 1ª impressão; abandono provável antes do Cap. 2 | usar a R1 para escolher: aula curta de Turista antes da c1-06 e de Tratorzão antes da c1-12 (do Treino); P35 em c1-12/15/17/20; tirar a mão de 3 da fase 9 | `data/levels/cap1_mata/*.json`, `data/hint_examples.json`, `docs/capitulos/cap1.md` | M (estrelas gravadas, sem-repetição do Infinito) | `validate` + `audit`; R1: funil c1-01→c1-10→c1-20, `onde travou` | FATO (dados) / HIPÓTESE (abandono) |
| **P1** | ★★★ automática; nenhum motivo para rejogar | §1.5 | perde o motor clássico de replay do puzzle mobile | aplicar a RULES 10.7 (Caramelo a mais) em ~6–10 fases de meio e fim; calibrar "fácil vencer, 3★ pensando" | `data/levels/*`, lista da 10.7.1b se mudar, `docs/RULES.md` só se a regra mudar | M (solucionador com mão 5 nunca medido; regra 10.3) | `audit`; telemetria `subiu` e `após vencer` na R2 | FATO |
| **P1** | Tela do novato com jargão, objetivo não dito, invasor sem explicação | §5.1, §5.4 | travas nos 2 primeiros minutos | faixa com "Derrube todos os invasores" nas primeiras fases; fileira de Evolução escondida enquanto ninguém tiver Poder ≥ 2; toque no invasor mostra 1 frase; "Modo: Progressão" para os Ajustes | `game_screen.gd`, `home_screen.gd`, `data/cartoes.json`, `docs/CARTOES.md` | B (testes de texto de interface) | R1: tempo até o 1º RESOLVER, intervenções | FATO / HIPÓTESE |
| **P1** | Tocar no guardião posicionado gira ou devolve, conforme a seleção | `game_screen.gd:1211-1225,1255-1260` | erro repetido em toda fase com 2 ou mais guardiões | toque no posicionado = sempre girar (direcional) ou mostrar o cartão; devolver = arrastar para fora ou botão Limpar | `game_screen.gd`, `docs/CARTOES.md`, `tests/test_navegacao.gd` | B | gravação da R1: devoluções sem querer | FATO / HIPÓTESE |
| **P1** | Coleção sem efeito; Evoluir rebaixa estrela; três "★"; carta não aparece | §4.3–4.4 | "progresso" vazio; confusão | lançamento com um eixo só (carta e categoria) e celebração do desbloqueio; Nível e Evoluir escondidos ou como "Ajuda de Poder"; P48 antes da loja | `docs/PROGRESSAO.md`, `guardians_screen.gd`, `game_screen.gd` | M | tarefa T7 | FATO / HIPÓTESE |
| **P1** | Desafio para novato: 1 tentativa, guardiões nunca vistos | `main.gd:290-301`; DESAFIO §2, §8.1 | frustração no dia 1 | abrir depois de vencer a c1-10 (ou A Mata) e mostrar os cartões da mão | `main.gd`, `docs/DESAFIO.md` | B | R1/R2: quem abre o Desafio e o resultado | FATO / HIPÓTESE |
| **P2** | Cap. 2: c2-05 ≈ c2-06; Caramelo + Iara em 5 de 7; c2-04 sem escolha; pico em c2-09 | §1.6–1.7 | monotonia; pico no meio | dar à c2-06 outra ideia de rio sujo (ex.: Cobra puxa o Garimpeiro); 1 casa errada na c2-04 se a regra deixar; observar a c2-09 | `data/levels/cap2_rio/*.json` | M | `audit`; R2 sessão 2 | FATO |
| **P2** | Troca de capítulo sem momento; nenhum chefe | `capitulos.json`; `game_screen.gd:2152-2159`; `STATUS.md:157` | fim de capítulo não recompensa | cartão de capítulo na 1ª abertura; chefes depois da R2 | `game_screen.gd`, `chapter_art.gd`, `docs/CHEFES.md` | B (cartão) / A (chefe) | tarefa T3 | FATO |
| **P2** | "Combo: N golpes" e som `combo` contam qualquer dano | `state.gd:142`; `game_screen.gd:1697,2061` | contradiz o "Cadeia!"; ruído | contar cadeias (`EventFx.chain_indices`) ou tirar a linha; o texto do Desafio depende disso | `game_screen.gd`, `docs/DESAFIO.md` §3.4, `daily.gd` | M (compartilhamento e testes do Desafio) | testes de texto | FATO |
| **P2** | Curupira pago estreia na fase 7, está em 6 de 40 fases e nunca pode ser do jogador no build sem loja | PROGRESSAO §15; `STATUS.md:91` | lê como isca; contador de fragmentos inútil | não mostrar "Fragmentos" e "Emprestado" desativado sem loja; ou adiar a estreia para depois da c1-10 | `guardians_screen.gd`, cap1 | B | entrevista T7 | FATO / HIPÓTESE |
| **P2** | Texto de teste no build final ("Fim dos capítulos disponíveis. Obrigado por testar!") | `game_screen.gd:2069-2070` | quebra a imersão no fim da c2-20 | trocar por um fechamento de campanha e um convite para o Infinito ou o Desafio | `game_screen.gd`, `docs/CARTOES.md` | B | captura | FATO |
| **P3** | Galafuz sem decisão de posição; Boto em só 4 fases | RULES 4.8; `audit` | personagem apagado | não mudar regra antes do "Monte a equipe" (PLANO_EVOLUCAO A7) | — | — | pergunta 3 da R1/R2 | FATO / HIPÓTESE |
| **P3** | Energia no Infinito | `energy.gd`; INFINITO §8 | pequeno (gasta por entrada, não por fase) | decidir no OK-P55; o PLANO_PRODUTO §3 recomenda tirar | `docs/PROGRESSAO.md` §19 | B | R3 | HIPÓTESE |
| **P3** | Faixa "Dia" em toda fase do lançamento, que não tem noite | RULES 6.6; lançamento sem Lobisomem (DESAFIO §8.3) | ruído visual | esconder o período quando a fase não tem Lobisomem | `docs/RULES.md` §6.6, `game_screen.gd` | B | captura | FATO |
| **P3** | O capítulo mais estratégico (Cap. 3) fica fora do lançamento | §1.6; PROGRESSAO §18 | o lançamento termina no conteúdo menos forte | decidir depois da R2 (como atualização ou no lançamento) | `project.godot` (`launch_chapters`) | B | R2 + R3 | HIPÓTESE |

---

## 8. Plano de teste humano (complemento da R1 e da R2)

O roteiro de `docs/TESTE_HUMANO.md` (8 pessoas, 2 rodadas, "É um jogo. Joga aí.", 5 perguntas fixas,
telemetria P27) continua valendo e **não é repetido aqui**. Abaixo vai só o que falta. Como o §4 de lá
diz "nada além delas", tudo o que é novo entra **depois** das perguntas fixas ou numa rodada à parte,
com aprovação do Marco.

### 8.1 Antes da R1 (ajustes no protocolo, sem tocar no jogo)

1. **Trocar a medida "Repete por vontade"** (P0 acima): usar `após vencer` da linha `fase …` (RESOLVER
   numa fase já vencida) e `tentar de novo` depois de derrota sem dica. `repetiu por estrelas` fica só
   como informação.
2. **Desafio do Dia:** se a sessão for antes de 01/01/2027, quem conduz anota "Desafio indisponível"
   quando a pessoa tocar nele; isso não é intervenção nem trava.
3. **Anotar na gravação** (sem perguntar nada): cada "voltou para a mão" sem intenção (§5.4 item 3),
   cada toque em invasor, cada toque na fileira "Evolução".

### 8.2 Bloco de tarefas (10 min, depois das 5 perguntas fixas; R2 ou pessoas extras)

| # | Tarefa (fala exata de quem conduz) | Sucesso | Mede |
| --- | --- | --- | --- |
| T1 | "Volte para a tela de escolher fase. Qual fase você jogaria agora?" | aponta a próxima liberada em ≤ 20 s | entender o mapa |
| T2 | (na Início) "Continue de onde parou." | chega à fase certa; anotar o número de toques | achar a próxima fase |
| T3 | Perfil pronto com a c1-19 vencida; a pessoa joga a c1-20 e segue. Depois: "Mudou alguma coisa?" | cita capítulo, rio ou lugar novo **sem** ser induzida | perceber a troca de capítulo |
| T4 | Mostrar uma captura parada (Caramelo mirando um Grileiro para o rio, Iara posicionada): "O que vai acontecer quando apertar RESOLVER?" | prevê empurrão, rio e afogamento | entender a mecânica (prever, não só lembrar) |
| T5 | "Qual foi a jogada mais legal que você fez? Por quê?" | anotar a fase; conferir no `audit` se tem cadeia (empurrão muda = sim) | satisfação com cadeias |
| T6 | Ler a lista das fases jogadas (da telemetria): "Fácil, na medida ou difícil?" | anotar por fase | percepção × dados (derrotas, segundos) |
| T7 | "Abra Guardiões. O que você ganha subindo a estrela do Caramelo? E com Evoluir?" e "De 1 a 5, quanto quer desbloquear o próximo guardião?" | explica que a estrela é visual e que Evoluir dá Poder e tira estrela; nota | interesse e entendimento da coleção |
| T8 | "Se estivesse no seu celular, você abriria amanhã? Por quê?" | resposta aberta literal | intenção declarada (fraca; nunca usar sozinha) |
| T9 | Fechamento: **SUS** (10 itens, versão em português) e uma pergunta aberta: "O que você mudaria primeiro?" | SUS ≥ 68 como referência | usabilidade geral |

### 8.3 Voltar no dia seguinte (o que só jogador real mede)

Proposta de rodada **R1b "em casa"**, opcional e paralela à R2: 6 a 8 pessoas novas (que não estejam na
R1 nem na R2) instalam o APK de teste e jogam **sem lembrete** por 7 dias. A telemetria já grava a data
de cada sessão (`sessão i: AAAA-MM-DD`, TESTE_HUMANO T7). Quem conduz recolhe a exportação no 2º e no
8º dia. Sem rede, sem dado pessoal; com amostra pequena, só serve de sinal.

| Indicador | Fonte | Só jogador real mede? | Referência (para discutir, não meta) |
| --- | --- | --- | --- |
| D1 (abriu no dia seguinte) | datas das sessões | **sim** | puzzle mobile costuma mirar ≥ 35–40 % |
| D7 | datas das sessões | **sim** | ≥ 10–15 % |
| Sessões por dia e duração | sessões + `segundos` | **sim** | — |
| Fases por sessão | `fase …` com tentativas por sessão | **sim** | — |
| Abandono por fase (funil) | última fase com tentativas e sem vitória ao fim da sessão; `onde travou` | **sim** | nenhuma fase com abandono em 2+ pessoas |
| Derrotas e dicas por fase | telemetria | **sim** | picos esperados em c1-09, c1-12, c1-19, c1-20, c2-09 (§1.7): confirmar ou descartar |
| % de resoluções puladas | `pular animação` | **sim** | ≥ 30 % = encurtar animação |
| Volta a fase vencida | `após vencer` | **sim** | — |
| Desafio: abriu, venceu, sequência | perfil e telemetria (id = data) | **sim** | — |
| SUS e pergunta aberta | formulário | **sim** | SUS ≥ 68 |
| Soluções, chute, soma, gulosa | `audit`/`validate` | **não** (o solucionador mede) | só explicam o que os jogadores mostrarem |

**Importante:** D1 e D7 confiáveis só no teste fechado da Google Play (R3, 12+ pessoas por 14 dias),
e mesmo assim exigem decidir se haverá analytics ou só a exportação manual (PLANO_PRODUTO §6, item 4).
A R1, a R2 e a R1b dão direção, não números de retenção.

### 8.4 Como decidir depois

- Problema visto em 2+ pessoas = real; em 1 = hipótese (regra do roteiro).
- Para cada fase com trava ou abandono: colocar ao lado a linha do `audit.csv` (soma, chute, empurrão)
  e a percepção da T6. Se a fase é "soma" **e** trava, ela entra primeiro no P35.
- Se a T7 mostrar que ninguém entende Evoluir e estrela, simplificar a coleção (P1) **antes** do P48.
- Se a T3 falhar em 3+ pessoas, o cartão de capítulo sobe para P1.
