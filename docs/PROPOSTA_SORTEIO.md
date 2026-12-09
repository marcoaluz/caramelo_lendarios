# Proposta: sorteio de personagens (destaque e garantia de 50)

2026-12-09 · `designer-regras` · **Proposta para decisão do Marco. Nada aqui foi implementado.**
`docs/RULES.md`, `docs/PROGRESSAO.md`, código, fases e testes não mudam até o Marco decidir as S1–S14 (§14).

Pedido do Marco (2026-12-09), junto com a aprovação da `docs/PROPOSTA_EVOLUCAO_COLECAO.md`:
"para conseguir as cartas é por sorteio e a cada 50 sorteios você pega o personagem em destaque e tem
percentual de chance de tirar o personagem, vai ter este sistema sim, personagens só consegue assim".

Base: RULES 3.2, 10; PROGRESSAO §1, §4, §5, §9, §13, §15; PROPOSTA_EVOLUCAO_COLECAO (C + B2, M1–M10);
PROPOSTA_CUCA; PLANO_EVOLUCAO §1.7, §1.8; Plano de Melhorias §3; DECISOES (D9, Cuca opção A).

---

## 1. Resumo

### 1.1 Recomendação em cinco linhas

1. O sorteio existe, como o Marco pediu: um **personagem em destaque** por temporada, **chance por
   sorteio** e **garantia no 50º**.
2. **Só com moedas ganhas jogando.** Nenhum caminho leva dinheiro real ou anúncio até um sorteio.
3. **O elenco da campanha não entra no sorteio.** Os 11 guardiões grátis continuam vindo do progresso,
   e o Curupira e a Cuca continuam sendo de compra direta. O sorteio fica com os personagens **novos de
   temporada** (ET, e depois Caipora, Boi-bumbá e os próximos), estilos de sorteio e fragmentos.
4. **O sorteio nunca decide fase, estrela nem ranking.** Um personagem sorteado é emprestado, igual
   para todos, em qualquer fase oficial em que apareça. Ter o personagem dá carta, estilo, voz e Treino.
5. **Chances, garantia e histórico ficam sempre à vista.** Há limite de 10 sorteios por dia e nenhuma
   pressão de tempo. Antes de publicar, é preciso parecer jurídico sobre o ECA Digital.

### 1.2 O que muda na proposta de evolução aprovada

| Item | Antes (proposta) | Com o sorteio |
| --- | --- | --- |
| M2 · gasto das moedas | dicas + estilos | dicas + estilos de loja + **sorteio** |
| M3 · tipo de carta | uma por guardião, sem pacote nem sorteio | uma por personagem, **com sorteio para os de temporada**; a repetida vira fragmentos; não existe troca |
| M8 · números | só jogo dá fragmento | o sorteio também dá fragmento, mas **★3–★5 continuam exigindo feito ganho jogando** (§7.3); a ferramenta calibra com o sorteio |
| M9 · quando | junto da Etapa 5 | o sorteio entra **depois da Coleção (C5)** e só com o 1º personagem de temporada pronto |
| §3 e §4.6 item 1 | "sem pacote, sorteio, carta repetida" | deixam de valer para o sorteio desta proposta. Continuam proibidos: baú diário com sorteio, energia, vidas e fragmento por rejogar fase |

M1, M4, M5, M6, M7 e M10 ficam como estão. M4 também vale para os personagens de sorteio: a ★ da
carta sobe jogando com ele emprestado.

---

## 2. O conflito principal: "personagens só se consegue assim" × "vencível sem gastar e sem sorte"

### 2.1 O fato

A garantia do jogo (RULES 10.1, 10.6; PROGRESSAO §10, §15.7) diz que **toda fase tem solução 3★ em
Poder 1 com a mão da fase, sem pagar e sem sorte**. As 70 fases usam Caramelo, Saci, Iara, Curupira,
Batatão, Boitatá, Cobra, Boto, Galafuz, Mula, Lobisomem e Mãe-de-Ouro. Se esses guardiões só pudessem
ser obtidos por sorteio, a campanha passaria a depender de sorte. **Isso não pode acontecer.**

Hoje o empréstimo já resolve o lado jogável: todo guardião da mão joga em Poder 1, seja do jogador ou
não. Então a pergunta real é outra: **o que o sorteio dá, se não pode dar acesso a fase?** A resposta é
**posse**: carta `Sua`, estilos, voz, Treino e Álbum. É exatamente a força de "presença e posse" da
proposta de evolução. Um personagem sorteado nunca pode dar solução.

### 2.2 O corte recomendado: três classes, e cada personagem fica em uma só

| Classe | Quem | Como vira `Sua` | Nas fases |
| --- | --- | --- | --- |
| **Progresso** (garantido) | Caramelo, Saci, Iara, Batatão, Boitatá, Cobra, Boto, Galafuz, Mula, Lobisomem, Mãe-de-Ouro | capítulo ou 10 fragmentos de jogo (PROGRESSAO §5, sem mudança) | mão da fase; emprestado enquanto não é seu |
| **Compra direta** | Curupira, Cuca | só por compra (hoje, `FakePurchaseProvider`) | emprestado em todas as fases dele (§15.3; Cuca opção A) |
| **Sorteio** | ET de Varginha (1º destaque), depois Caipora, Boi-bumbá e os próximos de temporada | **só por sorteio** | só em fases de temporada e Provas, sempre emprestado; nunca na campanha, no banco ou no Desafio |
| **Fora de tudo** | Negrinho do Pastoreio | nunca (D9) | não jogável até a consulta; nunca sorteio, prêmio ou venda |

Consequência para o "só se consegue assim": a frase vale **para os personagens de sorteio**, e não
para o elenco da campanha nem para os dois de compra direta. Esta é a minha recomendação (S1).

### 2.3 A alternativa literal (todos no sorteio) e o que ela custa

Daria para colocar os 10 de progresso também no sorteio, mantendo o empréstimo para jogar. Ninguém
ficaria impedido de jogar, mas:

1. **Vencer um capítulo deixa de dar o guardião.** A criança termina a Mata e o Batatão continua
   "emprestado". O jogo troca uma recompensa certa por uma loteria, e o sentimento de "conquistei" some.
2. **O progresso principal passa a depender de sorte**, o que vai contra o espírito do "sem sorte",
   mesmo que nenhuma fase trave.
3. **O banco de equipe (Etapa 5)** precisaria oferecer todos os guardiões a todos para não virar sorte
   (o que já é a regra). Com isso, a posse fica sem nenhum efeito no jogo, e o sorteio dos 10 vira só
   coleção. É muito sorteio para pouco significado.
4. Os pools ficam grandes, as repetidas aumentam e a garantia demora mais.

**Não recomendo.** O ganho ("só assim" literal) é menor que a perda (o capítulo deixa de premiar).

### 2.4 Usar o personagem sorteado sem dar vantagem

Ter o personagem libera:
- a carta `Sua` com a moldura do sorteio;
- um estilo e uma voz do próprio personagem;
- uso livre no **Treino** (modo sem estrela e sem ranking, PLANO D4).

O personagem **nunca** recebe Poder, fase exclusiva, lugar no banco, prova que só o dono joga ou estrela
de fase. Fases de temporada e Provas com ele abrem para todos, com ele emprestado (como o Curupira).

---

## 3. Curupira, Cuca e os outros (pontos b e e)

| Personagem | Recomendação | Por quê |
| --- | --- | --- |
| **Curupira** | continua de **compra direta** (R$ 4,90 de teste, `FakePurchaseProvider`), emprestado nas 7 fases dele; **nunca no sorteio** | já está decidido e testado. Preço fixo e conhecido é o modelo mais honesto e o de menor risco legal |
| **Cuca** | **compra direta**, como já decidido ("paga forte", opção A), emprestada nas fases; **nunca no sorteio** | um personagem que se pode comprar **ou** tentar a sorte cria a pressão "gasto moeda ou pago?". Um caminho só é mais fácil de ler |
| **ET de Varginha** | **1º destaque do sorteio** | regra pronta (RULES 4.13), raridade Mítico, já é "de temporada" e não está em nenhuma fase da campanha. Antes, o BLOQUEIOS P22 (mão de 4 com ET passa de 5 s) precisa estar resolvido para as fases de temporada dele |
| **Caipora** | sorteio, mas só depois de ter regra própria | risco de virar um "Curupira grátis" ao lado do pago (PLANO §1.8). A habilidade dela não pode ser pegada nem caminho |
| **Boi-bumbá** | sorteio, mas só depois de ter regra própria | não pode empurrar: empurrar é do Caramelo (R4, D8) |
| **Negrinho do Pastoreio** | **nunca** no sorteio, nunca pago, nunca prêmio (D9). O validador recusa o id em qualquer arquivo de sorteio | decisão anterior; monetizar a figura é inaceitável |

O Marco precisa saber disto com franqueza: se o pedido for **"personagens só por sorteio, inclusive
Curupira e Cuca"**, os dois deixam de ser vendidos. Como o sorteio só aceita moeda do jogo (§12), os
personagens deixam de gerar receita, e ela fica com o passe, as dicas e o "remover anúncios" do Plano de
Melhorias. Além disso, o passe de temporada do Plano de Melhorias prevê "o guardião da temporada" numa
trilha fixa, o que também contradiz o "só assim" (S13).

---

## 4. Moeda, custo e limite

| Constante | Valor proposto | Observação |
| --- | --- | --- |
| Moeda | **as moedas do jogo** (as mesmas de hoje) | sem moeda nova (proposta §4.6 item 8) |
| `DRAW_COST` | **20 moedas** | sem desconto em lote |
| `DRAW_BATCH` | 1 ou 10 (`Sortear 10` = 200) | o lote de 10 é só atalho e não tem bônus |
| `DRAWS_PER_DAY` | **10** | conta pela data do aparelho, como `ADS_PER_DAY` |
| Abertura | depois de vencer a última fase do Cap. 1 | quem joga aprende o quebra-cabeça antes do sorteio |

**Regra permanente que torna o resto possível:** moedas **nunca** são vendidas, nunca são dadas por
anúncio e nunca vêm de nada pago (passe, pacote, compra de guardião). Se essa regra cair um dia, o
sorteio vira caixa de recompensa paga (§12).

Calibração (a ferramenta do C4 confirma): no lançamento, a campanha dá cerca de 1.500 moedas (caps.
0–2), o bloco do Infinito dá 1.500 e o Desafio dá até 30 por dia. A meta é que **quem faz o Desafio todo
dia com média de 2★ chegue à garantia (50 × 20 = 1.000) dentro de uma temporada de 8 semanas, sem
campanha** (56 × 20 = 1.120). Se as dicas e os estilos disputarem demais essas moedas, quem ajusta é o
custo, não a chance.

---

## 5. Chances e garantia (exatas)

### 5.1 Faixas, sempre nesta ordem

As chances ficam em **pontos-base** (inteiros, soma = 10.000), sem número quebrado.

| # | Faixa | Chance | Conteúdo | Tela mostra |
| --- | --- | --- | --- | --- |
| 1 | **Destaque** | 200 (2%) | o personagem em destaque da temporada | `Destaque: 2%` |
| 2 | **Personagem** | 300 (3%) | um personagem de sorteio de temporada anterior | `Outro personagem: 3%` |
| 3 | **Estilo** | 2.000 (20%) | um estilo de sorteio (cor ou rastro do golpe; só visual) | `Estilo: 20%` |
| 4 | **Fragmentos** | 7.500 (75%) | 2 fragmentos (§7.2) | `Fragmentos: 75%` |

- Na **1ª temporada** a faixa 2 não existe (não há personagem anterior). Os 300 pontos vão para a faixa
  3, que fica com 2.300, e isso **fica escrito no arquivo** da temporada (§8), nunca é calculado pelo
  jogo.
- Dentro de uma faixa, todos os itens têm a mesma chance. A tela de chances mostra cada item com o
  percentual dele (ex.: 20% ÷ 8 estilos = `2,5% cada`).
- **Não existe "50/50"**: quando sai o destaque, é sempre o destaque, e a garantia nunca entrega outro
  personagem.

### 5.2 Garantia (piedade)

- `GUARANTEE = 50`. O perfil guarda `desde_destaque` (0–49), que é quantos sorteios foram feitos desde
  o último destaque.
- Se `desde_destaque == 49`, o sorteio atual **é o destaque**, sem consultar a chance.
- Sair o destaque (por chance ou por garantia) → `desde_destaque = 0`. Qualquer outro resultado → `+1`.
- **O contador passa para a próxima temporada.** Quem fez 45 sorteios com o ET precisa de no máximo 5
  para o destaque seguinte. Isso tira o "gaste antes que acabe".
- Leitura escolhida para "a cada 50 sorteios": **no máximo 50 entre um destaque e o próximo** (o
  contador zera quando o destaque sai antes). A outra leitura, "o 50º, o 100º... sempre", também é
  simples, mas dá destaque repetido logo depois de um sorteio de sorte (S6).

### 5.3 O que a chance significa de verdade (para a tela "Chances e regras")

| Chance do destaque | Sai antes do 50º | Média com a garantia | Custo médio (20/sorteio) |
| --- | --- | --- | --- |
| 1% | 39% | 1 a cada 39,5 | 790 |
| **2% (proposta)** | **63%** | **1 a cada 31,8** | **636** |
| 3% | 78% | 1 a cada 26,1 | 522 |
| 5% | 92% | 1 a cada 18,5 | 370 |

A tela mostra a frase: `Com a garantia, o destaque sai em média 1 vez a cada 32 sorteios, e nunca
depois do 50º.`

---

## 6. Um sorteio, passo a passo (determinístico)

### 6.1 Onde fica o código

- **Nunca em `scripts/rules*.gd`.** A resolução da fase não lê nada do sorteio, e o sorteio não lê nada
  da resolução.
- Duas partes:
  - `scripts/gacha/gacha.gd` (pura): recebe o perfil, a temporada e uma **fonte de números**, e devolve
    o resultado. Não usa `Time` nem `randi`.
  - `scripts/gacha/roll_source.gd`:
    - `SeededRollSource`: um `RandomNumberGenerator` **novo por sorteio**, com
      `seed = _fnv("sorteio:<semente>:<total>")`, no mesmo padrão do Infinito.
    - `FakeRollSource`: devolve uma lista fixa de números e serve aos testes.
- `semente` do perfil: criada **uma vez**, na primeira abertura da tela, por um `seed_provider`
  injetado (no jogo, a partir do relógio; nos testes, um número fixo). Fica gravada e nunca muda.
- Efeito disso: o mesmo perfil com o mesmo `total` dá sempre o mesmo resultado. **Restaurar um backup
  do perfil não sorteia de novo**: a semente e o contador voltam juntos, e o resultado é o mesmo. Esse
  efeito é desejado.

### 6.2 `draw(n)`: ordem das checagens (tudo ou nada) e textos exatos

1. Cap. 1 não vencido → `O sorteio abre depois do Capítulo 1.`
2. Nenhuma temporada ativa (§8) → `Sem temporada agora.`
3. `hoje_n + n > 10` → `Hoje restam R sorteios.` (com `R = 0`: `Hoje não tem mais sorteio. Volte
   amanhã.`)
4. `moedas < n × 20` → `Faltam X moedas.` (com `X = 1`: `Falta 1 moeda.`)
5. `semente == 0` → pede ao `seed_provider` e grava.
6. Faz os `n` sorteios **em sequência** (cada um vê o contador atualizado pelo anterior), desconta as
   moedas, soma `hoje_n`, salva e devolve a lista.

Erro em 1–4: nada muda. Nunca se faz um lote pela metade.

### 6.3 Um sorteio

1. `t = total`. `rng = SeededRollSource(semente, t)`.
2. Se `desde_destaque == 49` → faixa 1 (não lê `rng`).
3. Senão `r = rng.randi_range(0, 9999)`. A faixa é a primeira cuja soma acumulada (ordem §5.1) passa de
   `r`. Com a tabela proposta: `0–199` destaque, `200–499` personagem, `500–2499` estilo, `2500–9999`
   fragmentos.
4. Item: na faixa 1 é o destaque. Nas faixas 2 e 3, `rng.randi_range(0, k − 1)` sobre a lista **em
   ordem alfabética de id**. Na faixa 4, a regra §7.2, sem sorte.
5. Repetida? Converte (§7.1).
6. Atualiza: `total += 1`, `desde_destaque` (§5.2) e `historico` (§9).

---

## 7. Repetidas e fragmentos (casando com o modelo C)

### 7.1 Repetida

| Saiu | Já é seu? | Resultado | Texto |
| --- | --- | --- | --- |
| personagem (faixa 1 ou 2) | não | vira `Sua` (`unlocked = true`) | `O ET de Varginha agora é seu!` |
| personagem | sim | **+10 fragmentos** dele | `Repetido: +10 fragmentos do ET de Varginha.` |
| estilo | não | entra em `itens` | `Estilo novo: <nome>.` |
| estilo | sim | **+3 fragmentos** do guardião do estilo | `Repetido: +3 fragmentos do Saci.` |

### 7.2 Faixa de fragmentos

São **2 fragmentos** para o **seu** guardião (carta `Sua`) com **menos fragmentos**. Em empate, vale a
ordem fixa (`GUARDIAN_ORDER`, com os de sorteio no fim, em ordem de entrada). Guardião emprestado
(bloqueado, pago não comprado ou de sorteio ainda não seu) **nunca** recebe. Como o Caramelo é sempre
seu, a lista nunca fica vazia.

### 7.3 Por que isso não vira "comprar estrela de carta"

- Fragmento de sorteio **nunca desbloqueia** guardião (só vai para quem já é seu).
- As ★ da carta (proposta §4.3) pedem fragmentos **e** feitos: ★3 pede bronze, ★4 pede prata e ★5 pede
  ouro. **Feito só se ganha jogando.** O sorteio acelera no máximo até a ★2 (moldura de prata e pose);
  daí para cima, quem decide é o jogo.
- As ★ da carta nunca entram na resolução.

---

## 8. Temporada (arquivo de dados)

`data/sorteio/<id>.json`, um por temporada:

```json
{
  "id": "t01_et",
  "nome": "Temporada do ET",
  "inicio": "2027-03-01",
  "fim": "2027-04-25",
  "destaque": "et_varginha",
  "faixas": {"destaque": 200, "personagem": 0, "estilo": 2300, "fragmentos": 7500},
  "personagens": [],
  "estilos": ["caramelo_rastro_estrela", "iara_onda_lilas", "saci_redemoinho_azul"]
}
```

- **Temporada ativa**: a de maior `inicio` que seja ≤ a data de hoje. A última continua valendo até
  entrar a próxima, então sempre existe uma depois da primeira. A data vem da interface, nunca de
  `gacha.gd`.
- **Nada some**: quando a temporada acaba, o destaque entra em `personagens` de todas as seguintes.
  Não existe "última chance".
- Mudar a data do aparelho só troca a temporada e o limite do dia. Com moeda grátis, isso não é fraude
  que importe, e fica aceito.

---

## 9. Perfil

Seção nova `[sorteio]`. A versão é a próxima livre: **v5 se sair junto da Coleção** (que já usa a v5);
senão, v6. A migração é silenciosa e a seção ausente fica com os padrões.

| Campo | Tipo e faixa | Padrão | Ao carregar |
| --- | --- | --- | --- |
| `semente` | int, 0 ou 1–2.147.483.647 | 0 (ainda não criada) | tipo errado ou fora da faixa → 0 |
| `total` | int ≥ 0 | 0 | negativo → 0 |
| `desde_destaque` | int 0–49 | 0 | satura em 0–49 |
| `hoje_data` | `"AAAA-MM-DD"` | `""` | inválida → `""` (e `hoje_n` → 0) |
| `hoje_n` | int 0–10 | 0 | satura |
| `itens` | Array de ids de estilo, ordenado, sem repetir | `[]` | id desconhecido é descartado |
| `historico` | Array dos últimos 50 `{n, temporada, item, repetida}` | `[]` | corta em 50 (mantém os mais novos) |

Personagem de sorteio que é seu = `[guardioes] <gid> desbloqueado=true`, o mesmo campo de sempre.

---

## 10. Tela e animação (por código, curta, com pular)

**Início:** botão `Sorteio`, sem selo, sem brilho piscando e sem número vermelho.

**Tela Sorteio:**
- retrato do destaque, `Temporada do ET · até 25/04`;
- `Destaque garantido em N sorteios` (sempre visível);
- `Sortear 1 · 20 moedas`, `Sortear 10 · 200 moedas` e o saldo;
- `Chances e regras`: abre a tabela completa (faixas, cada item com o percentual dele, a frase da §5.3,
  o que vira repetida e o limite diário);
- `Histórico`: os últimos 50.

**Animação (tween, sem arte gerada):** o Caramelo cava um montinho de terra (0,5 s), a carta pula e gira
(0,4 s) e mostra a frente. O total de 1 sorteio é **≤ 1,2 s**. Destaque ou personagem ganham mais
0,6 s de festa (vaga-lumes, folhas) **depois** de aparecer. No lote de 10, as cartas saem uma a uma em
grade 2 × 5 (0,1 s cada), em **≤ 2,5 s** no total.

- `Pular`, ou tocar em qualquer lugar, mostra o resultado final na hora.
- **Sem suspense falso:** nenhum brilho, cor ou som antecipa a raridade antes de a carta virar, e não
  existe efeito de "quase".
- Com `Enfeites: desligado`, a animação não aparece: só o resultado.
- Som curto da ElevenLabs. O mesmo som toca para qualquer faixa até a carta virar.

---

## 11. Pay-to-win: o que o sorteio nunca dá (ponto d)

O sorteio nunca dá: Poder; Ajuda; solução; dica; fase; Prova exclusiva; ★ de fase; ★3 ou mais de carta;
feito; lugar no banco; personagem na mão do Desafio ou do Infinito; vantagem em ranking (se um dia
existir); moedas.

Teste de fronteira: **a resolução de qualquer fase é idêntica com e sem o personagem sorteado no
perfil** (`rules*.gd` não recebe o perfil).

---

## 12. Regulamentação e menores (ponto c)

### 12.1 O que é fato conhecido (até meados de 2026; conferir o texto atual)

1. **ECA Digital (Lei nº 15.211/2025)**, sancionada em setembro de 2025: veda **caixas de recompensa
   (loot boxes)** em jogos eletrônicos **direcionados a crianças e adolescentes ou de acesso provável
   por eles**. Um jogo de folclore com um cachorro caramelo e arte acolhedora é, na prática, de acesso
   provável por crianças. Uma tela de idade dificilmente muda isso. A data exata de vigência e o órgão
   que fiscaliza precisam ser conferidos.
2. **Apple (diretriz 3.1.1) e Google Play (política de pagamentos)** exigem mostrar as chances de itens
   aleatórios **antes da compra**.
3. O questionário de classificação etária das lojas (IARC) pergunta sobre compra de itens aleatórios, e
   isso aparece na ficha do jogo.

### 12.2 O que precisa de consulta jurídica (antes de publicar, mesmo só com moeda do jogo)

- Se um sorteio **só com moeda ganha jogando**, sem venda e sem anúncio, cai na definição de caixa de
  recompensa da lei.
- Se **vender qualquer outra coisa** no jogo (Curupira, Cuca, passe, remover anúncios) "contamina" o
  sorteio por via indireta.
- Se o anúncio com recompensa (hoje só dá dica) pode ficar perto do sorteio.
- Os demais deveres do ECA Digital para o app inteiro (supervisão dos pais, dados, publicidade), além
  do sorteio.
- A classificação indicativa no Brasil e as regras de outros países, se o jogo sair do Brasil (há
  países que tratam loot box paga como jogo de azar).

### 12.3 Recomendação

**Lançar o sorteio só com moeda do jogo** e **nunca com dinheiro real neste jogo** enquanto o público
incluir menores, ou seja, na prática nunca. Também: parecer jurídico antes da publicação; divulgar as
chances mesmo sem obrigação; e as defesas abaixo.

### 12.4 Defesas para menores (todas entram na especificação)

- moeda só ganha jogando, com a regra permanente da §4;
- 10 sorteios por dia;
- abre só depois do Cap. 1;
- sem notificação, contagem regressiva, "oferta", "só hoje" ou tela de sorteio que abre sozinha;
- sem suspense falso nem "quase" (§10);
- chances, garantia e histórico sempre à vista;
- nada some de uma temporada para a outra, e o contador passa adiante;
- ajuste `Sorteio: ligado/desligado` em Ajustes, para os pais esconderem o botão (S12);
- telemetria local (P27) conta só o número de sorteios, sem dado pessoal e sem sair do aparelho.

---

## 13. O que o validador e as ferramentas garantem (ponto f)

1. **Elenco garantido:** toda mão de fase da campanha, do Infinito e do Desafio usa só guardiões de
   **progresso** ou de **compra direta**. Nenhum gid de sorteio aparece nelas. As regras 10.1 e 10.6
   continuam iguais, e o jogador sem gastar continua com 3★ em tudo, em Poder 1.
2. **Arquivo de temporada válido:** faixas somam 10.000; faixa com chance > 0 tem itens (a de
   fragmentos não precisa de lista); `destaque` e `personagens` são da classe sorteio; estilos existem;
   **recusa `negrinho_pastoreio`** (e a grafia `negrinho_pastoreiro`), os pagos e os de progresso;
   `inicio` < `fim`; ids únicos; nenhuma temporada tira um personagem de uma anterior.
3. **Fases de temporada e Provas** com personagem de sorteio: vencíveis em Poder 1 com ele
   emprestado, e os feitos dele alcançáveis nelas.
4. **Ferramenta de sorteio** (`tools/`, fora do gate se for lenta): 100.000 sorteios com sementes fixas
   → frequência de cada faixa dentro de ±0,3 ponto percentual; maior intervalo entre destaques = 50;
   média entre 31 e 33. Simulação de economia: o jogador do Desafio diário chega à garantia numa
   temporada (§4).
5. **Fronteira de determinismo:** `rules*.gd` não importa `gacha/`. O revisor confere isso com `Grep`.

---

## 14. Decisões do Marco

| # | Decisão | Recomendação |
| --- | --- | --- |
| S1 | Quem entra no sorteio | **Só os personagens novos de temporada.** Os 11 da campanha continuam por progresso, e "só por sorteio" vale para os de temporada (§2.2) |
| S2 | Curupira e Cuca | **Compra direta**, fora do sorteio. Se entrarem no sorteio, deixam de ser vendidos |
| S3 | Moeda do sorteio | **Moedas do jogo**, com a regra permanente: moeda nunca vendida, nunca por anúncio, nunca vinda de nada pago |
| S4 | Custo | **20 moedas**; `Sortear 10` = 200, sem desconto |
| S5 | Chances | **Destaque 2%, outro personagem 3%, estilo 20%, fragmentos 75%**, em pontos-base e no arquivo da temporada |
| S6 | Garantia de 50 | **No máximo 50 entre destaques** (zera quando sai), passa para a próxima temporada, sem 50/50 |
| S7 | Repetida | personagem **+10 fragmentos**; estilo **+3** do guardião dele; faixa comum **+2** para o seu guardião com menos; fragmento de sorteio nunca desbloqueia; ★3+ exige feito |
| S8 | Temporada | **8 semanas**, 1 destaque; quem sai continua no sorteio como "outro personagem"; nada some |
| S9 | Limite e abertura | **10 por dia**; abre depois do Cap. 1 |
| S10 | Dinheiro real no sorteio | **Não**, neste jogo; qualquer mudança só depois de parecer jurídico |
| S11 | Quando e quem estreia | depois da Coleção (C5), com o **ET** de 1º destaque, depois do BLOQUEIOS P22 e das fases de temporada dele |
| S12 | Controle dos pais | ajuste `Sorteio: ligado/desligado` (sem senha no lançamento) |
| S13 | Passe de temporada do Plano de Melhorias | **Não dá personagem nem moedas**; só visuais fixos. Se desse, contradiria o "só assim" e "contaminaria" a moeda |
| S14 | Consulta jurídica | **Sim**, antes de publicar, mesmo só com moeda do jogo (§12.2) |

---

## 15. Casos de teste

O sorteio não toca no tabuleiro, então os casos não têm mapa. "Fonte fixa" = `FakeRollSource` com os
números listados, na ordem em que são lidos. Tabela padrão: a da §5.1. Temporada `t01_et` (sem faixa 2,
estilo 2.300) quando indicado.

1. **Faixas nos limites** (tabela padrão, `desde_destaque` = 0): r = 199 → destaque; 200 → personagem;
   499 → personagem; 500 → estilo; 2499 → estilo; 2500 → fragmentos; 9999 → fragmentos.
2. **1ª temporada** (`t01_et`): r = 200 → estilo (a faixa 2 não existe). Arquivo com
   `"personagem": 300` e `personagens: []` → o validador recusa.
3. **Garantia sem chance:** `desde_destaque` = 49 → destaque; a fonte fixa registra **0 leituras**;
   depois, `desde_destaque` = 0.
4. **Garantia no 50º:** perfil novo, fonte sempre 9999 → os sorteios 1–49 dão fragmentos e o 50º dá o
   destaque; em 100 sorteios, o destaque sai no 50º e no 100º; `total` = 100.
5. **Sorte cedo zera:** `desde_destaque` = 10, r = 150 → destaque, contador 0. Com a fonte em 9999, o
   próximo destaque garantido é o 50º depois desse.
6. **Destaque repetido pela garantia:** ET já seu, `desde_destaque` = 49 → `Repetido: +10 fragmentos do
   ET de Varginha.`; `unlocked` não muda; contador 0. A garantia nunca troca o destaque por outro item.
7. **Estilo repetido:** `saci_redemoinho_azul` já em `itens`; r = 600 e o índice cai nele → +3
   fragmentos do Saci; `itens` não muda.
8. **Fragmentos comuns:** seus = Caramelo (12), Saci (5), Iara (5); Batatão bloqueado com 0 → +2 para
   o **Saci** (empate com a Iara, e o Saci vem antes na ordem fixa); o Batatão nunca recebe. Curupira não
   comprado com 0 → também não recebe.
9. **Tudo ou nada:** 199 moedas e `Sortear 10` → `Falta 1 moeda.`, e nada muda (nenhum sorteio
   parcial). 180 moedas → `Faltam 20 moedas.` Com `hoje_n` = 6 e `Sortear 10` → `Hoje restam 4 sorteios.`, e nada muda. Com
   `hoje_n` = 10 → `Hoje não tem mais sorteio. Volte amanhã.`
10. **Virada do dia:** `hoje_data` = `2027-03-01`, `hoje_n` = 10; sorteio em `2027-03-02` → permitido,
    e `hoje_n` vai para 1.
11. **Semente injetada:** perfil com `semente` = 0 e `seed_provider` fixo em 12345 → depois do 1º
    sorteio, `semente` = 12345; a 2ª chamada não consulta o provedor.
12. **Determinismo (golden):** semente 12345, perfil novo, temporada `t01_et`, 200 sorteios → a mesma
    lista em duas execuções. Salvar no 100º, carregar e continuar → a mesma lista de 200. Os 20
    primeiros viram golden e só mudam com registro em DECISOES.
13. **Backup não sorteia de novo:** gravar o perfil, sortear 1 (resultado A), restaurar o arquivo e
    sortear 1 → de novo A.
14. **Garantia atravessa temporada:** `desde_destaque` = 45 no fim de `t01_et`; ativa `t02_caipora` →
    com a fonte em 9999, o 5º sorteio dá a **Caipora**.
15. **Perfil, migração e saturação:** seção ausente → os padrões da §9; `desde_destaque` = 77 → 49;
    `total` = −3 → 0; `historico` com 60 entradas → as 50 mais novas; estilo com id desconhecido
    descartado.
16. **Distribuição (ferramenta):** 100.000 sorteios sem garantia → faixas com 2/3/20/75% ± 0,3 pp; com
    garantia → intervalo máximo 50 e média entre 31 e 33.
17. **Negrinho e pagos:** arquivo de temporada com `negrinho_pastoreio` (ou `negrinho_pastoreiro`) em
    qualquer lista → o validador recusa; com `curupira`, `cuca` ou `saci` como destaque → recusa.
18. **Sem pay-to-win:** sandbox do ET, mesmo posicionamento, perfil com ET `Sua` e perfil sem ET →
    eventos e estrelas idênticos. Mão do Desafio e do Infinito nunca contém gid de sorteio. O banco
    nunca oferece gid de sorteio.
19. **Fronteira:** nenhum arquivo `scripts/rules*.gd` referencia `gacha`, `Time` ou `randi` (teste
    estático, como os de hoje).
