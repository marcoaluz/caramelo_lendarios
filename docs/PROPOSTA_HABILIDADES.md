# Proposta: habilidades de Cuca, Caipora, Boi-bumbá e ET de Varginha

2026-12-17 · `designer-regras` · **Proposta para o Marco. Nada aqui foi implementado.**
`docs/RULES.md` (v1.12), `docs/PROGRESSAO.md`, `docs/PROMPTS.md`, código, testes e fases continuam
como estão. A RULES só muda depois da escolha do Marco (tabela da §6) e do prompt da §7.

Pedido do Marco: "ver uma habilidade para outros personagens e principalmente da Cuca, que vai ser
um personagem pago".

Base lida: RULES §1–§10; PROGRESSAO §5, §15, §22; CARTOES §1–§3; PROPOSTA_CUCA (opção A já
decidida); PROPOSTA_EVOLUCAO_COLECAO §2–§5; PROMPTS P41, P43–P45; PLANO_EVOLUCAO §1.6–§1.8;
DECISOES (D8, D9, D10, Cuca opção A, MD1, MD4, M1, ET vermelho); ESTILO_ARTE §5;
`scripts/data/guardians.gd`. **Negrinho do Pastoreio fica fora** (D9).

---

## 0. Regras que valem para todas as opções

1. **Determinismo**: nenhuma opção usa sorte, relógio ou ordem de toque. Empate sempre por ordem de
   leitura da casa (y, depois x). Mesma fase + mesmo posicionamento = mesmos eventos.
2. **Dano de ambiente** (Bateu, Tonto, Queimou) continua sempre 1. Nenhuma opção mexe nisso.
3. **D8**: nenhum deslocador novo. Só o Caramelo empurra, a Cobra puxa e o ET abduz. Caipora e
   Boi-bumbá **não movem invasor**.
4. **D10**: a ordem de ação é fixa. A única opção que mexe nela (Boi, opção 1) está marcada como
   exceção a decidir.
5. **Restrições do PLANO §1.8**: a Caipora não pode ter caminho, pegada nem "confundir a trilha"
   (é o Curupira, que é pago); o Boi-bumbá não pode investir nem empurrar, e a arte proíbe "touro
   bravo" (ESTILO_ARTE §5).
6. **Carta**: estrela e categoria (Bronze → Ultimate) **nunca** mudam regra (PROGRESSAO §22.2). A
   "leitura visual da Ultimate" abaixo orienta só a arte da `pose_ultimate`.
7. **Zona padrão** = casas a Manhattan 1–3, dentro do grid, sem Pedra (a do Boto e do ET). Nada a
   bloqueia.
8. **Solucionador**: todo guardião novo cumpre os contratos da skill `nova-mecanica` (`reach_`
   superconjunto e que só encolhe com ocupação; `touch_`, `max_dmg_`, `never_clears_`, `idle_`
   quando couber). Cada opção diz o que pede.

---

## 1. Cuca (paga, prioridade)

### 1.0 Onde estamos

- **Decisão do Marco de 2026-12-09** (DECISOES): opção A, "Vira sapo!", ordem de ação 1ª, sapo não
  leva dano, Influencer virado sapo perde os escudos que deu, emprestada nas fases, nunca no banco,
  Infinito ou Desafio; passa pelo `solver-engineer` antes dos testes. Texto de regra pronto em
  PROPOSTA_CUCA §6, casos em §7.
- O que mudou desde então e afeta a Cuca:
  - **M1** (aprovado): o Poder não vem mais do nível; a "Ajuda: Poder 2" é igual para todos. A D6
    da PROPOSTA_CUCA (evoluir sem perder estrela) deixou de ser necessária.
  - **P46/§22**: a carta sobe gastando fragmentos; pago não comprado acumula e não sobe (§22.4).
  - **MD4**: preço de exibição proposto R$ 14,90 (só na compra falsa, PROGRESSAO §15.5).
  - RULES foi a 1.12 (Caramelo na campanha, 10.7–10.8): a regra 10.8 (âncora) conflita com
    "resolvível sem ela" (ver §1.4).
- Por isso apresento a opção 1 (a decidida, atualizada) e duas alternativas novas, para o Marco
  confirmar ou trocar. As opções B e C da PROPOSTA_CUCA ("sozinho" e "bote") não voltam: as duas
  eram dano em área perto do fim, o oposto do pedido.

### 1.1 Opção 1 — "Vira sapo!" (decidida em 2026-12-09)

Cartão (55 caracteres): `Cuca: transforma em sapo o invasor especial mais perto.`

- **Gatilho**: ação na **ordem 1** (renumerando como no P22: Cuca 1, Mula 2, Caramelo 3, Cobra 4,
  ET 5, Boto 6, Saci 7, Batatão 8, Boitatá 9, Galafuz 10, Iara 11, Lobisomem 12, Mãe-de-Ouro 13). A
  sequência relativa dos antigos não muda: nenhuma resolução antiga muda.
- **Alvo**: entre os invasores vivos dos tipos `trator`, `turista`, `garimpeiro`, `influencer` e
  `drone` que ainda não são sapo, o de menor Manhattan até a Cuca, se ≤ 3. Empate: ordem de leitura.
  Lenhador e Grileiro nunca são candidatos. Sem candidato: só o `act`.
- **Efeito**: evento `frog` (`id`/`pos` = alvo, `cell` = Cuca). Até o fim da resolução o alvo é
  invasor terrestre comum, na mesma casa, com a mesma vida, escudo e `id`: não é firme (3.4.1), não
  voa (5.3), não desliza (3.4.7), não suja rio ao entrar (3.4.6). Drone sapo em Rio passa a estar na
  água sem `splash`/`dirty` (não entrou). Influencer sapo: logo depois do `frog`, `shield_lost` de cada
  escudo não gasto que ele deu, na ordem da lista; o escudo dele fica.
- **Ordem de resolução**: `act` → `frog` → `shield_lost` (só Influencer). Duas Cucas: na ordem dos
  posicionamentos; a segunda não escolhe sapo.
- **Empate com regras existentes**: sapo segue 3.4 como o Grileiro (Bateu, Tonto, Queimou, `splash`);
  ET solta Tratorzão sapo (4.13.4.1 deixa de valer para ele) e trata drone sapo como terrestre (soltura
  4.13.5 completa); Cobra puxa Tratorzão sapo; Boto pode encantar drone sapo; Mãe-de-Ouro acerta drone
  sapo; sujeira já feita fica (5.1.5). O texto da 5.3.5 ("fase com drone precisa de Saci ou Batatão")
  ganha "ou de Cuca + quem o acerte".
- **Diferença**: único que muda a **regra** de um invasor. Não fere, não move: prepara para os outros.
- **Solucionador**: `reach_cuca` = zona; `touch_cuca` = `[casa do alvo]` (mesma função de escolha do
  `act`); `max_dmg_cuca` = 0; `never_clears_cuca` = verdadeiro; sem `idle_` (não é direcional).
  Espaço de busca: +1 guardião × casas de Mata, sem direção nem alvo (como o Boto). **Ponto de risco**:
  os tetos `max_dmg_X(power, etype)` dos outros precisam usar o **tipo efetivo** (sapo = terrestre
  comum); como ela age primeiro, depois dela o tipo fica fixo. Custo médio. Fora do gerador, Infinito e
  Desafio (ela distingue Garimpeiro de Grileiro, o que quebra o `_dirt_decides`, RULES 4.10.11).
- **Determinismo**: escolha por distância e leitura; nenhum estado escondido.
- **Habilidade (P43–P45)**: o Poder não muda nada → "a mesma em todo nível".
- **Fantasia**: bruxa-jacaré da cantiga de ninar; "Fez bagunça na mata? A Cuca vem pegar."
- **Ultimate na carta**: noite de pântano com lua; a Cuca ergue o cajado e a lamparina de cabaça
  acende em âmbar; uma **bolha verde** sai da cabaça em arco diagonal pela carta e estoura num "puf";
  no primeiro plano, um **sapo que ainda usa o capacete amarelo do Tratorzão** (o mesmo invasor, agora
  comum). Paleta anil (capuz), verde-musgo, âmbar. Nunca assustadora, sem presas.

### 1.2 Opção 2 — "Brejo da Cuca" (terreno)

Cartão (53): `Cuca: as 4 casas coladas nela viram brejo, que é rio.`

- **Gatilho**: passiva, **fase 0**, primeira etapa depois do período (antes de rio sujo, escudos e
  pegadas). Ordem "P", como o Curupira; sem `act`; sem renumerar.
- **Alvo**: as vizinhas ortogonais da Cuca dentro do grid que são Mata ou Trilha (0 a 4). Pedra e
  Rio ficam como estão. Pela seção 2 nenhuma delas tem guardião (mesma linha/coluna).
- **Efeito**: essas casas viram **Rio** até o fim da resolução, para **todas** as regras, como se o
  mapa tivesse `~` ali: `S0` do Garimpeiro, região e margem da Cobra, Iara, Galafuz, `splash` ao
  entrar, Mula não põe fogo, Curupira não marca pegada, Boitatá não conta como Trilha. Invasor que
  começa no brejo fica na água sem `splash`/`dirty`; drone continua sem estar na água (5.3.1). O
  posicionamento é conferido no mapa original (o brejo não existe ao posicionar).
- **Ordem de resolução**: evento `swamp` (`cell` = Cuca, `cells` = casas novas na ordem cima,
  direita, baixo, esquerda), sempre, mesmo `[]`. Duas Cucas: união, na ordem dos posicionamentos.
- **Diferença**: único que muda o **tipo do terreno** (fogo e pegada são estados da casa; aqui a casa
  vira Rio para todo mundo). Abre Iara, Galafuz e Cobra em mapa sem rio. Não fere, não move.
- **Solucionador**: o mapa passa a depender da casa da Cuca. A busca fixa a casa da Cuca primeiro e
  roda o resto no mapa com brejo (os caches por mapa inteiro, `_cobra_geo` e área da Mãe, continuam
  corretos). Hoje subconjunto com passivo de fase 0 cai na busca direta. Espaço: ramo externo de até
  ~20 casas. `max_dmg` 0, `never_clears` verdadeiro. Custo **médio-alto**.
- **Determinismo**: só depende do mapa e da casa da Cuca.
- **Habilidade (P43–P45)**: "a mesma em todo nível".
- **Fantasia**: "onde a bruxa-jacaré pisa, a mata vira pântano".
- **Ultimate na carta**: a Cuca bate o cajado no chão e a água escura com aguapés se abre **em cruz**
  em volta dela (os 4 braços explicam "as 4 coladas"); a lamparina reflete na água.
- **Risco**: pay-to-win baixo-médio (não fere, mas dá afogamento 2 × P à Iara onde não havia rio).

### 1.3 Opção 3 — "Quem não dorme, a Cuca pega" (cantiga)

Cartão (57): `Cuca: quem foi mexido de casa perto dela leva 1 de susto.`

- **Gatilho**: ação na **ordem 13**, depois da Mãe-de-Ouro (sem renumerar; a Mãe deixa de ser "a
  última", só texto da 4.11.8).
- **Alvo**: no começo da ação, a lista dos invasores **terrestres** vivos na zona que **mudaram de
  casa** nesta resolução (tiveram `move`, `pull` ou `drop`). Bateu ou Tonto sem entrar não conta. Ordem
  de leitura da casa atual; lista fixa (sem cascata). Drone nunca.
- **Efeito**: cada um leva **1**, fixo, em qualquer Poder (`hit`, `source: "cuca"`). É dano de
  guardião que não cresce, não dano de ambiente. Escudo absorve; Influencer derrotado: `shield_lost`.
- **Diferença**: único que lê a **história** da resolução (quem se mexeu). Premia a corrente
  Caramelo/Cobra/ET.
- **Solucionador**: estado novo "mudou de casa" por invasor (copiado/zerado como `fogo`). `reach` =
  zona; `touch` = a lista; `max_dmg` 1 no terrestre, 0 no drone; sem `never_clears`. Gerador: continua
  monótono (age depois da Iara, não lê sujeira nem tipo). Custo baixo-médio.
- **Habilidade (P43–P45)**: "a mesma em todo nível" (o 1 não cresce).
- **Fantasia**: "Nana, neném, que a Cuca vem pegar": pega quem não ficou quieto.
- **Ultimate na carta**: sombra enorme da Cuca na parede de taipa, projetada pela lamparina; a mão
  dela, gentil, pega pelo colarinho um invasor que fugia na ponta dos pés.
- **Risco**: é dano (pouco, mas dano): fica mais perto de "mais forte" que de "outra forma".

### 1.4 Sem pay-to-win: toda fase resolvível sem ela

1. **Emprestada** em toda fase dela, em Poder 1 (PROGRESSAO §15.3). Comprar dá posse: carta `Sua`,
   estilo exclusivo, grito (PROPOSTA_EVOLUCAO §5). Nunca solução, fase, Prova, estrela de fase ou
   lugar no banco.
2. **Nunca** em campanha, Treino, Infinito, Desafio do Dia ou banco (decisão de 2026-12-09). Nenhuma
   das 70 fases muda.
3. **Regra de qualidade nova proposta (10.9, "Cuca, outra rota")**, para as fases com a Cuca na mão:
   (a) existe solução em Poder 1 de tamanho `par` **sem** a Cuca (`SEM VITORIA SEM CUCA`);
   (b) existe solução de tamanho `par` **com** a Cuca no lugar de outro (`CUCA SEM ROTA`);
   (c) mão = `par` + 1 com a Cuca por último na `hand` (como o Caramelo a mais, 10.7.4);
   (d) a fase **não** declara `lesson: "cuca"` (a âncora 10.8 contradiz o item a).
   Assim a Cuca é literalmente **outra forma** de vencer, com as mesmas 3★, e quem não a usa vence
   igual.
4. Poder sem efeito em todas as opções 1–3: a "Ajuda: Poder 2" não muda nada nela; Provas dela, se
   existirem, são só quebra-cabeças difíceis abertos a todos com ela emprestada (PROPOSTA_EVOLUCAO
   §4.6 item 5).

### 1.5 `GUARDIAN_ORDER` e ordem de ação

- **`Economy.GUARDIAN_ORDER`**: entra **só quando ela tiver regra, fases e arte** (PROGRESSAO §15.1),
  no prompt que publica as fases dela, **no fim**: `..., lobisomem, mae_de_ouro, cuca`. Motivo: a lista
  é "Caramelo + linhas de capítulo" e ela não é de capítulo; no fim, as posições dos 12 não mudam
  (ordem de `unlocked`, galeria, arquivo). Alternativa: logo depois de `curupira` (pagos juntos), que
  desloca 8 posições na galeria e nos testes. Junto: `PAID_GUARDIANS = ["curupira", "cuca"]` e
  `PRICE_LABELS["cuca"]`. No build de lançamento fica escondida enquanto as fases dela não estiverem
  nele (como O Interior, §18). Testes a reescrever nesse prompt: `test_economia`
  (`..._12_guardioes`), P48-01 (`grid_ids`), `test_guardiao_pago`.
- **Ordem de ação (RULES 3.2)**: opção 1 → **ordem 1** com renumeração (decidido); opção 2 → "P"
  (fase 0); opção 3 → **13**.

### 1.6 Recomendação (Cuca)

**Opção 1, "Vira sapo!", como o Marco já decidiu**, com a regra 10.9 da §1.4 e a entrada no fim do
`GUARDIAN_ORDER`. É a única das três com zero dano, a força está em liberar os outros (trator e drone
viram alvos do Caramelo), a prévia é exata (age primeiro) e a cena da bolha e do sapo explica a regra
sozinha. Se o Marco quiser trocar, a 2 (brejo) é a melhor alternativa: também é zero dano, mas custa
mais no solucionador.

---

## 2. Caipora (candidata de temporada)

Contexto: temporada pelo sorteio diário grátis (MD1 C), nunca paga. Risco do PLANO §1.8: virar
"Curupira grátis". Por isso nenhuma opção mexe em movimento, caminho ou pegada.

### 2.1 Opção 1 — "Caçador marcado" (passiva)

Cartão (67): `Caipora: marca o invasor mais forte; cada golpe nele tira 1 a mais.`

- **Gatilho**: passiva, **fase 0, última etapa** (depois das pegadas). Ordem "P", sem `act`, sem
  renumerar. Terrestre (Mata), não direcional, sem alvo.
- **Alvo**: entre os invasores **terrestres** vivos na zona (casas de início), o de **maior vida**.
  Empate: menor Manhattan até ela; depois ordem de leitura. Já marcado não é escolhido de novo (duas
  Caiporas, na ordem dos posicionamentos). Drone nunca.
- **Efeito**: o alvo fica **marcado** até o fim da resolução (o estado vai com ele quando se move).
  Todo **dano de guardião** que ele levar (`hit`, `drown`) vale **+1**: dano = multiplicador × `P` + 1,
  somado **antes** do escudo (o escudo absorve 1 do total). Dano de ambiente continua 1. Ação que não
  fere (puxão, abdução, encanto no alvo, `frog`) não ganha nada. Mãe-de-Ouro: a condição continua
  vida ≤ `P` (a marca não muda quem ela escolhe); o golpe vale `P` + 1. Não acumula (máximo +1).
- **Ordem de resolução**: evento `mark`, um por Caipora, sempre (`cell` = Caipora; `id`/`pos` do
  marcado, ou `id = -1` sem alvo), depois de todos os `pegadas`.
- **Diferença**: único que muda **quanto** os golpes dos outros tiram. Não é muro nem caminho
  (Curupira), não muda tipo (Cuca), não escolhe quem os outros acertam (Boto). Escolhe pelo **mais
  forte** (o Tratorzão costuma ser o alvo), não pelo mais perto como Boto, ET e Cuca.
- **Solucionador**: a marca só depende do mapa, da casa da Caipora e do início dos invasores: dá para
  calcular uma vez por casa. O contrato P10 "fase 0 de passivo não altera invasores" ganha a exceção
  "só a marca". Tetos (otimização 9): com Caipora na mão, `max_dmg_X` + 1 no terrestre para todo X com
  teto > 0 (cada guardião acerta um mesmo invasor no máximo uma vez por ação; o Caramelo segue −1).
  `reach_caipora` = zona (só para a prévia). Espaço: +1 guardião × casas de Mata. Custo **médio**.
  Gerador: monótono, não distingue Garimpeiro de Grileiro.
- **Determinismo**: estado do início, desempate fixo.
- **Habilidade (P43–P45)**: o +1 é fixo → "a mesma em todo nível".
- **Fantasia**: protetora dos bichos, que castiga o caçador mais folgado.
- **Ultimate na carta**: Caipora montada no queixada empinando com alegria, galho erguido; uma
  **folha dourada luminosa** voa até o capacete de um trator ao longe (é o selo usado no tabuleiro);
  atrás dela cotia, tatu e aves protegidos. Sem pegadas no chão (para não lembrar o Curupira).

### 2.2 Opção 2 — "Encurralado" (bando de queixadas)

Cartão (60): `Caipora: fere com força quem está na zona sem saída nenhuma.`

- **Gatilho**: ação logo depois do ET (renumera Boto em diante +1; com a Cuca na ordem 1: ET 5,
  Caipora 6, ..., Mãe-de-Ouro 14).
- **Alvo**: no começo da ação, lista fixa dos invasores **terrestres** vivos na zona que estão
  **encurralados**: as 4 vizinhas ortogonais estão todas fechadas = fora do grid, Pedra, guardião ou
  invasor vivo (qualquer, inclusive drone). Mata, Trilha e Rio vazios são saída, com ou sem pegada,
  fogo ou sujeira. Ordem de leitura.
- **Efeito**: cada um leva `2 × P` (`hit`, `source: "caipora"`). Escudo absorve 1; Influencer derrotado:
  `shield_lost`. Lista fixa: quem fica sem saída no meio da ação não entra; quem ganha saída não sai.
- **Diferença**: única condição sobre **saídas** da casa; premia o empurrão para o canto e guardião
  como parede.
- **Solucionador**: `reach` = zona (não lê `occ`); o `act` lê `occ.has` das vizinhas (anotado pelo
  `OccView`); sem `touch_` útil; `max_dmg` `2P`/0 no drone; sem `never_clears`. Custo baixo-médio. Não
  é monótona (derrotar um vizinho antes pode soltar alguém), mas age antes da Iara, então o
  `_dirt_decides` não é afetado.
- **Habilidade (P43–P45)**: cresce com o Poder (Provas possíveis).
- **Fantasia**: a Caipora e o bando cercam o caçador.
- **Ultimate na carta**: roda de queixadas em volta de um invasor encostado na pedra; a Caipora no
  alto, de galho em riste.
- **Risco**: é mais dano em área; "4 lados fechados" é mais difícil de ver no celular (a prévia
  precisaria marcar quem está sem saída).

### 2.3 Recomendação (Caipora)

**Opção 1, "Caçador marcado".** Não fere sozinha, não move, não lembra o Curupira, combina com
todos os que ferem e a prévia é exata (fase 0, estado do início). A 2 é mais cara de ler.

---

## 3. Boi-bumbá (candidato de temporada)

Contexto: figura de festa, não de lenda; não pode investir nem empurrar; arte sem estrela ou coração
na testa e nunca touro bravo (ESTILO_ARTE §5).

### 3.1 Opção 1 — "Chama pra dançar" (passivo, muda a vez)

Cartão (61): `Boi-bumbá: o guardião colado na diagonal dele age por último.`

- **Gatilho**: passivo, **fase 0**, depois das pegadas (e da marca da Caipora). Ordem "P", sem `act`.
  Terrestre (Mata), não direcional, sem alvo.
- **Alvo** ("pares"): os guardiões **com ação** (não passivos, não Boi) nas 4 casas **diagonais
  coladas** ao Boi. Pela seção 2 são no máximo 2 (colado ortogonal é impossível: mesma linha ou
  coluna). Curupira, Caipora (opção 1) e outro Boi nunca são pares.
- **Efeito**: os pares **não agem na vez deles**; agem **depois do último guardião** da ordem global,
  entre si na ordem global. Ninguém age duas vezes; os outros não mudam de vez. Vários Bois: união dos
  pares (um par de dois Bois age uma vez, no fim). Não fere, não move; o Poder dele não muda nada.
- **Ordem de resolução**: evento `dance` (`cell` = Boi, `cells` = casas dos pares em ordem de leitura),
  um por Boi, sempre (mesmo `[]`). Na fase de ações, os `act` saem na ordem nova.
- **Diferença**: único que muda **a vez** de outro guardião. Não fere nem move.
- **Conflito com o D10** (ordem fixa): a ordem continua fixa e visível; o jogador só a muda pela casa
  onde põe o par, e só com o Boi na mão (fora das 70 fases). Precisa de exceção registrada.
- **Solucionador**: a ordem passa a depender das casas. A busca incremental (que posiciona na ordem
  de ação) ramifica: para cada casa do Boi e cada conjunto de pares `S` (até 2 dos tipos com ação da
  mão), roda com a ordem "resto + `S`", exigindo `S` nas diagonais coladas e o resto fora delas. As
  ações não mudam (contratos de cada guardião intactos); `phase0_boi` não altera invasores (contrato
  P10 ok). Multiplicador ≤ 1 + k + C(k, 2) (k ≤ 3 em mão de 4 → ≤ 7), com casas muito restritas.
  Custo **alto** (busca nova): bench do `solver-engineer` antes dos testes.
- **Determinismo**: pares pela casa; ordem global entre eles.
- **Habilidade (P43–P45)**: "a mesma em todo nível".
- **Fantasia**: no bumba-meu-boi o boi chama brincantes para a roda, e a festa fecha com ele.
- **Ultimate na carta**: o Boi gira no centro de uma **roda de fitas** (vermelha, amarela, verde,
  azul); uma fita se estica **na diagonal** até um brilho de convite; bandeirinhas e lanternas de
  festa à noite, confete. Sem pessoas, sem bandeira, sem estrela ou coração na testa.

### 3.2 Opção 2 — "Bis!" (repete um guardião)

Cartão (58): `Boi-bumbá: o guardião colado na diagonal dele age de novo.`

- **Gatilho**: ação na **ordem 13** (14 com a Cuca), a última.
- **Alvo**: o 1º em ordem de leitura entre os guardiões com ação (não passivos, não Boi) nas 4
  diagonais coladas. Sem par: só o `act`.
- **Efeito**: o par repete a ação dele (mesma casa, direção e alvo do ET) com o estado do momento,
  com todos os eventos (inclusive o `act`). Dois Bois: na ordem dos posicionamentos.
- **Ordem de resolução**: `act` do Boi → `encore` (`cell`, `to` = casa do par) → eventos do par.
- **Diferença**: único que duplica uma ação.
- **Solucionador**: a ação depende de **outro** guardião, o que quebra o contrato de `reach_` (só
  mapa, casa e `occ.has`): alcance vira o grid inteiro (sem poda) e `max_dmg` sem teto (pode repetir o
  Caramelo). Custo **alto**.
- **Risco**: é força bruta (um guardião "em dobro", parecido com Poder 2 localizado); a margem 10.4
  fica difícil.
- **Ultimate na carta**: o Boi dançando com dois "ecos" de fita repetindo o mesmo passo.

### 3.3 Opção 3 — "Chifrada" (direcional)

Cartão (60): `Boi-bumbá: dá chifrada no 1º invasor à frente, sem empurrar.`

- **Gatilho**: ação na ordem 13 (14 com a Cuca). Direcional.
- **Alvo**: linha como o latido (para em Pedra, guardião ou borda); o **primeiro invasor terrestre
  vivo** da linha. Drone não para a linha e não é acertado.
- **Efeito**: leva `2 × P` (`hit`, `source: "boi_bumba"`); a linha para nele. Não empurra, não deixa
  fogo.
- **Diferença**: única linha que para no primeiro invasor (latido, Mula e bola atravessam).
- **Solucionador**: `reach` = linha (prefixo, só encolhe), `max_dmg` `2P`, `idle_` possível. Custo
  baixo.
- **Risco**: contraria o PLANO §1.8 ("boi investindo puxa para empurrão") e a arte ("nunca touro
  bravo"): o jogador espera empurrão e não vem.
- **Ultimate na carta**: o Boi de cabeça baixa num passo de dança, fitas para trás.

### 3.4 Recomendação (Boi-bumbá)

**Opção 1, "Chama pra dançar"**, se o Marco aceitar a exceção ao D10 só com o Boi na mão. É festa,
não briga; não fere nem move; cria decisão nova (onde pôr o par) sem força bruta. Sem a exceção, a 3
é a única barata, mas briga com a arte e com a expectativa de empurrão; a 2 não recomendo.

---

## 4. ET de Varginha (temporada, sandbox; agora vermelho)

Contexto: regra completa (RULES 4.13), testada (`tests/test_et_varginha.gd`,
`tests/test_et_interface.gd`), 3 fases sandbox (`data/levels/sandbox/et_1..3.json`). Temporada pelo
sorteio (MD1 C), fora do `GUARDIAN_ORDER` (4.13.11). Pendências do P22 em BLOQUEIOS: mãos de 4 com
ET passam de 5 s (o alvo multiplica a busca por até 24) e o gerador não sorteia `target`.

**Inconsistência a corrigir na próxima edição da RULES (só cor, nenhuma regra):** a 4.13.12 ainda diz
"cor verde-limão provisória" e "círculo pontilhado verde"; desde 2026-12-17 a cor do ET é `#CC2E5C`
(DECISOES). Sugestão: o círculo do alvo em branco ou ciano, que contrasta com a pele vermelha e não se
confunde com fogo.

### 4.1 Opção 1 — Manter o "raio trator" (4.13)

- Nenhuma mudança de regra, teste ou fase. Só arte da carta e a correção de cor acima.
- **Solucionador**: como hoje (pendências do P22 continuam valendo antes de fase com ET + 3).
- **Habilidade (P43–P45)**: "a mesma em todo nível".
- **Fantasia**: o "ET de Varginha" de 1996, aqui simpático, de pele vermelha e poncho verde.
- **Ultimate na carta**: noite no interior de Minas (morros, poste, céu estrelado); o ET de braços
  erguidos, mãos de três dedos, e um **feixe cônico branco-azulado** levantando de ponta-cabeça um
  invasor cômico até um **círculo pontilhado** no chão (o alvo). Explica "pega e solta onde você marcar".

### 4.2 Opção 2 — "Joga do outro lado" (espelho) · MUDANÇA DE REGRA se escolhida

Cartão (63): `ET de Varginha: pega o invasor mais perto e joga do outro lado.`

- **Gatilho e abduzido**: iguais a 4.13.3 (ordem, empate, drone e Tratorzão).
- **Efeito**: sem `target`; destino = a casa espelhada do abduzido em relação ao ET (`2 × ET −
  abduzido`), à mesma distância (≤ 3). Soltura = 3.4 passos 2–6 com esse destino: fora do grid ou
  Pedra → **Bateu** (3.4.2, como empurrar contra a borda); o resto igual a 4.13.5. Drone: destino fora,
  Pedra ou ocupado → fica, sem evento.
- **Diferença**: mantém "pega o mais perto e solta"; perde a escolha da casa.
- **Solucionador**: some o fator do alvo (até 24×): resolve as duas pendências do P22. Contratos
  iguais (`reach` = zona, `max_dmg` 1).
- **Afeta** (se escolhida): RULES 2.6.8, 2.7, 4.13, 8; `test_et_varginha.gd`, `test_et_interface.gd`;
  `et_1..3.json` (`tx`/`ty`); CARTOES; interface (some o 2º toque).
- **Ultimate na carta**: o ET girando o invasor num arco de luz por cima da cabeça, para o lado oposto.

### 4.3 Opção 3 — "Solta à frente" (direcional) · MUDANÇA DE REGRA se escolhida

Cartão (61): `ET de Varginha: pega o invasor mais perto e solta 2 à frente.`

- **Efeito**: o ET vira direcional (0–3), sem `target`; destino = ET + 2 × direção. Fora do grid ou
  Pedra → Bateu; o resto igual a 4.13.5.
- **Solucionador**: 4 direções no lugar de até 24 alvos; `idle_` como os direcionais.
- **Afeta**: o mesmo da opção 2, mais a seta e o "toque para girar".
- **Ultimate na carta**: o ET apontando o dedo longo; feixe em arco para a frente.

### 4.4 Recomendação (ET)

**Opção 1, manter.** A regra está testada e é a mais clara ("solta onde você marcar"); o vermelho é
só arte. A 2 só vale se o desempenho do P22 travar fases com ET ou se o Marco quiser tirar o 2º toque.

---

## 5. Ordem global se as recomendações entrarem

Fase 0: período → rio sujo → escudos → pegadas (Curupira) → **marca (Caipora)** → **dança (Boi)**.
Ações: **1 Cuca**, 2 Mula, 3 Caramelo, 4 Cobra, 5 ET, 6 Boto, 7 Saci, 8 Batatão, 9 Boitatá,
10 Galafuz, 11 Iara, 12 Lobisomem, 13 Mãe-de-Ouro, depois **os pares do Boi**. A sequência relativa
dos 12 + ET não muda: nenhuma resolução antiga muda.

### 5.1 Casos de exemplo das opções novas recomendadas

Só para tornar a regra concreta; a lista completa (≥ 8 por mecânica) sai com o texto da RULES depois
da escolha. Os 12 casos da Cuca opção 1 estão em PROPOSTA_CUCA §7 (com a ordem renumerada).
Notação: mapa todo Mata; `(x,y)`; Poder 1, dia. `k` Caipora, `b` Boi, `c` Caramelo, `s` Saci;
`T` Tratorzão, `L` Lenhador, `R` Grileiro, `I` Influencer, `D` drone.

**Caipora 1 — básico**
```
......
......
c..T..     c (0,2) dir 1 · T (3,2)
...k..     k (3,3): T a 1
.s....     s (1,4): diagonal (2,3),(3,2)
......
```
Fase 0: `mark` T. Caramelo: `hit` T 2 (1+1, vida 1) → `firm`. Saci: `hit` T 2 → `defeat`. **Vitória.**
Sem a Caipora: `hit` 1 → `firm` → Saci `hit` 1 → T com 1, derrota.

**Caipora 1 — maior vida vence a distância; drone ignorado**
```
......
......
..kD..     k (2,2) · D (3,2) a 1 (não é terrestre)
..L.T.     L (2,3) a 1, vida 1 · T (4,3) a 3, vida 3
......
......
```
Fase 0: `mark` T (maior vida), não L nem D.

**Caipora 1 — escudo absorve 1 do total**
```
......
.IT...     I (1,1) id 1 · T (2,1) id 2: escudo do I
......
....s.     s (4,3): diagonal (3,2),(2,1)
..k...     k (2,4): T a 3; I a 4 (fora)
......
```
Fase 0: `shield` T, `mark` T. Saci: `shield_block` → `hit` T 1 (2 − 1, vida 2). Sem a Caipora: só
`shield_block`.

**Boi 1 — o Caramelo age depois do Saci**
```
s.....     s (0,0): diagonal (1,1),(2,2)
......
..R...     R (2,2), vida 2
......
...b..     b (3,4): diagonais (2,3),(4,3),(2,5),(4,5)
..c...     c (2,5) dir 0
```
Fase 0: `dance` `cells: [(2,5)]`. Saci: `hit` R 1 (vida 1). Caramelo (por último): `hit` R 1 → `defeat`.
**Vitória.** Sem o Boi: Caramelo `hit` R 1 → `move` (2,2)→(2,1); Saci não acha ninguém; derrota.

**Boi 1 — dois pares mantêm a ordem global entre eles**: Boi (2,2), Mula (1,1), Saci (3,3) →
`dance` `cells: [(1,1),(3,3)]`; os outros agem na vez deles; no fim, Mula e depois Saci.

**Boi 1 — passivo não dança**: Boi (2,2), Curupira (1,1) → `dance` `cells: []`; nada muda.

---

## 6. Decisão pedida ao Marco

| Personagem | Opção recomendada | Alternativas | O que mais decidir |
| --- | --- | --- | --- |
| Cuca (paga) | **1. "Vira sapo!"** (confirma a decisão de 2026-12-09) | 2. Brejo da Cuca (terreno, zero dano, solucionador mais caro) · 3. Quem não dorme (1 fixo em quem se mexeu) | regra de qualidade 10.9 "outra rota" (rec.: sim); `GUARDIAN_ORDER` no fim, depois de `mae_de_ouro` (rec.) ou depois de `curupira`; preço (MD4: R$ 14,90) |
| Caipora (temporada) | **1. Caçador marcado** (+1 nos golpes no mais forte) | 2. Encurralado (`2 × P` em quem está sem saída) | — |
| Boi-bumbá (temporada) | **1. Chama pra dançar** (par na diagonal age por último) | 2. Bis! (par age de novo) · 3. Chifrada (1º à frente, sem empurrar) | exceção ao D10 só com o Boi na mão (necessária para a 1) |
| ET de Varginha (temporada) | **1. Manter o raio trator** | 2. Joga do outro lado · 3. Solta à frente (as duas são MUDANÇA DE REGRA) | cor do círculo do alvo (rec.: branco ou ciano) |

---

## 7. Prompt proposto (não adicionado ao `docs/PROMPTS.md`)

Próximo número livre: **P64**. Só para a Cuca; Caipora, Boi e ET ganham prompt depois da escolha e
de uma temporada agendada.

```
## P64 — Cuca: "Vira sapo!" (guardiã paga, sandbox)

**Agentes:** `designer-regras` (Opus) → `solver-engineer` (Opus) → `test-writer` (Sonnet) →
`dev-gdscript` (Sonnet) → `level-designer` (Sonnet) → `/gate-validacao` → `revisor` (Opus) →
`doc-keeper` (Haiku)
**Depende de:** OK-E7 (P41) e a escolha do Marco na PROPOSTA_HABILIDADES §6 · base: PROPOSTA_CUCA §6–§7

### Tarefas
1. designer-regras: RULES 4.14 (texto da PROPOSTA_CUCA §6 com os ajustes da PROPOSTA_HABILIDADES §1.1),
   3.2 com a renumeração (Cuca 1 … Mãe-de-Ouro 13), 5.3.5, 8 (`frog`), 10.9 "Cuca, outra rota";
   PROGRESSAO §15 (`PAID_GUARDIANS`, `PRICE_LABELS`, `GUARDIAN_ORDER` no fim); CARTOES (cartão);
   DECISOES com a renumeração e os testes afetados.
2. solver-engineer: tetos com o tipo efetivo (sapo), `reach_`/`touch_`/`max_dmg_`/`never_clears_cuca`,
   estado `frog` em `copy_from`/`reset`; bench com Cuca + 3 guardiões.
3. test-writer: ≥ 30 casos (os 12 da PROPOSTA_CUCA §7 e os contratos); falhando antes do código.
4. dev-gdscript: `act_cuca`, estado sapo, `guardians.gd` (`order` renumerado, sem mudar a sequência),
   Economy, compra falsa como a do Curupira.
5. level-designer: `data/levels/sandbox/cuca_1.json` e `cuca_2.json`, mão = par + 1, passando na 10.9.

### Não fazer
Cuca na campanha, Treino, Infinito, Desafio ou banco; compra real; arte pela fila; mudar as 70 fases.

### Pronto quando
- [ ] `GATE: OK`; `validate` igual nas 70 fases e com as 2 sandbox; goldens e hash iguais
- [ ] revisor `APROVADO`; STATUS e CHANGELOG atualizados
```
