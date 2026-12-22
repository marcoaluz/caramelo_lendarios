# Ficha dos chefes: Rei do Desmate, Draga Monstra e Eco do Saci

2026-12-22 · `designer-regras` (Opus) · **Só papel. Nada aqui é regra.**

`docs/RULES.md` (v1.14.1), `scripts/rules*.gd`, `data/levels/`, Poder, economia, preços, goldens e
hash continuam como estão. Esta ficha **não** inicia o P40 e **não** concede OK-E6 nem OK-E7. O P40
continua esperando a R2 e o OK-E6 (DECISOES 2026-12-21, item 4). Sem arte gerada e sem crédito
gasto. A Arena continua não aprovada e não aparece aqui.

Bases: PROPOSTA_CHEFES_E_MODO §C3–C4 (o Rei com a couraça que quebra, D6; a Draga com o rio que
limpa), ESTUDO_EVOLUCAO §5 (o Eco do Saci), CHEFES.md (P21, formato dos casos), RULES v1.14.1,
PROGRESSAO §4, §15, §21.5 e §22, e os planos `docs/capitulos/cap1.md` e `cap2.md`.

**Aviso sobre os exemplos.** Todos os casos e fases abaixo foram conferidos **à mão**, um evento de
cada vez, mas nenhum passou pelo solucionador. Contagem de soluções, `par` real e margem só existem
depois do P40 (§5).

---

## 0. Resumo em 8 linhas

1. São 3 lutas, uma regra nova cada: **Rei do Desmate** ("só sente golpe depois de bater em alguma
   coisa"), **Draga Monstra** ("ferida, o rio dela fica limpo") e **Eco do Saci** ("só sente golpe
   de guardião posto na diagonal dele").
2. Cada luta ensina uma coisa: o Rei, o **empurrão** do Caramelo; a Draga, a **ordem de ação**
   (fere primeiro, afoga depois); o Eco, **onde** pôr cada guardião.
3. Lugar: o Rei fica num nó depois da `c1-20`, a Draga depois da `c2-20` e o Eco na **Revanche** da
   Mata. Nenhum dos três tranca portal, capítulo, Infinito ou desbloqueio.
4. Recompensa própria: só a **Carta de Chefe** na Galeria (coleção, sem Poder). Nenhum guardião é
   dado e nenhum número de economia é novo.
5. Toda luta vence em Poder 1 com 3★. O Poder 2 nunca é exigido e não quebra a couraça nem a
   diagonal.
6. Risco no solucionador: Rei **baixo**, Draga **médio** (rio que volta a ficar limpo) e Eco
   **médio** (desliga otimizações que supõem "a ação não depende da casa exata do guardião").
7. Arte estimada (não gerar agora): cerca de 18 a 24 créditos para os três, sem animação gerada.
8. Ficam 14 perguntas para o Marco (§7). As mais importantes são os atos, a Revanche e o
   Garimpeiro no rio limpo.

---

## 1. A história que liga as três lutas

O dono de tudo é o **Doutor Grileirão** (PROPOSTA §C4.5). Aqui ele só aparece no cartão de
entrada: não é chefe desta ficha. As máquinas dele são os dois chefes humanos, e com a sujeira
delas ele molda uma **cópia** de um guardião. A cópia nunca é o guardião de verdade (ESTUDO §5.1).

| Momento | Onde | O que acontece | Fala do cartão de entrada (≤ 70) |
| --- | --- | --- | --- |
| 1 | Mata, depois da `c1-20` | O Rei do Desmate (o trator-chefe da madeireira) invade a serraria. Ferido, remenda a lata e volta na clareira. Derrotado, foge rio abaixo | `Essa mata inteira vai virar tábua!` |
| 2 | Rio, depois da `c2-20` | A Draga Monstra suja o remanso para garimpar. Cada golpe nela devolve a água limpa | `Quanto mais lama, mais ouro!` |
| 3 | Revanche da Mata | O Grileirão junta a fumaça do Rei e a lama da Draga e molda o **Eco do Saci**. O Saci de verdade ajuda a desfazê-lo | `Fiz um Saci só meu, de fumaça e lama!` |

Ao vencer o Eco, a tela mostra `Desfeito!` (nunca "Derrotado!"): o cinza descasca em fumaça, o
Saci de verdade aparece por 0,6 s, acena e some (ESTUDO §5.4, por tween). A mensagem do jogo fica
inteira: quem estraga a mata é a ganância humana, e os guardiões nunca viram vilões.

---

## 2. Regras comuns às três lutas (texto no formato da RULES)

Seria a futura RULES **5.4** se o Marco aprovar no OK-E6. Junta a PROPOSTA §C3 com as decisões
aceitas em 2026-12-21.

**5.4 Chefes: regras comuns**
1. **Chefe é um invasor terrestre** (não voa), ocupa **uma casa** e conta para a vitória como
   qualquer invasor. Todo guardião que acerta invasor terrestre também acerta o chefe, com as
   exceções da regra de cada chefe. O Boto pode escolhê-lo como alvo, e a Mãe-de-Ouro olha a vida
   dele.
2. **Vida 4**, salvo quando o campo `hp` da fase diz outra coisa (item 6).
3. **No máximo um chefe por fase.** Com dois, o carregador recusa a fase com
   `só pode haver um chefe por fase.`. Capangas (invasores comuns) podem vir junto.
4. **Chefe nunca vira sapo**: a Cuca (4.14) o ignora e procura o próximo candidato. Hoje isso só
   vale no sandbox, porque a Cuca não está na campanha.
5. **Poder e estrelas**: as seções 7 e 10 valem **sem exceção**. Toda fase de chefe tem solução
   em Poder 1 com `par` guardiões e respeita as regras 10.2 a 10.5. Nenhum chefe exige Poder > 1.
6. **Atos** (opcional por luta; PROPOSTA §C3.5):
   1. Uma luta é uma lista de 2 ou 3 atos, e **cada ato é uma fase JSON completa** (mapa,
      invasores, mão, `par`) que passa sozinha pelas regras 10.1 a 10.5. Nada passa de um ato para
      o outro: nem vida, nem couraça, nem sujeira, nem pegada, nem fogo.
   2. Campos novos e opcionais no invasor chefe: `hp`, a vida inicial (ausente = a da tabela; de 1
      até a vida da tabela), e `flee_at`, o ponto de fuga (ausente = não foge; quando existe,
      `1 ≤ flee_at < hp`). O carregador recusa valor fora disso com
      `vida ou fuga do chefe fora da faixa.`.
   3. **Fuga**: logo depois de **qualquer** dano que deixe o chefe com `0 < vida ≤ flee_at`, sai
      o evento `flee`, e o chefe sai do tabuleiro e libera a casa, como um derrotado. Com
      `vida ≤ 0` sai `defeat`, e não `flee`. Fuga não é derrota: não gera `defeat` nem `gold`.
      Quem foge no meio de um movimento para na hora. A vitória continua sendo "nenhum invasor
      vivo" (3.1.3 não muda), e o chefe que fugiu conta como fora.
   4. Perdeu um ato: repete só aquele ato. As estrelas da luta são **as menores** entre os atos.
7. **Ordem dos eventos de um dano no chefe**: o evento do dano (ou o bloqueio dele), depois o
   evento próprio do chefe (`armor_break` ou `clean`), depois `flee` ou `defeat`, depois
   `shield_lost`, depois `gold`.
8. **Combo**: `armor_block` e `eco_block` têm `dmg: 0` e não contam no `combo` (3.3; só contam
   eventos com dmg ≥ 1).
9. **Interface**: letra de 2 caracteres e cor provisória (tabela abaixo), barra de vida, nome do
   chefe no título e cartão de entrada com a fala do §1.

| Chefe | `id` | Letra | Vida | Move-se? | Regra nova (cartão, ≤ 70) |
| --- | --- | --- | --- | --- | --- |
| Rei do Desmate | `trator_rei` | `RD` | 4 | sim, como comum (não desliza) | `Rei do Desmate: só sente golpe depois de bater em alguma coisa.` |
| Draga Monstra | `draga` | `DM` | 4 | não (firme, 3.4.1) | `Draga Monstra: suja o rio dela; ferida, o rio volta a ficar limpo.` |
| Eco do Saci | `eco_saci` | `ES` | 4 | sim, como comum (não desliza) | `Eco do Saci: só sente golpe de guardião posto na diagonal dele.` |

**Eventos novos** (futura seção 8):

| `kind` | Quando | Campos extras |
| --- | --- | --- |
| `armor_block` | golpe de guardião no Rei com couraça; sai **no lugar** do `hit` ou `drown` | `source`, `dmg: 0`, `hp` |
| `armor_break` | a couraça quebrou: logo depois do `bump`, `tonto` ou `burn` que tirou vida do Rei | `hp` |
| `clean` | o rio da Draga voltou a ficar limpo: logo depois do dano nela, só se alguma casa mudou | `cells` (ordem de leitura) |
| `eco_block` | golpe de guardião no Eco vindo de fora da diagonal; sai **no lugar** do `hit` ou `drown` | `source`, `cell` (casa do guardião), `dmg: 0`, `hp` |
| `flee` | o chefe fugiu (item 6.3) | `hp` |

**Dados das fases (proposta para o P40).** Os atos ficam fora dos capítulos, em
`data/levels/chefes/` (`rei_1.json`, `rei_2.json`, `draga_1.json`, `draga_2.json`,
`eco_saci_1.json`). Assim as 70 fases, os hashes que leem as 70 e os goldens não mudam. Campos de
luta (`fight`, `act`) com nome provisório, a fixar no P40.

---

## 3. As três lutas

### 3.1 Rei do Desmate (`trator_rei`): a couraça que quebra

**Regra em uma frase:** golpe de guardião bate na lata e não tira nada; o primeiro Bateu, Tonto ou
Queimou quebra a couraça, e daí em diante ele sente tudo.

**Ideia central.** É o Tratorzão-chefe da madeireira, com coroa de motosserras e couraça de chapas
rebitadas. Quem bate de frente só ouve "Tóim!". É preciso **jogá-lo contra alguma coisa**. Na
campanha, só o Caramelo move invasor na Mata (Curupira, Batatão, Boitatá e Saci não movem
ninguém), então o Rei vira o **chefe do empurrão**, que é a diretriz do Caramelo.

**O que ensina e testa.**
- O latido fere **antes** de empurrar (4.1): o golpe do latido bate na couraça e o empurrão a
  quebra. O jogador aprende a separar "golpe" de "Bateu".
- Ordem de ação: quem age **depois** do Caramelo (Saci 7, Batatão 8, Boitatá 9) termina o serviço;
  quem age antes não serve contra a couraça.
- Ler o tabuleiro: pedra, borda, outro invasor ou pegada atrás do Rei é a chave.

**Texto no formato da RULES (futura 5.5).**

**5.5 Rei do Desmate — couraça que quebra**
1. Invasor chefe (5.4), vida 4, terrestre. **Não é firme**: empurrão, puxão e soltura do ET o
   movem como um invasor comum (3.4). Não desliza.
2. **Couraça**: ele começa toda fase **com couraça** (estado do invasor, como o escudo; vai junto
   quando ele se move).
3. **Golpe de guardião com couraça** (qualquer `hit` ou `drown` de qualquer guardião, em qualquer
   Poder): o dano vira **0**. Sai `armor_block` (`source`, `dmg: 0`, `hp`) no lugar do evento de
   dano. Ele não perde vida, e o **escudo fica intacto** (a couraça vem antes do escudo). Com a
   Caipora (4.15), o +1 entra antes e também vira 0. A Mãe-de-Ouro só age se a condição dela valer
   (vida ≤ `P`, 4.11), e aí sai `armor_block`, sem `gold`.
4. **Dano de ambiente** (Bateu, Tonto, Queimou; sempre 1): segue a regra normal (3.3, 3.4). Se o
   escudo absorve (`shield_block`), a couraça fica. Se o dano **tirou vida** com a couraça ainda
   inteira, sai `armor_break` (`hp`) logo depois do `bump`, `tonto` ou `burn`, e a couraça some até
   o fim da resolução.
5. **Sem couraça**: todo dano é normal (3.3).
6. Quem pode tirar dano de ambiente dele: o **Caramelo** (empurrão contra pedra, borda, guardião,
   invasor vivo ou drone; para dentro de pegada ou de fogo) e o **ET** (soltura em casa ocupada,
   em pegada ou em fogo). Mula e Curupira só **preparam** (o fogo e a pegada esperam alguém mover
   o Rei para dentro). Cobra: o puxão não dá dano e não quebra. Empurrado para o rio: `move` e
   `splash`, sem dano, e a couraça fica.
7. **Quem é empurrado contra o Rei** leva o Bateu normalmente (é ele que bate). O Rei não leva
   nada e a couraça fica. Isso vale também para o Turista que desliza até ele.
8. **Interface**: `armor_block` mostra `Tóim!` no Rei; `armor_break` mostra `Couraça quebrou!`.
   Sem couraça, o sprite troca para a variante "chapas soltas".

**Interações com cada peça.**

| Peça | Com couraça | Sem couraça |
| --- | --- | --- |
| Caramelo (3) | golpe vira `armor_block`; o empurrão pode quebrar (Bateu, Tonto, Queimou) | `P` + empurrão normal |
| Curupira (P) | pegada: Tonto **quebra** se alguém o empurrar para lá | idem, Tonto 1 |
| Mula (2) | golpe vira `armor_block`; o fogo quebra se o Caramelo (3) o empurrar para dentro | `P`; fogo dá Queimou 1 |
| ET (5) | soltura em casa ocupada, pegada ou fogo **quebra**; sem dano próprio | idem |
| Cobra (4) | puxão sem dano, não quebra; aperto vira `armor_block` | aperto `P` |
| Saci, Batatão, Boitatá, Galafuz, Lobisomem, Boto (encantado) | `armor_block` | dano normal |
| Iara (11) | `drown` ou `hit` viram `armor_block` | `2P` no rio limpo, `P` colado |
| Mãe-de-Ouro (13) | com vida ≤ `P`: `armor_block`, sem `gold` | normal, com `gold` |
| Influencer (escudo) | o escudo absorve o **ambiente** antes: a couraça fica | normal |
| Turista, Grileiro, Lenhador | batem **nele** (Bateu deles); o Rei não sofre nada | idem |
| Tratorzão, drone | empurrar o Rei contra eles = Bateu **no Rei**: quebra | Bateu 1 |
| Rio, rio sujo, Trilha | entrar no rio: `splash`, sem dano; na Trilha o Boitatá o acha | normal |

**Casos de teste (10).** Notação: mapa `y0` a `y5`, `x` de 0 a 5, `(x,y)`, Mata salvo indicação.
Ordem da RULES 3.2. "Sem atos" = sem `flee_at`.

**R1 — básico: o latido bate na lata e a pedra quebra a couraça**
```
y0 ......
y1 ......
y2 C..R#.     C Caramelo (0,2) dir 1 · R Rei (3,2) · pedra (4,2)
y3 ......
y4 ......
y5 ......
```
Poder 1, sem atos. Linha (1,2), (2,2), (3,2). Rei: `armor_block {source caramelo, dmg 0, hp 4}`;
empurrão contra a pedra → `bump {dmg 1, hp 3}` → `armor_break {hp 3}`. Fim: Rei 3, sem couraça.
Derrota.

**R2 — sem nada atrás: a couraça fica, e o Saci também bate na lata**
```
y0 ......
y1 ......
y2 C..R..     C (0,2) dir 1 · R Rei (3,2)
y3 .....S     S Saci (5,3)
y4 ......
y5 ......
```
Poder 1. Caramelo: `armor_block`, `move` (3,2)→(4,2). Saci (diagonal (4,2), (3,1)):
`armor_block {source saci, hp 4}`. Fim: Rei 4, **com couraça**. Derrota.

**R3 — bloqueio por guardião: o ET solta o Rei na casa do Saci**
```
y0 ......
y1 ......
y2 .ER...     E ET (1,2), alvo (3,3) · R Rei (2,2)
y3 ...S..     S Saci (3,3)
y4 ......
y5 ......
```
Poder 1. ET (5): abduzido = Rei (Manhattan 1); alvo (3,3), a 3 casas: `abduct` → alvo com
guardião → `bump {dmg 1, hp 3}` → `armor_break`; ele fica em (2,2). Saci (7), da diagonal
(3,3)→(2,2): `hit {dmg 1, hp 2, source saci}`. Fim: Rei 2. Derrota. (Na campanha não há ET: este é
um caso da regra, rodando a resolução direto.)

**R4 — borda e Poder 2: o Poder não ajuda a quebrar, só depois**
```
y0 .....B     B Batatão (5,0) dir 2
y1 ......
y2 C....R     C (0,2) dir 1 · R Rei (5,2)
y3 ......
y4 ...S..     S Saci (3,4)
y5 ......
```
**Poder 2.** Caramelo: `armor_block {dmg 0}`; empurrão para fora do grid → `bump {dmg 1, hp 3}`
(ambiente é sempre 1) → `armor_break`. Saci (diagonal (4,3), (5,2)): `hit 2` → 1. Batatão ((5,1),
(5,2)): `hit 2` → `defeat`. **Vitória** (vale no máximo ★, pela RULES 7.1). Mesma jogada em Poder
1: Saci → 2, Batatão → 1, derrota.

**R5 — rio: cair na água não quebra, e a Iara bate na lata**
```
y0 .....~     Iara (5,0) no rio
y1 ......
y2 C..R~.     C (0,2) dir 1 · R Rei (3,2) · rio (4,2)
y3 ......
y4 ......
y5 ......
```
Poder 1. Caramelo: `armor_block`; empurrão para (4,2): `move`, `splash` (sem dano). Iara: Rei no
rio limpo → `armor_block {source iara}` (no lugar do `drown`). Fim: Rei 4, com couraça. Derrota.

**R6 — Influencer: o escudo come o Bateu e a couraça fica**
```
y0 ......
y1 ...N..     N Influencer (3,1)
y2 C..R#.     C (0,2) dir 1 · R Rei (3,2) · pedra (4,2)
y3 ......
y4 ......
y5 ......
```
Invasores: Rei, Influencer. Poder 1. Fase 0: `shield {Rei}`. Caramelo: `armor_block` (escudo
intacto); empurrão contra a pedra → Bateu → `shield_block` (sem `bump` e sem `armor_break`). Fim:
Rei 4, com couraça e sem escudo. Derrota.

**R7 — drone atrás: empurrado contra o que voa, quebra**
```
y2 C..RD.     C (0,2) dir 1 · R Rei (3,2) · D drone (4,2)   (demais linhas: Mata vazia)
```
Poder 1. A linha passa pelo drone sem efeito. Rei: `armor_block`; destino com invasor vivo →
`bump {hp 3}` → `armor_break`. Fim: Rei 3, drone 1. Derrota.

**R8 — Turista: quem bate é ele, não o Rei**
```
y2 CT..R.     C (0,2) dir 1 · T Turista (1,2) · R Rei (4,2)   (demais linhas: Mata vazia)
```
Poder 1. Do mais longe ao mais perto: Rei: `armor_block`, `move` (4,2)→(5,2). Turista: `hit` → 1,
`move` (2,2), desliza (3,2), (4,2) e bate no Rei em (5,2) → `bump` no **Turista** → `defeat`. O Rei
não leva nada. Fim: Rei 4, com couraça. Derrota.

**R9 — combo pegada + latido + Saci + fogo da trilha**
```
y0 .....S     S Saci (5,0)
y1 ......
y2 C..=..     C (0,2) dir 1 · Rei em (3,2), na Trilha
y3 ..b=..     b Boitatá (2,3) · trilha (3,3)
y4 ......
y5 ....U.     U Curupira (4,5) dir 0
```
Poder 1. Fase 0: `pegadas {cells [(4,4), (4,3), (4,2)]}`. Caramelo: `armor_block`; destino (4,2)
com pegada → `tonto {dmg 1, hp 3}` → `armor_break`; fica em (3,2). Saci ((4,1), (3,2)): `hit` → 2.
Boitatá: `blaze [(3,2), (3,3)]`, Rei `hit 2` → `defeat`. **Vitória** com 4 golpes: Tonto 1 + Saci
1 + fogo 2.

**R10 — atos: fuga no Ato 1**
```
y0 .....S     S Saci (5,0)
y1 ......
y2 C..R#.     C (0,2) dir 1 · R Rei (3,2), hp 4, flee_at 2 · pedra (4,2)
y3 ......
y4 ......
y5 ......
```
Poder 1. Caramelo: `armor_block`, `bump {hp 3}`, `armor_break`. Saci ((4,1), (3,2)):
`hit {hp 2}` → `flee {hp 2}`. O Rei sai do tabuleiro sem `defeat`. **Vitória do ato.**

**Fase de exemplo: luta em 2 atos** (sem validação; o `level-designer` ajusta pedras até dar de 1 a
6 soluções).

*Ato 1, "A serraria"*: `hp` 4, `flee_at` 2, dia. Mão: caramelo, saci, batatao. `par` 3.
```
y0 ......
y1 ......
y2 ...R#.     Rei (3,2) · pedra (4,2)
y3 ......
y4 ......
y5 ...LL.     lenhadores (3,5), (4,5)
```
Solução: Caramelo (0,2) dir 1 · Saci (1,4) · Batatão (5,5) dir 3. Caramelo: Tóim, Bateu na pedra,
couraça quebra (3). Saci ((2,3), (3,2)): 2 → **foge**. Batatão: (4,5) e (3,5) derrotados.
Vitória. À mão: com 2 guardiões não achei vitória, porque sem o Caramelo a couraça não quebra e o
Saci não alcança o Rei e os dois lenhadores juntos.

*Ato 2, "A clareira"* ("remendou a lata"): `hp` 2, couraça nova, sem fuga, dia. Mão: caramelo,
saci, boitata. `par` 3.
```
y0 ......
y1 ....#.     pedra (4,1)
y2 ..G..=     G grileiro (2,2) · Rei em (5,2), na Trilha
y3 ....#=     pedra (4,3) · trilha (5,3)
y4 ......
y5 ......
```
Solução: Caramelo (0,2) dir 1 · Saci (1,0) · Boitatá (5,4). Caramelo: Rei Tóim, Bateu na borda,
quebra (1); grileiro → 1 e empurrado para (3,2). Saci ((2,1), (3,2)): grileiro derrotado. Boitatá
(brasa (5,3), `F` (5,2), (5,3)): Rei `hit 2` → derrotado. Vitória. As pedras (4,1) e (4,3) tiram o
Saci das duas únicas casas na diagonal do Rei e do grileiro ao mesmo tempo.

**Lugar e capítulo.** Nó próprio na trilha, **depois da `c1-20` e antes do portal do Rio**, aberto
pela vitória na `c1-20`. É opcional: não tranca o portal (PROGRESSAO §17), o Infinito (que abre na
`c1-20`) nem os desbloqueios da `c1-20` (Batatão e Boitatá, §15.2). Entra no lançamento (Mata).
Mão só com guardiões da Mata. O Curupira fica fora das mãos do chefe, para a luta não depender de um
pago, mesmo emprestado.

**Recompensa.** **Carta de Chefe "Rei do Desmate"** na Galeria (moldura vilã de ferro enferrujado,
sem estrelas e sem Poder; PROPOSTA §C3.6.3). Nenhum guardião: o rival, o Curupira, é pago e nunca é
prêmio (PROGRESSAO §15.2; ESTUDO §5.3). Moedas e fragmentos: ver a pergunta 6 (§7). Nenhum número
novo.

**Dificuldade e validação.** Dificuldade 4 nos dois atos. Conferências do P40, além das regras 10.1
a 10.5 em cada ato:
- em toda solução de Poder 1 há `armor_break` (prova que a luta ensina o empurrão);
- **gêmeo sem regra**: a mesma fase com o Rei trocado por um invasor comum de vida 4. Se o gêmeo
  tiver `par` menor, a couraça é o que fecha o `par` (é a medida "rio limpo N" do cap2);
- margem 10.4 em cada ato: o Poder 2 ajuda depois da quebra (R4), então conferir o `margin_cap`.

**Riscos.**
- Estado: **+1 booleano por invasor** (couraça), copiado e zerado como o escudo
  (`copy_from`/`reset`). Busca do mesmo tamanho.
- Tetos (`max_dmg_<id>`) continuam limites válidos, porque a couraça só corta dano. Ganha-se uma
  poda grátis: com o Rei de couraça, todo subconjunto **sem Caramelo e sem ET** não vence. A PROPOSTA
  §C4.1 listava também Curupira e Mula, mas os dois só preparam, não movem.
- Determinismo: a ordem `bump` → `armor_break` → (`flee` ou `defeat`) é fixa; não há empate novo.
- Atos: a fuga troca "dano que falta" por `vida − flee_at` no teto e no `_hopeless`. O custo fica
  linear (cada ato é validado sozinho).
- Erro provável no código: aplicar a couraça **depois** do escudo (R6 pega) ou esquecer que o
  `drown` também vira `armor_block` (R5 pega).

**Arte (não gerar agora; estimativa da PROPOSTA §C4.1).** Base parada, variante "sem couraça",
retrato do cartão e Carta de Chefe (pose + cenário da serraria): cerca de 5 imagens, **cerca de 8 a
10 créditos**. Tóim, golpe e derrota por tween (modo enxuto). Cada animação gerada custaria cerca de
9 créditos, só se o Marco quiser. Estilo: 2D chapado em cel, linha sépia, perfil virado para a
esquerda, nunca 3D.

---

### 3.2 Draga Monstra (`draga`): o rio que limpa

**Regra em uma frase:** ela suja o rio dela no começo, e toda vez que perde vida o rio dela volta a
ficar limpo.

**Ideia central.** É a balsa-draga do garimpo ilegal, com caçambas como dentes e canos como
tentáculos. A lama é o **cadeado** (no rio sujo a Iara não afoga ninguém) e ferir a Draga é a
**chave**. A ordem global (Cobra 4 → Saci 7 → Galafuz 10 → Iara 11) vira o próprio puzzle. Resolve o
problema A4 do P21, em que a Iara ficava inútil no rio da Draga.

**O que ensina e testa.**
- Ordem de ação: quem fere **antes** da Iara destranca o afogamento. Quem fere depois não ajuda.
- Rio sujo × limpo, a regra mais difícil do Rio, agora com causa e efeito visíveis.
- Garimpeiro × Draga: ele suja de novo ao entrar no rio, e o próximo golpe na Draga limpa outra vez.

**Texto no formato da RULES (futura 5.6).**

**5.6 Draga Monstra — rio que limpa**
1. Invasor chefe (5.4), vida 4, terrestre (não voa), **firme** (3.4.1 vale para ela como para o
   Tratorzão): empurrão, puxão com destino livre e abdução do ET dão `firm`, sem dano. Nunca leva
   Bateu, Tonto nem Queimou. Quem é empurrado contra ela leva Bateu.
2. **Só começa em Rio.** Fora dele, o carregador recusa a fase com
   `a Draga Monstra só começa no rio.`.
3. **Rio dela `R_D`** = as casas de Rio ligadas à casa dela por Rio em vizinhança ortogonal (a
   mesma geometria do `R` da Cobra, 4.9.1): depende **só do mapa**. Como ela nunca se move, `R_D` é
   fixo na fase inteira.
4. **Fase 0** (etapa do rio sujo, 3.1): a Draga age **junto com os Garimpeiros, na ordem da lista
   (`id`)**. Ela suja `R_D`, e se alguma casa ficou suja agora sai `dirty` (`id`, `pos` = casa dela,
   `cells` = só as novas, em ordem de leitura); sem casa nova, sem evento. `S0` (5.1.2) passa a
   incluir `R_D`.
5. **Rio que limpa**: toda vez que a Draga **perde vida** (qualquer dano que tire ao menos 1), logo
   depois do evento de dano, **todas** as casas sujas de `R_D` voltam a ficar limpas, quem quer que
   as tenha sujado. Sai `clean` (`cells` = as que mudaram, em ordem de leitura); se nenhuma mudou,
   não sai evento. Escudo que absorve tudo (`shield_block`) não tira vida e **não limpa**. É a
   única exceção ao "nunca volta a ficar limpo" da seção 1, e vale só para `R_D` e só por causa
   dela.
6. Depois do `clean` tudo segue normal: um Garimpeiro que entra num rio limpo de `R_D` suja de novo
   (5.1.4), e o próximo dano na Draga limpa de novo. Fora de `R_D` nada muda.
7. **Garimpeiro em rio limpo** (escolha desta ficha, ver a pergunta 9): a Iara lê só a casa (4.6.1),
   então um Garimpeiro numa casa de `R_D` que acabou de ser limpa **é afogado** como qualquer
   terrestre. É a mesma leitura já usada para o Garimpeiro sapo (4.6.2).
8. **Alcance da Iara** (4.6.5): com Draga na fase, `R_D` **entra** no alcance da Iara (pode ficar
   limpo). É contrato do solucionador.
9. **Interface**: `R_D` aparece como rio sujo já no posicionamento; `clean` mostra `O rio limpou!`
   e anima o piso de sujo para limpo (as duas texturas já existem). Ferida, o sprite troca para a
   variante "lama sumindo".

**Interações com cada peça.**

| Peça | Efeito na Draga |
| --- | --- |
| Caramelo (3) | `P` → `clean` → `firm`. Quem ele empurra para `R_D` depois disso cai em água limpa |
| Mula (2) | `P` → `clean`. O fogo não muda nada (ela nunca entra em casa) |
| Cobra (4) | nunca é puxada (está no rio, não na margem); o aperto dá `P` → `clean` no meio do aperto. Os capangas já puxados ficam na água limpa |
| ET (5) | `firm` |
| Boto (6) | pode ser alvo; o encantado acerta vizinhos; o golpe do encantado nela dá `P` → `clean` |
| Saci (7), Batatão (8), Lobisomem (12) | `P` → `clean` |
| Boitatá (9) | nunca (ela não fica na Trilha) |
| Galafuz (10) | `P` em qualquer rio → `clean`; age antes da Iara: é a chave clássica |
| Iara (11) | no rio sujo só a acerta se estiver colada (`P`) → `clean` no meio da ação, e os invasores seguintes da lista já veem o rio limpo; no rio limpo, `drown 2P` |
| Mãe-de-Ouro (13) | vida ≤ `P`: `hit` → `clean` → `defeat` → `gold` |
| Garimpeiro | suja junto na fase 0 (por `id`) e suja de novo ao entrar depois do `clean` |
| Influencer | escudo nela: o 1º dano vira `shield_block` e não limpa |
| Turista | deslizando contra ela: Bateu no Turista |
| Drone | em `R_D` não fica na água; ocupa a casa (a Cobra não puxa para lá) |

**Casos de teste (10).** Rio marcado com `~` no mapa; as letras dos invasores ficam fora do mapa.

**D1 — básico: o Galafuz fere, o rio limpa, a Iara afoga**
```
y0 ~.....     Galafuz (0,0) (outro rio)
y1 ......
y2 .~~~..     rio (1,2), (2,2), (3,2) · Draga (2,2) · grileiro (3,2)
y3 ......
y4 ......
y5 ....~.     Iara (4,5) (rio isolado)
```
Invasores: Draga, grileiro. Poder 1. Fase 0: `dirty {draga, cells [(1,2), (2,2), (3,2)]}`.
Galafuz: Draga `hit {hp 3}` → `clean [(1,2), (2,2), (3,2)]`; grileiro `hit` → 1. Iara: Draga
`drown {dmg 2, hp 1}`; grileiro `drown` → `defeat`. Fim: Draga 1. Derrota. (Sem o Galafuz, a Iara
não faz nada: rio sujo e ninguém colado.)

**D2 — latido: firme, limpa, e o empurrado cai em água limpa**
```
y2 C.G~~.     C (0,2) dir 1 · grileiro (2,2) · rio (3,2), (4,2) · Draga (4,2)
y4 .....~     Iara (5,4)          (demais linhas: Mata vazia)
```
Invasores: Draga, grileiro. Poder 1. Fase 0: `dirty [(3,2), (4,2)]`. Latido, do mais longe ao mais
perto: Draga `hit {hp 3}` → `clean [(3,2), (4,2)]` → `firm`; grileiro `hit` → 1, `move` (3,2),
`splash`. Iara: Draga `drown` → 1; grileiro `drown` → `defeat`. Fim: Draga 1. Derrota.

**D3 — bloqueio por pedra: o raio do Saci não chega, e o rio fica sujo**
```
y0 ......
y1 ......
y2 ...~~.     rio (3,2), (4,2) · Draga (4,2) · grileiro (3,2)
y3 ...#..     pedra (3,3)
y4 ..S...     S Saci (2,4)
y5 ~.....     Iara (0,5) (rio isolado)
```
Poder 1. Saci: diagonal (3,3) é pedra, e o raio para. Iara: ninguém colado, rio sujo: nada. Fim:
Draga 4, grileiro 2. **Sem a pedra (3,3)**: Saci acerta a Draga em (4,2) → 3 → `clean`; Iara afoga
a Draga (→ 1) e o grileiro (→ derrotado).

**D4 — bloqueio por guardião: a Iara ocupa o destino do puxão, mas não corta `R_D`**
```
y0 ......
y1 ..~~..     rio (2,1), (3,1) · Cobra (2,1) · Draga (3,1)
y2 ...~..     rio (3,2) · Iara (3,2) · grileiro (4,2) na margem
y3 ......
```
Poder 1. Fase 0: `dirty [(2,1), (3,1), (3,2)]` (a casa da Iara também suja). Cobra, puxão do
grileiro (4,2): cima (4,1) não é rio, direita e baixo também não, esquerda (3,2) tem a Iara →
**sem destino**, nada. Aperto: (3,1) Draga `hit {hp 3}` → `clean [(2,1), (3,1), (3,2)]`. Iara:
Draga `drown` → 1; grileiro colado → `hit` → 1. Fim: Draga 1, grileiro 1. Derrota.

**D5 — borda e Turista: firme na beira, e quem bate é o Turista**
```
y2 C.T..~     C (0,2) dir 1 · Turista (2,2) · rio (5,2) · Draga (5,2)   (demais: Mata vazia)
```
Poder 1. Fase 0: `dirty [(5,2)]`. Latido: Draga `hit {hp 3}` → `clean [(5,2)]` → `firm` (firme não
tenta entrar na borda: sem Bateu). Turista `hit` → 1, `move` (3,2), desliza (4,2), bate na Draga →
`bump` → `defeat`. Fim: Draga 3. Derrota.

**D6 — Influencer: escudo absorve e não limpa**
```
y0 ~.....     Galafuz (0,0)
y1 ....N.     N Influencer (4,1)
y2 ..~~~.     rio (2,2), (3,2), (4,2) · grileiro (3,2) · Draga (4,2)
y5 .....~     Iara (5,5)           (linhas 3–4: Mata vazia)
```
Invasores: Draga, grileiro, Influencer. Poder 1. Fase 0: `dirty [(2,2), (3,2), (4,2)]`, depois
`shield {Draga}`. Galafuz: Draga `shield_block` (vida 4, **sem `clean`**); grileiro `hit` → 1.
Iara: rio sujo, ninguém colado: nada. Fim: Draga 4, grileiro 1, Influencer 1. Derrota.

**D7 — Garimpeiro: suja de novo, e o próximo golpe limpa de novo**
```
y0 ......
y1 .~~~~.     Garimpeiro (0,1) em Mata · rio (1,1)…(4,1) · Cobra (2,1) · Draga (4,1)
y2 ......
y3 ......
y4 ....C.     C Caramelo (4,4) dir 0
y5 .....~     Iara (5,5)
```
Invasores: Garimpeiro, Draga. Poder 1. Fase 0: `dirty {garimpeiro, cells [(1,1)]}`, depois
`dirty {draga, cells [(2,1), (3,1), (4,1)]}`. Caramelo (linha (4,3)…(4,0)): Draga `hit {hp 3}` →
`clean [(1,1), (2,1), (3,1), (4,1)]` → `firm`. Cobra: puxão do Garimpeiro para (1,1), agora
limpa → `pull` → `dirty {garimpeiro, cells [(1,1)]}` → `splash`. Aperto: Garimpeiro → 1; Draga
`hit {hp 2}` → `clean [(1,1)]`. Iara: Garimpeiro em rio limpo → `drown` → `defeat` (item 7);
Draga `drown` → `defeat`. **Vitória.**

**D8 — drone em `R_D`: não está na água; o Saci fere e limpa**
```
y0 .....~     Iara (5,0)
y1 ......
y2 ..~~..     rio (2,2), (3,2) · drone (2,2) · Draga (3,2)
y3 ......
y4 .S....     S Saci (1,4)
```
Poder 1. Fase 0: `dirty [(2,2), (3,2)]`. Saci ((2,3), (3,2)): Draga `hit {hp 3}` →
`clean [(2,2), (3,2)]`. Iara: Draga `drown` → 1; drone: nada. Fim: Draga 1, drone 1. Derrota.

**D9 — Poder 2: com dois guardiões dá certo, e por isso a margem precisa ser conferida**
Mapa e invasores do D1, **Poder 2**. Galafuz: Draga `hit 2` → 2 → `clean`; grileiro → `defeat`.
Iara: Draga `drown 4` → `defeat` (o rio já está limpo: sem `clean`). **Vitória** (no máximo ★). Em
Poder 1 o mesmo posicionamento perde (D1).

**D10 — atos: limpa e foge**
Mapa e invasores do D1, Draga com `hp` 4 e `flee_at` 2, Poder 1. Galafuz: Draga → 3 → `clean`;
grileiro → 1. Iara: Draga `drown {hp 1}` → `flee` (sem `defeat`); grileiro `drown` → `defeat`.
**Vitória do ato.**

**Fase de exemplo** (sem validação).

*Ato 1, "O remanso"*: `hp` 4, `flee_at` 2, dia. Mão: cobra, saci, iara. `par` 3.
```
y0 ......
y1 .~~~~.     Garimpeiro (0,1) · rio (1,1)…(4,1) · Draga (4,1)
y2 ......
y3 ......     drone (3,3)
y4 ~.....     rio (0,4) · lenhador (1,4)
y5 ......
```
Invasores: Garimpeiro, Draga, lenhador, drone. Solução: Cobra (2,1) · Saci (5,5) · Iara (0,4).
Cobra puxa o Garimpeiro para (1,1) e aperta: Garimpeiro 1, Draga 3, e o rio limpa. Saci
((4,4), (3,3)): drone derrotado. Iara: Garimpeiro afogado, Draga `drown` → 1 → **foge**, lenhador
colado derrotado. Vitória. À mão, nenhuma dupla vence (sem o Saci sobra o drone, sem a Cobra o
Garimpeiro fica em terra e o rio fica sujo, sem a Iara sobra o lenhador). **Depende da pergunta 9**:
se o Garimpeiro não puder se afogar, este ato muda.

*Ato 2, "A cachoeira"*: `hp` 2, sem fuga, com drones, como diz a PROPOSTA §C4.2. Fica para o
`level-designer`: num rascunho à mão, o Saci sozinho feria a Draga e o capanga e tirava a Iara do
jogo, e isso tem de ser evitado.

**Lugar e capítulo.** Nó próprio **depois da `c2-20`**, aberto pela vitória nela. Também opcional:
não muda o desbloqueio da Iara (`c2-20`, PROGRESSAO §21.5), nem o portal, nem o Infinito. No
lançamento a trilha acaba no portal do Rio ("Em breve.", DECISOES P52), e o nó da Draga fica antes
dele. Mãos só com guardiões até o Rio (sem Curupira, pelo mesmo motivo do Rei).

**Recompensa.** **Carta de Chefe "Draga Monstra"**. Nenhum guardião: a Iara, rival da Draga, já tem
o desbloqueio dela. Moedas e fragmentos: pergunta 6.

**Dificuldade e validação.** Ato 1 com dificuldade 5 e Ato 2 com dificuldade 4. Conferências do
P40, além das regras 10.1 a 10.5:
- em toda solução de Poder 1, ao menos um `clean` antes de um `drown` (prova da cadeia);
- **gêmeo sem regra**: a Draga trocada por um firme de vida 4 que **não** suja; o gêmeo precisa ser
  mais fácil, como o "rio limpo N" do cap2;
- **teste obrigatório do contrato da Iara**: com `R_D` fora do alcance da Iara, o solucionador
  perderia soluções (D1 e D7 pegam isso);
- fases feitas à mão: o gerador não tem gêmeo para o `_dirt_decides` (CHEFES §C2, risco).

**Riscos.**
- Estado: nada novo por invasor; a sujeira já é estado da resolução. Mas agora **a sujeira pode
  diminuir**, e qualquer prova, poda ou cache que suponha "rio sujo só cresce" precisa ser revista
  pelo `solver-engineer` antes do código (no gerador, `_dirt_decides`; no solucionador, o alcance da
  Iara).
- `phase0_enemy_draga` depende só do mapa e do início dela: cumpre o contrato P10(a) e roda uma vez
  (otimização 7).
- Determinismo: `clean` lista as casas em ordem de leitura; sai no meio de uma ação (Iara, aperto
  da Cobra), e o que vem depois na mesma ação já vê o rio limpo. Ordem fixa: dano → `clean` →
  (`flee` ou `defeat`).
- Interface: o rio piscando entre sujo e limpo várias vezes numa resolução (D7) precisa ficar
  legível. Conferir numa captura.
- Mensagem ensinada: "Garimpeiro nunca se afoga" (`c2-05`, `c2-06`) ganha uma exceção (pergunta 9).

**Arte (não gerar agora; estimativa da PROPOSTA §C4.2 e §C6).** Base, variante "ferida", retrato e
Carta de Chefe (pose + cenário do remanso): cerca de 5 imagens, **cerca de 8 a 10 créditos** (os 5
chefes da PROPOSTA somam cerca de 40 a 50). O `clean` é efeito de piso, sem imagem nova.

---

### 3.3 Eco do Saci (`eco_saci`): só da diagonal

**Regra em uma frase:** golpe de guardião só vale se o guardião estiver numa diagonal do Eco; os
outros batem no vazio, e Bateu, Tonto e Queimou valem sempre.

**Ideia central.** É uma cópia de fumaça e lama do Saci, feita pelo Grileirão com a sujeira do Rei
e da Draga. O Eco "pensa como o Saci": só a diagonal o alcança. O Saci de verdade **sempre** o
acerta (o redemoinho só anda na diagonal), por isso o rival é a chave natural. Usa a geometria do
guardião original para o jogador reconhecer a regra pelo personagem (ESTUDO §5.2).

**O que ensina e testa.**
- **Onde** pôr cada guardião, e não só quais: o mesmo guardião, uma casa ao lado, deixa de valer.
- O latido nunca vem da diagonal: o Caramelo só fere o Eco com Bateu, Tonto ou Queimou. É o
  empurrão de novo, por outro caminho.
- Leitura da casa do guardião, e não do caminho: o ricochete do Batatão vale se o **Batatão**
  estiver na diagonal.

**Texto no formato da RULES (futura 5.7).**

**5.7 Eco do Saci — só da diagonal**
1. Invasor chefe (5.4), vida 4, terrestre, move-se como comum (não firme, não desliza).
2. **Diagonal**: a casa `g` de um guardião está na diagonal do Eco quando `|g.x − e.x| =
   |g.y − e.y| ≥ 1`, sendo `e` a casa **do momento** do Eco (depois de empurrões, puxões e solturas
   anteriores). Distância não importa, e nada bloqueia a relação: pedra, rio, guardião e invasor
   não contam.
3. **Golpe de guardião** (qualquer `hit` ou `drown`): vale normalmente se a casa **do guardião dono
   do golpe** (o `source`) está na diagonal do Eco **no instante do golpe**. Senão o dano vira
   **0**: sai `eco_block` (`source`, `cell` = casa do guardião, `dmg: 0`, `hp`) no lugar do evento
   de dano, e o **escudo fica intacto** (o bloqueio vem antes do escudo). O golpe ainda precisa
   **chegar** pela regra do guardião: raio parado por pedra não vira `eco_block`, simplesmente não
   acontece.
4. "Dono do golpe": o Boto, no golpe do encantado (vale a casa do Boto, não a do encantado); a
   Cobra, no aperto; a Iara, no `drown` e no `hit` colado; o Batatão, em toda a bola, inclusive
   depois do ricochete; o Boitatá, em toda a trilha.
5. **Dano de ambiente** (Bateu, Tonto, Queimou; sempre 1) vale sempre e passa pelo escudo
   normalmente.
6. Caipora (4.15): o +1 entra antes, e fora da diagonal também vira 0. Mãe-de-Ouro: se a condição
   dela vale (vida ≤ `P`) e ela está fora da diagonal, sai `eco_block`, sem `gold`.
7. **Desfeito**: a derrota do Eco é um `defeat` normal (regras e eventos). Só a interface muda:
   mostra `Desfeito!` em vez do texto de derrota, e a animação do §1.
8. **Interface**: ao posicionar e na prévia, desenhar o **X a partir do Eco** (as 4 diagonais até a
   borda, tinta fraca), para o jogador ver as casas que valem. `eco_block` mostra `Só na diagonal!`
   no Eco.

**Interações com cada peça.**

| Peça | Fere o Eco? |
| --- | --- |
| Saci (7) | **sempre** (raio só na diagonal; pedra ainda para o raio) |
| Caramelo (3), Mula (2) | golpe nunca (linha reta); empurrão dá Bateu ou Tonto; o fogo da Mula dá Queimou se ele for empurrado para dentro |
| Curupira (P), ET (5) | sem dano próprio; pegada → Tonto, soltura → Bateu, Tonto ou Queimou (valem sempre) |
| Batatão (8) | só se o **Batatão** estiver na diagonal: na prática, depois de um ricochete numa pedra |
| Boitatá (9) | só se o Boitatá estiver na diagonal da casa de Trilha do Eco |
| Lobisomem (12) | só dos 4 cantos (vizinha diagonal), nunca colado de lado |
| Iara (11), Galafuz (10), Cobra (4) | só se a casa deles estiver na diagonal |
| Boto (6) | o encantado acerta, e vale só se o **Boto** estiver na diagonal |
| Mãe-de-Ouro (13) | idem, com a condição de vida dela |
| Influencer | escudo intacto no `eco_block`; o 1º golpe que vale gasta o escudo |
| Turista, drone, Tratorzão | iguais ao Rei: empurrado contra eles, o Eco leva Bateu; quem desliza contra ele é que bate |

**Casos de teste (9).**

**E1 — básico (ESTUDO §5.3): Bateu vale; Saci e Lobisomem da diagonal**
```
y0 ......
y1 ......
y2 C..E#.     C (0,2) dir 1 · E Eco (3,2) · pedra (4,2)
y3 ....W.     W Lobisomem (4,3)
y4 .s....     s Saci (1,4)
y5 ......
```
**Noite**, Poder 1. Caramelo: `eco_block {source caramelo}`; empurrão contra a pedra →
`bump {hp 3}`. Saci ((2,3), (3,2); |2| = |2|): `hit` → 2. Lobisomem ((4,3) é vizinha diagonal):
`hit 3` → `defeat` (`Desfeito!`). **Vitória.** Com o Lobisomem em (3,3), colado mas não na
diagonal: `eco_block`, e o Eco fica com 2.

**E2 — bloqueio por pedra: raio parado não é `eco_block`**
```
y2 ...E..     Eco (3,2)
y3 ..#...     pedra (2,3)
y4 .S....     Saci (1,4)        (demais linhas: Mata vazia)
```
Poder 1. Saci: o raio para em (2,3). Nenhum evento no Eco. Fim: Eco 4. Derrota.

**E3 — ricochete da diagonal vale; um guardião no caminho corta a bola**
```
y0 B..#..     B Batatão (0,0) dir 1 · pedra (3,0)
y1 ......
y2 ..E...     Eco (2,2)
y3 ......
```
Poder 1. Bola: (1,0), (2,0), pedra adiante → `ricochet {cell (2,0), dir 2}` → (2,1), (2,2): o
Batatão em (0,0) está na diagonal de (2,2) → `hit` → 3 → (2,3), (2,4), (2,5) → borda. **Com o Saci
em (2,1)**: a bola termina no Saci (guardião), e o Saci não alcança (2,2). Fim: Eco 4.

**E4 — borda e Poder 2: o Poder não fura o bloqueio**
```
y0 .....B     B Batatão (5,0) dir 2
y2 C....E     C (0,2) dir 1 · Eco (5,2)
y4 ...S..     S Saci (3,4)      (demais linhas: Mata vazia)
```
**Poder 2.** Caramelo: `eco_block {dmg 0}`; empurrão para fora → `bump {dmg 1, hp 3}`. Saci
((4,3), (5,2)): `hit 2` → 1. Batatão ((5,1), (5,2)): (5,0) e (5,2) não estão na diagonal →
`eco_block`. Fim: Eco 1. Derrota. (No Rei, R4, o mesmo Batatão vencia: aqui a regra é **onde**,
e não **quanto**.)

**E5 — rio: o afogamento só vale da diagonal**
```
y2 C..E~.     C (0,2) dir 1 · Eco (3,2) · rio (4,2)
y3 .....~     rio (5,3) · Iara (5,3)       (demais linhas: Mata vazia)
```
Poder 1. Caramelo: `eco_block`; `move` para (4,2), `splash`. Iara ((5,3) × (4,2): diagonal):
`drown {dmg 2, hp 2}`. Fim: Eco 2. Derrota. Com a Iara em (4,0), no rio: mesma coluna →
`eco_block`.

**E6 — Influencer: o bloqueio não gasta o escudo**
```
y1 ...N..     Influencer (3,1)
y2 C..E..     C (0,2) dir 1 · Eco (3,2)
y4 ..S...     S Saci (2,4)      (demais linhas: Mata vazia)
```
Invasores: Eco, Influencer. Poder 1. Fase 0: `shield {Eco}`. Caramelo: `eco_block` (escudo
intacto); `move` (3,2)→(4,2). Saci ((3,3), (4,2); |2| = |2|): o golpe vale → `shield_block`. Fim:
Eco 4, sem escudo. Derrota.

**E7 — drone e Turista: Bateu vale no Eco; o Turista bate nele e o Eco não sofre**
```
y2 CT.ED.     C (0,2) dir 1 · Turista (1,2) · Eco (3,2) · drone (4,2)   (demais: Mata vazia)
```
Poder 1. Do mais longe ao mais perto: drone, nada; Eco `eco_block`, destino com drone →
`bump {hp 3}`; Turista `hit` → 1, `move` (2,2), desliza contra o Eco → `bump` no Turista →
`defeat`. Fim: Eco 3, drone 1. Derrota.

**E8 — combo pegada + latido + Saci + Boitatá (o tabuleiro do R9)**
Mapa e guardiões do R9, com o Eco no lugar do Rei, em (3,2) na Trilha. Fase 0: pegadas (4,4),
(4,3), (4,2). Caramelo: `eco_block`; destino com pegada → `tonto {hp 3}`. Saci ((5,0) × (3,2)):
`hit` → 2. Boitatá ((2,3) × (3,2): diagonal): `blaze`, `hit 2` → `defeat`. **Vitória.** Mesmo
tabuleiro e mesma jogada do R9: contra o Rei o Tonto quebra a couraça; contra o Eco o Tonto vale e
o Boitatá vale por estar na diagonal.

**E9 — Mãe-de-Ouro fora da diagonal: sem golpe e sem ouro**
```
y0 ......
y1 ..M...     M Mãe-de-Ouro (2,1)
y2 ......
y3 ..E...     Eco (2,3), com hp 1 (campo `hp`)
y4 ......
y5 ......
```
Poder 1. Mãe (Chebyshev 2, vida 1 ≤ 1): mesma coluna → `eco_block {source mae_de_ouro}`, sem
`gold`. Fim: Eco 1. Derrota. Com a Mãe em (4,1) (|2| = |2|): `hit` → `defeat` → `gold`. Vitória.

**Fase de exemplo: "A volta do Rei"** (uma tela, sem atos; sem validação).
```
y0 ......
y1 ......
y2 ...=#.     Eco (3,2), na Trilha · pedra (4,2)
y3 ...=..     trilha (3,3)
y4 ......
y5 ...LL.     lenhadores (3,5), (4,5)
```
Mão: caramelo, saci, batatao, boitata (a mão da `c1-20`). `par` 4. Dia, Poder fixo 1 no JSON.
Solução: Caramelo (0,2) dir 1 · Boitatá (2,3) · Saci (1,4) · Batatão (5,5) dir 3. Caramelo:
`eco_block`, Bateu na pedra → 3. Saci ((2,3) é a casa do Boitatá, guardião não bloqueia o raio;
(3,2)): → 2. Batatão: os dois lenhadores derrotados. Boitatá ((2,3) × (3,2), diagonal): fogo 2 →
**Desfeito!** Vitória. É de propósito o tabuleiro do Ato 1 do Rei, com outra regra: "o Rei voltou
com um Saci de fumaça".

**Lugar e capítulo.** **Revanche da Mata**: um segundo nó, ao lado do nó do Rei, opcional. Como
abre fica para a pergunta 11; a recomendação é (a) ao vencer o Rei **e** a Draga, porque o Eco é
feito da sujeira dos dois. É o terceiro e último desta ficha: só depois de Rei e Draga validados no
P40 (ESTUDO §5.5, teto de 1 a 2 Ecos). Mão com o Saci, o rival.

**Recompensa.** **Carta de Chefe "Eco do Saci"**. Nenhum guardião: o Saci já desbloqueia pela regra
dele (PROGRESSAO §21.5), e "salvar o Saci" não pode virar promessa de prêmio. A cena "Desfeito!"
mostra que o Saci de verdade está bem, sem dar nada. Moedas e fragmentos: pergunta 6.

**Dificuldade e validação.** Dificuldade 5. Conferências do P40, além das regras 10.1 a 10.5:
- **gêmeo sem regra**: o Eco trocado por um invasor comum de vida 4; a regra tem de tirar soluções
  ou subir o `par`;
- em toda solução de Poder 1, ao menos um golpe que **vale da diagonal** de um guardião que não é o
  Saci, ou um dano de ambiente (prova de que a posição importa, não só o rival);
- comparação "rápido = direto" com o Eco em mãos com Cobra e com Mãe-de-Ouro (ver os riscos).

**Riscos.**
- Estado: nada novo (lê a casa do guardião e a casa atual do Eco). Os tetos continuam limites
  válidos, porque a regra só corta dano.
- **Contratos do solucionador que quebram** (o mais importante desta ficha): toda otimização que
  supõe "a ação não depende da casa exata do guardião dentro de uma classe" fica errada com o Eco. A
  `act_class_cobra` (otimização 10, mesma ação na mesma classe de `R`) e a `targets_only_mae_de_ouro`
  (otimização 12, folhas de casa não perguntada com a mesma ação) **precisam ser desligadas** em
  fase com Eco, senão o solucionador **perde soluções** ou aceita solução falsa. O
  `solver-engineer` revê a lista completa antes do código. Por isso o risco é **médio**, e não
  baixo como dizia o ESTUDO §5.3.
- Determinismo: a relação diagonal é calculada no instante de cada golpe, com a casa atual do Eco e
  a casa fixa do guardião; não há empate novo.
- Leitura no celular: sem o X desenhado a partir do Eco, a regra fica invisível. A prévia (P23) é
  obrigatória.

**Arte (não gerar agora; estimativa do ESTUDO §5.4).** Base e retrato por **edição da base aprovada
do Saci**: cerca de 2 a 4 créditos. Aura de fumaça e "Desfeito!" por shader e tween. A Carta de
Chefe do Eco (pose + cenário) não tem custo estimado nos documentos: conferir antes. Cuidados
(ESTUDO §5.4): o cinza vai no gorro e no redemoinho, nunca na pele do Saci; olhos vermelho-urucum
com pupila; nada de presas ou ferida.

---

## 4. O que muda na RULES se o Marco aprovar (só lista; nada escrito agora)

Só **acréscimos**: nenhuma fase atual tem chefe, então nenhum comportamento já testado muda e os
goldens ficam iguais.
- Seção 1: exceção do rio que limpa (só `R_D`, só pela Draga).
- 3.1 e 5.1.2: a Draga na etapa do rio sujo, por `id` junto com os Garimpeiros; `S0` inclui `R_D`.
- 3.3: couraça (antes do escudo, só para dano de guardião) e diagonal do Eco (idem).
- 3.4.1: `draga` firme.
- 4.6.2 e 4.6.5: o Garimpeiro em `R_D` limpo pode ser afogado (pergunta 9); o alcance da Iara inclui
  `R_D`.
- 4.11: a Mãe-de-Ouro pode acertar sem derrubar e sem `gold` (couraça, diagonal).
- 4.14: chefe nunca vira sapo.
- Seção 5: 5.4 a 5.7 e três linhas na tabela. Seção 8: 5 eventos. Seção 9: `hp`, `flee_at`, um chefe
  por fase, Draga só no rio, pasta `chefes/`.
- Seção 10: as conferências de "gêmeo sem regra" ficam como aviso do validador, não como reprovação,
  até o Marco decidir.

---

## 5. Como validar com o solucionador (depois do OK-E6, dentro do P40)

1. `designer-regras` copia as seções 5.4 a 5.7 desta ficha para a RULES (com as respostas do §7).
2. `test-writer`: os 29 casos desta ficha (R1–R10, D1–D10, E1–E9) viram testes falhando, mais o
   "rápido = direto" com cada chefe (`test_solver.gd`, no molde de
   `test_solve_rapido_igual_a_busca_direta_com_cobra`).
3. `solver-engineer`, **antes** do código: couraça no estado (copiar e zerar); alcance da Iara com
   `R_D`; revisão de toda prova que use "rio sujo só cresce"; lista das otimizações a desligar com
   o Eco; teto `vida − flee_at` nos atos. Medir com `bash tools/godot.sh bench` (meta: menos de 5 s
   por ato).
4. `level-designer`: as fases à mão (o gerador não tem gêmeo da Draga) em `data/levels/chefes/`.
   Cada ato passa em `bash tools/godot.sh validate` (10.1 a 10.5) e mostra "gêmeo sem regra N".
5. Gate completo (`bash tools/check_all.sh`): `GATE: OK`; os hashes das 70 fases não mudam (as
   lutas ficam fora de `GAME_CHAPTERS`).

---

## 6. Tabela comparativa

| | Rei do Desmate | Draga Monstra | Eco do Saci |
| --- | --- | --- | --- |
| Regra | couraça que quebra | rio que limpa | só da diagonal |
| Cartão (≤ 70) | `só sente golpe depois de bater em alguma coisa` | `suja o rio dela; ferida, o rio volta a ficar limpo` | `só sente golpe de guardião posto na diagonal dele` |
| Ensina | empurrão do Caramelo; golpe × Bateu | ordem de ação; rio sujo × limpo | onde pôr cada guardião |
| Guardião-chave | Caramelo (o único que move na Mata) | quem fere antes da Iara (Cobra, Saci, Galafuz) | Saci (rival); Boitatá e Batatão da diagonal |
| Rival (só visual) | Curupira (pago: nunca é prêmio) | Iara | Saci |
| Lugar | nó depois da `c1-20` | nó depois da `c2-20` | Revanche da Mata |
| No lançamento? | sim | sim | sim, se a Revanche entrar |
| Vida / move-se | 4 / sim | 4 / firme | 4 / sim |
| Atos | 2 (serraria, clareira) | 2 (remanso, cachoeira) | 1 tela |
| Estado novo | 1 booleano por invasor | nenhum (sujeira passa a diminuir) | nenhum |
| Eventos novos | `armor_block`, `armor_break` | `clean` | `eco_block` |
| Poder 2 ajuda? | só depois da quebra | sim (conferir 10.4) | só da diagonal |
| Risco no solucionador | baixo | médio (rio que limpa, alcance da Iara) | médio (desliga otimizações 10 e 12) |
| Gerador | sim | não (fases à mão) | sim, com o X |
| Dificuldade (1–5) | 4 e 4 | 5 e 4 | 5 |
| Arte (estimativa) | ~8–10 créditos | ~8–10 créditos | ~2–4 créditos + carta |
| Recompensa | Carta de Chefe | Carta de Chefe | Carta de Chefe |
| Depende de | R2, OK-E6 | R2, OK-E6, Rei validado | R2, OK-E6, Rei e Draga validados |

---

## 7. Perguntas abertas para o Marco

Nenhuma precisa de resposta antes da R2: o P40 continua parado.

1. As 3 regras como estão, para levar ao OK-E6? (a) sim (recomendado); (b) ajustar alguma (qual?).
2. Atos: (a) o Rei e a Draga com 2 atos e o Eco com 1 tela (recomendado; o Rei é o piloto dos atos);
   (b) todas com 1 tela só. Com 1 tela, o Rei pode voltar à vida 3 da D6.
3. O ato em que o jogador parou fica salvo ao fechar o jogo? (sim / não, recomeça do Ato 1)
4. Lugar: nó próprio **depois** da fase 20 e **opcional** (recomendado: não tranca portal,
   Infinito nem desbloqueio), ou obrigatório para cruzar o portal?
5. As lutas ficam fora das 70 fases (pasta `chefes/`, hashes e goldens iguais)? (sim, recomendado /
   não)
6. Moedas e fragmentos ao vencer: (a) a mesma regra de uma fase de campanha (PROGRESSAO §4 e §22.5,
   sem número novo); (b) só a Carta de Chefe. Os dois sem número novo; **nenhum preço vale até o
   P55**.
7. Carta de Chefe na Galeria, só coleção, sem estrelas nem Poder? (sim, recomendado / não)
8. Energia (§19, P42): cada ato gasta energia, a luta inteira gasta uma vez, ou não gasta? Esta
   ficha não decide.
9. **Garimpeiro no rio limpo da Draga**: (a) é afogado, porque a Iara lê só a casa (recomendado:
   frase única "o rio dela fica limpo"); (b) a casa onde há Garimpeiro vivo continua suja, para
   manter "o Garimpeiro nunca se afoga" das `c2-05`/`c2-06`. O Ato 1 de exemplo usa (a).
10. O Grileirão aparece só no cartão de entrada (texto e, no máximo, silhueta), sem arte nova
    agora? (sim, recomendado / não)
11. Revanche (Eco do Saci) abre: (a) ao vencer o Rei e a Draga (recomendado: nada de economia e
    nada de estrela de carta); (b) com a carta do Saci em Ouro (★3), como na PROPOSTA §C3.6.4 (abre
    uma porta nova à categoria, que hoje só abre as Provas, PROGRESSAO §22.2); (c) depois.
12. O Saci, o rival, fica sempre na mão da Revanche? (sim, recomendado / não)
13. Arte quando o P40 vier: (a) imagem parada + tween (cerca de 18 a 24 créditos os três, mais a
    carta do Eco; recomendado); (b) com animações geradas (cerca de 9 créditos cada).
14. Você joga o protótipo de papel do §8 antes do OK-E6? (sim, recomendado / não / depois da R2)

---

## 8. Protótipo de papel jogável (sem código)

O objetivo é saber se cada regra se entende só pelo cartão e se a solução dá o "estalo", antes de
gastar uma linha de código ou um crédito.

**Material.**
- Uma folha com um grid 6×6 de casas de 3 cm, com colunas 0–5 e linhas 0–5. Desenhar pedra (X),
  rio (azul), trilha (tracejado).
- Fichas de guardião (papel dobrado com a inicial e uma seta para Caramelo e Batatão) e fichas de
  invasor (inicial e vida).
- Moedas para a vida: 4 no chefe, 1 no lenhador, 2 no grileiro.
- Um **clipe** no Rei = couraça. Pedacinhos **marrons** sobre o rio = sujeira (tirar = limpo).
- Um palito em X para marcar as diagonais do Eco.
- Uma tira com a ordem de ação: Mula 2 · Caramelo 3 · Cobra 4 · Saci 7 · Batatão 8 · Boitatá 9 ·
  Galafuz 10 · Iara 11 · Lobisomem 12 · Mãe-de-Ouro 13 (Curupira antes de todos).
- Papel para anotar, e um cronômetro.

**Passo a passo (vale para as três lutas).**
1. Monte o tabuleiro da fase de exemplo (Rei Ato 1, Draga Ato 1 ou "A volta do Rei"). **Não olhe a
   solução.** Ponha na mesa só o cartão do chefe (a frase de ≤ 70 caracteres) e a mão.
2. Posicione os guardiões: um por linha e um por coluna, nunca em pedra, trilha ou casa de invasor;
   aquático só no rio.
3. **Fase 0**: pegadas do Curupira (se houver); sujeira da Draga e dos Garimpeiros (marrom em todo
   o rio dela); escudo do Influencer.
4. Siga a tira da ordem. Para cada guardião, aplique o golpe dele casa a casa:
   - **Rei**: tem clipe? Golpe de guardião = "Tóim!" e nenhuma moeda sai. Bateu, Tonto ou Queimou =
     sai 1 moeda e o clipe sai junto.
   - **Draga**: saiu moeda dela? Retire **todo** o marrom do rio dela na hora.
   - **Eco**: ponha o palito em X sobre o Eco. O guardião que golpeia está numa das 4 linhas do X?
     Sai a moeda. Não está? "Só na diagonal!" e nada sai. Bateu, Tonto e Queimou saem sempre.
5. Vida chegou ao `flee_at` (Ato 1: 2)? O chefe **foge**: tire a ficha. Chegou a 0? Derrotado.
6. No fim, sobrou invasor? Derrota: anote em que passo ficou claro por quê. Não sobrou? Vitória:
   anote quantos guardiões usou (o `par` do exemplo é 3, 3 e 4).
7. Repita com outra pessoa sem explicar nada além do cartão.

**O que anotar** (uma linha por tentativa): tempo até a 1ª vitória; número de tentativas; se a pessoa
**leu o cartão e acertou a regra** (Rei: "precisa bater em algo"; Draga: "ferir antes da Iara"; Eco:
"só da diagonal"); se riu ou comentou no momento da quebra, da limpeza ou do "Desfeito!"; se achou
uma solução diferente da do exemplo (anote para o `level-designer`); se alguma regra pareceu
injusta.

**Sinais para mudar a ficha antes do OK-E6.**
- Ninguém entende pelo cartão em 2 tentativas → trocar a frase do cartão (a regra pode ficar).
- O Eco vira "contar casas" sem prazer → considerar o Eco da Iara ou do Lobisomem (ESTUDO §5.3) no
  lugar, ou nenhum Eco (o teto de 1 a 2 Ecos continua).
- A Draga confunde com o rio piscando entre sujo e limpo → ficar com um `clean` só por resolução
  (regra mais simples) e registrar em DECISOES.
- Achou vitória com menos guardiões que o `par` do exemplo → o exemplo está errado; anote o
  posicionamento.
