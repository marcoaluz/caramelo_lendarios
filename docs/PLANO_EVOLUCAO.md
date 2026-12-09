# Plano de evolução do gameplay — Caramelo e os Lendários

2026-12-09 · `designer-regras` · **Proposta para aprovação do Marco. Nada aqui foi implementado.**
`docs/RULES.md` (v1.11), as fases, o código, a economia e o `docs/DECISOES.md` continuam como estão.

Base: respostas do Marco às 5 decisões (2026-12-09), o pedido do plano, `docs/ANALISE_JOGABILIDADE.md`
(conferida e corrigida, §1.2), `docs/CHEFES.md`, `docs/TESTE_HUMANO.md`, `docs/STATUS.md`,
`docs/PROMPTS.md` (P27, P31), `reports/auditoria/` e os JSON das fases citadas, lidos um a um.

Marcas: **[EXISTE]** implementado e testado · **[INCOMPLETO]** existe em parte ou sem validação
humana · **[PROPOSTA]** só ideia · **[MUDANÇA DE REGRA]** mudaria comportamento já testado.

---

## 0. O que o Marco já decidiu e o que este plano lê disso

| Resposta | Leitura usada aqui |
| --- | --- |
| Equipe: banco da fase, Caramelo fixo + escolher 1 ou 2 de 3 ou 4, piloto em 6 a 8 fases | Etapa 5, primeiro fora da campanha |
| Escolha livre depois: "Caramelo é essência e **não fixo**, mas há situações em que ele é o mais adequado" | Só no modo livre futuro (Etapa 7) |
| Pedido: "Caramelo deve fazer parte da equipe nas fases da campanha" | **Leitura proposta (confirmar, D1):** campanha e piloto: Caramelo **sempre na equipe; posicioná-lo é opcional**. Modo livre futuro: não obrigatório |
| Primeiro: consertar as 10 fases fracas, deixar claro por que perdeu, animar por código; equipe e chefes depois | Mantido, com um ajuste: rodada 1 do teste humano antes da clareza (§6.0) |
| "Som que combine, um só ambiente" | Etapa 4: sons próprios + música + **um som ambiente contínuo** (leitura a confirmar, D7) |
| ET e Cuca ficam | Só arte e registro; nenhuma regra nova antes da Etapa 7 (§1.8) |

Não respondidas (seguem como pendências da §11): ordem de ação fixa, chefes, Protótipo.

---

## 1. Diagnóstico atualizado

### 1.1 Estado real

| Item | Estado | Evidência |
| --- | --- | --- |
| Regras: 12 guardiões + ET, 7 invasores, 4 terrenos, dia/noite | [EXISTE] | RULES v1.11; ET só em sandbox |
| 70 fases, solucionador, validador, gate | [EXISTE] | STATUS P00–P28 |
| Mão = `par` nas 70 fases | [EXISTE] | por 10.2, toda vitória em Poder 1 usa **todos** os guardiões da mão |
| Prévia "Sozinho, faria isto": casas, **setas de empurrão/puxão**, `-N`, ✕ e **alvo do Boto** | [EXISTE] | P23; `board.gd` (`preview_alone`, `boto_targets`); ligada por padrão |
| Velocidade 1×/2× e "Pular animação" (corta sons) | [EXISTE] | `game_screen.gd` |
| Animação: golpe (tween), deslize 0,14 s, invasor voa 0,5 s, pulo de vitória (só com arte), números, tremor por tipo, COMBO | [EXISTE] | `game_screen.gd`, `board_art.gd`, `event_fx.gd` |
| Efeitos de arte | [INCOMPLETO] | só latido, splash, redemoinho, afogar, impacto, tonto; sem fogo, ouro, encanto, puxão. Commit 5f45efc: efeitos "aguardando aprovação" |
| Som: 12 efeitos | [INCOMPLETO] | gerados, **nunca ouvidos nem aprovados** pelo Marco (manifesto `gerado`, STATUS P24) |
| Música, som ambiente, volume separado | **não existe** | `audio.gd`: um volume só, nenhum loop |
| Derrota | [INCOMPLETO] | "Sobrou N invasor(es) de pé. **Mude a posição ou a ordem do combo.**" Não diz quem nem quanto faltou; e a ordem é fixa |
| Telemetria (P27) | pendente | STATUS |
| Teste humano | **nunca feito** | `TESTE_HUMANO.md` com tabela vazia |
| P29 (arte na interface) | **em andamento, não commitado** | branch `p29-interface`: `game_screen.gd`, `board.gd`, `board_art.gd` e outros modificados |
| P31 (refazer c1-09/12/15 com mão ≤ 2) | pendente, depende de P27 + teste | colide com a Etapa 2 |
| Banco de equipe, chefes, pular fase | só proposta/desenho | CHEFES.md não aprovado; pular fase só desenhado (PROGRESSAO §13.7) |
| Build de lançamento | [EXISTE], desligado | Protótipo + Mata + Rio = 50 fases, 9 guardiões (sem Mula, Lobisomem, Mãe-de-Ouro) |
| Protótipo antes do Cap. 1 | [EXISTE], **não decidido** | pendência P12b (4) |

### 1.2 Correções à análise anterior

| # | A análise disse | O que é verdade |
| --- | --- | --- |
| 1 | Propôs "seta de destino do empurrão" e "marcar o encantado do Boto" | **Já existem** (P23). A lacuna real é outra: a prévia mostra o guardião **sozinho**, nunca a cadeia |
| 2 | "9 das 16 fases de soma são do Cap. 2 (não tutorial)" | c2-08 é tutorial: são **8** no Cap. 2 e **15 de 50** fases não tutoriais com mão ≥ 2 |
| 3 | "Soma solo" = "cada guardião faz a sua parte sem depender do outro" | Impreciso. Em c2-07 Galafuz e Iara dependem um do outro, mas **só somando dano**. O defeito real: **nenhuma ação muda o que a outra faz** (ninguém move ninguém para outro acertar). É o "quebra-cabeça de conta" que o Marco não quer |
| 4 | "Gulosa vence" tratado como defeito | Mede "o golpe mais forte de cada um, isolado, resolve". Em fase de ensino ou rápida é esperado (p07, c2-02, c3-02) |
| 5 | c2-04 "precisa de ao menos uma casa errada" | **Impossível**: o Galafuz acerta todo invasor em qualquer rio, de qualquer casa (4.8). Sozinho, a posição dele nunca muda nada |
| 6 | "3 efeitos animados aprovados" | O commit diz "aguardando aprovação". Conferir na Etapa 0 |
| 7 | Contou onde o Caramelo está | Não destacou que ele **some em 12 das 20 fases do Cap. 2**, inclusive na prova final do lançamento, e que 5 das 10 fases fracas são justamente dessas |
| 8 | Citou o contador COMBO como ponto forte | Ele sobe a cada 2º golpe de **qualquer** origem: nas fases de soma ele comemora um combo que não existe |
| 9 | Não citou a mensagem de derrota | Ela manda "mudar a ordem do combo", que o jogador não pode mudar |
| 10 | Não citou o P31 nem a posição do Protótipo | P31 refaz c1-12 e c1-15 com outra meta; o Protótipo põe 4 duplicatas nos **primeiros 15 minutos**, que são o que o teste humano mede |
| 11 | "Caramelo dispensável em p01, p08, c1-01, c1-12" | Ele é necessário nas 40 fases em que está (10.2). Nessas 4 só o **empurrão** não importa; em p01/c1-01 isso é a lição do latido |

### 1.3 Os números da auditoria, em contexto

| Número citado | Confere? | O que significa | É defeito? |
| --- | --- | --- | --- |
| 16 de 53 fases (mão ≥ 2) "de soma" | sim | inclui c2-08 (tutorial); 15 de 50 fora de tutorial | Em fase de descoberta não. Em prova de capítulo e em "Trio em ordem", sim |
| 18 de 53 em que a gulosa vence | sim | inclui c2-08; várias exigem empurrão (p07, c2-02, c2-06, c3-02) | Só quando a fase se vende como estratégica |
| 9 problemas no Cap. 2 | 8 + 1 tutorial | c2-03, 05, 07, 09, 10, 11, 12, 18 (+c2-08) | 5 são reais (§5.2); c2-11 e c2-12 ensinam bem; c2-07 é menor |
| Caramelo em 40 de 70 | sim | 33 de 50 no lançamento | O problema é **onde** falta: Cap. 2 |
| Empurrão necessário em 36 | sim | nas outras 4 ele entra como dano | p08 e c1-12 são os casos ruins |

### 1.4 O que mais tira a diversão hoje (ordem de impacto)

1. **Ninguém jogou.** Tudo abaixo é inferência a partir do solucionador.
2. **Começo repetido.** Quem abre o jogo faz Protótipo e depois Cap. 1: p01/c1-01, p02/c1-02, p05/c1-05 e
   p04≈c1-04 se repetem, e "o trator pede 3 golpes" aparece 5 vezes (p08, p10, c1-12, c1-15, c1-20).
3. **Derrota não ensina.** Sem destaque do sobrevivente, sem "faltou quanto", com instrução errada.
4. **O Cap. 2 é o mais fraco e não tem o protagonista** (12/20 sem Caramelo; final com 48 posicionamentos).
5. **A ação não tem personalidade sonora**: Iara, Galafuz, Cobra e Boto tocam o som de vento
   (`redemoinho`); Batatão, Boitatá e Mula dividem o mesmo `fogo`; Lobisomem, Mãe-de-Ouro e Curupira
   não têm som de ação; não há música nem ambiente; o COMBO é falso nas fases de soma.
6. **Não há escolha de quem.** Real, mas só pesa depois de 1–5.

### 1.5 Caramelo: presença, uso e "presente sem precisar usar"

**Hoje [EXISTE].** A regra 2.4 e a interface deixam resolver sem posicionar todos. Mas `par` = tamanho
da mão nas 70 fases e a 10.2 proíbe vitória em Poder 1 com menos que `par`: **onde o Caramelo está, ele
é obrigatório**. Em Poder 2 a 10.4 permite economizar 1 guardião (pode ser ele), e a vitória vale só ★.

| Grupo (40 fases com Caramelo) | Fases | Leitura |
| --- | --- | --- |
| Sozinho na mão (6) | p01–p03, c1-01–c1-03 | lição do latido |
| Necessário, mas **isolado** (9) | p08, p10, c1-12, c1-15, c1-17, c1-20, c2-07, c2-11, c2-12 | faz a parte dele por soma; em p08 e c1-12 o empurrão nem importa (**sem utilidade real além de 1 de dano**) |
| A ação de alguém muda a de outro (25) | as demais | quase sempre via empurrão; conferir caso a caso com o comando `audit` (Etapa 1) |

**Sem Caramelo (30):** 11 tutoriais de outro guardião, 2 tutoriais em dupla (c2-08, c3-12) e 17 de
capítulo: c2-03, 05, 09, 10, 15, 17, 18, 20 e c3-03, 04, 11, 13, 14, 16, 17, 19, 20.

**"Presente sem precisar usar" exige Caramelo a mais na mão** (mão = `par` + 1) onde ele é opcional. Efeitos:

| Efeito | Detalhe |
| --- | --- |
| Estrelas (seção 7) | ★★★ pede usados ≤ `par`. Posicionar o Caramelo sem precisar dá **★★** ("Dá para vencer com N guardiões", texto já existe). Usar o protagonista custaria estrela: **decidir (D11)** |
| 10.2 e 10.3 | 10.2 segue valendo. Soluções com o Caramelo no lugar de outro passam a contar: a contagem muda e pode passar de 6 |
| Tutoriais | o Caramelo pode vencer **no lugar** do guardião ensinado. Remédio já pronto: a **âncora** do Infinito (DECISOES 2026-12-07: nenhuma solução de tamanho `par` vence sem o guardião da lição) |
| ★★ na interface | hoje nunca aparece (P20 obs. a); passa a aparecer |
| Solucionador | mão 4 → 5 nunca foi medida (c1-19 já leva 439 ms com 4) |

**Recomendação (D1, D2):** campanha e piloto com o Caramelo sempre na mão e posicionamento opcional; a
fase, não uma trava no RESOLVER, faz dele a melhor peça na maioria das fases não tutoriais (meta inicial:
o empurrão muda o resultado de outro guardião em ≥ 75 %; calibrar no teste), e algumas fases o deixam
dispensável de propósito. **Tutoriais solo de outros guardiões: exceção documentada** (mão de 1, Caramelo
só na arte), porque a lição precisa ser lida sem ruído. Não pôr o Caramelo nas 17 fases de uma vez
(regra 11.2 do pedido): só nas que forem refeitas.

### 1.6 Guardiões: identidade pedida × implementação real

As 12 direções de identidade do pedido **já descrevem o que está implementado** (RULES 4.1–4.12). Não há
habilidade a mudar para chegar nelas. O que falta é fase que as use e apresentação que as mostre.

| Guardião | Bate com a direção? | Situação | O que fazer |
| --- | --- | --- | --- |
| Caramelo | sim (único que empurra com Bateu) | centro de 25 fases; some no Cap. 2 | fases (Etapa 2), animação de "peito" (Etapa 4) |
| Saci | sim (X, até 2 casas, antidrone) | generalista do lançamento: Caramelo+Saci vence 10 de 16 fases de mão 2 com equipe livre | **não enfraquecer**; no banco, mapas em que a pedra corta a diagonal |
| Iara | sim | afoga em **qualquer rio do mapa** (4.6.1): a casa dela quase não importa (por isso c2-03 e c2-10 são fracas) | fases que exijam o "colado" ou o empurrão para o rio |
| Galafuz | sim | **a posição dele nunca muda o resultado** (4.8); em rio limpo é uma Iara mais fraca; 5/47 na auditoria | a decisão dele é **levar ou não**: ótimo candidato a banco. Mudança de regra só depois do teste (§3) |
| Cobra | sim (puxa para o rio) | complementa Iara/Galafuz | nada |
| Boto | sim | 5 fases; alvo já aparece na prévia | mais fases em que o empurrão escolhe o encantado |
| Boitatá | sim | só c2-18 fora do Cap. 1 no lançamento | trilha no Cap. 2 |
| Batatão, Boitatá, Mula | sim | **três de fogo** com o mesmo som e sem efeito próprio | assinatura visual e sonora distinta (Etapa 4) |
| Mula | sim (linha + fogo) | mesma geometria do latido, sem empurrar: complemento, não cópia | nada |
| Lobisomem, Mãe-de-Ouro | sim | mais fortes da auditoria (equipe livre), mas fora do lançamento e com mão fixa a força não pesa | **sem nerf**: controlar pelo banco |
| Curupira | sim | pago, sempre com Caramelo | não fortalecer |

**Atenção (D8):** "empurrar e deslocar exclusivo do Caramelo" já não vale ao pé da letra: a **Cobra puxa**
para o rio e o **ET abduz e solta**. Recomendo manter os dois (Cobra só leva para a água, sem direção nem
Bateu; ET é de temporada) e não criar nenhum outro deslocador.

### 1.7 Economia

| Ponto | Situação | Avaliação |
| --- | --- | --- |
| Moedas | 10 por ★ nova, 5 por ouro novo, Desafio 10/★, Infinito 5 por fase nova; gastam em evoluir (25 × n) e dica (60) | ok |
| Evoluir (Poder) | mais soluções, mas a vitória vale no máximo ★ ("Desligue a evolução para mais estrelas") | **confuso**: o jogador "melhora" e perde estrela. Apresentar como "Ajuda de Poder" e avisar **antes** do RESOLVER |
| Desbloqueio e fragmentos | bloqueado joga emprestado em Poder 1 | **não muda nada na campanha** hoje; só passa a valer com banco (Etapa 5) |
| Dicas | 7 grátis; 60 moedas; mostra casa e direção de 1 guardião | preço ok; em mão 2 é meia solução. Não mexer antes da telemetria |
| Pagar para vencer | Curupira emprestado; moedas não são vendidas | concordo: **não vender moedas enquanto comprarem Poder**; nada de monetização nesta fase |

### 1.8 Personagens novos (ET, Cuca, Caipora, Boi-bumbá, Negrinho do Pastoreio)

| Personagem | Hoje | Entra no plano? | Risco |
| --- | --- | --- | --- |
| ET de Varginha | regra completa (4.13), só sandbox, temporada | não muda; continua de temporada | já desloca (D8); mãos de 4 com ET passam de 5 s no solucionador (BLOQUEIOS P22) |
| Cuca | registrada como paga, sem regra | Etapa 7 | arte original (não a do Sítio/TV); é antagonista no folclore: definir por que ela "guarda" |
| Caipora | só arte base | Etapa 7, se entrar | **sobreposição com o Curupira**: em várias regiões são o mesmo ser; risco de "Curupira grátis" ao lado do pago. Habilidade não pode ser caminho/pegada |
| Boi-bumbá | só arte base | Etapa 7, se entrar | é figura de festa, não de lenda; um boi "investindo" puxa para **empurrão**, que é do Caramelo |
| Negrinho do Pastoreio | só arte base (cuidados já no manifesto) | **não jogável** até cumprir as condições abaixo | figura sensível |

Custo de cada guardião novo, pelo histórico (P05–P15, P22): regra, contratos do solucionador, ~30 testes,
sandbox, fases, arte de ação e som. Cinco novos dobram a sobreposição que já existe (§1.6). **Nenhum
jogável antes do lançamento.**

**Negrinho do Pastoreio** (o nome da lenda é "do Pastoreio"): na lenda é uma criança negra escravizada,
açoitada e morta. Antes de virar jogável:
1. consulta paga a pessoas negras com conhecimento do tema (educação, cultura afro-gaúcha, leitura sensível),
   inclusive sobre o nome de exibição;
2. **nunca pago, nunca prêmio de sorteio, nunca vendido**: monetizar essa figura é inaceitável;
3. nunca subordinado ao Caramelo, nunca alvo de piada; nada de corrente, açoite, pés descalços ou dor em
   arte, animação ou texto (o manifesto já reprova isso na arte);
4. se tiver papel, partir do lado de proteção da lenda (é a ele que se pede ajuda para achar o que se
   perdeu), definido **com** a consultoria, não antes;
5. alternativa válida: homenagem com contexto (tela Sobre, texto revisado), sem ser peça de jogo.

---

## 2. Recomendações aprovadas

| # | Recomendação | Origem |
| --- | --- | --- |
| R1 | Banco da fase (Caramelo + escolher 1 ou 2 de 3 ou 4), piloto em 6–8 fases; sem escolha livre agora | Marco |
| R2 | Fases fracas → clareza da derrota → animação e som; equipe e chefes depois | Marco (com o ajuste da §6.0) |
| R3 | Animação por código (tweens), sem animação gerada; manter 1×, 2× e pular | Marco + DECISOES 2026-12-06 |
| R4 | Empurrão exclusivo do Caramelo; nenhum guardião novo move invasor | Marco |
| R5 | Não mudar habilidades para "dar identidade": elas já batem com a direção pedida | §1.6 |
| R6 | Sem nerf/buff antes do banco e do teste | pedido §3 |
| R7 | Chefe = uma regra nova, uma resolução, validável pelo solucionador | CHEFES C0 |
| R8 | Não vender moedas enquanto compram Poder; nada de monetização agora | Marco |

## 3. Recomendações que precisam de ajuste

| # | Como estava | Ajuste |
| --- | --- | --- |
| A1 | "As 10 fases fracas" da análise | Sai **c1-05** (é problema de duplicata, §5) e **c3-03** (fora do lançamento); entram **c1-20** e **c2-20** (provas finais sem clímax). A Etapa 2 **absorve o P31** |
| A2 | "Caramelo obrigatório" | Leitura da §1.5 + exceção dos tutoriais solo (D1, D2) |
| A3 | Rei: couraça + firme (CHEFES C1); a análise sugeriu tirar o "firme" | As duas são **batalha de desgaste** (4 golpes de 1). Proposta: **couraça que quebra** (§6, Etapa 6) |
| A4 | Draga aprovada como está | Ok, com condição: toda fase da Draga tem **um rio limpo separado** onde a Iara afoga; o validador confere que a Iara causa dano em ≥ 1 solução |
| A5 | Clareza = seta do empurrão + alvo do Boto | Já existem. Clareza = sobrevivente, "faltou N", texto certo, passo a passo, COMBO honesto (Etapa 3) |
| A6 | Teste com 5 pessoas, critério "pediu mais fases?" | 8 pessoas em **duas rodadas de 4** (antes e depois), comportamento medido, telemetria (Etapa 1) |
| A7 | Galafuz `2P` em rio sujo [MUDANÇA DE REGRA] | Adiar. Alternativa a comparar depois do teste: Iara afoga só na **região de rio dela** (como a Cobra), deixando o Galafuz como o do rio inteiro. As duas são mudança de regra (8 e 19 fases) |
| A8 | Protótipo | Decidir (D4): **virar "Treino" opcional** fora do caminho (recomendado) ou manter e diferenciar as duplicatas |

## 4. O que não recomendo

| Ideia | Por quê |
| --- | --- |
| Escolha livre entre todos os desbloqueados, agora | equipe dominante (Caramelo+Lobisomem+Mãe resolve 16/21 de mão 3); desbloqueio vira poder; o Curupira pago vira vantagem |
| Banco em todas as fases | cansa no celular e multiplica o validador; o pedido proíbe antes do piloto |
| Jogador escolher a ordem de ação | até 24× mais busca, invalida as 70 fases, piora a leitura; "quem faz o quê" já cria a decisão |
| Empurrão em cadeia, colisão que fere os dois, empurrão de 2 casas no Poder 2 | muda todas as fases com Bateu; Poder virando regra fere as 3★ sem gastar |
| Invasor que anda sozinho / turnos | não cabe numa resolução; o solucionador não valida |
| Chefe em duas ondas | dobra o custo do solucionador; só depois do lançamento |
| Pôr o Caramelo nas 17 fases que não o têm de uma vez | mudança em massa; refazer só as que já precisam |
| Mudar Iara ou Galafuz antes do teste | sem dado humano, é nerf/buff por número |
| Guardião novo jogável antes do lançamento | escopo (§1.8) |
| Prévia da cadeia inteira | entrega a solução (decisão do P23) |
| Zoom de câmera, ação > 0,6 s | ritmo; o tremor que existe basta |
| Medalhas e vitórias alternativas agora | validador novo; depois do banco |
| Itens que mudam regra, vidas/energia, sorteio | quebram a garantia de 3★ sem gastar |

---

## 5. Fases

### 5.1 As 70 fases

Tipo: **D** descoberta · **R** rápida · **E** estratégica · **X** desafio. Veredito: **manter**,
**ajustar A** (Etapa 2, lote do lançamento), **ajustar B** (depois), **P** (depende da decisão do
Protótipo, D4: se ele virar Treino, nada muda; se ficar no caminho, a fase do capítulo diverge).
"soma" = nenhuma ação muda o que a outra faz (auditoria, conferido nos JSON).

| Fase | Nome | Tipo | Veredito | Motivo |
| --- | --- | --- | --- | --- |
| p01 | Primeiro latido | D | P | duplicata de c1-01 |
| p02 | Bateu! | D | P | duplicata de c1-02; quase igual a p03 |
| p03 | Escorrega, turista | D | manter | ensina o deslize |
| p04 | Redemoinho do Saci | D | P | quase igual a c1-04 |
| p05 | Late e gira | E | manter | 1 solução, gulosa 3 %: bom primeiro combo |
| p06 | A voz da Iara | D | P | duplicata de c2-01 (2 posicionamentos) |
| p07 | Para o rio! | D | manter | primeira cadeia empurra→afoga |
| p08 | Tratorzão do Desmate | D | ajustar B | soma; empurrão inútil; 1ª de 5 "trator = 3 golpes" |
| p09 | Turista no rio | E | manter | interação obrigatória, gulosa 0 % |
| p10 | A mata em festa | R | ajustar B | final sem clímax; dica "a ordem 1, 2, 3" é falsa; soma |
| c1-01 | Late, Caramelo! | D | manter | lição do latido |
| c1-02 | Pedra no caminho | D | manter | lição do Bateu |
| c1-03 | Fila de lenhadores | R | manter | solo curta, certo no início |
| c1-04 | Saci no redemoinho | D | manter | tutorial |
| c1-05 | Empurra e roda | R | P | mesma mão e invasores de p05, e mais fácil (gulosa 100 %) |
| c1-06 | Selfie na beira | E | manter | deslize + diagonal, gulosa 0 % |
| c1-07 | Pegadas do Curupira | D | manter | tutorial em dupla com Caramelo |
| c1-08 | Muro invisível | E | manter | pegada + empurrão |
| c1-09 | Trio na pegada | X | manter (observar) | mão 3 na fase 9 (1 em 32 mil): possível pico; o teste decide (P31) |
| c1-10 | Bola de fogo | D | manter | tutorial |
| c1-11 | Quina de pedra | E | manter | ricochete + Bateu |
| c1-12 | Trator não sai | — | **ajustar A** | soma 5/5; empurrão inútil; 2ª vez do trator |
| c1-13 | Trilha em chamas | D | manter | tutorial |
| c1-14 | Puxa pro fogo | E | manter | empurra→trilha, gulosa 0 %: modelo do que queremos |
| c1-15 | Trator na brasa | — | **ajustar A** | soma 3/3; 3ª vez do trator |
| c1-16 | Trilha sem saída | X | manter | três guardiões dependentes |
| c1-17 | Trio em ordem | — | **ajustar A** | soma 3/3; nome e dica prometem ordem; ricochete decorativo (STATUS P08 a) |
| c1-18 | Beira do rio em fogo | E | manter | gulosa 0 % |
| c1-19 | Mata fechada | X | manter | mão 4 com interação |
| c1-20 | Prova da Mata | — | **ajustar A** | 4 guardiões em soma: difícil só pela combinatória (1 em 81 mil) |
| c2-01 | Canto da Iara | D | manter | tutorial (duplicata tratada em p06) |
| c2-02 | Banho forçado | R | manter | empurra→afoga; só a mão original vence |
| c2-03 | Roda na lagoa | — | **ajustar A** | duas tarefas separadas; sem Caramelo |
| c2-04 | Fogo de rio | D | manter | todas as 3 casas vencem, mas o Galafuz sozinho não tem casa errada (4.8) |
| c2-05 | Água barrenta | — | **ajustar A** | 4 posicionamentos: sorteio; sem Caramelo |
| c2-06 | Banho de lama | R | manter | rio sujo + empurrão |
| c2-07 | Lamaçal | R | ajustar B | soma; repete a lição de c2-05; Caramelo isolado |
| c2-08 | Encanto do Boto | D | manter | tutorial em dupla |
| c2-09 | Chega mais perto | — | **ajustar A** | aglomerado óbvio; sem Caramelo |
| c2-10 | Baile na beira | — | **ajustar A** | Iara resolve 3 de 5 de qualquer rio; sem Caramelo |
| c2-11 | Zum-zum no céu | D | manter | soma, mas ensina o drone como parede |
| c2-12 | Bola no ar | D | manter (observar) | 1 solução e soma; a lição (ricochete até o drone) vale |
| c2-13 | Drone na lama | E | manter | gulosa 0 % |
| c2-14 | A Cobra acordou | D | manter | tutorial |
| c2-15 | Puxa e queima | E | manter | puxão prepara o Galafuz |
| c2-16 | Abraço apertado | E | manter | cadeia com 1 solução |
| c2-17 | Rio sem lei | E | manter (observar) | só 30 posicionamentos, mas a interação é real |
| c2-18 | Boto, brasa e Cobra | — | **ajustar A** | dica promete combo; soma 3/3; Poder 2 dá 17× |
| c2-19 | Mata ciliar | X | manter | mão 4 com interação |
| c2-20 | Prova do Rio | — | **ajustar A** | final do lançamento: 48 posicionamentos (1 em 24); sem Caramelo |
| c3-01 | Lua cheia | D | manter | tutorial |
| c3-02 | Uivo e latido | R | manter | empurra para o Lobisomem |
| c3-03 | Sol de rachar | — | ajustar B | soma; fora do lançamento |
| c3-04 | Puxão ao luar | R | manter | puxa para o Lobisomem |
| c3-05 | Mula sem Cabeça | D | manter | tutorial |
| c3-06 | Pisou na brasa | E | manter | fogo + empurrão |
| c3-07 | Selfie na fogueira | E | manter | gulosa 0 % |
| c3-08 | Brasa ao luar | X | manter | três dependentes |
| c3-09 | Desliga a live | D | manter | tutorial |
| c3-10 | Escudo de selfie | E | manter | escudo + fogo |
| c3-11 | Live da madrugada | E | manter | gulosa 0 % |
| c3-12 | Brilho do garimpo | D | manter | tutorial em dupla |
| c3-13 | Resto é ouro | E | manter | finalização |
| c3-14 | Ouro sem filtro | R | manter | gulosa vence: finalizar é a identidade da Mãe |
| c3-15 | Pegada ao luar | X | manter | três dependentes |
| c3-16 | Lobisomem do rio | E | manter (observar) | 120 posicionamentos, gulosa vence |
| c3-17 | Encanto dourado | R | manter | rápida coerente |
| c3-18 | Trilha da Mula | E | manter | fogo + trilha |
| c3-19 | Rio assombrado | X | manter | mão 4 com interação |
| c3-20 | Prova do Interior | X | manter | 6 soluções, gulosa 0 %: o melhor final |

Resumo: **51 manter** (4 em observação), **10 ajustar A**, **4 ajustar B**, **5 dependem do Protótipo**.
Pelas categorias do pedido: fáceis/sem pensar = c2-03, c2-05, c2-09, c2-10, c3-03; independentes = as 15
de soma; nenhum guardião é inútil no sentido estrito (10.2), mas o empurrão é inútil em p08 e c1-12;
repetitivas = 4 pares do Protótipo + 5× trator + c2-05/c2-07; dificuldade só por quantidade = c1-20,
c1-12, c1-15, p10; pouco exploradas = Boto, Galafuz, Boitatá no Cap. 2.

### 5.2 Detalhe das fases a ajustar

Toda proposta abaixo é **direção para o `level-designer`**: nada passou pelo validador.

| Fase | Problema (conferido no JSON) | Recomendação |
| --- | --- | --- |
| **c2-05** | rio só em (0,1)–(0,3) e (3,1)–(3,2); o Garimpeiro (0,2) suja a coluna 0; dois aquáticos para 3 casas: 4 posicionamentos, 1 vence | Caramelo + Iara: o latido empurra o Garimpeiro para dentro do rio limpo e ele suja a casa ao entrar (5.1.4). A lição do rio sujo vem de uma escolha do jogador. Mais rio |
| **c2-10** | Turista (1,1), Lenhador (3,2) e Grileiro (4,2) já no rio: a Iara afoga os três de qualquer casa | Caramelo + Boto: o empurrão muda quem é o "mais perto" do Boto (4.7.1 usa a casa do momento). "O latido escolhe o encantado" é lição nova e do protagonista |
| **c2-03** | Grileiros (5,2) e (5,5) no rio; Saci em (4,1) pega (3,0) e (5,0): duas tarefas | Caramelo + Iara: alvos na margem; o jogador escolhe quem o latido joga na lagoa. O Saci só volta se pegar quem o empurrão deixa na diagonal |
| **c2-09** | 4 invasores colados em (2,0),(2,1),(3,1),(2,2): encantar (2,1) acerta os 3 vizinhos e a bola fecha | Uma **isca** isolada perto de onde o Boto quer ficar: sem tirá-la (latido, ordem 2), o encanto vai para o lugar errado |
| **c2-18** | dica "na mesma jogada", mas cada um faz o seu; Poder 2 dá 52 vitórias contra 3 | Exigir que o puxão (ordem 3) ponha alguém colado no encantado (ordem 5); baixar `margin_cap` |
| **c2-20** | 3 aquáticos + Saci em ~7 casas de rio: 48 posicionamentos | Caramelo + 3, mais terra, duas cadeias (empurra→rio→afoga; puxa→Galafuz). Se a Draga for aprovada, ela vira o clímax e esta fase fica como prova anterior |
| **c1-12** | dica "junte três golpes"; 5/5 por soma; latido só dá 1 no trator (firme) | Trator como **parede**: empurrar outro contra ele (Bateu). Conta a fazer: com mão ≤ 2 (P31) e só Caramelo/Saci/Batatão/Curupira, o trator (vida 3, firme) **não morre** (máx. 2). Ou o trator só entra depois do Boitatá (c1-13), ou a c1-12 fica sem trator |
| **c1-15** | latido, Saci e Boitatá, cada um por si | Caramelo + Boitatá: na mesma linha, o latido fere o trator (longe) e joga o grileiro (perto) contra ele (Bateu); o Boitatá fecha o trator na trilha. Um latido, duas coisas |
| **c1-17** | "Trio em ordem", mas a ordem não importa; ricochete decorativo | O empurrão (2) põe alguém no caminho da bola **depois** do ricochete (7); senão renomear |
| **c1-20** | 4 guardiões, cada um no seu canto | Duas cadeias que se cruzam (empurra para a trilha e para o caminho da bola); ou virar o Rei (Etapa 6) |
| p08, p10 | soma; dica falsa em p10 | Só se o Protótipo ficar no caminho: p08 com empurrão contra o trator; p10 com cadeia empurra→rio→afoga e dica nova |
| c2-07 | repete a lição de c2-05 | Depois de refazer c2-05, dar à c2-07 outra ideia de rio sujo (ex.: Cobra puxando o Garimpeiro) |
| c3-03 | Saci (2,5) pega os três; Lobisomem (3,3) fecha | Caramelo + Lobisomem de dia: trazer para perto com Bateu (quando o Cap. 3 voltar ao plano) |

Regras do lote: manter `id` e nome quando der (estrelas gravadas continuam; registrar em DECISOES);
cada fase não tutorial sem "soma", chute < 1 %, 1–6 soluções, margem 10.4; não mexer nas fases "manter".

---

## 6. Plano técnico por etapas

### 6.0 Ordem: a do Marco × teste humano obrigatório

O Marco pediu fases → clareza → animação, equipe e chefes depois. O pedido (§9) exige teste humano
antes de ampliar escopo. **Concordo com a ordem e com equipe/chefes depois. Discordo de deixar o teste
todo para o fim**, por quatro motivos:
1. sem uma rodada **antes**, não há como saber se fases e clareza melhoraram alguma coisa;
2. o P31 já depende do teste;
3. uma sessão de 20–30 min cobre Protótipo e Cap. 1, enquanto o lote A é quase todo do Cap. 2: dá
   para fazer os dois **em paralelo** sem jogar trabalho fora;
4. se as pessoas não entenderem as regras, consertar fase não resolve.

Há também um motivo prático a favor da ordem do Marco: o P29 ainda mexe em `game_screen.gd` e `board.gd`;
clareza e animação só depois do merge.

**Ordem recomendada:** E0 → E1 (P27 + rodada 1 com 4 pessoas) ∥ E2 lote A do Cap. 2 → E2 Cap. 1 (com os
dados) → E3 → E4 → **rodada 2 (4 pessoas)** → E5 → E6 → E7.

### Etapa 0 — Validação do estado atual
1. Terminar e fazer merge do P29; ninguém mexe em `game_screen.gd`/`board.gd` antes.
2. `bash tools/check_all.sh` no `main` depois do merge: `GATE: OK`; anotar nº de testes.
3. Conferir a §1.1 no código (status dos efeitos animados; voo e pulo de vitória no aparelho).
4. Decisões D1–D11 (§11) registradas em `docs/DECISOES.md` pelo designer.
5. Reescrever o P31 para caber na Etapa 2 (sem dois planos para c1-12/c1-15).

### Etapa 1 — Validação do gameplay
1. **P27** como especificado, com 2 campos a mais: invasores que sobraram em cada derrota; se usou
   "Pular animação". Se travar, a rodada 1 acontece com gravação de tela.
2. **Comando `audit`** (de `reports/auditoria/*.gd` para `tools/`), **fora do gate**: métricas por fase,
   avisos (não reprovação), e a coluna nova "o empurrão muda o resultado de outro guardião".
3. **Roteiro novo** em `docs/TESTE_HUMANO.md` (8 pessoas):
   - Perfis: 3 casuais de celular, 3 de puzzle/estratégia, 2 de fora do nicho; ninguém da família ou do
     projeto; 4 por rodada, misturando perfis.
   - Preparação: perfil zerado (rodada 2: segunda sessão com perfil pronto em c2-01); gravar tela e
     mãos com consentimento; telemetria ligada.
   - Fala única: "É um jogo. Joga aí." Sem explicar regras. **Intervenção** só se a pessoa ficar 3 min
     sem tocar ou disser que vai parar por não entender: "Toque num guardião e veja o que ele faria"
     (anotar como intervenção).
   - Aos 15 min: "Pode parar quando quiser." Medir quanto tempo continua.
   - No fim: mostrar uma derrota dela de novo e perguntar "o que aconteceu aí?"; "o que o Caramelo faz?"
     e "o que faz [outro que ela usou]?"; "teve fase em que você pensou e acertou? E uma que pareceu
     sorte ou conta?"; escala 1–5 "senti que tomei decisões".
   - Critérios (indicativos, amostra pequena; problema visto em 2+ pessoas = real, em 1 = hipótese):

| Medida | Como | Meta |
| --- | --- | --- |
| Tempo até o 1º RESOLVER | telemetria | mediana ≤ 90 s |
| Entende habilidades | explica Caramelo + 1 outro corretamente | ≥ 6 de 8 |
| Explica a derrota | resposta × eventos da resolução | ≥ 6 de 8 na rodada 2 (rodada 1 = linha de base) |
| Interesse | continua ≥ 5 min depois de "pode parar" | ≥ 5 de 8 |
| Repete por vontade | volta a fase vencida e sobe estrela (telemetria) | ≥ 3 de 8 |
| Decide × faz conta | cita uma fase em que "pensou e acertou"; nota ≥ 4 | ≥ 5 de 8 |
| Trava | > 5 derrotas na mesma fase ou > 3 min parado | anotar a fase; 2+ pessoas na mesma = ajustar |

4. Cruzar auditoria × rodada 1 e reordenar o lote do Cap. 1 da Etapa 2.

### Etapa 2 — Revisão da campanha
1. Lote A, Cap. 2 primeiro: c2-05, c2-10, c2-03, c2-09, c2-18, c2-20 (todas ganham o Caramelo).
2. Lote A, Cap. 1, com os dados da rodada 1 (absorve o P31): c1-12, c1-15, c1-17, c1-20.
3. Lote B e duplicatas conforme D4, depois.
4. Cada fase: `validate`, `audit` (sem "soma" fora de rápida declarada), `playtest`, `hint_examples`,
   DECISOES com a troca. Fluxo: `level-designer` → `solver-engineer` só se travar → gate → revisor.

### Etapa 3 — Clareza das partidas [PROPOSTA, só interface; nenhuma regra muda]
1. Derrota: sobreviventes piscam com a vida que sobrou; título "Faltou derrubar: Grileiro (1 de vida)";
   linha "Faltou N de vida no total"; texto sem "ordem do combo" ("Mude onde os guardiões ficam").
2. Diagnóstico por sobrevivente, tirado dos eventos: "ninguém acertou" ou "levou 1 de 2".
3. Botão "Ver passo a passo": a mesma lista de eventos, um por toque, com a seta do movimento.
4. Guardião da vez destacado durante a resolução (1-2-3), para a ordem fixa ser vista.
5. COMBO honesto: "Cadeia!" só para dano em invasor já movido/puxado/solto nesta resolução ou dano de
   ambiente; o "Combo: N golpes" do resultado continua igual (Desafio do Dia usa).
6. Poder: aviso **antes** do RESOLVER quando algum posicionado está evoluído ("vale no máximo ★").

### Etapa 4 — Animações e áudio
1. Assinatura por guardião (tween, ≤ 0,6 s em 1×): Caramelo avança o peito e a onda segue a linha;
   Saci gira e o redemoinho corre as diagonais; Iara ondula e a água sobe nas casas de rio; Galafuz brilho
   em todo rio; Cobra puxão em curva; Boto corações até o encantado; Batatão bola com faísca no
   ricochete; Boitatá fogo correndo a trilha; Mula rastro de fogo; Lobisomem tela escurece 100 ms + uivo;
   Mãe-de-Ouro moedas saindo do derrotado; Curupira pegadas uma a uma.
2. Reação do invasor: pisca branco e recua; `firm` treme; escudo estoura; afogou afunda; tonto
   estrelinhas; queimou fumaça; pausa de impacto 60–80 ms só no Bateu.
3. Vitória ≤ 1,2 s; derrota ≤ 1 s; fase de 4 guardiões ≤ 5 s em 1×; 2× e pular cortam tudo.
4. Áudio:
   - sessão de escuta dos 12 sons com o Marco (aprova ou troca cada um);
   - sons próprios: água (Iara, Galafuz, Cobra), Boto, uivo, moedas, Curupira, galope/relincho da Mula,
     estalo de brasa do Boitatá, bola rolando; Bateu, Tonto, escudo, `firm`;
   - **música**: 1 tema de menu + 1 loop de jogo; **ambiente**: 1 loop contínuo por capítulo (Mata:
     pássaros e insetos; Rio: água; noite: grilos), baixo, abaixando durante a resolução;
   - volumes separados Música / Efeitos (o ícone `icone_musica` já está no manifesto);
   - OGG em loop de 60–90 s; licença de cada faixa registrada em `art/creditos.csv`.

### Rodada 2 do teste (portão para ampliar escopo)
4 pessoas, roteiro igual, segunda sessão no Cap. 2. Sem bater as metas da Etapa 1, voltar às Etapas 2–4
antes de banco e chefes.

### Etapa 5 — Protótipo de seleção de equipe
1. Spec (designer): `bank`, `picks`; equipe = Caramelo + escolhidos; posicionar o Caramelo opcional;
   `par` = menor equipe vencedora; regras de qualidade: ≥ 2 equipes vencem; ≥ 1 não vence; cada
   vencedora com 1–6 soluções; nenhuma equipe vence > 40 % das fases do piloto; nenhum pago no banco; só
   guardiões já ensinados e garantidos sem pagar.
2. **6 fases-piloto fora da campanha** (`data/levels/piloto_banco/`, visíveis só como "Treino de equipe"),
   só com o elenco do lançamento: 2 da Mata (escolher 1 de Saci/Batatão/Boitatá), 3 do Rio (1 ou 2 de
   Iara/Galafuz/Cobra/Boto/Saci), 1 prova (2 de 4).
3. Validador por equipe (cópia da fase com `hand` = equipe; `rules.gd` não muda), dica por equipe.
4. Medir: equipes vencedoras, soluções por equipe e se os **eventos-chave** diferem entre equipes
   (afogar × trilha × Bateu = estratégia diferente; mesmas casas com outro guardião = não).
5. Protótipo de papel com 4 pessoas antes da tela; depois sandbox.
6. Relatório ao Marco **antes** de qualquer fase da campanha ganhar banco.

### Etapa 6 — Chefes (só depois de aprovados)

| Chefe | Compatível com motor e validador? | Problema | Recomendação |
| --- | --- | --- | --- |
| Rei (fim do Cap. 1) | sim (teto de dano 1) | couraça + firme = 4 golpes de 1: **desgaste**; sem "firme" continua desgaste | [PROPOSTA] **couraça que quebra**: enquanto tiver couraça, dano de guardião não fere; o primeiro dano de ambiente (Bateu, Tonto, Queimou) tira 1 e quebra a couraça; depois, dano normal. Vida 3, não firme. Frase: "O Rei só sente golpe depois de bater em alguma coisa." Vira o chefe do Caramelo (único que empurra), com Mula/Curupira/pedra preparando. Solucionador: o teto sem couraça continua limite válido (só perde poda); exige estado novo no invasor, como o escudo. Mãe-de-Ouro contra couraça: definir |
| Draga (fim do Cap. 2) | sim (fase 0, como o Garimpeiro) | Iara inútil no rio dela; gerador sem "gêmeo" (`_dirt_decides`) | aprovar com A4; fase feita à mão |
| Coronel (fim do Cap. 3) | sim (só posicionamento, via `_cell_error`) | Cap. 3 fora do lançamento | aprovar; implementar com o Cap. 3 |

Comum: cartão de entrada com fala, barra de vida, som próprio. Decidir se o chefe é a fase 20 ou uma 21ª
(testes de capítulo contam 20 fases; perfil e chave de estrelas).

### Etapa 7 — Expansão
Cap. 3 no lançamento ou como atualização; Coronel; modo de escolha livre (Caramelo não obrigatório);
coleção de soluções (+moedas por solução nova); personagens novos (§1.8); monetização só depois disso.

---

## 7. Riscos de cada mudança

| Mudança | Risco | Mitigação |
| --- | --- | --- |
| Refazer fases (E2) | estrela gravada passa a valer numa fase diferente; `hint_examples` e playtest mudam; o sem-repetição do Infinito compara com a campanha (`infinite --check` pode acusar colisão) | manter ids; DECISOES; rodar `validate` completo (inclui o Infinito) |
| Caramelo a mais na mão | contagem de soluções muda; Caramelo vence tutorial no lugar do outro; ★★ ao usá-lo; mão 5 no solucionador | âncora; tutoriais como exceção; medir tempo antes |
| Absorver o P31 | conta do trator não fecha com mão ≤ 2 antes do Boitatá | decidir na E2 (§5.2) |
| Clareza (E3) | conflito com o P29; passo a passo com estado errado; texto longo no celular | só depois do merge; testar com a lista de eventos (determinística) |
| Animação (E4) | ritmo; FPS em celular **nunca medido**; texturas ~100 MB (P-ARTE) | tetos de tempo; medir no aparelho; pular corta tudo |
| Áudio (E4) | loop cansa; APK maior; licença | loops longos e baixos; OGG; créditos |
| Banco (E5) | validador `C(n,k)` vezes por fase; tela nova; dica por equipe; equipe dominante; pagar para vencer | piloto fora da campanha; regras de qualidade; pago fora do banco; Desafio e Infinito sem banco |
| Rei proposto | estado novo no invasor; teto do solucionador | `solver-engineer` revisa antes da regra |
| Draga | gerador | fase à mão |
| Teste humano | amostra pequena, recrutamento, viés de quem conduz | duas rodadas, roteiro fixo, gravação |
| Personagens novos | escopo; sobreposição; Negrinho: dano real a pessoas | Etapa 7; consulta antes de qualquer regra |

## 8. Critérios de conclusão

| Etapa | Pronto quando |
| --- | --- |
| 0 | P29 no `main`; `GATE: OK`; D1–D11 em DECISOES; P31 reescrito |
| 1 | P27 com `GATE: OK` e revisor `APROVADO`; `audit` reproduz `reports/auditoria`; 4 sessões anotadas; relatório com os problemas vistos em 2+ pessoas |
| 2 | 10 fases do lote A passam em `validate`; nenhuma "soma" no `audit`; as 6 do Cap. 2 com Caramelo mudando o resultado de outro; playtest 0 falhas; revisor `APROVADO` |
| 3 | testes de interface; nenhuma regra nem golden muda; rodada 2: ≥ 6/8 explicam a derrota |
| 4 | tetos de tempo medidos; Marco aprova sons e um vídeo de 30 s por capítulo; FPS medido em celular |
| Rodada 2 | metas da Etapa 1 atingidas ou plano de correção registrado |
| 5 | 6 fases-piloto com as regras de qualidade; relatório de equipes; decisão do Marco |
| 6 | chefes aprovados viram RULES 5.4+; testes dos casos; `validate`; cada chefe com ≥ 2 caminhos (equipes ou soluções) |
| 7 | só com ordem do Marco |

## 9. Arquivos que provavelmente mudam

| Etapa | Arquivos |
| --- | --- |
| 0 | `docs/DECISOES.md`, `docs/PROMPTS.md` (P31), `docs/STATUS.md` |
| 1 | `scripts/ui/telemetry.gd` (novo), ganchos em `scripts/ui/game_screen.gd`, `scripts/ui/settings_screen.gd`, `tools/audit_levels.gd` (novo), `tools/godot.sh`, `docs/TESTE_HUMANO.md`, testes novos |
| 2 | `data/levels/cap1_mata/*.json`, `data/levels/cap2_rio/*.json` (só as do lote), `data/hint_examples.json`, `docs/capitulos/cap1.md` e `cap2.md`, `docs/DECISOES.md` |
| 3 | `scripts/ui/game_screen.gd`, `scripts/board.gd`, `scripts/ui/event_fx.gd`, testes de interface |
| 4 | `scripts/ui/board_art.gd`, `scripts/ui/token.gd`, `scripts/ui/game_screen.gd`, `scripts/ui/event_fx.gd`, `scripts/ui/audio.gd`, `scripts/ui/settings.gd`, `assets/audio/`, `art/manifesto.json`, `art/creditos.csv` |
| 5 | `docs/RULES.md` (2.4, 9, 10), `scripts/level_loader.gd`, `tools/validate_levels.gd`, tela de escolha (nova), `scripts/ui/hint_panel.gd`, `data/levels/piloto_banco/` (novo) |
| 6 | `docs/CHEFES.md` → `docs/RULES.md`, `scripts/rules.gd`, `scripts/rules/actions.gd`, `scripts/data/enemies.gd`, carregador, fases finais |

## 10. Complexidade

| Item | Complexidade |
| --- | --- |
| Etapa 0 | baixa |
| P27 + `audit` + roteiro | baixa |
| Lote A (10 fases) | média (c2-20 e c1-20: média-alta) |
| Clareza | média |
| Animação por código | média |
| Áudio (sons + música + ambiente + volumes) | média |
| Banco piloto | alta |
| Rei proposto | média; Draga média; Coronel baixa-média |
| Personagem novo (cada) | alta |

---

## 11. O que precisa da aprovação do Marco

| # | Decisão | Recomendação |
| --- | --- | --- |
| D1 | Caramelo na campanha | sempre na equipe, posicionar opcional; modo livre futuro sem obrigação |
| D2 | Tutoriais solo de outros guardiões | exceção: mão de 1, Caramelo só na arte |
| D3 | Ordem do trabalho | a sua, com a rodada 1 do teste em paralelo à Etapa 2 e a rodada 2 antes de banco e chefes |
| D4 | Protótipo | vira "Treino" opcional, fora do caminho principal |
| D5 | Lista das 10 fases | lote A da §5 (troca c1-05/c3-03 por c1-20/c2-20) e o P31 entra na Etapa 2 |
| D6 | Chefe Rei | estudar a "couraça que quebra" no lugar da couraça + firme |
| D7 | "Um só ambiente" | um som ambiente contínuo por capítulo + música; confirmar se era isso |
| D8 | Cobra puxa e ET abduz | manter os dois; nenhum outro guardião desloca |
| D9 | Negrinho do Pastoreio | não jogável até a consulta; nunca pago |
| D10 | Ordem de ação | manter fixa |
| D11 | Usar o Caramelo sem precisar | vale ★★ (como hoje para qualquer guardião a mais) |

**APROVADO em 2026-12-09** (Marco: "aprovo o plano"; D1–D11 como recomendadas). ~~Até a aprovação, nenhum arquivo além deste documento muda.~~
