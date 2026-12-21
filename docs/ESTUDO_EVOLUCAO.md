# Estudo de evolução — sinergias, chefes corrompidos e possível Arena 3x3

2026-12-20 · `designer-regras` (Opus) · **Estudo para decisão do Marco. Nada aqui é regra.**
`docs/RULES.md` (v1.14.1), `docs/PROGRESSAO.md`, `docs/PROMPTS.md`, código, fases, goldens e hash
continuam como estão. Nenhum prompt novo foi criado e nenhuma dependência mudou.

## Resumo (10 linhas)

1. O Puzzle continua o centro. A sinergia que ele já tem é real, mas passa quase toda por quem **move invasor** (Caramelo, Cobra, ET): 7 dos 12 guardiões só tiram vida e não preparam nada para outro (§1.4).
2. **Sinergia de regra nova no puzzle: não**, nem na campanha nem no Monte a equipe. **Sinergia percebida: sim**, como "Laços" com nome, lidos da lista de eventos. Eles reaproveitam os feitos e as parcerias do P43b e não tocam em `Rules.resolve` (§2.3).
3. Dos 5 exemplos do Marco, 2 já existem (Cobra → Iara; Curupira → Caramelo, este **pago**). Os outros 3 não têm estado em comum e só celebrariam a "soma". Saci + Lobisomem ainda **muda dia e noite** (§2.2).
4. **Arena 3x3: não aprovar agora.** Primeiro um teste de papel (custo zero de código), depois a R2. Se vier, recomendo o modelo **(b) com intenções abertas, sem sorte**, juntando o Duelo de Causos num modo só (§3, §4).
5. **Ecos Corrompidos: completam os chefes humanos**, como cópias feitas pelo vilão. No máximo 1 ou 2, depois do Rei e da Draga. O Saci vem primeiro; o Curupira fica fora da campanha porque é pago (§5).
6. Antes da R1 só se decidem direção e testes de papel; nada entra na fila. Arena, Laços e Ecos só depois da R2 (§10).

---

## 1. Diagnóstico do sistema atual

### 1.1 Premissas do pedido que não batem com o código

| O pedido supõe | O que existe | Fonte |
| --- | --- | --- |
| Cuca é um guardião do jogo | **Não está no código**: só a regra (RULES 4.14), a arte e a carta de prévia. Caipora e Boi-bumbá também. O único pago implementado é o **Curupira** | `scripts/progress/economy.gd:38` (`PAID_GUARDIANS = ["curupira"]`); RULES 4.14–4.16; DECISOES 2026-12-18 (e) |
| Ordem de ação única | A RULES 3.2 numera 1 acima do `guardians.gd` (Cuca 1 … Mãe 13 contra Mula 1 … Mãe 12). A **sequência relativa é igual** | RULES 3.2 (linhas 105–131); `scripts/data/guardians.gd:8-62` |
| ET faz parte do elenco | Tem regra, testes e carta, mas está **fora de `GUARDIAN_ORDER`**, portanto fora do perfil e da coleção | `economy.gd:29-32`; `data/cartas.json:160` |
| A auditoria mostra "uso nas soluções" | Ela registra se **a equipe resolve** a fase, não quantas soluções cada equipe tem. **Todas as equipes incluem o Caramelo**, e a rodada é anterior à mudança de c2-15 e c2-17 (commit 65a3f1c) | `reports/auditoria/equipes.gd:9, 31-40, 48-52` |
| Há pares de guardiões parecidos medidos | `quase_iguais.json` compara **fases**, não guardiões | `reports/auditoria/quase_iguais.json` |
| Existe base para marcar sinergia | **Não há** campo, tag ou elemento (fogo, água) em guardião nem em carta | `guardians.gd:8-62`; `data/cartas.json` só tem camadas de arte |

### 1.2 Como as habilidades são implementadas (pergunta 1)

- Cada guardião é uma linha do dicionário `GUARDIANS` (`guardians.gd:8-62`) com `order`, `aquatic`,
  `directional`, `passive`, `enabled` (e `targeted` só no ET). As regras leem só esses campos
  (`scripts/rules.gd:56, 85-87, 153, 179`).
- A habilidade é uma função `act_<id>` em `scripts/rules/actions.gd` (ex.: `act_caramelo` :99,
  `act_iara` :780), com o alcance em `reach_<id>`. O dano é **multiplicador × P** dentro de cada
  função. Nenhum guardião tem atributo numérico além do Poder (`state.gd:91-95`).
- O efeito sai como lista de eventos (`hit`, `move`, `drown`, `bump`…), que a interface anima
  (`scripts/ui/event_fx.gd`).

### 1.3 Ordem de execução (pergunta 2)

1. Fase 0: rio sujo, escudos, pegadas (`rules.gd:285-305`).
2. Ações dos guardiões na ordem fixa; dois do mesmo tipo agem na ordem dos posicionamentos (`rules.gd:240-245`).
3. Vitória quando não sobra invasor (`rules.gd:274-278`).

**Invasores não têm turno.** O ambiente age dentro do movimento (`state.gd:185-207`): Bateu → pegada (Tonto) → entra → fogo (Queimou) → rio (sujar, `splash`). Alcance e alvo são calculados na hora da ação, e quem cai libera a casa na hora (`state.gd:99-114`). O período (dia/noite) vem do JSON da fase e só o Lobisomem lê (`actions.gd:817`; RULES 6.5).

### 1.4 Habilidades que já interagem (pergunta 3)

Toda interação é "quem escreve estado → quem lê depois na ordem" (dossiê §3):

| Escreve | Estado | Lê |
| --- | --- | --- |
| Caramelo (empurra), Cobra (puxa), ET (solta) | posição nova | todos que agem depois (Saci, Batatão, Boitatá, Lobisomem, Boto, Mãe, Galafuz, Iara) |
| Caramelo, Cobra, ET | invasor no rio | Iara (2P) e Galafuz |
| Curupira (pegada), Mula (fogo) | casa marcada | quem é movido depois: Tonto ou Queimou |
| Garimpeiro movido | rio sujo | Iara (perde o afogamento) |
| Qualquer dano | vida menor | Mãe-de-Ouro (acerta quem tem vida ≤ P) |
| Qualquer derrota | casa livre, alvo some | movimento e alvos posteriores |
| Posição de todo guardião | parede | linha do Caramelo, Mula, Batatão e Curupira; Bateu em quem é empurrado contra ele |

Conclusão: **a sinergia do jogo é o movimento**. Saci, Batatão, Boitatá, Galafuz, Iara, Lobisomem e
Mãe-de-Ouro só mudam vida, vivo e escudo (`actions.gd:153-155, 246-249, 659-663, 783-790,
818-821, 892-896`). Entre eles a única "sinergia" possível é somar dano ou preparar a
Mãe-de-Ouro. A análise já tinha medido isso pelo outro lado: 7 guardiões rendem mais com o
empurrão do Caramelo (ANALISE_JOGABILIDADE §5.1).

### 1.5 Combinações mais usadas (pergunta 4)

Da auditoria de equipes (`resumo_equipes.txt`, `audit_equipes.csv`; resumo no dossiê §4):

- Equipes que resolvem mais fases: Caramelo + Lobisomem + Mãe-de-Ouro (16 das 21 de mão 3);
  Caramelo + Lobisomem e Caramelo + Mãe (14 cada, mão 2); Caramelo + Batatão + Mãe (14).
- Por guardião (de 47 fases): Mãe 33, Lobisomem 31, Saci 27, Batatão 26, Mula 24, Iara 18, Cobra 11,
  Curupira 7, Boitatá 6, Boto 5, Galafuz 5 (ANALISE §4.3).
- No elenco de lançamento, Caramelo + Saci vence 10 das 16 fases de mão 2 (ANALISE §6.1).
- Limites: a auditoria mede **cobertura** (a equipe resolve ou não), não frequência por solução;
  supõe todos liberados; não testa equipe sem o Caramelo; não cobre mão 4, ET, Cuca, Caipora e Boi.

### 1.6 Funções redundantes (pergunta 5)

| Grupo | Fato | Gravidade |
| --- | --- | --- |
| Caramelo × Mula | mesma linha (`actions.gd:161-162` chama `reach_caramelo`); um empurra, a outra deixa fogo | baixa: a Mula é a parceira do empurrão (ANALISE §4.4) |
| Dano em área sem estado | Saci, Batatão, Lobisomem, Mãe, Galafuz, Boitatá, Boto: só diferem em alcance e filtro | média: é o grupo que gera fases de "soma" |
| Galafuz ⊂ Iara | em rio limpo a Iara tira o dobro; Galafuz 5/47 | alta (ANALISE §4.3) |
| Lobisomem × Mãe | área em volta; juntos formam a equipe dominante | média: controlada pelo banco |
| Boto × ET | mesma busca do "mais perto" (`actions.gd:456-465` × `556-565`) | baixa (ET de temporada) |

### 1.7 Estrutura técnica para sinergias (pergunta 6)

- **Não existe** marcação de sinergia. Também não precisa: o que já existe basta para a sinergia **percebida**:
  - a lista de eventos do `resolve` (`rules.gd:235`), já processada por `EventFx.chain_indices`, que acende "Cadeia!" (`event_fx.gd:121-149`);
  - o `source` do `hit` (`state.gd:139-140`);
  - **`Feats.evaluate` e as parcerias do Álbum** (PROGRESSAO §20.8), funções puras sobre eventos, já especificadas para o P43b. São exatamente o gancho de "sinergia nomeada", sem tocar nas regras.
- Sinergia **de regra** (um guardião muda o número de outro) exigiria código novo em `rules.gd` e
  nos contratos do solucionador. Já há duas especificadas, só no sandbox: a Caipora (+1 no marcado,
  RULES 4.15) e o Boi-bumbá (par na diagonal age por último, RULES 4.16; plano B "+1", DECISOES
  2026-12-18 (d)). Elas são o lugar natural para medir se sinergia de regra agrada, antes de
  inventar outra.

### 1.8 O que serve a outro modo de combate (pergunta 7)

| Reaproveitável sem mexer | Amarrado à grade 6×6 |
| --- | --- |
| Tabelas de guardiões e invasores (nomes, cores, gritos, `enemies.gd`) | `actions.gd` inteiro (`Grid.SIZE`, `level["map"]`, `Vector2i`) |
| Economia, fragmentos, estrelas da carta, desbloqueios, pagos (`economy.gd`) | `ResolveState` (ocupação, pegadas, fogo, sujeira) |
| Perfil (`profile.gd`), energia, compra falsa | solucionador (`rules.gd:139-200`, 329+) |
| Carta animada, galeria, cerimônia (`guardian_card*.gd`, `card_tile.gd`) | `board.gd` (6×6 fixo) e a mini grade de alcance da carta (`guardian_card_data.gd:18-33`) |
| Sprites, vozes, `audio.gd`, tipografia | fases JSON e `level_loader.gd` |

### 1.9 Sinergia matemática × sinergia percebida

| | Matemática (solucionador) | Percebida (jogador) |
| --- | --- | --- |
| O que mede | uma ação muda o resultado de outra ("o empurrão muda outro guardião": 73%, `audit_resumo.txt:7-11`; "soma solo basta" em 16 de 53, ANALISE §2.3) | o jogador **vê** a causa: o invasor desliza, cai no rio, a Iara afoga |
| Equipe dominante | Caramelo + Lobisomem + Mãe é "forte" por **cobertura** (área grande + finalizadora), não por combo | o jogador lê "dois fortes", não "um prepara o outro" |
| Onde engana | a Mãe "interage" com todos (lê a vida), mas para o jogador é só "acabou o serviço" | o COMBO antigo comemorava soma; o P36 corrigiu para "Cadeia!" honesto (DECISOES P36 (4)) |
| Lição | o solucionador prova dependência; não prova que o jogador notou | sinergia que o jogador não nota não vende nem diverte: precisa de **nome e marca na tela** |

O mais barato que o jogo pode ganhar aqui é **dar nome à sinergia que já existe**, não criar outra.

---

## 2. Sinergias propostas

### 2.1 Três tipos, e onde cada um pode viver

| Tipo | O que é | Campanha (70) | Monte a equipe | Arena | Sandbox |
| --- | --- | --- | --- | --- | --- |
| **De regra** | um guardião muda o número ou a regra de outro (ex.: +1, "age por último") | **proibido** (o pedido e a garantia dos goldens) | **não**: o P39b proíbe mudar `rules.gd` (o validador usa uma cópia da fase com `hand` = equipe), e a mesma jogada daria resultados diferentes em dois modos com o mesmo tabuleiro | sim (motor próprio, §4) | já existe (Caipora, Boi) |
| **Emergente** | sai das regras atuais (empurra → rio → afoga) | já existe | já existe | sai das regras da Arena | — |
| **Nomeada (percebida)** | a interface reconhece um padrão de eventos e dá nome, selo e Álbum | sim, só interface | sim | sim | não (feitos não contam no sandbox, §20.8 item 3) |

### 2.2 Os 5 exemplos do Marco

Marcas: **[PAGO]** = guardião pago (risco de vantagem paga) · **[PERÍODO]** = muda dia e noite = MUDANÇA DE REGRA.

| Exemplo | Já interage hoje? | No puzzle | Na Arena |
| --- | --- | --- | --- |
| Saci + Lobisomem (Saci faz "noite") **[PERÍODO]** | não: os dois só tiram vida | **não**. O período é da fase (RULES 6.5) e só o Lobisomem lê. Mudar no meio da resolução muda a regra, a tela (grid escuro) e o solucionador. Pior: Saci + Lobisomem é o molde da c3-03, citada como fase de "soma" (ANALISE §3.2, item 6); dar nome a isso celebraria o defeito | não no protótipo; a noite vem da arena (rodadas fixas, §4) e não de outro guardião |
| Iara + Cobra Grande | **sim**: a Cobra puxa para o rio, a Iara afoga (`actions.gd:370` → `:787`); é o feito `cobra:ouro` (§20.8) | **sim, como Laço** ("Puxa e afoga"), sem regra nova | sim, emergente (sinergia S2) |
| Boitatá + Batatão (fogo) | não: nenhum dos dois deixa estado | **não**. Criar "a bola acende a trilha" é regra nova nas fases do Cap. 1 onde os dois aparecem. A sinergia de fogo **real** é Mula → Caramelo (fogo + empurrão = Queimou, parceria `mula`) | não no protótipo (o Boitatá depende de trilha) |
| Curupira + Caramelo **[PAGO]** | **sim**: pegada → Tonto (`parceria:curupira`) | sim, como Laço, porque ele é **emprestado a todos** nas 7 fases dele (PROGRESSAO §15.3). Nunca no banco, então nunca aparece no Monte a equipe | fora do protótipo; pago só com números iguais, emprestado a todos (§4.9) |
| Boto + Iara | não: o Boto não move ninguém (o encantado só bate nos vizinhos) | **não**: seria soma | não |

Resultado: 2 dos 5 já são sinergias de verdade e só precisam de nome. Os outros 3 precisariam
de regra nova e repetiriam o padrão que a ANALISE pediu para tirar.

### 2.3 Proposta para o puzzle: Laços (sinergia nomeada)

**Laço** = padrão de eventos de uma resolução que mostra um guardião preparando outro. É uma função pura
sobre `(level, placements, events)`, no vocabulário da PROGRESSAO §20.8 (trecho, "antes",
"seguido de"). Não lê perfil nem relógio, e não muda nenhum evento.

| Família | Laço | Condição exata | Já existe? |
| --- | --- | --- | --- |
| Dupla | Parcerias do Caramelo (11) | `move` no trecho do Caramelo e, depois, `defeat` no trecho de X; Curupira = `tonto` no trecho do Caramelo **[PAGO]**; Mula = `burn` no trecho do Caramelo | sim, §20.8 |
| Dupla | **Puxa e afoga** | `pull` e depois `defeat` no trecho de `iara` ou `galafuz` | sim = `cobra:ouro` |
| Dupla | **Golpe de ouro** (novo) | invasor cuja vida **no início** era maior que o Poder da Mãe-de-Ouro sofre `defeat` no trecho de `mae_de_ouro` (sem dano anterior, ela não o acertaria) | não |
| Ambiente | **Banho forçado** | `drown` de um invasor que teve `splash` antes | sim = `iara:ouro` |
| Ambiente | **Pro fogo** | `defeat` no trecho do Boitatá de um invasor que teve `move` antes | sim = `boitata:ouro` |
| Ambiente | **Bateu!** | `bump` no trecho do Caramelo | sim = `caramelo:prata` |
| Sequência | **Corrente** (novo) | o mesmo invasor tem `move`/`pull`/`drop` no trecho de A, depois `hit` ou `drown` no trecho de B ≠ A, depois `defeat` no trecho de C, com C ≠ A e C ≠ B | não |

Só 2 laços são novos; os outros são feitos já especificados, agora agrupados e com nome. Limite
conhecido da "Corrente": sem rodar a resolução de novo, ela não prova que o golpe de B dependia do movimento.
Por isso ela é só selo, sem recompensa.

### 2.4 Como aparece e quando ativa

- **No tabuleiro**: quando o evento que fecha um laço sai, o rótulo "Cadeia!" (`event_fx.gd:121-135`)
  é trocado pelo nome do laço. Isso vale em **toda** resolução, vitória ou derrota, porque ensina.
- **Na carta** (verso, CARTOES §11.1): uma faixa `Laços` abaixo dos feitos, com até 4 miniaturas
  redondas dos parceiros. Ficam apagadas até o laço sair numa vitória. A frente da carta não muda.
- **No resultado**: `Laço novo: Banho forçado`, na mesma fila das linhas de feito (§20.8 item 4).
- **No Monte a equipe**: na escolha do banco, cada carta mostra **só os laços que o jogador já
  conseguiu** com os outros do banco. Os que ainda não saíram não aparecem, para não entregar a fase.
- **Quando conta para o Álbum**: só em vitória, nos mesmos modos do §20.8 item 3 (campanha e Treino
  na Progressão, Desafio, Infinito; nunca sandbox, modo Teste nem perfil `read_only`); uma vez por perfil.

### 2.5 Limites de poder e balanceamento

1. **Poder zero**: nenhum laço muda dano, alcance, ordem, estrela ou solução. Teste de fronteira:
   `Rules.resolve`, goldens e hash de `determinism` iguais nas 70 fases.
2. Recompensa: os laços que já são feitos mantêm o pagamento do §20.8. **Os 2 novos dão só selo e
   Álbum, sem fragmento**, para não recalibrar a simulação do P43c (PROGRESSAO §22.9).
3. Nada pago escreve laço (§20.8 item 5). `parceria:curupira` só sai onde ele está emprestado a
   todos, então quem não pagou também consegue.
4. Balanceamento de jogo: nenhum, porque não há efeito. O risco é de **leitura** (selo demais
   polui a resolução): no máximo 1 selo por evento e 3 por resolução; os outros vão só para o resultado.

### 2.6 Monte a equipe, Arena ou os dois?

- **Monte a equipe: só Laços (nomeados).** A sinergia matemática por equipe já está na regra de qualidade
  do PLANO §6, Etapa 5, item 4 ("os eventos-chave diferem entre equipes"). Um laço que só uma
  equipe do banco consegue é a forma de o jogador **sentir** essa diferença.
- **Arena: sinergias que saem das regras dela** (§4.6), com selo igual ao dos Laços e com "Combina
  com" impresso na carta. Lá não existe fase da campanha para proteger.
- **Nos dois**: o nome e o selo de cada laço são os mesmos, para o jogador reconhecer "Banho
  forçado" no puzzle e na Arena.

---

## 3. Comparativo Puzzle x Arena 3x3 x Híbrido

**B entra só como referência; não é recomendado.**

| Critério | A. Puzzle + Laços | B. Arena 3x3 como jogo principal (referência) | C. Híbrido: campanha + modo Arena |
| --- | --- | --- | --- |
| Experiência | uma jogada pensada, RESOLVER, "momento esperto" | combate de rodadas, equipe, alvo | os dois, com as mesmas cartas |
| Complexidade de regra | nenhuma nova | sistema inteiro novo (vida de guardião, IA, rodadas) | o de B, mas pequeno e isolado |
| Custo (§7) | ~1 prompt | refazer o jogo | ~5 prompts depois da R2 |
| Reuso de código | total | dados, economia, cartas, arte; **o motor, o solucionador e as 70 fases viram legado** | dados, economia, cartas, arte; motor próprio pequeno |
| Balanceamento | sem risco novo | contínuo, para sempre (vida, dano e IA de cada guardião) | limitado a 6 guardiões e ~15 encontros validados por busca completa |
| Retenção (hipótese) | sobe se o jogador nota as cadeias (medir na R2) | pode ter sessões repetíveis, mas sem sorte vira "achei a resposta, acabou" | segunda razão para voltar; hipótese a medir no papel |
| Potencial comercial (hipótese) | coleção e Álbum dão razão para as cartas | gênero cheio e caro; tende a pedir PvP e sorte, que o projeto recusa | mais vitrine para as cartas (cosmético), sem vender força |
| Expansão | chefes, capítulos, Laços | guardião novo = rebalancear tudo | guardião novo entra no puzzle e, se fizer sentido, na Arena |
| Determinismo e validação | total | só se não houver sorte; o projeto perde o seu diferencial (prova por solucionador) | total (busca completa, §4.8) |
| O que se perderia | — | a identidade do puzzle, 4 meses de fases e o solucionador como garantia | foco: dois jogos para um dev solo |

**B, só referência**: ganharia sessões repetíveis, um uso mais direto para as cartas e um caminho
para PvP. Perderia a identidade aprovada (D10, PLANO §4: "invasor que anda sozinho / turnos" fora), a
garantia "toda fase vencível em Poder 1 sem pagar" e o trabalho já validado.

### 3.1 Arena x Duelo de Causos (PROPOSTA_CHEFES_E_MODO §D1)

| | Duelo de Causos | Arena (b) deste estudo |
| --- | --- | --- |
| Peça | carta (Força fixa) | carta + casa numa mesa 3×3 |
| Decisão | qual carta jogar em cada rodada | quem usa o Causo em cada rodada + onde cada um fica |
| Informação | fila do chefe aberta | intenções dos invasores abertas |
| Liga com o puzzle | fraca: "Late = manda a carta para o fim da fila" é uma abstração | forte: empurra para o rio, a Iara afoga, ordem fixa igual |
| Custo | menor (uma tela, sem mesa) | um pouco maior (mesa 3×3, vida) |
| Risco | raso, "conta de cabeça" (§D1, contras) | o mesmo, um pouco menor (mais estado) |

**Recomendação: juntar.** Os dois disputam o mesmo lugar ("o modo diferente que mostra as cartas")
e as virtudes do Duelo (tudo aberto, mão dada, Força igual para todos, validador total) entram na
Arena. **Não construir os dois.** O teste de papel (§4.10) decide: se o Duelo puro divertir mais
que a Arena, fica o Duelo, e a Arena é descartada.

---

## 4. Protótipo conceitual de Arena

Só faz sentido depois da R2 e de um teste de papel. O texto abaixo é suficiente para o Marco jogar
à mão. Os números são da Arena e **não valem no puzzle**.

### 4.1 Modelo de decisão: (a) ou (b)

| | (a) monta, posiciona e assiste | (b) decide a cada rodada (alvo ou habilidade) |
| --- | --- | --- |
| Parece com | o RESOLVER do puzzle | um jogo de cartas de turno curto |
| Sem sorte, vira | um quebra-cabeça de uma resposta num tabuleiro **menor** que o do puzzle: duplica o modo principal e o Monte a equipe | uma árvore de decisões pequena e aberta, que o validador percorre inteira |
| Graça própria | pouca (o puzzle já faz isso melhor) | antecipar intenções, guardar o Causo para a noite, salvar quem vai cair |
| Custo de tela | menor | maior (escolha por rodada) |
| Leitura no celular | ótima | boa, se for **uma escolha por guardião** (Golpe ou Causo) e nada mais |

**Recomendo (b), na versão mínima**: em cada rodada o jogador só escolhe, para cada guardião,
**Golpe** ou **Causo**. Alvo, ordem e efeito são automáticos e previsíveis. O (a) não justifica um
modo novo, porque o jogo já é (a).

### 4.2 Sorte: não

Nada de golpe crítico, erro, compra de carta ou embaralhar. Motivos:
1. É a identidade do jogo ("nenhuma regra usa sorte", RULES 3; ANALISE §9.3 "Não fazer: sorteio").
2. Sem sorte, o validador percorre **todas** as linhas de jogo (§4.8) e garante que cada encontro é vencível em ★★★.
3. Derrota explicável: o jogador sabe por que perdeu (é a meta da R2: "explica a derrota").
4. Público infantil e PLANO_MONETIZACAO §3.2 item 4: sorte perto de recompensa é caminho para caixa de recompensa.
5. Dá para jogar no papel sem dado.

A variedade vem das **intenções abertas** dos invasores e das rodadas de noite, não do dado. O risco
continua o mesmo do Duelo: tudo aberto pode virar "conta de cabeça" (§8).

### 4.3 Mesa

```
           E (esq.)   M (meio)   D (dir.)
  Rio     [  R-E  ]  [  R-M  ]  [  R-D  ]    linha de cima: o rio
  Frente  [  F-E  ]  [  F-M  ]  [  F-D  ]    invasores começam aqui
  Guardas [  G-E  ]  [  G-M  ]  [  G-D  ]    um guardião por faixa
```

Uma arena só: **Beira do Rio ao anoitecer** (rodadas 1 e 2 de dia; 3 e 4 de noite).
Cada casa tem no máximo uma peça.

### 4.4 Peças (6 guardiões, 3 invasores; nenhum pago)

Todo guardião tem o **Golpe** (1 de dano no primeiro invasor da faixa dele: Frente; se vazia, Rio;
sem ninguém na faixa, nada) e um **Causo**. Depois de usar o Causo, a carta fica **cansada**
(deitada) na rodada seguinte, em que só dá para usar o Golpe. Na outra rodada ela volta.

| Guardião | Vida | Causo | Combina com |
| --- | --- | --- | --- |
| Caramelo | 4 | **Late**: 1 no invasor da Frente da faixa e o empurra para o Rio da faixa. Rio ocupado: **Bateu** (+1, ambiente) e ele fica. Tratorzão: firme (não sai, sem Bateu) | Iara |
| Cobra Grande | 4 | **Puxão**: puxa para o Rio da faixa dela o invasor da Frente (se o Rio estiver livre; Tratorzão não sai); depois 1 em **cada** invasor no Rio | Iara |
| Saci | 3 | **Redemoinho** (X): 1 em cada invasor da Frente das faixas vizinhas e do Rio da faixa a duas de distância | Mãe-de-Ouro |
| Iara | 3 | **Afoga**: 2 em cada invasor no Rio. Ninguém no Rio: faz o Golpe | Caramelo, Cobra |
| Lobisomem | 5 | **Uivo**: em cada invasor da Frente da faixa dele e das vizinhas, 1 de dia, **3 à noite** | a noite |
| Mãe-de-Ouro | 3 | **Ouro**: derruba todo invasor com Vida 1 | Saci |

| Invasor | Vida | Intenção (sempre a mesma) |
| --- | --- | --- |
| Lenhador | 2 | Serra: 1 |
| Grileiro | 3 | Papelada: 1 |
| Tratorzão | 5 | Esmaga: 2; firme (nunca vai para o Rio) |

### 4.5 Rodada (no máximo 4)

1. **Intenções**: cada invasor vivo **na Frente** mostra quanto vai bater e em quem. O alvo é o
   guardião da faixa dele; se esse guardião caiu, é o guardião vivo de menor Vida (empate: o mais à esquerda).
   Invasor no Rio não bate (está se debatendo na água).
2. **Decisão**: para cada guardião de pé, Golpe ou Causo (Causo só se a carta não estiver cansada).
3. **Guardiões agem na ordem fixa do puzzle**: Caramelo → Cobra → Saci → Iara → Lobisomem →
   Mãe-de-Ouro (a mesma sequência relativa da RULES 3.2). Guardião caído não age.
4. **Invasores agem**, faixa E, depois M, depois D (só os da Frente), com o alvo da regra do passo 1
   recalculado na hora.
5. **Fim da rodada**: da esquerda para a direita, invasor no Rio volta para a Frente da faixa se ela
   estiver livre. Cartas usadas ficam cansadas; as cansadas da rodada anterior voltam.

**Vitória** no instante em que não sobra invasor (mesmo no meio do passo 3). **Derrota**: todos os
guardiões caídos, ou invasor de pé no fim da rodada 4 ("fugiram com a madeira").
**Estrelas**: ★ vencer · ★★ vencer sem perder guardião · ★★★ isso e vencer até a rodada 3.

**IA simples**: não há busca. A intenção é fixa por tipo e o alvo segue a regra do passo 1.

### 4.6 As 3 sinergias demonstráveis (saem das regras, sem bônus escondido)

| Sinergia | Família | Como acontece |
| --- | --- | --- |
| **S1 Banho forçado** | sequência | Caramelo (age 1º) empurra para o Rio; Iara (age depois) afoga com 2 |
| **S2 Puxa e afoga** | dupla | Cobra puxa para o Rio e aperta 1; Iara afoga com 2 (3 no total) |
| **S3 Lua cheia** | ambiente | guardar o Causo do Lobisomem para as rodadas 3 e 4 (3 em até 3 invasores) |

Bônus para testar no papel: Saci espalha 1 e a Mãe-de-Ouro derruba todo mundo com Vida 1.

### 4.7 Exemplo de batalha completa (conferido à mão)

Encontro **"Beira do Rio"**: Lenhador em F-E, Tratorzão em F-M, Grileiro em F-D. Mão oferecida:
Caramelo, Cobra, Iara, Lobisomem; o jogador escolhe 3.

**Montagem.** Iara em G-E (enfrenta o Lenhador, que bate só 1), Lobisomem em G-M (tem mais vida e
segura o Tratorzão) e Caramelo em G-D (empurra o Grileiro). A Cobra fica de fora.

**Rodada 1 (dia).** Intenções: Lenhador → Iara 1 · Tratorzão → Lobisomem 2 · Grileiro → Caramelo 1.
Decisão: Caramelo **Causo**, Iara **Causo**, Lobisomem **Golpe** (guarda o Uivo para a noite).
1. Caramelo, Late: Grileiro 3 → 2, empurrado para R-D (livre).
2. Iara, Afoga: Grileiro no Rio 2 → **0, derrotado**. Selo **"Banho forçado!"**
3. Lobisomem, Golpe: Tratorzão 5 → 4.
4. Invasores: Lenhador → Iara 3 → 2 · Tratorzão → Lobisomem 5 → 3.
5. Fim: Rio vazio. Caramelo e Iara ficam cansados na rodada 2.

**Rodada 2 (dia).** Intenções: Lenhador → Iara 1 · Tratorzão → Lobisomem 2.
Decisão difícil: usar o Uivo agora (1 + 1, de dia) ou esperar a noite? O jogador **espera**.
1. Caramelo, Golpe: faixa D vazia, nada (preço da montagem).
2. Iara, Golpe: Lenhador 2 → 1.
3. Lobisomem, Golpe: Tratorzão 4 → 3.
4. Invasores: Lenhador → Iara 2 → 1 · Tratorzão → Lobisomem 3 → 1.
5. Fim: ninguém cansado para a rodada 3.

**Rodada 3 (noite).** Intenções: Lenhador → Iara 1 (derrubaria) · Tratorzão → Lobisomem 2 (derrubaria).
Decisão: Lobisomem **Causo**; Iara Golpe; Caramelo, nada a fazer.
1. Caramelo: faixa vazia, nada.
2. Iara, Golpe: Lenhador 1 → **0, derrotado**.
3. Lobisomem, Uivo à noite: Tratorzão 3 → **0, derrotado** (F-E e F-D vazias). Selo **"Lua cheia!"**
**Vitória na rodada 3, antes de os invasores agirem, sem guardião caído: ★★★.**

**Se tivesse usado o Uivo na rodada 2** (de dia): Iara, Golpe: Lenhador 2 → 1. Uivo: Lenhador
1 → 0, Tratorzão 4 → 3. Invasores: Tratorzão → Lobisomem 3 → 1. Rodada 3: Lobisomem cansado, Golpe:
Tratorzão 3 → 2; Iara e Caramelo sem alvo; Tratorzão → Lobisomem 1 → caído. Rodada 4: ninguém
alcança a faixa M; o Tratorzão bate na Iara (menor vida: 2 contra 4 do Caramelo) 2 → 0. Fim da
rodada 4 com o Tratorzão de pé: **derrota**. Guardar o Causo para a noite foi a decisão que venceu.

**Variante com a Cobra no lugar do Caramelo** (S2): rodada 1, Cobra, Puxão: o Grileiro vai para
R-D, depois aperta 1 (3 → 2); Iara, Afoga: 2 → 0, selo **"Puxa e afoga!"**. O resto é igual: duas
equipes vencem o mesmo encontro, como pede a regra de qualidade do banco.

### 4.8 Validação (offline, separada do motor do puzzle)

- Linhas por encontro: equipes C(4,3) = 4 × montagens 3! = 6 × (até 2³ escolhas por rodada)⁴ ≈
  98 mil simulações de 4 rodadas, em milissegundos. Busca completa, sem poda.
- Regras de qualidade (como as do banco): ≥ 1 linha ★★★; ≥ 2 equipes vencem; ≥ 1 equipe não vence;
  menos de 20% das linhas vencem (senão não há decisão); nenhum guardião em mais de 60% das
  equipes vencedoras somando os encontros.

### 4.9 Monetização sem vantagem paga

- **Pode vender** (PLANO_MONETIZACAO §3.1 itens 3 e 4, fase F4): fundo da mesa, verso de carta,
  efeito visual do Causo (≤ 0,6 s, desligável), selo animado dos laços.
- **Nunca**: Vida, dano, Causo extra, rodada extra, "reviver", encontro exclusivo pago, guardião com
  números próprios para quem pagou.
- **Pagos (Curupira, Cuca)**: fora do protótipo. Se entrarem depois, com os mesmos números e
  emprestados a todos nos encontros deles. **Atenção**: a promessa "uso livre em modos sem estrela"
  (PLANO_MONETIZACAO §3.3; pendência de DECISOES 2026-12-10) só cabe na Arena se for um modo **sem
  estrela e sem recompensa**; com estrelas, o uso livre só para quem pagou vira vantagem.

### 4.10 Versão de papel (antes de qualquer código)

Material: 6 fichas de guardião e 3 de invasor (cartão escrito à mão, com Vida e Causo da §4.4), a
mesa 3×3 desenhada numa folha, moedas ou lápis para a Vida, uma marca de sol e lua para a rodada.
Carta cansada = deitada. Três encontros:
1. "Beira do Rio" (o do exemplo).
2. "Serraria": Lenhador F-E, Lenhador F-M, Tratorzão F-D; mão Caramelo, Saci, Iara, Mãe-de-Ouro.
3. "Grilagem": Grileiro F-E, Tratorzão F-M, Grileiro F-D; mão Caramelo, Cobra, Lobisomem, Mãe-de-Ouro.

Os encontros 2 e 3 **não foram conferidos**: o primeiro teste é exatamente ver se têm solução e
mais de uma linha vencedora. Anotar: tempo por batalha, se o Marco planejou rodadas à frente, se
"fez conta" ou "decidiu", se quis jogar de novo, e se a faixa vazia (guardião parado) frustra. Se
houver tempo, repetir com o Duelo de Causos (§D1) e comparar.

---

## 5. Proposta de chefes corrompidos (Ecos)

### 5.1 O conceito precisa de um ajuste de mensagem

O tema do jogo é a mata contra a ganância humana (desmate, garimpo, grilagem). Um guardião "que
virou mau" troca o vilão de lado. E a Iara, por exemplo, está na mão do jogador nas fases do Cap. 2
ao mesmo tempo em que seria o chefe. Proposta: **o Eco não é o guardião.** É uma **cópia de fumaça
e lama** feita pelo vilão humano (o Doutor Grileirão, C4.5, ou o chefe do capítulo). Vencer o Eco
**desfaz** a cópia ("Desfeito!"), nunca "derrota" um guardião, e o guardião de verdade continua do
lado do jogador. Assim os Ecos **se juntam** aos chefes humanos, que é o formato "vilão que
corrompe" do pedido.

### 5.2 Regras comuns (as da PROPOSTA_CHEFES_E_MODO §C3, sem exceção)

Chefe é um invasor terrestre de **uma casa**, com **vida 4**; no máximo um chefe por fase; **uma
regra nova**, com cartão de até 70 caracteres; sem sorte; nunca vira sapo (C3.4); Poder 2 nunca é
exigido; atos opcionais (C3.5). Critério próprio dos Ecos: **o Eco usa a geometria do guardião
original** (X do Saci, "colada" da Iara, pés do Curupira, 8 casas do Lobisomem), para o jogador
reconhecer a regra pelo personagem. Dano de ambiente (Bateu, Tonto, Queimou) é sempre 1 e sempre conta.

### 5.3 Os quatro Ecos

Exemplos com a notação da PROPOSTA_HABILIDADES §5.1: mapa todo Mata salvo indicação, `(x,y)`,
Poder 1, ordem da RULES 3.2. Os exemplos servem para tornar a regra concreta (sem validador); os
≥ 8 casos por chefe saem com o texto da RULES, se ele for aprovado.

#### Eco do Saci (`eco_saci`)

- **Cartão**: `Eco do Saci: só sente golpe de guardião posto na diagonal dele.`
- **Regra**: dano **de guardião** só vale se, na hora do golpe, a casa do guardião estiver numa
  diagonal da casa do Eco (|dx| = |dy| ≥ 1); senão vira 0 (evento `eco_block`, antes do escudo).
  Dano de ambiente vale sempre.
- **Muda o puzzle**: o latido nunca vem da diagonal, então o Caramelo só fere o Eco com **Bateu**
  (o empurrão vira a chave, como pede a diretriz do Caramelo). O Saci e os guardiões de contato na diagonal são o resto da chave.
- **Exemplo**:
  ```
  ......
  ......
  C..E#.     C (0,2) dir 1 · E Eco (3,2) · pedra (4,2)
  ....W.     W Lobisomem (4,3): diagonal colada do Eco
  .s....     s Saci (1,4): diagonal (2,3),(3,2)
  ......
  ```
  Noite. Caramelo (3): `eco_block` (mesma linha, não é diagonal); empurrão contra a pedra → Bateu
  4 → 3. Saci (7), da diagonal: 3 → 2. Lobisomem (12), da diagonal, à noite: 3 → **derrotado**.
  Com o Lobisomem em (3,3) (colado, mas não na diagonal): `eco_block`, o Eco fica com 2.
- **Solucionador**: os tetos de hoje continuam limites válidos (a regra só corta dano); perde poda,
  não solução. Risco **baixo**.
- **Atenção**: a regra lê a casa do **guardião**, não o caminho do golpe. A bola do Batatão vinda
  de frente não vale se o Batatão não estiver na diagonal. A prévia precisa desenhar o X a partir do Eco.

#### Eco da Iara (`eco_iara`)

- **Cartão**: `Eco da Iara: no rio, só sente golpe de quem está colado nela.`
- **Regra**: enquanto o Eco está numa casa de Rio, dano **de guardião** só vale se o guardião
  estiver numa das 4 casas coladas (ortogonais) nela; senão `eco_block`. Fora do rio, dano normal.
  Começa sempre no Rio (como a Draga, CHEFES C2.2).
- **Muda o puzzle**: "tira ela da água" com o latido do lado certo, ou chega colado pelo rio (a
  Iara de verdade, a Cobra ou o Galafuz colados).
- **Exemplo**:
  ```
  ......
  ......
  ...E.C     E Eco (3,2) no rio · C Caramelo (5,2) dir 3 (esquerda)
  ...~..     rio (3,3)
  s.....     s Saci (0,4): diagonal (1,3),(2,2)
  ......     rio: (3,2), (3,3)
  ```
  Caramelo (3): o Eco está no rio e o Caramelo não está colado (2 casas) → `eco_block`; empurrão
  para (2,2), Mata, livre → `move`. Saci (7): (2,2) está no X dele e o Eco já está em terra → 4 → 3.
  Sem o empurrão, o Eco fica no rio: até um guardião que o alcança (Saci em (1,4), cuja diagonal
  passa por (3,2)) dá `eco_block`.
- **Sobreposição**: repete o tema "contato" do Coronel (cerca) e disputa o Cap. 2 com a Draga.
- **Solucionador**: igual ao Eco do Saci (só corta dano). Risco **baixo**.

#### Eco do Curupira (`eco_curupira`) **[PAGO]**

- **Cartão**: `Eco do Curupira: empurrado, anda para o lado contrário.`
- **Regra**: o empurrão do latido move o Eco 1 casa no **sentido oposto** (pés virados), com todo o
  resto da RULES 3.4 (Bateu, Tonto, Queimou, rio). A Cobra não o puxa (como o Tratorzão, `firm`). A soltura do ET não é empurrão e
  não muda.
- **Exemplo**: Caramelo em (5,2) virado para a esquerda, Eco em (2,2), pedra em (0,2). O latido
  passa por (2,2): Eco 4 → 3 e anda para a **direita**, para (3,2), na direção do Caramelo. Com o
  Caramelo em (3,2) (colado), o latido tira 4 → 3 e o destino invertido é a casa do Caramelo →
  **Bateu**, 3 → 2.
- **Regra é a melhor das quatro** (folclore exato, prévia já desenha a seta do empurrão, P23).
- **Problema comercial e de mensagem**: o produto vendido vira a cara de uma luta da campanha. Se a
  história diz "você salvou o Curupira", o jogador espera ganhá-lo, mas ele é pago (MD4: R$ 4,90).
  Dar o Curupira de prêmio derruba a venda e o MD5; não dar frustra a criança. Mesmo como "cópia",
  a luta faz propaganda do pago dentro da campanha. **Recomendação: fora da campanha**; no máximo na
  Arena ou numa Revanche (C3.6.4), e só depois da decisão sobre o caminho grátis (MD5).
- **Solucionador**: muda o caminho do movimento (`state.gd:162-207`), com o Bateu calculado no
  destino invertido. Risco **médio**.

#### Eco do Lobisomem (`eco_lobisomem`)

- **Cartão**: `Eco do Lobisomem: quem está em volta dele não sente golpe.`
- **Regra**: invasor (não o Eco) a Chebyshev 1 do Eco, na hora do golpe, não leva dano **de
  guardião** (`eco_block`). O próprio Eco leva dano normal. Eco derrotado: a proteção acaba na hora,
  dentro da mesma ação.
- **Muda o puzzle**: separar a matilha (empurrar o Eco ou o capanga para longe) antes de bater;
  Bateu contra o Eco vale. É o inverso da papelada do Grileirão (C4.5).
- **Exemplo**:
  ```
  ......
  ......
  C.LW..     C (0,2) dir 1 · L Lenhador (2,2), vida 1 · W Eco (3,2)
  ......
  ......
  ......
  ```
  Caramelo (3), do mais longe ao mais perto: Eco 4 → 3, empurrado para (4,2). Lenhador: o Eco agora
  está a 2 casas → sem proteção → 1 → **derrotado**. Com uma pedra em (4,2), o Eco fica (Bateu, 3 → 2)
  e o Lenhador continua protegido: `eco_block`, empurrado contra o Eco → Bateu (ambiente) → **derrotado**.
- **Solucionador**: lê "Eco vivo e colado" na hora do dano; tetos continuam limites válidos. Risco **baixo**.
- O Interior fica escondido no lançamento: o Eco do Lobisomem só entra com ele.

### 5.4 Especificação visual (texto, sem gerar arte)

Base: ESTILO_ARTE §1–§3 e §5. Vale para os quatro:

- **Silhueta e pose iguais às do guardião aprovado** (perfil lateral, mesma proporção, legível a
  96 px). O jogador tem de reconhecer o personagem antes de notar a corrupção.
- **A corrupção usa as cores dos invasores** (ESTILO_ARTE §3): cinza-concreto `#8A8D91`,
  preto-plástico `#2A2C30`, óleo `#4D4A3A`, lama `#7A6A45`. Isso diz visualmente quem corrompeu.
- **Pele**: o pedido fala em "corpo ou pele acinzentada". Saci (menino negro), Iara (menina indígena)
  e Curupira (moreno) **não devem ter a pele acinzentada**: pode ler como apagar a etnia ou como
  cadáver (é o mesmo cuidado do D9). Proposta: o cinza vai para **as partes mágicas e a roupa**
  (gorro e redemoinho do Saci, cauda e cabelo da Iara, cabelo de fogo do Curupira, pelo do
  Lobisomem, que já é cinza-azulado e passa a grafite), e a pele recebe no máximo uma sombra fria leve.
- **Olhos**: vermelho-urucum `#D9533F` (a cor de perigo da interface; lembra a câmera-olho do
  drone), com pupila e brilho; nunca olho vazio aceso.
- **Marcas**: veios de óleo e fuligem escorrendo como tinta, em massas grandes (nada menor que 2 px no jogo).
- **Aura**: contorno de fumaça escura feito por shader no Godot (sem imagem nova), pulsando devagar.
- **Proibido**: presas, sangue, ferida, deformação, sorriso macabro, olhos sem pupila, "lua de
  sangue" (no texto também). Expressão: enfeitiçada e zangada, não monstruosa.
- **Desfeito**: na derrota, o cinza descasca em fumaça e o guardião original aparece por 0,6 s,
  acenando (tween), e some. Mostra que o guardião de verdade está bem.
- Por Eco: **Saci**: gorro cinza-concreto, redemoinho de fuligem; **Iara**: cauda e cabelo em
  óleo, flor murcha cinza, água lamacenta em volta; **Curupira**: cabelo de "fogo" em fumaça
  cinza, pegadas de óleo; **Lobisomem**: pelo grafite, calça rasgada mantida, olhar zangado (não feroz).
- Custo estimado (sem gerar agora): 1 base + 1 retrato por Eco, por edição da base aprovada (~2–4
  créditos por Eco); aura e desfeito por código.

### 5.5 Ecos × chefes já propostos

| Chefe | Fonte | Regra | Capítulo |
| --- | --- | --- | --- |
| Rei do Desmate | C4.1 (D6) | couraça que quebra | Mata |
| Draga Monstra | C4.2 | rio que limpa | Rio |
| Coronel Bigodão | C4.3 | cerca | Interior |
| Teco-Teco | C4.4 | rasante | Cap. 4 / temporada |
| Doutor Grileirão | C4.5 | papelada | final / Expedição |
| Eco do Saci | este | só da diagonal | Mata (Revanche) |
| Eco da Iara | este | no rio, só colado | Rio (Revanche) |
| Eco do Curupira | este | empurrão invertido | fora da campanha |
| Eco do Lobisomem | este | protege quem está em volta | Interior (Revanche) |

- **Não substituem**: os chefes humanos carregam a mensagem do jogo e já têm regra melhor
  amarrada ao capítulo (a Draga resolve o A4, o Rei ensina o empurrão).
- **Completam**: dão uma segunda luta por capítulo com o rival como chave (C3.6.1). O lugar mais
  barato é a **Revanche Lendária** (C3.6.4): "o vilão volta e traz um Eco". Também servem de chefes da Arena.
- **Juntar em atos** (Ato 1 Draga, Ato 2 Eco da Iara feito da lama dela) é bonito, mas dobra a arte
  e a validação da luta mais cara. Não recomendo antes de existir um chefe com atos funcionando.
- **Escopo**: 5 + 4 = 9 chefes é projeto sem fim. Teto: **no máximo 1–2 Ecos**, só depois de Rei e
  Draga validados no P40. Ordem: Saci → Lobisomem → Iara; Curupira, só fora da campanha.

---

## 6. Impacto técnico e reaproveitamento

### 6.1 Por proposta

| Proposta | Reaproveita | Novo | Toca em `rules.gd`? | Goldens e hash |
| --- | --- | --- | --- | --- |
| Laços (§2.3) | `Feats.evaluate` e parcerias (P43b), verso (P44 ou P48b), `EventFx.chain_indices` | 2 condições novas, faixa no verso, troca do rótulo "Cadeia!" | **não** | iguais |
| Laços no Monte a equipe | tela do P39b | só mostrar os laços já ganhos | não | iguais |
| Ecos (§5) | infraestrutura do P40 (um chefe por fase, cartão de entrada, barra de vida, atos) | 1 tipo de invasor e 1 regra por Eco, eventos `eco_block` | **sim**, como todo chefe (acréscimo; nenhuma fase atual tem chefe) | iguais nas 70 |
| Arena (§4) | dados de guardião, cartas, perfil, fragmentos, sprites, vozes, tipografia | `scripts/arena/` puro (regras, IA, validador), `data/arena/*.json`, uma tela | **não** (motor separado) | iguais |

### 6.2 O que não fazer antes da hora

- Não criar tag, elemento ("fogo", "água") ou campo de sinergia em `guardians.gd`: os Laços são
  padrões de eventos e não precisam disso.
- Não abstrair `actions.gd` "para servir à Arena": ele é amarrado à grade e deve continuar assim.
  A Arena, se vier, tem regra própria e curta.
- Não preparar perfil novo (versão) para a Arena antes de aprovada.

### 6.3 Compatibilidade com a fila

| Item | O que já contempla | Onde entra este estudo |
| --- | --- | --- |
| P39 / P39b (Monte a equipe) | composição de equipe; "eventos-chave diferem entre equipes"; protótipo de papel com 4 pessoas; proíbe mudar `rules.gd` e pago no banco | os Laços entram sozinhos; a sinergia de regra fica fora, coerente com o P39b. O teste de papel da Arena pode **acompanhar** a sessão de papel do P39, sem mudar dependência |
| P40 (Chefes) | Rei, Draga, Coronel (base CHEFES.md + PROPOSTA_CHEFES); bloqueado até R2 + OK-E6 | Ecos são extensão do P40 **depois** dos primeiros chefes; nada muda na dependência |
| P41 (Expansão) | modo de escolha livre, coleção de soluções, personagens novos | a Arena (modo novo) e o Duelo (§D1, sem prompt) cairiam aqui; bloqueado até R2 + OK-E7 |
| P43–P45 (Coleção e Provas) | feitos e **parcerias do Álbum** (PROGRESSAO §20.8) = metade dos Laços; verso da carta (CARTOES §11); Provas com Poder fixo | os Laços são uma tarefa a mais no P43b/P44 (ou P48b); o "Poder fixo igual para todos" das Provas é o mesmo princípio dos números da Arena |
| P47–P49 (Cartas) | carta animada, galeria, cartas por lote | a carta serve na Arena; a mini grade de alcance (6×6, `Rules.reach_cells`) **não**: a Arena precisaria de um painel 3×3 próprio |
| P64–P66 (Cuca, Caipora, Boi) | Caipora (+1) e Boi (ordem pela diagonal; plano B +1) **já são sinergias de regra**, só no sandbox | medir no sandbox se sinergia de regra agrada antes de criar outra; a Cuca continua fora do código até o P64 |
| R1 / R2 | portões de escopo (PLANO §6.0; R2 libera banco e chefes) | nada deste estudo entra antes; a R2 mede se o jogador **nota** as cadeias (pergunta "o que o Caramelo faz?"), que decide o valor dos Laços |

---

## 7. Estimativa de esforço por etapa

Premissas: prompt de regra ou motor = `designer-regras` 1 + `solver-engineer` 0–1 + `revisor` 1–2
chamadas Opus; prompt só de interface = `revisor` 1–2; `/tarefa` acrescenta 1 do `gerente`. Arte pelo
`/gerar-arte`, fora da fila (créditos não contados aqui).

| Etapa | Prompts da fila | Chamadas Opus | Quando |
| --- | --- | --- | --- |
| E0 Papel da Arena (e do Duelo), o Marco joga | 0 | 1 (ajustar a folha depois da partida) | antes ou junto da R1, sem tirar tempo dela |
| E1 Laços (2 novos + verso + selo) | 0–1 (tarefa a mais no P43b/P44, ou um prompt depois do P48) | 2–3 | depois da R2 |
| E2 Laços no Monte a equipe | 0 (dentro do P39/P39b) | 0–1 | com o P39 |
| E3 Eco do Saci (piloto) | 1 | 3–4 | depois de Rei e Draga no P40 |
| E4 Cada Eco a mais | 1 cada | 3–4 cada | só com o piloto aprovado |
| E5 Arena: especificação e parada OK | 1 | 3 | depois da R2 e do papel |
| E6 Arena: motor puro, validador, testes | 1 | 3 | depois da E5 |
| E7 Arena: tela, IA, 10–15 encontros | 2 | 3–4 | depois da E6 |
| E8 Arena: coleção, fragmentos, selos | 1 | 2 | depois da E7 |
| **Total "tudo"** (Laços + 1 Eco + Arena) | **≈ 7–8** | **≈ 20–24** | — |
| Referência: Duelo de Causos sozinho | ≈ 3 | ≈ 7 | — |

---

## 8. Riscos de balanceamento e escopo

| # | Risco | Efeito | Mitigação |
| --- | --- | --- | --- |
| 1 | Três frentes novas (Arena, Ecos, Laços) antes da R1 | a R1 e a R2 atrasam; o lançamento continua sem teste humano (ANALISE §0 item 10: maior risco do projeto) | nada entra na fila antes da R2; só papel |
| 2 | Arena sem sorte vira "conta de cabeça" | joga 10 encontros e enjoa (contra do §D1) | papel primeiro; regra "< 20% das linhas vencem"; se não divertir, descartar |
| 3 | Lobisomem noturno dominante na Arena | toda equipe vencedora tem o Lobisomem | regra "nenhum guardião em > 60%"; noite só em parte dos encontros |
| 4 | Guardião com vida na Arena | contradiz o puzzle ("guardiões não levam dano") | apresentar como regra da mesa ("fôlego"), nunca no tabuleiro |
| 5 | Faixa vazia deixa guardião parado | rodada morta, frustração | medir no papel; alternativa: o Golpe vai para a faixa vizinha mais à esquerda |
| 6 | Pago na Arena ou no Eco | vantagem ou propaganda paga | pagos fora do protótipo; Eco do Curupira fora da campanha |
| 7 | Laços celebram "soma" | ensinam o padrão errado | só padrões com estado (§2.3); a "Corrente" só como selo |
| 8 | Selos demais | resolução poluída | no máximo 1 por evento e 3 por resolução |
| 9 | Ecos culpam a natureza | mensagem do jogo invertida | Eco = cópia feita pelo vilão; derrota = "Desfeito!" |
| 10 | Pele acinzentada em personagens racializados | leitura racista ou mórbida | cinza só nas partes mágicas e na roupa (§5.4) |
| 11 | 9 chefes | escopo sem fim, arte e validação | teto de 1–2 Ecos, só depois de Rei e Draga |
| 12 | Duelo e Arena construídos juntos | duas telas, duas regras, um público | juntar; construir no máximo um |

---

## 9. Recomendação final

1. **Puzzle primeiro, sem regra nova.** Antes da R1 nada deste estudo entra na fila. O caminho
   continua R1 → P35 → R2.
2. **Sinergias: sim, como Laços nomeados**, sobre o que já existe (feitos e parcerias do P43b), com 2
   laços novos só de selo. **Nenhuma sinergia de regra** na campanha nem no Monte a equipe.
   Descartar como regra: Saci + Lobisomem (muda o período), Boitatá + Batatão e Boto + Iara (seriam
   soma). Trocar o exemplo de fogo por Mula → Caramelo, que já é sinergia de verdade.
3. **Arena: não vale aprovar agora.** O Marco joga o papel (E0). Ela só vai para a fila depois da R2 e se o papel divertir. Se vier: modelo (b) mínimo (Golpe ou Causo), sem sorte, 6 guardiões não pagos, uma arena, **junta com o Duelo de Causos**. Sem PvP, conta ou servidor.
4. **Ecos: completam, como cópias feitas pelo vilão.** No máximo 1–2, depois de Rei e Draga no
   P40, começando pelo Eco do Saci. **Eco do Curupira fora da campanha.** Visual sem acinzentar
   a pele dos personagens racializados.
5. **Nenhuma arquitetura antecipada**: nada de tags, elementos ou abstração do motor para a Arena.

---

## 10. O que o Marco precisa decidir

### Antes da R1 (direção; nenhum código)

1. Sinergia **de regra** fica fora da campanha **e** do Monte a equipe; no puzzle, só Laços com
   nome? (sim, recomendado / não)
2. Descartar como regra Saci + Lobisomem, Boitatá + Batatão e Boto + Iara, e usar Mula → Caramelo
   como o exemplo de fogo? (sim, recomendado / não)
3. Você joga o protótipo de papel da Arena (§4.10), e se possível o do Duelo, antes de qualquer
   código? (sim, recomendado / não / depois da R2)
4. Arena e Duelo de Causos: (a) juntar num modo só (recomendado); (b) manter os dois; (c) só o
   Duelo; (d) só a Arena; (e) nenhum.
5. Modelo de decisão da Arena, se vier: (a) só antes da luta; (b) a cada rodada, Golpe ou Causo
   (recomendado). Pode esperar o papel.
6. Arena sem sorte (sem crítico nem erro)? (sim, recomendado / não)
7. Ecos são **cópias feitas pelo vilão**, e vencer = "Desfeito!" (não derrotar o guardião)? (sim,
   recomendado / não, o guardião de verdade corrompido)
8. Visual: o cinza vai para as partes mágicas e a roupa, e não para a pele de Saci, Iara e
   Curupira? (sim, recomendado / não)
9. Eco do Curupira fora da campanha (no máximo Arena ou Revanche, depois do MD5)? (sim, recomendado / não)

### Depois da R2 (com dados)

10. Laços: (a) tarefa a mais no P43b/P44 (recomendado, se o P43b ainda não tiver começado); (b)
    prompt próprio depois do P48; (c) não fazer.
11. Os 2 laços novos ("Golpe de ouro", "Corrente") dão só selo e Álbum, sem fragmento? (sim,
    recomendado / não, pagam e o P43c recalibra)
12. Arena entra na fila (P41)? (a) sim, se o papel divertiu e a R2 bateu as metas (recomendado);
    (b) não; (c) esperar mais dados.
13. Ecos: quantos e quais? (a) só o Saci, como piloto (recomendado); (b) Saci e Lobisomem; (c) os
    três gratuitos; (d) nenhum.
14. Onde entram os Ecos: (a) Revanche Lendária (recomendado); (b) segunda luta do capítulo; (c) chefes da Arena; (d) em atos com o chefe humano.
15. Monetização da Arena: só cosméticos (mesa, verso, efeito do Causo, selos)? (sim, recomendado / não)
16. Pagos na Arena: (a) fora (recomendado); (b) emprestados a todos com números iguais; e a
    promessa "uso livre em modo sem estrela" (DECISOES 2026-12-10) vale para uma Arena **sem
    estrela e sem recompensa**? (sim / não / tirar a promessa)
