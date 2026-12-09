# Análise de jogabilidade — Caramelo e os Lendários

2026-12-08 · `designer-regras` · **Proposta para aprovação do Marco. Nada aqui é regra.**
`docs/RULES.md` (v1.11), as fases, o código e a economia continuam como estão até a aprovação.

Base: RULES v1.11, PROGRESSAO, CHEFES (P21, não aprovado), TESTE_HUMANO, os JSON das fases e a
auditoria com o solucionador em `reports/auditoria/` (`metricas.csv`, `equipes_por_fase.csv`,
`fases_fracas.txt`, `resumo_*.txt`, `quase_iguais.json`).

Marcas usadas no texto: **[EXISTE]** = implementado e testado hoje · **[PROPOSTA]** = só ideia,
ainda não decidida · **[MUDANÇA DE REGRA]** = proposta que mudaria comportamento já testado.

---

## 0. Resumo em dez linhas

1. O jogo é um **puzzle de uma jogada só**: a fase entrega a mão (fixa), o jogador escolhe só
   **casa e direção**, aperta RESOLVER e assiste. A ordem de ação é fixa por guardião (RULES 3.2)
   e os invasores não agem. Não existe escolha de equipe em nenhuma das 70 fases (mão = `par` em todas).
2. As identidades que você pediu para Caramelo, Saci e Iara **já existem nas regras**
   (empurrão com Bateu, X do Saci, Iara que afoga). O que falta é a escolha entre elas e a apresentação.
3. O Caramelo já é o centro do sistema: está em 40 das 70 fases e o empurrão é **necessário em
   36 delas**. Curupira, Mula, Boitatá, Iara e Galafuz rendem mais quando ele empurra.
4. Problema principal das fases: **cada fase tem um truque só**, e em **16 das 53** fases com 2 ou mais
   guardiões cada um faz a sua parte sem depender do outro: a soma dos danos de cada um, agindo sozinho,
   já basta. Nove delas estão no Capítulo 2.
5. O **Capítulo 2 é o mais fraco** (em média é o mais fácil de acertar no chute, e 9 das 16 fases "de soma" são dele). Mesmo assim, ele é o
   último capítulo do build de lançamento. O Capítulo 3 é o melhor e ficou fora do lançamento.
6. O Protótipo repete o Capítulo 1: quatro pares de fases com a mesma mão e os mesmos invasores.
7. Com equipe livre não existe equipe que resolve tudo, mas **Caramelo + Lobisomem + Mãe-de-Ouro
   resolve 16 das 21** fases de mão 3. Por isso **escolha livre não é recomendada**. A recomendação é um
   **banco oferecido pela fase** (Caramelo fixo + escolher 1 ou 2 de 3 ou 4).
8. Mais fortes: Mãe-de-Ouro e Lobisomem (à noite). Com mais risco de serem ignorados: Galafuz, Boto e
   Curupira (o Curupira é o pago).
9. Chefes: só existe a proposta (CHEFES.md). Draga e Coronel são bons. O Rei repete o padrão fraco de
   "somar golpes" e precisa de ajuste.
10. Nenhuma pessoa jogou ainda (TESTE_HUMANO vazio, P27 de telemetria não feito). **Isso continua sendo o
    maior risco do projeto**, e vem antes de qualquer mecânica nova.

---

## 1. Evidência e limites

| Métrica (auditoria) | O que mede | O que **não** mede |
| --- | --- | --- |
| Soluções em Poder 1 | quantas respostas existem | se acertar é bom |
| Chute (`1 em N`) | chance de vencer posicionando ao acaso (sem repetir) | tentativa e erro guiada |
| **Soma solo basta** | cada guardião sozinho (com o Bateu do próprio empurrão) já tira a vida somada: não há combo **entre** guardiões | se o jogador percebe isso |
| Gulosa vence | colocar cada guardião, na ordem da mão, onde ele causa mais dano já vence | um jogador real |
| Equipes alternativas | `Caramelo + (par−1)` dos outros 11 guardiões, todos liberados | a ordem real de desbloqueio |
| Empurrão necessário | a solução perde se o latido não empurrar | — |

Limite importante: a auditoria de equipes considera **todos os 11 guardiões liberados**. Na campanha
real, Lobisomem e Mãe-de-Ouro só são desbloqueados ao vencer o Cap. 3, e não existem no build de
lançamento (PROGRESSAO §18). Com o elenco do lançamento, a dupla dominante muda (ver §6).

---

## 2. A. Diagnóstico atual

### 2.1 O que o jogo é hoje [EXISTE]

- Grid 6×6, um guardião por linha e por coluna, uma resolução determinística (fase 0 → ações na
  ordem global → fim). Guardiões não levam dano e invasores não agem nem se movem sozinhos
  (só deslizam, quando empurrados ou puxados).
- 12 guardiões de campanha + ET (temporada) · 7 invasores · 4 terrenos + período (dia/noite).
- 70 fases (18 tutoriais). Mão = `par` em todas: **usar todos é opcional na regra (2.4), mas na
  prática todos são necessários** (regra de qualidade 10.2).
- Estrelas: ★ vencer, ★★ Poder 1, ★★★ Poder 1 e ≤ `par`. Evoluir funciona como "modo fácil": dá
  mais soluções, mas limita a ★.

### 2.2 Pontos fortes

| Ponto | Por que vale |
| --- | --- |
| Regras exatas e determinísticas, solucionador, validador e gate | dá para medir e corrigir fase com número, coisa rara em jogo independente |
| Sistema de **movimento + terreno** | empurrão, rio, Bateu, pegada, fogo e trilha conversam entre si; é daí que vem o "momento esperto" |
| Ordem fixa mostrada como 1-2-3 | dá para ler no celular; o jogador não precisa programar uma sequência |
| Fases do Cap. 3 e as finais com mão 4 | `gulosa 0%`, interação obrigatória (ex.: c3-08, c3-20, c1-19, c2-13) |
| Garantia sem dinheiro | 3★ em Poder 1 em todas as fases (10.1 e 10.6); Curupira pago é só emprestado |
| Tentar de novo mantém os guardiões, tem velocidade 2× e pular | errar sai barato |

### 2.3 Problemas reais

| # | Problema | Evidência |
| --- | --- | --- |
| P1 | **Não há escolha de equipe.** O jogador escolhe onde, nunca quem. | mão = `par` nas 70 |
| P2 | **Um truque por fase; em várias, nem isso**: cada guardião faz a sua parte sem depender do outro. | "soma solo basta" em 16/53; gulosa vence 18/53 |
| P3 | **Curva com vale no Cap. 2.** O Cap. 2 é mais fácil que o Cap. 1. | chute médio: Cap.1 0,04 % · **Cap.2 1,02 %** · Cap.3 0,32 %; 9 das 16 fases "de soma" no Cap. 2 |
| P4 | **O lançamento termina no capítulo mais fraco** e esconde o melhor. | `launch_chapters` = caps. 0–2 |
| P5 | **Protótipo duplicado.** | mesma mão e invasores: p01/c1-01, p02/c1-02, p05/c1-05, p06/c2-01; c1-05 é **mais fácil** que p05, que vem antes |
| P6 | **Finais de capítulo sem clímax.** | p10 e c1-20 são "soma"; c2-20 tem só 48 posicionamentos (vence no chute em 1 de 24) |
| P7 | **Nomes e dicas prometem o que a fase não pede.** | c1-17 "Trio em ordem", p10 "Lembre a ordem: 1, 2, 3": a ordem não importa (soma solo em 100 % das soluções) |
| P8 | **Sobreposição de função** (água ×3, contato ×3) | ver §4.5 |
| P9 | **Derrota pouco explicada**: o resultado diz "Sobrou K invasor(es)", não **por quê**. | game_screen; não conferido em aparelho |
| P10 | **Ninguém jogou.** Diversão não está medida. | TESTE_HUMANO vazio, P27 aberto |

### 2.4 Suas ideias que já existem (não refazer)

| Pedido | Já está em |
| --- | --- |
| Caramelo empurra, joga contra pedra ou contra outro invasor | 4.1 + 3.4: empurrão, **Bateu** contra pedra, borda, guardião, invasor ou drone |
| Deslocamento em cadeia | empurrar para rio (Iara/Galafuz), trilha (Boitatá), fogo (Mula), pegada (Curupira), perto do Lobisomem ou da Mãe |
| Saci em X | 4.2: quatro diagonais, até 2 casas |
| Iara de água, limitada sem rio | 4.6 (só fica no rio; afoga só em rio limpo) |
| Mover inimigos na água | Cobra (4.9: puxa da margem para o rio) |
| Inimigo que protege / fortalece | Influencer (escudo nos vizinhos) |
| Inimigo que só cai de um jeito | Drone (só Saci e Batatão) e Tratorzão (não se move) |
| Terreno muda habilidade | rio limpo/sujo, trilha, pedra (ricochete), noite |
| Recompensa por eficiência | ★★★ com ≤ `par`; ouro da Mãe-de-Ouro |

### 2.5 Onde o pedido não fecha, e a alternativa

| Pedido | Problema | Alternativa |
| --- | --- | --- |
| "Não obrigar a usar um personagem" (texto 1) × "Caramelo obrigatório" (texto 2) | contradição direta | Caramelo **sempre na equipe**, mas necessário **por desenho da fase** e não por regra (§5) |
| "Definir a ordem das ações" | a ordem é fixa por guardião; mudar isso multiplica a busca por até 4! = 24, invalida todas as fases e piora a leitura | manter fixa. A decisão de ordem já existe como **qual guardião faz o quê** (ex.: quem derruba o Influencer antes de o escudo segurar o golpe no Tratorzão) |
| "Inimigos que se movimentam" | não existem turnos; um invasor que anda sozinho exige rodadas | movimento **previsível na fase 0** ou reação ao ser atingido (só para chefe, §8) |
| "Preservar determinado guardião" | guardiões nunca levam dano | "guardião como parede": ele corta latido e bola e causa Bateu (já existe) |
| "Caramelo é o único que desloca" | Cobra (puxão) e ET (abdução) também deslocam | o Caramelo fica como o único que **empurra na terra com Bateu**; a Cobra só desloca **para dentro do rio** (é da classe Água); o ET é de temporada |
| "Habilidades de uso limitado / consumíveis" | item que muda regra quebra a garantia do solucionador (toda fase vencível em Poder 1) | recursos só de **informação** (dica, dica de equipe), nunca de poder |
| "Múltiplas condições de vitória" | hoje a vitória é "nenhum invasor vivo"; outra condição pede regra e validador novos | adiar; o objetivo extra vira **estrela ou medalha** (ex.: "venceu sem Bateu"), não condição |

---

## 3. Auditoria das 70 fases

### 3.1 Por capítulo

| Cap. | Fases | Soluções (mediana) | Chute médio | Fases "soma" (mão ≥ 2, não tutorial) | Observação |
| --- | --- | --- | --- | --- | --- |
| 0 Protótipo | 10 | 1 | 0,52 % | p08, p10 | repete o Cap. 1 |
| 1 Mata | 20 | 3,5 | 0,04 % | c1-12, c1-15, c1-17, c1-20 | molde do "trator = 3 golpes" duas vezes |
| 2 Rio | 20 | 2 | **1,02 %** | 9 (c2-03, 05, 07, 08, 09, 10, 11, 12, 18) | vale da curva |
| 3 Interior | 20 | 2 | 0,32 % | c3-03 | o mais estratégico |

Fases com decisão real (sem soma, gulosa ≈ 0 %, chute < 0,2 %): p09, c1-14, c1-16, c1-18, c1-19,
c2-13, c3-07, c3-08, c3-20 (c2-20 e c3-19 também, exceto pelo chute: 1 em 24 e 1 em 184). Elas mostram que o sistema **consegue** dar
profundidade.

Guardiões nas mãos (70 fases): Caramelo 40 · Saci 26 · Iara 19 · Lobisomem 11 · Boitatá 9 ·
Cobra 9 · Batatão 8 · Galafuz 8 · Mula 8 · Curupira 7 · Mãe-de-Ouro 6 · **Boto 5**.

### 3.2 As 10 fases que mais precisam de atenção

Conferi os JSON. A ordem não segue a pontuação de `fases_fracas.txt` (ver 3.3).

| # | Fase | Problema | Justificativa (conferida no JSON) | Proposta |
| --- | --- | --- | --- | --- |
| 1 | **c2-05** Água barrenta (Galafuz, Iara) | é sorteio, não puzzle | só **4 posicionamentos** possíveis (dois aquáticos, pouco rio); vence no chute em 1 de 4; 1 solução, soma solo | refazer com mais rio e um terrestre (Caramelo empurrando o Garimpeiro) |
| 2 | **c2-10** Baile na beira (Boto, Iara) | a Iara resolve 3 de 5 em qualquer casa de rio | Turista (1,1), Lenhador (3,2) e Grileiro (4,2) estão no rio limpo; o Boto só fecha o resto; gulosa 100 %; **nenhuma equipe com Caramelo resolve** | refazer do zero; candidata a fase com banco |
| 3 | **c2-03** Roda na lagoa (Saci, Iara) | duas tarefas independentes | Iara afoga os dois Grileiros da coluna 5 em qualquer rio; o Saci em (4,1) pega (3,0) e (5,0); gulosa 100 % | trocar por "empurra para a lagoa" (Caramelo + Iara) com rio sujo parcial |
| 4 | **c2-09** Chega mais perto (Boto, Batatão) | aglomerado óbvio | 4 invasores em (2,0)-(2,2)-(3,1): Boto e bola na coluna 2; 4 soluções, gulosa 100 % | um invasor isca mais perto do Boto, para errar o alvo ser a armadilha |
| 5 | **c2-18** Boto, brasa e Cobra | dica promete combo que não existe | "na mesma jogada", mas soma solo em 3/3; Poder 2 dá **52 vitórias contra 3** (17×, perto do teto 20) | exigir o puxão (Cobra traz alguém para o encanto) ou baixar a margem |
| 6 | **c3-03** Sol de rachar (Saci, Lobisomem) | o "dia" só enfraquece, sem decisão | Saci em (2,5) pega os três, Lobisomem em (3,3) completa; gulosa 100 %; sem equipe com Caramelo | virar "traga para perto" (Caramelo + Lobisomem de dia, com Bateu) |
| 7 | **p10** A mata em festa | final do Protótipo sem clímax; dica falsa | "Lembre a ordem: 1, 2, 3", mas soma solo 2/2; mapa com 1 casa de rio | refazer com uma cadeia de verdade (empurra → rio → afoga) ou cortar o Protótipo (§12) |
| 8 | **c1-17** Trio em ordem | o nome promete ordem | soma solo 3/3; Poder 2 dá 34 contra 3 | refazer exigindo empurrão para dentro da bola com ricochete, ou renomear |
| 9 | **c1-12** Trator não sai (e c1-15, mesmo molde) | "trator = 3 golpes somados", duas vezes no Cap. 1 | c1-12: 5/5 soma, gulosa vence; c1-15: 3/3 soma | manter **uma** como lição de soma; transformar a outra em "empurre o vizinho contra o trator" (Bateu) |
| 10 | **c1-05** Empurra e roda | duplicata mais fácil que a original | mesma mão e invasores de p05; c1-05 gulosa 100 %, p05 3 % | trocar o arranjo (Bateu em invasor para o Saci fechar) |

Também precisam de atenção: **c2-20** (final do lançamento, chute 1 em 24), **c2-11** e **c2-07**
(soma), **c2-12** (soma, 1 solução), **c2-17** e **c3-16** (nenhuma equipe com Caramelo).

### 3.3 Onde discordo da pontuação

- **c1-02 e c1-03** lideram a pontuação (9,0) só porque têm 1 guardião: nelas, "soma solo" e
  "gulosa vence" são automáticos. No começo do Cap. 1 isso é correto. O único problema real é que c1-02 repete p02.
- **c3-16** pontua por chute (1 em 40), mas exige interação: o problema dela é outro (não cabe o
  Caramelo), não a qualidade.
- Tutoriais com chute alto (c2-04 vence no chute **sempre**, c2-01, c2-14, p06) são aceitáveis como
  tutorial. Mas c2-04 não ensina nada se qualquer casa vence: precisa de ao menos uma casa errada.

---

## 4. Guardiões

### 4.1 C. Matriz de habilidades

| Guardião | Classe proposta | Habilidade atual [EXISTE] | Função estratégica | Terreno favorável | Limitações | Possível melhoria [PROPOSTA] |
| --- | --- | --- | --- | --- | --- | --- |
| **Caramelo** (2) | Impacto | latido em linha: `P` e empurra 1 casa, do mais longe ao mais perto | prepara tudo: Bateu, rio, trilha, fogo, pegada, contato | pedra, rio, trilha, fogo | Tratorzão e drone não saem do lugar; 1 casa; linha reta | sem mudar a regra: **prévia com a seta de destino** de cada empurrado |
| Saci (6) | Padrão | X de 2 casas, `P`, acerta drone | grupos em diagonal; antidrone | mapa aberto | pedra corta o raio | nenhuma; é claro e forte sem exagero |
| Batatão (7) | Padrão | bola em linha, gira na 1ª pedra, `P`, acerta drone | alvo distante, "tiro em L" | pedras | gira só no sentido horário; guardião para a bola | animar o caminho (já é a prévia) |
| Mula (1) | Padrão + armadilha | linha `P` sem empurrar + fogo em mata/trilha | fere e prepara o Queimou do empurrão | linhas longas | o fogo só vale se alguém se mover | nenhuma; é a "parceira do Caramelo" |
| Lobisomem (11) | Contato | 8 vizinhas: `P` de dia, `3P` à noite | limpa em volta; recebe quem foi empurrado | noite | só contato; fraco de dia | nenhuma; vigiar à noite |
| Boto (5) | Contato / manipulação | encanta o terrestre mais perto (≤ 3); golpe `P` nos 4 vizinhos dele | usa o grupo contra si | grupos colados | o alvo automático é **difícil de prever** | **marcar na prévia quem será o encantado** (só interface) |
| Mãe-de-Ouro (12) | Finalizadora | 5×5: acerta quem tem vida ≤ `P` | fecha o que os outros feriram; ouro | qualquer | nunca derruba quem tem vida > `P` | não enfraquecer; controlar nos bancos |
| Iara (10) | Água | rio limpo `2P`; colada (e rio sujo) `P` | afoga quem foi empurrado ou puxado | rio limpo | rio sujo, drone, diagonal | nenhuma |
| Galafuz (9) | Água | `P` em todo invasor em qualquer rio | dano global no rio | vários rios; rio sujo | em rio limpo é uma Iara pior | [MUDANÇA DE REGRA] `2P` em rio **sujo**: Iara forte na água limpa, Galafuz na lama (afeta 8 fases) |
| Cobra (3) | Água / controle | puxa da margem para o rio e aperta `P` na região | leva para a água; prepara Iara e Galafuz | rio grande com margem | não puxa Tratorzão nem drone | nenhuma |
| Boitatá (8) | Mapa | trilha ligada à brasa: `2P` | dano alto onde o mapa deixa | trilha | sem trilha não faz nada | mais trilha nos caps. 2 e 3 (hoje 9 mãos) |
| Curupira (P) | Mapa / armadilha | até 3 pegadas: quem entra leva Tonto e não entra | parede invisível contra o movimento | corredores | sem dano; depende de empurrão ou deslize | **não fortalecer** (é pago, §6.4) |
| ET (4, temporada) | Controle | abduz o mais perto e solta no alvo | — | — | fora da campanha | não mexer |

### 4.2 B. Classes (conceituais, para balancear e desenhar fases)

| Classe | Guardiões | Papel | Relação com o terreno |
| --- | --- | --- | --- |
| **Impacto** | Caramelo (exclusivo) | muda **onde** o invasor está; causa Bateu | quanto mais terreno reage a movimento, mais forte |
| **Padrão** | Saci, Batatão, Mula | forma fixa no grid (X, L, linha) | a pedra corta (Saci) ou desvia (Batatão) |
| **Contato** | Lobisomem, Boto, Mãe-de-Ouro | acertam em volta de uma casa | recebem quem o Impacto trouxe |
| **Água** | Iara, Galafuz, Cobra | rio e margem | rio limpo/sujo decide quem rende |
| **Mapa** | Boitatá, Curupira | dependem do desenho (trilha, corredor) | inúteis no mapa errado, decisivos no certo |

"Suporte" e "Estratégia" (fortalecer aliados, mudar a ordem): **nenhum guardião atual é assim, e não
recomendo criar agora**. Buff entre guardiões complica a leitura no celular e os contratos do solucionador.

### 4.3 Mais fortes, mais fracos e com risco de serem ignorados

Fases que um guardião resolve junto com o Caramelo, entre 47 (auditoria de equipes):

| Mais fortes | Cobertura | Por quê |
| --- | --- | --- |
| Mãe-de-Ouro | 33/47 | área de 24 casas; derruba todo Lenhador e todo ferido |
| Lobisomem | 31/47 | à noite, `3P` em 8 casas derruba qualquer invasor comum |
| Saci | 27/47 | X amplo + antidrone |

| Mais fracos / risco de ignorado | Cobertura | Por quê | É grave? |
| --- | --- | --- | --- |
| **Galafuz** | 5/47 | em rio limpo a Iara faz o dobro | **sim**: falta identidade |
| **Boto** | 5/47 (e só 5 mãos) | regra do alvo difícil de antecipar | **sim**: problema de leitura |
| Curupira | 7/47 | só vale com movimento | médio; e é o pago |
| Boitatá | 6/47 | depende de trilha | **não**: especialista de mapa, é esperado |
| Cobra | 11/47 | precisa de rio com margem | baixo |

Com a mão fixa de hoje, força e fraqueza **não importam para o jogador** (ele usa o que recebe).
Elas passam a importar no momento em que houver escolha. Por isso a matriz acima deve ser revista antes do banco (§6).

### 4.4 Sobreposições

- **Água ×3**: Galafuz é a sobreposição real (é um subconjunto da Iara em rio limpo). Iara e Cobra se
  complementam (puxa, depois afoga).
- **Contato ×3**: Lobisomem e Mãe-de-Ouro aparecem juntos como equipe dominante; o Boto é diferente,
  mas a regra dele é opaca.
- **Linha**: a Mula usa a geometria do latido, sem empurrar. Não é cópia porque o fogo só existe
  para quem é empurrado (é complemento do Caramelo, o que é bom para a diretriz do texto 2).

---

## 5. Caramelo como personagem central (texto 2)

### 5.1 Situação [EXISTE]

- Está em 40/70 mãos; em **36** o empurrão é necessário em **todas** as soluções. Ele só fica
  dispensável em p01, p08, c1-01 e c1-12 (e na p05 a fase também vence sem empurrão).
- Sete guardiões rendem mais com o empurrão dele: Iara e Galafuz (rio), Boitatá (trilha), Mula (fogo), Curupira
  (pegada) e Lobisomem e Mãe-de-Ouro (contato). **A diretriz já está nas regras; falta nas fases.**
- Com equipe livre, nenhuma equipe sem ele foi testada. Com ele, 40 das 47 fases têm solução.

### 5.2 Como tornar obrigatório (opções)

| Opção | Como | Custo | Risco |
| --- | --- | --- | --- |
| O1. **Sempre na equipe, necessário por desenho** (recomendada) | ele está sempre na mão; posicionar continua opcional (2.4); o validador exige que **toda solução em Poder 1 o use** nas fases não-tutorial | regra de qualidade nova (10.x), revisão das fases sem ele | baixo; não muda resolução nem goldens |
| O2. Obrigatório em campo por regra | RULES 2.x: RESOLVER só com o Caramelo posicionado | interface + validador + solucionador filtram | impede tutoriais de outros guardiões; é a "restrição artificial" do texto 1 |
| O3. Só nas fases com banco | Caramelo fixo, escolha nos demais | junto com §6 | não resolve as fases sem banco |

Recomendo **O1 + O3**: em todo banco ele é fixo, e em toda fase não-tutorial o validador mede se ele foi decisivo.

### 5.3 As 30 fases sem Caramelo

| Grupo | Fases | Tratamento [PROPOSTA] |
| --- | --- | --- |
| Tutorial solo de outro guardião (11) | p04, p06, c1-04, c1-10, c1-13, c2-01, c2-04, c2-14, c3-01, c3-05, c3-09 | **exceção documentada** ("Treino do Saci" etc.); o Caramelo aparece só na arte, torcendo |
| Tutorial em dupla (2) | c2-08, c3-12 | c2-08: trocar o Saci pelo Caramelo (7 equipes com ele vencem); c3-12: refazer |
| Já vencem com o Caramelo no lugar de um (8) | c2-03, c2-05, c2-09, c2-15, c2-18, c3-04, c3-11, c3-17 | trocar a mão e revalidar (o número de soluções muda); c2-03, c2-05, c2-09 e c2-18 já estão na lista de fracas, então dá para resolver os dois problemas de uma vez |
| Nenhuma equipe com Caramelo vence (6) | c2-10, c2-17, c3-03, c3-13, c3-14, c3-16 | redesenhar (mapa e invasores) |
| Não auditadas (mão 4) (3) | c2-20, c3-19, c3-20 | rodar a auditoria de equipes de mão 4 antes de decidir |

Trabalho real: cerca de **19 fases** (8 + 6 + 2 + 3), quase todas no Cap. 2 e no Cap. 3.

### 5.4 Critérios de validação

1. Nas fases não-tutorial: o Caramelo está em **todas** as soluções em Poder 1 de ≥ 90 % delas.
2. O empurrão é necessário (auditoria `act_caramelo_nopush`) em ≥ 75 %.
3. "Não é tão forte": em nenhuma fase o Caramelo **sozinho** vence com `par` ≥ 2 (hoje vale, pela 10.2).
4. "Não é fraco": não abaixar o dano dele. A força do Caramelo vem do terreno, não de números.

### 5.5 Ideias de evolução do empurrão (avaliação)

| Ideia | Veredito |
| --- | --- |
| Colisão: o invasor atingido pelo empurrado também leva 1 | [MUDANÇA DE REGRA] afeta as 21 fases com Bateu; muda goldens. **Não agora**; reavaliar só para chefe |
| Empurrão em cadeia (efeito "pêndulo") | muda a geometria do latido e todas as fases; **não** |
| Empurrão de 2 casas em Poder 2 | transforma o Poder em vantagem de regra; **não** (fere a 3★ sem gastar) |
| Interagir com o cenário | já existe (pedra = Bateu, rio, trilha, fogo). Falta **mostrar**: seta do destino e "Bateu!" com pausa de impacto (§10) |

---

## 6. Escolha de equipe

### 6.1 Comparação

| | A. Mão fixa (hoje) | **B. Banco da fase** (Caramelo fixo + escolher k de n) | C. Escolha livre (desbloqueados) |
| --- | --- | --- | --- |
| Há escolha? | não | sim, controlada pelo designer | sim, mas pequena no Cap. 1 (só 2 ou 3 guardiões liberados) e dominada no Cap. 3 |
| Custo | 0 | médio: campos `bank`/`picks` no JSON e no carregador, tela de escolha, validador por equipe, dica por equipe | alto: a resposta da fase depende do perfil (desbloqueios, fragmentos) |
| Solucionador | 1 busca por fase | `C(n,k)` buscas, **offline** (4 escolhe 2 = 6; a auditoria fez 1.441 com máx. 948 ms). `rules.gd` não muda: valida uma cópia da fase com `hand` = equipe | todas as combinações × estados de desbloqueio; a dica no aparelho fica inviável |
| Fases | só as que ganharem banco | as que ganharem banco | todas as 70 revalidadas; equipe dominante C+Lob+Mãe resolve 16/21 de mão 3 |
| Economia | igual | igual (fragmentos para quem foi usado); "dica de equipe" opcional | desbloquear vira poder: quem tem mais guardiões tem mais saídas |
| **Curupira pago** | emprestado nas 7 mãos: justo | regra: **pago nunca no banco** (só na parte fixa, emprestado a todos) | quem compra tem uma opção a mais = **vantagem: viola a regra** |
| Leitura no celular | ótima | boa (3 a 4 cartões, escolher 1 ou 2) | ruim (até 11 cartões) |

No elenco de lançamento (9 guardiões, caps. 0–2), a escolha livre favorece **Caramelo + Saci**
(vence 10 das 16 fases de mão 2) e **Caramelo + Saci + Batatão** (8 das 16 de mão 3). Não é universal,
mas é previsível.

### 6.2 Recomendação: B, primeiro como piloto

- **Onde**: 6 a 8 fases: finais de capítulo, chefes e 1 ou 2 no meio de cada capítulo. Tutoriais e o
  resto continuam com mão fixa (A). Escolher em toda fase cansa no celular.
- **Formato** [PROPOSTA]: `"bank": ["saci","iara","boitata","batatao"], "picks": 2`; a equipe é
  `caramelo + picks`. `par` conta o Caramelo.
- **Regras de qualidade novas** (para o validador):
  1. ≥ 2 equipes do banco vencem (há escolha);
  2. ≥ 1 equipe do banco **não** vence (a escolha importa);
  3. cada equipe vencedora tem de 1 a 6 soluções em Poder 1 (10.3 por equipe);
  4. no capítulo, nenhuma equipe vence mais de 40 % das fases com banco;
  5. nenhum guardião pago no banco;
  6. o banco só oferece guardiões que o jogador **viu** em tutorial (bloqueado = emprestado em Poder 1, como hoje).
- **Dica**: `meta.examples` por equipe; nova "dica de equipe" (mostra quais guardiões escolher) [PROPOSTA].

### 6.3 Por que não C

A escolha livre parece dar mais liberdade, mas na prática dá menos decisão: no começo do jogo
não há o que escolher, e no fim há uma resposta dominante. Além disso, ela transforma o desbloqueio
(e a compra do Curupira) em vantagem. O texto 1 pede que a escolha dependa da situação, e quem
controla a situação é o designer da fase, que é exatamente o que o modelo B entrega.

### 6.4 Curupira pago

Hoje está correto (emprestado em todas as fases dele). Para continuar assim: nunca no banco; nunca
mais forte que hoje. Cuidado com o efeito contrário: **um pago fraco frustra quem compra**. A venda
deve ser apresentada como coleção e personagem ("seu para evoluir e enfeitar"), nunca como vantagem.

---

## 7. D. Dificuldade

### 7.1 Curva proposta (com o que já existe)

| Etapa | Fases | Ensina | Exemplo concreto |
| --- | --- | --- | --- |
| Inicial | Cap. 1, 1–8 | 1 guardião por vez; terreno; "pense antes" | c1-02 (pedra = Bateu), p07 "Para o rio!" (empurra → afoga) |
| Inicial+ | Cap. 1, 9–15 | **uma** cadeia entre dois guardiões | c1-14 "Puxa pro fogo" (empurra para a trilha antes do Boitatá) |
| Intermediária | fim do Cap. 1 e Cap. 2 | a primeira ideia falha; quem faz o quê na ordem fixa | [PROPOSTA] "Escudo primeiro": Tratorzão com escudo do Influencer; o jogador precisa escolher **qual** guardião derruba o Influencer (um que age antes) para o golpe no trator não ser absorvido |
| Intermediária+ | Cap. 2 | atacar direto é ruim | [PROPOSTA] Garimpeiro: empurrá-lo para o rio limpo suja a água e salva quem a Iara afogaria (a Cobra pode puxá-lo; ver IDEIAS.md) |
| Avançada | Cap. 3, chefes | 3–4 guardiões, várias espécies de invasor, banco | c3-08, c3-20 (já são assim) + chefes com banco |

Regra de ouro: **cada fase nova acrescenta uma ideia ou junta duas**, nunca só mais invasores ou mais vida.

### 7.2 Como medir (com o solucionador)

| Métrica | Fácil demais | Frustrante | Uso |
| --- | --- | --- | --- |
| Chute (não tutorial) | ≥ 1 % | < 0,002 % **e** 1 solução **e** mão 4 | aviso no validador |
| Soma solo basta | qualquer fase de capítulo com mão ≥ 2 fora do ensino de soma | — | aviso |
| Gulosa vence | sim, a partir da metade do Cap. 1 | — | aviso |
| Soluções | — | 1 solução com mais de 100 mil posicionamentos | revisar dica |
| Equipes no banco | todas vencem | só 1 vence (e não é o tema da fase) | regra 6.2 |
| Telemetria (P27) | vitória na 1ª tentativa em > 80 % | > 5 derrotas ou dica em > 50 % | ajuste depois do teste |

As métricas da auditoria viram um comando `audit` separado do gate, porque o gate já leva cerca de 5 minutos.
Elas geram **avisos, não reprovação**, até serem calibradas com pessoas.

Soluções alternativas: a regra 10.3 já permite de 1 a 6. A meta passa a ser **2 a 4 soluções
distintas em casas diferentes** nas intermediárias e avançadas, e todas precisam de interação.

---

## 8. Chefes (objetivo 4)

Hoje: **não há chefe no jogo**. `docs/CHEFES.md` (P21) tem 3 propostas não aprovadas, cada uma com uma regra nova.

| Chefe (proposta P21) | Regra | Obriga a adaptar? | Avaliação |
| --- | --- | --- | --- |
| Tratorzão Rei (fim do Cap. 1) | Couraça: todo dano vira 1; vida 4; firme | **não**: pede só "4 golpes", o padrão fraco da §3 levado ao extremo | ajustar: **tirar o "firme"**. Assim latido + Bateu dão 2 e o empurrão vira a chave do chefe (diretriz do Caramelo) |
| Draga Monstra (fim do Cap. 2) | todo o rio dela fica sujo | **sim**: anula o afogamento da Iara e obriga a trocar de plano | aprovar; dá ao Cap. 2 o clímax que ele não tem |
| Coronel Bigodão (fim do Cap. 3) | cerca: nenhum guardião nas 8 casas em volta | **sim**: obriga a puxar ou empurrar antes do contato | aprovar; é o melhor dos três |

O que faz um chefe ser **experiência própria** dentro de uma resolução só:
1. **regra única e visível** (acima);
2. **banco de equipe** (§6): o chefe é onde a escolha mais pesa;
3. **apresentação** [PROPOSTA]: cartão de entrada com fala, barra de vida, reação a cada golpe,
   música própria e derrota mais longa (≤ 2 s).

Fora das regras atuais [PROPOSTA, alto custo]: **chefe em duas ondas**. Os mesmos guardiões ficam
no lugar e acontecem duas resoluções seguidas, com a segunda leva de invasores em casas novas. O
custo do solucionador dobra, e interface, eventos e testes ficam maiores. Só depois do banco e com o teste humano pedindo.

---

## 9. E. Economia

### 9.1 O que existe

| Recurso | Ganha | Gasta | Observação |
| --- | --- | --- | --- |
| Moedas | 10 por ★ nova; 5 por ouro novo; Desafio 10/★; Infinito 5/fase | evoluir; dica (60) | campanha inteira ≈ 2.100 + ouro |
| Fragmentos | ★ nova × tipo usado | não se gastam | 10 desbloqueiam (exceto pago) |
| Nível / Poder | evoluir | — | Poder > 1 = no máximo ★ |
| Dicas | 3 iniciais + 1 por capítulo; compra; anúncio (falso) | 1 por casa marcada | 7 grátis na campanha |
| Pular fase | — | 3 dicas | **desenhado, não implementado** |
| Curupira | compra (falsa) | — | emprestado em todas as fases |
| Chave de estrelas | — | — | mínimos 0 (desligada) |

### 9.2 Crítica

- **Evoluir é uma muleta com nome de progresso.** Gastar moedas para ganhar Poder e perder estrelas é
  confuso. Isso é bom para a justiça, mas precisa ser apresentado como **"Ajuda de Poder"**.
- Poucos destinos para as moedas; fragmentos não servem para nada depois do desbloqueio.
- Nada recompensa **descobrir outra solução**, o que tem tudo a ver com "vencer porque pensou".
- **Risco futuro de pagar para vencer:** hoje moedas compram Poder. Se um dia moedas forem vendidas,
  o Poder vira vantagem paga (até 25× mais soluções). Regra: **nunca vender moedas enquanto
  moedas comprarem Poder**.

### 9.3 Propostas [PROPOSTA]

| Ideia | Custo | Por que é justa |
| --- | --- | --- |
| **Coleção de soluções**: cada solução distinta nova paga +5 moedas e marca "2/3 soluções" | baixo (`meta.solutions_nv1` e comparação de posicionamentos) | recompensa pensar; não dá poder |
| **Dica de equipe** (fases com banco): 1 dica mostra quem escolher | baixo, junto com §6 | só informação |
| Medalhas da fase ("sem Bateu", "só 2 guardiões") | médio (validador confere se dá para cumprir) | desafio extra sem condição de vitória nova |
| Cosmético comprável com moedas (lenço do Caramelo) | médio (arte) | dá destino às moedas; não dá poder |
| **Não fazer**: vidas/energia, item que muda regra, sorteio, venda de Poder | — | quebram a garantia de 3★ sem gastar |

A escolha entre "tentar de novo" e "usar recurso" continua: tentar é sempre grátis e mantém os
guardiões no lugar; a dica custa. Isso basta.

---

## 10. F. Visual e som

### 10.1 O que existe [EXISTE]

Arte estática dos personagens; 3 efeitos animados aprovados (latido, redemoinho, splash); 12 sons;
grito do guardião, números flutuantes, tremor por tipo (com ajuste), contador de COMBO, invasor
que voa ao cair, deslize no empurrão, velocidade 1×/2× e pular. As animações de ação geradas por IA
ficaram ruins.

### 10.2 Proposta: animação por código (tweens), sem animação gerada

Tudo em `scripts/ui/board_art.gd`, `token.gd`, `game_screen.gd` (`_animate`, `_on_act`) e `event_fx.gd`.
Para expressão, bastam **3 desenhos estáticos por guardião** (neutro, ação, vitória), coisa que a IA de imagem já faz bem.

| Momento | Técnica | Tempo (1×) |
| --- | --- | --- |
| Preparação | agacha (escala y 0,85) e volta com exagero | 90 ms |
| Execução | avança 0,25 casa na direção, efeito da habilidade | 150–250 ms |
| Impacto | **pausa de impacto** (congela 60–80 ms), invasor pisca branco, recua e volta | 150 ms |
| Reação do invasor | treme (`firm`), bolha estoura (escudo), afunda e fica azul (afogou), estrelinhas (Tonto), fumaça (Queimou) | 200 ms |
| Derrota do invasor | já existe (voa) | — |
| Vitória | troca para o desenho de vitória + pulinho + jingle | ≤ 1,2 s |
| Derrota | sobrevivente pisca com a vida que sobrou; guardião faz cara de "ops" | ≤ 1 s |
| Idle | respira (escala 1,00↔1,02 em 1,6 s); pisca com troca de desenho | contínuo |

Por guardião (assinatura): Caramelo **avança com o peito** e a onda do latido segue a linha · Saci
**gira** e o redemoinho percorre as diagonais casa a casa · Iara **ondula** e a água sobe nas casas
de rio · Batatão: a bola **anda pelo caminho** e solta faísca no ricochete · Boitatá: o fogo corre a
trilha pela distância da brasa · Curupira: pegadas aparecem uma a uma · Boto: corações vão até o
encantado, que gira · Galafuz: brilho em todo rio ao mesmo tempo · Cobra: o puxão faz uma curva ·
Lobisomem: a tela escurece por 100 ms, depois vem o uivo · Mãe-de-Ouro: moedas voam dos derrotados · Mula: rastro de fogo.

Sons que faltam (ElevenLabs): um grito curto próprio para cada guardião que hoje usa som genérico
(só latido, redemoinho e abdução são de um guardião só; fogo, splash e impacto são compartilhados),
além de Bateu, Tonto, `firm`, escudo e puxão. Os 12 sons ainda esperam aprovação (STATUS, P24). **Teto**: ação ≤ 0,6 s em 1×; fase de 4 guardiões ≤ 5 s em 1×.
"Câmera" = tremor que já existe, nada de zoom.

### 10.3 Clareza (objetivo 3: entender por que venceu ou perdeu)

[PROPOSTA] Sem mudar regra: (1) **seta de destino** do empurrão na prévia; (2) **marcar o encantado**
do Boto na prévia; (3) na derrota, destacar o sobrevivente com "faltou 1"; (4) botão **"ver passo a
passo"** (um evento por toque). Isso vale mais do que qualquer efeito.

---

## 11. Teste com pessoas (avaliação do `docs/TESTE_HUMANO.md`)

O roteiro atual é bom no essencial (não explicar, observar, tempo até o primeiro RESOLVER). Problemas:

| Problema | Melhoria |
| --- | --- |
| "Quer mais fases?" puxa o sim por educação | medir o comportamento: depois de 15 min dizer "pode parar quando quiser" e anotar quanto tempo a pessoa continua |
| Não mede se a pessoa **entende a derrota** (objetivo 3) | no fim, mostrar 1 derrota dela e pedir "o que aconteceu aí?"; comparar com os eventos |
| 5 pessoas, critério binário | **8 pessoas em 2 rodadas de 4**, corrigindo entre as rodadas; 3 a 5 casuais de celular, o resto de puzzle, **ninguém da família** |
| Sem gravação | gravar tela e mãos (com consentimento); a hesitação aparece no dedo |
| Depende de anotação à mão | fazer o **P27 (telemetria local)** antes |
| Ninguém chega ao Cap. 2 numa sessão | segunda sessão com perfil pronto em c1-15 |
| Não testa escolha de equipe | **protótipo de papel**: 4 fases impressas com banco; observar se a pessoa compara os guardiões antes de escolher |

Como interpretar cada travada: **não entendeu a regra** → interface ou tutorial · **entendeu e não
achou** → normal em puzzle (ok se resolver em menos de 5 tentativas) · **achou chato** → fase.
Seguir para o banco só se ≥ 5 de 8 jogarem 10 fases ou mais sem pedido e ≥ 6 de 8 explicarem a derrota.

---

## 12. G. Plano por etapas

| Etapa | Prior. | O quê | Arquivos | Compl. | Riscos | Depende | Testes | Aceite |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| E0 | **Essencial** | Telemetria local (P27) + teste com 8 pessoas (§11) | `scripts/ui/telemetry.gd` (novo), `docs/TESTE_HUMANO.md` | baixa | amostra pequena | P29 fechado (build estável) | relógio injetado | 8 sessões registradas |
| E1 | **Essencial** | Auditoria como comando `audit` + avisos de qualidade | `tools/audit_levels.gd` (de `reports/auditoria/*.gd`), `tools/validate_levels.gd`, RULES §10 (avisos) | baixa-média | tempo do gate (deixar fora dele) | — | fase sintética "soma" é detectada | relatório igual ao de `reports/auditoria` |
| E2 | **Essencial** | Refazer as 10 fases (§3.2) + duplicatas do Protótipo (cortar p01/p02/p05/p06 ou o Protótipo inteiro virar "Treino") | `data/levels/cap0…cap3/*.json`, `data/hint_examples.json`, Desafio do Dia que use essas fases | média | dicas e goldens de playtest | E1 | `validate`, `playtest all` | sem "soma" e sem gulosa vencendo; chute < 1 % fora de tutorial |
| E3 | **Essencial** | Clareza da derrota e da prévia (§10.3) | `game_screen.gd`, `board.gd`, `event_fx.gd` | média | conflito com o P29 | P29 | testes de interface + capturas | ≥ 6/8 explicam a derrota |
| E4 | **Essencial** | Animação por código + sons que faltam (§10.2) | `board_art.gd`, `token.gd`, `game_screen.gd`, `audio.gd`, `assets/audio/sfx/` | média | duração e desempenho em celular básico | P29 | teto de duração por fase | Marco aprova vídeo de 30 s |
| E5 | Importante | Caramelo central (O1) + as ~19 fases | RULES §10 (nova regra), `docs/DECISOES.md`, `data/levels/` | média-alta | Cap. 3 inteiro mexido | decisão 2, E1 | `validate` + auditoria | critérios da §5.4 |
| E6 | Importante | Banco de equipe, piloto em 6–8 fases | RULES §2.4/§9/§10, `level_loader.gd`, `validate_levels.gd`, tela de escolha, dica por equipe | alta | tempo do validador; Desafio e Infinito ficam sem banco | decisões 1–2, E0 (papel) | carregador, validador por equipe, playtest | regras 1–6 da §6.2 |
| E7 | Importante | Chefes Draga (Cap. 2) e Rei revisto (Cap. 1) com apresentação | CHEFES → RULES 5.4+, fases, interface | média | margem (10.4) | E6, decisão 5 | casos de CHEFES.md + novos | cada chefe ≥ 2 equipes do banco vencem |
| E8 | Opcional | Coleção de soluções; medalhas; cosmético | PROGRESSAO, `economy.gd`, `profile.gd` (perfil v5) | média | migração de perfil | E2 | economia/perfil | +5 moedas só por solução nova |
| E9 | Opcional | Galafuz `2P` em rio sujo [MUDANÇA DE REGRA] | RULES 4.8, `rules.gd`, 8 fases, goldens | média | goldens | E1 | testes 4.8 + `validate` | Galafuz ≥ 12/47 na auditoria |
| E10 | Opcional | Coronel (Cap. 3), chefe de duas ondas | RULES, solucionador | alta | custo do solucionador | E7 | — | depois do lançamento |

**Essencial antes de lançar:** E0–E4. Para lançar com os caps. 0–2, o mínimo é refazer
c2-03, c2-05, c2-09, c2-10 e c2-18 e dar um clímax ao c2-20 (a Draga resolve isso).

---

## 13. O que não foi verificado

- **Diversão.** O solucionador prova que a fase tem solução e quantas existem. Não diz se é bom resolver.
- Nada foi jogado em aparelho por mim: legibilidade, tempo das animações, sons e desempenho não foram vistos.
- Equipes alternativas das fases de **mão 4** (c1-19, c1-20, c2-19, c2-20, c3-19, c3-20) não foram auditadas.
- A auditoria de equipes ignora a ordem de desbloqueio (todos liberados).
- Os exemplos de fase e de chefe desta análise **não passaram pelo validador**; contagens de
  solução e `par` precisam de `validate` antes de virar fase.
- Não revi o modo Infinito (300 fases geradas) nem o Desafio do Dia com estas métricas. Eles herdam
  o gerador, que tende a produzir as mesmas fases "de soma". Vale rodar a auditoria neles também.

---

## 14. Pergunta pendente

O texto 4 diz **"cinco objetivos"**, mas lista quatro (importância de cada guardião, decisões
diferentes por fase, resolução satisfatória e clara, chefes como experiência própria). **Qual é o
quinto?** Se for "escolha de equipe" ou "economia sem pagar para vencer", as §6 e §9 já respondem.

---

## 15. Decisões para o Marco (com recomendação)

1. **Modelo de escolha de equipe.** Recomendo **B: banco oferecido pela fase**, com o Caramelo fixo e
   a escolha de 1 ou 2 entre 3 ou 4, como piloto em 6 a 8 fases (finais e chefes). Não recomendo escolha livre.
2. **Como o Caramelo é "obrigatório".** Recomendo: **sempre na equipe e necessário por desenho**
   (o validador exige que ele esteja nas soluções), sem regra que obrigue a posicioná-lo; tutoriais
   dos outros guardiões ficam como exceção documentada.
3. **Ordem de ação.** Recomendo **manter a ordem fixa** e criar a decisão em "quem faz o quê"
   (escudo, empurrão antes do contato), além de mostrar melhor a ordem na tela.
4. **Ordem do trabalho e lançamento.** Recomendo **E0–E4 antes de banco e chefes** (teste com
   pessoas, auditoria no validador, 10 fases, clareza, animação por código) e **não lançar o Cap. 2
   como está**.
5. **Chefes.** Recomendo **aprovar CHEFES.md com ajustes**: Draga no fim do Cap. 2 (lançamento),
   Rei sem "firme" no fim do Cap. 1, Coronel no Cap. 3. Todos com banco e apresentação própria;
   duas ondas fica para depois.
