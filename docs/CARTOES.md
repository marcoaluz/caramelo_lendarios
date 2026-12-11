# Cartões de guardião — uma frase por guardião (P28)

Fonte única do texto do cartão. Só o `designer-regras` edita este arquivo; o `dev-gdscript`
copia **exatamente** para `data/cartoes.json`. As regras continuam na `docs/RULES.md` §4 (o
cartão resume; nunca muda regra). Conferido contra a RULES em 2026-12-07.

## 1. Contrato

- Um cartão por guardião de `scripts/data/guardians.gd` (13, inclusive o ET).
- Começa por `<name> + ":"`, com o `name` exato de `guardians.gd` (ex.: `Mula sem Cabeça:`).
- Até **70** caracteres contados por `String.length()` (acentos pré-compostos, NFC; `ª` conta 1).
- Uma frase, termina em `.`, sem emoji. Texto de interface em português do Brasil.

## 2. Os 13 cartões (ordem fixa de PROGRESSAO §5.4; o ET por último)

| id | Cartão | Caracteres |
| --- | --- | --- |
| `caramelo` | Caramelo: late em linha reta; fere e empurra cada invasor 1 casa. | 65 |
| `saci` | Saci: acerta até 2 casas em cada diagonal, inclusive o drone. | 61 |
| `iara` | Iara: afoga quem está no rio limpo e fere quem está colado nela. | 64 |
| `curupira` | Curupira: até 3 pegadas à frente; quem tenta pisar leva 1 e para. | 65 |
| `batatao` | Batatão: bola de fogo fere a linha; na 1ª pedra vira à direita. | 63 |
| `boitata` | Boitatá: queima inteira a trilha colada nele, com dano dobrado. | 63 |
| `cobra` | Cobra Grande: puxa invasores da margem e aperta todos no rio dela. | 66 |
| `boto` | Boto: encanta o invasor mais perto; ele bate em quem está colado. | 65 |
| `galafuz` | Galafuz: fere todo invasor em qualquer rio do mapa, até no sujo. | 64 |
| `mula` | Mula sem Cabeça: investe em linha reta, fere e deixa fogo no chão. | 66 |
| `lobisomem` | Lobisomem: ataca as 8 casas em volta; à noite, dano triplo. | 59 |
| `mae_de_ouro` | Mãe-de-Ouro: até 2 casas em volta, acerta quem tem vida até o Poder. | 68 |
| `et_varginha` | ET de Varginha: pega o invasor mais perto e solta onde você marcar. | 67 |

## 3. O que cada frase deixa de fora (a pré-visualização e a RULES cobrem)

Nenhuma regra muda. Fica de fora do texto, de propósito:

| Guardião | Detalhe omitido (RULES) | Simplificação sugerida para o futuro (não aplicada) |
| --- | --- | --- |
| Caramelo | pedra, guardião e borda param o latido; drone e Tratorzão não andam (4.1, 3.4.1) | — |
| Saci | pedra e borda cortam o raio (4.2) | — |
| Iara | "colado" = ortogonal; rio sujo conta como terra; dano 2× no rio (4.6) | — |
| Curupira | rio não recebe pegada mas conta no limite; pedra, guardião e borda param (4.3) | parar as pegadas no rio, em vez de pular (some a exceção "conta mas não marca") |
| Batatão | só um giro; 2ª pedra, guardião e borda param; fere também o drone (4.4) | tirar a trava de 12 passos da RULES (nunca é atingida, 4.4.3) |
| Boitatá | só trilha **ortogonal** e ligada por trilha; drone não queima (4.5) | — |
| Cobra Grande | Tratorzão não é puxado; destino precisa estar livre; drone fica (4.9) | — |
| Boto | alvo só até 3 casas (Manhattan); empate por leitura; drone nunca (4.7) | mostrar o alvo previsto na pré-visualização (interface, não regra) |
| Galafuz | drone não leva (4.8) | — |
| Mula sem Cabeça | rio não pega fogo; o fogo só fere quem **entra** (1, Queimou) (4.12) | — |
| Lobisomem | drone não leva; "8 casas" é no meio do mapa (borda 5, canto 3) (4.10) | — |
| Mãe-de-Ouro | escudo absorve 1; não olha escudo para decidir; drone não (4.11) | marcar na pré-visualização quem ela finaliza (interface, não regra) |
| ET de Varginha | até 3 casas; Tratorzão fica; Bateu/Tonto/Queimou na soltura (4.13) | — |

## 4. Onde aparece (P28)

- Ao **selecionar** um guardião na mão; ao **tocar** num guardião já posicionado (o toque
  continua fazendo o que faz hoje: girar, reabrir o alvo do ET; casa e direção não mudam por
  causa do cartão); na tela **Guardiões**, uma linha a mais em cada guardião.
- Na tela de jogo o texto vai numa linha própria (`card_label`), sem substituir a linha de
  mensagem: mostra o cartão do último guardião selecionado ou tocado; vazio ao abrir a fase.
- `data/cartoes.json`: `{"format": 1, "cards": {"<id>": "<texto>", ...}}`, as 13 chaves acima.
  Arquivo ausente ou id sem cartão: a interface não mostra nada (sem erro na tela).

## 5. Clareza da derrota (P36)

Só interface. **Nenhuma regra muda**: `Rules.resolve`, `scripts/rules*.gd`, goldens, hash de
`determinism` e as 70 fases ficam intocados. Tudo abaixo é lido de `result` (`win`, `events`,
`combo`, `enemies`) que `Rules.resolve` já devolve. Escrito em 2026-12-11, conferido contra a
RULES 1.12 e o código do `main` (antes do P43).

Contratos para os testes (nomes fixos; código em inglês):
- `scripts/ui/defeat_text.gd` (`extends RefCounted`, só funções estáticas puras):
  `survivors(result) -> Array`, `damage_taken(events, id) -> int`,
  `diagnosis(events, enemy) -> String`, `title(result) -> String`, `body(result) -> String`,
  `step_text(ev: Dictionary, names: Dictionary) -> String` (5.3).
- `EventFx.chain_indices(events) -> Array` (5.5) e `EventFx.turns(events) -> Array` (5.4).
- Tela de jogo: `turn_gid` (5.4), `power_warn_label` (5.6), `steps_btn` (5.3), `step_index`
  (5.3); tabuleiro: `blink_ids` (5.1), `step_arrow` (5.3), `combo_text` (já existe; 5.5).

Nomes usados nos textos: invasor = `Enemies.ENEMIES[type]["name"]` (`Lenhador`, `Grileiro`,
`Turista`, `Tratorzão`, `Garimpeiro`, `Caçador de Drone`, `Influencer`); guardião =
`Guardians.GUARDIANS[gid]["name"]`; `do`/`da` = `"d" + article`.

**Onde vale**: o painel novo de derrota (5.1–5.3) vale na **campanha, Treino e sandbox**
(`_show_result`). O Infinito e o Desafio do Dia mantêm o painel de derrota de hoje (PROGRESSAO
§16.3, DESAFIO §7; já testados e sem "ordem do combo"). Destaque da vez (5.4), "Cadeia!" (5.5) e
aviso de Poder (5.6) valem em todo modo que anima a resolução ou mostra a linha de Poder.

### 5.1 Painel de derrota

**Sobreviventes** = invasores de `result["enemies"]` com `alive == true`, ordenados pela casa
**final** (`pos`) em ordem de leitura: `y`, depois `x` (nunca pela ordem da lista `id`). Duas
peças não dividem casa, então não há empate. `vida` = `hp` final (sempre ≥ 1).

- **Título** (variação `PanelWarn`, `font_size` 40, quebra de linha ligada):
  `Faltou derrubar: <Nome> (<vida> de vida)`, com o **1º sobrevivente**. Sem ponto final.
  `de vida` não flexiona (`1 de vida`, `3 de vida`). Com 2 ou mais sobreviventes o título não
  muda de forma: os outros aparecem nas linhas abaixo.
- **Texto** (`overlay_text`, uma linha por item, nesta ordem):
  1. `Faltou <T> de vida no total.` — `T` = soma da `vida` de todos os sobreviventes. Aparece
     sempre, inclusive com 1 sobrevivente.
  2. Uma linha de diagnóstico (5.2) por sobrevivente, na mesma ordem, **no máximo 3**.
  3. Só com 4 ou mais: `E mais 1 invasor de pé.` (K = 1) ou `E mais K invasores de pé.` (K ≥ 2),
     K = sobreviventes − 3.
  4. Uma linha vazia.
  5. `Mude onde os guardiões ficam.`
- Somem do painel de derrota da campanha: `Invadiram a vila!` e
  `Sobrou %d invasor(es) de pé.\nMude a posição ou a ordem do combo.`. A expressão
  `ordem do combo` não aparece em nenhum texto do jogo.
- **Botões**: `Tentar de novo` (principal, como hoje), `Ver passo a passo` (novo, na mesma
  fileira, no lugar do `Próxima fase`, que já fica escondido na derrota) e `Lista de fases`.
- **Sobreviventes piscam**: depois do último evento e antes do painel abrir, cada sobrevivente
  alterna opacidade 1,0 ↔ 0,35 a cada 0,2 s, por 0,8 s em 1× (o 2× divide pelo `time_scale`), com
  o flutuante `<vida> de vida` em cima dele. `board.blink_ids` = ids dos sobreviventes na ordem
  acima enquanto pisca e enquanto o painel está aberto; vazio depois de `Tentar de novo`, ao sair
  ou ao trocar de fase. `Pular animação` e `instant` não esperam os 0,8 s (`blink_ids` é
  preenchido igual). Sem som novo.

### 5.2 Diagnóstico por sobrevivente

Tirado só de `result["events"]`. **Eventos de dano** = `hit`, `drown`, `bump`, `tonto`, `burn`
(os mesmos que somam em `combo` e em `EventFx.COMBO_KINDS`). Para o sobrevivente `e`:
- `D` = soma de `dmg` dos eventos de dano com `id == e.id` (`damage_taken`). Ponto absorvido
  pelo escudo não entra (o `shield_block` não tem `dmg`; o `hit` seguinte já vem com o resto).
- `V` = vida inicial do tipo (`Enemies.ENEMIES[type]["hp"]`). Sempre vale `D == V − vida`
  (os testes conferem).
- `B` = número de eventos `shield_block` com `id == e.id`.

| Condição | Linha (exata) |
| --- | --- |
| D == 0 e B == 0 | `<Nome>: ninguém acertou.` |
| D == 0 e B ≥ 1 | `<Nome>: o escudo segurou.` |
| D ≥ 1 | `<Nome>: levou <D> de <V>.` |

`move`, `pull`, `drop`, `firm`, `charm`, `abduct`, `splash`, `shield`, `shield_lost` não contam
como acerto (encantado pelo Boto, puxado sem dano, Tratorzão que nem se mexeu e drone que o
latido atravessou dão `ninguém acertou`). Dois sobreviventes do mesmo tipo têm linhas iguais se o
diagnóstico for igual; a ordem de leitura e o pisca-pisca no tabuleiro mostram quem é quem.

### 5.3 Ver passo a passo

- Tocar `Ver passo a passo` fecha o painel, volta o tabuleiro ao **início** (invasores, rio sujo,
  fogo e pegadas como antes de resolver) e entra no modo passo a passo com `step_index = 0`.
  **Não chama `Rules.resolve` de novo**: usa a mesma lista `result["events"]` da derrota.
- A fileira de ações (Limpar, Dica, RESOLVER) dá lugar a dois botões: `Próximo` (principal) e
  `Ver resultado`. Mão e tabuleiro não aceitam toque (nada se posiciona, gira ou tira).
- Cada toque em `Próximo` aplica **um** evento, `step_index += 1`, na mesma ordem da lista, sem
  tween, sem som, sem tremor: vida, casa, derrota, rio sujo, fogo e pegadas ficam como a
  animação deixaria depois daquele evento. N = `events.size()` (todos os eventos, inclusive
  `act`, `defeat` e os da fase 0). Com `step_index == N`, `Próximo` fica desativado.
- **Seta**: em `move`, `pull` e `drop`, `board.step_arrow = {"from": from, "to": to}` (seta de
  `from` até `to`, na cor do flutuante do evento); em qualquer outro evento, `{}`. A seta fica até
  o próximo toque.
- `msg_label` mostra `<k>/<N> · <texto do evento>` (k = `step_index`; com k = 0:
  `0/<N> · Antes de resolver.`). Texto do evento (`step_text`), sem a parte `<k>/<N> · `.
  Na tabela, a 1ª coluna é o valor de `ev["kind"]` (escrito sem crase de propósito: o
  `test_clareza` lê como cartão toda linha que começa com pipe + espaço + crase).

| kind | Texto (exato) |
| --- | --- |
| pegadas | `Curupira marcou <n> pegadas.` · n = 1: `Curupira marcou 1 pegada.` · n = 0: `Curupira: sem pegadas.` |
| dirty | `<Invasor> sujou o rio.` |
| shield | `<Invasor> ganhou escudo.` |
| act | `Vez <do/da> <Guardião>.` |
| hit | `<Invasor> levou <dmg> <do/da> <Guardião de source>.` |
| drown | `<Invasor> levou <dmg> da Iara: afogou.` |
| bump | `<Invasor> bateu: levou 1.` |
| tonto | `<Invasor> ficou tonto: levou 1.` |
| burn | `<Invasor> queimou: levou 1.` |
| shield_block | `<Invasor>: o escudo segurou 1.` |
| shield_lost | `<Invasor> perdeu o escudo.` |
| move | `<Invasor> andou.` |
| pull | `A Cobra puxou o <Invasor>.` |
| splash | `<Invasor> caiu no rio.` |
| firm | `<Invasor> nem se mexeu.` |
| fire_trail | `A Mula deixou fogo.` |
| blaze | `O Boitatá incendiou a trilha.` |
| ricochet | `A bola do Batatão girou.` |
| charm | `O Boto encantou o <Invasor>.` |
| abduct | `O ET pegou o <Invasor>.` |
| drop | `O ET soltou o <Invasor>.` |
| gold | `A Mãe-de-Ouro achou ouro.` |
| defeat | `<Invasor> foi derrotado!` |
| outro | `?` |

  **Assinatura**: `step_text(ev: Dictionary, names: Dictionary) -> String`. Os eventos trazem
  só `ev["id"]` do invasor, não o tipo; por isso `names` = `{id (int): nome exibido}`, montado
  **uma vez, antes do `Rules.resolve`**, da lista de invasores da fase: o invasor na posição
  `i` de `level["enemies"]` tem `id = i` (como em `Rules.new_enemies`) e nome
  `Enemies.ENEMIES[type]["name"]`. `<Invasor>` = `names[ev["id"]]` (todos são masculinos:
  `o <Invasor>`). Evento de invasor com `id` fora de `names` → `?` (como `outro`). Guardião
  (`act`, `hit`) sai de `Guardians.GUARDIANS[gid]` (`ev["guardian"]` / `ev["source"]`); não
  precisa de `names`. Função pura: mesmo `ev` + mesmo `names` = mesmo texto.
- No passo de um `act` (ou `pegadas`) o guardião da vez fica destacado como em 5.4 (no passo a
  passo, só a ficha do guardião da vez fica marcada na mão); no passo de
  um evento de `chain_indices` (5.5) o tabuleiro mostra `Cadeia!` parado até o próximo toque.
- `Ver resultado` (a qualquer momento) reabre o mesmo painel de derrota, com os mesmos textos;
  `Tentar de novo` dali faz o que faz hoje (volta ao posicionamento).
- **Não muda nada**: depois dos N passos, casa, vida e `alive` de cada invasor no tabuleiro são
  iguais a `result["enemies"]`; perfil, arquivo salvo, estrelas, moedas e telemetria não mudam
  (nenhum `on_resolve`, `on_result` ou `on_retry`).

### 5.4 Guardião da vez

- `EventFx.turns(events) -> Array` (mesmo tamanho de `events`): no índice `i`, o gid "da vez".
  Começa `""`; um `pegadas` faz a vez ser `"curupira"`; um `act` faz a vez ser
  `ev["guardian"]`; os outros eventos herdam a vez do anterior. Eventos da fase 0 antes do
  primeiro `pegadas`/`act` (`dirty`, `shield`) ficam com `""`.
- Como os `act` saem na ordem global (RULES 3.2), a sequência de vezes sem repetição seguida e
  sem `""` é: `curupira` (se posicionado) e depois os outros posicionados ordenados por
  `Rules.order_index`, um de cada.
- Durante a animação, a cada evento: `turn_gid = turns[i]`; a casa do guardião fica marcada
  (`board.active_cell`, como hoje, até a próxima vez); a ficha dele na mão aparece marcada
  (mesmo visual de selecionada; as outras não); `msg_label` =
  `Agora: <n> · <Guardião>`, com `n` = `Rules.relative_order(level["hand"], gid)` (o número da
  ficha; Curupira: `P`). Com `turn_gid == ""`, `msg_label` fica vazio. Ao fim da resolução
  `turn_gid = ""` e a mão volta ao normal: só a ficha `selected` (a seleção de antes do
  RESOLVER, se houver) fica marcada; nenhuma marca de "vez" sobra.

### 5.5 "Cadeia!" (combo honesto)

`EventFx.chain_indices(events) -> Array` = índices, crescentes, dos eventos que mostram
`Cadeia!`. Percorre a lista uma vez, guardando o conjunto `movidos` de ids:
1. `move`, `pull`, `drop` → acrescenta `ev["id"]` a `movidos` (o evento em si não é Cadeia).
2. `bump`, `tonto`, `burn` (dano de ambiente) → **sempre** Cadeia.
3. `hit`, `drown` → Cadeia **só se** `ev["id"]` já está em `movidos` (movido, puxado ou solto
   **antes** deste evento, nesta resolução).
4. Qualquer outro evento (`shield_block` sem dano, `charm`, `abduct` sem `drop`, `firm`,
   `defeat`, `splash`…) → nunca.

Consequências (decididas): o golpe do Caramelo vem **antes** do empurrão do mesmo latido, então
não é Cadeia; o Bateu no fim do empurrão é. O aperto da Cobra num invasor que ela mesma puxou é
Cadeia (foi puxado antes). O golpe do encantado do Boto não é (ninguém se moveu). `abduct` sem
`drop` não conta como movido.

Na animação, o `COMBO x<n>` sai: no evento de `chain_indices` o tabuleiro mostra `Cadeia!`
(mesmo lugar, cor, crescimento e sumiço de 1,6 s do contador antigo, em `board.combo_text`); em
nenhum outro evento aparece texto de combo. **Não mudam**: `result["combo"]`, a linha
`Combo: N golpes.` da vitória e do Desafio do Dia, o texto copiado do Desafio, e
`EventFx.sounds_for` (o som `combo` continua igual; alinhar o som com a Cadeia fica para o P38).

### 5.6 Aviso de Poder antes do RESOLVER

**O que vale hoje (antes do P43)**: PROGRESSAO §8 e §12 continuam em vigor (a §20 diz que só
muda quando o P43b entrar; a "Ajuda: Poder 2" do M1 ainda não existe). Logo: na Progressão com
`Evolução: ligada`, guardião desbloqueado com Nv ≥ 10 resolve em Poder 2+; se estiver
**posicionado**, a vitória vale no máximo ★ (RULES 7.1). Na mão sem posicionar não tira estrela.

- **Condição**: o modo mostra a linha de Evolução (Progressão, campanha/Treino/sandbox/Infinito;
  `evo_row` visível) **e** algum valor de `Economy.power_in_use(_resolve_power(), placements)`
  é > 1. É a mesma conta das estrelas: o aviso aparece exatamente quando elas ficam limitadas.
- **Texto**: `power_warn_label` = `Com evoluído: vale no máximo ★.`; sem a condição, `""`.
  Linha própria embaixo de `hand_power_label`, no `evo_row` (20 px, cor de aviso), sempre no
  layout: a altura da linha é a mesma com e sem aviso (o tabuleiro não pula). `hand_power_label`
  não muda (`Poder: Caramelo 2 · Saci 1`, testado no P29).
- **Aparece** ao posicionar um evoluído com a evolução ligada, ou ao ligar a evolução com um
  evoluído já posicionado. **Some** ao tirar o último evoluído, em `Limpar`, ao desligar a
  evolução e ao abrir outra fase. Recalculado em `_refresh()`.
- **Não aparece** no Modo Teste (a fileira `Poder: Nv1 Nv2 Nv3` e a mensagem
  `Poder Nv2 simula guardiões evoluídos: vale 1★ no máximo.` já avisam), no Desafio do Dia
  (Poder 1 para todos) nem com a evolução desligada.
- **Vai mudar no P43** (quando o M1 da PROPOSTA_EVOLUCAO_COLECAO entrar): a evolução e o
  `power_dict` saem; a única fonte de Poder > 1 na campanha passa a ser a `Ajuda: Poder 2`
  (todos em Poder 2). A condição vira "Ajuda ligada" e o texto `Ajuda ligada: vale no máximo ★.`
  O prompt que fizer isso reescreve esta seção e os testes do aviso com "MUDANÇA DE REGRA".

### 5.7 Limites de comprimento

A tela tem `stretch canvas_items` + `aspect expand` com base 720×1280: em 1080×2400 a área
lógica é 720×1600. **A largura é sempre 720**, então os limites são os mesmos nas duas telas;
muda só a sobra vertical. Contagem por `String.length()`. Nenhum texto usa `clip_text` nem
reticências; o teste confere em 720×1280 e em 720×1600 que `get_line_count()` ≤ o máximo de
linhas e que `get_visible_line_count() == get_line_count()`.

| Texto | Onde (fonte) | Máx. caracteres | Máx. linhas | Maior caso real |
| --- | --- | --- | --- | --- |
| Título da derrota | `overlay_title` (40) | 45 | 2 | `Faltou derrubar: Caçador de Drone (1 de vida)` (45) |
| Linhas do painel | `overlay_text` (26) | 36 | 1 cada | `Caçador de Drone: o escudo segurou.` (35) |
| Passo a passo | `msg_label` (24) | 46 (com `k/N · `) | 1 | `12/34 · Garimpeiro levou 3 da Mula sem Cabeça.` (46) |
| Guardião da vez | `msg_label` (24) | 30 | 1 | `Agora: 1 · Mula sem Cabeça` (26) |
| Aviso de Poder | `power_warn_label` (20) | 32 | 1 | `Com evoluído: vale no máximo ★.` (31) |
| Botões | 26 | — | 1 | `Ver passo a passo`, `Ver resultado`, `Próximo` |
| Cadeia | tabuleiro | — | 1 | `Cadeia!` |

O painel de derrota mais alto (título em 2 linhas + 6 linhas de texto + 2 fileiras de botões)
cabe em 1280 de altura.

**Como os testes conferem (escolhas do test-writer, confirmadas pelo designer em 2026-12-11)**:
- Botões `Próximo` e `Ver resultado` (e `Ver passo a passo`) são achados pelo texto exato; não há
  nome de nó fixo para eles além de `steps_btn`.
- `Agora: <n> · <Guardião>` é conferido pela sequência de `EventFx.turns()` (teste puro) mais a
  captura de `msg_label` no playtest; não há teste de tempo de animação.
- Fim da resolução: só a ficha `selected` fica marcada; no passo a passo, só a do guardião da vez.
- Limites da 5.7: contagem por `String.length()` mais as capturas em 720×1280 e 720×1600.
- `font_size` 40 no título vale **só na derrota**; o título da vitória fica como está hoje.
- `power_warn_label` é filho do `evo_row` e está `visible` com e sem aviso (texto `""` sem
  aviso), para a linha manter a altura.
- Nenhuma linha nova desta seção começa com pipe + espaço + crase: com `grep '^| \`'` só ficam
  as 13 linhas de cartão da §2 (o `test_clareza` depende disso).

### 5.8 Casos de teste

Mapas: `.` Mata, `~` Rio, `#` Pedra. Letras: C Caramelo, S Saci, I Iara, B Boto, CO Cobra,
CU Curupira, M Mula; invasores G Grileiro, T Turista, L Lenhador, D drone, IN Influencer.
Linhas e casas não desenhadas são Mata. Poder 1, dia, salvo quando dito. Eventos abreviados
(`hit G 1→1` = `dmg 1`, `hp` depois 1; o número entre parênteses depois do evento é o índice).

**P36-01 · Derrota básica, "levou 1 de 2"** (mesmo mapa da PROGRESSAO §20.7 caso 8)
```
    x 0 1 2 3 4 5
y 2   C . . G . .     C (0,2) dir 1 · G (3,2) id 0 · resto Mata
```
Eventos: `act caramelo` · `hit G 1→1 (caramelo)` · `move G (3,2)→(4,2)`. Derrota.
Título `Faltou derrubar: Grileiro (1 de vida)`. Texto:
`Faltou 1 de vida no total.` / `Grileiro: levou 1 de 2.` / `` / `Mude onde os guardiões ficam.`
Nenhum texto contém `ordem do combo` nem `Invadiram a vila!`. `chain_indices = []`.
Botões: `Tentar de novo`, `Ver passo a passo`, `Lista de fases`.

**P36-02 · Ordem dos sobreviventes (y, depois x), drone, título mais longo**
```
y 2   C . . D G .     C (0,2) dir 1 · G (4,2) id 0 · D (3,2) id 1
```
Latido do mais longe: `act caramelo` · `hit G 1→1` · `move G (4,2)→(5,2)`; drone atravessado,
sem evento. Sobreviventes: D (3,2), G (5,2) — o drone vem primeiro apesar de `id` 1.
Título `Faltou derrubar: Caçador de Drone (1 de vida)` (45 caracteres, ≤ 2 linhas).
Texto: `Faltou 2 de vida no total.` / `Caçador de Drone: ninguém acertou.` /
`Grileiro: levou 1 de 2.` / `` / `Mude onde os guardiões ficam.`

**P36-03 · "ninguém acertou" com o Boto; Cadeia não**
```
y 2   . . B . . .     B (2,2) · G (2,3) id 0 · L (2,4) id 1
y 3   . . G . . .
y 4   . . L . . .
```
`act boto` · `charm G` (cells (2,2),(1,3),(3,3),(2,4)) · `hit L 1→0 (boto)` · `defeat L`.
Título `Faltou derrubar: Grileiro (2 de vida)`; `Faltou 2 de vida no total.`;
`Grileiro: ninguém acertou.` (encantado não conta). `chain_indices = []`; `combo = 1`.

**P36-04 · Escudo: "o escudo segurou"; Poder 2**
```
y 0   . IN . . . .    IN (1,0) id 1 · G (1,1) id 0 · S (2,2)
y 1   . G  . . . .
y 2   . .  S . . .
```
Poder 1: `shield G` · `act saci` · `shield_block G`. Sobreviventes IN (1,0), G (1,1).
Título `Faltou derrubar: Influencer (1 de vida)`; `Faltou 3 de vida no total.`;
`Influencer: ninguém acertou.` / `Grileiro: o escudo segurou.`. `combo = 0`.
Poder 2 (Saci 2): `shield G` · `act saci` · `shield_block G` · `hit G 1→1`. Linha
`Grileiro: levou 1 de 2.` (o ponto absorvido não conta); `Faltou 2 de vida no total.`

**P36-05 · 4 sobreviventes: "E mais 1 invasor de pé."**
```
y 0   C . . . . L     C (0,0) dir 0 · L em (5,0), (0,5), (1,5), (2,5)
y 5   L L L . . .
```
Só `act caramelo` com `cells: []`. Título `Faltou derrubar: Lenhador (1 de vida)` (o de (5,0)).
Texto: `Faltou 4 de vida no total.` / 3× `Lenhador: ninguém acertou.` /
`E mais 1 invasor de pé.` / `` / `Mude onde os guardiões ficam.` (com 5: `E mais 2 invasores de pé.`)

**P36-06 · Passo a passo percorre tudo e não muda o estado** (mapa do P36-02)
Ao entrar: tabuleiro no início, `msg_label = 0/3 · Antes de resolver.`, `step_arrow = {}`.
Toques: `1/3 · Vez do Caramelo.` (`turn_gid = caramelo`) → `2/3 · Grileiro levou 1 do Caramelo.`
→ `3/3 · Grileiro andou.` com `step_arrow = {from (4,2), to (5,2)}`; `Próximo` desativado.
Estado no tabuleiro == `result["enemies"]` (D (3,2) 1 vivo; G (5,2) 1 vivo). Perfil
(`to_dict()`), arquivo salvo e contadores de telemetria iguais aos de antes do toque em
`Ver passo a passo`. `Ver resultado` reabre o painel com o mesmo título e texto.

**P36-07 · Cadeia SIM: Bateu (ambiente)**
```
y 2   C . . . G #     C (0,2) dir 1 · G (4,2) · Pedra (5,2)
```
`act caramelo`(0) · `hit G 1→1`(1) · `bump G 1→0`(2) · `defeat G`(3). Vitória.
`chain_indices = [2]`; `combo = 2`; resultado com `Combo: 2 golpes.` (igual a antes).

**P36-08 · Cadeia NÃO: dois alvos separados (o antigo `COMBO x2`)**
```
y 1   . T . . . .     S (2,2) · G (3,3) id 0 · T (1,1) id 1
y 2   . . S . . .
y 3   . . . G . .
```
`act saci` · dois `hit` de 1 (T e G). `combo = 2`, `chain_indices = []`: nenhum `Cadeia!`.
Derrota: título `Faltou derrubar: Turista (1 de vida)`; `Faltou 2 de vida no total.`;
`Turista: levou 1 de 2.` / `Grileiro: levou 1 de 2.`

**P36-09 · Cadeia SIM: golpe em invasor empurrado** 
```
y 2   C . G . . .     C (0,2) dir 1 · G (2,2) · S (4,3)
y 3   . . . . S .
```
`act caramelo`(0) · `hit G 1→1`(1) · `move G (2,2)→(3,2)`(2) · `act saci`(3) · `hit G 1→0 (saci)`(4)
· `defeat G`(5). `chain_indices = [4]` (o 1 não: o golpe vem antes do empurrão). Vitória,
`Combo: 2 golpes.` `turns` = `["caramelo","caramelo","caramelo","saci","saci","saci"]`.

**P36-10 · Cadeia SIM: empurrado no rio e afogado**
```
y 2   C . T ~ . .     C (0,2) dir 1 · T (2,2) · I (3,3) no rio
y 3   . . . I . .     Rio em (3,2) e (3,3)
```
`act caramelo` · `hit T 1→1` · `move T (2,2)→(3,2)` · `splash T` · `act iara` · `drown T 2→0`(5)
· `defeat T`. `chain_indices = [5]`. Vitória.

**P36-11 · Cadeia SIM: Tonto; vez do Curupira primeiro**
```
y 0   . . . CU . .    CU (3,0) dir 2 (pegadas (3,1),(3,2),(3,3)) · C (0,2) dir 1 · G (2,2)
y 2   C . G .  . .
```
`pegadas` · `act caramelo` · `hit G 1→1` · `tonto G 1→0`(3) · `defeat G`. `chain_indices = [3]`.
Vezes: `Agora: P · Curupira` no `pegadas`, depois `Agora: 1 · Caramelo`.

**P36-12 · Cadeia SIM: aperto da Cobra no invasor que ela puxou (decisão)**
```
y 2   . . G ~  . .    CO (3,3) no rio · Rio em (3,2) e (3,3) · G (2,2) na margem
y 3   . . . CO . .
```
`act cobra` · `pull G (2,2)→(3,2)` · `splash G` · `hit G 1→1 (cobra)`(3). `chain_indices = [3]`.
Derrota: `Faltou derrubar: Grileiro (1 de vida)`; `Grileiro: levou 1 de 2.`

**P36-13 · Guardião da vez segue a RULES 3.2, não a ordem da mão**
```
y 0   . . . . . L     M (0,1) dir 1 · C (1,3) dir 1 · S (4,5) · L (5,0)
y 1   M . . . . .     mão no JSON: ["saci", "caramelo", "mula"]
y 3   . C . . . .
y 5   . . . . S .
```
`act mula` · `fire_trail` (1,1)…(5,1) · `act caramelo` · `act saci`. Vezes sem repetição:
`mula`, `caramelo`, `saci`; `msg_label`: `Agora: 1 · Mula sem Cabeça`, `Agora: 2 · Caramelo`,
`Agora: 3 · Saci`. No fim `turn_gid = ""`. Derrota com L (5,0): `Lenhador: ninguém acertou.`

**P36-14 · Aviso de Poder aparece e some** (Progressão, mapa do P36-01, mão [caramelo, saci])
Evolução ligada, Caramelo desbloqueado Nv 10 (Poder 2), Saci Nv 1. Posicionar o Saci em (5,5)
→ `power_warn_label = ""`. Posicionar o Caramelo → `Com evoluído: vale no máximo ★.`;
`hand_power_label` continua `Poder: Caramelo 2 · Saci 1`. Tirar o Caramelo → `""`. Pôr de novo e
desligar a evolução → `""`; religar → volta. `Limpar` → `""`. Modo Teste com Nv 2 e os dois
posicionados → `""`. De volta à Progressão com a evolução ligada, só o Caramelo posicionado
(aviso visível) e RESOLVER: `act caramelo` · `hit G 2→0` · `defeat G`; vitória ★ com o texto de
evoluído de hoje (`Venceu com guardião evoluído. Desligue a evolução para mais estrelas.`).

**P36-15 · Nada muda fora da interface**
Para as 70 fases, `Rules.solve(lv, 1)["example"]` e o posicionamento errado do playtest
`falha`: `chain_indices` ⊆ índices de eventos de dano; `combo` = nº de eventos de dano
(como hoje); `Combo: N golpes.` da vitória igual ao de antes. `bash tools/godot.sh determinism`
dá o mesmo hash (`82e0d953…8c39`) e os goldens não mudam. Nenhum arquivo de `scripts/` contém
`ordem do combo` nem `COMBO x`. Limites de 5.7 conferidos em 720×1280 e 720×1600 com o caso
P36-02 (título), P36-05 (painel mais alto) e P36-13 (`Agora: 1 · Mula sem Cabeça`).

## 6. Estrelas do guardião (P46) — aprovada no OK-P46 (2026-12-11), vale no P46b

Regra em `docs/PROGRESSAO.md` §22. Só interface: nenhuma regra do tabuleiro muda. `<Nome>` =
`Guardians.GUARDIANS[gid]["name"]`; `<Art>` = `article` com maiúscula (`O`/`A`); gênero pelo
`article` (`"a"` → feminino), como na PROGRESSAO §6. `<Categoria>` = `Economy.tier_name(stars)`:
`Bronze`, `Prata`, `Ouro`, `Platina`, `Ultimate`. Nenhum texto fala de dinheiro (vale no build de
lançamento). Nenhuma linha desta seção começa com pipe + espaço + crase (o `test_clareza` lê
só as 13 da §2).

| Situação | Texto exato | Exemplo |
| --- | --- | --- |
| Linha da categoria (tela Guardiões, todo guardião visível) | `<S>★ <Categoria>` | `2★ Prata` |
| Botão do dono com menos de 5★ (ativo na Progressão) | `Subir estrela (<C>)`, C = `star_cost(stars)` (10/30/80/200) | `Subir estrela (30)` |
| Botão do dono em 5★ (desativado) | `Ultimate` | `Ultimate` |
| Subiu (mensagem) | `<Nome> agora é <Categoria> (<S>★)!` | `Saci agora é Prata (2★)!` |
| Falta 1 fragmento (erro) | `Falta 1 fragmento.` | `Falta 1 fragmento.` |
| Faltam 2 ou mais (erro) | `Faltam <N> fragmentos.` | `Faltam 27 fragmentos.` |
| Bloqueado (erro, texto do §6 da PROGRESSAO) | `<Art> <Nome> ainda está bloqueado.` / `bloqueada.` | `A Iara ainda está bloqueada.` |
| Pago não comprado (erro) | `<Art> <Nome> está emprestado: só sobe de estrela quando for seu.` (feminino: `emprestada` … `sua`) | `O Curupira está emprestado: só sobe de estrela quando for seu.` |
| Já em 5★ (erro) | `Já é Ultimate.` | `Já é Ultimate.` |
| Id desconhecido ou escondido no lançamento (erro; a tela não chega a mostrar) | `Guardião desconhecido.` | `Guardião desconhecido.` |
| Resultado: pode subir (uma linha por guardião, só quando cruza o custo) | `<Nome> pode subir para <Categoria>!` | `Saci pode subir para Prata!` |
| Resultado do Desafio: recompensa | `+<M> moedas · +<K> fragmentos (<nomes>)`; K = 1 → `fragmento` | `+30 moedas · +3 fragmentos (Iara, Saci)` |
| Resultado do Infinito: recompensa | `+5 moedas · +1 fragmento (<nomes>)` | `+5 moedas · +1 fragmento (Caramelo, Saci)` |
| Resultado do Desafio e do Infinito: desbloqueio | `<Nome> desbloqueado!` / `desbloqueada!` (como na campanha) | `Mula sem Cabeça desbloqueada!` |

- `<nomes>`: mesma ordem e mesma forma da linha de fragmentos da campanha (PROGRESSAO §12).
- Modo Teste: os botões ficam desativados com o mesmo texto; a linha `Modo Teste: evoluir só na
  Progressão.` não muda.
- Bloqueado e pago não comprado não têm o botão `Subir estrela` na tela Guardiões (o botão de hoje
  fica); os textos de erro deles servem à função e à carta grande do P48.
- Maiores casos: `Mula sem Cabeça agora é Platina (4★)!` (37), `O Curupira está emprestado: só
  sobe de estrela quando for seu.` (62, até 2 linhas no `msg_label`), `Mula sem Cabeça pode subir
  para Platina!` (40). Conferir em 720×1280 e 720×1600 como na §5.7.
