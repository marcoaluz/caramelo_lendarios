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
  **P53**: o `card_label` sai da coluna fixa e vai para o balão do guardião (§7.3); o texto e
  quando ele muda continuam como aqui.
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

## 7. Tabuleiro limpo e resultado animado (P53)

Só interface. **Nenhuma regra muda**: `Rules.resolve`, `scripts/rules*.gd`, goldens, hash de
`determinism`, fases e `Economy.rewards_for` ficam intocados. **Nenhum texto muda de palavra**:
os textos de hoje só mudam de lugar (ficam num balão que abre ao tocar). Nenhuma arte nova: só
`ui_estrela_cheia`, `ui_estrela_vazia`, `icone_moeda`, `icone_fragmento` (pacote P29) e desenho
por código (`Token.ring`/`Token.leaves`/`Token.medal`). Escrito em 2026-12-11, conferido contra
`scripts/ui/game_screen.gd` do `main` (P50) e as capturas `reports/p50/depois/c1-05_*`.

**O que o P36 deixou claro e não pode sumir** (continua fixo, no mesmo nó): `msg_label` com
`Agora: <n> · <Guardião>` (5.4) e `<k>/<N> · …` (5.3); `power_warn_label` no `evo_row` (5.6);
painel de derrota, pisca-pisca, `Ver passo a passo` e `Cadeia!` (5.1–5.5) **sem nenhuma mudança**.

Contratos para os testes (nomes fixos; código em inglês):
- `scripts/ui/goal_strip.gd` (`extends RefCounted`, só `static`, puro):
  `parts(period: String, par: int, mode: String, record: int) -> Array` (7.1).
- `scripts/ui/result_fx.gd` (`extends RefCounted`, só `static`, puro): constantes de 7.5,
  `coin_icons(coins) -> int`, `frag_icons(fragments: Dictionary) -> Array`,
  `timeline(stars, coins, fragments) -> Dictionary`, `total(stars, coins, fragments, speed) -> float`,
  `star_pose(u) -> Dictionary`, `arc_point(from, to, u) -> Vector2`,
  `counter_at(before, amount, landed, n) -> int`.
- Tela de jogo (`game_screen.gd`): `band` (agora a faixa de ícones), `goal_parts`, `goal_popup`,
  `open_goal()`, `close_goal()`, `card_bubble`, `card_bubble_side`, `open_card(gid)`,
  `close_card()`, `screen_pressed(pos: Vector2)`, `coins_chip`; no resultado: `result_fx`,
  `result_anim_running`, `result_anim_t`, `advance_result(dt)`, `skip_result_anim()`,
  `result_stars_landed`, `result_coins_label`, `result_coins_shown`, `reward_minis`,
  `result_frags_shown`. Continuam com o mesmo nome e o mesmo texto: `band_label`, `hint_label`,
  `card_label`, `preview_label`, `msg_label`, `power_warn_label`, `resolve_btn`,
  `overlay_stars`, `overlay_text`.

### 7.1 Topo: placa da fase e faixa de ícones

- **Placa da fase**: a `HeaderPlate` de hoje, sem mudança (`<Capítulo> · Fase <n>` / nome;
  `Infinito · Fase <n>`; `Desafio do Dia · #<n>` / dia). Voltar e moedas também não mudam
  (o chip das moedas passa a ter nome, `coins_chip`, para o voo de 7.5).
- **Faixa** (`band`, o mesmo `PanelContainer` com a cor do período de hoje: dourado de dia, azul à
  noite; mesma altura, ~38 px): o `band_label` sai dela e entra no `goal_popup` (7.2). No lugar,
  uma fileira centrada (`HBoxContainer`, separação 10) desenhada a partir de
  `GoalStrip.parts(period, par, mode, record)`, que devolve, na ordem:

| kind | Campos | Desenho |
| --- | --- | --- |
| period | `text`: `Dia` ou `Noite` | texto 20 (estilo `caption`) |
| record | `stars`: 0–3 | com arte: `Kit.stars_row(24, 2)` + `Kit.set_stars`; sem arte: `Kit.stars_text(stars)` |
| goal | `text`: `3★:` | texto 20 |
| guardians | `count`: par; `text`: `×<par>` | ícone 28 px desenhado por código (`Token.ring(..., false, Token.PARCHMENT)` + `Token.leaves`, o aro de guardião sem sigla) seguido do texto 20 |
| power | `text`: `Poder 1` | texto 20 |
| tries | `text`: `1 tentativa` | texto 20 |
| more | `text`: `?` | círculo 26 px por código (`Token.CREAM`, contorno `#3A2A20`) com `?` 20: diz "toque aqui" |

Entre itens vizinhos, um `·` (texto 20), exceto entre `goal` e `guardians` e antes de `more`.

| Modo | `mode` | Itens | Exemplo (lido) |
| --- | --- | --- | --- |
| Campanha, Treino, sandbox, Modo Teste | `campaign` | period, record (`profile.stars`), goal, guardians, power, more | `Dia · ★★☆ · 3★: ◎×2 · Poder 1 ?` |
| Infinito | `infinite` | igual, record de `profile.inf_stars` | `Noite · ☆☆☆ · 3★: ◎×3 · Poder 1 ?` |
| Desafio do Dia (e o painel de já jogado) | `daily` | period, goal, guardians, power, tries, more (sem record) | `Dia · 3★: ◎×2 · Poder 1 · 1 tentativa ?` |

- Nos exemplos, `◎` é só a leitura do aro desenhado (o caractere não aparece na tela).
- `record` é o mesmo número que o texto de hoje usa (`int(records.get(level["id"], 0))`).
- `goal_parts` (na tela) = o último `parts(...)` desenhado; recalculado em `_refresh()`.
- Maior caso (`Noite · ☆☆☆ · 3★: ◎×4 · Poder 1 · …`) mede ~420 px: cabe em 684 numa linha.
  A faixa nunca quebra linha nem muda de altura.
- `band.mouse_filter = STOP`; tocar na faixa chama `open_goal()` (7.2).

### 7.2 Balão do objetivo (`goal_popup`): texto completo ao tocar

- `PanelContainer` com o painel do tema (pergaminho, como o Resultado), **fora da coluna** (não
  empurra nada), filho da tela de jogo, `mouse_filter = IGNORE` nele e nos filhos (o toque passa
  para o tabuleiro embaixo). Posição: x = `Kit.MARGIN`, largura 684, topo = fundo da faixa + 6.
- Conteúdo, nesta ordem (os dois `Label` de hoje, mesmo texto, mesma função que preenche):
  1. `band_label` (20, `CardText`, quebra ligada): **exatamente** o texto de hoje de `_refresh()`:
     `<Dia|Noite> · Recorde <★★☆> · Para 3★: vença com <N> <guardião|guardiões> no Poder 1`;
     no Desafio `<Dia|Noite> · Poder 1 para todos · uma tentativa · Para 3★: vença com <N> <…>`.
  2. `hint_label` (22, `CardText`, quebra ligada): `level["hint"]`, como hoje. Vazio = o rótulo
     some (`visible = false`), o balão fica só com a linha 1.
- **Abre** sozinho ao abrir uma fase (`start_level`, `start_infinite`, `start_daily`, e por
  `next_level`), se o Resultado não estiver aberto; e por `open_goal()` (toque na faixa), a
  qualquer momento fora da resolução. **Não abre** em `retry`, `show_daily_saved`, durante a
  resolução (`busy`) nem no passo a passo.
- **Fecha** (`close_goal()`) no próximo toque em qualquer lugar fora da faixa
  (`screen_pressed`), ao abrir o balão do guardião (7.3), ao RESOLVER, `Limpar`, `Dica`, ao abrir
  o Resultado, ao entrar no passo a passo e ao sair da tela. Toque na faixa com ele aberto: fica
  aberto. O toque que fecha **continua** fazendo o que faria (posicionar, selecionar etc.).
- Quando o fechamento é do balão aberto sozinho, ele encolhe até a faixa (escala 1,0 → 0,3 e
  alfa → 0, em 0,2 s, QUAD in, centro indo ao centro da faixa): mostra onde o texto mora. Fechar
  depois de `open_goal()` é imediato. `goal_popup.visible` vira `false` já no início do encolher.
- Sem cronômetro: só o toque fecha.

### 7.3 Balão do guardião (`card_bubble`): regra só ao tocar

- Saem da coluna fixa: a placa de dica (`hint_label`, vai para 7.2), `preview_label`
  (`Sozinho, faria isto.`) e `card_label`. Os dois últimos vão para o `card_bubble`. Na coluna
  fica só a placa com `msg_label` (1 linha, 34 px, como hoje).
- `card_bubble`: `PanelContainer` pergaminho, fora da coluna, `mouse_filter = IGNORE` (nele e
  nos filhos), x = `Kit.MARGIN`, largura 684. Conteúdo: `preview_label` (18, `CardNote`) em cima
  e `card_label` (22, `CardText`, até 2 linhas, quebra ligada). Os textos são **os de hoje**:
  `card_label.text = Cards.text_of(gid)` e `preview_label.text` calculado em `_refresh()` como
  hoje (`PREVIEW_TEXT` só com prévia na tela); `preview_label` vazio fica `visible = false`.
- **Abre** (`open_card(gid)`) em todo toque que envolve um guardião, com o guardião do toque:
  | Toque | gid | Onde ele fica depois |
  | --- | --- | --- |
  | selecionar na mão (`select`) | o selecionado | mão |
  | posicionar (toque-toque ou arrasto da mão) | o posicionado (não o próximo selecionado) | tabuleiro |
  | girar um posicionado | o girado | tabuleiro |
  | ET: reabrir alvo ou escolher a casa de soltura | `et_varginha` | tabuleiro |
  | arrastar um posicionado | o arrastado | tabuleiro |
  | tirar do tabuleiro (volta para a mão) | o tirado | mão |
  Erro de posicionamento (`placement_error`) não abre (só a mensagem vermelha, como hoje). Sem
  cartão e sem prévia (os dois textos vazios) não abre.
- **Lado** (`card_bubble_side`), pelo lugar do guardião **depois** do toque:
  `"hand"` → fundo do balão 8 px acima do topo da barra da mão; `"below"` (casa com y ≤ 2) →
  topo do balão 8 px abaixo do fundo da casa; `"above"` (y ≥ 3) → fundo do balão 8 px acima do
  topo da casa. Fechado: `""`. Assim o guardião tocado nunca fica embaixo do balão.
- **Fecha** (`close_card()`): no próximo toque em qualquer lugar (`screen_pressed`, antes de o
  toque ser tratado; se o toque for em outro guardião, o balão dele abre em seguida), ao abrir o
  `goal_popup`, ao RESOLVER, `Limpar`, `Dica`, Resultado, passo a passo, sair da tela e abrir
  fase. Fechar só esconde: `card_label.text` continua com o último cartão (CARTOES §4: vazio só
  ao abrir a fase), então `card_label.text` e `card_bubble.visible` são conferidos separados.
- A prévia desenhada no tabuleiro (P23) **não** some quando o balão fecha; só a legenda some.
- **Como o jogador novo descobre**: o balão abre sozinho no primeiro gesto que todo jogador faz
  (tocar na ficha da mão ou pôr o guardião na casa), colado no guardião; e a faixa do topo
  abre aberta na entrada da fase e, ao fechar, encolhe até a faixa, que termina com o `?`.
  Não há tutorial novo nem marca no perfil.
- **Fica fixo** (sem balão): `msg_label` (resumo de invasores ao abrir, mensagens de jogada e
  erro, `Agora: <n> · <Guardião>`, passo a passo), a mão, `evo_row` com `hand_power_label` e
  `power_warn_label` (P36 §5.6, sem mudança), a fileira `Poder: Nv1 Nv2 Nv3` do Modo Teste e a
  fileira de ações. Durante a resolução os dois balões estão fechados e não abrem.
- `screen_pressed(pos)` é chamado pelo `_input` em todo `InputEventMouseButton` (esquerdo) ou
  `InputEventScreenTouch` com `pressed`, sem consumir o evento. Com o Resultado aberto, não faz
  nada (o Resultado tem o próprio toque, 7.5).

### 7.4 Altura do tabuleiro

- **Regra de layout**: a coluna fica, de cima para baixo, `top` (Voltar, placa, moedas) ·
  `band` · `board` (`SIZE_EXPAND_FILL`) · placa do `msg_label` · mão · `evo_row`/`power_row` ·
  ações. Nada novo entra na coluna; balões ficam por cima, fora dela, e abrir ou fechar balão
  **não muda** `board.size`.
- **Meta em 720×1280** (lógico, com arte, Progressão, mão de 2, ex. c1-05): hoje
  `board.cell_size()` ≈ 92 (grade 552 px, limitada pela altura). Saem ~66 px da placa de dica e
  80 px da placa de textos (24 da prévia + 56 do cartão); o tabuleiro precisa de ~108 a mais
  para encostar na largura. **Meta**: `board.size.y ≥ board.size.x` (limitado pela largura de
  684) e `board.cell_size() ≥ 108` (com arte: `floor(684 / 6,24)` = 109; grade ~654 px, +18 %).
  Sem arte: `cell_size() == 114`. Em 720×1600 vale o mesmo (sobra vertical em volta).
- **RESOLVER continua o mais forte**: único botão `Kit.PRIMARY` fora do Resultado enquanto se
  posiciona; tamanho e fonte de hoje (`custom_minimum_size` 216×88, fonte 32/34, `stretch_ratio`
  1,6); mais largo que `Limpar` e `Dica`. A faixa e os balões não são `Button` e nunca cobrem a
  fileira de ações.

### 7.5 Resultado animado (vitória)

**Quando**: o painel abre como hoje, no mesmo momento (P37 §14.4: vitória ≤ 1,2 s do fim da
animação até `_show_result`; isso não muda e não conta o que vem aqui). A animação **começa
quando `overlay.visible` vira `true`** e dura no máximo **2,5 s em 1×** (1,25 s em 2×). Vale nas
vitórias da campanha, Treino, sandbox, Modo Teste, Infinito e Desafio do Dia. **Não** vale na
derrota (o painel do P36 não muda em nada), no painel de já jogado do Desafio, no `Ver resultado`
do passo a passo, nem **sem arte** (`Kit.art_on()` falso: painel final na hora, como hoje).

**Textos**: `overlay_text` fica **igual ao de hoje**, palavra por palavra (inclui
`+30 moedas · +3 fragmentos (Caramelo, Saci)`, `Sem recompensa nova.`, desbloqueios, capítulo).
O que voa é o que o texto diz:

| Modo | Moedas (`amount`) | Fragmentos |
| --- | --- | --- |
| Campanha e Treino (`_records()`) | `last_reward["coins"]` (= `Economy.rewards_for` via `record_result`) | `last_reward["fragments"]` (idem) |
| Sandbox, Modo Teste, debug | 0 (não grava) | nenhum |
| Infinito | `last_reward["coins"]` se `first`, senão 0 | nenhum hoje (se o P46b puser `fragments`, voa igual) |
| Desafio do Dia | `daily_attempt["coins"]` | nenhum hoje (idem) |

A dica de capítulo (`+1 dica`) e os desbloqueios só aparecem no texto (não voam).

**Peças novas no painel** (só com arte): `result_fx` (`Control` por cima de todo o overlay,
`mouse_filter = STOP` enquanto anima, `IGNORE` depois), onde nascem as peças que voam;
`result_coins_label` dentro de um chip de moedas (`Kit.coins_box(22)`) no `result_fx`, no mesmo
retângulo global do `coins_chip` do topo (fica por cima do escurecido), visível com `amount > 0`;
`reward_minis` (`HBoxContainer` centrado, entre `overlay_text` e os botões, visível só com
fragmentos): uma coluna por gid de `fragments`, na mesma ordem do texto, com
`Token.medal(gid, 64, Kit.portrait(gid))` e um `Label` 22 embaixo (vazio até o 1º fragmento
chegar; depois `+<k>`).

**Linha do tempo** (`ResultFx.timeline(stars, coins, fragments)`, segundos de 1×, t = 0 na
abertura do painel). Constantes em `result_fx.gd`:

```gdscript
const STAR_GAP := 0.30      # entre o início de uma estrela e o da próxima
const STAR_FALL := 0.40     # queda de cada estrela
const STAR_DROP := 220.0    # px acima do lugar final
const STAR_TILT := -30.0    # graus no início; 0 no pouso
const STAR_FROM := 1.4      # escala no início; 1,0 no pouso
const LAND_TIME := 0.12     # assentar do pouso (estrela, contador, miniatura)
const COIN_GAP := 0.06
const COIN_FLY := 0.45
const COINS_PER_ICON := 10
const COIN_ICONS_MAX := 8
const FRAG_DELAY := 0.15
const FRAG_GAP := 0.06
const FRAG_SPREAD := 0.66   # teto do espalhamento dos fragmentos
const FRAG_FLY := 0.50
const ARC_RISE := 140.0     # px: o voo sobe em arco
const RESULT_MAX := 2.5
```

- **Estrelas** (s = estrelas da vitória, 1–3): ao abrir, `Kit.set_stars(overlay_stars, 0)` (três
  vazias). A estrela i (0 ≤ i < s) começa em `i·STAR_GAP` e pousa em `i·STAR_GAP + STAR_FALL`.
  Cai uma cópia `ui_estrela_cheia` (mesmo tamanho, 116) no `result_fx`, centrada sobre a casa i
  de `overlay_stars`. Pose em `u` ∈ [0, 1] (`ResultFx.star_pose(u)`):
  `offset_y = −STAR_DROP·(1 − u²)` (QUAD in: cai acelerando); `rot = STAR_TILT·(1 − sin(u·π/2))`;
  `scale_y = lerp(STAR_FROM, 1, u)`; `scale_x = scale_y · max(0,15, |cos(2π·u)|)` (uma volta no
  eixo vertical, o "3D"); `dark = cos(2π·u) < 0` (verso: `modulate` 0,8). No pouso: a cópia some,
  `Kit.set_stars(overlay_stars, i + 1)`, a casa faz `scale` (1,12; 0,88) → (1; 1) em `LAND_TIME`
  (BACK out, pico ≤ 10 %), `result_stars_landed = i + 1` e toca o som `estrela`.
  `R = (s − 1)·STAR_GAP + STAR_FALL` (pouso da última: 0,40 / 0,70 / 1,00).
- **Moedas**: `n = ResultFx.coin_icons(amount)` = 0 se `amount ≤ 0`, senão
  `clampi(ceili(amount / 10.0), 1, 8)`. O ícone j (`icone_moeda`, 40 px) sai do centro de
  `overlay_stars` em `R + j·COIN_GAP` e chega ao centro do `result_coins_label` em `COIN_FLY`,
  pelo arco `ResultFx.arc_point(from, to, u)` (Bézier quadrática com controle no meio do caminho
  subido `ARC_RISE`; `u` com QUAD in-out); escala 1,0 → 0,7. A cada chegada:
  `result_coins_shown = ResultFx.counter_at(before, amount, landed, n)` =
  `before + amount·landed / n` (divisão inteira; `landed = n` dá o valor exato), com
  `before = app.profile.coins − amount`; o chip faz o assentar. Fim: `app.profile.coins`.
- **Fragmentos**: `ResultFx.frag_icons(fragments)` = lista de gids, cada gid repetido
  `fragments[gid]` vezes, na ordem do dicionário (m = tamanho). Gap `g = min(FRAG_GAP,
  FRAG_SPREAD / max(1, m − 1))`. O ícone k (`icone_fragmento`, 32 px) sai do centro de
  `overlay_stars` em `R + FRAG_DELAY + k·g` e chega à miniatura do seu gid em `FRAG_FLY`, pelo
  mesmo arco. A cada chegada, `result_frags_shown[gid] += 1`, o `Label` da miniatura vira
  `+<result_frags_shown[gid]>` e a miniatura faz o assentar. Fim: `+<fragments[gid]>` em cada uma.
- **Total** = maior pouso + `LAND_TIME`. Pior caso (3★, 8 moedas, 4 guardiões × 3 fragmentos =
  12): estrelas 1,00; moedas 1,00 + 0,42 + 0,45 = 1,87; fragmentos 1,00 + 0,15 + 0,66 + 0,50 =
  2,31; total **2,43 ≤ 2,5**. Caso c1-05 (3★, +30, 2 × 3): moedas 1,57; fragmentos 1,00 + 0,15 +
  0,30 + 0,50 = 1,95; total 2,07. Vitória sem recompensa: 1★ 0,52; 3★ 1,12.
  `ResultFx.total(stars, coins, fragments, speed)` = total / speed.
- **Relógio**: sem nó `Tween` (como o P37 §14): `_process(delta)` chama `advance_result(delta)`,
  que soma `delta·speed` a `result_anim_t` (o `_end_anim` já pôs `Engine.time_scale = 1`, por
  isso aqui o código **multiplica** pela velocidade; não mexer em `time_scale`) e desenha tudo
  pela linha do tempo. Com `result_anim_t ≥ total`, chama `skip_result_anim()`.
- **Pular**: com `result_anim_running`, qualquer toque no overlay é **engolido** pelo
  `result_fx` (nenhum botão do painel recebe esse toque) e chama `skip_result_anim()`: as
  peças que voam somem, `overlay_stars` = s cheias, `result_stars_landed = s`, o chip =
  `app.profile.coins`, cada miniatura = `+<fragments[gid]>`, `result_anim_running = false`,
  `result_fx.mouse_filter = IGNORE`. Os sons `estrela` que faltavam tocam na hora (o número
  total de `estrela` continua s, como no P24). Os botões funcionam a partir do toque seguinte.
- **"Pular animação"** apertado na resolução (`skipping`) e `instant`: o painel já abre no
  estado final (`result_anim_running == false` desde a abertura), sons como hoje.
- **2×**: `speed == 2` divide todos os tempos por 2 (total ≤ 1,25 s).
- **Sair** (`leave`, Voltar do Android) no meio: `_finish_result_fx()` (estado final, sem as `estrela` que faltavam) e nada fica no ar.
  Ao sair, o estado final é aplicado **sem** tocar as `estrela` que faltavam (o jogador já está no menu).
- **Som**: `vitoria` na abertura (como hoje); `estrela` no pouso de cada estrela (intervalo
  `STAR_GAP`, era 0,25). Ordem e quantidade iguais às de hoje. Sem som novo para moedas.
- **Derrota**: nada desta seção. Título, texto, botões, pisca-pisca e passo a passo do P36
  ficam exatamente como estão (5.1–5.3); o Infinito e o Desafio mantêm o painel de derrota de hoje.
- Telemetria, perfil e arquivo salvo: nada muda (a gravação acontece antes, como hoje; pular a
  animação do Resultado não conta como `on_skip`).

### 7.6 Casos de teste

Mapas e eventos como na §5.8. Telas em 720×1280 e 720×1600, salvo quando dito.

**P53-01 · Ícones do objetivo (puro)**
`GoalStrip.parts("Dia", 2, "campaign", 2)` = `[{kind: period, text: Dia}, {kind: record, stars: 2},
{kind: goal, text: 3★:}, {kind: guardians, count: 2, text: ×2}, {kind: power, text: Poder 1},
{kind: more, text: ?}]`. `parts("Noite", 1, "infinite", 3)`: record 3, guardians `×1`.
`parts("Dia", 4, "daily", 0)`: sem record, com `{kind: tries, text: 1 tentativa}` antes do more.
Função pura: mesma entrada = mesma saída.

**P53-02 · Faixa da fase bate com a fase e o texto completo não muda**
Progressão, c1-05 (par 2, dia), `profile.stars["c1-05"] = 2`. `goal_parts` =
`parts("Dia", 2, "campaign", 2)`. `band_label.text` =
`Dia · Recorde ★★☆ · Para 3★: vença com 2 guardiões no Poder 1` e `hint_label.text` =
`Empurre primeiro, depois o Saci acerta quem parou na diagonal.` (iguais aos de hoje; os testes
`test_p29_ajustes` 346–367 e `test_infinito` 777/917 passam sem mudança). Para cada fase com par
1 e 2: o `count` de guardians == `level["par"]`.

**P53-03 · Balão do objetivo abre sozinho, fecha no toque, reabre na faixa**
Ao abrir c1-05: `goal_popup.visible == true` com `band_label` e `hint_label` dentro.
`screen_pressed` numa casa vazia do tabuleiro → `goal_popup.visible == false` e o guardião
selecionado **foi posicionado** pelo mesmo toque (com o `tap_cell` que o segue). `open_goal()` →
`true`. `resolve()` → `false` durante e depois; `open_goal()` com `busy` → continua `false`.
`retry()` → não reabre. `start_level` de outra fase → reabre. Desafio: abre com o texto
`… · Poder 1 para todos · uma tentativa · Para 3★: …`.

**P53-04 · Balão do guardião ao selecionar (mão)**
Modo Teste, c1-20 (P28). Ao abrir: `card_label.text == ""`, `card_bubble.visible == false`.
Para cada gid da mão: `select(gid)` → `card_bubble.visible`, `card_bubble_side == "hand"`,
`card_label.text == Cards.text_of(gid)`; `msg_label` não muda. `screen_pressed(...)` →
`card_bubble.visible == false` e `card_label.text` continua o último. `play_level(p01)` →
`card_label.text == ""`. `board.size` igual antes e depois de cada abrir/fechar.

**P53-05 · Lado do balão no tabuleiro; prévia só dentro dele**
c1-05, mão [caramelo, saci]. Posicionar o Caramelo numa casa válida com y ≥ 3 (ex.: (0,4)) →
`card_label` = cartão do Caramelo (não do Saci, que virou o selecionado),
`card_bubble_side == "above"`, fundo do balão ≤ topo da casa − 8;
`preview_label.text == "Sozinho, faria isto."` (alcance ligado). Posicionar o Saci numa casa
válida com y ≤ 2 → `"below"`, topo do balão ≥ fundo da casa + 8. Tocar no Caramelo com
o Caramelo selecionado → gira e abre `"above"`. Alcance desligado → `preview_label.text == ""`
e invisível, o balão abre só com o cartão. Casa inválida (pedra) → mensagem de erro, balão não
abre. Tirar o Saci (tocar nele com outro selecionado) → `"hand"`, cartão do Saci (P28 linha 255).

**P53-06 · O que o P36 deixou fixo continua à vista** (mapa do P36-13)
RESOLVER: a cada `act`, `msg_label` = `Agora: 1 · Mula sem Cabeça`, `Agora: 2 · Caramelo`,
`Agora: 3 · Saci`, e nesse tempo `card_bubble.visible == false` e `goal_popup.visible == false`.
Com o P36-14 (evoluído posicionado): `power_warn_label.text == "Com evoluído: vale no máximo ★."`,
`power_warn_label` filho do `evo_row` e visível, com o balão aberto ou fechado. Derrota do P36-01:
título, texto e os 3 botões idênticos aos da §5.8; `Ver passo a passo` dá `0/3 · Antes de
resolver.` no `msg_label`.

**P53-07 · Altura e RESOLVER**
720×1280, arte ligada, Progressão, c1-05: `board.size.y >= board.size.x`,
`board.cell_size() >= 108` (hoje ≈ 92; o test-writer mede no `main` antes do dev e põe o número
no comentário). Arte desligada: `cell_size() == 114`. 720×1600: idem. Modo Teste (fileira de
Nv) e Desafio (sem fileira): `board.size.y >= board.size.x`. `resolve_btn.theme_type_variation
== Kit.PRIMARY`; nenhum outro `Button` visível fora do overlay com `PRIMARY`;
`resolve_btn.size.x > clear_btn.size.x` e `> hint_btn.size.x`; `resolve_btn.size.y >= 88`.

**P53-08 · Linha do tempo (puro)**
`coin_icons`: 0→0, 5→1, 10→1, 30→3, 45→5, 200→8. `counter_at(420, 30, k, 3)` = 430, 440, 450
para k = 1, 2, 3. `frag_icons({caramelo: 3, saci: 3})` = `[caramelo×3, saci×3]`.
`total(3, 30, {caramelo:3, saci:3}, 1)` = 2,07 (±0,001); `total(3, 80, 4 gids × 3, 1)` = 2,43 ≤
`RESULT_MAX`; com `speed` 2 = 1,215 ≤ 1,25. `total(1, 0, {}, 1)` = 0,52. `star_pose(0)`:
`offset_y` −220, `rot` −30, `scale_y` 1,4; `star_pose(1)`: 0, 0, 1,0, `scale_x` 1,0, `dark`
falso; `star_pose(0.25)`: `scale_x` = 0,15·`scale_y` (±0,001); `star_pose(0.1)`: `dark` falso;
`star_pose(0.5)`: `dark` verdadeiro. `arc_point(a, b, 0) == a`, `(a, b, 1) == b`.

**P53-09 · Vitória c1-05 3★ pela primeira vez: valores = `rewards_for`**
Perfil novo com c1-05 liberada, 420 moedas, exemplo da Dica, RESOLVER (sem `instant`). Ao
abrir o painel: `overlay_text` contém `+30 moedas · +3 fragmentos (Caramelo, Saci)` (igual a
hoje); `Economy.rewards_for(level_result)` dá `coins` 30 e `fragments` {caramelo: 3, saci: 3}
(mesmos de `last_reward`). `result_anim_running`, `result_stars_landed == 0`,
`result_coins_shown == 420`. `advance_result(0.41)` → 1 estrela; `(0.30)` → 2; `(0.30)` → 3;
`advance_result(1.1)` → `result_coins_shown == 450 == app.profile.coins`,
`result_frags_shown == {caramelo: 3, saci: 3}`, rótulos `+3`/`+3`, `result_anim_running == false`.
Sons: `vitoria` + 3× `estrela`.

**P53-10 · Tocar pula; o toque não aperta botão**
Mesmo caso; depois de `advance_result(0.5)`, um clique sobre o botão `Próxima fase`: o painel
continua aberto, a fase continua c1-05, estado final na hora (3 cheias, 450, `+3`/`+3`),
`result_anim_running == false`, 3× `estrela` no total. Um segundo clique em `Próxima fase` abre
c1-06.

**P53-11 · Rejogar sem estrela nova; sandbox; Modo Teste**
c1-05 de novo com 3★: `Sem recompensa nova.`, `reward_minis` invisível, nenhuma moeda voa
(`coin_icons(0) == 0`), estrelas caem, total 1,12. Sandbox e Modo Teste: estrelas caem, nada
voa, texto `Sandbox: nada é salvo.` igual a hoje.

**P53-12 · 2×, "Pular animação" e `instant`**
Com `speed == 2`: `advance_result(0.21)` (real) já pousou a 1ª estrela (0,40 de 1×); termina em
≤ 1,25 s reais; `Engine.time_scale == 1.0` durante todo o Resultado. Com "Pular animação"
apertado na resolução ou `instant`: ao abrir, `result_anim_running == false` e estado final.

**P53-13 · Infinito e Desafio**
Infinito, 1ª vitória: `+5 moedas` no texto, 1 moeda voa, chip termina em
`app.profile.coins`; 2ª vitória: nada voa. Desafio vencido: `daily_attempt["coins"]` voa;
painel de já jogado: sem animação. Derrota no Infinito e no Desafio: painel de hoje.

**P53-14 · Derrota não anima e sem arte não anima**
Derrota P36-01: `result_anim_running == false`, `reward_minis` invisível, texto e botões da §5.1.
Arte desligada, vitória c1-05: painel como hoje (título `★★★`, sem chip extra, sem miniaturas),
`result_anim_running == false`; faixa com o record em texto (`★★☆`).

**P53-15 · Nada muda fora da interface**
`Rules.resolve` e `Rules.solve` das 70 fases, goldens e hash de `determinism` iguais; o perfil
(`to_dict()`) depois de vencer com e sem pular a animação é o mesmo; os testes do P28
(`test_clareza`), P29 (`test_p29_ajustes`), P36 e P50 passam sem mudança. Limites de 5.7
conferidos de novo com os textos dentro dos balões (cartão ≤ 2 linhas, `band_label` ≤ 2 linhas).
