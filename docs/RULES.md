# Regras do Caramelo e os Lendários — especificação v1

Fonte única da verdade das regras. Código (`scripts/rules*.gd`) e testes (`tests/`)
seguem este arquivo. Quem muda regra muda **primeiro aqui**, depois os testes,
depois o código. Só o agente `designer-regras` edita este arquivo.

Versão: 1.12 (P33: Caramelo na campanha — 2.4, 2.8, 7.5–7.6, campos `tutorial` e `lesson` na seção 9, 10.2–10.4 precisadas, 10.7 e 10.8; P22: ET de Varginha, 1º guardião de temporada, ordem 4 com renumeração da ordem global, campo `target`, soltura e eventos `abduct`/`drop`; P17: Poder por guardião vindo do perfil, estrelas só dos posicionados, `meta.recommended_power` redefinido, regra de qualidade 10.6; meta-jogo em `docs/PROGRESSAO.md`; P15: Mãe-de-Ouro e evento `gold` detalhados; P14: Mula sem Cabeça e fogo detalhados, Influencer precisado; P13: Lobisomem e Período detalhados; P11: Cobra Grande detalhada; P10: Boto e Caçador de Drone detalhados; P09: Galafuz, Garimpeiro e rio sujo detalhados, Iara precisada; P07: Batatão detalhado; P06: Curupira detalhado; P05: Trilha e Boitatá) · escopo: 12 guardiões de lançamento (capítulos 1–3) + 1 de
temporada (ET de Varginha, 4.13), 7 invasores, 4 terrenos.
Fora do escopo v1: arte, loja, chefes (ver P21), os outros guardiões de temporada
(Loira, Homem do Saco, Chupa-cabra, Cuca).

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

**Rio sujo**: estado de uma casa de Rio durante a resolução, causado pelo Garimpeiro
(5.1). Continua sendo Rio para tudo (posicionamento, movimento, `splash`, Galafuz, Cobra);
só a Iara (4.6) o trata diferente. Nunca volta a ficar limpo na mesma resolução.

Direções: `0` cima, `1` direita, `2` baixo, `3` esquerda.
Vizinhança ortogonal = 4 casas; vizinhança completa (Chebyshev 1) = 8 casas.

## 2. Posicionamento

1. No máximo **um guardião por linha** e **um por coluna**.
2. Guardião terrestre só em Mata; aquático só em Rio.
3. Nenhum guardião em casa onde um invasor começa.
4. A mão (`hand`) define quais guardiões a fase oferece; usar todos é opcional. Nenhum tipo é
   obrigatório para resolver, nem o Caramelo: o RESOLVER nunca exige um guardião específico.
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
   8. só para o ET de Varginha com `target` informado (4.13.2), depois de 1–7, nesta ordem:
      fora do grid: `O ET só solta dentro do mapa.` · na casa do próprio ET:
      `O ET não solta em cima dele.` · distância de Manhattan > 3 da casa do ET:
      `Longe demais: o ET solta até 3 casas dele.` · Pedra: `O ET não solta na pedra.`
7. **Alvo do ET** (`target`, `Vector2i`): campo do posicionamento **só do ET de Varginha**
   (`{"type": "et_varginha", "cell": c, "dir": 0, "target": t}`; nos arquivos, `"tx"`/`"ty"`).
   Outros guardiões ignoram o campo. `placement_error` ganha o parâmetro opcional `target`
   (ausente = não confere o alvo, para a interface poder posicionar o ET antes do 2º toque).
   Alvo válido ⇔ `target` ∈ alcance do ET (4.13.9). O alvo **não** é recusado por ter
   guardião, invasor, pegada, fogo, Rio ou Trilha: isso se resolve na soltura (4.13.5).
   A interface só libera RESOLVER quando todo ET tem alvo válido (4.13.12).
8. **Caramelo na campanha** (D1): nas fases do jogo (Treino e capítulos; não vale para sandbox,
   Desafio do Dia nem Infinito) a mão tem o Caramelo, com as exceções da regra 10.7. Quando ele
   é peça **a mais** (mão = `par` + 1), dá para vencer sem ele; posicioná-lo é escolha do jogador
   e usá-lo sem precisar vale ★★ (seção 7).

## 3. Resolução

A resolução é **determinística**: mesma fase + mesmo posicionamento + mesmo Poder
= mesma lista de eventos, sempre. Nenhuma regra usa sorte.

### 3.1 Fases da resolução

1. **Fase 0 — passivos**, nesta ordem: período (dia/noite; só lido da fase, sem evento,
   seção 6), rio sujo do Garimpeiro,
   escudos do Influencer, pegadas do Curupira. Cada etapa termina antes da seguinte
   (todos os `dirty`, depois todos os `shield`, depois todos os `pegadas`). Vários
   Garimpeiros: na ordem da lista de invasores da fase (`id`), 5.1. Vários
   Influencers: na ordem da lista (`id`), 5.2. Vários
   Curupiras: um evento `pegadas` por Curupira, na ordem dos posicionamentos.
   A etapa vale por **tipo**, não por invasor: um Influencer com `id` menor que um
   Garimpeiro ainda dá escudo depois de todos os `dirty`.
2. **Ações**, uma vez por guardião posicionado, na ordem global abaixo.
3. **Fim**: vence se nenhum invasor estiver vivo.

### 3.2 Ordem global de ação

| Ordem | Guardião | Tipo | Cap. | Raridade |
| --- | --- | --- | --- | --- |
| P | Curupira | terrestre, direcional, passivo (sem ação) | 1 | Raro |
| 1 | Mula sem Cabeça | terrestre, direcional | 3 | Épico |
| 2 | Caramelo | terrestre, direcional | 1 | Inicial |
| 3 | Cobra Grande | aquática | 2 | Lendário |
| 4 | ET de Varginha | terrestre, com alvo (`target`) | T | Mítico |
| 5 | Boto | terrestre | 2 | Épico |
| 6 | Saci | terrestre | 1 | Raro |
| 7 | Batatão | terrestre, direcional | 1 | Raro |
| 8 | Boitatá | terrestre | 1 | Épico |
| 9 | Galafuz | aquático | 2 | Épico |
| 10 | Iara | aquática | 2 | Raro |
| 11 | Lobisomem | terrestre | 3 | Épico |
| 12 | Mãe-de-Ouro | terrestre | 3 | Lendário |

Cap. `T` = temporada (fora dos capítulos). P22 renumerou a ordem a partir do Boto (era 4–11,
agora 5–12) para o ET entrar na ordem 4: a **sequência relativa** dos guardiões antigos não
mudou, então nenhuma resolução antiga muda.

A interface mostra a **posição relativa** entre os guardiões da fase (1, 2, 3…),
não o número global. Curupira mostra "P".

### 3.3 Dano

- **Dano de guardião** = multiplicador × Poder do guardião (Poder 1–3; Nv1 = solução pura).
- **Poder**: número único (vale para todos) ou Dictionary por id de guardião
  (`{"caramelo": 2}`; id ausente = 1). Cada guardião usa só o seu Poder: o Poder de um nunca
  muda o dano de outro. De onde vem (`docs/PROGRESSAO.md` §8): modo Teste = número fixo 1–3;
  modo Progressão com evolução desligada = 1; com evolução ligada = Poder do nível de cada
  guardião desbloqueado (Nv 1–9 → 1, 10–19 → 2, 20–30 → 3); guardião bloqueado
  ("emprestado") = 1. A resolução não sabe de nível, perfil nem modo: só recebe o Poder.
- **Dano de ambiente** é sempre **1**, independente do Poder: Bateu, Tonto, Queimou.
- Invasor com vida ≤ 0 é **derrotado na hora**: sai do grid e libera a casa.
- **Escudo** (do Influencer) absorve 1 ponto do próximo dano de qualquer origem e some.

### 3.4 Movimento de invasores

Um movimento leva um invasor de uma casa para a casa vizinha `destino`. Na **soltura do ET**
(4.13.5) o `destino` é a casa-alvo, que não precisa ser vizinha, com as trocas descritas lá.
Antes de entrar, nesta ordem:

1. Se o invasor é **Tratorzão** ou **voa** (Caçador de Drone): não se move. Evento `firm` só para o Tratorzão;
   drone: nenhum evento. (O latido ignora o drone e a Cobra não o puxa, 5.3; o passo fica como
   trava. A soltura do ET leva o drone, mas não passa por aqui: regra própria, 4.13.5.)
2. Se `destino` está fora do grid, é pedra, tem guardião ou tem invasor vivo:
   não entra, leva **1 (Bateu)**, movimento termina.
3. Se `destino` tem **pegada** do Curupira: não entra, leva **1 (Tonto)**, movimento termina.
   Como o passo 2 vem antes, pegada com invasor vivo em cima dá **Bateu**, não Tonto.
   Pegada só existe em Mata ou Trilha, então nunca para quem entra no rio (puxão da Cobra).
4. Entra em `destino` (evento `move`; no puxão da Cobra o evento é `pull`, no lugar do
   `move`, 4.9; na soltura do ET, `drop`, 4.13).
5. Se `destino` tem **fogo** da Mula: leva **1 (Queimou)** e continua (escudo absorve:
   `shield_block`, sem `burn`, e continua igual). Fogo só existe em Mata ou Trilha (4.12).
6. Se `destino` é rio: se o invasor é **Garimpeiro** e a casa ainda não está suja, ela fica
   suja (evento `dirty` com `cells: [destino]`, 5.1); depois evento `splash`, movimento
   termina (o Turista para de deslizar). Rio já sujo: só `splash`.
7. Turista: repete a partir de 1 com a mesma direção. Outros: movimento termina.
   (A soltura do ET não tem direção: o Turista **não** desliza, 4.13.5.)

Um invasor derrotado no meio do movimento para na hora.
Trilha não muda nada nesta regra: é casa de terra comum (seção 1).
**Puxão da Cobra** (4.9): o destino é sempre uma casa de Rio já conferida como livre, então
os passos 2, 3 e 5 nunca acontecem (sem Bateu, Tonto nem Queimou: pegada e fogo só existem
em Mata ou Trilha) e o passo 6 sempre encerra (o Turista não desliza). Sem casa livre não
há movimento nenhum (nem Bateu, nem `firm`).

---

## 4. Guardiões

`P` = Poder do guardião. "Invasor terrestre" = qualquer invasor que não voa.

### 4.1 Caramelo — latido (ordem 2)
Linha a partir da casa vizinha na direção dele, até pedra, guardião ou borda
(invasores **não** param a linha). Processa os invasores da linha do **mais distante
para o mais próximo**: cada um leva `P` e depois é empurrado 1 casa na direção do latido.
Drone na linha (5.3): o latido passa sem efeito: sem dano, sem empurrão, sem evento, e a
linha continua além dele (os outros invasores da linha são processados normalmente; quem
é empurrado contra o drone leva Bateu).

### 4.2 Saci — redemoinho (ordem 6)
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
   evento `tonto`); o invasor também não entra. Vale também na soltura do ET (4.13.5): pegada
   no alvo dá Tonto e o invasor fica na casa de origem.
5. **Não afetados**: invasor que **começa** numa pegada (não leva nada; pode sair dela
   normalmente, e sair não gera evento); Tratorzão (`firm`, nunca chega ao passo 3);
   Caçador de Drone (não se move; parado numa pegada, bloqueia como invasor vivo → Bateu;
   solto pelo ET numa pegada, voa e entra sem nada, 4.13.4).
   Turista que desliza para na pegada (Tonto) sem chegar ao rio adiante.
6. **Não bloqueia**: linhas (Caramelo, Mula), raios (Saci), projétil (Batatão), Boitatá,
   Iara, Boto, Lobisomem, Mãe-de-Ouro, zona e escolha do abduzido do ET. Pegada + fogo da Mula na mesma casa: Tonto antes,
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

### 4.4 Batatão — bola de fogo (ordem 7)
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

### 4.5 Boitatá — trilha em chamas (ordem 8)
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
   Mula). Quem sai da trilha antes da ordem 8 escapa; quem entra antes queima (inclusive
   quem o ET solta na trilha, 4.13).
6. Alcance (`reach_cells` e `act.cells`) = `F` em ordem de leitura; `[]` sem brasa.
   Não depende de invasores nem de outros guardiões.
7. Interface: em cada casa de `blaze.cells` aparece `Fogo!`. Ao posicionar o Boitatá
   sem brasa, a mensagem é `Boitatá posicionado. Sem trilha do lado: ele não vai agir.`
   e, na resolução, o `act` dele com `cells: []` mostra `Sem trilha!` na casa dele.

### 4.6 Iara — canto (ordem 10)
Aquática, **não direcional**, sem passivo (não faz nada na fase 0).
1. **Efeito**: percorre os invasores vivos na ordem da lista da fase (`id`), com casa, vida
   e escudo do momento. Para cada invasor terrestre (drone: nada, sem evento):
   1. em casa de Rio **não suja**: leva `2 × P` (evento `drown`, "Afogou");
   2. senão, se está **ortogonalmente colado** na Iara (em Mata, Trilha ou **Rio sujo**):
      leva `P` (evento `hit`, `source: "iara"`);
   3. senão: nada. Diagonal não é colado.
   Um invasor recebe no máximo um dos dois efeitos por ação. Resumo para o jogador:
   **rio sujo é terra para a Iara** (só o colado leva).
2. **Garimpeiro nunca é afogado**: o rio em que ele está é sempre sujo (5.1). Colado na
   Iara (em terra ou rio) ele leva `P`.
3. Escudo absorve 1 normalmente. Influencer derrotado aqui: os escudos que ele deu somem
   na hora (5), antes dos invasores seguintes da lista.
4. Não move ninguém, não deixa fogo, não suja nem limpa rio.
5. **Alcance** (`reach_cells` e `act.cells`): primeiro as casas de Rio que **não** estão em
   `S0` (sujeira inicial, 5.1), exceto a da Iara, em ordem de leitura; depois as vizinhas
   ortogonais da Iara dentro do grid que não são Pedra e ainda não estão na lista, na ordem
   cima, direita, baixo, esquerda. Depende do mapa, da casa da Iara e do início dos
   Garimpeiros; não depende de guardiões (`occ`) nem da posição atual dos invasores.
   (Rio sujado no meio da resolução continua no alcance; a ação só não afoga lá.)
6. **Interface**: `drown` mostra `Afogou! -2P` no invasor; `hit` mostra `-P`.

### 4.7 Boto — encanto (ordem 5)
Terrestre, **não direcional**, sem passivo (não faz nada na fase 0).
1. **Alvo**: no começo da ação, entre os invasores vivos **terrestres** (drone nunca, 5.3),
   o de menor distância de Manhattan (`|dx| + |dy|`) até o Boto, se essa distância for
   **≤ 3**. Empate: ordem de leitura da casa atual (y, depois x). Vale a casa **do momento**:
   quem foi empurrado, puxado ou solto antes (Mula 1, Caramelo 2, Cobra 3, ET 4) conta na
   casa nova.
   A distância ignora tudo: Pedra, Rio, Trilha, guardiões, outros invasores e drone não
   bloqueiam nem desviam. É **sempre o mais próximo**, mesmo que ele não tenha vizinho
   nenhum (o encanto pode não ferir ninguém). Pode ser Tratorzão, Turista, Garimpeiro,
   Influencer, com ou sem escudo, em Mata, Trilha ou Rio (sujo ou não).
2. **Sem alvo** (nenhum invasor terrestre a ≤ 3): só o `act`, sem `charm`, nada acontece.
3. **Encanto**: evento `charm` (`id`/`pos` = alvo, `cell` = casa do Boto, `cells` = as
   vizinhas ortogonais do alvo dentro do grid que não são Pedra, em ordem de leitura).
   O alvo **não leva dano**, não se move e não gasta escudo (só pode perdê-lo por 5.2.5).
   O encanto dura só esta ação: depois o alvo é um invasor comum (Saci, Batatão etc. o
   acertam normalmente).
4. **Golpe do encantado**: percorre as 4 casas vizinhas ortogonais do alvo em **ordem de
   leitura** (cima, esquerda, direita, baixo). Em cada uma, o invasor vivo **terrestre** que
   está nela **naquele momento** leva `P` (evento `hit`, `source: "boto"`). Fora do grid,
   Pedra, casa vazia, guardião ou drone: nada, sem evento. Vale para todo invasor terrestre
   (Tratorzão sem `firm`, Turista sem deslize), em Mata, Trilha ou Rio (sujo ou não).
   Escudo absorve 1 normalmente (em Poder 1 só `shield_block`). Influencer derrotado aqui:
   os escudos que ele deu somem na hora (5.2.5), antes das casas seguintes, inclusive o
   escudo do próprio alvo.
5. É **dano de guardião** (`P`, cresce com o Poder), não de ambiente. Não move ninguém (sem
   `move`, `firm`, Bateu, `splash`), não deixa fogo, não suja nem limpa rio, ignora pegadas.
6. **Geometria** (vale sempre): o vizinho do alvo que fica num caminho mais curto até o
   Boto está mais perto do Boto que o alvo; se tivesse invasor terrestre, ele seria o alvo.
   Então o encantado acerta **no máximo 3** invasores por ação (olha 4 casas). Boto colado
   no alvo: a casa do Boto é uma das 4 (nada acontece nela).
7. **Alcance** (`reach_cells` e `act.cells`) = casas a distância de Manhattan **1 a 4** do
   Boto, dentro do grid, que não são Pedra, em ordem de leitura (alvo até 3 + vizinho dele
   até 4). Depende só do mapa e da casa do Boto: não depende de guardiões (`occ`) nem de
   invasores. É superconjunto de todo invasor que a ação pode ferir (contrato do
   solucionador, `docs/DECISOES.md` 2026-10-22).
8. **Interface**: letra `BO`, cor rosa provisória (precisa contrastar com o Turista). A
   pré-visualização pinta só as casas de `reach_cells` a distância ≤ 3 (zona de encanto);
   a faixa 4 não aparece. Mensagem ao posicionar: `Boto posicionado.`. Na resolução: `act`
   mostra o grito `Hmmm!` na casa dele; `charm` mostra `Encantado!` no alvo; `hit` mostra
   `-P` no invasor atingido; `act` do Boto **sem** `charm` logo depois mostra
   `Ninguém perto!` na casa dele.

### 4.8 Galafuz — fogo no rio (ordem 9)
Aquático (só fica em Rio, seção 2), **não direcional**, sem passivo (nada na fase 0).
1. **Efeito**: percorre os invasores vivos na ordem da lista da fase (`id`), com casa, vida
   e escudo do momento; cada invasor terrestre em **qualquer** casa de Rio do mapa
   (**suja ou não**, conectada ou não ao rio dele) leva `P` (evento `hit`,
   `source: "galafuz"`). Vale para Tratorzão, Turista, Garimpeiro e Influencer.
   Drone (voa): nada, sem evento.
2. **Não acerta**: invasor em Mata ou Trilha, nem colado nele nem na diagonal. É um efeito
   global no rio: Pedra, guardiões, borda e distância não bloqueiam nem importam.
3. Não move ninguém (sem `move`, `firm`, Bateu, `splash`), não deixa fogo, não suja nem
   limpa rio. Pegadas não existem em rio (4.3), então não interagem.
4. Escudo absorve 1 normalmente (em Poder 1 só `shield_block`). Influencer derrotado aqui:
   os escudos que ele deu somem na hora (5), antes dos invasores seguintes da lista.
5. **Ordem 9**: quem foi empurrado, puxado ou solto no rio antes (Mula 1, Caramelo 2,
   Cobra 3, ET 4) já conta; e age **antes da Iara (10)**: um invasor em rio limpo leva `P` do Galafuz e
   depois `2 × P` da Iara, se ainda estiver vivo.
6. **Alcance** (`reach_cells` e `act.cells`) = todas as casas de Rio do mapa exceto a dele,
   em ordem de leitura. Depende só do mapa e da casa dele: não depende de guardiões
   (`occ`), invasores nem sujeira. `act` sempre emitido (`cells: []` se o único rio é o dele).
7. **Interface**: letra `GZ`, cor azul-claro provisória (precisa contrastar com rio e rio
   sujo). Mensagem ao posicionar: `Galafuz posicionado.`. Na resolução, `act` mostra o grito
   da tabela na casa dele; `hit` mostra `-P` no invasor.

### 4.9 Cobra Grande — puxão e aperto (ordem 3)
Aquática (só fica em Rio, seção 2), **não direcional**, sem passivo (nada na fase 0).
1. **Região `R`** = as casas de Rio ligadas à casa da Cobra por Rio em vizinhança
   ortogonal (inclui a casa dela). Depende **só do mapa**: guardiões (Iara, Galafuz),
   invasores, drone e rio sujo não cortam nem ligam; Mata, Trilha, Pedra e borda separam;
   diagonal não liga. Como só depende do mapa, `R` é a mesma do começo ao fim da ação.
2. **Margem `M`** = as casas de terra (Mata ou Trilha) ortogonalmente vizinhas a alguma
   casa de `R`. Pedra nunca é margem; terra só na diagonal de `R` não é margem. Invasor em
   Rio nunca está na margem (um rio vizinho de `R` faz parte de `R`).
3. **Puxão**: no começo da ação, fixa-se a lista dos invasores terrestres vivos em casas
   de `M`, em **ordem de leitura da casa** (não na ordem da lista `id`). Para cada um, em
   ordem:
   1. **Destino** = a primeira das vizinhas ortogonais dele, testando **cima, direita, baixo,
      esquerda**, que está em `R` e está **livre naquele momento**: sem guardião (nem a
      própria Cobra, nem Iara/Galafuz) e sem invasor vivo (inclusive drone e quem já foi
      puxado nesta ação). Fora do grid, Pedra e terra são puladas.
   2. **Sem destino**: nada acontece com ele (sem Bateu, sem `firm`, sem evento).
   3. **Com destino**: é um movimento (3.4) até o destino, com `pull` no lugar do `move`.
      Tratorzão: `firm` (3.4.1), não sai, e o destino continua livre para os seguintes.
      Os outros entram: `pull`; Garimpeiro em rio limpo: `dirty` (5.1.4); `splash`; fim do
      movimento (Turista não desliza). Nunca há Bateu, Tonto nem Queimou (3.4, nota).
   4. O puxão **não causa dano** (em Poder nenhum) e não gasta escudo; o escudo vai junto
      com o invasor (5.2.4). Sair de pegada ou de fogo não faz nada. Como ninguém é ferido
      nem derrotado no puxão, a lista fixada dá o mesmo que olhar casa a casa: o primeiro
      puxado pode ocupar a casa que o seguinte queria.
4. **Aperto**: depois de todos os puxões, percorrendo `R` em ordem de leitura, cada invasor
   terrestre vivo que está naquela casa **naquele momento** (os que já estavam no rio e os
   recém-puxados) leva `P` (evento `hit`, `source: "cobra"`). Vale para Tratorzão (que
   começou no rio; sem `firm`), Turista, Garimpeiro e Influencer, em rio sujo ou não.
   Escudo absorve 1 normalmente (em Poder 1 só `shield_block`). Influencer derrotado aqui:
   os escudos que ele deu somem na hora (5.2.5), antes das casas seguintes de `R`.
5. **Não afetados**: invasor fora de `R` ∪ `M` (outra região de rio e a margem dela,
   diagonal de `R`); Tratorzão na margem (só `firm`, não leva aperto); **drone** (5.3): não
   é puxado nem apertado, sem evento, mas ocupa a casa (casa de `R` com drone não é livre).
6. **Rio sujo** não muda nada para a Cobra (região, destino, aperto); só a Iara o lê (5.1.6).
7. **Ordem 3**: depois de Mula (1) e Caramelo (2), a Cobra vê as casas do momento: quem foi
   empurrado para a margem é puxado; quem saiu dela escapa. ET (4), Boto (5), Saci, Batatão,
   Boitatá, Galafuz (9) e Iara (10) já veem o puxado no rio (Galafuz acerta; Iara afoga se o
   rio estiver limpo).
8. **Eventos**: `act` (sempre; `cells` = alcance, item 9). Depois, para cada invasor da
   lista do puxão **com destino**, em ordem: `firm` (Tratorzão) ou `pull` (`id`, `from`,
   `to`) → `dirty` (só Garimpeiro em rio limpo) → `splash` (`id`, `pos` = destino). Depois o
   aperto, na ordem de `R`: `shield_block`, `hit`, `defeat`, `shield_lost` de cada casa.
   Não há evento próprio do aperto. Sem invasor em `R` ∪ `M`: só o `act`.
9. **Alcance** (`reach_cells` e `act.cells`) = (`R` sem a casa da Cobra) ∪ `M`, em ordem de
   leitura, sem repetição (pode ser `[]`: Cobra cercada de Pedra e borda). Depende só do
   mapa e da casa da Cobra: não depende de guardiões (`occ`), invasores nem sujeira. É
   superconjunto de todo invasor que a ação move ou fere (contrato do solucionador): o
   puxado começa em `M`; o apertado começou em `R` ou foi puxado de `M`. `shield_lost` fora
   do alcance não é dano, movimento nem derrota (como no Boto).
10. **Interface**: letra `CO`, cor verde provisória. Pré-visualização: as casas de
    `act.cells` que são Rio (aperto) e as de terra (margem, puxão) com marcas diferentes.
    Mensagem ao posicionar: `Cobra Grande posicionada.`. Na resolução: `act` mostra o
    grito `Ssss!` na casa dela; `pull` mostra `Puxou!` em `to`; `hit` mostra `-P`.

### 4.10 Lobisomem — ataque em volta (ordem 11)
Terrestre (só fica em Mata, seção 2: Pedra, Trilha e Rio recusam), **não direcional**, sem
passivo (nada na fase 0).
1. **Vizinhas** = as casas a distância de Chebyshev 1 do Lobisomem (inclui as 4 diagonais)
   que estão dentro do grid; fora do grid é ignorada (meio: 8; borda: 5; canto: 3). Não é
   linha nem raio: Pedra, Rio, Trilha, guardiões, invasores, drone, pegadas, fogo e rio sujo
   não bloqueiam nada.
2. **Dano** `D` = `P` de **dia**, `3 × P` à **noite** (período da fase, seção 6). É dano de
   guardião (cresce com o Poder), não de ambiente. Poder como nos outros guardiões: número
   único ou Dictionary por id (`{"lobisomem": 2}` → `D` = 2 de dia, 6 à noite).
3. **Efeito**: percorre as vizinhas em **ordem de leitura** — `(x−1,y−1)`, `(x,y−1)`,
   `(x+1,y−1)`, `(x−1,y)`, `(x+1,y)`, `(x−1,y+1)`, `(x,y+1)`, `(x+1,y+1)` — pulando as de
   fora do grid. Em cada uma, o invasor vivo **terrestre** que está nela **naquele momento**
   leva `D` (evento `hit`, `source: "lobisomem"`). Casa vazia, Pedra, guardião ou drone:
   nada, sem evento. Vale para todo invasor terrestre (Lenhador, Grileiro, Turista sem
   deslize, Tratorzão sem `firm`, Garimpeiro, Influencer), em Mata, Trilha ou Rio (sujo ou
   não): o terreno da vizinha não muda nada (não afoga, sem `splash`, sem `dirty`).
   Garimpeiro e Grileiro são tratados igual.
4. **Escudo**: regra geral (3.3, 5.2.4): absorve 1 (leva `D − 1`; de dia em Poder 1, só
   `shield_block`, sem `hit`). Influencer derrotado aqui: os escudos que ele deu e ainda não
   foram gastos somem na hora (5.2.5), antes das vizinhas seguintes.
5. Cada invasor leva **no máximo um golpe** por ação (ninguém se move). Não move ninguém
   (sem `move`, `firm`, Bateu, `splash`), não deixa fogo, não suja nem limpa rio, ignora
   pegadas. Não olha a vida do invasor (acerta mesmo quem já está com 1).
6. **Não acerta**: drone (5.3; nenhum evento, nem de dia nem à noite), guardiões (nenhum
   guardião fere guardião; com posicionamento válido só as 4 diagonais podem ter guardião),
   invasor a 2 casas ou mais.
7. **Ordem 11**: vê casa, vida e escudo **do momento**: depois de Mula (1), Caramelo (2),
   Cobra (3) e ET (4) — quem foi empurrado, puxado ou solto numa vizinha é acertado na casa
   nova; quem saiu escapa — e depois de Boto, Saci, Batatão, Boitatá, Galafuz e **Iara (10)**:
   quem eles derrotaram já saiu do grid (sem evento); quem eles feriram chega com a vida que
   sobrou. Age antes da Mãe-de-Ouro (12), que vê a vida que ele deixou.
8. **Eventos**: `act` (sempre; `cells` = alcance, item 9). Depois, vizinha por vizinha, na
   ordem do item 3: `shield_block`, `hit`, `defeat`, `shield_lost` daquele invasor. Não há
   evento próprio do golpe. Sem invasor terrestre vivo nas vizinhas: só o `act`.
9. **Alcance** (`reach_cells` e `act.cells`) = as vizinhas dentro do grid que **não são
   Pedra**, em ordem de leitura (0 a 8 casas). Depende só do mapa e da casa do Lobisomem:
   não lê guardiões (`occ`), invasores nem período. Casa de guardião vizinho entra no
   alcance (nada acontece nela).
10. **Solucionador** (contratos da skill `nova-mecanica`, passo 4):
    - `reach_lobisomem` = item 9. Superconjunto (só fere invasores nas vizinhas, e invasor
      nunca está em Pedra) e só-encolhe trivialmente (não lê `occ`).
    - Sem `idle_` (não é direcional), sem `touch_` (alcance já é pequeno), sem
      `never_clears_` (o golpe pode derrubar o último), sem `act_class_` (a ação depende da
      casa exata).
    - `max_dmg_lobisomem(power, etype)` = **`3 × power`** no terrestre, **0** no drone. É o
      teto **em qualquer período**: o contrato não pode olhar fase nem estado, e `3P ≥ P`.
      Prova: um laço pelas vizinhas, ninguém se move, cada terrestre leva no máximo um
      `damage(D)` com `D ≤ 3P`. Custo: em fase de dia a otimização 9 fica mais frouxa
      quando há Lobisomem na mão (perde poda, nunca solução). Se o bench mostrar fase de
      dia lenta por isso, o `solver-engineer` pode propor um teto que receba o período —
      é mudança de contrato e vai para `docs/DECISOES.md`.
    - O `test_max_dmg_e_teto_da_vida_perdida_numa_acao` deve sortear fases de dia **e** de
      noite quando sortear o Lobisomem.
11. **Gerador** (nota para o `level-designer` do cap. 3; não exige mudar o gerador agora):
    `_dirt_decides` (`tools/generate_levels.gd`) assume que mais dano da Iara no "gêmeo de
    rio limpo" nunca atrapalha quem age depois dela e que nenhum guardião trata Garimpeiro
    diferente de Grileiro. O Lobisomem age depois da Iara, mas a garantia **continua
    valendo**: ele não lê sujeira, não move ninguém, não olha vida nem tipo (Garimpeiro =
    Grileiro, mesma vida 2) e acerta todo terrestre vivo vizinho; mais dano antes dele só
    tira invasores do grid ou gasta/derruba escudos (Influencer derrotado antes), nunca
    salva alguém. Toda vitória real continua vencendo no gêmeo. Revisto no P15 para a
    Mãe-de-Ouro (4.11 item 12): continua valendo. Rever em qualquer guardião futuro que aja
    depois da Iara.
12. **Interface**: letra `LO`, cor roxo-acinzentada provisória. Pré-visualização: as casas
    de `reach_cells`. Mensagem ao posicionar: de dia `Lobisomem posicionado.`; à noite
    `Lobisomem posicionado. De noite ele bate triplo!`. Na resolução: `act` mostra o grito
    `Auuu!` na casa dele (dia e noite, também sem ninguém em volta); `hit` mostra `-D` (o
    `dmg` do evento) no invasor.

### 4.11 Mãe-de-Ouro — garimpo (ordem 12)
Terrestre (só fica em Mata, seção 2: Pedra, Trilha e Rio recusam), **não direcional**, sem
passivo (nada na fase 0). É a **finalizadora**: só acerta quem já está fraco.
1. **Área** = as casas a distância de Chebyshev **1 ou 2** da Mãe-de-Ouro (quadrado 5×5
   sem a casa dela; inclui diagonais) que estão dentro do grid; fora do grid é ignorada
   (meio: 24; canto: 8). Não é linha nem raio: Pedra, Rio, Trilha, guardiões, invasores,
   drone, pegadas, fogo e rio sujo **não bloqueiam** nada (Pedra entre ela e o invasor não
   protege). A casa dela nunca tem invasor.
2. **Condição**: um invasor é acertado se, e só se, é **terrestre**, está **vivo** numa casa
   da Área **naquele momento** e sua **vida atual** é **≤ `P`**. A condição olha só a vida
   (`hp`), **nunca o escudo**: escudo não impede o golpe nem conta como vida.
   Tratorzão (vida 3) só é acertado com `P ≥ 3` (ou se chegou ferido); Grileiro, Turista e
   Garimpeiro (vida 2) com `P ≥ 2` ou feridos; Lenhador e Influencer (vida 1) sempre.
   Invasor com vida > `P`: nada, **sem evento**, escudo intacto.
3. **Efeito**: percorre a Área em **ordem de leitura** (`y` de cima para baixo, depois `x`),
   como Lobisomem e Boitatá. Em cada casa, se o invasor dela cumpre o item 2, leva `P`
   (evento `hit`, `source: "mae_de_ouro"`). É dano de guardião (cresce com o Poder), não
   de ambiente. Poder como nos outros guardiões: número único ou Dictionary por id
   (`{"mae_de_ouro": 2}`). Vale para todo invasor terrestre (Lenhador, Grileiro, Turista
   **sem deslize**, Tratorzão **sem `firm`**, Garimpeiro, Influencer), em Mata, Trilha ou
   Rio (sujo ou não): acerta invasor na água sem `splash`, sem `drown`, sem `dirty`.
4. **Escudo**: regra geral (3.3, 5.2.4): absorve 1 e o invasor leva `P − 1`. Como a vida é
   ≤ `P`: sem escudo, todo acertado é derrotado; com escudo, cai só se vida ≤ `P − 1`.
   Em Poder 1, invasor com escudo leva só `shield_block` (sem `hit`) e sobrevive com a vida
   que tinha. Ex.: Grileiro com 2 de vida e escudo, Poder 2 → `shield_block`, `hit` 1, fica
   com 1. Influencer derrotado aqui: os escudos que ele deu e ainda não foram gastos somem
   na hora (5.2.5), antes das casas seguintes da Área.
5. **Nunca derrota quem tem vida > `P`** e cada invasor leva **no máximo um golpe** por ação
   (ninguém se move). Durante a ação dela a vida dos outros não muda (só escudos podem sumir,
   item 4), então quem cumpre o item 2 é o mesmo do começo ao fim da ação.
6. **Ouro**: cada `defeat` causado por um `hit` da Mãe-de-Ouro gera **um** evento `gold`
   (`id`/`pos` = o derrotado, na casa onde caiu). Ordem, por invasor: `shield_block` →
   `hit` → `defeat` → `shield_lost` (só Influencer, 5.2.5) → **`gold`**, e só então a próxima
   casa. Sem derrota (escudo segurou, ou sobrou vida): sem `gold`. Derrotas causadas por
   **outros** guardiões ou por dano de ambiente (Bateu, Tonto, Queimou) **nunca** geram
   `gold`, mesmo na mesma resolução; como ela não move ninguém, toda derrota durante a ação
   dela é dela. O `gold` é só um sinal para o meta-jogo: não muda vitória, estrelas,
   solucionador nem regras de qualidade. No meta-jogo vale **5 moedas por `gold` novo** na
   fase (acima do recorde de ouro dela, só em vitória no modo Progressão;
   `docs/PROGRESSAO.md` §4).
7. **Não acerta**: drone (5.3; nada, sem evento, mesmo com vida 1), guardiões (nenhum
   guardião fere guardião; a casa de guardião na Área só não tem efeito), invasor a 3 casas
   ou mais (Chebyshev). Não move ninguém (sem `move`, `firm`, Bateu, `splash`), não deixa
   fogo, não suja nem limpa rio, ignora pegadas. Período (seção 6) não muda nada.
8. **Ordem 12**: é a **última**; vê casa, vida e escudo **do momento**, depois de todos os
   outros: quem foi empurrado/puxado/solto (Mula, Caramelo, Cobra, ET) conta na casa nova; quem foi
   ferido (Boto, Saci, Batatão, Boitatá, Galafuz, Iara, **Lobisomem**) chega com a vida que
   sobrou e pode ser finalizado; quem foi derrotado já saiu (sem evento). Escudo gasto antes
   não volta. Duas Mães-de-Ouro: agem na ordem dos posicionamentos; a segunda vê o que a
   primeira deixou.
9. **Eventos**: `act` (sempre; `cells` = alcance, item 10). Depois, casa por casa, na ordem
   do item 3, os eventos do item 6 daquele invasor. Não há evento próprio do golpe. Sem
   ninguém elegível na Área: só o `act`.
10. **Alcance** (`reach_cells` e `act.cells`) = as casas da Área (item 1) que **não são
    Pedra**, em ordem de leitura (0 a 24 casas). Depende só do mapa e da casa da Mãe: não lê
    guardiões (`occ`), invasores, vida nem Poder. Casa de guardião na Área entra no alcance.
11. **Solucionador** (contratos da skill `nova-mecanica`, passo 4):
    - `reach_mae_de_ouro` = item 10. Superconjunto (só fere invasores na Área, invasor nunca
      está em Pedra, ninguém se move) e só-encolhe trivialmente (não lê `occ`).
    - `max_dmg_mae_de_ouro(power, etype)` = **`power`** no terrestre, **0** no drone. Prova:
      ninguém se move, casas distintas, cada terrestre leva no máximo um `damage(P)`. É teto
      folgado (quem tem vida > P perde 0), mas o contrato não pode olhar a vida.
    - **`touch_mae_de_ouro(st, p)`** (opcional, **recomendado**: o alcance de até 24 casas
      anula as podas (f)(i), como no Boto): as casas de `reach_mae_de_ouro` cujo invasor
      terrestre vivo tem, no começo da ação, vida ≤ `st.power_of("mae_de_ouro")`. Pelo item 5
      é exatamente quem a ação fere/derrota. Usar a **mesma** função de elegibilidade de
      `act_mae_de_ouro` (nunca uma cópia). `shield_lost` fora do toque não é dano, movimento
      nem derrota (como no Boto). Se o `solver-engineer` preferir não criar, nada quebra.
    - Sem `idle_` (não é direcional), sem `never_clears_` (pode derrubar o último: Lenhador
      sozinho na Área), sem `act_class_` (a ação depende da casa exata).
    - O `test_max_dmg_e_teto_da_vida_perdida_numa_acao` deve sortear invasores com vida
      ≤ P e > P na Área quando sortear a Mãe-de-Ouro.
12. **Gerador** (`_dirt_decides`, ver 4.10 item 11): a garantia **continua valendo**. A ação
    é monótona em (vida, escudo): no gêmeo de rio limpo cada invasor chega com vida ≤ e
    escudo ≤ (a Iara só tira mais), então quem é elegível no real é elegível no gêmeo
    (vida ≤ P) e quem cai no real (vida ≤ P − escudo) cai no gêmeo; quem já caiu antes no
    gêmeo some. Não distingue Garimpeiro de Grileiro (mesma vida 2) nem lê sujeira.
13. **Interface**: letra `MO`, cor dourada provisória (a da tabela). Pré-visualização: as
    casas de `reach_cells`. Mensagem ao posicionar: `Mãe-de-Ouro posicionada.`. Na
    resolução: `act` mostra o grito `Brilha!` na casa dela (também sem ninguém elegível);
    `hit` mostra `-P` (o `dmg` do evento) no invasor; `gold` mostra o texto flutuante
    **`+ouro`** (dourado provisório) em `pos`.

### 4.12 Mula sem Cabeça — investida (ordem 1)
Terrestre (só fica em Mata, seção 2), **direcional** (4 direções, 0–3), sem passivo (nada
na fase 0).
1. **Linha**: para `k = 1, 2, 3…`, a casa `c = Mula + k × direção`. Para (sem incluir `c`
   nem as seguintes) se `c` está fora do grid (**borda**), é **Pedra** ou tem **guardião**.
   Não param a linha: invasores (vivos ou derrotados nela; inclusive drone), **Rio** (a linha
   passa por cima, sujo ou não), Trilha, pegadas, fogo já existente. É a mesma geometria do
   latido (4.1): 0 a 5 casas, nunca repete casa. A casa da Mula não faz parte da linha.
   Com posicionamento válido nenhum guardião fica na linha dela (seção 2: a linha está na
   linha ou coluna da Mula); a parada em guardião só aparece em testes que chamam a resolução
   direto (como no Curupira, 4.3.7).
2. **Investida**: percorre a linha da casa **mais perto para a mais longe**. Em cada casa, o
   invasor vivo **terrestre** que está nela **naquele momento** leva `P` (evento `hit`,
   `source: "mula"`). Vale para todo invasor terrestre (Lenhador, Grileiro, Turista **sem
   deslize**, Tratorzão **sem `firm`**, Garimpeiro, Influencer), em Mata, Trilha ou Rio
   (sujo ou não): acerta invasor na água, sem `splash` e sem `dirty`. Drone (5.3): nada, sem
   evento, e a linha continua. É dano de guardião (cresce com o Poder).
3. **Escudo**: regra geral (3.3, 5.2.4): absorve 1 (leva `P − 1`; em Poder 1 só
   `shield_block`). Influencer derrotado na investida: os escudos que ele deu e ainda não
   foram gastos somem na hora (5.2.5), antes das casas seguintes da linha.
4. **Não move ninguém**: sem `move`, `firm`, deslize, Bateu, Tonto, Queimou ou `splash`
   durante a ação dela. Cada invasor leva no máximo um golpe por ação.
5. **Fogo**: depois de todos os golpes, **cada casa da linha que é Mata ou Trilha** vira
   casa de fogo. **Rio nunca recebe fogo** (a linha atravessa o rio, mas ali não queima).
   Recebem fogo também as casas com invasor (vivo, derrotado nesta ação ou drone) e as com
   pegada. O fogo depende só do mapa, da casa e da direção da Mula e da ocupação por
   guardiões (item 1); não depende de invasores. Várias Mulas: o fogo é a união (casa já em
   fogo continua em fogo, sem efeito extra).
6. **Efeito do fogo** (3.4.5): estado **da casa** até o fim da resolução; não se gasta, não
   se espalha, não move ninguém e não fere quem já está nela nem quem sai dela. Só fere quem
   **entra** num movimento: **1 (Queimou)**, em qualquer Poder, e o movimento continua
   (o Turista segue deslizando e pode queimar de novo na casa seguinte). Bateu e Tonto vêm
   antes (3.4.2, 3.4.3): quem não entra não queima. Escudo absorve o Queimou
   (`shield_block`, sem `burn`) e o invasor entra e continua. Influencer derrotado por
   Queimou: os escudos dele somem (5.2.5) e o movimento dele para.
7. **Quem lê o fogo**: só o movimento (3.4.5). Os movimentos que entram em terra são o
   empurrão do Caramelo (2), o deslize do Turista e a soltura do ET (4, 4.13.5); o puxão da
   Cobra (3) só entra em Rio,
   então nunca queima (4.9). Batatão, Boitatá, Saci, Boto, Galafuz, Iara, Lobisomem,
   Mãe-de-Ouro e Curupira ignoram o fogo; o Boitatá não o espalha nem é aceso por ele.
8. **Ordem 1**: age antes de todos; vê os invasores depois da fase 0 (escudos, rio sujo,
   pegadas já marcadas). Período (seção 6) não muda nada.
9. **Como guardião**: ocupa a casa dela como qualquer guardião (para linhas, raios, bola,
   pegadas e Bateu de quem for empurrado contra ela) e conta para a regra de linha/coluna.
   A casa dela nunca tem fogo.
10. **Eventos**: `act` (sempre; `cells` = linha, perto→longe, pode ser `[]`). Depois, casa
    por casa, na ordem da linha: `shield_block`, `hit`, `defeat`, `shield_lost` daquele
    invasor (casa vazia ou drone: nada). Por fim **um** `fire_trail` com `cells` = as casas de
    Mata ou Trilha da linha, perto→longe (inclusive as que já estavam em fogo), **só se**
    houver alguma (linha vazia ou só de Rio: sem `fire_trail`, como o `blaze`).
11. **Alcance** (`reach_cells` e `act.cells`) = a linha do item 1. Depende do mapa, da casa,
    da direção e de `occ.has` (só encolhe com mais ocupação: é prefixo da linha sem
    guardiões).
12. **Solucionador** (contratos da skill `nova-mecanica`, passo 4):
    - `reach_mula` = item 11, igual em forma a `reach_caramelo`. Superconjunto: só fere
      invasores na linha; ninguém se move na ação.
    - O fogo é escrito em `st.fogo` (já copiado por `copy_from`/zerado por `reset`) e muda
      ações **posteriores** (Queimou no empurrão do Caramelo). Isso não quebra a busca
      incremental: o fogo só depende das perguntas `occ.has` da linha, que o `OccView` anota
      (como as pegadas). O contrato de alcance continua valendo para quem move: o Queimou só
      fere o invasor empurrado, que estava no alcance de quem empurrou.
    - **Sem `idle_mula`**: a Mula sem ninguém na linha ainda deixa fogo, e o fogo de cada
      direção é diferente; recolher direções "paradas" (otimização 4) perderia soluções.
    - Sem `touch_` (alcance já é pequeno), sem `never_clears_` (pode derrubar o último),
      sem `act_class_`.
    - `max_dmg_mula(power, etype)` = **`power`** no terrestre, **0** no drone. Prova: casas
      distintas, ninguém se move, um `damage(P)` por casa; o fogo não fere ninguém na ação
      dela (ninguém entra).
    - **Teto de quem move** (otimização 9): o Queimou entra no teto da ação que move. Caramelo
      já é `-1` (sem teto) no terrestre e `0` no drone (não move o drone): nada muda.
      `max_dmg_cobra` continua `P`: o puxão só entra em Rio livre, e o fogo nunca está em
      Rio (item 5); só a prova no comentário muda ("fogo só é escrito por `act_mula`, em
      Mata/Trilha"). Guardião futuro que mova para terra precisa contar o Queimou (e o Tonto
      e o Bateu) no teto ou declarar `-1` (o ET conta: teto 1, 4.13.10).
13. **Interface**: letra `MU`, cor laranja provisória (a da tabela). Pré-visualização: a
    linha (como o latido) e, marcadas à parte, as casas de Mata/Trilha que vão pegar fogo.
    Mensagem ao posicionar: `Mula sem Cabeça posicionada. Toque nela para girar.`. Na
    resolução: `act` mostra o grito `Piiih!` na casa dela; `hit` mostra `-P`; `fire_trail`
    pinta as `cells` de fogo (laranja-avermelhado provisório) até o fim da resolução e mostra
    `Fogo!` em cada uma; `burn` mostra `Queimou! -1` no invasor.

### 4.13 ET de Varginha — raio trator (ordem 4)
Guardião de **temporada**, raridade **Mítico**, id `et_varginha`. Terrestre (só fica em Mata,
seção 2: Pedra, Trilha e Rio recusam), **não direcional**, sem passivo (nada na fase 0).
É o único guardião com **alvo** (`target`, 2.7): o jogador escolhe onde ele solta.
Resumo para o jogador: **"o ET pega o invasor mais perto e solta na casa que você marcou"**.
1. **Zona** = as casas a distância de Manhattan **1 a 3** do ET, dentro do grid, que não são
   Pedra (a mesma zona de encanto do Boto, 4.7). Nada bloqueia nem desvia: Pedra, Rio,
   Trilha, guardiões, invasores, drone, pegadas, fogo e rio sujo.
2. **Alvo**: uma casa da zona, escolhida no posicionamento (2.6.8, 2.7); fixo durante a
   resolução. Resolução chamada direto (testes) com ET sem `target` ou com `target` fora da
   zona: só o `act`, nada mais.
3. **Abduzido**: no começo da ação, entre os invasores vivos **de qualquer tipo** (inclusive
   drone e Tratorzão), o de menor distância de Manhattan até o ET, se ela for **≤ 3**.
   Empate: ordem de leitura da casa atual. Vale a casa **do momento** (quem foi empurrado ou
   puxado antes por Mula 1, Caramelo 2 ou Cobra 3 conta na casa nova). É sempre o mais perto,
   mesmo que a abdução não sirva para nada. Sem ninguém a ≤ 3: só o `act`, nada acontece.
4. **Abdução**: evento `abduct` (`id`/`pos` = abduzido na casa de origem, `cell` = casa do ET,
   `to` = alvo). Depois, o primeiro caso que valer:
   1. **Tratorzão** (e todo invasor firme, 3.4.1): `firm`; fica onde está; nada mais.
   2. **Alvo = casa atual do abduzido**: volta para a mesma casa; nada mais (não "entra" em
      nada: sem dano, sem evento, mesmo com pegada ou fogo ali).
   3. **Drone** (voa, 5.3): alvo com guardião ou invasor vivo → fica, sem evento. Senão vai
      para o alvo (`drop`) e nada mais: ignora pegada, fogo, Trilha e Rio (sem `splash`, sem
      `dirty`; no Rio continua não ficando "na água"). Nunca leva dano do ET.
   4. **Outro invasor** (terrestre que se move): **soltura** (item 5).
5. **Soltura** = o movimento 3.4 com `destino` = alvo (não precisa ser vizinho), passos 2 a 6:
   1. alvo com **guardião** ou **invasor vivo**: não entra, leva **1 (Bateu)**, fica na casa
      de origem. Quem ocupa o alvo não leva nada.
   2. alvo com **pegada**: não entra, leva **1 (Tonto)**, fica na casa de origem.
   3. entra no alvo: evento `drop` (`id`, `from`, `to`) no lugar do `move`.
   4. alvo com **fogo** da Mula: leva **1 (Queimou)** e fica lá.
   5. alvo é **Rio**: Garimpeiro em rio limpo suja a casa (`dirty`, 5.1.4); depois `splash`.
      Rio já sujo: só `splash`. Soltar no rio **não afoga** por si: quem afoga é a Iara (10).
   6. Sem passo 7: a soltura não tem direção, então o **Turista não desliza**.
   Escudo: absorve o Bateu, o Tonto ou o Queimou como qualquer dano (`shield_block`, sem
   `bump`/`tonto`/`burn`); com Bateu/Tonto absorvido ele também não entra; com Queimou
   absorvido entra igual. Derrotado por Bateu/Tonto: sai do grid na casa de origem; por
   Queimou: na casa-alvo. Influencer derrotado: `shield_lost` dos escudos dele (5.2.5).
   Trilha é casa de terra comum: entrar nela não gera evento.
6. **Dano e Poder**: o raio **não fere** (sem `hit`, em Poder nenhum). A ação só pode causar
   dano de ambiente da soltura: **no máximo 1** (um Bateu, ou um Tonto, ou um Queimou), sempre
   1. **O Poder do ET não muda nada** (como o Curupira, 4.3), mas conta para as estrelas
   (seção 7): ET posicionado com Poder > 1 → no máximo ★. Período (seção 6) não muda nada.
7. **Interações** (consequências das regras acima, sem regra extra):
   - **Iara (10)**: solto em Rio **limpo** é afogado (`2 × P`) se a Iara agir com ele vivo lá;
     solto colado na Iara (em terra ou rio sujo) leva `P`. Garimpeiro solto em rio limpo suja
     a casa e não é afogado (4.6.2).
   - **Galafuz (9)**: solto em qualquer Rio (sujo ou não) leva `P`.
   - **Boitatá (8)**: solto numa Trilha de `F` leva `2 × P`. Drone solto na trilha: nada.
   - **Cobra (3)** age antes: quem o ET solta na margem ou no rio dela não é puxado nem
     apertado. O ET pode abduzir quem a Cobra acabou de puxar.
   - **Mula (1)**: o fogo da linha dela queima quem é solto lá. **Curupira**: pegada no alvo
     dá Tonto e o invasor não entra. **Caramelo (2)**: empurra antes; o ET vê a casa nova
     (e o latido, que fere antes de empurrar, já gastou o escudo de quem ele acertou).
   - **Boto (5)**, **Saci (6)**, **Batatão (7)**, **Lobisomem (11)**, **Mãe-de-Ouro (12)**:
     veem o solto na casa nova. É o jeito de levar o **drone** para a diagonal do Saci ou para
     o caminho da bola do Batatão (o ET move, quem derruba são eles).
   - **Influencer**: o escudo vai junto com o invasor (5.2.4). Mudar de casa não dá nem tira
     escudo de ninguém (escudos só nascem na fase 0).
   - **Garimpeiro**: abduzido de dentro do rio, a casa continua suja (5.1.5).
   - **Rio sujo**: o ET não o lê; só a soltura do Garimpeiro em rio limpo suja.
8. **Dois ETs**: agem na ordem dos posicionamentos, cada um com o seu alvo; o segundo vê o
   que o primeiro deixou (pode abduzir o mesmo invasor de novo).
9. **Alcance** (`reach_cells` e `act.cells`) = a zona (item 1), em ordem de leitura (0 a 24
   casas). Depende só do mapa e da casa do ET: não lê guardiões (`occ`), invasores nem o
   alvo. **Alvo válido ⇔ alvo ∈ alcance.** É superconjunto de todo invasor que a ação move,
   fere ou derrota: o abduzido começa a ≤ 3 e só vai para o alvo (na zona) ou fica.
   `shield_lost` fora do alcance não é dano, movimento nem derrota (como no Boto).
10. **Solucionador** (contratos da skill `nova-mecanica`, passo 4):
    - **Espaço de busca**: para cada casa do ET, os alvos = `reach_et_varginha` daquela casa,
      em ordem de leitura (até 24 por casa; no lugar das direções, que o ET não tem). Cada
      (casa, alvo) vencedor conta como **uma solução**, como cada direção dos direcionais; o
      `example` traz o `target`.
    - `reach_et_varginha` = item 9. Superconjunto (item 9) e só-encolhe trivialmente (não lê
      `occ`).
    - **`touch_et_varginha(st, p)`** (**recomendado**: zona de até 24 casas anula as podas
      (f)(i), como no Boto) = `[casa do abduzido]` com o estado do começo da ação, ou `[]` sem
      ninguém a ≤ 3 (ou sem alvo válido). Usar a **mesma** função de escolha de
      `act_et_varginha` (nunca uma cópia). Prova: só o abduzido muda (casa, vida, escudo,
      vivo); quem ocupa o alvo não muda.
    - `max_dmg_et_varginha(power, etype)` = **1** para invasor terrestre que se move;
      **0** para `trator` (firme) e para `drone`. Prova: só o abduzido muda; a soltura tem um
      único passo de entrada, em que no máximo um entre Bateu, Tonto e Queimou acontece
      (Bateu e Tonto encerram sem entrar; Queimou só depois de entrar); nenhum `hit`.
    - **Sem `never_clears_`**: o Bateu, o Tonto ou o Queimou podem derrubar o último invasor
      (Lenhador sozinho). Sem `act_class_`, sem `max_target_hp_`, sem `targets_only_`.
    - **`idle_et_varginha(level, enemy_cells, p)`** (opcional, otimização 4 sobre os alvos, só
      quando o ET é o 1º guardião que age): `true` se nenhuma casa de `enemy_cells` está a
      Manhattan ≤ 3 da casa do ET. Aí todo alvo dá a mesma resolução (só o `act`).
    - **Alvos que não mudam nada** (poda pedida no P22; resolver uma vez e contar para cada
      alvo da mesma classe, como as direções paradas): com o estado do começo da ação, dois
      alvos dão **o mesmo estado final** quando caem na mesma classe:
      (a) **parado**: sem abduzido, abduzido firme, drone com alvo ocupado, ou alvo = casa do
      abduzido → estado igual ao do começo; (b) **fica e leva 1**: terrestre que se move com
      alvo ocupado (guardião ou invasor vivo) → `damage(1)` no abduzido, na casa de origem.
      Alvo com **pegada** não entra na poda (é resolvido à parte, como os alvos em que o
      abduzido entra): as pegadas nascem na fase 0 e dependem dos guardiões posicionados, então
      a classe fica conservadora (só perde poda, nunca erra). Os demais alvos (o abduzido
      entra, ou pegada) são todos diferentes. A ocupação do alvo é perguntada
      por `st.occ` (anotada pelo `OccView`, como no empurrão do Caramelo).
    - **Fase 0**: o ET não tem. **Gerador** (`_dirt_decides`, 4.10 item 11): continua valendo
      (o ET age antes da Iara e não lê sujeira).
    - O `test_acao_so_altera_invasores_no_alcance`, o `test_touch_cobre_tudo_que_a_acao_altera`
      e o `test_max_dmg_e_teto_da_vida_perdida_numa_acao` devem sortear o ET com `target`
      sorteado no alcance. Caso de pior tempo no `tools/bench_solver.gd`: ET + 3 guardiões.
11. **Meta-jogo** (`docs/PROGRESSAO.md`): na v1 o ET **não** entra em `GUARDIAN_ORDER` nem nos
    desbloqueios (§5): temporada ainda não agendada. No modo Progressão é sempre
    "emprestado" (Poder 1); no modo Teste usa o Poder fixo (sem efeito, item 6). Só aparece
    nas fases sandbox `data/levels/sandbox/et_*.json`.
12. **Interface**: letra `ET`, cor verde-limão provisória. Pré-visualização: a zona e o alvo
    com um **círculo pontilhado verde**. Mensagem ao posicionar:
    `ET de Varginha posicionado. Toque numa casa para ele soltar.`; o próximo toque numa
    casa define o alvo (válido → `O ET vai soltar aqui.`; inválido → a mensagem de 2.6.8 e o
    alvo não muda). Tocar no ET já posicionado reabre a escolha do alvo (com a mesma
    mensagem de posicionar). Mover ou tirar o ET apaga o alvo. RESOLVER com algum ET sem alvo:
    não resolve e mostra `Toque numa casa para o ET soltar.`; enquanto isso, o rótulo do botão
    RESOLVER bloqueado usa o mesmo texto. O alvo é sempre pedido, sem exceção pela posição
    inicial dos invasores. Na resolução: `act` mostra o
    grito `Bip bip!` na casa dele; `abduct` mostra `Abduzido!` no invasor; `drop` leva a peça
    até `to` e mostra `Soltou!` lá; `act` do ET **sem** `abduct` logo depois mostra o floater
    `Ninguém perto!` na casa dele (só na resolução; nunca é mensagem de RESOLVER recusado); `firm`, `bump`, `tonto`, `burn`, `dirty` e `splash` como já
    existem.

---

## 5. Invasores

| Invasor | Símbolo | Vida | Cap. | Regra |
| --- | --- | --- | --- | --- |
| Lenhador Lenhoso | `lenhador` | 1 | 1 | — |
| Grileiro de Terno | `grileiro` | 2 | 1 | — |
| Turista do Pau de Selfie | `turista` | 2 | 1 | Desliza ao ser movido (3.4.7) |
| Tratorzão do Desmate | `trator` | 3 | 1 | Não se move: empurrão, puxão (com destino livre, 4.9) e abdução do ET (4.13) geram `firm`, sem dano |
| Garimpeiro de Draga | `garimpeiro` | 2 | 2 | Suja o rio (5.1): fase 0, a casa de início (se for rio) e as de rio ortogonalmente vizinhas a ela; e cada rio em que ele entra |
| Caçador de Drone | `drone` | 1 | 2 | **Voa** (5.3): só leva dano de Saci e Batatão; nunca se move sozinho nem é empurrado/puxado (só o ET o leva, 4.13); não fica "na água"; bloqueia movimento de outros (Bateu) |
| Influencer do Mato | `influencer` | 1 | 3 | Fase 0: invasores ortogonalmente vizinhos ao início dele ganham escudo 1. Ao ser derrotado, os escudos não gastos que ele deu somem (evento `shield_lost`). Sem empilhar (5.2) |

### 5.1 Garimpeiro de Draga — rio sujo
1. Invasor terrestre comum: vida 2, move-se normalmente (não desliza, não é firme), leva
   dano de todo guardião que acerta invasor terrestre.
2. **Sujeira inicial `S0`** = para cada Garimpeiro, a casa de início dele, se for Rio, mais
   as casas de Rio ortogonalmente vizinhas a ela (união de todos os Garimpeiros). Diagonal
   não conta; Mata, Trilha, Pedra e fora do grid nunca ficam sujos. Depende só do mapa e do
   início dos Garimpeiros (nem guardiões nem outros invasores contam: guardião aquático
   numa dessas casas não impede a sujeira).
3. **Fase 0** (depois do período, antes de escudos e pegadas; 3.1): Garimpeiros na ordem da
   lista (`id`). Cada um suja as casas dele; se alguma ficou suja **agora**, evento `dirty`
   com `id`, `pos` (início dele) e `cells` = só as casas novas, em ordem de leitura. Sem casa
   nova (sem rio colado, ou todas já sujas por um Garimpeiro anterior): sem evento.
4. **Entrar no rio** (3.4.6; empurrão, puxão da Cobra, deslize ou soltura do ET, 4.13.5): casa limpa fica suja,
   evento `dirty` (`pos` = `cells[0]` = destino) antes do `splash`; casa já suja: só
   `splash`. Não entrar (Bateu, Tonto) não suja. Andar em terra não suja nada (o "colado"
   vale só no início); sair do rio não limpa.
5. A sujeira é **da casa**, não do Garimpeiro: dura até o fim da resolução, vale para
   qualquer invasor que esteja nela e fica mesmo se o Garimpeiro for derrotado.
6. **Quem lê a sujeira**: só a Iara (4.6). Não muda nada para Galafuz, Cobra, Caramelo,
   Saci, Batatão, Boitatá, Curupira, Mula, Boto, Lobisomem, Mãe-de-Ouro, ET, movimento,
   `splash` nem posicionamento.
7. **Interface**: letra `GM`; rio sujo em azul acinzentado. `S0` já aparece no
   posicionamento (pré-visualização); na resolução, cada `dirty` pinta suas `cells` e
   mostra `Sujou!` nelas.

### 5.2 Influencer do Mato — escudos
1. Invasor terrestre comum: vida 1, move-se normalmente, leva dano de todo guardião que
   acerta invasor terrestre.
2. **Fase 0** (depois de todos os `dirty`, antes das pegadas; 3.1): Influencers na ordem da
   lista (`id`). Cada um percorre os outros invasores vivos na ordem da lista (`id`) e dá
   **escudo 1** a cada um que está ortogonalmente vizinho à casa dele (evento `shield` com
   `id`/`pos` do protegido). Diagonal não conta; ele não protege a si mesmo. Vale para todo
   invasor, inclusive Tratorzão, Garimpeiro, drone e outro Influencer. Só na fase 0, com as
   casas de início: quem chega perto dele depois (empurrado, puxado) não ganha escudo; quem
   se afasta não perde.
3. **Sem empilhar**: escudo máximo 1. Quem já tem escudo não ganha outro nem troca de dono.
   **Dois Influencers vizinhos do mesmo invasor: o de menor `id` dá o escudo**; o outro não
   dá nada a ele (sem evento), nem depois. Dois Influencers colados: um protege o outro
   (cada um ganha o escudo do outro).
4. O escudo é do **invasor**, não da casa: vai junto quando ele se move. Absorve 1 ponto do
   próximo dano de qualquer origem (3.3) e some (`shield_block`); gasto, não volta.
   Nota para testes: o latido fere **antes** de empurrar; então, no empurrão, o escudo de
   quem é empurrado já foi gasto (ou perdido) antes. A soltura do ET (4.13.5) **não fere
   antes**: com ela "escudo absorve Bateu/Tonto/Queimou" acontece numa resolução normal
   (antes do P22 só se testava chamando `ResolveState.move` direto).
5. **Influencer derrotado** (por qualquer dano, inclusive Bateu, Tonto e Queimou): logo
   depois do `defeat` dele, cada invasor que ainda tem um escudo **dado por ele e não gasto**
   o perde, na ordem da lista (`id`), um evento `shield_lost` por invasor. Escudo já gasto:
   nada. Sem efeito em cadeia: escudos dados por outros Influencers ficam; o Influencer que
   perdeu o escudo continua com os escudos que ele mesmo deu. Escudo nunca é dado de novo.
6. **Interface**: letra `IN`.

### 5.3 Caçador de Drone — voo
1. Vida 1. **Voa**: não é "invasor terrestre" (seção 4). Pode começar em Mata, Trilha ou
   Rio; no Rio **não fica na água** (para ninguém é "invasor no rio"). Ocupa a casa dele
   como qualquer invasor vivo (guardião não pode ser posto lá, 2.3).
2. **Dano**: só **Saci** (4.2) e **Batatão** (4.4) o acertam, com `P` como qualquer
   invasor. Escudo do Influencer vale normalmente (5.2). Nenhum outro guardião o afeta, e
   sem evento nenhum para ele: Caramelo (o latido passa sem dano e sem empurrão; a linha
   continua, 4.1), Mula (sem dano; a linha continua; fogo na casa dele não muda nada), Cobra
   (não é puxado nem apertado, 4.9), Boto (nunca é alvo nem é acertado pelo encantado, 4.7),
   Boitatá, Galafuz, Iara, Lobisomem, Mãe-de-Ouro. O **ET** (4.13) é o único que o **leva**:
   pode abduzi-lo e soltá-lo noutra casa, sem dano.
3. **Nunca se move sozinho** (3.4.1): nenhum empurrão, puxão ou deslize o move; só a
   abdução do ET (4.13.4), que não é movimento 3.4. Nunca leva Bateu, Tonto nem Queimou
   (nem na soltura), nunca entra "na água" (sem `splash`), nunca suja rio. Começar ou ser
   solto numa pegada, fogo, Trilha ou rio (sujo ou não) não faz nada.
4. **Bloqueia movimento**: é invasor vivo, então quem é empurrado, puxado ou desliza contra
   a casa dele leva **1 (Bateu)** e para (3.4.2); o drone não leva nada. Bateu vem antes de
   Tonto: drone parado numa pegada dá Bateu. Alvo do ET com drone: Bateu para quem é solto
   (4.13.5). **Não bloqueia** linhas (Caramelo, Mula), raios (Saci), bola (Batatão), encanto
   (Boto), pegadas (Curupira), trilha (Boitatá) nem a zona do ET.
5. Conta para a vitória como qualquer invasor: fase com drone precisa de Saci ou Batatão
   na mão (o validador acusa se não houver solução). O ET sozinho não derruba drone.
6. **Interface**: letra `DR`, cor cinza-azulada provisória. Latido passando por ele: nenhuma
   mensagem.

---

## 6. Período

`"period": "dia"` (padrão) ou `"noite"`. Na v1 só afeta o Lobisomem.

1. **Valores**: exatamente `"dia"` ou `"noite"` (texto, minúsculas, sem acento). O campo é
   **opcional**: ausente = `"dia"` (o carregador preenche `period` na fase normalizada).
2. **Carregador** (seção 9): qualquer outro valor presente (outro texto, maiúscula como
   `"Noite"`, número, `null`) recusa a fase com `período inválido '<valor>' (use dia ou noite).`;
   a fase entra como erro e não é jogada.
3. **Fixo**: vale para a fase inteira; não muda durante a resolução. A fase 0 o lê primeiro
   (3.1), **sem evento**.
4. **Resolução chamada direto** (testes, solucionador, sem carregador): é noite só se
   `period == "noite"`; ausente ou qualquer outro valor = dia.
5. **Efeito na v1: só o Lobisomem** (4.10: `P` de dia, `3 × P` à noite). Nenhum outro
   guardião, invasor, terreno, posicionamento, estrela ou regra de qualidade muda: a mesma
   fase e o mesmo posicionamento sem Lobisomem dão **os mesmos eventos** de dia e de noite.
   O solucionador não precisa do período em nenhum contrato (4.10 item 10).
6. **Interface**: faixa curta no topo, sempre visível em toda fase (inclusive as de dia):
   `☀ Dia` ou `☾ Noite`. À noite o grid (casas do mapa) fica um pouco mais escuro
   (`modulate` provisório ≈ `Color(0.70, 0.70, 0.85)`); letras, números flutuantes e
   mensagens continuam legíveis (não escurecem). Se o símbolo não aparecer na captura do
   playtest (fonte sem o glifo), usar só `Dia`/`Noite` e registrar em `docs/DECISOES.md`.

## 7. Estrelas

- ★ vencer.
- ★★ vencer com todos os guardiões **posicionados** em Poder 1.
- ★★★ Poder 1 e número de guardiões ≤ `par` da fase.

Detalhes:
1. Qualquer guardião posicionado com Poder > 1 → **no máximo ★**, qualquer que seja o número
   de guardiões. Guardião da mão que não foi posicionado não conta (evoluído e não usado não
   tira estrela).
2. `Rules.stars(win, power, used, par)` não muda: com Dictionary, olha todas as chaves que
   recebe. Quem chama passa só os tipos posicionados (`Economy.power_in_use`,
   `docs/PROGRESSAO.md` §8); com número, o próprio número.
3. Modo Progressão com evolução desligada joga tudo em Poder 1: as 3★ continuam possíveis
   para quem evoluiu guardiões. Modo Teste mostra as estrelas mas não grava nada.
4. Estrelas de **guardião** (1–5★, `docs/PROGRESSAO.md` §9) são outra coisa e não mudam
   nada aqui.
5. **Caramelo a mais** (2.8, 10.7): usar o Caramelo numa fase em que dava para vencer sem ele
   conta como qualquer guardião a mais: `used > par` → ★★. Não há exceção para o protagonista.
   Caramelo que fica na mão não conta (detalhe 1), nem evoluído.
6. **Texto da tela de resultado** (vitória): ★★★ `Solução pura e enxuta!`; ★★
   `Solução pura. Dá para vencer com N guardiões.` com N = `par` (N = 1: `1 guardião.`); ★ igual
   a hoje (PROGRESSAO §12).

## 8. Eventos (contrato entre regras e interface)

Toda ação vira eventos numa lista ordenada. Campos comuns: `kind`, `id` (invasor), `pos`.
Todo guardião posicionado (não passivo) emite `act` ao agir, mesmo sem efeito
(`cells` pode ser `[]`). O Curupira (passivo) não emite `act`: emite `pegadas` na fase 0,
antes de qualquer `act`. `hit.source` = id do guardião (ex.: `"boitata"`, `"batatao"`,
`"galafuz"`, `"iara"`, `"boto"`, `"cobra"`, `"lobisomem"`, `"mula"`, `"mae_de_ouro"`; o golpe do encantado sai com
`"boto"`; o aperto da Cobra, com `"cobra"`). O ET nunca emite `hit` (4.13.6). O período
(seção 6) não gera evento: a interface o lê da fase.
Ordem dos eventos do ET: `act` → `abduct` → **um** destes desfechos (4.13.4–5):
(a) `firm`; (b) nada (alvo = casa do abduzido, ou drone com alvo ocupado); (c) `drop` (drone,
ou terra sem fogo); (d) `bump` ou `shield_block`, e `defeat`/`shield_lost` se cair (alvo
ocupado); (e) `tonto` ou `shield_block`, idem (pegada); (f) `drop` → `burn` ou `shield_block`,
idem (fogo); (g) `drop` → `dirty` (só Garimpeiro em rio limpo) → `splash` (Rio).
Sem abduzido ou sem alvo válido: só o `act`.

| `kind` | Quando | Campos extras |
| --- | --- | --- |
| `pegadas` | fase 0, um por Curupira (mesmo sem pegada) | `cell` (Curupira), `cells` (perto→longe; pode ser `[]`) |
| `dirty` | rio ficou sujo (fase 0: um por Garimpeiro com casa nova; ou Garimpeiro entrou em rio limpo, antes do `splash`) | `id`, `pos` (casa do Garimpeiro: na fase 0, a de início; ao entrar no rio, o destino = `cells[0]`; 5.1), `cells` (só casas novas, ordem de leitura) |
| `shield` | invasor ganhou escudo (fase 0, 5.2) | — (`id`/`pos` = quem ganhou) |
| `act` | guardião vai agir | `guardian`, `cell`, `cells` (área afetada) |
| `hit` | dano direto | `dmg`, `hp`, `source` |
| `drown` | Iara afogou | `dmg`, `hp` |
| `bump` | Bateu (1) | `dmg`, `hp` |
| `tonto` | pegada (1) | `dmg`, `hp` |
| `burn` | entrou no fogo (1) | `dmg`, `hp` |
| `shield_block` | escudo absorveu | — |
| `shield_lost` | escudo não gasto removido porque o Influencer que o deu foi derrotado (logo depois do `defeat` dele, 5.2) | — (`id`/`pos` = quem perdeu) |
| `move` | invasor andou | `from`, `to` |
| `pull` | Cobra puxou (no lugar do `move`; depois vêm `dirty`, se houver, e `splash`; 4.9) | `from`, `to` (sem `pos`) |
| `splash` | entrou no rio | — (`pos` = casa de rio) |
| `firm` | Tratorzão não se mexe (empurrão, puxão com destino livre, 4.9, ou abdução do ET, logo depois do `abduct`, 4.13) | — |
| `abduct` | ET abduziu (logo após o `act` dele, só se houver abduzido e alvo válido, 4.13.4) | `id`/`pos` = abduzido na casa de origem, `cell` (casa do ET), `to` (alvo) |
| `drop` | ET soltou o abduzido no alvo (no lugar do `move`; depois podem vir `burn`, ou `dirty` e `splash`; drone: nada depois; 4.13.5) | `from`, `to` (sem `pos`) |
| `fire_trail` | Mula deixou fogo (um por Mula, depois dos golpes dela; só se a linha tem Mata ou Trilha, 4.12) | `cells` (Mata/Trilha da linha, perto→longe, inclusive casas já em fogo; nunca Rio) |
| `blaze` | Boitatá incendiou a trilha (logo após o `act`, só se `F` não vazia) | `cells` (ordem de leitura) |
| `ricochet` | Batatão girou (no máximo um por Batatão) | `cell` (casa onde a bola estava ao girar: último passo, ou a do Batatão), `dir` (direção nova, 0–3) |
| `charm` | Boto encantou (logo após o `act` dele, só se houver alvo, 4.7) | `id`/`pos` = alvo, `cell` (casa do Boto), `cells` (vizinhas ortogonais do alvo dentro do grid e sem Pedra, ordem de leitura) |
| `gold` | Mãe-de-Ouro derrotou (um por derrota causada por `hit` dela; logo depois do `defeat` e dos `shield_lost` daquele invasor, antes da casa seguinte; 4.11) | — (`id`/`pos` = o derrotado) |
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
`hand` é a lista exata da fase: o Caramelo aparece nela quando está na fase (o carregador nunca
acrescenta guardião). A ordem da lista não muda nenhuma regra (a interface ordena pela ordem de
ação; convenção do Caramelo a mais em 10.7.4). `par` = menor número de guardiões que vence em
Poder 1 (10.1, 10.2); com o Caramelo a mais, `par` = tamanho da mão − 1.
`tutorial` (opcional, booleano; ausente = `false`): fase de ensino, isenta das regras 10.3 e
10.4 (o validador já faz assim desde a v1; P33 só documenta).
`lesson` (opcional, texto): id do guardião da lição (10.8). Precisa estar em `hand` e não pode
ser `caramelo`; senão o carregador recusa a fase com
`'lesson' precisa ser um guardião da mão, sem ser o Caramelo.`
`meta.recommended_power` (P17) = menor Poder P ∈ {1, 2, 3} em que a fase tem alguma vitória
(`0` se nenhum); pela regra 10.1 é 1 em toda fase válida. `meta.boost_power` = menor P com
vitórias ≥ 5× as de Poder 1 (senão 1): só informativo (era o antigo `recommended_power`).
`period` é opcional (`"dia"` ou `"noite"`; ausente = `"dia"`; outro valor recusa a fase,
seção 6). As demais chaves do exemplo, menos `margin_cap` e `meta`, são obrigatórias.
Símbolos do mapa: `. ~ # =`. Invasores podem começar em Mata, Rio ou Trilha; nunca em Pedra.

## 10. Regras de qualidade de fase

1. Existe ao menos uma solução em Poder 1 com `par` guardiões (validador).
2. Nenhuma solução em Poder 1 usa menos que `par` guardiões. Conta todo subconjunto da mão, com
   ou sem o Caramelo: se o Caramelo a mais faz vencer com menos, a fase reprova (`PAR ERRADO`).
3. Fases de capítulo (não tutorial): soluções em Poder 1 **de tamanho `par`** entre 1 e 6,
   somando todos os subconjuntos da mão desse tamanho. Com o Caramelo a mais, entram as que o
   usam no lugar de outro guardião; as de `par` + 1 guardiões não contam. Passou de 6: a fase
   não ganha o Caramelo a mais (10.7); esta regra não afrouxa.
4. **Teto de margem**: vitórias em Poder 2 ≤ `margin_cap` × vitórias em Poder 1
   (padrão 25), e Poder 2 economiza no máximo 1 guardião. "Vitórias" = soluções de todos os
   tamanhos com a mão inteira, no mesmo Poder para todos (com o Caramelo a mais, inclusive as de
   `par` + 1 guardiões).
5. Toda fase ensina ou combina algo, descrito em `meta.teaches`.
6. **Jogador sem gastar** (P17, só fases do jogo, não sandbox): `meta.recommended_power` ≤ o
   menor Poder que o "jogador sem gastar" tem entre os guardiões da mão ao chegar à fase
   (simulação exata em `docs/PROGRESSAO.md` §10). Junto com a regra 1, garante o GDD: quem não
   paga consegue 3★ em todas as fases com Poder 1.
   **Hoje esta regra é redundante** com as regras 1 e 2: enquanto as 3★ exigirem Poder 1 em
   todo guardião posicionado (seção 7) e toda fase precisar de solução em Poder 1,
   `recommended_power` é 1 em toda fase que passa na regra 1 e a regra 6 nunca reprova sozinha.
   Ela só passa a valer quando alguma fase puder exigir Poder > 1 (ex.: chefes, P21). O
   validador mostra à parte, só como informação, quantas fases têm `meta.boost_power` acima do
   Poder de quem não gasta (`docs/PROGRESSAO.md` §11.6).
7. **Caramelo na campanha** (D1, D2). Vale para as fases do jogo (`cap0_prototipo` — o Treino —,
   `cap1_mata`, `cap2_rio`, `cap3_interior`); não vale para sandbox, Desafio do Dia nem Infinito.
   1. A mão tem o Caramelo, salvo:
      (a) **tutorial solo** de outro guardião: `tutorial: true` e mão de 1 guardião que não é o
      Caramelo (ele aparece só na arte da fase, sem ficha na mão);
      (b) **adiadas**, lista fechada (11): c2-08, c3-03, c3-04, c3-11, c3-12, c3-13, c3-14,
      c3-16, c3-17, c3-19, c3-20.
      Fora disso: `SEM CARAMELO`. Fase da lista que já tem o Caramelo: `ADIADA COM CARAMELO`
      (tirar da lista).
   2. Mão = `par` (Caramelo **necessário**) ou mão = `par` + 1 com o Caramelo (Caramelo
      **a mais**). Qualquer outra folga: `FOLGA (mão N, par P)`.
   3. Caramelo a mais: existe solução em Poder 1 de tamanho `par` **sem** o Caramelo (senão
      `SEM VITORIA SEM CARAMELO`) e a fase declara `lesson` (senão `FALTA LESSON`).
   4. Com o Caramelo a mais, ele é o **último** da lista `hand`: assim o exemplo do solucionador
      (dica, `data/hint_examples.json`, simulação do jogador sem gastar) é o mesmo da mão sem ele.
8. **Âncora** (guardião da lição). Fase com `lesson`: nenhuma solução em Poder 1 de tamanho
   `par` vence sem o guardião `lesson` (leitura estrita do Infinito, DECISOES 2026-12-07).
   Conferência: `Rules.solve` numa cópia da fase com a mão sem `lesson` e `max_size = par` dá
   `par = -1`; senão `ANCORA SOBRA (<lesson>)`. Obrigatória com o Caramelo a mais (10.7.3),
   tutorial ou não. Com mão = `par` é sempre verdadeira (toda solução usa a mão inteira).
