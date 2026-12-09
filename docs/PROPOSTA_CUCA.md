# Proposta: Cuca, guardiã paga

Decidido pelo Marco em 2026-12-09: opção A, "Vira sapo!"; ordem de ação 1ª; sapo não leva dano; Influencer virado sapo perde os escudos; Poder 1 fixo para guardiões sem efeito de Poder; preço, raridade e cor ficam para depois; emprestada nas fases, nunca no banco/Infinito/Desafio; implementação só depois do lote A do Cap. 2 e passa pelo solver-engineer antes dos testes.

2026-12-09 · `designer-regras` · **Proposta para aprovação do Marco. Nada aqui foi implementado.**
`docs/RULES.md` (v1.11), `docs/PROGRESSAO.md`, `docs/DECISOES.md`, código e fases continuam como estão.
A RULES só muda depois do "aprovado" do Marco.

Base: RULES §2–§4 e tabela 3.2; PROGRESSAO §15 (Curupira pago, "emprestado nas fases"); PLANO_EVOLUCAO
§1.6–§1.8, R4, R8, D8; ANALISE_JOGABILIDADE §4–§6 e §9; `scripts/data/guardians.gd`.

Restrições do Marco (fixas): dá para vencer tudo sem pagar · nada de pay-to-win · **só o Caramelo
empurra** (R4: nenhum guardião novo move invasor) · determinística e verificável pelo solucionador ·
habilidade distinta e memorável · ação rápida, clara e bonita.

---

## 1. Folclore e por que ela "guarda"

A Cuca da lenda é a **bruxa-jacaré** da cantiga de ninar ("Nana, neném, que a Cuca vem pegar"):
vem buscar quem faz arte à noite. Arte aprovada: original, capuz azul, cajado, lamparina e cabaça
(nada do Sítio/TV).

Gancho proposto (decisão D7): **"Fez bagunça na mata? A Cuca vem pegar."** Ela não virou boazinha:
continua a bruxa ranzinza, mas detesta barulho na mata dela. Motosserra, trator, drone e live são
exatamente o que a acorda. Ela não protege ninguém por carinho: ela **castiga quem faz barulho**.

## 2. Três opções de habilidade

As três agem sem mover ninguém (R4) e usam a **zona padrão** do jogo: casas a distância de Manhattan
1 a 3, dentro do grid, sem Pedra (a mesma do Boto e do ET). Nada bloqueia a zona.

### Opção A — "Vira sapo!" (feitiço) · **recomendada**

Frase do cartão: **"A Cuca transforma em sapo o invasor especial mais perto."**

Regras:
1. **Candidatos**: invasores vivos com regra especial que ainda não são sapo: Tratorzão (firme),
   Turista (desliza), Garimpeiro (suja rio), Influencer (escudos), drone (voa). Lenhador e Grileiro
   nunca são escolhidos (não têm o que perder).
2. **Alvo**: o candidato de menor distância de Manhattan até a Cuca, se ≤ 3. Empate: ordem de leitura
   (casa atual). Sem candidato: só o `act`.
3. **Sapo** (até o fim da resolução): o mesmo invasor, na mesma casa, com a mesma vida, o mesmo escudo
   e o mesmo `id`; conta para a vitória. Passa a seguir só as regras de invasor terrestre comum
   (como o Grileiro): move 1 casa, não desliza, não é firme, não voa, não suja rio ao entrar.
4. Por tipo:
   - **Tratorzão**: deixa de ser firme. Latido empurra (Bateu, rio, fogo, pegada), Cobra puxa, ET solta.
   - **Turista**: para na 1ª casa (não desliza mais).
   - **Garimpeiro**: a sujeira já feita fica (5.1.5); os rios em que ele entrar depois **não** sujam.
   - **Influencer**: logo depois do `frog`, os escudos não gastos que ele deu somem (`shield_lost`, na
     ordem da lista, como em 5.2.5). O escudo que ele mesmo tem fica. Se depois for derrotado, nada a mais.
   - **Drone**: cai na casa onde está, sem dano e sem evento extra. Vira terrestre: todos os guardiões o
     acertam, o latido o empurra, a Cobra o puxa. Em Rio passa a estar **na água** (sem `splash`, sem
     `dirty`, porque não entrou): a Iara afoga em rio limpo, Galafuz e Cobra acertam. Em pegada ou fogo:
     nada (não entrou).
5. **Sem dano**, em Poder nenhum. O Poder da Cuca não muda nada (como Curupira e ET), mas conta para as
   estrelas (seção 7).
6. Duas Cucas: na ordem dos posicionamentos; a segunda não escolhe quem já é sapo.
7. Posicionamento: terrestre (só Mata), não direcional, sem alvo, sem passivo.

Interações: é a única que muda a **regra** de um invasor. Abre combos que hoje não existem, todos
passando por outro guardião: trator empurrado para o rio (Caramelo + Iara), drone derrubado pelo
Lobisomem ou afogado pela Iara, Garimpeiro solto pelo ET (ou empurrado e depois puxado pela Cobra) em
rio limpo, Influencer sem escudos antes de qualquer golpe. Pedra, Trilha, guardiões, pegadas, fogo e rio
sujo não mudam a escolha.

Diferença para os 12 (+ ET): ninguém mexe no tipo do invasor. Ela não fere nem move: **prepara**. O
Caramelo continua o único que empurra, e ela o deixa empurrar o que antes não saía do lugar.

Risco:
- Fases atuais: **nenhuma muda** (ela não está em mão nenhuma; a renumeração da §4 mantém a sequência).
- Solucionador: **médio**. Estado novo no invasor (`frog`). Os tetos `max_dmg_X(power, etype)` hoje
  usam o tipo; com sapo, drone e trator passam a levar dano/empurrão de quem antes dava 0. Como a Cuca
  age primeiro, depois da ação dela os tipos ficam fixos até o fim: basta calcular os tetos com o
  **tipo do momento** depois dela (o `solver-engineer` precisa confirmar que a otimização 9 não usa o
  tipo inicial). Errar aqui corta solução válida, então é o ponto a revisar primeiro.
- Gerador/Infinito/Desafio: ela trata Garimpeiro diferente de Grileiro, o que quebra a premissa do
  `_dirt_decides` (RULES 4.10 item 11). Fases dela **feitas à mão**; fora do Infinito e do Desafio.
- Regra 5.3.5 ("fase com drone precisa de Saci ou Batatão") deixa de valer com a Cuca na mão; o
  validador já confere por busca, só o texto muda.

Animação e som (por código, ≤ 0,6 s em 1×):
- 0,15 s: a Cuca ergue o cajado; a lamparina acende (`modulate` amarelo e volta).
- 0,25 s: uma bolha verde sai da cabaça e vai em arco até o alvo (tween de posição com curva).
- 0,1 s: "puf" (nuvem que cresce e some); o alvo encolhe para 0,8 e volta com o **selo de sapo**
  (ícone pequeno) e tom esverdeado. Drone: desce 8 px e a sombra some.
- Som: "plim" de feitiço na bolha + "croac" no puf. Floater `Virou sapo!` no alvo.
- Arte nova: só **1 ícone de sapo** sobreposto (serve para todos os invasores) + a bolha/puf
  desenhados por código.

Custo: **médio** (estado novo no invasor, leitura do tipo em ~6 pontos, contrato dos tetos,
renumeração, ~30 testes, 2 fases sandbox).

### Opção B — "Quem ficou sozinho" (cantiga)

Frase: **"Papai foi na roça, mamãe foi trabalhar: quem ficou sozinho, a Cuca pega."**

Regras:
1. Ordem **13** (depois da Mãe-de-Ouro), sem renumerar ninguém.
2. No começo da ação, fixa a lista dos invasores **terrestres** vivos na zona que estão **sozinhos**:
   nenhum outro invasor vivo (de qualquer tipo, inclusive drone) nas 8 casas vizinhas (Chebyshev 1).
   Ordem de leitura. A lista não muda no meio da ação (sem cascata).
3. Cada um leva `2 × P` (`hit`, `source: "cuca"`). Escudo absorve 1. Drone: nunca.
4. Não move, não deixa fogo, não lê rio sujo nem pegada.

Interações: é o **contrário do Boto** (ele quer grupos, ela quer isolados). O latido que separa
invasores e as derrotas de quem age antes criam "sozinhos". Pedra, rio, guardião: não importam.

Diferença: condição nova (relação entre invasores, não com o guardião). Mas é **mais uma que fere em
área perto do fim**, ao lado de Lobisomem e Mãe-de-Ouro (a dupla já dominante, ANALISE §4.3).

Risco: fases atuais nada; solucionador baixo (`reach` = zona, teto `2P` terrestre e 0 no drone,
`touch` = lista do item 2, sem `never_clears_`); gerador ok (mais dano antes só cria mais sozinhos:
monótono). Pay-to-win: **médio** (dano `2P` em vários, cresce com Poder). Leitura: depende do estado
final, difícil de prever no posicionamento.

Animação/som: a lamparina acende e um círculo de luz passa por cada sozinho; mordida (escala rápida
de uma bocarra de jacaré) e `-2P`. Som: duas notas cantaroladas da cantiga + estalo de mandíbula.

Custo: **baixo a médio**.

### Opção C — "Bote do jacaré" (anfíbia)

Frase: **"A Cuca fica na terra ou na água e morde o invasor mais forte."**

Regras:
1. **Anfíbia**: única que pode ficar em Mata **ou** Rio (muda 2.2 e as mensagens 2.6.4/2.6.5).
2. Ordem 13 (última).
3. Alvo: o invasor terrestre vivo de **maior vida atual** a Manhattan ≤ 2 (empate: mais perto,
   depois ordem de leitura). Leva `2 × P`; se a Cuca e o alvo estão os dois em Rio, `3 × P`.

Interações: anti-Tratorzão. Rio importa (bote na água). Não move ninguém.

Diferença: posicionamento anfíbio e alvo por "mais vida" (a Mãe-de-Ouro pega o mais fraco).

Risco: fases atuais nada; solucionador médio (casas de posicionamento novas; teto `3P`); gerador
**não** monótono (mais dano antes troca o alvo). Pay-to-win: **alto**: é força bruta e resolve o
trator ("3 golpes") sozinha com Poder 1 em vários mapas; um pago assim vira atalho.

Animação/som: a Cuca afunda e salta (tween y), bocarra fecha no alvo, splash se for na água. Som:
estalo de mandíbula + respingo.

Custo: **médio**.

### Comparação

| | A. Vira sapo | B. Sozinho | C. Bote |
| --- | --- | --- | --- |
| Memorável | **alta** (bruxa → sapo) | média | média |
| Distinta dos 12 | **única** (muda regra de invasor) | condição nova, mas área de dano | anfíbia, mas dano em alvo |
| Força | variedade: abre jogadas novas, 0 de dano | dano `2P` em vários | dano `2P`/`3P` em 1 |
| Pay-to-win | **baixo** (Poder sem efeito) | médio | alto |
| Caramelo | **reforça** (trator e drone empurráveis) | reforça pouco | não |
| Prévia "Sozinho, faria isto" | **exata** (age primeiro: o que mostra é o que acontece) | não dá para prever | quase exata |
| Solucionador | médio (tetos por tipo) | baixo | médio |
| Custo | médio | baixo-médio | médio |

## 3. Recomendação: Opção A, "Vira sapo!"

1. É a mais memorável e a mais "bruxa": a cena da bolha da cabaça e do sapo explica a regra sozinha.
2. É forte do jeito certo: desfaz as regras que mais travam (trator que não sai, drone que só Saci e
   Batatão acertam, escudos), mas **não tira vida de ninguém**. A força está no que ela libera nos outros.
3. Não é pay-to-win por construção: o Poder dela não muda nada, então pagar e evoluir não dá vantagem
   nenhuma na resolução.
4. Respeita R4 e põe o Caramelo no centro: o combo-assinatura é "Cuca enfeitiça, Caramelo empurra".
5. Agindo primeiro, a prévia mostra exatamente quem vira sapo: clara no celular.

Variante para decidir (D3): "o sapo leva `P`" (feitiço que também fere). Mais "forte", mas volta o
risco de pay-to-win e de sobreposição com quem fere. Recomendo **sem dano**.

## 4. Ordem de ação

**Ordem 1** (antes da Mula), com renumeração no padrão do P22: Cuca 1, Mula 2, Caramelo 3, Cobra 4,
ET 5, Boto 6, Saci 7, Batatão 8, Boitatá 9, Galafuz 10, Iara 11, Lobisomem 12, Mãe-de-Ouro 13. A
sequência relativa dos antigos não muda: nenhuma resolução antiga muda; só os `order` de
`guardians.gd` e os títulos da RULES.

Por que primeiro: todos os outros precisam ver o sapo (Mula fere o drone sapo, Caramelo empurra o
trator sapo, Cobra puxa, ET solta). Ela não depende de ninguém, então agir depois só perderia combos.

Alternativa sem renumerar: última etapa da fase 0 (depois das pegadas). Dá **o mesmo resultado** (nada
age entre as duas), mas ela apareceria como "P" junto do Curupira, sem número. Recomendo a ordem 1: o
jogador vê "1º: Cuca".

## 5. Economia paga sem pay-to-win

| Modelo | Como | A favor | Contra |
| --- | --- | --- | --- |
| E1. Emprestada nas fases (igual ao Curupira, PROGRESSAO §15) | toda fase com ela na mão é jogável com ela emprestada; pagar deixa "sua" (coleção, nível, fragmentos) | já existe, testado; nenhuma fase exige pagamento | "um pago fraco frustra quem compra" (ANALISE §6.4) |
| E2. Força = variedade | habilidade sem dano e Poder sem efeito (Opção A) | pagar nunca vence nada sozinho | precisa vender como personagem, não como poder |
| E3. Só em modo opcional | aparece só num modo à parte (ex.: "Noite da Cuca") | campanha intocada | se só quem paga entra no modo, é conteúdo trancado por dinheiro |

**Recomendo E1 + E2**, com estas regras:
1. `PAID_GUARDIANS = ["curupira", "cuca"]`; preço de exibição a definir (o do Curupira é proposta
   `R$ 4,90`); compra falsa como hoje (§15.5).
2. Ela aparece num conjunto pequeno de fases feitas à mão (proposta: **"Noite da Cuca"**, 6 fases,
   sempre `"period": "noite"` só pelo clima), abertas para todos, com ela **emprestada**. Primeiro como
   sandbox (`data/levels/sandbox/cuca_*.json`); entra no jogo só na Etapa 7 (PLANO §1.8: nenhum guardião
   novo antes do lançamento).
3. Nunca no banco de equipe (ANALISE §6.2 regra 5), nunca no Infinito nem no Desafio (gerador, §2 A).
4. Toda fase com ela tem solução em Poder 1 com 3★ e ela emprestada (RULES 10.1, 10.6).
5. **Evoluir sem perder estrela** (D6): como o Poder dela não muda nada, evoluir hoje só tiraria
   estrelas (seção 7: Poder > 1 → no máximo ★). Proposta: guardiões cujo Poder não tem efeito
   (Curupira, ET, Cuca) resolvem sempre em Poder 1; o nível fica só de coleção. É mudança na
   PROGRESSAO §8 e corrige o mesmo problema que já existe no Curupira comprado.
6. O que quem compra ganha: ela como sua (tela Guardiões, retrato, nível e estrelas de guardião) e,
   quando houver, cosméticos. Nunca solução que quem não paga não tem.

## 6. Regra proposta (texto para a RULES depois da aprovação)

**4.14 Cuca — vira sapo (ordem 1)** · paga, raridade a definir (proposta: Mítico), id `cuca`.
Terrestre (só Mata), não direcional, sem passivo, sem `target`.
1. **Zona** = casas a Manhattan 1–3 da Cuca, dentro do grid, sem Pedra, em ordem de leitura (0 a 24).
   Nada bloqueia nem desvia.
2. **Candidatos**: invasores vivos dos tipos `trator`, `turista`, `garimpeiro`, `influencer`, `drone`
   que não são sapo. **Alvo** = candidato de menor Manhattan até a Cuca, se ≤ 3; empate: ordem de
   leitura da casa atual. Sem alvo: só o `act`.
3. **Feitiço**: evento `frog` (`id`/`pos` = alvo, `cell` = casa da Cuca). O alvo ganha o estado
   **sapo** até o fim da resolução: mesma casa, vida, escudo e `id`; daí em diante é tratado como
   invasor terrestre comum: não é firme (3.4.1), não voa (5.3), não desliza (3.4.7), não suja rio ao
   entrar (3.4.6, 5.1.4). Drone sapo em Rio está na água (sem `splash`/`dirty` no feitiço).
4. **Influencer sapo**: logo depois do `frog`, um `shield_lost` por invasor que ainda tem escudo não
   gasto dado por ele, na ordem da lista (`id`). Derrota posterior dele não gera mais nada.
5. **Sem dano** em Poder nenhum; o Poder da Cuca não muda nada, mas conta para as estrelas (seção 7).
   Período não muda nada. Não move ninguém, não deixa fogo, não suja nem limpa rio, ignora pegadas.
6. **Duas Cucas**: na ordem dos posicionamentos; a segunda vê o sapo da primeira (não o escolhe).
7. **Eventos**: `act` (sempre; `cells` = zona) → `frog` → `shield_lost` (só Influencer).
8. **Alcance** (`reach_cells`, `act.cells`) = zona. Depende só do mapa e da casa da Cuca.
9. **Solucionador**: `reach_cuca` = zona (superconjunto: só o alvo muda; `shield_lost` fora do
   alcance não é dano, movimento nem derrota, como no Boto). `touch_cuca` = `[casa do alvo]` com a
   mesma função de escolha de `act_cuca`. `max_dmg_cuca` = 0 em todo tipo. `never_clears_cuca` = verdadeiro
   (nunca derrota). Estado `frog` copiado por `copy_from`/zerado por `reset`. Tetos dos outros guardiões
   com o **tipo efetivo** (sapo = terrestre comum). Fora do gerador, do Infinito e do Desafio.
10. **Interface**: letra provisória `CC`, cor azul do capuz `Color(0.25, 0.35, 0.80)`, grito
    `Vira sapo!`. Posicionar: `Cuca posicionada.` Prévia: zona + selo de sapo no alvo. Na resolução:
    `frog` mostra `Virou sapo!`; `act` sem `frog` logo depois mostra `Ninguém pra enfeitiçar!`. Sapo fica
    com o selo até o fim da resolução.

## 7. Casos de teste (Opção A, ordem renumerada da §4)

Cada caso: **mapa** (terreno) e **peças** lado a lado. Terreno: `.` Mata, `~` Rio, `#` Pedra.
Invasores (maiúsculas): `T` Tratorzão, `U` Turista, `G` Garimpeiro, `I` Influencer, `D` drone,
`L` Lenhador, `R` Grileiro. Guardiões (minúsculas): `k` Cuca, `c` Caramelo, `i` Iara, `w` Lobisomem,
`m` Mãe-de-Ouro, `e` ET, `u` Mula; `*` = alvo do ET. Coordenadas `(x,y)`. Poder 1, dia, salvo
indicação. "Sem a Cuca" = mesma fase e posições, sem ela.

**1. Básico: trator sapo bate na pedra**
```
mapa     peças
......   ......
......   ......
....#.   c..T..      c (0,2) dir 1 · T (3,2) · # (4,2)
......   ......
......   ..k...      k (2,4): Manhattan até T = 3
......   ......
```
`act` cuca → `frog` T → `act` caramelo → `hit` T 1 (vida 2) → `bump` T 1 (vida 1). **Derrota**, T com 1.
Sem a Cuca: `hit` (vida 2) → `firm`.

**2. Pedra não bloqueia a Cuca (só sai da zona)**
```
mapa     peças
.#....   k.D...      k (0,0) · # (1,0) · D (2,0)
......   ...w..      w (3,1)
......   ......
......   ......
......   ......
......   ......
```
`act` cuca (`cells` = 8 casas: a zona do canto sem a Pedra (1,0)) → `frog` D → `act` lobisomem →
`hit` D 1 (vida 0) → `defeat`. **Vitória**. Sem a Cuca: o Lobisomem não acerta drone, derrota.

**3. Guardião não bloqueia; turista sapo não desliza**
```
mapa     peças
......   ......
......   ......
......   ......
......   ..cU..      c (2,3) dir 1 · U (3,3)
......   .k....      k (1,4): Manhattan 3, com o Caramelo no caminho
......   ......
```
`frog` U → `hit` U 1 (vida 1) → `move` (3,3)→(4,3), fim do movimento. **Derrota**, U com 1.
Sem a Cuca: `move` (4,3), `move` (5,3), `bump` na borda → `defeat` → **vitória**. A Cuca nem sempre
ajuda: posicioná-la é escolha do jogador.

**4. Borda e limite de 3**
```
mapa     peças
......   k.....      k (0,0)
......   ...D..      D (3,1): distância 4, fora
......   .T....      T (1,2): distância 3
......   ......
......   ......
......   ......
```
`act` cuca com `cells` = (1,0),(2,0),(3,0),(0,1),(1,1),(2,1),(0,2),(1,2),(0,3) → `frog` T.
D continua drone. Derrota.

**5. Rio: drone sapo afogado**
```
mapa     peças
......   ......
....~.   ....i.      i (4,1) no Rio
....~.   ....D.      D (4,2) no Rio
....~.   ..k...      k (2,3)
......   ......
......   ......
```
`frog` D (sem `splash`, sem `dirty`) → `act` iara → `drown` D 2 → `defeat`. **Vitória**.
Sem a Cuca: a Iara ignora o drone, derrota.

**6. Garimpeiro sapo não suja o rio (ET + Iara)**
```
mapa     peças
......   ......
....~.   .G..i.      G (1,1) Mata · i (4,1)
....~.   k...*.      k (0,2) · alvo do ET (4,2)
....~.   ..e...      e (2,3)
......   ......
......   ......
```
Fase 0: nenhum `dirty` (G sem rio colado). `frog` G → `act` et → `abduct` G (1,1) → `drop`
(1,1)→(4,2) → `splash` (sem `dirty`) → `act` iara → `drown` G 2 → `defeat`. **Vitória**.
Sem a Cuca: `drop` → `dirty` (4,2) → `splash` → Iara: rio sujo, G colado nela → `hit` 1 (vida 1), derrota.

**7. Influencer sapo desfaz os escudos (combo Lobisomem + Mãe-de-Ouro)**
```
mapa     peças
......   ......
......   ..Lw..      L (2,1) id 2 · w (3,1)
......   ..IR..      I (2,2) id 1 · R (3,2) id 3
......   k.....      k (0,3): distância até I = 3
......   .....m      m (5,4)
......   ......
```
Fase 0: `shield` L, `shield` R. `frog` I → `shield_lost` L → `shield_lost` R → Lobisomem: `hit` L
(vida 0) `defeat` · `hit` I (vida 0) `defeat` (sem `shield_lost`) · `hit` R (vida 1) → Mãe-de-Ouro:
`hit` R → `defeat` → `gold`. **Vitória**.
Sem a Cuca: L leva só `shield_block`; I cai e tira o escudo de R; R cai pela Mãe; L sobra (fora da área
dela): derrota.

**8. Combo-assinatura: Cuca enfeitiça, Caramelo empurra, Iara afoga**
```
mapa     peças
......   .k....      k (1,0)
......   ......
..~...   cT....      c (0,2) dir 1 · T (1,2)
..~...   ......
..~...   ..i...      i (2,4) no Rio
......   ......
```
`frog` T → `hit` T 1 (vida 2) → `move` (1,2)→(2,2) → `splash` → `act` iara → `drown` T 2 → `defeat`.
**Vitória**. Sem a Cuca: `hit` → `firm`; a Iara não alcança T na Mata; derrota.

**9. Poder 2 (Bateu continua 1)**
Mapa e peças do caso 1, Poder 2. `frog` T → `hit` T 2 (vida 1) → `bump` T 1 (vida 0) → `defeat`.
**Vitória** (no máximo ★). Sem a Cuca: `hit` 2 (vida 1) → `firm`, derrota. O Poder da Cuca não muda
o `frog`.

**10. Empate e comuns ignorados**
```
mapa     peças
......   ......
......   ..L...      L (2,1): distância 1, não é candidato
......   ..k.U.      k (2,2) · U (4,2): distância 2
......   ......
......   ..D...      D (2,4): distância 2
......   ......
```
Empate em 2: pela leitura, (4,2) vem antes de (2,4) → `frog` U. D continua drone.

**11. Trator sapo no fogo da Mula**
```
mapa     peças
......   .k....      k (1,0)
......   ......
......   c.T...      c (0,2) dir 1 · T (2,2)
......   ......
......   ......
......   ...u..      u (3,5) dir 0
```
`frog` T → `act` mula, `fire_trail` (3,4),(3,3),(3,2),(3,1),(3,0) → `act` caramelo → `hit` T 1
(vida 2) → `move` (2,2)→(3,2) → `burn` T 1 (vida 1). Derrota com T em 1. Sem a Cuca: `hit` → `firm`,
vida 2.

**12. Sem candidato**
```
mapa     peças
......   ......
......   ......
......   ..kR..      k (2,2) · R (3,2)
......   ..L...      L (2,3)
......   ......
......   ......
```
Só o `act` da Cuca (floater `Ninguém pra enfeitiçar!`). Nenhum outro evento dela.

## 8. O que precisa da decisão do Marco

| # | Decisão | Recomendação |
| --- | --- | --- |
| D1 | Habilidade | **A, "Vira sapo!"** |
| D2 | Ordem | **1**, renumerando (alternativa: fim da fase 0) |
| D3 | O sapo também leva dano? | **Não** (força = variedade) |
| D4 | Modelo pago | **E1 + E2**: emprestada em toda fase dela; pagar dá posse, não vantagem |
| D5 | Onde ela aparece | "Noite da Cuca", 6 fases à mão; sandbox agora, jogo na Etapa 7; fora de banco, Infinito e Desafio |
| D6 | Evoluir guardião sem efeito de Poder (Curupira, ET, Cuca) | resolver sempre em Poder 1 (nível só de coleção), para comprar e evoluir nunca tirar estrela |
| D7 | Por que ela guarda | "Fez bagunça na mata? A Cuca vem pegar." |
| D8 | Influencer sapo perde os escudos que deu | sim |
| D9 | Raridade, preço, letra, cor, grito | Mítico · a definir (Curupira: `R$ 4,90` proposto) · `CC` · azul do capuz · `Vira sapo!` |

Depois do "aprovado": o `designer-regras` passa a §6 para a RULES (4.14, 3.2, 8) e registra em
`docs/DECISOES.md`; o `solver-engineer` confirma os tetos por tipo antes dos testes.
