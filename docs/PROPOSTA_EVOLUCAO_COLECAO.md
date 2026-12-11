# Proposta: evolução e coleção de cartas dos guardiões

> **Adendo 2026-12-09 (aprovada; pedido do Marco "nivel que hero vai ganhando ... upar
> habilidade"):** o nível do herói (1–30, calculado dos fragmentos, +10 moedas por nível) e a
> habilidade (★3 → 2, ★4 → 3, valendo só nas Provas) estão em `docs/PROGRESSAO.md` §20. Os
> 10/30/60/100 fragmentos da §4.3 viram **Nv 5 / 10 / 20 / 30** (8/23/58/98 fragmentos). O
> "perfil v5" da §6 passa a ser "a próxima versão livre depois da energia". Fila: P43–P45 em
> `docs/PROMPTS.md`.
>
> **Adendo 2026-12-11 (P46, proposta que aguarda o OK-P46; Fase J, decisão do Marco de
> 2026-12-10):** subir estrela da carta **gasta fragmentos**. Se aprovado, caem aqui: "os
> fragmentos continuam não sendo gastos" (§4.3), a ★ calculada por 10/30/60/100 (§4.3, M8) e o
> `card_stars` (§6, C3); a ★ das cartas pagas deixa de subir emprestada (M4); o M1 (Ajuda) vai a
> decisão do Marco. Lista completa em `docs/PROGRESSAO.md` §22.10–§22.12.

2026-12-09 · `designer-regras` · **Proposta para aprovação do Marco. Nada aqui foi implementado.**
`docs/RULES.md`, `docs/PROGRESSAO.md`, `docs/INFINITO.md`, `docs/CARTOES.md`, código, fases e testes
continuam como estão. Só mudam depois do "aprovado".

Pedido do Marco: "personagens vão ter ação, vão se movimentar dentro do jogo e vai ter as cartas onde
vamos upando eles e eles ficam mais fortes? algo assim". O jogo precisa ser divertido e desafiador, com
movimentos e ataques bonitos. A Cuca é paga e forte, o Curupira é pago e emprestado nas fases, e o
Caramelo é a essência do jogo.

Restrições fixas: 3★ sem dinheiro real · nada de pay-to-win · regras puras e determinísticas · só o
Caramelo empurra · compra só pelo `FakePurchaseProvider` · toda fase vencível em Poder 1.

Base: PROGRESSAO §1–§10, §15; RULES 3.3, 7, 10; CARTOES; PLANO_EVOLUCAO §1.7, Etapas 4, 5 e 7, §4;
PROPOSTA_CUCA §5; ANALISE_JOGABILIDADE §6 e §9; `scripts/data/guardians.gd`; DECISOES (P17).

> **MUDANÇA DE REGRA (só se o modelo recomendado for aprovado):** o nível deixa de dar Poder
> (PROGRESSAO §2, §3, §6, §8, §10, §12; RULES 3.3, só o texto sobre a origem do Poder; INFINITO §8).
> **A resolução não muda**: nenhum golden, nenhuma das 70 fases, nada no solucionador.
> Testes afetados (a reescrever, nunca afrouxar): `tests/test_economia.gd` (22 usos de
> `power_for_level`/`evolve`/`simulate_free_player`), `tests/test_perfil.gd` (12),
> `tests/test_guardiao_pago.gd` (5 + o texto da evolução), `tests/test_infinito.gd` (2 + 2 textos),
> `tests/test_desafio.gd` (1), `tests/test_salvar_carregar.gd` (1). Saída do `validate`: a linha
> "Jogador sem gastar ... Caramelo NvN (Poder P)" muda de texto.

---

## 1. Diagnóstico

### 1.1 O que funciona (manter)

| Ponto | Por quê |
| --- | --- |
| Determinismo e "só o que é novo paga" | sem farm e sem estado escondido; dá para testar tudo |
| Empréstimo em Poder 1 | toda fase é jogável com a mão inteira; o Curupira pago não decide nada |
| Evolução desligada por padrão | é o que mantém as 3★ possíveis para todo mundo (DECISOES P17) |
| Cartão de uma frase (CARTOES) | é a regra lida em 2 segundos no celular; é ótimo como **verso** de uma carta |
| Moedas para dica (60) | dá destino às moedas sem tocar na solução |

### 1.2 O que desmotiva (o problema real)

1. **Evoluir é punido.** Gastar moedas dá Poder, e o Poder tira estrela (RULES 7.1: no máximo ★). O
   jogador "melhora" o guardião e é mandado desligar a melhora ("Desligue a evolução para mais estrelas").
   Hoje o sistema de progresso ensina que progredir é ruim.
2. **Os níveis 2 a 9 não fazem nada.** O jogador gasta 1.125 moedas e vê só "Caramelo subiu para o Nv 4."
   nove vezes, sem nenhuma mudança visível, sonora ou de regra.
3. **Quem não paga quase não chega a evoluir.** A campanha inteira dá cerca de 2.100 moedas. Com elas,
   um guardião chega a Poder 2 (em c2-09), e nenhum chega a Poder 3. Os outros 11 guardiões ficam em Nv1
   para sempre (§10).
4. **Para Curupira, ET e Cuca, a evolução é só negativa.** O Poder não muda nada na regra deles (o
   Tonto é dano de ambiente, igual a 1), mas conta para as estrelas. Quem compra o Curupira e o evolui
   perde estrela e não ganha nada. É o pior lugar possível para ter esse defeito: o produto pago.
5. **Desbloquear não muda nada na campanha.** Com o empréstimo, todo guardião bloqueado já joga. Os
   fragmentos não servem para nada depois do desbloqueio, e as "estrelas de guardião" (1–5) existem no
   perfil sem efeito nenhum.
6. **Os cartões não são cartas.** São texto de regra numa linha. Não têm arte, nível, raridade
   visível nem nada para colecionar. Hoje o jogo não tem nada que dê ao jogador a sensação de "esse
   guardião é meu e eu caprichei nele".
7. **Tem moeda demais para um destino só.** Moedas, fragmentos, nível, estrelas de guardião, dicas e
   Poder são seis números para pouca decisão.

### 1.3 O ponto que precisa ser dito sem rodeio

"Ficar mais forte" num quebra-cabeça de solução exata significa **a fase ficar mais fácil**. O Poder 2
dá ≥ 5× mais vitórias em 35 das 70 fases (DECISOES P17). Um guardião mais forte de verdade resolve a fase
pelo jogador, e aí a estrela, o desafio e a graça somem juntos. Isso não é questão de equilíbrio, e
nenhum número bem escolhido conserta.

Por isso a força que a carta entrega tem que ser de **três outros tipos**: presença (ataque mais
bonito, voz, pose), repertório (feitos, parcerias, provas novas) e posse (a carta é sua, completa e
rara). A força bruta fica como **ajuda opcional**, igual para todos e sem preço.

---

## 2. Modelos comparados

### Modelo A: cada nível abre uma variação ou habilidade extra (sem mais dano)

- **Como evolui:** pelo nível. Por exemplo: Caramelo Nv5 ganha o "latido curto" (empurra só o 1º
  invasor da linha); Saci Nv5 ganha "+1 casa na diagonal".
- **O que muda na regra:** cada variação é, na prática, um **guardião novo** (tipo próprio, contratos
  do solucionador, cerca de 30 testes, ordem de ação). O jogador escolhe a variação antes de posicionar.
- **Solucionador e gerador:** a busca multiplica pelo número de variações da mão. O gerador e o
  Infinito precisam de premissas novas por variação.
- **Estrelas:** se as fases forem feitas para a variação, a fase passa a depender do perfil, o que
  repete o defeito da escolha livre (ANALISE §6.3). Se não forem, a variação é só um atalho, e atalho é
  Poder com outro nome.
- **Pay-to-win:** alto. Um pago com variação vira opção a mais para quem compra.
- **Risco para as 70 fases:** baixo, se a variação ficar fora delas; muito alto, se o jogador puder
  levar a variação para qualquer fase (ela pode abrir soluções e furar a 10.2).
- **O que o jogador sente:** forte, "meu Saci aprendeu golpe novo". É o modelo mais desejável e também
  o mais perigoso.
- **Custo:** **alto** (o custo de um guardião novo multiplicado por cada variação).

### Modelo B: cartas de equipamento ou estilo

- **B1, estilo que muda a regra** (por exemplo, "coleira de pedra: Bateu vale 2"). Qualquer carta que
  muda a regra num quebra-cabeça fechado adiciona soluções, ou seja, dá Poder. "Muda o jeito, não a
  força" não existe aqui. Tem os mesmos riscos do A, mais um inventário para gerenciar. **Custo alto.
  Não recomendo.**
- **B2, estilo só visual** (rastro do latido, cor do lenço, som do grito, pose). Não toca em regra,
  solucionador nem estrela. Pay-to-win: zero. **Custo médio**, porque depende de arte e de efeitos por
  código. Dá destino às moedas.

### Modelo C: maestria por estrela, feito e solução (coleção, presença e recompensas)

- **Como evolui:** a carta de cada guardião junta **fragmentos** jogando bem com ele (estrela nova,
  feito novo, fase nova do Infinito). Os fragmentos sobem as **estrelas da carta** (1 a 5, o campo que já
  existe no perfil). Ninguém compra estrela de carta.
- **O que muda na regra:** nada na resolução. Entra uma função pura nova, que lê eventos e diz quais
  feitos aconteceram (§4.3).
- **Solucionador e gerador:** nenhum impacto. O validador ganha uma checagem barata, "cada feito é
  alcançável sem pagar" (§6).
- **Estrelas, Infinito e Desafio:** nada muda nas estrelas de fase. O Infinito e o Desafio também
  contam feitos e fragmentos.
- **Pay-to-win:** zero.
- **Risco para as 70 fases:** zero.
- **O que o jogador sente:** cada estrela de carta acrescenta um enfeite ao golpe daquele guardião
  (§4.4). Ele vê o Caramelo dele bater "mais bonito" e sente que caprichou. Não é força de verdade, e
  isso é dito com honestidade na própria carta.
- **Custo:** **médio** (tela de coleção, função dos feitos, perfil v5, enfeites por código).

### Modelo D: Provas da carta (Poder com propósito, fora da campanha)

- **Como evolui:** chegar a ★3 numa carta abre **3 Provas** daquele guardião, que são fases feitas à
  mão com invasores mais resistentes.
- **O que muda na regra:** a Prova traz `"power": {"saci": 2}` no JSON. O Poder vem **da fase**, igual
  para todo mundo que chega nela, nunca do perfil (o mesmo princípio do "Poder igualado" do Desafio). Aí
  o Saci "ficou mais forte" de verdade, num espaço medido. A RULES 7 precisa de um ajuste: as estrelas
  passam a comparar com o **Poder da fase** (≤ base → pode dar ★★★).
- **Solucionador:** já aceita Poder em Dictionary, então não muda. O validador resolve a Prova com o
  Poder dela. Gerador, Infinito e Desafio ficam fora.
- **Pay-to-win:** baixo. A ★3 vem jogando, e as Provas de guardião pago abrem para todos com ele
  emprestado (para o Curupira, a Cuca e o ET o Poder não muda nada, então a Prova deles é só um
  quebra-cabeça difícil).
- **Risco para as 70 fases:** zero (são fases novas, numa pasta nova).
- **O que o jogador sente:** "agora ele bate 2". É exatamente o desejo do Marco, sem custo para a campanha.
- **Custo:** **médio-alto** (36 fases à mão para 12 guardiões, ajuste na RULES 7, tela de provas).

### Modelo E: manter como está e só "apresentar melhor" ("Ajuda de Poder")

Esse é o mínimo do PLANO §1.7. Resolve a confusão do texto, mas não o problema: comprar nível continua
sem graça e o pago continua punido. **Não basta sozinho.**

### Comparação

| | A. Variação | B1. Equip. de regra | B2. Estilo visual | **C. Maestria** | D. Provas | E. Só texto |
| --- | --- | --- | --- | --- | --- | --- |
| Muda a resolução | sim | sim | não | **não** | só nas Provas | não |
| Pay-to-win | alto | alto | zero | **zero** | baixo | baixo hoje, alto se vender moedas |
| Risco para as 70 fases | baixo/alto | alto | zero | **zero** | zero | zero |
| Solucionador | busca × variações | idem | nada | **nada** | nada (só a fase nova) | nada |
| "Fica mais forte" | sim (perigoso) | sim | não | presença + repertório | **sim, controlado** | não |
| Custo | alto | alto | médio | **médio** | médio-alto | baixo |

---

## 3. O que é "carta" aqui

**Uma carta por guardião, e só.** Não tem pacote, sorteio, carta repetida nem troca. A coleção são os
12 de hoje, mais o ET e a Cuca quando entrarem.

| Parte | Conteúdo | Muda a regra? |
| --- | --- | --- |
| Frente | arte do guardião, nome, **raridade** (tabela RULES 3.2: Inicial, Raro, Épico, Lendário, Mítico), estrelas da carta (1–5), moldura conforme as estrelas | não |
| Verso | o cartão de uma frase (CARTOES, sem mudar) + os 3 feitos + o álbum (só no Caramelo, §4.3) + números da carreira (fases vencidas com ele, derrotas causadas) | não |
| Estado | `Sua` (desbloqueada ou comprada) · `Emprestada` (bloqueada ou paga e não comprada) | não; emprestada joga igual |

- **A raridade é só cor e moldura.** Raridade nunca dá força, nem chance (não existe chance).
- **Encaixe com o banco de equipe (Etapa 5):** a tela de escolha mostra 3 ou 4 cartas (frente pequena,
  frase do verso) e o jogador toca em 1 ou 2. É o mesmo componente da coleção. As estrelas da carta não
  entram na resolução, então o banco continua valendo para todos. O guardião pago **nunca** entra no banco
  (ANALISE §6.2.5).
- "Cartas de estilo" (B2) **não** são cartas separadas: são enfeites que o jogador escolhe dentro da
  carta do guardião. Assim fica um tipo de carta só, mais fácil de ler.

---

## 4. Recomendação: C + B2 agora, D depois, e o Poder vira "Ajuda"

### 4.1 Em uma frase

**A carta sobe jogando bem (fragmentos e feitos). Cada estrela da carta deixa o golpe mais bonito. As
moedas compram estilos e dicas. O Poder sai da loja e vira uma ajuda grátis, igual para todos, que vale ★.**

### 4.2 O Poder (MUDANÇA DE REGRA na PROGRESSAO)

1. **O nível deixa de dar Poder.** Saem `level_cost`, `evolve` e o botão `Evoluir`. O campo `nivel` do
   perfil para de ser usado (fica gravado só para a migração, §6).
2. **Ajuda de Poder** (no lugar do `Evolução: ligada/desligada`): o botão `Ajuda: Poder 2` aparece numa
   fase da Progressão ou do Infinito depois de **2 derrotas nela na sessão** (contador em memória, como o
   "pular fase" da §13.7). Ligado, todos os guardiões posicionados resolvem em Poder 2, e a vitória vale
   **no máximo ★** (RULES 7 não muda). A ajuda desliga ao trocar de fase. Nunca aparece no Desafio do Dia.
   O Poder 3 fica só no modo Teste.
3. **Quem não gasta:** a simulação (§10) passa a jogar tudo em Poder 1, que já é o caso hoje. A garantia
   (RULES 10.1, 10.6) continua igual.
4. **Por que tirar das moedas:** acaba de vez com o caminho "moeda → Poder → moeda vendida = pay-to-win"
   (PLANO R8). Acaba com o "evoluiu e perdeu estrela". Corrige o Curupira, o ET e a Cuca evoluídos sem
   precisar da D6 da PROPOSTA_CUCA (que deixa de ser necessária).

### 4.3 Fragmentos, feitos e estrelas da carta

**Fontes de fragmento** (só o que é novo paga; rejogar não dá nada):

| Fonte | Quanto | Já existe? |
| --- | --- | --- |
| Estrela nova numa fase da campanha | 1 por estrela nova, para cada tipo posicionado | sim (§4.4 hoje) |
| Fase nova vencida no Infinito | 1 para cada tipo posicionado | **novo** (INFINITO §7) |
| Feito novo | bronze 2 · prata 3 · ouro 5, só para o guardião do feito | **novo** |

Os fragmentos continuam **não sendo gastos**, e 10 fragmentos continuam desbloqueando um guardião não pago.

**Estrelas da carta** (calculadas a partir dos fragmentos e dos feitos, sem campo novo):

| ★ da carta | Exige | Desbloqueia (tudo só visual ou de som) |
| --- | --- | --- |
| 1 | carta existe | golpe base **completo e claro** (o da Etapa 4; ninguém recebe um golpe base pior) |
| 2 | 10 fragmentos | moldura de prata + **pose de vitória** própria |
| 3 | 30 fragmentos + feito bronze | **golpe caprichado**: partículas e rastro a mais, com a mesma duração; abre as Provas (modelo D, depois) |
| 4 | 60 fragmentos + feito prata | **grito com voz** própria (ElevenLabs) + 2º estilo de cor |
| 5 | 100 fragmentos + feito ouro | moldura lendária animada + **finalizador**: quando este guardião derruba o último invasor, entra um enfeite de 0,3 s (cortado em 2× e em "Pular") |

Os números (10/30/60/100) são uma proposta e precisam ser calibrados por uma ferramenta que simula quem
não gasta (§6). A meta: na campanha mais o Infinito, **todo guardião chega a ★5 sem pagar**, incluindo
o Curupira emprestado.

**Feitos** são funções puras de (`level`, `placements`, `events`), avaliadas só em **vitória**. Para
atribuir eventos a um guardião, vale esta regra: o **trecho de X** é a lista de eventos entre o `act` de
X e o `act` seguinte (ou o fim da lista). Cada feito conta uma vez por perfil. Bronze é sempre "vencer
uma fase com X posicionado". Prata e ouro:

| Guardião | Prata | Ouro |
| --- | --- | --- |
| Caramelo | `bump` no trecho dele | **Álbum**: 3 parcerias diferentes (abaixo) |
| Saci | `defeat` de drone no trecho dele | 3 `defeat` no trecho dele |
| Iara | `drown` seguido de `defeat` | `drown` de um invasor que teve `splash` antes, nesta resolução |
| Curupira | `tonto` | 2 `tonto` na mesma resolução |
| Batatão | `hit` depois do `ricochet` no trecho dele | `defeat` de drone depois do `ricochet` |
| Boitatá | `defeat` no trecho dele | `defeat` no trecho dele de um invasor que teve `move` antes |
| Cobra Grande | `pull` | invasor que levou `pull` sofre `defeat` em trecho de Iara ou Galafuz |
| Boto | `charm` | 2 `defeat` no trecho dele |
| Galafuz | `hit` dele em casa de rio sujo | 3 `hit` no trecho dele |
| Mula | `burn` | `burn` seguido de `defeat` do mesmo invasor |
| Lobisomem | vencer à noite com ele | 3 `defeat` no trecho dele |
| Mãe-de-Ouro | `gold` | 3 `gold` na mesma resolução |
| ET | `drop` | `bump`, `tonto` ou `burn` logo depois do `drop` |
| Cuca (quando existir) | `frog` | invasor que levou `frog` sofre `defeat` |

**Álbum do Caramelo (a essência do jogo):** a carta dele tem uma página com uma parceria para cada
guardião. A **parceria com X** acontece numa vitória em que um invasor tem `move` no trecho do Caramelo
e depois `defeat` no trecho de X. Casos especiais: Curupira (`tonto` no trecho do Caramelo, porque as
pegadas são passivas) e Mula (`burn` no trecho do Caramelo, porque ela age antes e deixa o fogo).
Completar o álbum é a meta longa do jogo e mostra, na carta, o que o PLANO pede: o empurrão do Caramelo
muda o resultado dos outros. Cada parceria nova dá 2 fragmentos ao Caramelo e 2 ao parceiro.

### 4.4 Ação e movimento ("vão se movimentar")

- **Na regra, o guardião nunca muda de casa.** Só o Caramelo empurra (R4).
- **Na tela, todos se movem:** dão um pulinho ao serem posicionados (tween da mão até a casa), respiram
  parados, avançam no golpe e voltam, fazem pose na vitória e cara de "ops" na derrota (Etapa 4,
  ANALISE §10.2). Isso é **igual para todos**, com ou sem estrela de carta.
- As estrelas da carta só **acrescentam enfeite** por cima: não mudam o tempo (teto de 0,6 s por ação
  continua), não escondem número, seta nem alvo e podem ser desligadas em Ajustes (`Enfeites: ligado`).
- Ordem de trabalho: **primeiro o golpe base bonito (Etapa 4), depois os enfeites da carta.** Enfeite
  sem golpe base bom não entrega nada.

### 4.5 O que as moedas compram

| Item | Preço (proposta) | Observação |
| --- | --- | --- |
| Dica | 60 | como hoje |
| Estilo de cor do golpe ou do lenço (B2) | 150–300 | só nas cartas com ★2 ou mais; 2 a 3 estilos por guardião |
| Moldura de cenário (Mata, Rio, Noite) | 200 | só visual |

Sem ninguém comprando Poder, sobram moedas. Os estilos dão a elas um destino que não pesa nas fases.
Moedas por dinheiro real continuam **fora** (e agora deixariam de ser pay-to-win, mas a decisão é
separada).

### 4.6 O que NÃO fazer

1. Pacote, booster, sorteio, carta repetida ou "chance de lendário". Não é determinístico, cria vício e
   não serve para público infantil.
2. Carta cujo nível muda dano, alcance ou regra na campanha, no Infinito ou no Desafio.
3. Vender Poder, ou vender moedas enquanto moedas comprarem Poder.
4. Golpe base feio para vender o bonito, ou enfeite que esconde informação ou deixa a resolução mais lenta.
5. Guardião pago no banco, com variação exclusiva ou com Prova que só quem paga joga.
6. Fase da campanha que exige estrela de carta. As Provas ficam fora do caminho principal.
7. Fragmento por repetição, energia, vidas, baú diário com sorteio.
8. Mais uma moeda nova. Ficam três números: moedas, fragmentos (com as ★ da carta) e dicas.
9. Variações de habilidade (modelo A) antes do banco e do teste humano.

---

## 5. Cuca (paga) e Curupira (emprestado)

| Ponto | Regra proposta |
| --- | --- |
| Nas fases | emprestados em **todas** as fases em que aparecem, em Poder 1, como hoje (PROGRESSAO §15.3; PROPOSTA_CUCA E1) |
| Poder | não muda nada na regra deles; com o §4.2, comprar **nunca** tira estrela |
| Carta | existe para todos, como `Emprestada`; feitos e fragmentos contam emprestados (como os fragmentos hoje) |
| O que a compra dá | a carta vira `Sua` (moldura própria do pago), **1 estilo exclusivo** de golpe e um grito com voz liberado na hora. Os feitos que o jogador já fez continuam valendo |
| O que a compra nunca dá | solução, fase, Prova, ★ de fase, lugar no banco, Poder |
| "Cuca forte" | a força dela é **variedade** (Vira sapo! desfaz trator, drone e escudo para os outros agirem), nunca dano. A vitrine é a animação: bolha da cabaça, "puf" e sapo. Os feitos e o finalizador dela são os mais vistosos da coleção, e isso é presença, não vantagem |
| Curupira | não fortalecer (ANALISE §6.4). Para não frustrar quem compra, o que pesa é a carta e o estilo, não a força. A venda deve dizer "seu para colecionar e enfeitar" |
| Caramelo | carta nº 1, sempre `Sua`, com o Álbum de parcerias. É a única carta que cresce com **todos** os outros guardiões |

Ponto a decidir (M4): a alternativa é travar as ★ da carta paga até a compra. Não recomendo. Seria
pagar para liberar uma progressão que o jogador já conquistou jogando, e isso irrita mais do que vende.

---

## 6. Etapas de implementação e testes

Encaixe no PLANO: **depois da Etapa 4** (o golpe base precisa existir) e **junto da Etapa 5** (o banco
usa a carta). Não passa na frente das fases, da clareza nem do teste humano.

| Etapa | Quem | O quê | Testes / portão |
| --- | --- | --- | --- |
| C0 | Marco | decisões M1–M9 (§7) | registro em DECISOES |
| C1 | `designer-regras` | PROGRESSAO §19 "Cartas" + MUDANÇA nos §2/§3/§6/§8/§10/§12; INFINITO §7–§8; RULES 3.3 (só o texto sobre a origem do Poder); CARTOES §4 (o verso). Casos de teste (abaixo) | revisor |
| C2 | `test-writer` | testes falhando (lista abaixo); reescrever os 6 arquivos da MUDANÇA, **sem apagar nenhum caso**: cada teste de `evolve`/`power_for_level` vira o equivalente da Ajuda ou da migração | testes vermelhos |
| C3 | `dev-gdscript` | `scripts/progress/feats.gd` (pura), `economy.gd` (`card_stars`, recompensas), `profile.gd` (v5), Ajuda de Poder em `game_screen.gd` | `GATE: OK` |
| C4 | `solver-engineer` | `tools/`: simulação "quem não gasta" com fragmentos e feitos (calibra 10/30/60/100) + checagem no validador: **todo feito é alcançável em alguma solução Poder 1 de uma fase do jogo** (no lançamento, só caps. 0–2; um feito impossível é trocado, nunca deixado) | `validate` |
| C5 | `dev-gdscript` + `diretor-arte` | tela Coleção (substitui a tela Guardiões), frente e verso, Álbum, enfeites por estrela (por código), estilos | playtest, Marco aprova vídeo |
| C6 | — | Provas (modelo D), só com nova ordem do Marco, depois do banco | RULES 7 ajustada, 36 fases validadas |

**Perfil v5** (migração silenciosa v4 → v5): campo novo `feitos` (Dictionary gid → Array de ids de
feito). `nivel` > 1 → **reembolso exato** `total_cost(1, nivel)` em moedas, e `nivel` volta a 1. Exemplo:
Caramelo Nv12 → +1.650 moedas (25 × 66). `evolucao` é descartada. Estrelas de guardião passam a ser
calculadas e regravadas ao carregar.

**Casos de teste mínimos** (os feitos recebem eventos, então os casos são listas de eventos; a
`test-writer` monta mapas reais na C2 quando a RULES permitir):

1. **Básico, parceria Iara.** Vitória; `act caramelo` → `move id1` → `splash id1` → `act iara` →
   `drown id1` → `defeat id1`. Resultado: `caramelo:prata` não (sem `bump`); parceria `iara`; prata da
   Iara (`drown` → `defeat`); ouro da Iara (houve `splash` antes).
2. **Bateu na pedra.** `act caramelo` → `hit` → `bump id1` → `defeat id1`. Resultado: prata do Caramelo;
   nenhuma parceria (o `defeat` está no trecho do próprio Caramelo).
3. **Derrota não conta.** Os mesmos eventos do caso 1 com `win == false` → `[]`.
4. **Trecho fecha no `act` seguinte.** `act caramelo` → `move id1` → `act saci` → `act iara` →
   `drown id1` → `defeat id1` → parceria `iara`, não `saci`.
5. **Curupira (passivo).** `pegadas` → `act caramelo` → `tonto id1` → `defeat id1` → parceria
   `curupira` + prata do Curupira.
6. **Mula antes do Caramelo.** `act mula` → `fire_trail` → `act caramelo` → `move id2` → `burn id2` →
   parceria `mula` + prata da Mula; com `defeat id2` logo depois, ouro da Mula.
7. **Drone e Batatão.** `act batatao` → `ricochet` → `hit id3 (drone)` → `defeat id3` → prata e ouro
   do Batatão.
8. **Só o que é novo paga.** O perfil já tem `iara:ouro`; repetir o caso 1 dá 0 fragmentos por esse
   feito; uma estrela nova da fase continua pagando 1 por tipo.
9. **Pago emprestado.** Curupira não comprado faz a prata → o feito é gravado e os fragmentos somam; a
   carta continua `Emprestada`. Depois de `buy_guardian`, o feito continua lá.
10. **Ajuda de Poder.** 0 ou 1 derrota → o botão não aparece; 2 derrotas → aparece; vitória com a ajuda
    → `stars ≤ 1`; trocar de fase desliga; no Desafio nunca aparece.
11. **Migração v4 → v5.** Caramelo Nv12 com 100 moedas → 1.750 moedas, Nv1, `feitos = {}`; a mesma
    entrada dá o mesmo perfil (determinismo).
12. **Estrelas da carta.** 29 fragmentos + bronze → ★2; 30 sem bronze → ★2; 30 + bronze → ★3; 100 +
    bronze e prata sem ouro → ★4.

---

## 7. Decisões do Marco

| # | Decisão | Recomendação |
| --- | --- | --- |
| M1 | O nível deixa de dar Poder? (MUDANÇA DE REGRA) | **Sim.** O Poder vira "Ajuda: Poder 2", grátis, depois de 2 derrotas, e vale ★ |
| M2 | Em que as moedas se gastam | dicas + estilos visuais (B2); nunca Poder |
| M3 | Que tipo de carta | uma por guardião, raridade só visual, **sem pacote nem sorteio** |
| M4 | ★ da carta paga sobem com ela emprestada? | **Sim**; a compra dá posse + estilo exclusivo + voz |
| M5 | Provas com Poder da fase (modelo D) | sim, mas **depois do banco** (Etapa 7) |
| M6 | Perfis de teste já evoluídos | reembolsar as moedas exatas e voltar ao Nv1 |
| M7 | O Infinito dá fragmentos | sim, 1 por tipo posicionado por fase nova |
| M8 | Números (10/30/60/100; bronze 2, prata 3, ouro 5) | aprovar como ponto de partida; a ferramenta calibra |
| M9 | Quando | depois da Etapa 4, junto da Etapa 5; não passa na frente das fases nem do teste humano |
| M10 | Nome da tela | `Coleção` (substitui `Guardiões`) |

Ponto de atrito com o PLANO §4 ("medalhas ... depois do banco"): os feitos **não** são condição de
vitória nem medalha de fase. São leitura de eventos de qualquer vitória, e a única checagem nova é
"alcançável", que é barata. Mesmo assim, pela ordem do M9, eles chegam junto do banco, não antes.
