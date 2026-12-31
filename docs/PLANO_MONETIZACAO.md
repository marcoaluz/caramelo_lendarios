# Plano de monetização — Caramelo e os Lendários

> **Decidido pelo Marco em 2026-12-09** (`docs/DECISOES.md`): MD1–MD18 aceitas **como
> recomendadas**, com duas exceções: **MD6** (haverá energia: só no Modo Infinito, 1 por
> entrada, §7 e PROGRESSAO §19) e **MD9** (passe premium a **R$ 39,90**, §9 e §12). "Resto ok"
> **não** libera loja, anúncios reais nem compras com dinheiro: o escopo do `CLAUDE.md`
> continua, e cada fase do §16 ainda precisa de ordem escrita do Marco. As seções abaixo foram
> atualizadas só nesses pontos; o resto é o texto proposto, agora decidido.

2026-12-09 · `designer-regras` · **Proposta para aprovação do Marco. Nada aqui foi implementado.**
Só documento. Código, testes, fases, `docs/RULES.md`, `docs/PROGRESSAO.md` e a economia atual não
mudam. **Escopo:** o `CLAUDE.md` mantém loja, anúncios reais e compras com dinheiro **fora do escopo
até ordem contrária**. Este plano não é essa ordem: cada fase do roteiro (§16) só começa com um OK
explícito do Marco, registrado em `docs/DECISOES.md` e no escopo do `CLAUDE.md`.

Base lida: PROGRESSAO §1–§18 (moedas, dicas, P25, Curupira pago §15, Infinito, lançamento);
INFINITO §7; CARTOES; CONTA (P30, só design); PLANO_EVOLUCAO §1.7, §1.8, R8, §4; Plano de
Melhorias §3; PROPOSTA_EVOLUCAO_COLECAO (**aprovada**); PROPOSTA_SORTEIO (S1–S14, **não
aprovada**); PROPOSTA_CUCA (opção A decidida); PROPOSTA_IDLE; ESTILO_ARTE; MIGRACAO_ARTE §3;
DECISOES; BLOQUEIOS; STATUS; `scripts/progress/economy.gd`, `profile.gd`, `scripts/ads/`,
`scripts/purchases/`, `scripts/ui/telemetry.gd`, `settings.gd`; varreduras "sem rede" em
`tests/test_dicas_perfil.gd`, `tests/test_guardiao_pago.gd`, `tests/test_telemetria.gd`.

Textos de lei e de política de loja citados são o que se sabia até meados de 2026. **Nada aqui é
parecer jurídico.** Onde aparece "conferir", é preciso ler a documentação oficial vigente ou ouvir
o advogado antes de agir.

---

## Resumo executivo

1. **Hoje não há nada para vender e nada para validar compra.** Nenhum servidor, nenhuma conta
   (a P30 é só desenho), nenhum preset de exportação Android, testes que proíbem rede, e zero
   cosméticos com arte. O único produto possível é o Curupira, que depois da evolução aprovada
   (Poder fora do nível) vende só posse.
2. **O pedido de hoje e a decisão do sorteio de hoje se contradizem** (§0.1). Recomendo
   reconciliar com um **sorteio diário grátis, sem moeda e sem compra**, só para personagens de
   temporada: mantém o "destaque + garantia de 50" e deixa todo produto pago com conteúdo conhecido.
3. **Gemas, sim, mas depois.** Moeda comprada exige servidor que valide recibo e guarde saldo; o
   desenho da P30 aceita erros "a favor do jogador" justamente porque moeda nunca é vendida.
   Primeiro: compras diretas em R$ de itens permanentes (a loja restaura sozinha, sem servidor).
4. **Gemas nunca compram:** Poder, Ajuda, dica, pular fase, solução, estrela de fase, estrela de
   carta, fragmento, feito, lugar no banco, moedas, sorteio, energia. A "Ajuda: Poder 2" é grátis.
5. **Preços do pedido estão altos e incoerentes:** Curupira por 600 gemas custa o dobro dele em
   R$ 14,90; skin lendária de 700 gemas passa de R$ 30. Proponho 20 gemas ≈ R$ 1 e itens de
   R$ 4,90 a R$ 19,90 (§5).
6. **Energia: o Marco decidiu que haverá (MD6).** Forma adotada (PROGRESSAO §19): só o Modo
   Infinito gasta, **1 por entrada** (não por fase); campanha, Treino e Desafio nunca gastam;
   máx. 5, +1 a cada 30 min, anúncio falso +1 (2/data); **gemas e moedas nunca compram energia**.
   (Recomendação original, vencida: não ter energia.)
7. **Anúncios:** só com recompensa, por toque, não personalizados, SDK certificado para Famílias;
   **nenhum intersticial**. Por isso "remover anúncios" vira **"Caramelo Apoiador"** (R$ 14,90).
8. **Passe (R$ 39,90 por decisão do Marco, MD9; 8 semanas, 30 níveis) só depois** de existir
   produção de arte para encher duas temporadas adiantadas. **Risco do preço**: o premium
   previsto vale ~1,6× o preço com as 400 gemas decididas pelo Marco (era ~3,5× a R$ 14,90; ~1,3×
   com as 150 gemas da proposta) e só rende mais que o preço antigo se ≥ 37%
   dos compradores ficarem (§9.1). Assinatura: não no primeiro ano.
9. **Receita (hipóteses, sem dado real):** cerca de R$ 0,12 a R$ 0,98 líquidos por jogador ativo
   por mês, conforme a conversão do passe no preço novo (§12). Com 1.000 ativos: R$ 118 a R$ 980/mês.
   **Em 1.000 não sustenta o projeto**; para R$ 5.000/mês líquidos seriam ~5 mil (otimista, sem
   ninguém desistir do passe) a ~42 mil (conservador) ativos.
10. **Decisões para o Marco:** MD1–MD18 (§18). Portão de tudo: soft launch com retenção medida e
    parecer jurídico antes de qualquer cobrança real.

---

## 0. Escopo e contradições tratadas de frente

### 0.1 Sorteio (decidido hoje) × "não quero depender de sorteios" (pedido de hoje)

Os dois textos são do Marco, do mesmo dia. **Nenhum é apagado aqui.** A decisão do sorteio continua
registrada em `docs/DECISOES.md` e a `PROPOSTA_SORTEIO.md` continua aguardando S1–S14.

| | Direção 1 — sorteio (DECISOES 2026-12-09) | Direção 2 — este pedido |
| --- | --- | --- |
| Palavras do Marco | "para conseguir as cartas é por sorteio e a cada 50 sorteios você pega o personagem em destaque [...] personagens só consegue assim" | "Não quero depender de sorteios ou caixas aleatórias para monetizar." "Sem sorteio, roleta ou caixa aleatória." "Todo produto pago tem resultado conhecido antes da compra." |
| Como se obtém personagem | sorteio com chance + garantia no 50º | compra direta (Curupira, Cuca) e progresso |
| Moeda do sorteio | moedas do jogo (PROPOSTA_SORTEIO §4) | — |
| Exige | moeda **nunca** vendida, nunca por anúncio, nunca vinda de nada pago | gemas vendidas; anúncio dá moedas; passe dá moedas |
| Risco legal | médio (mesmo com moeda grátis, conferir, §12.2 da proposta) | baixo, se nenhum item pago for aleatório |

O choque real não é "sorteio sim ou não". É este: **o pedido de hoje põe dinheiro perto das
moedas** (anúncio dá moedas, passe premium dá moedas), e a PROPOSTA_SORTEIO só é aceitável se as
moedas que pagam o sorteio nunca tiverem ligação com dinheiro. As duas coisas juntas transformam o
sorteio em caixa de recompensa paga por via indireta.

Três formas de reconciliar, da de **menor** para a de maior risco legal:

| Opção | Como fica | Contra | Risco |
| --- | --- | --- | --- |
| **B. Sem sorteio** | personagens de temporada por compra direta ou por uma trilha fixa (missões da temporada) | contraria "vai ter este sistema sim" | **o menor** |
| **C. Sorteio diário grátis (recomendada)** | 1 sorteio por data em que o jogador faz a tentativa do Desafio do Dia, guarda até 7; **não custa nada**: nenhuma moeda, gema, anúncio ou compra compra sorteio; destaque com chance e garantia no 50º; só personagens de temporada, estilos e fragmentos | ainda é recompensa aleatória para público com crianças: **precisa do parecer**; com 1 por dia a chance de 2% fica rara demais (rever na proposta: 4% dá média de ~22 sorteios e 86% de chance de sair antes do 50º) | baixo a médio |
| A. Sorteio com moedas do jogo (PROPOSTA_SORTEIO) | 20 moedas por sorteio, 10 por dia | obriga cortar do pedido de hoje: moedas por anúncio, moedas no passe (grátis e premium) e qualquer troca gema → moeda; mesmo assim, vender gemas no mesmo jogo pode "contaminar" (pergunta ao advogado) | médio |
| Proibido em qualquer caso | sorteio pago com gemas, com R$, com anúncio, ou com moeda que venha de algo pago | — | **máximo** (ECA Digital veda caixa de recompensa em jogo de acesso provável por crianças; conferir) |

**Decidido (2026-12-09): opção C.** A `PROPOSTA_SORTEIO.md` precisa da revisão de S3, S4, S5,
S9 e S13 antes de virar regra.

**Recomendação (MD1): opção C**, com B como saída se o advogado disser que até o sorteio grátis é
caixa de recompensa. Com a C, o "personagens só consegue assim" vale para os de temporada (como a
S1 da proposta já recomendava), o "sem sorteio para monetizar" vale literalmente (o sorteio não
gera receita) e as moedas ficam livres para vir de anúncio e de passe sem contaminar nada. Se o
Marco escolher a C, a `PROPOSTA_SORTEIO.md` precisa de revisão em S3, S4, S5, S9 e S13 antes de
virar regra.

### 0.2 Escopo do `CLAUDE.md`

"Loja, anúncios reais e compras com dinheiro continuam FORA do escopo até ordem contrária." Este
documento é planejamento. Hoje existem só os pontos de entrada falsos: `FakeAdProvider` (P25) e
`FakePurchaseProvider` (PROGRESSAO §15.5), ambos ativos apenas com Debug ligado em build de debug.
A ordem para implementar cada fase (§16) precisa vir do Marco, por escrito, fase por fase.

### 0.3 Vender gemas × "nunca vender moeda"

A PROPOSTA_SORTEIO §4 ("moedas nunca são vendidas"), o PLANO R8 ("não vender moedas enquanto
compram Poder") e a CONTA §4.5 ("erros a favor do jogador, aceitos porque moeda nunca é vendida")
assumem que **nenhuma moeda do jogo custa dinheiro**. Vender gemas não quebra isso se, e só se:

1. gema é **outra** moeda, sem troca com moedas em nenhum sentido;
2. gema **nunca** paga sorteio, nem por via indireta;
3. gema **nunca** compra ajuda (dica, pular fase, Ajuda de Poder) nem progresso (fragmento,
   estrela de carta, feito, desbloqueio de guardião de progresso);
4. o saldo de gemas **não** entra no livro de saldos da CONTA §4.2 (que perdoa dívida e aceita
   duplicação offline); gema mora num livro do servidor (§15).

Consequência legal (ler como mapa de risco, não como conclusão): **moeda comprada com dinheiro +
qualquer sorteio no mesmo caminho = risco máximo**. Gemas usadas só em compra direta, com o item e
o preço à vista antes de confirmar, reduzem o risco ao das compras comuns em app, que ainda têm
perguntas abertas para público com crianças (publicidade, apelo ao consumo, controle dos pais;
§14). Precisa de consulta jurídica: (a) se o ECA Digital trata a venda de moeda virtual em jogo de
acesso provável por crianças com alguma exigência própria; (b) se o sorteio grátis da opção C, no
mesmo app que vende gemas, é caixa de recompensa; (c) se a loja dentro do jogo é "publicidade
dirigida à criança" (CDC art. 37 §2º e Resolução Conanda 163/2014; conferir vigência e leitura).
Datas de vigência e regulamentação do ECA Digital: **conferir**; este plano não afirma nenhuma.

### 0.4 Cuca "paga e forte" × "sem pay-to-win"

Conferido na PROPOSTA_CUCA (opção A decidida): "Vira sapo!" **não dá dano**, o Poder dela **não
muda nada**, ela é **emprestada em toda fase dela**, fica fora do banco, do Infinito e do Desafio, e
toda fase com ela tem solução 3★ em Poder 1 sem ela ser sua. Logo **vender a Cuca é coerente com
"sem pay-to-win"**: quem paga recebe posse, não solução. O que **não** é coerente é anunciar "forte":
a força dela é variedade, e ela já joga emprestada para todos. A venda precisa dizer o que entrega
(§3.3), sob pena de frustrar quem compra e, pior, de propaganda enganosa (CDC art. 37 §1º; conferir).
O mesmo vale para o Curupira. Negrinho do Pastoreio: **nunca** à venda, no passe, em sorteio,
recompensa ou pacote (D9); o validador do catálogo recusa o id nas duas grafias.

### 0.5 Poder fora da loja (evolução aprovada, M1)

Com a PROPOSTA_EVOLUCAO_COLECAO aprovada, o nível deixa de dar Poder, saem `level_cost`, `evolve`
e o botão `Evoluir`, e entra a **"Ajuda: Poder 2"**, grátis, igual para todos, depois de 2 derrotas
na sessão, valendo no máximo ★. Este plano confirma, item por item (§6.4): gemas e dinheiro
**nunca** compram Poder, Ajuda, dica de solução inteira (ou parcial), estrelas de fase ou de carta,
lugar no banco de equipe nem fragmentos. **Atenção:** enquanto a etapa C1 da proposta não sair,
o código ainda tem `evolve` gastando moedas em Poder. **Nenhuma venda (gemas ou moedas por R$) pode
existir antes de a C1–C3 estarem prontas.**

### 0.6 Anúncios com público que inclui menores

Caminho de menor risco (MD7, MD8): todo jogador tratado como possível criança (já decidido na P30,
DECISOES "Publicidade"); só anúncio com recompensa, por toque; nunca personalizado; marcações de
público infantil no SDK; SDK da lista de certificados para Famílias da Google Play; classificação
etária respondida com anúncios e compras declarados; nenhum intersticial, banner ou anúncio
automático. O que conferir na documentação vigente está na §14.

---

## 1. Diagnóstico da economia atual

### 1.1 O que existe no código e nas regras

| Recurso | Ganha | Gasta | Fonte |
| --- | --- | --- | --- |
| **Moedas** | 10 por ★ nova e 5 por ouro novo na campanha ("só o que é novo paga"); Desafio do Dia 10 por ★, uma vez por data (até 30/dia); Infinito 5 na 1ª vitória de cada fase | evoluir guardião (25 × n, **sai com a M1**); dica (60) | PROGRESSAO §1, §4, §13; DESAFIO; INFINITO §7 |
| Total de moedas grátis | campanha completa 2.100 + ouro (lançamento, caps. 0–2: ~1.500); Infinito 1.500 (lançamento: 1.000); Desafio até ~900/mês para quem joga todo dia com 3★ | — | idem |
| **Fragmentos** | 1 por ★ nova para cada tipo usado | nunca gastos; 10 desbloqueiam guardião não pago | PROGRESSAO §5 |
| **Dicas** | 3 iniciais; +1 por capítulo vencido (7 grátis na campanha); anúncio falso +1 (3/dia); 60 moedas | marcar casa e direção de 1 guardião | PROGRESSAO §13 |
| **Nível / Poder** | moedas | — | **sai** com a M1 aprovada; vira "Ajuda: Poder 2" grátis |
| **Guardião pago** | Curupira só por compra (falsa); Cuca registrada, sem existir no jogo | — | PROGRESSAO §15 |
| **Estrelas de guardião** | campo no perfil, sem efeito | — | viram as ★ da carta (M8) |

### 1.2 O que já foi aprovado e muda a economia (antes de qualquer loja)

- **M1:** Poder sai do nível; a Ajuda é grátis. Moedas deixam de comprar força.
- **M2:** moedas passam a comprar dicas, **estilos de cor** do golpe/lenço (150–300, cartas ★2+) e
  **molduras de cenário** (200). Isso já é um destino visual pago com moeda grátis.
- **M8:** ★ da carta por fragmentos **e** feitos (10/30/60/100); feito só jogando.
- Perfil v5 com reembolso exato dos níveis comprados.

### 1.3 Avaliação

1. **A economia grátis é fechada e sem farm**: tudo paga só na primeira vez, exceto o Desafio (1
   por dia). Isso é ótimo para monetização justa: não existe "moer" para competir com quem paga,
   e não existe recurso que se esgote e precise ser vendido.
2. **Depois da campanha, a única renda contínua é o Desafio** (até 30/dia). O que compete por ela:
   dicas e estilos. Inflação é baixa: não há troca entre jogadores e o teto de dicas é 99.
3. **Não há sumidouro premium nem identidade visual à venda.** Todo o valor visual aprovado (golpe
   base, golpe caprichado na ★3, pose, voz na ★4, finalizador na ★5) é **ganho jogando** pela M8.
   A loja paga não pode vender versão "melhor" disso (proposta §4.6 item 4: "golpe base feio para
   vender o bonito" é proibido). Tem que vender **coisa diferente**: arte nova (skin), efeito
   alternativo, animação de entrada e vitória.
4. **Hoje não existe dinheiro real em lugar nenhum**: `PurchaseProvider.is_available()` é falso
   fora do debug; o botão some no build de lançamento.

### 1.4 Moedas × gemas: a separação

| | Moedas (grátis) | Gemas (premium, proposta) |
| --- | --- | --- |
| Como entram | só jogando, anúncio com recompensa (se MD1 ≠ A) e trilha grátis do passe | compra em R$; pouco de graça (§6.3) |
| Compram | dicas, estilos de cor da carta, molduras de cenário | skins, efeitos de ataque, animações de vitória/entrada, pacotes cosméticos, Curupira e Cuca (alternativa ao R$) |
| Nunca compram | gemas, itens da loja premium | moedas, dicas, Ajuda, fragmentos, ★, sorteio, energia, passe por nível |
| Onde mora | perfil local + livro de saldos da CONTA | livro do servidor (§15); cópia de exibição no aparelho |
| Troca entre elas | **nenhuma, em nenhum sentido** | **nenhuma** |

---

## 2. Diagnóstico da arquitetura

### 2.1 O que existe

| Peça | Estado | Arquivo |
| --- | --- | --- |
| Perfil | `ConfigFile` em texto (`user://perfil.cfg`, v4), editável por quem tem acesso aos arquivos | `scripts/progress/profile.gd` |
| Economia | funções puras, sem `Time` nem `randi` | `scripts/progress/economy.gd` |
| Anúncio | `AdProvider` (base: `is_available() = false`) + `FakeAdProvider` (debug) | `scripts/ads/` |
| Compra | `PurchaseProvider` (`purchase(gid, on_done)`) + `FakePurchaseProvider` (debug) | `scripts/purchases/` |
| Telemetria | local, exporta texto, **nunca** sai do aparelho (T8); por fase, sem identidade | `scripts/ui/telemetry.gd` |
| Ajustes | velocidade, alcance, debug, arrastar, tremor, volume, arte, telemetria | `scripts/ui/settings.gd` |
| Conta / nuvem | **só desenho** (Supabase, e-mail + código, adulto, livro de saldos por aparelho). P30b e P30c fora da fila até a rodada 2 | `docs/CONTA.md` |
| Rede | **proibida** por teste: `HTTPRequest`, `HTTPClient`, `StreamPeerTCP`, `JavaClassWrapper`... e `permissions/internet=true` | `tests/test_dicas_perfil.gd`, `test_guardiao_pago.gd`, `test_telemetria.gd` |
| Exportação Android | **não existe** `export_presets.cfg`; APK de debug nunca gerado | BLOQUEIOS (P20) |
| Plugins | nenhum (`addons/` sem billing nem anúncios) | — |
| iOS | nada; nem decidido se haverá (BLOQUEIOS, Conta, pergunta 11) | — |

### 2.2 O que isso implica (sem servidor e sem conta)

1. **Não há como validar uma compra fora do aparelho.** Sem servidor, quem diz "pagou" é o
   aparelho. Para **item permanente** (não consumível) isso é aceitável: a própria loja guarda a
   posse e devolve ao reinstalar (Google Play: consultar compras; Apple: restaurar compras). Para
   **gemas** (consumíveis) não é: depois de consumida, a loja esquece a compra; o saldo existe só
   no `perfil.cfg`, que (a) some ao reinstalar sem conta, (b) pode ser editado à mão, (c) se
   juntado pela CONTA §4, aceita duplicação offline "a favor do jogador".
2. **Sincronizar inventário entre aparelhos** só existe com a P30 implementada (P30b + P30c). Sem
   ela, item comprado com gemas não volta numa troca de celular.
3. **Toda rede é mudança de regra nos testes de varredura.** A P30c já prevê liberar só
   `scripts/cloud/supabase_cloud_provider.gd`. Billing e anúncio real exigem uma liberação
   própria e igualmente estreita (§15.5).
4. **Sem preset de exportação, nada disto pode ser testado em aparelho.** O primeiro passo técnico
   de qualquer monetização real é o APK de debug (BLOQUEIOS P20).
5. **Infraestrutura paga já prevista:** a CONTA recomenda Supabase Pro (US$ 25/mês, conferir) antes
   de publicar. A validação de compras cabe nesse mesmo projeto (Edge Function), **sem serviço pago
   novo**. Contas de desenvolvedor: Google (taxa única) e Apple (anual), valores a conferir.

---

## 3. Proposta completa

### 3.1 Veredito por fonte de receita (pedido §1)

| # | Fonte | Veredito | Fase (§16) | Por quê |
| --- | --- | --- | --- | --- |
| 1 | Gemas com dinheiro real | **sim, depois** | F3b | exige servidor (validação, saldo, estorno); antes disso, compra direta em R$ |
| 2 | Personagens de venda direta | **sim** | F3a (Curupira), F4 (Cuca) | conteúdo conhecido, emprestados nas fases; vendidos como pacote (personagem + estilo exclusivo + voz) |
| 3 | Skins e personalização | **sim** | F4 | só depois de existir arte; nenhuma hoje |
| 4 | Ataques e efeitos especiais | **sim** | F4 | por código (tween/partículas), ≤ 0,6 s por ação, desligáveis |
| 5 | Passe grátis + premium | **sim, depois** | F5 | só com produção de arte provada para 2 temporadas adiantadas |
| 6 | Anúncios recompensados | **sim** | F3a | não personalizados, por toque, com limite diário |
| 7 | Remoção de anúncios | **muda de forma**: "Caramelo Apoiador" | F3a | sem intersticial não há o que remover (§10) |
| 8 | Assinatura mensal | **não no 1º ano** | F7 | exige produção mensal garantida; risco com público infantil (§11) |
| 9 | Energia | **sim, leve** (MD6, decisão do Marco) | P42 (fora das fases F: não é venda) | só no Infinito, 1 por entrada; nunca comprada com gemas ou R$ (§7, PROGRESSAO §19) |

### 3.2 Regras permanentes da monetização

1. **Nada pago muda a resolução.** `scripts/rules*.gd` nunca lê inventário, carteira, loja, passe
   ou sorteio. Teste de fronteira: a mesma fase com o mesmo posicionamento dá os mesmos eventos e
   as mesmas estrelas com e sem qualquer item comprado.
2. **Toda fase continua vencível com 3★ sem pagar e sem anúncio** (RULES 10.1, 10.6; PROGRESSAO §10).
3. **Todo produto pago tem conteúdo conhecido antes da compra**: imagem, nome, o que recebe, preço
   em R$ (o texto de preço vem da loja, nunca escrito no código) e prévia do efeito.
4. **Nenhuma compra aleatória.** Nada pago, com gema ou com algo que veio de dinheiro, dá sorteio.
5. **Dinheiro não compra ajuda nem progresso** (§6.4).
6. **Nada some e nada tem relógio contra o jogador**: sem "oferta por tempo limitado", contagem
   regressiva, selo vermelho, notificação de venda, pop-up de loja ou tela de loja que abre sozinha.
7. **Comprou, é seu para sempre**: item permanente, restaurável, nunca cobrado duas vezes (a loja
   mostra `Já é seu`).
8. **Falha de monetização nunca trava o jogo**: sem rede, loja fora do ar ou SDK com erro, o jogo
   inteiro continua jogável; só a tela da loja avisa.
9. **Porta dos pais antes de qualquer pagamento em R$** (MD12) e ajuste `Loja: mostrar/esconder`.
10. **Negrinho do Pastoreio nunca** em loja, pacote, passe, sorteio ou recompensa (D9).

### 3.3 Personagens: quatro classes, cada um em uma só

| Classe | Quem | Como vira seu | Nas fases |
| --- | --- | --- | --- |
| Progresso | Caramelo, Saci, Iara, Batatão, Boitatá, Cobra, Boto, Galafuz, Mula, Lobisomem, Mãe-de-Ouro | capítulo ou 10 fragmentos (PROGRESSAO §5, sem mudança) | emprestado até ser seu |
| **Compra direta** | Curupira, Cuca | compra em R$ (F3a) ou gemas (F3b); caminho grátis longo (MD5) | emprestado em todas as fases dele |
| Temporada | ET de Varginha e os próximos | sorteio diário grátis (MD1, opção C) ou compra direta (opção B) | só em fases de temporada, emprestado para todos |
| Fora de tudo | Negrinho do Pastoreio | nunca (D9) | não jogável até a consulta |

O Caramelo é protagonista, sempre seu, sempre na equipe da campanha (D1) e o único que empurra
(R4): nenhuma skin, efeito ou personagem pago muda isso.

**O que a compra de Curupira ou Cuca entrega** (precisa estar escrito na ficha da loja):

- a carta vira `Sua` (moldura própria);
- **1 estilo exclusivo de golpe** e **o grito com voz** liberados na hora (proposta de evolução §5);
- uso livre no Treino e em modos sem estrela (quando existirem).

**O que nunca entrega:** fase, solução, Poder, Ajuda, estrela, lugar no banco, Prova exclusiva.

Texto de venda proposto (curto, honesto, legível no celular):
`O Curupira já joga emprestado em todas as fases dele. Comprando, ele fica seu: carta, estilo de
golpe exclusivo e o assobio dele.` / `A Cuca já joga emprestada nas fases dela. Comprando, ela fica
sua: carta, feitiço com bolha dourada e a gargalhada dela.` A palavra "forte" não aparece.

**Caminho grátis longo (MD5):** o Curupira vira seu quando a carta dele chega a **★5 jogando com
ele emprestado** (100 fragmentos + feito ouro, meses de jogo). Isso é **MUDANÇA DE REGRA** na
PROGRESSAO §15.2 ("só por compra") e só entra com OK do Marco. A Cuca fica só por compra no
lançamento dela; o caminho grátis dela é revisto 6 meses depois. Motivo: reduz a pressão de compra
para crianças e é argumento de defesa ("nada é exclusivamente pago, exceto visuais") sem cortar a
receita de quem não quer esperar.

### 3.4 Recompensa diária sem anúncio

`Presente do dia`: **10 moedas** ao abrir o jogo, 1 por data, sem sequência (perder um dia não zera
nada, não existe "dia 7 vale mais"). Opcional: `Ver anúncio: dobrar` (+10), 1 por data. A data é a
mesma do Desafio, por parâmetro; relógio voltado não libera de novo (regra do `can_watch_ad`).
Sem sequência porque sequência premiada é exatamente a pressão de "entrar todo dia" que o pedido
quer evitar; o Desafio já tem a sequência dele, sem prêmio extra.

### 3.5 Controle dos pais

- **Porta dos pais** antes de toda compra em R$: uma conta simples escrita por extenso (ex.:
  `Quanto é sete vezes oito?`, teclado numérico, resposta nova a cada vez). Não verifica idade, só
  evita o toque acidental da criança pequena. A loja da plataforma ainda pede a senha ou a
  aprovação do responsável (Ask to Buy / Family Link; conferir).
- Ajustes: `Loja: mostrar/esconder` (esconde o botão e toda menção a preço) e `Anúncios com
  recompensa: ligados/desligados`. Sem senha no lançamento.
- Nada disso exige conta.

---

## 4. Catálogo inicial

### 4.1 O que dá para vender hoje

| Item | Arte aprovada? | Vendável? |
| --- | --- | --- |
| Curupira (personagem) | sim, imagem parada + retrato | sim, mas com a M1 aprovada a compra só dá posse; precisa do estilo exclusivo e da voz (a produzir) |
| Cuca | base gerada, **não aprovada**; sem regra no jogo | não |
| Skins de qualquer guardião | **nenhuma existe** | não |
| Efeitos de ataque especiais | **nenhum**; nem o golpe base (Etapa 4, P37) existe | não |
| Animações de vitória/entrada | **nenhuma** (as 15 animações de ação estão pendentes, P-ARTE) | não |
| Molduras | kit de UI aprovado; molduras de carta não existem (a Coleção, C5, não existe) | não |

**Conclusão:** hoje a loja teria **1 produto**, e fraco. Não há risco de loja "cheia"; o risco é o
oposto: abrir uma loja vazia e ensinar ao jogador que não há nada ali. **A loja só abre (F4) com
pelo menos 12 itens de qualidade aprovados pelo Marco** e com o golpe base (P37) pronto, porque
efeito pago sem golpe base bonito vende o que deveria ser de todos.

### 4.2 Primeira vitrine proposta (14 itens)

Critérios: cada item tem identidade folclórica (nada genérico), cabe na regra do palco (ESTILO:
indicadores > personagens > efeitos), não esconde número, seta nem alvo, respeita ≤ 0,6 s por ação e
some com `Enfeites: desligado`. Nada de camisa de time, marca, celebridade ou cópia de obra.

| # | Item | Tipo | O que muda na tela | Produção |
| --- | --- | --- | --- | --- |
| 1 | Pacote Curupira | personagem | carta `Sua`, estilo "pegadas de brasa", assobio com voz | 1 efeito por código + 1 voz (ElevenLabs) |
| 2 | Pacote Cuca (quando ela existir) | personagem | carta `Sua`, feitiço de bolha dourada, gargalhada | idem; depende da regra e da arte aprovada |
| 3 | Caramelo Bandana Céu | skin simples | bandana azul-celeste com estrelas | 1 edição de imagem + retrato (~2–4 créditos) |
| 4 | Caramelo Arraiá | skin especial | chapéu de palha, bandana xadrez, bandeirinhas no latido | imagem + retrato + efeito por código (~4–6 cr.) |
| 5 | Caramelo Guardião da Lua | skin lendária | pelagem com brilho prateado, entrada e vitória próprias | imagem + retrato + 2 animações (~30 cr. com retrabalho) |
| 6 | Saci Redemoinho de Ouro | efeito de ataque | redemoinho dourado com folhas | por código |
| 7 | Iara Lua d'Água | efeito de ataque | gotas luminosas e anel de água | por código |
| 8 | Boitatá Trilha Azul | efeito de ataque | trilha flamejante azul | por código |
| 9 | Latido Trovão (Caramelo) | efeito de ataque | onda do empurrão em forma de trovão | por código |
| 10 | Iara da Lua Cheia | skin especial | cabelo com reflexo prateado, flor branca | ~4–6 cr. |
| 11 | Saci Gorro de Festa | skin simples | gorro com fitas coloridas | ~2–4 cr. |
| 12 | Boitatá Brasa Velha | skin simples | escamas âmbar | ~2–4 cr. |
| 13 | Vitória "Folia na Mata" (Caramelo) | animação de vitória | pulo com folhas e vaga-lumes | por código (tween) |
| 14 | Pacote Arraiá | pacote temático | itens 4 + 11 + 13 com desconto | — |

Estimativa de arte (MIGRACAO §3: imagem ~0,5 crédito por variação, animação ~9 por tentativa, 1,4
tentativa em média): **~60–80 créditos** para as 6 skins, mais 1 voz por personagem pago. O custo
maior é **tempo de programação** dos efeitos por código (4 efeitos + 1 vitória + 2 estilos de
personagem), que disputa a fila com as Etapas 4–5 do PLANO. Por isso a F4 vem depois do P37.

### 4.3 O que não vender

- "Moldura de perfil" e "avatar": **não há tela de perfil** nem lugar social onde aparecem. A
  moldura que existe é a da carta, e as simples já são de moedas (M2). Vender o que ninguém vê é
  encher loja.
- Recolor puro sem nenhum detalhe novo: fica como **estilo de cor com moedas** (M2), não como skin.
- Versão "melhorada" do golpe base, do golpe caprichado (★3), da voz (★4) ou do finalizador (★5):
  essas são ganhas jogando (M8).
- Qualquer item que mude duração, alcance, número, seta, alvo ou ordem visual de quem age.

---

## 5. Tabela de preços

### 5.1 Crítica dos preços do pedido

Valor por gema nos pacotes do pedido: 80/R$ 4,90 = 16,3 gemas/R$; 180/R$ 9,90 = 18,2; 400/R$ 19,90
= 20,1; 850/R$ 39,90 = 21,3; 1.800/R$ 79,90 = 22,5. Bônus em relação ao primeiro pacote: +11%,
+23%, +31%, +38%. **A forma da escada é boa** (cresce devagar, sem salto enganoso). Os problemas
estão nos itens:

| Item (pedido) | Gemas | Em R$ (do pacote mais caro ao mais barato) | Avaliação |
| --- | --- | --- | --- |
| Curupira | 600 ou R$ 14,90 | R$ 26,60 a R$ 36,80 em gemas | **incoerente**: em gemas custa 2× o preço direto. Quem usa gemas é punido |
| Cuca | 800 ou R$ 19,90 | R$ 35,50 a R$ 49,00 | idem |
| Skin simples | 250 | R$ 11,10 a R$ 15,30 | caro para "cores e detalhes"; no Brasil, com público jovem, R$ 4,90 é o degrau natural |
| Skin especial | 450 | R$ 20,00 a R$ 27,60 | caro para o catálogo e a marca, ainda desconhecidos |
| Skin lendária | 700 | R$ 31,10 a R$ 42,90 | preço de jogo indie inteiro |
| Efeito de ataque | 200–350 | R$ 8,90 a R$ 21,40 | faixa larga demais; o jogador não entende por que um efeito custa o dobro do outro |
| Moldura de perfil | 100 | R$ 4,40 a R$ 6,10 | não há onde mostrar (§4.3) |
| Pacote de 1.800 (R$ 79,90) | — | — | **não lançar**: com 14 itens não há em que gastar; e é o pacote que mais assusta pais e mais gera estorno |

**Sobra de gemas:** com o pacote de 400 compra-se uma skin de 250 e sobram 150, que não compram
nada além de uma moldura (sobram 50). Sobra que só se usa comprando de novo é prática que as lojas
e o consumidor criticam; com crianças, é das primeiras a ser questionada. A tabela abaixo alinha
cada pacote a um item inteiro.

### 5.2 Proposta: 20 gemas ≈ R$ 1

**Pacotes de gemas (só na F3b):**

| Pacote | Preço | Gemas/R$ | Bônus sobre o primeiro | Compra exatamente |
| --- | --- | --- | --- | --- |
| 100 gemas | R$ 4,90 | 20,4 | — | 1 skin simples, 1 efeito ou 1 vitória |
| 220 gemas | R$ 9,90 | 22,2 | +9% | 1 skin especial (sobram 20) |
| 480 gemas | R$ 19,90 | 24,1 | +18% | 1 lendária (sobram 80) ou 1 pacote temático + 1 simples (sobram 80) |
| 1.000 gemas | R$ 39,90 | 25,1 | +23% | o catálogo inicial quase inteiro |

Motivo para o pacote maior: conveniência e um bônus modesto, mostrado como número (`480 gemas`),
nunca como "MELHOR OFERTA!" ou "+18% GRÁTIS" piscando.

**Itens (gemas ou R$ direto, sempre os dois):**

| Item | Gemas | R$ direto | Comentário |
| --- | --- | --- | --- |
| Skin simples | 100 | R$ 4,90 | detalhe novo de arte, não só cor |
| Efeito de ataque | 100 | R$ 4,90 | um preço só para todos os efeitos |
| Animação de vitória | 100 | R$ 4,90 | |
| Skin especial | 200 | R$ 9,90 | inclui efeito na ação |
| Skin lendária | 400 | R$ 19,90 | visual novo + entrada + vitória |
| Pacote temático | soma − 25% | degrau mais próximo abaixo | ex.: Arraiá (200 + 100 + 100 = 400) por 300 / R$ 14,90 |
| **Pacote Curupira** | 100 | **R$ 4,90** | mantém os R$ 4,90 de exibição do código (Marco, 2026-12-18; a proposta era R$ 9,90 / 200 gemas); estilo e voz entram sem subir o preço |
| **Pacote Cuca** | 300 | **R$ 14,90** | personagem novo, com fases próprias (abertas a todos) |
| Passe premium | — | **R$ 39,90** por temporada (MD9, Marco; proposto R$ 14,90) | só em R$ no começo (menos regra de reembolso cruzado); risco do preço no §9.1 |
| Caramelo Apoiador | — | **R$ 14,90**, uma vez | §10 |

Com **R$ direto em todo item**, ninguém precisa de gemas para comprar nada: as gemas servem para
(a) receber o que vem de graça (§6.3) e do passe, (b) quem prefere um saldo. Isso elimina a sobra
como pressão e deixa a F3a (sem servidor) vender tudo que é permanente.

Os preços em R$ são **degraus de preço** das lojas; conferir as tabelas vigentes de Google Play e App
Store para o Brasil (impostos incluídos ou não no preço exibido).

---

## 6. Modelo de gemas e moedas

### 6.1 Moedas (grátis)

| Entra | Quanto | Sai | Quanto |
| --- | --- | --- | --- |
| Campanha (★ e ouro novos) | ~1.500 no lançamento; 2.100 + ouro completa | Dica | 60 |
| Desafio do Dia | 10 por ★, 1 vez por data (até 30) | Estilo de cor da carta (M2) | 150–300 |
| Infinito | 5 por fase nova (1.000 no lançamento) | Moldura de cenário (M2) | 200 |
| Presente do dia (§3.4) | 10 por data | Sorteio (só na opção A do MD1) | 20 |
| Anúncio (opcional, §8) | +10 no presente; +15 depois de vitória com recompensa nova, 2 por data | — | — |
| Trilha grátis do passe | ~600 por temporada | — | — |

**Inflação:** baixa por desenho. Não há troca entre jogadores, nada se compra com moedas que dê
vantagem, e a renda contínua é limitada por data. Os sumidouros (≈ 27 estilos × ~225 + 3 molduras ≈
6.700 moedas) duram ~5 meses para quem termina o lançamento (~2.500) e depois joga o Desafio e o
presente todo dia (~30 por dia, média de 2★). Depois disso, moeda acumula, e isso é
aceitável: o jogo não depende dela. Para dar destino de longo prazo, cada temporada traz 2–3
**estilos de cor novos** (por código, baratos), nunca preço maior.

### 6.2 Gemas (premium)

- Entram: compra em R$ (F3b) e as fontes grátis da §6.3. **Nunca** por anúncio (anúncio pagando
  moeda premium exige validação no servidor do provedor e transforma atenção de criança em moeda paga).
- Saem: só itens da loja (§5.2) e, se o Marco quiser, o passe premium em gemas (não no começo).
- **Duas contas no mesmo saldo**: `gemas_pagas` e `gemas_ganhas`, mostradas como um número só.
  Gasta primeiro as ganhas. Motivos: estorno de compra desconta só das pagas; o histórico prova o
  que foi comprado com dinheiro; e alguns países exigem essa separação (conferir se um dia o jogo
  sair do Brasil).
- Sem validade, sem limite de saldo, sem conversão.

### 6.3 Gemas de graça (quanto, e por quê pouco)

| Fonte | Gemas | Frequência |
| --- | --- | --- |
| 1ª vitória na última fase de cada capítulo | 20 | 1 vez por capítulo (40 no lançamento, 60 completo) |
| Feito ouro de um guardião (M8) | 5 | 1 vez por guardião (60 com os 12) |
| Álbum do Caramelo completo | 50 | 1 vez |
| Trilha grátis do passe | 50 | por temporada (~25/mês) |

Total: ~150 de uma vez para quem termina o lançamento e completa a coleção, mais ~25 por mês com o
passe. Dá **uma skin simples a cada ~4 meses** de jogo grátis constante, ou juntar para uma especial.
É o bastante para o jogador grátis ter objetivo na loja, e pouco o bastante para a compra continuar
fazendo sentido. Sem gema por sequência de dias, por anúncio ou por login.

### 6.4 Lista do que gema e dinheiro **nunca** compram (conferida contra a M1)

| Item | Comprável com gemas/R$? | Onde está garantido |
| --- | --- | --- |
| Poder (qualquer nível) | **não**; Poder sai do perfil (M1) | PROPOSTA_EVOLUCAO §4.2 |
| "Ajuda: Poder 2" | **não; grátis**, igual para todos, depois de 2 derrotas na sessão, vale no máximo ★ | idem |
| Dica (1 guardião) | **não** com gemas/R$; só moedas, capítulo e anúncio | PROGRESSAO §13 |
| Dica de solução inteira | **não existe** e não será vendida | — |
| Pular fase | **não**; continua desenhado com 3 dicas (§13.7) | PROGRESSAO §13.7 |
| Estrela de fase | **não** | RULES 7 |
| Estrela de carta, feito, fragmento | **não** (inclusive no passe premium) | M8 |
| Desbloqueio de guardião de progresso | **não** | PROGRESSAO §5 |
| Lugar no banco de equipe | **não**; pago nunca entra no banco | ANALISE §6.2.5 |
| Sorteio, moedas, energia, nível do passe | **não** | este plano; energia: PROGRESSAO §19.11 (o Apoiador só troca o anúncio de energia por um toque, com o mesmo limite de 2 por data) |
| Nível do herói, ★ da carta, habilidade | **não** (só jogando) | PROGRESSAO §20 |

**Checagens propostas** (quando houver código): o validador do catálogo recusa item com qualquer
campo de efeito de jogo; um teste estático confirma que `scripts/rules*.gd` não referencia
`shop`, `wallet`, `inventory`, `pass` ou `gacha`; a simulação do jogador sem gastar (§10 da
PROGRESSAO) continua sem comprar nada e com 3★ em tudo.

### 6.5 Jogador grátis nunca fica sem objetivo

Campanha, Infinito, Desafio, feitos, Álbum, ★ das cartas, estilos de cor com moedas, trilha grátis
do passe e gemas ganhas: são nove trilhas de objetivo sem pagar. Anúncio **nunca** é o único caminho
para nada: tudo que o anúncio dá (dica, moedas) também vem jogando.

---

## 7. Energia (MD6: o Marco decidiu que haverá)

As §7.1 e §7.2 são a avaliação original, mantida como registro. A decisão e a forma adotada
estão na §7.3; a regra exata, na PROGRESSAO §19.

### 7.1 A proposta do pedido, item por item

| Ponto | Pedido | Avaliação |
| --- | --- | --- |
| Campanha sem energia | inegociável | concordo; fica assim em qualquer cenário |
| Treino sem energia | sim | concordo |
| Desafio do Dia: 1 por tentativa | avaliar | **inútil**: o Desafio já tem **uma tentativa por data** (DESAFIO). Energia ali só impediria a tentativa única de quem gastou energia no Infinito |
| Infinito: 1 por entrada | avaliar | o Infinito paga 5 moedas **só na primeira vitória** de cada fase: não há farm a conter. As 200/300 fases já existem e custam zero para servir. Limitar entradas só faz o jogador parar quando está gostando |
| Máx 5, +1 a cada 30 min | — | um relógio de 2h30 é o mecanismo clássico de "volte depois ou pague"; para público com crianças, é a pressão que o pedido diz evitar |
| Recarga por anúncio (2/dia) e por gemas | — | recarga por gemas é **pagar para jogar mais**: não é pay-to-win, mas é monetização agressiva e fere "sem pressionar o jogador" |

### 7.2 O que energia acrescenta ao jogo

Nada que o jogo precise. Energia serve a três coisas: conter farm (não há), espaçar conteúdo caro
(o Infinito é gerado por máquina e o Desafio já é diário) e criar um ponto de venda (recarga). Só
a terceira se aplicaria aqui, e é exatamente a que o pedido rejeita. Custos: abandono (o jogador para
no melhor momento, e o painel de "sem energia" é a tela mais odiada de jogos casuais), uma moeda a
mais para explicar (a PROPOSTA_EVOLUCAO §4.6 item 8 já pede "nenhuma moeda nova"), perfil novo,
merge novo na CONTA, testes, e a pergunta jurídica de "design que estimula uso compulsivo" em
serviço de acesso provável por crianças (conferir com o advogado).

### 7.3 Decisão (MD6, 2026-12-09) e forma adotada

O Marco decidiu: "implementar energia de um forma correta". A recomendação original (não ter
energia) fica vencida. A forma que respeita as garantias deste plano (PROGRESSAO §19):

| Ponto | Proposta do Marco | Adotado | Por quê |
| --- | --- | --- | --- |
| Campanha e Treino | nunca gastam | **nunca gastam** | inegociável |
| Desafio do Dia | 1 por tentativa | **0** (recomendação do designer, confirmada pelo Marco em 2026-12-09) | já é 1 por data; com energia, quem jogou o Infinito perderia a sequência e o sorteio diário (MD1 C) |
| Modo Infinito | 1 por entrada/sessão | **1 por entrada**; a sessão vale até voltar à Início ou fechar o app | nunca corta o jogador no meio de uma boa sessão |
| Máximo e recarga | 5, +1 a cada 30 min | **5, +1 a cada 30 min**, pelo relógio do aparelho passado por parâmetro | relógio adiantado enche (aceito, teto 5); atrasado nunca dá nem tira |
| Anúncio | 2/dia, só o falso | **+1 por anúncio, 2 por data, só `FakeAdProvider`** | limite próprio; no build de lançamento só a recarga natural |
| Gemas | recarga com gemas | **nunca** | §6.4 mantido: seria pagar para jogar mais, com público de crianças; gemas nem existem antes da F3b |
| Moedas | — | **nunca** | não liga energia à economia nem cria farm |
| Apoiador (F3a) | — | `Pegar: +1 energia`, **mesmo limite de 2 por data** | não passa do teto que o grátis alcança vendo anúncio |

Sem notificação, sem selo vermelho, sem contagem em segundos: a linha `Energia N/5 · +1 em M
min` é o único relógio, parado e só informativo (a regra 6 da §3.2 continua valendo para venda).
A pergunta jurídica de "design que estimula uso compulsivo" continua na lista para o advogado
(§14.3).

---

## 8. Anúncios recompensados

### 8.1 Onde e quanto (pedido × recomendação)

| Momento | Pedido | Recomendação | Limite por data |
| --- | --- | --- | --- |
| Sem dica | depois de perder: +1 dica, 2/dia | **como hoje** (P25): o anúncio só aparece **dentro do painel `Sem dicas`**, que abre quando o jogador toca em `Dica` com saldo 0. Nunca oferecido sozinho depois da derrota | **3** (`ADS_PER_DAY` testado; mudar para 2 é MUDANÇA DE REGRA sem ganho claro) |
| Depois de vencer | moedas extras, 2/dia | botão secundário `Ver anúncio: +15 moedas` na tela de vitória, **só se a vitória deu recompensa nova** (rejogo não oferece) | 2 |
| Energia esgotada | +1 energia, 2/dia | **como o pedido** (MD6): botão `Ver anúncio: +1 energia` só dentro do painel `Sem energia` do Infinito (PROGRESSAO §19.6–§19.7) | 2 |
| Recompensa diária | bônus de moedas, 1/dia | `Presente do dia` **grátis** (10 moedas) + opcional `Ver anúncio: dobrar` | 1 |

Máximo: **8 anúncios por data** (eram 6 antes da energia), todos escolhidos. Sem anúncio: tudo que o jogo tem continua
alcançável.

### 8.2 Regras

1. Nenhum anúncio obrigatório, automático, no meio da fase, na resolução, ao abrir o app, ao sair
   de uma fase ou depois de toda derrota. **Nenhum intersticial, nenhum banner** (MD7).
2. A recompensa só é dada quando o SDK confirma o evento de "recompensa ganha" (o equivalente
   real do `on_done(true)`); fechar antes, erro de rede ou sem estoque de anúncio →
   `Anúncio não terminou: sem dica.` (texto de hoje) e nada muda.
3. Limites por data com a mesma regra do `can_watch_ad` (data por parâmetro; relógio que volta
   não zera o limite).
4. Sem anúncio quando não há o que ganhar (saldo de dicas 99; limite do dia atingido: botão
   desativado com `Anúncios de hoje acabaram`).
5. Anúncio **nunca** dá gema, sorteio, fragmento, ★ ou nível de passe.
6. Se o Marco escolher a opção A do MD1 (sorteio com moedas), anúncio **não pode dar moedas**: os
   itens "depois de vencer" e "dobrar o presente" saem.
7. Ajuste `Anúncios com recompensa: ligados/desligados` (§3.5): desligado, os botões somem.

### 8.3 Menor risco com público que inclui menores

- Todo jogador é tratado como possível criança (DECISOES, P30 "Publicidade"), com ou sem conta;
  a idade da conta nunca é usada para anúncio.
- **Anúncios não personalizados**; marcar no SDK as opções de "tratamento para público infantil" e
  "menor de idade de consentimento" e o teto de classificação de conteúdo mais baixo (nomes exatos
  das opções: conferir no SDK escolhido).
- SDK da lista **"SDKs de anúncios autocertificados para Famílias"** da Google Play (conferir a lista
  vigente; a rede de anúncios do Google costuma estar nela).
- Sem identificador de publicidade, sem rastreamento entre apps; no iOS, sem pedir ATT.
- Questionário de classificação etária (IARC) e "público-alvo e conteúdo" da Google Play
  respondidos declarando anúncios e compras.
- App Store: decidir se o jogo entra na **categoria Kids**. Se entrar, as diretrizes restringem
  muito anúncio e análise de terceiros (1.3 e 5.1.4; conferir) e exigem porta dos pais; se não
  entrar, o jogo ainda é de acesso provável por crianças pelo ECA Digital. Pergunta para o advogado.
- Política de privacidade citando o SDK de anúncio e os dados que ele coleta (Segurança dos Dados /
  rótulo de privacidade).

### 8.4 Técnica

O `AdProvider` (P25) já tem a forma certa: `is_available()` + `show_rewarded(on_done)`. A
implementação real (`scripts/ads/<rede>_ad_provider.gd`) usa um plugin Android da rede escolhida
(comunitário para Godot 4; **conferir manutenção e compatibilidade com o Godot 4.7** antes de
escolher). Isso exige liberar a varredura "sem rede" **só** nesse arquivo (MUDANÇA DE REGRA nos testes
de varredura, como a P30c faz para `scripts/cloud/`). Recompensa de anúncio é não premium, então a
verificação no próprio aparelho basta; a verificação no servidor do provedor só seria necessária se
anúncio desse gema, o que é proibido (§8.2 item 5).

---

## 9. Passe de temporada

### 9.1 Quando e quanto

- **Só na F5**, depois de a loja (F4) provar que a produção de arte acompanha: o passe só abre
  com o conteúdo de **duas temporadas prontas e aprovadas**. Uma temporada vazia é pior que nenhuma.
- **8 semanas** (o pedido diz 6 a 8; 8 dá mais folga a quem joga pouco e menos produção por ano:
  6,5 temporadas/ano em vez de 8,7).
- Premium: **R$ 39,90** (MD9, decisão do Marco em 2026-12-09; a proposta era R$ 14,90 e o
  pedido original, R$ 19,90).
- **Risco do preço, sem rodeio:**
  1. **Valor percebido baixo**: com as 150 gemas da proposta, o premium da §9.3 valia ~R$ 50 a
     preço de loja, ~1,3× o preço (a R$ 14,90 eram ~3,5×); com as 400 gemas (item 5), ~1,6×,
     ainda bem abaixo do que era. O passe vira o item mais caro da loja, igual ao maior pacote de
     gemas e mais caro que Curupira + Cuca juntos (R$ 19,80).
  2. **Conversão**: o preço novo só rende mais que o antigo se pelo menos **37%** (14,90 ÷
     39,90) de quem compraria a R$ 14,90 comprar a R$ 39,90. Sem dado, ninguém sabe; a §12
     mostra as duas pontas.
  3. **Pais e estorno**: R$ 39,90 a cada 8 semanas ≈ **R$ 259/ano** para quem compra todas as
     temporadas, num jogo de acesso provável por crianças: mais pedido de reembolso, reclamação e
     nota baixa (risco 13 da §13 piora).
  4. **Baixar depois é difícil**: o plano proíbe "oferta por tempo limitado" (§3.2 item 6), e
     baixar o preço na temporada seguinte é injusto com quem pagou. Antes era "subir depois é
     mais fácil que baixar"; agora vale o contrário.
  5. **Mitigação adotada (Marco, 2026-12-09), sem produção extra**: as gemas do premium sobem de
     150 para **400**, o que leva o valor a ~R$ 62 (~1,6×); são gemas compradas, contam como
     `gemas_pagas` (§6.2). A tela de compra continua mostrando as 30 recompensas antes (§9.4) e a porta dos
     pais continua obrigatória (§3.5).
- Compra só em R$ no começo (produto permanente por temporada: um item por temporada na loja).

### 9.2 Níveis e XP

**30 níveis × 100 XP = 3.000 XP.**

| Fonte de XP | XP | Limite |
| --- | --- | --- |
| Fase **nova** vencida (campanha ou Infinito) | 20 | só a 1ª vitória de cada fase |
| Desafio do Dia vencido | 30 | 1 por data |
| Feito novo (M8) | 30 | 1 por feito |
| **Missão semanal** | 100 | 3 por semana; abrem na segunda-feira e **não expiram até o fim da temporada** |

Sem missão diária, sem "entre 3 vezes hoje", sem bônus por horário, sem XP comprável, sem pular
nível com gemas.

**Missões semanais** (exemplos; um arquivo de dados por temporada; toda missão precisa ser possível
com conteúdo já liberado para quem terminou a campanha, por isso valem Infinito, Desafio e rejogo):
`Vença 5 fases com o Saci posicionado.` · `Faça um combo de 3 golpes.` · `Afogue 3 invasores com a
Iara.` · `Vença 3 fases do Infinito.` · `Jogue o Desafio do Dia 3 vezes nesta semana.` (3 de 7 dias,
não seguidos). O validador confere que cada missão é alcançável em alguma solução Poder 1 de fase
liberada (mesma ideia dos feitos, proposta §6 C4).

**Ritmo esperado** (hipótese): quem faz as 3 missões e vence o Desafio 4 vezes por semana ganha
~420 XP/semana sem fase nova e **termina na semana 7–8**. Quem joga 2 vezes por semana chega a
~20–24. Quem volta só na última semana ainda pega todas as missões acumuladas (24 × 100 = 2.400 XP,
nível 24).

### 9.3 Recompensas (30 níveis)

| Trilha | Conteúdo | Valor de referência |
| --- | --- | --- |
| **Grátis** (todos) | ~600 moedas espalhadas; **50 gemas** (níveis 10 e 20); 2 estilos de cor novos da temporada; 1 moldura de carta da temporada; fragmentos para guardiões **seus** (30 no total) | dá objetivo e um gostinho da loja |
| **Premium** (R$ 39,90, MD9) | **1 skin lendária** (nível 30); **1 skin especial** (nível 15); **2 efeitos de ataque** (5 e 20); **1 animação de vitória** (25); **400 gemas** espalhadas (eram 150; Marco, 2026-12-09); ~600 moedas a mais; **moldura animada** de carta da temporada | ~1.300 gemas em itens e gemas ≈ R$ 62 pelo preço da loja (§5.2): valor real **~1,6× o preço** (era ~3,5× a R$ 14,90; ~1,3× com 150 gemas) |

Nunca no passe (nenhuma trilha): personagem de qualquer classe, dica, Ajuda, Poder, ★, feito,
sorteio, energia. **Na trilha premium também não:** fragmentos (fragmento vem de jogar, M8).
> **Mudou em 2026-12-31 (Marco):** a premium dá curingas e fragmentos em dobro. Vale a
> `MONETIZACAO.md` §1 e §4; a linha acima e a do §"Nunca compram" ficam como histórico.
Moedas no passe só se o MD1 não for a opção A.

Produção por temporada (premium): 1 lendária (~30 créditos com 2 animações), 1 especial (~6),
2 efeitos e 1 vitória por código, 1 moldura animada por código. **Isso é a pergunta central do
passe:** dá para entregar a cada 8 semanas sem atrasar fases e gameplay? Se não der, o passe não
abre.

### 9.4 Regras de conclusão

- **Comprou depois de avançar:** recebe **na hora** todas as recompensas premium dos níveis já
  alcançados. A tela de compra diz: `Você já está no nível 14: recebe agora 6 recompensas.`
- **Não concluiu:** fica com tudo que alcançou, nas duas trilhas. Ao fim da temporada, recompensa
  alcançada e não coletada é entregue sozinha (nada se perde por esquecer de tocar).
- **Exclusividade (MD16):** os itens premium **voltam à loja depois de 12 meses**, a preço normal.
  Menos medo de "perder para sempre", que é a pressão que se quer evitar. Alternativa: nunca voltam
  (mais valor de coleção, mais pressão). Recomendo voltar.
- XP que passa do nível 30 não vira nada (sem "nível bônus infinito", que puxa jogo compulsivo).
- A temporada ativa vem de um arquivo de dados com datas; a data é a do aparelho (como o Desafio).
  Mudar o relógio só adianta ou atrasa a própria temporada: aceito, sem ganho de dinheiro.
- Antes de comprar, a tela mostra **todas** as 30 recompensas das duas trilhas.

---

## 10. Remoção de anúncios → "Caramelo Apoiador"

O pedido: "Caramelo Premium — Sem anúncios", permanente, R$ 19,90, remove intersticiais e anúncios
automáticos, mantém os recompensados como opção.

**O problema:** com as regras do próprio pedido (nenhum anúncio obrigatório na campanha, nada no meio
da partida, nada automático após derrota) e com a recomendação de **nenhum intersticial** (MD7), não
sobra anúncio para remover. Vender "sem anúncios" num jogo que já não força anúncio é vender nada, e
se um dia entrasse intersticial só para dar valor ao produto, o jogo pioraria para todos.

**Proposta (MD7):** **"Caramelo Apoiador"**, compra única, **R$ 14,90**, permanente e restaurável:

1. **Recompensas dos anúncios sem assistir**, com os **mesmos limites por data** (3 dicas, 2 × 15
   moedas, 1 presente em dobro, 2 energias). Não é vantagem: é o mesmo teto que o jogador grátis alcança vendo
   anúncio; só tira o anúncio do caminho. O botão vira `Pegar: +1 dica`.
2. **Garantia escrita**: nenhum anúncio de nenhum tipo, mesmo que o jogo mude no futuro.
3. **Bandana de Apoiador** do Caramelo (skin simples exclusiva) e moldura de carta de Apoiador.
4. Nome de exibição na tela `Sobre`? **Não** (dado pessoal, sem necessidade).

Preço: R$ 14,90 (faixa do Plano de Melhorias, R$ 14,90 a R$ 19,90). R$ 19,90 cobra caro por algo
que o jogador grátis quase não sente (com o passe a R$ 39,90, o Apoiador fica como a compra
permanente de entrada). Atenção à dica: o item 1 entrega até 3 dicas por data
por dinheiro. Isso **é ajuda paga**, ainda que limitada ao mesmo teto do anúncio. Se o Marco quiser
a regra "dinheiro nunca compra ajuda" sem exceção, o item 1 fica só com as moedas e a dica continua
exigindo o anúncio (MD7, variante).

---

## 11. Assinatura mensal

| | Compra definitiva (Apoiador) | Assinatura só "sem anúncios" | Assinatura com benefícios recorrentes |
| --- | --- | --- | --- |
| Para o jogador | paga uma vez, é seu | paga todo mês por algo que já não incomoda | moedas, gemas e 1 skin por mês |
| Produção exigida | nenhuma recorrente | nenhuma | **1 skin exclusiva + 1 moldura por mês**, além do passe |
| Regras das lojas | simples (restaurar) | a Apple exige valor contínuo em assinatura (3.1.2; conferir); "sem anúncios" mensal num jogo sem intersticial dificilmente se justifica | aceitável se o valor é claro; termos de renovação, cancelamento fácil, avisos (conferir) |
| Público com crianças | baixo risco | cobrança recorrente no cartão dos pais: reclamação e estorno | idem, mais o risco de "apelo ao consumo" contínuo |
| Técnica | só restaurar | estado de assinatura, renovação, carência, cancelamento, notificações da loja → **servidor obrigatório** | idem |
| Receita | uma vez por jogador | baixa | a mais previsível, **se** houver base grande e produção mensal |

**Recomendação (MD10): não lançar assinatura no primeiro ano.** Reavaliar na F7 só se: (a) mais de
10 mil jogadores ativos por mês por 3 meses, (b) passe com 2 temporadas medidas, (c) a produção
mensal de arte já existe sem atrasar o jogo, (d) parecer jurídico sobre cobrança recorrente com
público de acesso provável por crianças. Nunca "assinatura só para tirar anúncio" (o pedido também
rejeita).

---

## 12. Projeção de receita (3 cenários)

**Não há dado real.** O jogo nunca foi publicado, não há soft launch, e as taxas de conversão, o
gasto médio e o eCPM abaixo são **hipóteses declaradas** para dar ordem de grandeza, não
estimativas de mercado. A taxa das lojas é uma faixa a confirmar. Impostos, câmbio sobre custos em
dólar, estornos e o custo de desenvolvimento **não** estão incluídos.

### 12.1 Fórmulas

Com `N` = jogadores ativos no mês (MAU):

```
Compras_brutas  = N × ( p_av × t_av  +  p_pa × P_passe / 2  +  p_ap × P_apoiador )
Anuncios        = N × a_v × n_a × eCPM / 1000
Liquido         = Compras_brutas × (1 − taxa_loja) + Anuncios
Receita_por_MAU = Liquido / N
MAU_necessario  = Meta_mensal / Receita_por_MAU
```

- `p_av`: fração do MAU que faz compra avulsa no mês (personagem, skin, efeito, gemas).
- `t_av`: gasto médio mensal desses compradores.
- `p_pa`: fração do MAU que compra o passe **por temporada**; `/ 2` porque 8 semanas ≈ 2 meses
  (arredondado).
- `p_ap`: fração do MAU que compra o Apoiador **no mês** (compra única: vale para quem é novo).
- `a_v`: fração do MAU que vê pelo menos um anúncio no mês; `n_a`: anúncios por quem vê, no mês
  (teto real: 6 por data); `eCPM`: receita líquida por mil anúncios vistos, **não personalizados**,
  público infantil (sem dado; costuma ser menor que o personalizado).

### 12.2 Hipóteses

| Hipótese | Conservador | Intermediário | Otimista |
| --- | --- | --- | --- |
| `p_av` | 0,5% | 1,0% | 2,0% |
| `t_av` | R$ 10 | R$ 14 | R$ 20 |
| `p_pa` (por temporada), **A**: mesma conversão da hipótese a R$ 14,90 | 0,5% | 1,0% | 2,0% |
| `p_pa` (por temporada), **B**: conversão cai para 40% da de R$ 14,90 | 0,2% | 0,4% | 0,8% |
| `P_passe` | R$ 39,90 (MD9; era R$ 14,90) | R$ 39,90 | R$ 39,90 |
| `p_ap` (por mês) | 0,2% | 0,4% | 0,8% |
| `P_apoiador` | R$ 14,90 | R$ 14,90 | R$ 14,90 |
| `a_v` | 20% | 30% | 40% |
| `n_a` | 10 | 15 | 20 |
| `eCPM` (R$ por mil) | R$ 8 | R$ 15 | R$ 25 |
| `taxa_loja` | 15% (faixa a confirmar: 15% a 30%) | 15% | 15% |

**Ponto de equilíbrio do preço novo:** 14,90 ÷ 39,90 = **37,3%**. Se a conversão do passe a
R$ 39,90 ficar acima de 37,3% da que seria a R$ 14,90, a receita do passe sobe; abaixo, cai. A
hipótese B (40%) fica logo acima do equilíbrio, de propósito: é o cenário "o preço quase não fez
diferença". Os anúncios de energia (MD6) cabem no `n_a` já suposto (teto de 8 por data, §8.1);
não foram somados à parte.

### 12.3 Resultado (R$ por mês, arredondado)

Por 1.000 MAU, linha a linha (passe a R$ 39,90):

| Linha | Cons. A | Interm. A | Otim. A | Cons. B | Interm. B | Otim. B |
| --- | --- | --- | --- | --- | --- | --- |
| Avulsas `N × p_av × t_av` | 50,00 | 140,00 | 400,00 | 50,00 | 140,00 | 400,00 |
| Passe `N × p_pa × 39,90 / 2` | 99,75 | 199,50 | 399,00 | 39,90 | 79,80 | 159,60 |
| Apoiador `N × p_ap × 14,90` | 29,80 | 59,60 | 119,20 | 29,80 | 59,60 | 119,20 |
| **Compras brutas** | **179,55** | **399,10** | **918,20** | **119,70** | **279,40** | **678,80** |
| Compras após 15% | 152,62 | 339,24 | 780,47 | 101,75 | 237,49 | 576,98 |
| Anúncios `N × a_v × n_a × eCPM / 1000` | 16,00 | 67,50 | 200,00 | 16,00 | 67,50 | 200,00 |
| **Líquido** | **168,62** | **406,74** | **980,47** | **117,75** | **304,99** | **776,98** |
| Líquido com taxa de 30% | 141,69 | 346,87 | 842,74 | 99,79 | 263,08 | 675,16 |
| **Receita líquida por MAU** | **R$ 0,169** | **R$ 0,407** | **R$ 0,980** | **R$ 0,118** | **R$ 0,305** | **R$ 0,777** |

Referência com o passe a R$ 14,90 (versão proposta): líquido por 1.000 MAU de R$ 115,49 /
300,49 / 767,97 (R$ 0,115 / 0,300 / 0,768 por MAU).

Por tamanho, só o líquido (o modelo é linear em `N`):

| MAU | Cons. A | Interm. A | Otim. A | Cons. B | Interm. B | Otim. B |
| --- | --- | --- | --- | --- | --- | --- |
| 1.000 | **169** | **407** | **980** | **118** | **305** | **777** |
| 5.000 | **843** | **2.034** | **4.902** | **589** | **1.525** | **3.885** |
| 10.000 | **1.686** | **4.067** | **9.805** | **1.177** | **3.050** | **7.770** |

**Só a F3a** (Apoiador + Curupira + anúncios, sem skins nem passe), intermediário, por 1.000 MAU:
Apoiador 59,60 + Curupira (0,3% × R$ 4,90 = 14,70) = 74,30 × 0,85 = 63,16 + anúncios 67,50 ≈
**R$ 131/mês** (Curupira a R$ 4,90, Marco 2026-12-18; a R$ 9,90 eram R$ 143).

### 12.4 O modelo sustenta o projeto?

- **Com 1.000 ativos, não.** R$ 118 a R$ 980 por mês, antes de impostos, mal cobrem a
  infraestrutura já prevista (Supabase Pro, SMTP, créditos de arte, conta Apple) no conservador, e
  não pagam o tempo de ninguém em nenhum cenário. Implementar F2–F5 custa meses de trabalho que, nessa
  escala, não se pagam. O passe só existe a partir da F5: antes dela, vale o número "só a F3a"
  (R$ 143/mês por 1.000 MAU), que o preço do passe não muda.
- **Meta como hipótese** (o Marco troca pelo número real dele), passe a R$ 39,90:

  | Meta líquida | Cons. A | Interm. A | Otim. A | Cons. B | Interm. B | Otim. B | (a R$ 14,90) |
  | --- | --- | --- | --- | --- | --- | --- | --- |
  | R$ 1.000/mês (infra + arte mínimas) | ~5,9 mil | ~2,5 mil | ~1,0 mil | ~8,5 mil | ~3,3 mil | ~1,3 mil | 8,7 / 3,3 / 1,3 mil |
  | R$ 5.000/mês (+ parte do tempo de desenvolvimento) | ~29,7 mil | ~12,3 mil | ~5,1 mil | ~42,5 mil | ~16,4 mil | ~6,4 mil | 43 / 17 / 6,5 mil |

- **O preço novo do passe ajuda pouco ou muito, conforme quem desiste.** Se ninguém desistir
  (A), o líquido sobe ~28–46%; se 60% desistirem (B), fica praticamente igual ao de R$ 14,90; se
  desistirem mais de 63%, cai. Nos três casos, com um item caro a mais para os pais aprovarem.
- **O que mais move o número é o MAU, não o preço.** Dobrar conversão é difícil; um vídeo que
  viraliza (Plano de Melhorias §5) muda a escala. A prioridade continua sendo retenção e aquisição;
  a monetização é para não deixar dinheiro na mesa quando a base existir.
- Por isso o roteiro (§16) só investe na F3 depois do soft launch medido e só abre F4/F5 com base
  de jogadores e produção de arte que justifiquem.

### 12.5 Indicadores a medir depois do lançamento

| Indicador | Fonte possível (sem analytics remoto, §15.7) | Para quê |
| --- | --- | --- |
| DAU, MAU, retenção D1/D7/D30 | console da Google Play / App Store Connect (agregados de instalação e retenção de instaladores; **conferir** quais métricas existem sem SDK) | escala e saúde |
| Compras, compradores, conversão, receita por MAU e por comprador, itens mais vendidos, estornos | relatórios financeiros das lojas + servidor de compras (agregados, sem dado pessoal) | preço e catálogo |
| Anúncios solicitados, exibidos, concluídos, eCPM | painel da rede de anúncios | receita de anúncio, abuso de limite |
| Recompensas concedidas (dicas, moedas por anúncio) | servidor não sabe; só local | — (medir no teste humano) |
| Passe comprado | lojas | conversão do passe |
| Passe concluído, visualizações da loja, funil da loja | **não medível** sem analytics remoto; medir no teste humano com a telemetria local (§15.7) | ajuste de XP e vitrine |
| Uso de energia / abandono por energia | **não medível** em produção sem analytics remoto; medir no teste humano (vezes que o painel `Sem energia` abriu, entradas no Infinito por sessão) | ajustar máximo, recarga e anúncios de energia (PROGRESSAO §19.2) |
| Passe a R$ 39,90 × hipóteses A/B da §12.2 | lojas (compras do passe ÷ MAU da temporada) | conferir se a conversão ficou acima do equilíbrio de 37,3%; insumo da F6 |

Primeira revisão de preço e catálogo: **90 dias** depois de abrir a F3a, com pelo menos 3 mil MAU;
abaixo disso o número é ruído.

---

## 13. Riscos técnicos e comerciais

| # | Risco | Tipo | Efeito | Mitigação |
| --- | --- | --- | --- | --- |
| 1 | Nenhum servidor nem conta implementados | técnico | gemas inseguras, inventário sem sincronia | F3a só com itens permanentes (restauração pela loja); gemas só na F3b, depois da P30c |
| 2 | Perfil em texto editável | técnico | gemas e itens forjados | gemas pagas e itens comprados com elas no servidor; o aparelho guarda só cópia de exibição |
| 3 | Merge da CONTA perdoa dívida e aceita duplicação | técnico | gema paga duplicada | gemas **fora** do livro de saldos (§0.3 item 4); MUDANÇA no desenho da CONTA §4.4–§4.5 quando gemas entrarem |
| 4 | Plugins de billing e anúncio para Godot 4.7 | técnico | plugin sem manutenção, quebra a cada versão de biblioteca exigida pela loja | escolher só depois de conferir manutenção; isolar atrás de `PurchaseProvider`/`AdProvider`; versão mínima da Billing Library é exigida e muda (conferir prazos) |
| 5 | Sem preset Android, APK nunca gerado | técnico | nada testável em aparelho | F0: APK de debug (BLOQUEIOS P20) |
| 6 | Compra pendente (pagamento em dinheiro/boleto, "pedir para comprar") | técnico | item entregue sem pagamento ou nunca entregue | tratar o estado pendente: só entregar quando a loja confirmar; texto `Compra aguardando aprovação.` |
| 7 | Reinstalação/troca de aparelho sem conta | técnico | itens comprados com gemas somem | todo item também vendido em R$ direto (restaurável sem conta); gemas pagas só com conta (MD11) |
| 8 | Varreduras "sem rede" nos testes | técnico | cada SDK é MUDANÇA DE REGRA | liberar um arquivo por provedor, nunca uma pasta inteira (§15.5) |
| 9 | Catálogo pequeno | comercial | loja vazia, conversão baixa | loja só abre com ≥ 12 itens aprovados (§4.1) |
| 10 | Produção de arte por temporada | comercial | passe atrasa fases e gameplay | passe só com 2 temporadas prontas (§9.1) |
| 11 | Curupira/Cuca "não fazem diferença" | comercial e legal | frustração, avaliação ruim, reclamação | texto de venda honesto (§3.3); caminho grátis longo do Curupira (MD5) |
| 12 | ARPPU brasileiro baixo, base pequena | comercial | receita não paga o trabalho (§12.4) | portão de MAU antes de F4/F5 |
| 13 | Compra de criança com o cartão dos pais | comercial e legal | estorno, reclamação, nota baixa | porta dos pais (§3.5), sem pacote de R$ 79,90, sem oferta com relógio |
| 14 | Gemas grátis demais | comercial | compra desnecessária | teto ~150 de uma vez + ~25/mês (§6.3), revisado com dados |
| 15 | Sorteio (qualquer forma) com público infantil | legal | caixa de recompensa vedada (conferir) | MD1 opção C ou B, parecer antes |
| 16 | Publicidade e apelo ao consumo para crianças | legal | loja e anúncio questionados | sem push, sem selo, sem relógio, ajustes dos pais, não personalizado |
| 17 | Marca de terceiros em skin (time, personagem de TV) | legal | remoção da loja, processo | só arte original de folclore (ESTILO; DECISOES Arte) |
| 18 | Arte gerada por IA em produto pago | legal e loja | questão de direitos e de aprovação (Plano de Melhorias §5) | conferir termos da ferramenta de arte; acabamento humano nos itens pagos de maior preço |
| 19 | Passe a R$ 39,90 (MD9) | comercial e legal | valor ~1,6× o preço (com 400 gemas), conversão abaixo do equilíbrio (37,3%), estorno e reclamação de pais, preço difícil de baixar | 30 recompensas à vista antes da compra; porta dos pais; premium com 400 gemas (§9.1 item 5, adotado pelo Marco); revisão na F6 com o indicador da §12.5 |
| 20 | Energia (MD6) vista como "pague para jogar" | comercial e legal | avaliação ruim; pergunta de uso compulsivo com crianças | só no Infinito, por entrada, nunca comprada (PROGRESSAO §19.11); campanha e Desafio livres; pergunta ao advogado (§14.3) |

---

## 14. Requisitos Google Play e App Store (lista para conferir)

Tudo abaixo é **o que conferir na documentação oficial vigente** no momento de cada fase; as
políticas mudam várias vezes por ano. Nada aqui está garantido como atual.

### 14.1 Google Play

| Tema | O que conferir |
| --- | --- |
| Pagamentos | bens digitais (gemas, skins, personagens, passe, Apoiador) pelo Google Play Billing; versão mínima exigida da Billing Library e prazo |
| Confirmação de compra | compras precisam ser **confirmadas** (acknowledge) em poucos dias ou são reembolsadas; consumíveis precisam ser **consumidos** para serem compráveis de novo |
| Compras pendentes | suportar o estado pendente (formas de pagamento em dinheiro) |
| Verificação | recomendação de verificar o token no servidor (API de desenvolvedor) e de tratar compras anuladas (Voided Purchases API) |
| Restauração | consultar compras ao abrir o app e entregar itens permanentes |
| Itens aleatórios | se houver qualquer item aleatório **comprado**, divulgar as chances antes da compra (não se aplica se MD1 = C ou B) |
| Política de Famílias | público-alvo declarado; se incluir crianças: só SDKs de anúncio autocertificados para Famílias, anúncios adequados e não personalizados, sem identificador de publicidade de crianças, anúncios distinguíveis do conteúdo e fecháveis |
| Anúncios | sem anúncio enganoso ou que imite o jogo; recompensado só por opção do usuário |
| Classificação | questionário IARC declarando compras no app, anúncios e (se houver) itens aleatórios |
| Segurança dos Dados | formulário com o que o SDK de anúncio, o billing e a conta coletam |
| Conta | se houver criação de conta: excluir dentro do app e por link na web (CONTA §7) |
| Assinaturas (F7) | termos claros, cancelamento fácil, avisos de renovação |
| Preço | degraus de preço em BRL; impostos no preço exibido; taxa de serviço (programa de 15% para o primeiro valor anual, conferir adesão e limite) |

### 14.2 App Store (só se houver versão iOS; BLOQUEIOS, Conta, pergunta 11)

| Tema | O que conferir |
| --- | --- |
| 3.1.1 | conteúdo digital só por compra no app; mecanismo de **restaurar compras** para itens permanentes; chances de itens aleatórios antes da compra |
| 3.1.2 | assinatura precisa de valor contínuo |
| Categoria Kids (1.3, 5.1.4) | se entrar: porta dos pais em compra e link externo; anúncios e análise de terceiros muito restritos |
| Pedir para comprar | transação adiada (Ask to Buy): tratar como pendente |
| 5.1.1 | login não pode ser exigido sem necessidade; exclusão de conta no app |
| 4.8 | login social exige oferecer um login com privacidade (CONTA §2) |
| Privacidade | rótulos de privacidade; sem rastreamento → sem pedido de ATT |
| Preço | degraus em BRL; programa de pequenas empresas (taxa reduzida, conferir) |
| Plugin | estado do suporte a StoreKit nos plugins do Godot 4.7 (conferir se há StoreKit 2) |

### 14.3 Brasil (para o advogado e o contador)

1. ECA Digital (Lei 15.211/2025): aplicação a este jogo; caixa de recompensa (inclusive grátis, MD1
   C); regras sobre publicidade, perfilamento, supervisão dos pais e compras; **vigência e
   regulamentação: conferir**.
2. CDC: oferta clara (art. 31), publicidade enganosa e abusiva (art. 37), direito de arrependimento
   (art. 49) em bem digital consumido na hora.
3. Resolução Conanda 163/2014 (publicidade dirigida à criança): se vale para loja dentro do jogo.
4. LGPD art. 14 (dados de criança) para o servidor de compras: o que guardar (token, id da
   transação, id da conta), por quanto tempo, base legal.
5. Tributação da receita das lojas e de anúncios (pessoa física, MEI ou empresa): **contador**.

---

## 15. Arquitetura proposta

### 15.1 Separação do motor de regras

Nada de monetização em `scripts/rules*.gd`, `scripts/level_loader.gd`, solucionador, gerador ou
validador de fases. A resolução nunca recebe perfil, inventário ou carteira (já é assim: `Rules`
recebe só fase, posicionamentos e Poder). A interface lê o inventário **só para desenhar** (qual
skin, qual efeito), com o mesmo resultado de jogo.

### 15.2 Módulos

| Módulo | Pasta / arquivo (proposta) | Puro? | Faz |
| --- | --- | --- | --- |
| Catálogo | `data/catalogo.json` + `scripts/shop/catalog.gd` | sim | itens (id, tipo, guardião, preço em gemas, id do produto na loja, arte, prévia); validado no `validate` (sem campo de jogo; Negrinho recusado nas duas grafias) |
| Inventário | `scripts/shop/inventory.gd` | sim | itens possuídos (conjunto, só cresce), item equipado por guardião; merge por união |
| Carteira | `scripts/shop/wallet.gd` | sim | gemas ganhas (derivadas das fontes, §15.4) + cópia das pagas vinda do servidor |
| Compras | `scripts/purchases/` (já existe a base) | não | `PurchaseProvider` ganha `products()`, `purchase(product_id)`, `restore()`, estados `concluida/pendente/cancelada/erro`; `FakePurchaseProvider` continua; `PlayBillingProvider` (F3a) |
| Anúncios | `scripts/ads/` (já existe a base) | não | `<rede>_ad_provider.gd` (F3a) |
| Recompensas | `scripts/progress/rewards.gd` | sim | presente do dia, gemas de capítulo/feito/álbum, limites por data |
| Passe | `data/temporadas/<id>.json` + `scripts/pass/season_pass.gd` | sim | XP, níveis, missões, recompensas, compra tardia |
| Histórico | servidor (gemas e compras) + `[loja] historico` local (últimas 50 compras, só exibição) | — | auditoria e tela `Minhas compras` |
| Sincronização | `scripts/cloud/` (P30c) | não | perfil (CONTA) + chamadas de compra |
| Energia | `scripts/progress/energy.gd` + campos `[energia]` no perfil | sim (tempo e data por parâmetro) | recarga, gasto por entrada no Infinito, anúncio falso (PROGRESSAO §19); do aparelho, fora do merge |

Todos os provedores seguem o padrão já testado: base que não faz nada, falso para testes e debug,
real injetado no `main.gd`. Sem rede, o real se comporta como a base (`is_available() = false`).

### 15.3 Fluxo F3a — item permanente em R$, sem servidor

1. A loja pede à `PurchaseProvider` os produtos e mostra **o preço que a loja devolve** (texto
   localizado); sem resposta, o item aparece sem botão (`Loja indisponível agora.`).
2. Porta dos pais → `purchase(product_id)`.
3. Estado `concluida`: confere a assinatura da compra no aparelho (chave pública do app), entrega
   (inventário), salva, **depois** confirma a compra na loja. Se o app fechar entre entregar e
   confirmar, a próxima abertura vê a compra de novo, nota que o item já existe e só confirma
   (idempotente pelo id do item).
4. `pendente`: `Compra aguardando aprovação.`; entrega quando a loja avisar.
5. Ao abrir o app e no botão `Restaurar compras` (Ajustes → Loja): consulta os itens permanentes e
   entrega o que faltar. Funciona sem conta, pela conta da loja do aparelho.
6. Estorno: o item fica (sem vantagem de jogo) **ou** é removido na próxima consulta, se a loja
   deixar de listá-lo (decidir na especificação; recomendo remover, é o comportamento esperado).

Fraude possível sem servidor: forjar a posse de um cosmético. Impacto: nenhum no jogo, perda pequena
de receita. Aceito na F3a.

### 15.4 Fluxo F3b — gemas, com servidor

Infra: o mesmo projeto Supabase da CONTA (Pro), **sem serviço pago novo**. Texto de tabelas para a
especificação (não executado):

- `compra` (`loja`, `id_transacao` **único**, `produto`, `user_id`, `estado`, `criado_em`);
- `gema_mov` (`user_id`, `tipo`: compra / ganho / gasto / estorno, `quantidade`, `ref` **único**);
- `item_dono` (`user_id`, `item_id`, `origem`; **único** por par);
- Edge Function `validar_compra`: recebe o token, consulta a API da loja, e numa transação grava
  `compra` + `gema_mov`. Token repetido → nada novo (o `único` impede crédito em dobro). Só depois
  da resposta o aparelho **consome** a compra na loja. App fechado no meio: a compra continua não
  consumida, a próxima abertura reenvia, o servidor responde "já creditado", o aparelho consome.
- Edge Function `comprar_item`: preço lido do **catálogo no servidor** (nunca do aparelho), confere
  saldo, grava `gema_mov` (gasto) + `item_dono` numa transação; item repetido → recusa sem debitar.
- Estornos: rotina agendada que consulta as compras anuladas (Google) e as notificações de
  reembolso (Apple), grava `estorno`. Saldo pode ficar negativo; itens ficam; nada se compra com
  gemas até voltar a ≥ 0. Evita Pub/Sub ou outro serviço pago (conferir se a consulta periódica
  basta).
- **Gemas pagas só com conta** (MD11): a conta é do adulto (CONTA §7.2), o que combina com "gema é
  dinheiro". Como todo item também tem preço direto em R$ (§5.2), quem não tem conta compra tudo
  sem gemas: nada fica bloqueado por falta de conta.
- **Gemas ganhas** (capítulo, feito, álbum, passe grátis): o perfil guarda o **conjunto de fontes**
  (`cap_mata`, `feito_ouro_saci`, `t01_n10`), e o saldo é calculado (soma das fontes − preços dos
  itens comprados com elas). Merge por união, sem livro e sem duplicação; cada fonte vale uma vez,
  então forjar o arquivo rende no máximo o total legítimo. Com conta, o servidor recebe as fontes e
  confere a lista permitida. Uma compra usa **uma carteira só** (ganhas se bastarem, senão pagas).
- Gemas **fora** do livro de saldos da CONTA §4.2 e fora do `settle`.

### 15.5 Rede e testes de varredura

Cada provedor real é uma **MUDANÇA DE REGRA** nos testes de varredura (P25, P27), liberando **um
arquivo**: `scripts/cloud/supabase_cloud_provider.gd` (P30c), `scripts/purchases/play_billing_provider.gd`
(F3a), `scripts/ads/<rede>_ad_provider.gd` (F3a). `telemetry.gd` continua sem rede para sempre (T8).
A permissão de internet no Android entra junto da primeira liberação.

### 15.6 Falha nunca bloqueia a campanha

Toda chamada de loja, anúncio ou servidor tem limite de tempo, roda fora da fase e cai em "não
disponível agora". A tela de jogo, o RESOLVER, as dicas do saldo, a Ajuda e o Desafio não esperam
rede. Teste: com todos os provedores na base (sem nada), o playtest `all` passa igual.

### 15.7 Telemetria

A telemetria do P27 é local, por fase, exportada à mão e **nunca** sobe (T8, DECISOES P30). Ela não
dá DAU, MAU nem retenção em produção. Recomendação (MD17): **manter a T8** e não colocar SDK de
análise: com público de acesso provável por crianças, é dado a mais, formulário a mais e risco a mais.
Em produção, os números vêm dos consoles das lojas, da rede de anúncios e do servidor de compras
(§12.5). Para o que só o aparelho sabe (loja aberta, item visto, compra iniciada e cancelada, nível
do passe, anúncio oferecido e visto), acrescentar **contadores locais** à telemetria do P27, usados só
nas rodadas de teste humano e no soft launch fechado, com exportação manual como hoje.

---

## 16. Roteiro

Nenhuma fase começa sem OK do Marco registrado em `docs/DECISOES.md` e no escopo do `CLAUDE.md`.

| Fase | O quê | Depende de | Pronto quando |
| --- | --- | --- | --- |
| **F0 — Portões** (não é monetização) | R2 do teste humano; APK de debug; soft launch fechado com D1/D7 medidos (metas do Plano de Melhorias); parecer jurídico (§14.3); decisões MD1–MD18 | PLANO_EVOLUCAO até R2 | D1 ≥ 25% e D7 ≥ 6% (faixa "ajustar" ou melhor do Plano de Melhorias); parecer escrito; decisões em DECISOES |
| **F1 — Estrutura** (só documentos) | PROGRESSAO §19 "Loja" (catálogo, carteira, inventário, porta dos pais, Apoiador, presente do dia); revisão da PROPOSTA_SORTEIO pelo MD1; C1 da Coleção (M1) já feita | F0, C1 | especificação revisada; casos de teste escritos; `revisor` APROVADO |
| **F2 — Loja e inventário sem rede** | `catalog.gd`, `inventory.gd`, `wallet.gd` (só ganhas), `rewards.gd`, tela Loja contra o `FakePurchaseProvider`, porta dos pais, ajustes dos pais, catálogo validado | F1, C3 (Poder fora do nível já no código) | `GATE: OK`; varredura sem rede igual; playtest com a loja; nenhum item com efeito de jogo |
| **F3a — Monetização básica sem servidor** | Play Billing (itens permanentes: Apoiador, Pacote Curupira), anúncio recompensado real, restaurar compras, política de privacidade, Segurança dos Dados, IARC | F2, parecer, APK | compras de teste (testadores de licença) entregam, restauram após reinstalar, tratam pendente e cancelada; anúncio de teste só dá recompensa com o evento de recompensa; limites por data testados |
| **F3b — Gemas** | servidor de compras (§15.4), pacotes, carteira paga, histórico, estornos | F3a, P30b + P30c | crédito em dobro impossível (teste com token repetido); consumo só depois do crédito; estorno debita; perfil sem gemas pagas no livro da CONTA |
| **F4 — Conteúdo premium** | vitrine de 12–14 itens (§4.2), Pacote Cuca quando ela existir | F2, P37 (golpe base), arte aprovada | ≥ 12 itens aprovados pelo Marco; cada efeito ≤ 0,6 s, desligável, sem esconder informação; FPS medido |
| **F5 — Passe** | trilhas, XP, missões semanais, compra tardia, fim de temporada | F4, 2 temporadas de conteúdo prontas | validador confere missões alcançáveis; simulação: quem faz 3 missões + 4 Desafios/semana termina em ≤ 8 semanas |
| **F6 — Avaliação** | 90 dias de dados; revisar preços, gemas grátis, XP, catálogo | F3a (e F4/F5 se abertos) | relatório com os indicadores da §12.5; decisões de ajuste registradas |
| **F7 — Assinatura** | só se as 4 condições do §11 valerem | F6 | decisão explícita do Marco |
| Energia (não é venda) | P42: só no Infinito, 1 por entrada, anúncio falso | nada (P25, P26 prontos) | `GATE: OK`; campanha, Treino e Desafio sem gasto testados |

---

## 17. Critérios de validação por fase

**Comuns a todas** (do F2 em diante): `GATE: OK`; `bash tools/godot.sh validate` sem mudança nas 70
fases; jogador sem gastar com 3★ em tudo e Poder 1 (PROGRESSAO §10); teste de fronteira (nenhum
`scripts/rules*.gd` referencia loja, carteira, inventário, passe, gacha, `Time` ou `randi`);
resolução idêntica com e sem itens comprados; `revisor` APROVADO; STATUS e CHANGELOG atualizados.

| Fase | Critérios próprios |
| --- | --- |
| F1 | cada regra com texto exato e casos de teste; energia só como na PROGRESSAO §19 (nunca comprada com gemas, R$ ou moedas); nenhum sorteio pago nem venda de ajuda; MD1 (opção C) refletido na PROPOSTA_SORTEIO |
| F2 | catálogo: id único, preço > 0, arte existente, prévia, **nenhum** campo de efeito de jogo, Negrinho recusado; inventário só cresce e junta por união (comutativo, idempotente); porta dos pais aparece antes de toda compra; `Loja: esconder` some com botão e preços; build sem provedor não mostra preço nenhum |
| F3a | (1) compra concluída entrega uma vez; (2) app fechado entre entregar e confirmar não duplica nem perde; (3) pendente não entrega; (4) cancelada não muda nada; (5) restaurar após reinstalar devolve tudo; (6) anúncio fechado antes do fim não dá nada; (7) limites por data (3 dicas / 2 moedas / 1 presente / 2 energias) com data que volta; (8) Apoiador dá as recompensas sem anúncio com os mesmos limites; (9) varredura de rede aceita só os arquivos liberados; (10) jogo inteiro jogável com rede desligada |
| F3b | token repetido → 1 crédito; consumo só depois do crédito; preço do servidor manda; item repetido não debita; estorno debita e trava compras com saldo negativo; gemas ganhas: cada fonte uma vez, merge por união; gemas fora do `settle` |
| F4 | cada item aprovado pelo Marco (vídeo); efeito ≤ 0,6 s em 1×, cortado em 2× e em "Pular"; com `Enfeites: desligado` some; teste de cinza e de 96 px na skin (ESTILO); FPS dentro do limite do PROPOSTA_IDLE §3 |
| F5 | 30 níveis × 100 XP; compra tardia entrega todos os níveis alcançados; fim de temporada entrega o não coletado; XP só das fontes da §9.2; nenhuma recompensa proibida (§9.3); missões alcançáveis; nada expira dentro da temporada |
| F6 | indicadores da §12.5 coletados por 90 dias; mudanças de preço registradas em DECISOES |
| F7 | as 4 condições do §11 documentadas com números |

---

## 18. Decisões para o Marco

| # | Decisão | Recomendação |
| --- | --- | --- |
| **MD1** | Sorteio × "sem sorteio para monetizar" (§0.1) | **Opção C: sorteio diário grátis**, 1 por data com o Desafio, guarda até 7, sem custo nenhum, só personagens de temporada, estilos e fragmentos; garantia no 50º; chance do destaque revista (4%). Se o advogado vetar, **opção B** (sem sorteio). A decisão do sorteio de 2026-12-09 continua registrada |
| **MD2** | Vender gemas | **Sim, só na F3b** (servidor + conta); nunca trocadas por moedas, nunca em sorteio, nunca por ajuda ou progresso |
| **MD3** | Pacotes e preços | 100 / 220 / 480 / 1.000 gemas por R$ 4,90 / 9,90 / 19,90 / 39,90; **sem** o de R$ 79,90; todo item também em R$ direto (§5.2) |
| **MD4** | Curupira e Cuca | vender como **pacote** (personagem + estilo exclusivo + voz): Curupira **R$ 4,90** ou 100 gemas (Marco, 2026-12-18; era R$ 9,90 ou 200 gemas, o código sempre teve R$ 4,90); Cuca **R$ 14,90** ou 300 gemas; texto sem "forte" (§3.3) |
| **MD5** | Caminho grátis para os pagos | **Curupira sim**: carta ★5 jogando o deixa seu (MUDANÇA DE REGRA na PROGRESSAO §15.2); Cuca só por compra no lançamento dela, rever em 6 meses |
| **MD6** | Energia | ~~Não implementar~~ → **Decidido (Marco, 2026-12-09): haverá energia.** Só no Infinito, 1 por entrada; campanha, Treino e Desafio sem energia; máx. 5, +1/30 min; anúncio falso +1, 2/data; nunca comprada (§7.3, PROGRESSAO §19) |
| **MD7** | Intersticiais e "remover anúncios" | **Nenhum intersticial nem banner, nunca.** No lugar de "sem anúncios", **Caramelo Apoiador** R$ 14,90 (recompensas sem assistir com os mesmos limites + garantia + bandana). Variante: sem a dica no Apoiador, se "dinheiro nunca compra ajuda" for absoluto |
| **MD8** | Anúncios recompensados | dica no painel `Sem dicas` (3/data, como hoje); +15 moedas depois de vitória com recompensa nova (2/data); dobrar o presente do dia (1/data); nunca depois de toda derrota, nunca automático |
| **MD9** | Passe | **Decidido (Marco, 2026-12-09): R$ 39,90** no lugar de R$ 14,90 (risco no §9.1), com **400 gemas** no premium (eram 150); o resto como recomendado: **F5**, 8 semanas, 30 níveis × 100 XP, 3 missões semanais que não expiram na temporada, compra tardia retroativa; premium sem fragmento, dica ou personagem |
| **MD10** | Assinatura | **Não no primeiro ano**; F7 só com as 4 condições do §11 |
| **MD11** | Gemas sem conta | **Gemas pagas só com conta** (do adulto); gemas ganhas funcionam sem conta (derivadas das fontes); todo item com preço direto em R$ para ninguém ficar bloqueado |
| **MD12** | Proteção dos pais | porta dos pais antes de toda compra em R$; ajustes `Loja` e `Anúncios com recompensa` |
| **MD13** | Consulta jurídica | **obrigatória antes da F3a** (perguntas da §0.3 e §14.3, além das da CONTA) |
| **MD14** | Portão de início | nada de F2 em diante antes da R2 e do soft launch com D1/D7 medidos; F4/F5 só com base de jogadores que pague a produção (§12.4) |
| **MD15** | Moedas por anúncio e no passe | **permitido** se o MD1 for C ou B; **proibido** se for A |
| **MD16** | Itens exclusivos do passe | **voltam à loja depois de 12 meses**, a preço normal |
| **MD17** | Telemetria | **manter a T8** (nada sobe); sem SDK de análise; contadores locais novos só para teste humano |
| **MD18** | Primeira vitrine | aprovar a lista da §4.2 (14 itens, ~60–80 créditos + efeitos por código) como alvo da F4; loja só abre com ≥ 12 aprovados |

**Aprovado em 2026-12-09** ("resto ok"), com as exceções MD6 e MD9; escolhas registradas em
`docs/DECISOES.md`. A F1 só é escrita quando o Marco der a ordem da F0/F1 (MD14); até lá, da
monetização, nada muda no jogo. A energia (P42) não é fase de monetização e entra na fila.

