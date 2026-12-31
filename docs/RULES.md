# Regras do Caramelo e os Lendários — especificação v1

Fonte única da verdade das regras. Código (`scripts/rules*.gd`) e testes (`tests/`)
seguem este arquivo. Quem muda regra muda **primeiro aqui**, depois os testes,
depois o código. Só o agente `designer-regras` edita este arquivo.

Versão: 1.15 (2026-12-31, pedido do Marco de fazer o jogo completo: Cuca, Caipora e Boi-bumbá entram no jogo; o Boi-bumbá vale pela alternativa B "Roda do boi", 4.16.16, com a ordem global sempre fixa; 3.1, 3.2, 3.3 e 8 ajustadas; 10.9 conferida pelo validador; nenhuma resolução antiga muda) · 1.14.1 (2026-12-18, cores de jogo aprovadas pelo Marco em 4.14.13, 4.15.13 e 4.16.13, contorno `#3A2A20`; nenhuma resolução muda) · 1.14 (2026-12-18, Marco confirmou as raridades provisórias e as letras `CC`/`CP`/`BB`; alternativa B do Boi-bumbá em 4.16.16, ativada só se a medição do P66 passar de 5 s; 3.3 só no texto da origem do Poder, P43, sem mudar a resolução) · 1.13 (2026-12-18, aprovação do Marco da PROPOSTA_HABILIDADES §6: Cuca 4.14 na ordem 1 com renumeração da ordem global, Caipora 4.15 e Boi-bumbá 4.16 como passivos de fase 0, etapas novas na 3.1, pares do Boi no fim da 3.2, eventos `frog`/`mark`/`dance`, 5.3.5 e regra de qualidade 10.9; cor do ET corrigida em 4.13.12; a implementar no P64–P66, só sandbox) · 1.12 (P33: Caramelo na campanha — 2.4, 2.8, 7.5–7.6, campos `tutorial` e `lesson` na seção 9, 10.2–10.4 precisadas, 10.7 e 10.8; P22: ET de Varginha, 1º guardião de temporada, ordem 4 com renumeração da ordem global, campo `target`, soltura e eventos `abduct`/`drop`; P17: Poder por guardião vindo do perfil, estrelas só dos posicionados, `meta.recommended_power` redefinido, regra de qualidade 10.6; meta-jogo em `docs/PROGRESSAO.md`; P15: Mãe-de-Ouro e evento `gold` detalhados; P14: Mula sem Cabeça e fogo detalhados, Influencer precisado; P13: Lobisomem e Período detalhados; P11: Cobra Grande detalhada; P10: Boto e Caçador de Drone detalhados; P09: Galafuz, Garimpeiro e rio sujo detalhados, Iara precisada; P07: Batatão detalhado; P06: Curupira detalhado; P05: Trilha e Boitatá) · escopo: 12 guardiões de lançamento (capítulos 1–3) + 1 de
temporada (ET de Varginha, 4.13), 7 invasores, 4 terrenos. No jogo completo, nas Fases
dos Convidados (PROGRESSAO §27): Cuca (paga, 4.14), Caipora (temporada, 4.15) e Boi-bumbá
(temporada, 4.16).
Fora do escopo v1: chefes (ver P21), os outros guardiões de temporada
(Loira, Homem do Saco, Chupa-cabra).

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
   escudos do Influencer, pegadas do Curupira, **marca da Caipora** (4.15), **dança do
   Boi-bumbá** (4.16). Cada etapa termina antes da seguinte
   (todos os `dirty`, depois todos os `shield`, depois todos os `pegadas`, depois todos os
   `mark`, depois todos os `dance`). Vários
   Garimpeiros: na ordem da lista de invasores da fase (`id`), 5.1. Vários
   Influencers: na ordem da lista (`id`), 5.2. Vários
   Curupiras: um evento `pegadas` por Curupira, na ordem dos posicionamentos. Várias
   Caiporas: um `mark` por Caipora, na ordem dos posicionamentos. Vários Bois-bumbás: um
   `dance` por Boi, na ordem dos posicionamentos.
   A etapa vale por **tipo**, não por invasor: um Influencer com `id` menor que um
   Garimpeiro ainda dá escudo depois de todos os `dirty`.
2. **Ações**, uma vez por guardião posicionado, na ordem global abaixo, que nunca muda.
3. **Fim**: vence se nenhum invasor estiver vivo.

### 3.2 Ordem global de ação

| Ordem | Guardião | Tipo | Cap. | Raridade |
| --- | --- | --- | --- | --- |
| P | Curupira | terrestre, direcional, passivo (sem ação) | 1 | Raro |
| P | Caipora | terrestre, passiva (sem ação), 4.15 | T | Épico |
| P | Boi-bumbá | terrestre, passivo (sem ação), 4.16 | T | Épico |
| 1 | Cuca | terrestre, 4.14 | Pg | Mítico |
| 2 | Mula sem Cabeça | terrestre, direcional | 3 | Épico |
| 3 | Caramelo | terrestre, direcional | 1 | Inicial |
| 4 | Cobra Grande | aquática | 2 | Lendário |
| 5 | ET de Varginha | terrestre, com alvo (`target`) | T | Mítico |
| 6 | Boto | terrestre | 2 | Épico |
| 7 | Saci | terrestre | 1 | Raro |
| 8 | Batatão | terrestre, direcional | 1 | Raro |
| 9 | Boitatá | terrestre | 1 | Épico |
| 10 | Galafuz | aquático | 2 | Épico |
| 11 | Iara | aquática | 2 | Raro |
| 12 | Lobisomem | terrestre | 3 | Épico |
| 13 | Mãe-de-Ouro | terrestre | 3 | Lendário |

Cap. `T` = temporada (fora dos capítulos); `Pg` = paga, fora dos capítulos (PROGRESSAO §15).
Raridade de Cuca (Mítico), Caipora (Épico) e Boi-bumbá (Épico): provisória, **adotada pelo
Marco** em 2026-12-18 (DECISOES), com as letras `CC`, `CP` e `BB`; não muda regra.
P22 renumerou a ordem a partir do Boto (era 4–11, agora 5–12) para o ET entrar na ordem 4;
a v1.13 renumerou tudo +1 para a Cuca entrar na ordem 1 (Mula 1 → 2, …, Mãe-de-Ouro 12 → 13).
Nas duas vezes a **sequência relativa** dos guardiões antigos não mudou, então nenhuma
resolução antiga muda. Dois guardiões do mesmo tipo agem na ordem dos posicionamentos.

**Passivos** (Curupira, Caipora, Boi-bumbá) não agem na fase de ações: a vez deles é a
etapa da fase 0 (3.1), nesta ordem: pegadas, marca, dança. No `scripts/data/guardians.gd`
a ordem dessas etapas não sai do campo `order`: ele só precisa ser único, menor que 1 e
diferente de −1 (valor que `Rules.order_index` devolve para id desconhecido).

A interface mostra a **posição relativa** entre os guardiões da fase (1, 2, 3…),
não o número global. Passivos mostram "P".

### 3.3 Dano

- **Dano de guardião** = multiplicador × Poder do guardião (Poder 1–3; Nv1 = solução pura).
  No invasor **marcado** pela Caipora (4.15) todo dano de guardião vale **+1** (antes do
  escudo); o de um guardião **na roda** do Boi-bumbá (par, 4.16.16) também vale **+1**. Os dois
  somam. Dano de ambiente não muda.
- **Poder**: número único (vale para todos) ou Dictionary por id de guardião
  (`{"caramelo": 2}`; id ausente = 1). Cada guardião usa só o seu Poder: o Poder de um nunca
  muda o dano de outro. De onde vem (`docs/PROGRESSAO.md` §8), **a partir do P43b** (M1; texto
  do P43, sem mudar a resolução): modo Teste = número fixo 1–3; Progressão (campanha, Treino,
  sandbox) e Infinito = 1, ou 2 para todos com a `Ajuda: Poder 2` ligada; Desafio do Dia = 1;
  Prova (P45) = o Poder do JSON da fase. Nenhum Poder vem de nível, ★ da carta, moeda ou
  compra. **Até o P43b**: modo Teste = número fixo 1–3; Progressão com evolução desligada = 1;
  com evolução ligada = Poder do nível de cada guardião desbloqueado (Nv 1–9 → 1, 10–19 → 2,
  20–30 → 3); guardião bloqueado ("emprestado") = 1. A resolução não sabe de nível, perfil, Ajuda
  nem modo: só recebe o Poder (número ou Dictionary, como acima).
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
   Invasor **sapo** (4.14) não é firme nem voa: nunca para aqui.
2. Se `destino` está fora do grid, é pedra, tem guardião ou tem invasor vivo:
   não entra, leva **1 (Bateu)**, movimento termina.
3. Se `destino` tem **pegada** do Curupira: não entra, leva **1 (Tonto)**, movimento termina.
   Como o passo 2 vem antes, pegada com invasor vivo em cima dá **Bateu**, não Tonto.
   Pegada só existe em Mata ou Trilha, então nunca para quem entra no rio (puxão da Cobra).
4. Entra em `destino` (evento `move`; no puxão da Cobra o evento é `pull`, no lugar do
   `move`, 4.9; na soltura do ET, `drop`, 4.13).
5. Se `destino` tem **fogo** da Mula: leva **1 (Queimou)** e continua (escudo absorve:
   `shield_block`, sem `burn`, e continua igual). Fogo só existe em Mata ou Trilha (4.12).
6. Se `destino` é rio: se o invasor é **Garimpeiro** (não sapo, 4.14) e a casa ainda não está suja, ela fica
   suja (evento `dirty` com `cells: [destino]`, 5.1); depois evento `splash`, movimento
   termina (o Turista para de deslizar). Rio já sujo: só `splash`.
7. Turista (não sapo, 4.14): repete a partir de 1 com a mesma direção. Outros: movimento termina.
   (A soltura do ET não tem direção: o Turista **não** desliza, 4.13.5.)

Um invasor derrotado no meio do movimento para na hora.
Trilha não muda nada nesta regra: é casa de terra comum (seção 1).
**Puxão da Cobra** (4.9): o destino é sempre uma casa de Rio já conferida como livre, então
os passos 2, 3 e 5 nunca acontecem (sem Bateu, Tonto nem Queimou: pegada e fogo só existem
em Mata ou Trilha) e o passo 6 sempre encerra (o Turista não desliza). Sem casa livre não
há movimento nenhum (nem Bateu, nem `firm`).

---

## 4. Guardiões

`P` = Poder do guardião. "Invasor terrestre" = qualquer invasor que não voa (drone sapo é
terrestre, 4.14). Números de ordem dos títulos: os da 3.2 (v1.13).

### 4.1 Caramelo — latido (ordem 3)
Linha a partir da casa vizinha na direção dele, até pedra, guardião ou borda
(invasores **não** param a linha). Processa os invasores da linha do **mais distante
para o mais próximo**: cada um leva `P` e depois é empurrado 1 casa na direção do latido.
Drone na linha (5.3): o latido passa sem efeito: sem dano, sem empurrão, sem evento, e a
linha continua além dele (os outros invasores da linha são processados normalmente; quem
é empurrado contra o drone leva Bateu).

### 4.2 Saci — redemoinho (ordem 7)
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

### 4.4 Batatão — bola de fogo (ordem 8)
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

### 4.5 Boitatá — trilha em chamas (ordem 9)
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
   Mula). Quem sai da trilha antes da ordem 9 escapa; quem entra antes queima (inclusive
   quem o ET solta na trilha, 4.13).
6. Alcance (`reach_cells` e `act.cells`) = `F` em ordem de leitura; `[]` sem brasa.
   Não depende de invasores nem de outros guardiões.
7. Interface: em cada casa de `blaze.cells` aparece `Fogo!`. Ao posicionar o Boitatá
   sem brasa, a mensagem é `Boitatá posicionado. Sem trilha do lado: ele não vai agir.`
   e, na resolução, o `act` dele com `cells: []` mostra `Sem trilha!` na casa dele.

### 4.6 Iara — canto (ordem 11)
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
   Iara (em terra ou rio) ele leva `P`. Exceção: **Garimpeiro sapo** (4.14) não suja o rio
   em que entra depois do feitiço; solto ou empurrado num rio limpo, é afogado como qualquer
   terrestre (o item 1 lê só a casa).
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

### 4.7 Boto — encanto (ordem 6)
Terrestre, **não direcional**, sem passivo (não faz nada na fase 0).
1. **Alvo**: no começo da ação, entre os invasores vivos **terrestres** (drone nunca, 5.3),
   o de menor distância de Manhattan (`|dx| + |dy|`) até o Boto, se essa distância for
   **≤ 3**. Empate: ordem de leitura da casa atual (y, depois x). Vale a casa **do momento**:
   quem foi empurrado, puxado ou solto antes (Mula 2, Caramelo 3, Cobra 4, ET 5) conta na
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

### 4.8 Galafuz — fogo no rio (ordem 10)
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
5. **Ordem 10**: quem foi empurrado, puxado ou solto no rio antes (Mula 2, Caramelo 3,
   Cobra 4, ET 5) já conta; e age **antes da Iara (11)**: um invasor em rio limpo leva `P` do Galafuz e
   depois `2 × P` da Iara, se ainda estiver vivo.
6. **Alcance** (`reach_cells` e `act.cells`) = todas as casas de Rio do mapa exceto a dele,
   em ordem de leitura. Depende só do mapa e da casa dele: não depende de guardiões
   (`occ`), invasores nem sujeira. `act` sempre emitido (`cells: []` se o único rio é o dele).
7. **Interface**: letra `GZ`, cor azul-claro provisória (precisa contrastar com rio e rio
   sujo). Mensagem ao posicionar: `Galafuz posicionado.`. Na resolução, `act` mostra o grito
   da tabela na casa dele; `hit` mostra `-P` no invasor.

### 4.9 Cobra Grande — puxão e aperto (ordem 4)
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
7. **Ordem 4**: depois de Mula (2) e Caramelo (3), a Cobra vê as casas do momento: quem foi
   empurrado para a margem é puxado; quem saiu dela escapa. ET (5), Boto (6), Saci, Batatão,
   Boitatá, Galafuz (10) e Iara (11) já veem o puxado no rio (Galafuz acerta; Iara afoga se o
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

### 4.10 Lobisomem — ataque em volta (ordem 12)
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
7. **Ordem 12**: vê casa, vida e escudo **do momento**: depois de Mula (2), Caramelo (3),
   Cobra (4) e ET (5) — quem foi empurrado, puxado ou solto numa vizinha é acertado na casa
   nova; quem saiu escapa — e depois de Boto, Saci, Batatão, Boitatá, Galafuz e **Iara (11)**:
   quem eles derrotaram já saiu do grid (sem evento); quem eles feriram chega com a vida que
   sobrou. Age antes da Mãe-de-Ouro (13), que vê a vida que ele deixou.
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
    depois da Iara. Revisto na v1.13: **não vale** com Cuca (4.14.12) nem com Boi-bumbá
    (4.16.12); vale com Caipora (4.15.12). Os três ficam fora do gerador.
12. **Interface**: letra `LO`, cor roxo-acinzentada provisória. Pré-visualização: as casas
    de `reach_cells`. Mensagem ao posicionar: de dia `Lobisomem posicionado.`; à noite
    `Lobisomem posicionado. De noite ele bate triplo!`. Na resolução: `act` mostra o grito
    `Auuu!` na casa dele (dia e noite, também sem ninguém em volta); `hit` mostra `-D` (o
    `dmg` do evento) no invasor.

### 4.11 Mãe-de-Ouro — garimpo (ordem 13)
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
8. **Ordem 13**: é a **última** da ordem global (só os pares do Boi-bumbá, 4.16, agem
   depois dela); vê casa, vida e escudo **do momento**, depois de todos os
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

### 4.12 Mula sem Cabeça — investida (ordem 2)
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
   empurrão do Caramelo (3), o deslize do Turista e a soltura do ET (5, 4.13.5); o puxão da
   Cobra (4) só entra em Rio,
   então nunca queima (4.9). Batatão, Boitatá, Saci, Boto, Galafuz, Iara, Lobisomem,
   Mãe-de-Ouro e Curupira ignoram o fogo; o Boitatá não o espalha nem é aceso por ele.
8. **Ordem 2**: age logo depois da Cuca (1, 4.14), que não fere nem move ninguém; vê os
   invasores depois da fase 0 (escudos, rio sujo, pegadas e marca já feitos) e o sapo da Cuca
   (drone sapo leva o golpe dela). Período (seção 6) não muda nada.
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

### 4.13 ET de Varginha — raio trator (ordem 5)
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
   puxado antes por Mula 2, Caramelo 3 ou Cobra 4 conta na casa nova). É sempre o mais perto,
   mesmo que a abdução não sirva para nada. Sem ninguém a ≤ 3: só o `act`, nada acontece.
4. **Abdução**: evento `abduct` (`id`/`pos` = abduzido na casa de origem, `cell` = casa do ET,
   `to` = alvo). Depois, o primeiro caso que valer:
   1. **Tratorzão** (e todo invasor firme, 3.4.1): `firm`; fica onde está; nada mais.
   2. **Alvo = casa atual do abduzido**: volta para a mesma casa; nada mais (não "entra" em
      nada: sem dano, sem evento, mesmo com pegada ou fogo ali).
   3. **Drone** (voa, 5.3): alvo com guardião ou invasor vivo → fica, sem evento. Senão vai
      para o alvo (`drop`) e nada mais: ignora pegada, fogo, Trilha e Rio (sem `splash`, sem
      `dirty`; no Rio continua não ficando "na água"). Nunca leva dano do ET.
   4. **Outro invasor** (terrestre que se move): **soltura** (item 5). Tratorzão sapo e drone
      sapo (4.14) caem aqui: não são firmes nem voam.
5. **Soltura** = o movimento 3.4 com `destino` = alvo (não precisa ser vizinho), passos 2 a 6:
   1. alvo com **guardião** ou **invasor vivo**: não entra, leva **1 (Bateu)**, fica na casa
      de origem. Quem ocupa o alvo não leva nada.
   2. alvo com **pegada**: não entra, leva **1 (Tonto)**, fica na casa de origem.
   3. entra no alvo: evento `drop` (`id`, `from`, `to`) no lugar do `move`.
   4. alvo com **fogo** da Mula: leva **1 (Queimou)** e fica lá.
   5. alvo é **Rio**: Garimpeiro em rio limpo suja a casa (`dirty`, 5.1.4); depois `splash`.
      Rio já sujo: só `splash`. Soltar no rio **não afoga** por si: quem afoga é a Iara (11).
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
   - **Iara (11)**: solto em Rio **limpo** é afogado (`2 × P`) se a Iara agir com ele vivo lá;
     solto colado na Iara (em terra ou rio sujo) leva `P`. Garimpeiro solto em rio limpo suja
     a casa e não é afogado (4.6.2; Garimpeiro sapo não suja e é afogado, 4.14).
   - **Galafuz (10)**: solto em qualquer Rio (sujo ou não) leva `P`.
   - **Boitatá (9)**: solto numa Trilha de `F` leva `2 × P`. Drone solto na trilha: nada.
   - **Cobra (4)** age antes: quem o ET solta na margem ou no rio dela não é puxado nem
     apertado. O ET pode abduzir quem a Cobra acabou de puxar.
   - **Mula (2)**: o fogo da linha dela queima quem é solto lá. **Curupira**: pegada no alvo
     dá Tonto e o invasor não entra. **Caramelo (3)**: empurra antes; o ET vê a casa nova
     (e o latido, que fere antes de empurrar, já gastou o escudo de quem ele acertou).
   - **Cuca (1)**: age antes; o ET leva o Tratorzão sapo e solta o drone sapo como terrestre.
   - **Boto (6)**, **Saci (7)**, **Batatão (8)**, **Lobisomem (12)**, **Mãe-de-Ouro (13)**:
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
12. **Interface**: letra `ET`, cor **vermelha** `#CC2E5C` (`Color(0.80, 0.18, 0.36)`; flutuante
    `#DE7795`; DECISOES 2026-12-17, era verde-limão). Pré-visualização: a zona e o alvo com um
    **círculo pontilhado branco** (`Color(1, 1, 1)`, sobre o contorno escuro que já existe com
    arte), e a linha tracejada fraca do ET até o alvo na cor do ET. Branco, e não ciano: o
    ciano some sobre o Rio e se confunde com Iara e Galafuz; o vermelho do ET parece fogo da
    Mula; o amarelo já é a dica. O branco contrasta com Mata, Rio, Pedra e com a pele vermelha
    e não tem outro significado no tabuleiro. Mensagem ao posicionar:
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

### 4.14 Cuca — vira sapo (ordem 1)
Guardiã **paga** (PROGRESSAO §15), raridade **Mítico** (provisória, adotada pelo Marco em
2026-12-18), letra `CC`, id `cuca`, artigo `a`.
Terrestre (só fica em Mata, seção 2), **não direcional**, sem passivo (nada na fase 0), sem
`target`. Resumo para o jogador: **"a Cuca transforma em sapo o invasor especial mais perto; o
sapo é um invasor comum"**.
1. **Zona** = as casas a distância de Manhattan **1 a 3** da Cuca, dentro do grid, que não são
   Pedra, em ordem de leitura (0 a 24; a mesma do Boto e do ET). Nada bloqueia nem desvia:
   Pedra, Rio, Trilha, guardiões, invasores, drone, pegadas, fogo e rio sujo.
2. **Candidatos**: invasores vivos dos tipos `trator`, `turista`, `garimpeiro`, `influencer` e
   `drone` que ainda **não são sapo**. Lenhador e Grileiro nunca são candidatos (não têm regra
   especial). **Alvo** = o candidato de menor Manhattan até a Cuca, se ela for **≤ 3**. Empate:
   ordem de leitura da casa atual. Vale a casa **do momento** (na ordem 1 é a de início; muda
   só se ela dançar, 4.16).
3. **Sem alvo**: só o `act`, nada acontece.
4. **Feitiço**: evento `frog` (`id`/`pos` = alvo na casa atual, `cell` = casa da Cuca). O alvo
   fica **sapo** até o fim da resolução: mesma casa, vida, escudo, marca da Caipora (4.15) e
   `id`. Daí em diante ele é um **invasor terrestre comum** para todas as regras:
   1. não é firme (3.4.1): o Caramelo o empurra, a Cobra o puxa, o ET o solta;
   2. não voa (5.3): todo guardião que acerta invasor terrestre o acerta; empurrado, puxado
      ou solto passa pelo movimento 3.4 inteiro (Bateu, Tonto, Queimou, `splash`);
   3. não desliza (3.4.7);
   4. não suja rio ao entrar (3.4.6, 5.1.4). Sujeira já feita fica (5.1.5).
   Drone sapo em Rio passa a estar **na água**, sem `splash` nem `dirty` no feitiço (não
   entrou): a Iara o afoga se a casa estiver limpa. A vida não muda (drone sapo tem 1).
5. **Influencer sapo**: logo depois do `frog`, um `shield_lost` por invasor que ainda tem
   escudo **não gasto dado por ele**, na ordem da lista (`id`). O escudo que o próprio
   Influencer recebeu de outro fica. Derrota posterior dele não gera mais `shield_lost`.
6. **Sem dano**: o feitiço não fere, em Poder nenhum (sem `hit`). O Poder da Cuca não muda
   nada, mas conta para as estrelas (seção 7). Período não muda nada. Não move ninguém, não
   deixa fogo, não suja nem limpa rio, ignora pegadas e a marca da Caipora.
7. **Duas Cucas**: agem na ordem dos posicionamentos; a segunda vê o sapo da primeira (não o
   escolhe de novo e fica com o próximo candidato).
8. **Ordem 1**: age antes de todos os outros com ação, então todos veem o sapo. Se ela for par
   do Boi-bumbá (4.16), age no fim, com as casas e vidas daquele momento.
9. **Eventos**: `act` (sempre; `cells` = zona) → `frog` → `shield_lost` (só Influencer, item 5).
10. **Interações** (consequências, sem regra extra): Caramelo (3) empurra Tratorzão e drone
    sapos (podem bater, ficar tontos, queimar, cair no rio); Turista sapo para na primeira casa.
    Cobra (4) puxa Tratorzão e drone sapos da margem e os aperta. ET (5) solta os dois pela
    soltura completa (4.13.4.4). Boto (6) pode encantar o drone sapo e o encantado o acerta.
    Mula, Boitatá, Galafuz, Iara, Lobisomem e Mãe-de-Ouro acertam o drone sapo como terrestre;
    Saci e Batatão continuam acertando. Iara: Garimpeiro sapo pode ser afogado (4.6.2).
11. **Alcance** (`reach_cells` e `act.cells`) = a zona (item 1). Depende só do mapa e da casa da
    Cuca: não lê guardiões (`occ`) nem invasores.
12. **Solucionador** (contratos da skill `nova-mecanica`, passo 4):
    - `reach_cuca` = item 11. Superconjunto (só o alvo muda, e ele está na zona; `shield_lost`
      fora do alcance não é dano, movimento nem derrota, como no Boto); só encolhe trivialmente.
    - `touch_cuca(st, p)` = `[casa do alvo]` no começo da ação, ou `[]`; usar a **mesma** função
      de escolha de `act_cuca`.
    - `max_dmg_cuca(power, etype)` = **0** em todo tipo; `never_clears_cuca` = verdadeiro
      (nunca derrota). Sem `idle_` (não é direcional), sem `act_class_`.
    - Estado sapo por invasor, copiado por `copy_from` e zerado por `reset`.
    - **Tetos dos outros** (otimização 9): `max_dmg_X(power, etype)` precisa valer para o
      **tipo efetivo** (sapo = terrestre comum: drone sapo não tem teto 0, Tratorzão sapo se
      move). O `solver-engineer` decide entre ler o tipo efetivo depois da ação da Cuca (ela é
      a 1ª) ou usar o pior caso entre o tipo e "terrestre comum" quando a Cuca está na mão.
    - Fora do gerador, do Infinito, do Desafio do Dia e do banco: ela distingue Garimpeiro de
      Grileiro, o que quebra o `_dirt_decides` (4.10.11).
13. **Interface**: letra `CC`, cor **anil** `#5A4DBF` (`Color(0.353, 0.302, 0.749)`; flutuante
    `#948BD5`, `lightened(0.35)`, 4,51:1, não reduzir; DECISOES 2026-12-18), grito
    `Vira sapo!` (no `act`, na casa dela). Mensagem ao posicionar: `Cuca posicionada.`.
    Pré-visualização: a zona e um selo verde de sapo no alvo calculado no estado inicial. Na
    resolução: `frog` mostra `Virou sapo!` no alvo; `act` **sem** `frog` logo depois mostra
    `Ninguém pra enfeitiçar!` na casa dela. O sapo fica com o selo até o fim da resolução ou
    até ser derrotado. Passo a passo (CARTOES §5.3): `O <Invasor> virou sapo.`
14. **Meta-jogo** (PROGRESSAO §15): paga, emprestada em Poder 1 a quem não comprou; só nas
    fases `data/levels/convidados/cc-*.json` (PROGRESSAO §27); nunca na campanha, no Treino, no Infinito,
    no Desafio do Dia nem no banco. Toda fase com ela na mão passa na regra 10.9.
15. **Casos de exemplo** (mínimo para o `test-writer`; os 12 primeiros são os da PROPOSTA_CUCA
    §7, com a ordem renumerada). Mapa e peças lado a lado; terreno `.` Mata, `~` Rio, `#` Pedra;
    invasores (maiúsculas) `T` Tratorzão, `U` Turista, `G` Garimpeiro, `I` Influencer, `D`
    drone, `L` Lenhador, `R` Grileiro; guardiões (minúsculas) `k` Cuca, `p` Caipora, `b`
    Boi-bumbá, `c` Caramelo, `s` Saci, `i` Iara, `w` Lobisomem, `m` Mãe-de-Ouro, `e` ET, `u`
    Mula, `o` Cobra, `g` Galafuz, `r` Curupira; `*` = alvo do ET. `id` = posição na lista de
    invasores do caso (0, 1, …). Poder 1, dia, salvo indicação. "Sem X" = mesma fase e posições
    sem X. Linhas não desenhadas são Mata vazia.
    1. **Básico: Tratorzão sapo bate na pedra.** `c` (0,2) dir 1 · `T` (3,2) · `#` (4,2) · `k`
       (2,4) (Manhattan 3). `act cuca` → `frog T` → `act caramelo` → `hit T 1` (vida 2) →
       `bump T 1` (vida 1). Derrota. Sem a Cuca: `hit` (vida 2) → `firm`.
    2. **Pedra não bloqueia (só sai da zona).** `k` (0,0) · `#` (1,0) · `D` (2,0) · `w` (3,1).
       `act cuca` com 8 casas (zona do canto sem (1,0)) → `frog D` → `act lobisomem` → `hit D 1`
       → `defeat D`. Vitória. Sem a Cuca: o Lobisomem não acerta drone; derrota.
    3. **Guardião não bloqueia; Turista sapo não desliza.** `c` (2,3) dir 1 · `U` (3,3) · `k`
       (1,4) (Manhattan 3, com o Caramelo no meio). `frog U` → `hit U 1` (vida 1) → `move`
       (3,3)→(4,3), fim. Derrota. Sem a Cuca: `move` (4,3), `move` (5,3), `bump` na borda →
       `defeat` → vitória (a Cuca nem sempre ajuda).
    4. **Borda e limite de 3.** `k` (0,0) · `D` (3,1) (distância 4) · `T` (1,2) (distância 3).
       `act cuca` `cells` = (1,0),(2,0),(3,0),(0,1),(1,1),(2,1),(0,2),(1,2),(0,3) → `frog T`. D
       continua drone. Derrota.
    5. **Rio: drone sapo afogado.** Rio em (4,1),(4,2),(4,3) · `i` (4,1) · `D` (4,2) · `k` (2,3).
       `frog D` (sem `splash`, sem `dirty`) → `act iara` → `drown D 2` → `defeat`. Vitória. Sem
       a Cuca: a Iara ignora o drone; derrota.
    6. **Garimpeiro sapo não suja (ET + Iara).** Rio em (4,1),(4,2),(4,3) · `G` (1,1) · `i`
       (4,1) · `k` (0,2) · `e` (2,3) com `*` (4,2). Fase 0 sem `dirty` (G sem rio colado).
       `frog G` → `act et` → `abduct G` → `drop` (1,1)→(4,2) → `splash` (sem `dirty`) → `act iara`
       → `drown G 2` → `defeat`. Vitória. Sem a Cuca: `drop` → `dirty` (4,2) → `splash` → Iara:
       rio sujo, G colado → `hit G 1` (vida 1); derrota.
    7. **Influencer sapo desfaz escudos (Lobisomem + Mãe-de-Ouro).** `I` (2,2) id 0 · `L` (2,1)
       id 1 · `R` (3,2) id 2 · `w` (3,1) · `k` (0,3) (I a 3) · `m` (5,4). Fase 0: `shield L`,
       `shield R`. `frog I` → `shield_lost L` → `shield_lost R` → Lobisomem: `hit L 1` `defeat` ·
       `hit I 1` `defeat` (sem `shield_lost`) · `hit R 1` (vida 1) → Mãe-de-Ouro: `hit R 1` →
       `defeat` → `gold`. Vitória. Sem a Cuca: L só `shield_block`; I cai e R perde o escudo; R
       cai pela Mãe; L sobra (fora da área dela); derrota.
    8. **Cuca enfeitiça, Caramelo empurra, Iara afoga.** Rio em (2,2),(2,3),(2,4) · `k` (1,0) ·
       `c` (0,2) dir 1 · `T` (1,2) · `i` (2,4). `frog T` → `hit T 1` (vida 2) → `move` (1,2)→(2,2)
       → `splash` → `act iara` → `drown T 2` → `defeat`. Vitória. Sem a Cuca: `hit` → `firm`; a
       Iara não alcança T na Mata; derrota.
    9. **Poder 2 (Bateu continua 1).** Caso 1 em Poder 2: `frog T` → `hit T 2` (vida 1) → `bump T
       1` (vida 0) → `defeat`. Vitória (no máximo ★). Sem a Cuca: `hit 2` (vida 1) → `firm`. O
       Poder da Cuca não muda o `frog`.
    10. **Empate e comuns ignorados.** `L` (2,1) · `k` (2,2) · `U` (4,2) · `D` (2,4). L a 1 não é
        candidato; U e D a 2: pela leitura (4,2) vem antes de (2,4) → `frog U`. D continua drone.
    11. **Tratorzão sapo no fogo da Mula.** `k` (1,0) · `c` (0,2) dir 1 · `T` (2,2) · `u` (3,5)
        dir 0. `frog T` → `act mula` → `fire_trail` (3,4),(3,3),(3,2),(3,1),(3,0) → `act caramelo`
        → `hit T 1` (vida 2) → `move` (2,2)→(3,2) → `burn T 1` (vida 1). Derrota. Sem a Cuca:
        `hit` → `firm`, vida 2.
    12. **Sem candidato.** `k` (2,2) · `R` (3,2) · `L` (2,3). Só o `act` da Cuca (flutuante
        `Ninguém pra enfeitiçar!`).
    13. **Duas Cucas.** `k` (0,0) e depois `k` (2,1) nos posicionamentos · `T` (1,1) · `U` (1,2).
        `act cuca` (0,0) → `frog T` (a 2; U a 3) → `act cuca` (2,1) → `frog U` (T, a 1, já é
        sapo). Invertendo a ordem dos posicionamentos: a de (2,1) faz `frog T`, a de (0,0) faz
        `frog U`.
    14. **Cobra puxa o Tratorzão sapo.** Rio em toda a coluna x = 3 · `T` (2,2) · `k` (0,2) · `o`
        (3,4). `frog T` → `act cobra` → `pull T` (2,2)→(3,2) → `splash` → `hit T 1` (aperto, vida
        2). Sem a Cuca: `firm` na margem e nenhum aperto.

### 4.15 Caipora — caçador marcado (passiva, fase 0)
Guardiã de **temporada** (fora dos capítulos), raridade **Épico** (provisória, adotada pelo Marco
em 2026-12-18), letra `CP`, id `caipora`, artigo `a`. Terrestre (só fica em Mata, seção 2), **não direcional**, **passiva**: não age na
ordem global, não emite `act`, não fere e não move ninguém (D8). Sem `target`. Resumo para o
jogador: **"a Caipora marca o invasor mais forte perto dela; cada golpe de guardião nele tira 1
a mais"**.
1. **Zona** = as casas a Manhattan **1 a 3** da Caipora, dentro do grid, sem Pedra, em ordem de
   leitura (a mesma de 4.14.1). Nada bloqueia nem desvia.
2. **Quando**: fase 0, depois de todos os `pegadas` e antes de todos os `dance` (3.1). Lê o
   estado dessa hora: invasores nas casas de início, vida cheia, escudos já dados.
3. **Alvo**: entre os invasores **terrestres** vivos em casas da zona, o de **maior vida**
   (`hp`; escudo não conta). Empate: menor Manhattan até a Caipora; depois ordem de leitura da
   casa. Drone nunca (na fase 0 ele voa; virar sapo depois, 4.14, não o torna marcável).
   Invasor já marcado por outra Caipora não é escolhido. Sem candidato: sem alvo.
4. **Marca**: o alvo fica **marcado** até o fim da resolução. A marca é do invasor (vai com ele
   quando se move; some quando ele é derrotado). Um invasor tem no máximo uma marca: o efeito
   não acumula.
5. **Efeito**: todo **dano de guardião** (`hit`, `drown`) que o marcado levar vale **+1**: dano
   = multiplicador × `P` + 1. Ex.: Caramelo, Saci, Batatão, Galafuz, Mula, Mãe-de-Ouro, golpe
   do encantado do Boto, aperto da Cobra e Iara colada: `P + 1`; Boitatá e `drown` da Iara:
   `2 × P + 1`; Lobisomem: `D + 1`. O +1 entra **antes** do escudo: o escudo absorve 1 do total
   (`shield_block` e, se sobrar, `hit` com total − 1). O `dmg` do evento já vem com o +1.
   **Dano de ambiente continua 1**: Bateu, Tonto e Queimou não ganham nada. Ação que não fere
   (puxão da Cobra, abdução do ET, encanto do Boto no próprio alvo, `frog`) não ganha nada.
6. **Mãe-de-Ouro**: a condição continua `vida ≤ P` (4.11.2; a marca não muda quem ela
   escolhe); o golpe vale `P + 1`.
7. O **Poder da Caipora** não muda nada (o +1 é fixo), mas conta para as estrelas (seção 7).
   Período não muda nada.
8. **Duas Caiporas**: na ordem dos posicionamentos; a segunda não escolhe quem a primeira
   marcou (fica com o próximo pela regra do item 3).
9. **Evento**: um `mark` por Caipora, sempre: `cell` = casa da Caipora; `id`/`pos` = marcado
   (na casa de início); sem alvo, `id = -1` e `pos` = casa da Caipora. Sem `act`.
10. **Como guardião**: ocupa a casa dela (linhas, raios, bola, pegadas, Bateu de quem é
    empurrado contra ela) e conta para a regra de linha/coluna, como o Curupira. Nunca é par
    do Boi-bumbá (4.16).
11. **Alcance** (`reach_cells`, pré-visualização) = a zona (item 1). Depende só do mapa e da casa
    dela. A marca depende só do mapa, da casa da Caipora e do início dos invasores (não de
    guardiões), então a prévia é exata.
12. **Solucionador** (contratos da skill `nova-mecanica`):
    - Passivo de fase 0 (`phase0_caipora`), como o Curupira; `max_dmg_caipora` = 0; sem ação.
    - O contrato do P10 "fase 0 de passivo não altera invasores" ganha a exceção **"só a
      marca"**: estado por invasor, copiado por `copy_from` e zerado por `reset`; casa, vida e
      escudo não mudam na fase 0.
    - **Tetos** (otimização 9): com a Caipora na mão, `max_dmg_X(power, etype)` + 1 no
      terrestre para todo X com teto > 0 (cada guardião fere um mesmo invasor no máximo uma vez
      por ação). Caramelo continua `-1`; ET continua 1 (só ambiente); Cuca continua 0.
    - Subconjunto com dois tipos passivos (Curupira + Caipora, Caipora + Boi) hoje cai na busca
      direta (`rules.gd`: passivos "todos do MESMO tipo"); medir.
    - Não quebra o `_dirt_decides` (fase 0, não lê sujeira, Garimpeiro e Grileiro têm a mesma
      vida), mas fica fora do gerador, do Infinito, do Desafio e do banco (temporada, sandbox).
13. **Interface**: letra `CP`, cor **verde-folha** `#73B326` (`Color(0.451, 0.702, 0.149)`;
    flutuante `#A4CE72`, `lightened(0.35)`; DECISOES 2026-12-18), grito
    `Marcado!`. Na mão: `P`. Mensagem ao posicionar: `Caipora posicionada.`. Pré-visualização:
    a zona e uma folha dourada no marcado. Na resolução: `mark` mostra `Marcado!` no marcado
    (com `id = -1`: `Ninguém pra marcar!` na casa dela) e a vez passa a ser dela (como o
    `pegadas`, CARTOES §5.4); a folha fica no marcado até ele cair ou a resolução acabar;
    `hit`/`drown` mostram o `dmg` do evento. Passo a passo: `A Caipora marcou o <Invasor>.`
    (`id = -1`: `Caipora: ninguém marcado.`).
14. **Meta-jogo**: temporada, fora de `GUARDIAN_ORDER` e dos desbloqueios (como o ET, 4.13.11);
    sempre emprestada (Poder 1) na Progressão; só nas fases `data/levels/convidados/cp-*.json`
    (PROGRESSAO §27).
15. **Casos de exemplo** (notação de 4.14.15):
    1. **Básico.** `c` (0,2) dir 1 · `T` (3,2) · `p` (3,3) (T a 1) · `s` (1,4) (diagonal
       (2,3),(3,2)). Fase 0: `mark T`. `hit T 2` (1 + 1, vida 1) → `firm` → Saci: `hit T 2` →
       `defeat`. Vitória. Sem a Caipora: `hit 1` → `firm` → Saci `hit 1` → T com 1; derrota.
    2. **Maior vida vence a distância; drone ignorado.** `p` (2,2) · `D` (3,2) a 1 · `L` (2,3)
       a 1 (vida 1) · `T` (4,3) a 3 (vida 3). `mark T`.
    3. **Escudo absorve 1 do total.** `I` (1,1) id 0 · `T` (2,1) id 1 · `s` (4,3) (diagonal
       (3,2),(2,1)) · `p` (2,4) (T a 3; I a 4, fora). Fase 0: `shield T`, `mark T`. Saci:
       `shield_block T` → `hit T 1` (vida 2). Sem a Caipora: só `shield_block`.
    4. **Empate: vida, depois distância, depois leitura.** `p` (2,2) · `R` (2,0) a 2 · `U`
       (0,2) a 2 · `G` (5,2) a 3 · `L` (2,3) a 1. Vida 2: R, U, G; menor distância: R e U;
       leitura: (2,0) antes de (0,2) → `mark R`.
    5. **Pedra e guardião não bloqueiam.** `p` (0,0) · `#` (1,0) · `T` (2,0) · `s` (1,1).
       `mark T` → `act saci` → `hit T 2` (vida 1). Sem a Caipora: `hit T 1` (vida 2).
    6. **Borda, fora da zona e sem alvo.** (a) `p` (0,0) · `T` (3,1) a 4 · `L` (0,3) a 3 →
       `mark L` (T está fora). (b) `p` (0,0) · `T` (5,5) → `mark` com `id = -1`, `pos` (0,0).
    7. **Rio: afogado com +1.** Rio em (3,1),(3,2),(3,3) · `i` (3,1) · `T` (3,3) · `p` (1,3).
       `mark T` → `act iara` → `drown T 3` (2 + 1) → `defeat`. Sem a Caipora: `drown 2`, vida 1.
    8. **Mãe-de-Ouro: escolhe pela vida, bate com +1 (Poder 2).** `m` (2,2) · `R` (3,3) · `p`
       (0,3) (R a 3). Poder 1: `mark R` → `act mae_de_ouro` e nada (vida 2 > 1). Poder 2: `hit R
       3` → `defeat` → `gold`. Vitória (no máximo ★).
    9. **Combo com a Cuca: marcado, enfeitiçado, empurrado, queimado no rio.** Rio em
       (3,2),(3,3),(3,4) · `k` (2,0) · `c` (0,2) dir 1 · `T` (2,2) · `p` (1,3) · `g` (3,4). Fase 0:
       `mark T`. `frog T` → `hit T 2` (vida 1) → `move` (2,2)→(3,2) → `splash` → `act galafuz` →
       `hit T 2` → `defeat`. Vitória. Sem a Caipora: vida 2 → Galafuz 1 → vida 1; derrota. Sem
       a Cuca: `hit T 2` → `firm`; o Galafuz não acerta T na Mata; derrota.
    10. **Dano de ambiente continua 1.** `c` (0,2) dir 1 · `T` (3,2) · `#` (4,2) · `k` (2,4) ·
        `p` (3,3). `mark T` → `frog T` → `hit T 2` (vida 1) → `bump T 1` (vida 0) → `defeat`.
        Vitória (sem a Caipora é o caso 4.14.15.1: derrota com vida 1).
    11. **Duas Caiporas.** `p` (0,0) e depois `p` (2,1) · `T` (1,1) · `R` (1,2). `mark T` (cell
        (0,0)) → `mark R` (cell (2,1); T já marcado).

### 4.16 Boi-bumbá — Roda do boi (passivo, fase 0)
**Em vigor desde 2026-12-31: a alternativa B, item 16** ("quem fica colado na diagonal do Boi
bate 1 a mais"). Ela substitui os itens 4, 9, 12, 13 e 15 e o resumo abaixo, que ficam só como
registro da primeira ideia (agir por último). Motivo em DECISOES 2026-12-31.

Guardião de **temporada** (fora dos capítulos), raridade **Épico** (provisória, adotada pelo
Marco em 2026-12-18), letra `BB`, id `boi_bumba`, artigo `o`. **Fallback**: se a medição do P66
passar de 5 s, vale a **alternativa B** (item 16) no que ela substitui. Terrestre (só fica em Mata, seção 2), **não direcional**, **passivo**:
não age na ordem global, não emite `act`, não fere, não move, não empurra (D8). Sem `target`.
Resumo para o jogador: **"quem fica colado na diagonal do Boi age por último"**.
1. **Diagonais** = as 4 casas `(x−1, y−1)`, `(x+1, y−1)`, `(x−1, y+1)`, `(x+1, y+1)` do Boi
   que estão dentro do grid (canto: 1; borda: 2; meio: 4).
2. **Pares** = os guardiões **com ação** posicionados nas diagonais (terrestres ou aquáticos).
   Passivos (Curupira, Caipora, outro Boi) nunca são pares. Pela seção 2 são no máximo 2 (um
   guardião colado na ortogonal é impossível: mesma linha ou coluna).
3. **Quando**: fase 0, última etapa (depois de todos os `mark`, 3.1). Depende só dos
   posicionamentos (casa e tipo): não lê mapa, invasores nem `occ` da resolução.
4. **Efeito na ordem**: os pares **não agem na vez deles**; agem **depois do último guardião da
   ordem global** (3.2), entre si na ordem global (dois do mesmo tipo: ordem dos
   posicionamentos). Quem não é par age na vez de sempre. Ninguém age duas vezes nem deixa de
   agir. A ação do par é a mesma (mesma casa, direção e alvo do ET), com o estado do momento.
5. **Vários Bois**: um `dance` por Boi, na ordem dos posicionamentos; os pares são a **união**:
   um guardião na diagonal de dois Bois dança uma vez só. Boi na diagonal de outro Boi não é
   par.
6. O **Poder do Boi** não muda nada, mas conta para as estrelas (seção 7). Período não muda
   nada. Cada par usa o próprio Poder.
7. **Evento**: um `dance` por Boi, sempre (mesmo `cells: []`): `cell` = casa do Boi, `cells` =
   casas dos pares dele, em ordem de leitura. Sem `act`. Na fase de ações, os `act` saem na
   ordem nova.
8. **Como guardião**: ocupa a casa dele (linhas, raios, bola, pegadas, Bateu de quem é
   empurrado contra ele) e conta para a regra de linha/coluna.
9. **Exceção ao D10** (DECISOES 2026-12-18): a ordem global continua fixa e visível; o jogador
   só muda a vez de quem ele põe na diagonal do Boi, e só com o Boi na mão (só sandbox).
10. **Função pura** `Rules.dancers(placements: Array) -> Array`: índices (crescentes) dos
    posicionamentos que dançam, pelos itens 1–5. A resolução e a interface usam a mesma.
11. **Alcance** (`reach_cells`, pré-visualização) = as diagonais (item 1) que não são Pedra nem
    Trilha (onde pode haver guardião), em ordem de leitura (0 a 4). Não toca invasor.
12. **Solucionador**:
    - `phase0_boi_bumba` não altera invasores (contrato do P10 intacto); `max_dmg` 0; as ações
      dos outros não mudam (contratos de cada guardião intactos). Só a **ordem** muda, e ela
      passa a depender das casas.
    - A busca incremental posiciona na ordem de ação e não serve direto. Proposta: para cada
      casa do Boi e cada conjunto `S` de pares possível (até 2 tipos com ação da mão;
      ≤ 1 + k + C(k, 2)), rodar com a ordem "resto + `S`", exigindo `S` nas diagonais e o resto
      fora delas. Alternativa correta e lenta: busca direta para subconjunto com Boi.
      **Medir antes dos testes** (`tools/bench_solver.gd`, Boi + 3 guardiões; teto de 5 s por
      `solve` em Poder 1 e em Poder 2; critério e gatilho fixos no P66). Pior tempo acima de
      5,0 s: entra a alternativa B (item 16).
    - Otimizações que supõem "o último da ordem global age por último" ((j), (k), (l), teto da
      vida perdida, `idle_` do 1º que age) valem sobre a **ordem efetiva**: conferir uma a uma.
    - `_dirt_decides` (4.10.11) **não vale** com Boi (um par pode mover depois da Iara, ex.:
      Caramelo dançando). Fora do gerador, do Infinito, do Desafio e do banco.
13. **Interface**: letra `BB`, cor **fúcsia** `#E040A0` (`Color(0.878, 0.251, 0.627)`; flutuante
    `#EB83C1`, `lightened(0.35)`; DECISOES 2026-12-18), grito
    `Ê, boi!`. Na mão: `P`. Mensagem ao posicionar:
    `Boi-bumbá posicionado. Na diagonal dele, age por último.`. Pré-visualização: as casas do
    alcance com uma fita; cada par com a mesma fita. Número da ordem: o par mostra **`Fim`** no
    lugar do número (ficha da mão e `Agora: Fim · <Guardião>`); os outros mantêm o de
    `Rules.relative_order`. Na resolução: `dance` mostra `Ê, boi!` na casa dele e
    `Por último!` em cada casa de `cells` (com `cells: []`: `Ninguém pra dançar!`) e a vez passa
    a ser dele (como o `pegadas`); a vez dos outros segue a ordem real dos `act`. Passo a passo:
    `O Boi-bumbá chamou <n> pra dançar.` (n = 0: `Boi-bumbá: ninguém pra dançar.`).
14. **Meta-jogo**: temporada, fora de `GUARDIAN_ORDER` e dos desbloqueios (como o ET, 4.13.11);
    sempre emprestado (Poder 1) na Progressão; só nas fases
    `data/levels/convidados/bb-*.json` (PROGRESSAO §27).
15. **Casos de exemplo** (notação de 4.14.15):
    1. **Básico: o Caramelo age depois do Saci.** `s` (0,0) (diagonal (1,1),(2,2)) · `R` (2,2)
       · `b` (3,4) · `c` (2,5) dir 0. Fase 0: `dance` `cells: [(2,5)]`. Saci: `hit R 1` (vida 1).
       Caramelo (fim): `hit R 1` → `defeat`. Vitória. Sem o Boi: Caramelo `hit R 1` → `move`
       (2,2)→(2,1); o Saci não acha ninguém; derrota.
    2. **Dois pares mantêm a ordem global; o resto age na vez.** `b` (2,2) · `u` (1,1) dir 1 ·
       `s` (3,3) · `c` (0,5) dir 0 · `L` (5,0). `dance` `cells: [(1,1),(3,3)]` → `act caramelo` →
       `act mula` → `fire_trail` (2,1),(3,1),(4,1),(5,1) → `act saci`. Derrota. Sem o Boi: mula,
       caramelo, saci.
    3. **Passivo não dança; ordem da fase 0.** `r` (1,1) dir 3 · `b` (2,2) · `p` (3,3) · `L`
       (5,5). `pegadas` (`cells: [(0,1)]`) → `mark` (`id = -1`, `pos` (3,3)) → `dance`
       (`cells: []`). Nenhum `act`.
    4. **Canto (1 diagonal); o Boi nem sempre ajuda.** `b` (0,0) · `c` (1,1) dir 1 · `s` (2,3) ·
       `R` (3,1). `dance` `cells: [(1,1)]` → `act saci` (nada) → `act caramelo` → `hit R 1` →
       `move` (3,1)→(4,1). Derrota. Sem o Boi: Caramelo empurra R para (4,1) e o Saci (diagonal
       (3,2),(4,1)) faz `hit R 1` → `defeat`; vitória.
    5. **Pedra não bloqueia; diagonal de Pedra sai do alcance.** `#` (2,1), (1,2) e (3,3) · `b`
       (2,2) · `s` (1,1). Alcance = (1,1),(3,1),(1,3). `dance` `cells: [(1,1)]`.
    6. **Guardião a 2 na diagonal não é par.** `b` (2,2) · `c` (1,1) dir 0 · `s` (4,4).
       `dance` `cells: [(1,1)]`; o Saci age na vez dele.
    7. **Rio: Cobra dançando puxa depois da Iara.** Rio em (2,2),(3,2),(4,2),(4,3) · `i` (2,2) ·
       `o` (4,3) · `b` (3,4) · `R` (3,1). `dance` `cells: [(4,3)]` → `act iara` (R na Mata, só na
       diagonal dela: nada) → `act cobra` → `pull R` (3,1)→(3,2) → `splash` → `hit R 1` (vida 1).
       Derrota. Sem o Boi: puxão, aperto (vida 1), Iara `drown R 2` → `defeat`; vitória.
    8. **Poder 2.** Caso 1 em Poder 2: `dance` → Saci `hit R 2` → `defeat` → `act caramelo`
       (ninguém). Vitória (no máximo ★). Sem o Boi: Caramelo `hit R 2` → `defeat`; vitória. O
       Poder do Boi não muda nada.
    9. **Dois Bois, par comum dança uma vez.** `b` (1,1) e depois `b` (3,3) · `s` (2,2) · `c`
       (0,4) dir 1. `dance` (1,1) `cells: [(2,2)]` → `dance` (3,3) `cells: [(2,2)]` → `act
       caramelo` → `act saci` (um só).
    10. **Combo com a Cuca.** Base do caso 4.14.15.1 (`c` (0,2) dir 1 · `T` (3,2) · `#` (4,2) ·
        `k` (2,4)). (a) `b` (1,3): `dance` `cells: [(0,2),(2,4)]` → `act cuca` → `frog T` → `act
        caramelo` → `hit T 1` → `bump T 1` (igual a sem o Boi: os dois pares mantêm a ordem
        global). (b) `b` (3,5): `dance` `cells: [(2,4)]` → `act caramelo` → `hit T 1` → `firm` →
        `act cuca` → `frog T` (tarde demais). Derrota com T em 2.
16. **Alternativa B — "Roda do boi": é a regra em vigor** (DECISOES 2026-12-31; escrita como
    fallback em 2026-12-18). **Substitui** os itens 4, 9, 12, 13 e 15 e o resumo do topo; continuam os itens 1–3
    (diagonais, pares, quando), 5 (vários Bois = união), 6, 7 (`dance`), 8, 10 (`Rules.dancers`),
    11 e 14. Resumo para o jogador: **"quem fica colado na diagonal do Boi bate 1 a mais"**.
    1. **Ordem**: nada muda. Todo guardião age na vez da 3.2; não existe a linha `Fim`; o D10
       continua sem exceção.
    2. **Efeito**: todo **dano de guardião** cuja fonte é um **par** vale **+1** (`hit` pela
       `source`; `drown` é sempre da Iara): dano = multiplicador × `P` + 1. Com dois do mesmo
       tipo, só o golpe do posicionamento que é par ganha +1. Pela `source`: golpe do encantado conta se o Boto é
       par; aperto, se a Cobra é par. Iara par: `drown` `2 × P + 1`, colado `P + 1`; Lobisomem
       par: `D + 1` em cada vizinha; Boitatá par: `2 × P + 1`. Mãe-de-Ouro par: a condição continua
       `vida ≤ P` (4.11.2), o golpe vale `P + 1`.
    3. **Sem acumular entre Bois**: par de dois Bois ganha +1 uma vez (união, item 5). **Acumula
       com a Caipora** (fontes diferentes): par acertando o marcado = multiplicador × `P` + 2.
       Conta: base, +1 do Boi, +1 da Caipora; depois o escudo absorve 1 do total (`shield_block`
       e, se sobrar, `hit`/`drown` com total − 1). O `dmg` do evento já vem com tudo.
    4. **Dano de ambiente continua 1**: Bateu, Tonto e Queimou nunca ganham +1, nem quando o
       empurrão é de um par. Ação sem dano não ganha nada: puxão, abdução e soltura do ET,
       `frog`, o encanto em si, o fogo deixado pela Mula. Cuca e ET pares: nada muda.
    5. O **Poder do Boi** não muda nada (o +1 é fixo), mas conta para as estrelas (seção 7).
       Período não muda nada.
    6. **Eventos**: `dance` como no item 7. Na fase de ações os `act` saem na ordem global de
       sempre. Sem evento novo.
    7. **Solucionador**: ordem fixa, então a busca incremental atual serve, sem ramificar por
       casa. O Boi é passivo de fase 0 como Curupira e Caipora; quem é par depende só das casas
       dos Bois (`Rules.dancers`), já conhecidas quando um guardião com ação é posicionado.
       `phase0_boi_bumba` não altera invasores (contrato do P10 intacto); `max_dmg_boi_bumba` = 0.
       O +1 entra no **mesmo ponto único** do +1 da Caipora. **Tetos** (otimização 9): com Boi na
       mão, `max_dmg_X(power, etype)` + 1 no terrestre para todo X com teto > 0 (+2 com Boi e
       Caipora); Caramelo continua `-1`, ET 1, Cuca 0. `never_clears_X`: reavaliar com o +1 (o
       mesmo cuidado da Caipora). `reach_` e `touch_` de todos intactos. `_dirt_decides`: não
       quebra (ordem fixa, não lê sujeira), mas o Boi continua fora do gerador, do Infinito, do
       Desafio e do banco. Subconjunto com dois tipos passivos: busca direta, medir. Bench Boi + 3
       ≤ 5 s com as mesmas mãos do gatilho.
    8. **Interface**: letra, cor e grito do item 13. Na mão: `P`. Mensagem ao posicionar:
       `Boi-bumbá posicionado. Na diagonal dele, golpe +1.`. Pré-visualização: as casas do
       alcance com uma fita; cada par com a fita e um selo `+1`. Número da ordem: o de sempre
       (`Rules.relative_order`), sem `Fim`. Na resolução: `dance` mostra `Ê, boi!` na casa dele e
       `Na roda!` em cada casa de `cells` (com `cells: []`: `Ninguém pra dançar!`) e a vez passa a
       ser dele (como o `pegadas`); `hit`/`drown` mostram o `dmg` do evento. Passo a passo:
       `O Boi-bumbá chamou <n> pra roda.` (n = 0: `Boi-bumbá: ninguém na roda.`). Cartão (66):
       `Boi-bumbá: na diagonal dele, cada golpe do guardião tira 1 a mais.`
    9. **O que mudou fora da 4.16** (aplicado em 2026-12-31): 3.1 item 2
       (sem pares no fim); 3.2 (some a linha `Fim` e o parágrafo do `Fim`); 3.3 (o +1 do par ao
       lado do +1 da Caipora); 8 (sai "os `act` dos pares saem depois"; `hit`/`drown` com o +1 do
       par); CARTOES §2.1 (cartão acima), §3 (linha do Boi) e §5.3 (`dance`); DECISOES (a exceção
       ao D10 fica sem efeito).
    10. **Casos de exemplo** (notação de 4.14.15; Poder 1, dia):
        1. **Básico: o Saci par fere 2.** `b` (2,2) · `s` (1,1) · `R` (0,0). Fase 0: `dance`
           `cells: [(1,1)]`. `act saci` → `hit R 2` (vida 0) → `defeat R`. Vitória. Sem o Boi:
           `hit R 1` (vida 1); derrota.
        2. **Pedra não bloqueia; diagonal de Pedra sai do alcance.** `#` (2,1), (1,2) e (3,3) ·
           `b` (2,2) · `s` (1,1) · `T` (2,0). Alcance = (1,1),(3,1),(1,3). `dance` `cells:
           [(1,1)]` → `act saci` → `hit T 2` (vida 1). Sem o Boi: `hit T 1` (vida 2).
        3. **Guardião não bloqueia; a 2 na diagonal não é par.** `b` (2,2) · `c` (1,1) dir 1 ·
           `s` (4,4) · `R` (3,1) · `U` (5,5). `dance` `cells: [(1,1)]` → `act caramelo` → `hit R
           2` → `defeat R` → `act saci` (raio passa pela casa do Boi) → `hit U 1` (vida 1).
           Derrota. Sem o Boi: `hit R 1` → `move` (3,1)→(4,1); Saci `hit U 1`; derrota.
        4. **Canto (1 diagonal) e Tratorzão.** `b` (0,0) · `c` (1,1) dir 1 · `T` (3,1). Alcance
           = (1,1). `dance` `cells: [(1,1)]` → `act caramelo` → `hit T 2` (vida 1) → `firm`. Sem o
           Boi: `hit T 1` (vida 2) → `firm`.
        5. **Combo com a Cuca; Bateu continua 1.** `c` (0,2) dir 1 · `T` (3,2) · `#` (4,2) · `k`
           (2,4) · `b` (1,3). `dance` `cells: [(0,2),(2,4)]` → `act cuca` → `frog T` (sem +1:
           não é dano) → `act caramelo` → `hit T 2` (vida 1) → `bump T 1` (vida 0; ambiente) →
           `defeat T`. Vitória. Sem o Boi: caso 4.14.15.1 (derrota com vida 1).
        6. **Rio: Iara par afoga com 3.** Rio em (3,1),(3,2),(3,3) · `i` (3,1) · `T` (3,3) · `b`
           (2,2). `dance` `cells: [(3,1)]` → `act iara` → `drown T 3` (2 + 1) → `defeat T`.
           Vitória. Sem o Boi: `drown T 2` (vida 1); derrota. (T na diagonal do Boi não conta:
           só guardião é par.)
        7. **Drone com escudo.** `I` (2,1) id 0 · `D` (2,2) id 1 · `s` (0,4) · `b` (1,5). Fase
           0: `shield D` → `dance` `cells: [(0,4)]`. `act saci` → `shield_block D` → `hit D 1`
           (vida 0) → `defeat D`. Derrota (o Influencer fica). Sem o Boi: só `shield_block D`.
        8. **Garimpeiro: Iara par colada em rio sujo.** Rio em (3,1),(3,2),(3,3) · `G` (3,2) ·
           `i` (3,1) · `b` (2,2). Fase 0: `dirty` (`cells: [(3,1),(3,2),(3,3)]`) → `dance`
           `cells: [(3,1)]`. `act iara` → `hit G 2` (1 + 1) → `defeat G`. Vitória. Sem o Boi:
           `hit G 1` (vida 1); derrota.
        9. **Turista cai antes de deslizar.** `b` (1,3) · `c` (0,2) dir 1 · `U` (2,2). `dance`
           `cells: [(0,2)]` → `act caramelo` → `hit U 2` → `defeat U`. Vitória. Sem o Boi: `hit U
           1` → `move` (2,2)→(3,2) → `move` (4,2) → `move` (5,2) → `bump U 1` (borda) →
           `defeat U`; vitória, com outros eventos.
        10. **Poder 2.** Caso 4 em Poder 2: `dance` → `act caramelo` → `hit T 3` (2 + 1) →
            `defeat T`. Vitória (no máximo ★). Sem o Boi: `hit T 2` (vida 1) → `firm`; derrota.
            Poder 2 só no Boi: igual ao caso 4.
        11. **Combo com a Caipora (+2).** `T` (2,0) · `s` (0,2) · `b` (1,3) · `p` (4,1) (T a
            3). Fase 0: `mark T` → `dance` `cells: [(0,2)]`. `act saci` → `hit T 3` (1 + 1 + 1)
            → `defeat T`. Vitória. Sem o Boi ou sem a Caipora: `hit T 2` (vida 1); derrota.
        12. **Dois Bois, +1 uma vez.** `b` (1,1) e depois `b` (3,3) · `s` (2,2) · `T` (0,0).
            `dance` (1,1) `cells: [(2,2)]` → `dance` (3,3) `cells: [(2,2)]` → `act saci` → `hit T
            2` (vida 1).
        13. **A ordem não muda** (base do caso 15.1). `s` (0,0) · `R` (2,2) · `b` (3,4) · `c`
            (2,5) dir 0. `dance` `cells: [(2,5)]` → `act caramelo` (na vez dele, antes do Saci) →
            `hit R 2` → `defeat R` → `act saci` (ninguém). Vitória.

---

## 5. Invasores

| Invasor | Símbolo | Vida | Cap. | Regra |
| --- | --- | --- | --- | --- |
| Lenhador Lenhoso | `lenhador` | 1 | 1 | — |
| Grileiro de Terno | `grileiro` | 2 | 1 | — |
| Turista do Pau de Selfie | `turista` | 2 | 1 | Desliza ao ser movido (3.4.7) |
| Tratorzão do Desmate | `trator` | 3 | 1 | Não se move: empurrão, puxão (com destino livre, 4.9) e abdução do ET (4.13) geram `firm`, sem dano (sapo da Cuca se move, 4.14) |
| Garimpeiro de Draga | `garimpeiro` | 2 | 2 | Suja o rio (5.1): fase 0, a casa de início (se for rio) e as de rio ortogonalmente vizinhas a ela; e cada rio em que ele entra |
| Caçador de Drone | `drone` | 1 | 2 | **Voa** (5.3): só leva dano de Saci e Batatão; nunca se move sozinho nem é empurrado/puxado (só o ET o leva, 4.13); não fica "na água"; bloqueia movimento de outros (Bateu). Sapo da Cuca (4.14): vira terrestre comum |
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
   Influencer virado **sapo** (4.14.5) perde os escudos que deu do mesmo jeito, logo depois
   do `frog`, sem ser derrotado.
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
   pode abduzi-lo e soltá-lo noutra casa, sem dano. A **Cuca** (4.14) é a única que muda a
   regra dele: drone sapo deixa de voar e, a partir do `frog`, vale para ele tudo o que vale
   para invasor terrestre (esta seção 5.3 deixa de valer para ele, exceto a vida 1).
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
   na mão, **ou da Cuca e de quem acerte invasor terrestre depois dela** (o validador acusa
   se não houver solução). O ET sozinho não derruba drone; a Cuca sozinha também não (só o
   torna terrestre).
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
(`cells` pode ser `[]`). Os passivos não emitem `act`: o Curupira emite `pegadas`, a Caipora
`mark` e o Boi-bumbá `dance`, todos na fase 0 (nessa ordem de etapas, 3.1), antes de
qualquer `act`. Os `act` saem sempre na ordem global (3.2).
Cuca, Caipora e Boi-bumbá nunca emitem `hit`. Ordem dos eventos da Cuca: `act` → `frog` →
`shield_lost` (só Influencer, 4.14.5); sem alvo, só o `act`. `hit.source` = id do guardião (ex.: `"boitata"`, `"batatao"`,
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
| `mark` | fase 0, um por Caipora, depois de todos os `pegadas` (mesmo sem alvo, 4.15) | `cell` (Caipora); `id`/`pos` = marcado na casa de início, ou `id = -1` e `pos` = casa da Caipora |
| `dance` | fase 0, um por Boi-bumbá, depois de todos os `mark` (mesmo sem par, 4.16) | `cell` (Boi), `cells` (casas dos pares dele, ordem de leitura; pode ser `[]`) |
| `dirty` | rio ficou sujo (fase 0: um por Garimpeiro com casa nova; ou Garimpeiro entrou em rio limpo, antes do `splash`) | `id`, `pos` (casa do Garimpeiro: na fase 0, a de início; ao entrar no rio, o destino = `cells[0]`; 5.1), `cells` (só casas novas, ordem de leitura) |
| `shield` | invasor ganhou escudo (fase 0, 5.2) | — (`id`/`pos` = quem ganhou) |
| `act` | guardião vai agir | `guardian`, `cell`, `cells` (área afetada) |
| `hit` | dano direto (`dmg` já com o +1 da Caipora, 4.15, e o do Boi-bumbá, 4.16.16) | `dmg`, `hp`, `source` |
| `drown` | Iara afogou (idem) | `dmg`, `hp` |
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
| `frog` | Cuca enfeitiçou (logo após o `act` dela, só se houver alvo; depois, `shield_lost` se for Influencer, 4.14) | `id`/`pos` = alvo, `cell` (casa da Cuca) |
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
ação; convenção do Caramelo a mais em 10.7.4 e da Cuca em 10.9.3). `par` = menor número de guardiões que vence em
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
9. **Cuca, outra rota** (v1.13; PROPOSTA_HABILIDADES §1.4). Vale para **toda** fase com `cuca`
   em `hand` (hoje as Fases da Cuca; quem confere é `cuca_tags`, em `tools/validate_levels.gd`). A Cuca é **outra forma** de
   vencer, nunca a única: quem não a tem vence igual, com as mesmas 3★.
   1. Existe solução em Poder 1 de tamanho `par` **sem** a Cuca. Conferência: `Rules.solve`
      numa cópia da fase com a mão sem `cuca` e `max_size = par` dá `par` igual ao da fase;
      senão `SEM VITORIA SEM CUCA`.
   2. Existe solução em Poder 1 de tamanho `par` **com** a Cuca (no lugar de outro guardião).
      Conferência: algum subconjunto de `par` guardiões da mão que contém `cuca` tem solução em
      Poder 1; senão `CUCA SEM ROTA`.
   3. Mão = `par` + 1, com a Cuca **por último** na lista `hand` (como o Caramelo a mais,
      10.7.4: a dica e o exemplo do solucionador são os da mão sem ela). Mão de outro tamanho:
      `FOLGA (mão N, par P)`; Cuca fora do fim: `CUCA FORA DO FIM`.
   4. A fase **não** declara `lesson: "cuca"` (a âncora 10.8 contradiria o item 1); senão
      `LESSON CUCA`. Pode declarar outro `lesson` (aí a 10.8 vale para ele, como sempre).
   5. A mesma fase não tem o Caramelo a mais (10.7.2): a única peça a mais é a Cuca. As regras
      10.1, 10.2 (que conta todo subconjunto, com ou sem a Cuca) e 10.4 valem como sempre.
   6. O validador lista todas as mensagens que falharem, nesta ordem: item 3, 4, 1, 2.
