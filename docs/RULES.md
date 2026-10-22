# Regras do Caramelo e os Lendários — especificação v1

Fonte única da verdade das regras. Código (`scripts/rules*.gd`) e testes (`tests/`)
seguem este arquivo. Quem muda regra muda **primeiro aqui**, depois os testes,
depois o código. Só o agente `designer-regras` edita este arquivo.

Versão: 1.3 (P07: Batatão detalhado; P06: Curupira detalhado; P05: Trilha e Boitatá) · escopo: 12 guardiões de lançamento (capítulos 1–3), 7 invasores, 4 terrenos.
Fora do escopo v1: arte, loja, chefes (ver P21), guardiões de temporada
(Loira, Homem do Saco, Chupa-cabra, Cuca, ET de Varginha).

---

## 1. Grid e terrenos

Grid 6×6. Coordenadas `(x, y)`: x = coluna 0–5 da esquerda para a direita,
y = linha 0–5 de cima para baixo. "Ordem de leitura" = ordenar por y, depois por x.

| Símbolo | Terreno | Guardião terrestre | Guardião aquático | Invasor | Notas |
| --- | --- | --- | --- | --- | --- |
| `.` | Mata | Sim | Não | Sim | — |
| `~` | Rio | Não | Sim | Sim | Invasor que entra fica **na água** |
| `#` | Pedra | Não | Não | Não | Bloqueia linhas, raios e movimento |
| `=` | Trilha | Não | Não | Sim | Combustível do Boitatá |

**Casa de terra** = Mata ou Trilha (tudo que não é Rio nem Pedra).

**Trilha** (`=`): para invasores é uma casa de terra comum. Invasor pode começar nela,
entrar, ser empurrado ou puxado para ela; entrar na trilha não causa dano, não gera
evento próprio e **não para o deslize** do Turista. A trilha não bloqueia linhas, raios,
projéteis nem movimento (Caramelo, Mula, Saci, Batatão a atravessam como Mata). Recebe
pegada do Curupira e fogo da Mula como a Mata. Não é rio: Iara, Galafuz e Cobra a tratam
como terra. Nenhum guardião (terrestre ou aquático) fica em Trilha. Só o Boitatá (4.5)
reage a ela.

Direções: `0` cima, `1` direita, `2` baixo, `3` esquerda.
Vizinhança ortogonal = 4 casas; vizinhança completa (Chebyshev 1) = 8 casas.

## 2. Posicionamento

1. No máximo **um guardião por linha** e **um por coluna**.
2. Guardião terrestre só em Mata; aquático só em Rio.
3. Nenhum guardião em casa onde um invasor começa.
4. A mão (`hand`) define quais guardiões a fase oferece; usar todos é opcional.
5. Guardiões direcionais (Caramelo, Curupira, Batatão, Mula) têm direção 0–3.
6. Recusa (`placement_error`): a primeira checagem que falhar, nesta ordem e com estes
   textos exatos:
   1. fora do grid: `Fora do mapa.`
   2. Pedra: `Pedra não dá para ocupar.` · Trilha: `Trilha não dá para ocupar.`
      (vale para qualquer guardião e vem **antes** da checagem de invasor: trilha com
      invasor também recusa com `Trilha não dá para ocupar.`)
   3. casa de início de invasor: `Já tem invasor aí.`
   4. aquático fora do rio: artigo + nome + ` só fica no rio.` (ex.: `A Iara só fica no rio.`)
   5. terrestre no rio: `Só a Iara fica no rio.`
   6. mesma casa de outro guardião: `Já tem guardião aí.`
   7. mesma linha: `Só um guardião por linha.` · mesma coluna: `Só um guardião por coluna.`

## 3. Resolução

A resolução é **determinística**: mesma fase + mesmo posicionamento + mesmo Poder
= mesma lista de eventos, sempre. Nenhuma regra usa sorte.

### 3.1 Fases da resolução

1. **Fase 0 — passivos**, nesta ordem: período (dia/noite), rio sujo do Garimpeiro,
   escudos do Influencer, pegadas do Curupira. Cada etapa termina antes da seguinte
   (todos os `dirty`, depois todos os `shield`, depois todos os `pegadas`). Vários
   Curupiras: um evento `pegadas` por Curupira, na ordem dos posicionamentos.
2. **Ações**, uma vez por guardião posicionado, na ordem global abaixo.
3. **Fim**: vence se nenhum invasor estiver vivo.

### 3.2 Ordem global de ação

| Ordem | Guardião | Tipo | Cap. | Raridade |
| --- | --- | --- | --- | --- |
| P | Curupira | terrestre, direcional, passivo (sem ação) | 1 | Raro |
| 1 | Mula sem Cabeça | terrestre, direcional | 3 | Épico |
| 2 | Caramelo | terrestre, direcional | 1 | Inicial |
| 3 | Cobra Grande | aquática | 2 | Lendário |
| 4 | Boto | terrestre | 2 | Épico |
| 5 | Saci | terrestre | 1 | Raro |
| 6 | Batatão | terrestre, direcional | 1 | Raro |
| 7 | Boitatá | terrestre | 1 | Épico |
| 8 | Galafuz | aquático | 2 | Épico |
| 9 | Iara | aquática | 2 | Raro |
| 10 | Lobisomem | terrestre | 3 | Épico |
| 11 | Mãe-de-Ouro | terrestre | 3 | Lendário |

A interface mostra a **posição relativa** entre os guardiões da fase (1, 2, 3…),
não o número global. Curupira mostra "P".

### 3.3 Dano

- **Dano de guardião** = multiplicador × Poder do guardião (Poder 1–3; Nv1 = solução pura).
- **Dano de ambiente** é sempre **1**, independente do Poder: Bateu, Tonto, Queimou.
- Invasor com vida ≤ 0 é **derrotado na hora**: sai do grid e libera a casa.
- **Escudo** (do Influencer) absorve 1 ponto do próximo dano de qualquer origem e some.

### 3.4 Movimento de invasores

Um movimento leva um invasor de uma casa para a casa vizinha `destino`.
Antes de entrar, nesta ordem:

1. Se o invasor é **Tratorzão** ou **voa** (Caçador de Drone): não se move. Evento `firm` só para o Tratorzão.
2. Se `destino` está fora do grid, é pedra, tem guardião ou tem invasor vivo:
   não entra, leva **1 (Bateu)**, movimento termina.
3. Se `destino` tem **pegada** do Curupira: não entra, leva **1 (Tonto)**, movimento termina.
   Como o passo 2 vem antes, pegada com invasor vivo em cima dá **Bateu**, não Tonto.
   Pegada só existe em Mata ou Trilha, então nunca para quem entra no rio (puxão da Cobra).
4. Entra em `destino` (evento `move`).
5. Se `destino` tem **fogo** da Mula: leva **1 (Queimou)** e continua.
6. Se `destino` é rio: evento `splash`, movimento termina (o Turista para de deslizar).
7. Turista: repete a partir de 1 com a mesma direção. Outros: movimento termina.

Um invasor derrotado no meio do movimento para na hora.
Trilha não muda nada nesta regra: é casa de terra comum (seção 1).

---

## 4. Guardiões

`P` = Poder do guardião. "Invasor terrestre" = qualquer invasor que não voa.

### 4.1 Caramelo — latido (ordem 2)
Linha a partir da casa vizinha na direção dele, até pedra, guardião ou borda
(invasores **não** param a linha). Processa os invasores da linha do **mais distante
para o mais próximo**: cada um leva `P` e depois é empurrado 1 casa na direção do latido.
Drone: o latido passa sem efeito.

### 4.2 Saci — redemoinho (ordem 5)
Quatro diagonais, até 2 casas cada; um raio para ao encontrar pedra ou borda
(guardiões e invasores não bloqueiam). Cada invasor alcançado leva `P`, **inclusive drone**.

### 4.3 Curupira — pegadas (passivo, fase 0)
Terrestre, **direcional**, passivo: não age na ordem global, não emite `act`, não causa
dano direto. Seu Poder não muda nada (mas conta para as estrelas, seção 7).
1. **Linha**: para `k = 1, 2, 3`, a casa `c = Curupira + k × direção`. Para (sem marcar
   `c` nem as seguintes) se `c` está fora do grid, é Pedra ou tem guardião.
   Senão: Rio conta para o limite e **não** recebe pegada (a linha segue além dele);
   Mata ou Trilha recebe pegada. Invasores não param a linha e não impedem a pegada.
   Logo: 0 a 3 pegadas; nunca passa de 3 casas.
2. **Quando**: fase 0, depois de rio sujo e escudos (3.1). Depende só do mapa, da casa e
   da direção do Curupira e da ocupação por guardiões; não depende de invasores.
3. **Evento**: sempre um `pegadas` por Curupira (mesmo com `cells: []`), com `cell` (casa
   do Curupira) e `cells` (pegadas, da mais perto para a mais longe).
4. **Efeito**: pegada é um **muro invisível só para invasores**, só no movimento (3.4.3):
   quem tenta entrar leva **1 (Tonto)**, em qualquer Poder, e fica onde está. Bateu vem
   antes (casa com invasor vivo). A pegada dura a resolução inteira e não se gasta: pode
   gerar vários Tontos. Escudo absorve o Tonto como qualquer dano (`shield_block`, sem
   evento `tonto`); o invasor também não entra.
5. **Não afetados**: invasor que **começa** numa pegada (não leva nada; pode sair dela
   normalmente, e sair não gera evento); Tratorzão (`firm`, nunca chega ao passo 3);
   Caçador de Drone (não se move; parado numa pegada, bloqueia como invasor vivo → Bateu).
   Turista que desliza para na pegada (Tonto) sem chegar ao rio adiante.
6. **Não bloqueia**: linhas (Caramelo, Mula), raios (Saci), projétil (Batatão), Boitatá,
   Iara, Boto, Lobisomem, Mãe-de-Ouro. Pegada + fogo da Mula na mesma casa: Tonto antes,
   então não entra e não queima. Pegada em Trilha não protege do Boitatá.
7. **Como guardião**: o Curupira ocupa a casa dele (para linhas e projéteis, Bateu de
   quem é empurrado contra ele) e conta para a regra de linha/coluna (seção 2). Como a
   linha das pegadas fica na linha ou coluna dele, com posicionamento válido outro
   guardião nunca está nela (a parada em guardião só aparece em testes que chamam a
   resolução direto, sem `placement_error`).
8. **Alcance** (`reach_cells`, pré-visualização) = as mesmas `cells` do evento `pegadas`.
9. **Interface**: a ordem mostra `P` no lugar do número (na mão: `P Curupira`), sem número;
   seta como nos direcionais. Pegadas aparecem como `↶` nas casas, já no posicionamento.
   Mensagem ao posicionar: `Curupira posicionado. Toque nele para girar.`. Na resolução,
   no evento `pegadas`: `Pegadas!` na casa do Curupira (ou `Sem pegadas!` se `cells: []`);
   no evento `tonto`: `Tonto! -1` no invasor.

### 4.4 Batatão — bola de fogo (ordem 6)
Terrestre, **direcional**, sem passivo (não faz nada na fase 0).
1. **Percurso**: a bola começa na casa do Batatão, com a direção dele, e repete:
   1. `n` = casa atual + direção.
   2. `n` fora do grid (**borda**): termina. Borda nunca dá ricochete.
   3. `n` é Pedra: se a bola ainda não girou, **gira 90° no sentido horário**
      (cima → direita → baixo → esquerda → cima; `dir = (dir + 1) % 4`) **sem sair da casa
      atual** (evento `ricochet`) e volta ao passo 1. Se já girou, termina (a 2ª pedra encerra).
   4. `n` tem guardião: termina. O guardião não é acertado.
   5. Senão a bola **entra** em `n` (um **passo**): o invasor vivo em `n`, se houver, leva `P`
      (**inclusive drone**). Se já deu 12 passos, termina; senão volta ao passo 1.
2. **Contagem**: passo = casa em que a bola entra. A casa do Batatão não conta; girar não
   conta (não entra em casa nenhuma). **Pedra colada na saída**: a bola gira na própria casa
   do Batatão (`ricochet.cell` = casa do Batatão) e o 1º passo já é na direção nova.
3. **Geometria** (vale sempre): um giro no máximo, de 90°, então o caminho é reto ou em "L"
   e **nunca repete casa**; cada invasor leva no máximo um acerto por ação. O caminho tem
   no máximo **9 casas** (4 até a pedra + 5 depois do giro), então o limite de 12 nunca é
   atingido na v1 (fica como trava). O giro depende só do mapa: há `ricochet` se, e só se,
   a casa seguinte ao último passo reto (ou à casa do Batatão, sem passo reto) é Pedra.
4. **Não param a bola**: invasores (vivos ou derrotados no caminho: o derrotado sai do grid
   na hora, 3.3), Rio (ela passa por cima e acerta invasor na água), Trilha, pegadas, fogo
   da Mula, rio sujo.
5. **Dano**: `P` no momento do passo, na ordem do caminho, com vida, escudo e "vivo" daquele
   momento. Vale para todo invasor (Tratorzão, Turista, Garimpeiro, Influencer, drone).
   Escudo absorve 1 (leva `P − 1`; em Poder 1 só `shield_block`). Influencer derrotado num
   passo: os escudos dele somem na hora (5), antes dos passos seguintes. A bola **não move
   ninguém** (sem `move`, `firm`, deslize, Bateu ou `splash`) e **não deixa fogo**.
6. **Dependência**: o caminho depende só do mapa, da casa e da direção do Batatão e da
   ocupação por guardiões: pergunta `occ.has(n)` para cada `n` dentro do grid que não é
   Pedra, na ordem do caminho. Não depende de invasores. Antes do giro a bola anda na
   linha/coluna do Batatão, onde a seção 2 não deixa outro guardião; depois de um giro fora
   da casa do Batatão ela pode encontrar guardião (de qualquer ordem, antes ou depois dele).
7. **Eventos**: `act` (sempre; `cells` = casas dos passos, na ordem, pode ser `[]`). Depois,
   na ordem do caminho: os eventos do dano de cada passo (`shield_block`, `hit` com
   `source: "batatao"`, `defeat`, `shield_lost`; casa vazia não gera evento) e o `ricochet`
   no momento do giro (depois dos eventos do passo que chegou à casa do giro, antes do passo
   seguinte). Pode haver `ricochet` com `act.cells: []` (pedra colada e, depois do giro,
   borda ou 2ª pedra).
8. **Alcance** (`reach_cells`, pré-visualização) = `act.cells`: lista ordenada por passo
   (sem repetição, pelo item 3).
9. **Interface**: caminho pré-visualizado como linha tracejada laranja, do centro do Batatão
   pelas casas de `cells`, na ordem. Mensagem ao posicionar:
   `Batatão posicionado. Toque nele para girar.`. Na resolução: `act` mostra `Bum!` na casa
   dele (também com `cells: []`); `ricochet` mostra `Ricochete!` em `cell`; `hit` mostra
   `-P` no invasor (como os outros guardiões).

### 4.5 Boitatá — trilha em chamas (ordem 7)
Terrestre, **não direcional**, sem passivo (não faz nada na fase 0).
1. **Brasas** = casas de Trilha ortogonalmente vizinhas ao Boitatá (0 a 4).
   Trilha só na diagonal **não** conta.
2. **Trilha incendiada `F`** = todas as casas de Trilha alcançáveis a partir das brasas
   andando só por Trilha, em vizinhança ortogonal (várias brasas: união, sem repetir).
   `F` depende **só do mapa**: invasores, guardiões, pegadas, fogo da Mula e rio sujo não
   bloqueiam nem conduzem; Mata, Rio, Pedra e borda interrompem a trilha.
   `F` é listada em ordem de leitura.
3. `F` vazia: depois do `act` (com `cells: []`) não acontece nada.
4. `F` com casas: evento `blaze` (`cells` = `F`); depois, percorrendo `F` em ordem de
   leitura, cada invasor terrestre vivo que está naquela casa **no momento da ação**
   leva `2 × P` (evento `hit`, `source: "boitata"`). Vale para Tratorzão e Garimpeiro.
   Escudo absorve 1 normalmente (leva `2 × P − 1`). Drone em trilha: sem efeito e sem evento.
   Se um Influencer é derrotado aqui, os escudos que ele deu somem na hora (5), antes
   das casas seguintes de `F`.
5. Não move ninguém e **não deixa fogo**: a trilha não vira casa de fogo (3.4.5 é só da
   Mula). Quem sai da trilha antes da ordem 7 escapa; quem entra antes queima.
6. Alcance (`reach_cells` e `act.cells`) = `F` em ordem de leitura; `[]` sem brasa.
   Não depende de invasores nem de outros guardiões.
7. Interface: em cada casa de `blaze.cells` aparece `Fogo!`. Ao posicionar o Boitatá
   sem brasa, a mensagem é `Boitatá posicionado. Sem trilha do lado: ele não vai agir.`
   e, na resolução, o `act` dele com `cells: []` mostra `Sem trilha!` na casa dele.

### 4.6 Iara — canto (ordem 9)
Todo invasor terrestre numa casa de rio **não suja** leva `2 × P` (Afogou).
Além disso, todo invasor terrestre fora do rio que esteja ortogonalmente colado na
Iara leva `P`. Um invasor recebe no máximo um dos dois efeitos por ação.

### 4.7 Boto — encanto (ordem 4)
Alvo = invasor terrestre mais próximo dele por distância de Manhattan ≤ 3
(empate: ordem de leitura). O alvo fica encantado e acerta **`P`** em cada outro
invasor terrestre ortogonalmente vizinho a ele. O alvo não leva dano. Sem alvo: nada.

### 4.8 Galafuz — fogo no rio (ordem 8)
Todo invasor terrestre em qualquer casa de rio (**suja ou não**) leva `P`.

### 4.9 Cobra Grande — puxão e aperto (ordem 3)
`R` = região de rio conectada (ortogonal) que contém a Cobra.
1. **Puxão**: em ordem de leitura, cada invasor terrestre (exceto Tratorzão) numa casa
   de terra (Mata ou Trilha) ortogonalmente vizinha a `R` é puxado para a primeira casa livre de `R`
   vizinha a ele, testando cima, direita, baixo, esquerda. É um movimento normal
   (regra 3.4), então pode encontrar fogo; pegadas não existem em rio.
2. **Aperto**: cada invasor terrestre dentro de `R` leva `P`.

### 4.10 Lobisomem — ataque em volta (ordem 10)
Acerta as 8 casas vizinhas. Dano: `P` de dia, `3 × P` à noite. Não acerta drone.

### 4.11 Mãe-de-Ouro — garimpo (ordem 11)
Cada invasor terrestre a distância de Chebyshev ≤ 2 dela **cuja vida atual seja ≤ P**
leva `P` (é o "finalizador"). Cada derrota causada por ela gera evento `gold`
(moedas extras no meta-jogo).

### 4.12 Mula sem Cabeça — investida (ordem 1)
Linha a partir da casa vizinha na direção dela, até pedra, guardião ou borda,
atravessando invasores. Cada invasor terrestre na linha leva `P`. Depois, cada casa
de Mata ou Trilha da linha vira **fogo** até o fim da resolução (regra 3.4.5).
Invasores parados em casas de fogo não queimam; só quem **entra** queima.

---

## 5. Invasores

| Invasor | Símbolo | Vida | Cap. | Regra |
| --- | --- | --- | --- | --- |
| Lenhador Lenhoso | `lenhador` | 1 | 1 | — |
| Grileiro de Terno | `grileiro` | 2 | 1 | — |
| Turista do Pau de Selfie | `turista` | 2 | 1 | Desliza ao ser movido (3.4.7) |
| Tratorzão do Desmate | `trator` | 3 | 1 | Não se move: empurrão e puxão geram `firm`, sem dano |
| Garimpeiro de Draga | `garimpeiro` | 2 | 2 | Fase 0: casas de rio ortogonalmente vizinhas ao início dele ficam **sujas**. Se ele entra num rio, essa casa fica suja |
| Caçador de Drone | `drone` | 1 | 2 | **Voa**: só leva dano de Saci e Batatão; nunca se move; não fica "na água"; bloqueia movimento de outros |
| Influencer do Mato | `influencer` | 1 | 3 | Fase 0: invasores ortogonalmente vizinhos ao início dele ganham escudo 1. Ao ser derrotado, os escudos que ele deu somem (evento `shield_lost`) |

---

## 6. Período

`"period": "dia"` (padrão) ou `"noite"`. Na v1 só afeta o Lobisomem.

## 7. Estrelas

- ★ vencer.
- ★★ vencer com todos os guardiões em Poder 1.
- ★★★ Poder 1 e número de guardiões ≤ `par` da fase.

## 8. Eventos (contrato entre regras e interface)

Toda ação vira eventos numa lista ordenada. Campos comuns: `kind`, `id` (invasor), `pos`.
Todo guardião posicionado (não passivo) emite `act` ao agir, mesmo sem efeito
(`cells` pode ser `[]`). O Curupira (passivo) não emite `act`: emite `pegadas` na fase 0,
antes de qualquer `act`. `hit.source` = id do guardião (ex.: `"boitata"`, `"batatao"`).

| `kind` | Quando | Campos extras |
| --- | --- | --- |
| `pegadas` | fase 0, um por Curupira (mesmo sem pegada) | `cell` (Curupira), `cells` (perto→longe; pode ser `[]`) |
| `dirty` | rio ficou sujo | `cells` |
| `shield` | invasor ganhou escudo | — |
| `act` | guardião vai agir | `guardian`, `cell`, `cells` (área afetada) |
| `hit` | dano direto | `dmg`, `hp`, `source` |
| `drown` | Iara afogou | `dmg`, `hp` |
| `bump` | Bateu (1) | `dmg`, `hp` |
| `tonto` | pegada (1) | `dmg`, `hp` |
| `burn` | entrou no fogo (1) | `dmg`, `hp` |
| `shield_block` | escudo absorveu | — |
| `shield_lost` | escudo removido | — |
| `move` | invasor andou | `from`, `to` |
| `pull` | Cobra puxou | `from`, `to` |
| `splash` | entrou no rio | — |
| `firm` | Tratorzão não se mexe | — |
| `fire_trail` | Mula deixou fogo | `cells` |
| `blaze` | Boitatá incendiou a trilha (logo após o `act`, só se `F` não vazia) | `cells` (ordem de leitura) |
| `ricochet` | Batatão girou (no máximo um por Batatão) | `cell` (casa onde a bola estava ao girar: último passo, ou a do Batatão), `dir` (direção nova, 0–3) |
| `charm` | Boto encantou | `target` |
| `gold` | Mãe-de-Ouro derrotou | — |
| `defeat` | invasor derrotado | — |

## 9. Formato de fase (JSON)

```json
{
  "id": "c1-05",
  "chapter": 1,
  "name": "Late e gira",
  "hint": "Texto curto que ensina a ideia da fase.",
  "period": "dia",
  "map": ["..#...", "......", "....#.", "......", "......", "......"],
  "enemies": [{"type": "grileiro", "x": 2, "y": 3}],
  "hand": ["caramelo", "saci"],
  "par": 2,
  "margin_cap": 25,
  "meta": {"solutions_nv1": 1, "recommended_power": 1, "teaches": "combo empurrão + diagonal"}
}
```

`meta` é preenchido pelas ferramentas (`validate_levels`), nunca à mão.
Símbolos do mapa: `. ~ # =`. Invasores podem começar em Mata, Rio ou Trilha; nunca em Pedra.

## 10. Regras de qualidade de fase

1. Existe ao menos uma solução em Poder 1 com `par` guardiões (validador).
2. Nenhuma solução em Poder 1 usa menos que `par` guardiões.
3. Fases de capítulo (não tutorial): soluções em Poder 1 entre 1 e 6.
4. **Teto de margem**: vitórias em Poder 2 ≤ `margin_cap` × vitórias em Poder 1
   (padrão 25), e Poder 2 economiza no máximo 1 guardião.
5. Toda fase ensina ou combina algo, descrito em `meta.teaches`.
