# Cartões de guardião — uma frase por guardião (P28)

Fonte única do texto do cartão. Só o `designer-regras` edita este arquivo; o `dev-gdscript`
copia **exatamente** para `data/cartoes.json`. As regras continuam na `docs/RULES.md` §4 (o
cartão resume; nunca muda regra). Conferido contra a RULES em 2026-12-07.

## 1. Contrato

- Um cartão por guardião de `scripts/data/guardians.gd` (13, inclusive o ET; 16 depois do
  P64–P66, §2.1).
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

### 2.1 Cartões a entrar no P64–P66 (aprovados pelo Marco em 2026-12-18)

Conferidos contra a RULES 1.13 (4.14–4.16). **Ficam aqui, fora da tabela da §2, até o
guardião existir em `scripts/data/guardians.gd`**: o `test_clareza` lê como cartão toda linha
que começa com pipe + espaço + crase e exige 13. O prompt que cria o guardião (P64 Cuca, P65
Caipora, P66 Boi-bumbá) **move a linha** para a §2, com o id entre crases, copia o texto para
`data/cartoes.json` e sobe o 13 do teste para 14, 15 e 16 (com registro em DECISOES). Nenhuma
linha desta subseção começa com pipe + espaço + crase.

| id | Cartão | Caracteres |
| --- | --- | --- |
| cuca | Cuca: transforma em sapo o invasor especial mais perto. | 55 |
| caipora | Caipora: marca o invasor mais forte; cada golpe nele tira 1 a mais. | 67 |
| boi_bumba | Boi-bumbá: o guardião colado na diagonal dele age por último. | 61 |

Raridade e letra (raridade provisória, **adotada pelo Marco em 2026-12-18**, DECISOES; não muda
regra nem texto do cartão): Cuca, Mítico, letra `CC`; Caipora, Épico, letra `CP`; Boi-bumbá, Épico,
letra `BB`. As três letras são únicas entre guardiões e invasores.

Se a **alternativa B** do Boi-bumbá for ativada (RULES 4.16.16, gatilho do P66), o cartão dele
passa a ser `Boi-bumbá: na diagonal dele, cada golpe do guardião tira 1 a mais.` (66 caracteres)
e a linha do Boi na §3 passa a ser: só guardião com ação; diagonal colada; +1 só em dano de
guardião, nunca em Bateu/Tonto/Queimou; dois Bois não somam; com a Caipora soma +2 (selo `+1` no
par, interface). Sem ativação, valem a tabela acima e a §3 como estão.

Ordem na §2 depois de entrar: a Cuca logo depois da Mãe-de-Ouro (fim da ordem fixa da
PROGRESSAO §5.4, onde ela entra); ET, Caipora e Boi-bumbá por último, nessa ordem (temporada,
fora da ordem fixa). Nomes exatos para o `guardians.gd`: `Cuca` (artigo `a`), `Caipora` (`a`),
`Boi-bumbá` (`o`).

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
| Cuca | "especial" = Tratorzão, Turista, Garimpeiro, Influencer ou drone; até 3 casas; empate por leitura; sapo = invasor comum (não firme, não voa, não desliza, não suja); Influencer sapo perde os escudos que deu; não fere (4.14) | prévia com o selo de sapo no alvo (interface, não regra) |
| Caipora | "mais forte" = maior vida, até 3 casas, empate pela distância e depois leitura; só terrestre; "golpe" = dano de guardião (Bateu/Tonto/Queimou continuam 1); escudo absorve 1 do total (4.15) | prévia com a folha no marcado (interface, não regra) |
| Boi-bumbá | só guardião com ação (passivos não); a diagonal é a colada (1 casa); vários pares mantêm a ordem entre si (4.16) | ficha do par mostra `Fim` (interface, não regra) |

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

### 4.1 Toque no recém-posicionado (revisão de 2026-12-27)

Depois de posicionar, a mão já seleciona o próximo guardião, mas a mensagem continua
`<Nome> posicionado. Toque nele para girar.`. Por isso, o direcional **recém-posicionado**
(por toque ou arrasto) **gira** quando é tocado, mesmo com outro selecionado, quantas vezes for.
Isso termina quando a pessoa escolhe qualquer ficha na mão (`select`), quando o guardião sai do
tabuleiro, em `Limpar` ou ao abrir fase: daí em diante vale o toque de sempre (com outro
selecionado, o tocado volta para a mão).

**Dica que manda tirar** (`Dica: tire o X do tabuleiro.`): o toque em X devolve para a mão, mesmo
sendo direcional, recém-posicionado ou o selecionado. Vale até alguém sair do tabuleiro, outro
posicionamento, outra Dica, `Limpar` ou fase nova.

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
- Somem do painel de derrota da campanha: `Invadiram a vila!` e a linha antiga de sobreviventes
  (contagem + "mude a posição ou a ordem do combo"). A expressão `ordem do combo` não aparece em
  nenhum texto do jogo. O Infinito e o Desafio continuam com uma linha de sobreviventes, no
  plural certo da §7.8 (P68).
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
| frog | `O <Invasor> virou sapo.` (P64, RULES 4.14) |
| mark | `A Caipora marcou o <Invasor>.` · `id = -1`: `Caipora: ninguém marcado.` (P65, RULES 4.15) |
| dance | `O Boi-bumbá chamou <n> pra dançar.` · n = 0: `Boi-bumbá: ninguém pra dançar.` (P66, RULES 4.16) |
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
- **P65/P66** (RULES 4.15–4.16): `mark` faz a vez ser `"caipora"` e `dance` faz a vez ser
  `"boi_bumba"`, como o `pegadas`; `frog` herda a vez (da Cuca). Com Boi-bumbá a sequência
  segue a ordem real dos `act` (pares no fim) e o `<n>` de `Agora:` de um par é `Fim`
  (`Agora: Fim · Caramelo`, 21 caracteres; o maior, `Agora: Fim · Mula sem Cabeça`, 28 ≤ 30).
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
nenhum outro evento aparece texto de combo. **Não mudam**: `result["combo"]`, a linha de
combo da vitória e do Desafio do Dia (o número; o plural é o da §7.8 desde o P68:
`Combo: 1 golpe.` / `Combo: N golpes.`), o texto copiado do Desafio, e
`EventFx.sounds_for` (o som `combo` continua igual; alinhar o som com a Cadeia fica para o P38).

### 5.6 Aviso de Poder antes do RESOLVER

**O que vale hoje (antes do P43)**: PROGRESSAO §8 e §12 continuam em vigor (a §20 diz que só
muda quando o P43b entrar; a "Ajuda: Poder 2" do M1 ainda não existe). Logo: na Progressão com
`Evolução: ligada`, guardião desbloqueado com Nv ≥ 10 resolve em Poder 2+; se estiver
**posicionado**, a vitória vale no máximo ★ (RULES 7.1). Na mão sem posicionar não tira estrela.

- **Condição**: o modo mostra a linha de Evolução (Progressão, campanha/Treino/sandbox/Infinito;
  `evo_row` visível) **e** algum valor de `Economy.power_in_use(_resolve_power(), placements)`
  é > 1. É a mesma conta das estrelas: o aviso aparece exatamente quando elas ficam limitadas.
  **P68** (§7.9): com todos os guardiões da mão em Nível 1 o `evo_row` fica escondido; como aí
  todo Poder é 1, o aviso já não apareceria. Com algum em Nível > 1, condição, texto e lugar
  iguais aos de hoje.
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
- **MUDANÇA DE REGRA (P43, M1) — vale a partir do P43b** (PROGRESSAO §8 e §12; DECISOES
  2026-12-18): **condição** = Ajuda ligada (`Ajuda ligada: Poder 2`, Progressão ou Infinito)
  **e** pelo menos um guardião posicionado; **texto** `power_warn_label` =
  `Ajuda ligada: vale no máximo ★.`; mesma linha, mesmo tamanho, sempre no layout. **Aparece** ao
  ligar a Ajuda com alguém posicionado ou ao posicionar com ela ligada; **some** ao desligar, ao
  tirar o último guardião, em `Limpar` e ao abrir outra fase. `hand_power_label` sai (não há mais
  Poder por guardião). Não aparece no Modo Teste nem no Desafio. Os testes do aviso
  (`test_derrota_clara`, `test_tabuleiro_limpo`, `test_p29_ajustes`, `test_tipografia`) são
  reescritos no P43b, sem apagar caso.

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
(como hoje); a linha de combo da vitória com o mesmo número de antes (texto da §7.8 desde o
P68). `bash tools/godot.sh determinism`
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

**P68 (Tela de jogo sem atrapalhar), revisto em 2026-12-22** contra o `main` do P67 e as capturas
`reports/shots/fase_o/antes/{720,1080}` (`c1-03`, `c1-16`, `c2-18`, `c2-20`, `c3-19`, Desafio),
onde os balões tapam uma linha inteira do tabuleiro. Continua só interface: `docs/RULES.md`,
`scripts/rules*.gd`, goldens, hash de `determinism`, fases e economia **iguais aos do P67**.
Mudam: onde os balões abrem (§7.2, §7.3, §7.7: **nunca** em cima do tabuleiro), o lugar da grade
dentro do `board` (§7.4), quando o `evo_row` aparece (§7.9), três textos (§7.8: prévia e
plurais), as opções de desenvolvimento e o `Sair` (§7.10) e os botões da vitória (§7.11). Quando
cada balão abre e fecha **não muda**.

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
- `scripts/ui/balloon_layout.gd` (P68; `extends RefCounted`, só `static`, puro): `GAP`, `PAD_Y`,
  `place(full_h, compact_h, cells, msg_top, top_min) -> Dictionary` (§7.7).
- Tela de jogo (`game_screen.gd`): `band` (agora a faixa de ícones), `goal_parts`, `goal_popup`,
  `open_goal()`, `close_goal()`, `card_bubble`, `card_bubble_side`, `open_card(gid)`,
  `close_card()`, `screen_pressed(pos: Vector2)`, `coins_chip`; P68: `goal_popup_side`,
  `goal_popup_compact`, `card_bubble_compact`, `msg_plate`, `board_rect()`,
  `static combo_text(n)`, `static left_text(n)`, `static count_text(n, zero, one, many)`,
  `static shows_evo_row(testing, daily, guardians, hand)`; no resultado: `result_fx`,
  `result_anim_running`, `result_anim_t`, `advance_result(dt)`, `skip_result_anim()`,
  `result_stars_landed`, `result_coins_label`, `result_coins_shown`, `reward_minis`,
  `result_frags_shown`. Continuam com o mesmo nome e o mesmo texto: `band_label`, `hint_label`,
  `card_label`, `preview_label`, `msg_label`, `power_warn_label`, `resolve_btn`,
  `overlay_stars`, `overlay_text` (P68: `preview_label` e as linhas de combo e de sobreviventes
  do `overlay_text` passam aos textos da §7.8; o resto do texto não muda).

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
| guardians | `count`: par; `text`: `×<par>` | ícone 28 px desenhado por código (`Token.paw`, patinha em disco verde; revisão de 2026-12-27: o aro creme com dourado parecia moeda) seguido do texto 20 |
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
  para o que estiver embaixo). **Posição (P68)**: x = `Kit.MARGIN`, largura = largura da tela −
  2·`Kit.MARGIN` (684 na largura lógica 720), y pela faixa dos balões (§7.7):
  `goal_popup_side` = `"lower"` (entre o tabuleiro e a placa da mensagem) ou `"upper"` (acima do
  tabuleiro), `""` fechado. A posição antiga (topo = fundo da faixa + 6, por cima das primeiras
  linhas do tabuleiro) sai. Modo compacto (§7.7): `band_label.visible = false` (o texto continua
  em `band_label.text`; a faixa de ícones mostra o mesmo resumo).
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

- Saem da coluna fixa: a placa de dica (`hint_label`, vai para 7.2), `preview_label` (a legenda
  da prévia, `PREVIEW_TEXT`, texto da §7.8) e `card_label`. Os dois últimos vão para o
  `card_bubble`. Na coluna fica só a placa com `msg_label` (`msg_plate`, 1 linha, 34 px, como
  hoje).
- `card_bubble`: `PanelContainer` pergaminho, fora da coluna, `mouse_filter = IGNORE` (nele e
  nos filhos), x = `Kit.MARGIN`, largura = largura da tela − 2·`Kit.MARGIN` (684). Conteúdo:
  `preview_label` (18, `CardNote`) em cima e `card_label` (22, `CardText`, até 2 linhas, quebra
  ligada). `card_label.text = Cards.text_of(gid)` (como hoje) e `preview_label.text` calculado em
  `_refresh()` como hoje (`PREVIEW_TEXT` só com prévia na tela; o valor de `PREVIEW_TEXT` é o da
  §7.8); `preview_label` vazio fica `visible = false`. Modo compacto (§7.7):
  `preview_label.visible = false` (a prévia desenhada no tabuleiro continua).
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
- **Lugar (P68)** (`card_bubble_side`): o mesmo para qualquer toque, pela faixa dos balões
  (§7.7): `"lower"` (entre o tabuleiro e a placa da mensagem) ou `"upper"` (acima do tabuleiro);
  fechado: `""`. Não depende mais da casa nem de o guardião estar na mão: o balão nunca cobre
  casa do tabuleiro, a mão nem a placa da mensagem, então o guardião tocado e a mensagem da
  jogada (`… posicionado. Toque nele para girar.`) ficam sempre à vista. Os três lados antigos
  (acima da mão, abaixo da casa, acima da casa) saem.
- **Fecha** (`close_card()`): no próximo toque em qualquer lugar (`screen_pressed`, antes de o
  toque ser tratado; se o toque for em outro guardião, o balão dele abre em seguida), ao abrir o
  `goal_popup`, ao RESOLVER, `Limpar`, `Dica`, Resultado, passo a passo, sair da tela e abrir
  fase. Fechar só esconde: `card_label.text` continua com o último cartão (CARTOES §4: vazio só
  ao abrir a fase), então `card_label.text` e `card_bubble.visible` são conferidos separados.
- A prévia desenhada no tabuleiro (P23) **não** some quando o balão fecha; só a legenda some.
- **Como o jogador novo descobre**: o balão abre sozinho no primeiro gesto que todo jogador faz
  (tocar na ficha da mão ou pôr o guardião na casa), logo acima da mensagem da jogada (P68: não
  mais colado no guardião, para não tapar o tabuleiro); e a faixa do topo
  abre aberta na entrada da fase e, ao fechar, encolhe até a faixa, que termina com o `?`.
  Não há tutorial novo nem marca no perfil. **P67**: a única exceção é o guia da primeira
  partida (§12), só na `c1-01`, também sem marca no perfil.
- **Fica fixo** (sem balão): `msg_label` (resumo de invasores ao abrir, mensagens de jogada e
  erro, `Agora: <n> · <Guardião>`, passo a passo), a mão, `evo_row` com `hand_power_label` e
  `power_warn_label` (P36 §5.6, sem mudança; P68: só quando visível, §7.9), a fileira
  `Poder: Nv1 Nv2 Nv3` do Modo Teste e a
  fileira de ações. Durante a resolução os dois balões estão fechados e não abrem.
- `screen_pressed(pos)` é chamado pelo `_input` em todo `InputEventMouseButton` (esquerdo) ou
  `InputEventScreenTouch` com `pressed`, sem consumir o evento. Com o Resultado aberto, não faz
  nada (o Resultado tem o próprio toque, 7.5).

### 7.4 Altura do tabuleiro

- **Regra de layout**: a coluna fica, de cima para baixo, `top` (Voltar, placa, moedas) ·
  `band` · `board` (`SIZE_EXPAND_FILL`) · placa do `msg_label` · mão · `evo_row`/`power_row` ·
  ações. Nada novo entra na coluna; balões ficam por cima, fora dela, e abrir ou fechar balão
  **não muda** `board.size`.
- **Grade no alto do `board` (P68)**: `board.origin()` passa a ser
  `Vector2((size.x − 6·cs) / 2, topo)`, com `topo = FRAME_PAD·cs` com arte (a moldura encosta no
  alto do `board`) e `0` sem arte. A horizontal continua centrada. Toda a sobra vertical do
  `board` (o que passa de 6,24·cs com arte, 6·cs sem) fica **embaixo** da grade, onde abre o
  balão (§7.7). `cell_size()` não muda (mesma fórmula). Com o `evo_row` escondido (§7.9), a
  altura dele vai para o `board` (`SIZE_EXPAND_FILL`) e, portanto, para essa sobra.
- **`board_rect()`** (P68) = retângulo **global** das 36 casas:
  `Rect2(board.global_position + board.origin(), Vector2(6·cs, 6·cs))`. É "o tabuleiro" para a
  regra "nenhum balão cobre o tabuleiro". A moldura de madeira (`FRAME_PAD·cs`, ~13 px) fica
  fora dele: o balão pode encostar nela (o `GAP` de §7.7 já deixa 6 px livres em volta das
  casas).
- **Nunca diminui (P68)**: em toda tela e modo, `board.cell_size()` ≥ o do P67 na mesma tela e
  `board.size.y` ≥ o do P67 (o test-writer mede no `main` do P67 e põe os números no
  comentário). Nenhum `font_size` de balão, mensagem, mão ou botão diminui.
- **Meta em 720×1280** (lógico, com arte, Progressão, mão de 2, ex. c1-05): hoje
  `board.cell_size()` ≈ 92 (grade 552 px, limitada pela altura). Saem ~66 px da placa de dica e
  80 px da placa de textos (24 da prévia + 56 do cartão); o tabuleiro precisa de ~108 a mais
  para encostar na largura. **Meta**: `board.size.y ≥ board.size.x` (limitado pela largura de
  684) e `board.cell_size() ≥ 108` (com arte: `floor(684 / 6,24)` = 109; grade ~654 px, +18 %).
  Sem arte: `cell_size() == 114`. Em 720×1600 vale o mesmo (a sobra vertical fica embaixo da
  grade desde o P68).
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
Para cada gid da mão: `select(gid)` → `card_bubble.visible`, `card_bubble_side` ∈
{`"lower"`, `"upper"`} (P68, §7.7; era `"hand"`), `card_label.text == Cards.text_of(gid)`;
`msg_label` não muda. `screen_pressed(...)` →
`card_bubble.visible == false` e `card_label.text` continua o último. `play_level(p01)` →
`card_label.text == ""`. `board.size` igual antes e depois de cada abrir/fechar.

**P53-05 · Balão do guardião fora do tabuleiro; prévia só dentro dele** (reescrito no P68)
c1-05, mão [caramelo, saci], Progressão, todos em Nível 1, 720×1280 e 720×1600. Posicionar o
Caramelo numa casa válida com y ≥ 3 (ex.: (0,4)) → `card_label` = cartão do Caramelo (não do
Saci, que virou o selecionado), `card_bubble_side == "lower"`, o retângulo global do balão não
cruza `board_rect()` nem `msg_plate.get_global_rect()`; `preview_label.text ==
"Prévia: só este guardião, sem os outros."` (alcance ligado). Posicionar o Saci numa casa
válida com y ≤ 2 → mesmo lugar (`"lower"`, fundo do balão no mesmo y). Tocar no Caramelo com o
Caramelo selecionado → gira e abre no mesmo lugar. Alcance desligado → `preview_label.text == ""` e
invisível, o balão abre só com o cartão. Casa inválida (pedra) → mensagem de erro, balão não
abre. Tirar o Saci (tocar nele com outro selecionado) → mesmo lugar, cartão do Saci (P28
linha 255).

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

### 7.7 Faixa dos balões (P68): onde `goal_popup` e `card_bubble` abrem

**Objetivo**: nenhum balão cobre casa do tabuleiro, a mão, a placa da mensagem (`msg_plate`) nem
a fileira de ações; abrir ou fechar balão não mexe no layout. Vale para os dois balões, em todo
modo (campanha, Treino, sandbox, Modo Teste, Infinito, Desafio), com e sem arte.

**Retângulos** (globais, na tela de jogo). `cells = board_rect()` (§7.4);
`msg_top = msg_plate.get_global_rect().position.y`;
`top_min = get_global_rect().position.y + Kit.MARGIN`.

| Zona | Topo da zona | Fundo da zona | Espaço |
| --- | --- | --- | --- |
| lower (1ª escolha) | `cells.end.y + GAP` | `msg_top − GAP` | `lower_space` = fundo − topo |
| upper (reserva) | `top_min` | `cells.position.y − GAP` | `upper_space` = fundo − topo |

`scripts/ui/balloon_layout.gd`: `const GAP := 6.0`; `const PAD_Y := 10.0` (margem interna de
cima e de baixo dos dois balões, com e sem arte, por cópia do stylebox no próprio balão; o
tema `CardPanel`, usado também nas Configurações, **não muda**; margem horizontal = a do tema).
Os antigos `GOAL_GAP` (6) e `BALLOON_GAP` (8) dão lugar ao `GAP`.

**Alturas**: `full_h` = altura mínima do balão com todo o conteúdo, na largura do balão;
`compact_h` = a mesma sem a linha de cima (`goal_popup`: sem `band_label`; `card_bubble`: sem
`preview_label`). Com `preview_label` já escondido (texto vazio), `compact_h = full_h`; o
`band_label` nunca é vazio.

**Ordem** — `BalloonLayout.place(full_h, compact_h, cells, msg_top, top_min) -> Dictionary`
(`{"side": String, "compact": bool, "y": float}`, `y` = topo global do balão). A primeira linha
que couber vale; empate (altura == espaço) cabe:

| Passo | Condição | side | compact | y |
| --- | --- | --- | --- | --- |
| 1 | `full_h ≤ lower_space` | lower | não | `msg_top − GAP − full_h` |
| 2 | `full_h ≤ upper_space` | upper | não | `cells.position.y − GAP − full_h` |
| 3 | `compact_h ≤ lower_space` | lower | sim | `msg_top − GAP − compact_h` |
| 4 | senão | upper | sim | `cells.position.y − GAP − compact_h` |

- Na zona lower o balão **encosta embaixo** (fundo fixo, `GAP` acima da placa da mensagem) e
  cresce para cima; na upper encosta logo acima da grade e cresce para cima (cobre o topo e a
  faixa de ícones, que não mudam durante a jogada; como o balão ignora o toque, tocar ali
  continua chegando ao Voltar ou à faixa embaixo, e o toque fecha o balão como hoje).
- O passo 4 com `compact_h > upper_space` não acontece com os textos reais (cartão e dica ≤ 2
  linhas, §5.7; o caso P68-04 confere todas as telas). Se acontecer é falha de teste; a saída
  **nunca** é cobrir o tabuleiro: `y` fica como no passo 4.
- `goal_popup_side`/`card_bubble_side` = `side` (`""` fechado); `goal_popup_compact`/
  `card_bubble_compact` = `compact` (`false` fechado). O compacto só esconde o `Label`
  (`visible = false`); o `text` não muda.
- `place` recebe as duas alturas medidas, então ligar ou desligar o compacto não muda a
  escolha (sem laço). Recalcula ao abrir cada balão e em `_place_balloons()` (já ligado às
  mudanças de retângulo de `band`, `board` e `hand_bar`; ligar também `msg_plate`).

**Prioridade quando falta altura (720×1280)**, que a ordem acima implementa:
1. O espaço do `evo_row` escondido (§7.9): a altura dele vai para o `board` e, com a grade no
   alto (§7.4), toda para a zona lower. É o primeiro espaço usado.
2. Se o balão inteiro ainda não couber embaixo (`evo_row` visível, fileira `Poder: Nv1 Nv2 Nv3`
   do Modo Teste, objetivo do Desafio em 4 linhas), ele abre inteiro **acima** da grade.
3. Só se não couber inteiro em nenhum dos dois, sai a linha redundante (compacto): a faixa de
   ícones já resume o objetivo, e a prévia continua desenhada no tabuleiro.
4. **Nunca**: diminuir `board.size`, `cell_size()` ou qualquer `font_size`; cobrir casa, mão,
   `msg_plate` ou ações; abrir balão dentro da coluna.

**Estimativas** (720×1280, com arte, medidas nas capturas "antes"; o test-writer mede no código
e põe no comentário, a regra é a tabela acima, não estes números): Progressão com o `evo_row`
escondido e Desafio, `lower_space` ≈ 120 e `upper_space` ≈ 155; cartão com prévia + 2 linhas
≈ 110 e objetivo da campanha (1 + 2 linhas) ≈ 114 → lower; objetivo do Desafio (2 + 2 linhas)
≈ 145 → upper. Com o `evo_row` visível ou no Modo Teste, `lower_space` ≈ 45 → upper. Em
720×1600, `lower_space` ≈ 360 (já com a descida da §7.7.1) → sempre lower.

**Mensagem da jogada junto com o balão**: `msg_plate` nunca é coberta (a zona lower termina
`GAP` acima dela; a upper fica acima da grade). Ao posicionar um direcional, o balão e
`<Nome> posicionado. Toque nele para girar.` (ou `posicionada … nela`) aparecem juntos e
inteiros: o retângulo da `msg_plate` não cruza o do balão e
`msg_label.get_visible_line_count() == msg_label.get_line_count()`.

**Guia da primeira partida (§12)**: o guia não esconde balão e balão não esconde o guia. Como
nenhum balão cobre casa, mão nem RESOLVER, nenhum retângulo de `guide_rects()` cruza um balão
aberto, em nenhum dos três passos. `guide_layer` continua por cima de tudo e `IGNORE`. Na
`c1-01` (mão de 1, Nível 1, `evo_row` escondido) os dois balões abrem na zona lower.

**Encolher do `goal_popup`** (§7.2): igual, do lugar onde ele estiver até o centro da faixa.

### 7.7.1 Faixa e grade mais baixas em tela alta (decisão do Marco, 2026-12-27)

Em tela lógica mais alta que a base, a faixa do objetivo e a grade descem juntas
`tall_shift = floor((altura − 1280) × 0,25)` px: **80** em 1080×2400 (720×1600 lógicos), **0** em
720×1280; menos de 8 px (a separação da coluna), não desce. O espaço fica entre o cabeçalho e a
faixa e sai só da altura do `board`; nos dois tamanhos testados as casas não diminuem. Depende só da altura da tela: balão, mensagem e linha de Poder não mexem a grade. A
grade continua no alto do `board` (§7.4) e as zonas da §7.7 saem dos retângulos reais.

### 7.8 Textos do P68 (prévia e plurais)

| Onde | Texto exato | Caracteres |
| --- | --- | --- |
| Legenda da prévia (`PREVIEW_TEXT`, `preview_label`, 18) | `Prévia: só este guardião, sem os outros.` | 40 |
| Combo, n = 0 | `Combo: nenhum golpe.` | 20 |
| Combo, n = 1 | `Combo: 1 golpe.` | 15 |
| Combo, n ≥ 2 | `Combo: <n> golpes.` | 17 (n = 2) |
| Sobreviventes, n = 0 | `Nenhum invasor de pé.` | 21 |
| Sobreviventes, n = 1 | `Sobrou 1 invasor de pé.` | 23 |
| Sobreviventes, n ≥ 2 | `Sobraram <n> invasores de pé.` | 28 (n = 12) |

- A prévia fica com o texto do pedido, sem encurtar: cabe numa linha de 18 px nos 656 px do
  balão e diz o que a prévia mostra (o guardião sozinho, sem a cadeia dos outros).
- **Uma função só** (em `game_screen.gd`, estáticas e puras):
  `count_text(n: int, zero: String, one: String, many: String) -> String` = `zero` se n ≤ 0;
  `one` se n == 1; senão `many % n`. `combo_text(n)` = `count_text(n, "Combo: nenhum golpe.",
  "Combo: 1 golpe.", "Combo: %d golpes.")`; `left_text(n)` = `count_text(n,
  "Nenhum invasor de pé.", "Sobrou 1 invasor de pé.", "Sobraram %d invasores de pé.")`.
- Usadas nos **5** lugares de hoje: painel de já jogado do Desafio (`_daily_saved_text`,
  combo), vitória da campanha/Treino/sandbox (`_fill_result`, combo), resultado do Desafio
  (sobreviventes na derrota e combo), derrota do Infinito (sobreviventes). Nenhum outro texto
  desses painéis muda.
- **0 golpes** acontece de verdade (derrota no Desafio sem nenhum dano): mostra
  `Combo: nenhum golpe.` (a linha continua, o painel não muda de altura). **0 invasores** não
  acontece numa derrota (derrota = sobrou alguém); a função responde `Nenhum invasor de pé.`
  só para ser total. n negativo = 0.
- O número continua `result["combo"]` / `entry["combo"]` e a contagem de vivos de hoje (§5.5,
  DESAFIO §3.4). O painel de derrota da campanha (§5.1) não usa `left_text`: ele tem
  `E mais 1 invasor de pé.` / `E mais K invasores de pé.`, sem mudança.
- Limite (§5.7, linha do `overlay_text`, 36): o maior caso, `Sobraram 12 invasores de pé.`,
  tem 28.

### 7.9 Linha de Evolução e Poder (`evo_row`) só com guardião evoluído (P68)

- `shows_evo_row(testing: bool, daily: bool, guardians: Dictionary, hand: Array) -> bool`
  (estática, pura) = `not testing` **e** `not daily` **e** algum `gid` de `hand` com
  `int(guardians.get(gid, {}).get("level", 1)) > 1`. A tela usa
  `evo_row.visible = shows_evo_row(_testing(), _daily_any(), app.profile.guardians,
  level["hand"])` em `_apply_mode_ui()` (chamada ao abrir cada fase, como hoje).
- Guardião bloqueado ou pago não comprado não sobe de Nível, então fica em 1 e não conta.
  "Nível > 1" segue o pedido do Marco, mesmo que o Poder só suba no Nível 10: quem evoluiu
  passa a ver o botão desde o primeiro Nível comprado.
- **Escondido**: some a linha inteira (`evo_btn`, `hand_power_label`, `power_warn_label`); a
  altura dela vai para o `board` (§7.4). `hand_power_label.text` e `power_warn_label.text`
  continuam calculados em `_refresh()` (o aviso dá `""`, porque todo Poder é 1);
  `app.profile.evolution` não muda.
- **Visível** (algum em Nível > 1): tudo como no P67, inclusive o aviso de Poder do P36 (§5.6:
  condição, texto `Com evoluído: vale no máximo ★.`, lugar e altura fixa).
- Modo Teste: `evo_row` escondido e `power_row` visível, como hoje. Desafio: os dois
  escondidos, como hoje. Infinito: mesma regra da campanha.
- **Provisório**: o P43b (M1) troca esse botão pela `Ajuda: Poder 2` e reescreve esta seção.
  Nada do M1 entra aqui.

### 7.10 Opções de desenvolvimento e botão Sair (P68)

- **Uma função**: `main.gd` `dev_options_visible() -> bool` =
  `not (feature_check.call("teste_humano") or feature_check.call("lancamento"))` (o mesmo
  `feature_check` injetável que `can_quit()` usa). É o **único** lugar que lê essas duas tags
  para isso. No editor e em build sem essas tags: `true`.
- Na tela Configurações, `visible = app.dev_options_visible()` em: cartão `Modo de jogo`
  inteiro; botão `Arte: ligada`/`Arte: desligada` e a nota `Desligada: tabuleiro em formas e
  letras.` (o cartão `Visual` fica, com `Mostrar alcance`); cartão `Modo debug` inteiro.
  Conferido em `setup` e em `refresh()`.
- Continuam visíveis em todo build: `Velocidade padrão da resolução`, `Visual` (alcance), `Som`,
  `Ritmo` e **`Dados do teste`** (registrar, exportar, apagar), inclusive com `teste_humano`.
  **P71:** na versão da loja (`lancamento` sem `teste_humano`) o cartão `Dados do teste` também some
  (`telemetry_visible()`) e nada é registrado.
- **Não força valor**: com as opções escondidas valem os valores salvos. Aparelho novo = os
  padrões de hoje (`Progressão`, `Arte: ligada`, `Debug: desligado`), então a placa
  `Modo: Progressão · debug` e o capítulo `Sandbox` não aparecem (já é assim com o Debug
  desligado; o teste só confirma; o Sandbox não muda de nome).
- **Sair** (tela inicial, §9.2): `can_quit()` = `not (ios or web or android)`; escondido no
  Android (o Voltar do sistema já sai), visível no PC como hoje.
- **Voltar do sistema** (revisão de 2026-12-27): `application/config/quit_on_go_back=false`; o
  Voltar só faz `go_back()` (uma tela por vez). Na tela inicial: fecha o painel de energia; sem
  painel, no Android, sai do jogo.

### 7.11 Tela de vitória: `Próxima fase` em linha própria (P68)

| Painel | Linha 1 | Linha 2 | Linha 3 |
| --- | --- | --- | --- |
| Vitória com próxima (campanha, Treino, sandbox, Infinito) | `overlay_next` sozinho | `retry_btn` e `list_btn` lado a lado, mesma largura | — |
| Vitória sem próxima (última fase aberta, Infinito sem a próxima) | — (`overlay_next` escondido) | `retry_btn` (`PRIMARY`, como hoje) e `list_btn` | — |
| Derrota da campanha, Treino, sandbox | `retry_btn` (`PRIMARY`) e `steps_btn`, como §5.1 | `list_btn` | — |
| Derrota do Infinito; Desafio (`daily_row`) | como hoje | como hoje | — |

- `overlay_next`: `Kit.PRIMARY` (como hoje), fonte **34** (era 26), `custom_minimum_size.y` =
  **100**, largura da linha inteira do painel. `retry_btn` e `list_btn`: fonte 26 e altura
  natural de hoje (nenhum texto diminui; "menores" é em relação ao principal).
- Textos iguais: `Próxima fase`, `Tentar de novo`, `Trilha`/`Lista de fases`; no Infinito
  `Próxima`, `Jogar de novo`, `Voltar`.
- Critérios (720×1280 e 720×1600, com e sem arte): `overlay_next.size.y > retry_btn.size.y` e
  `> list_btn.size.y`; `overlay_next.size.x >` cada um deles; nenhum outro botão visível do
  painel tem faixa vertical que cruze a do `overlay_next` (linha própria); `retry_btn` e
  `list_btn` com o mesmo `global_position.y`, abaixo de `overlay_next.get_global_rect().end.y`;
  sem corte: todo botão visível com `size` ≥ `get_combined_minimum_size()`, texto em 1 linha, e
  o painel inteiro dentro da tela.
- O Resultado animado (§7.5) não muda: o toque durante a animação continua engolido pelo
  `result_fx` (P53-10 vale com o botão no lugar novo).
- Fora desta seção, só conferência (tarefas 4, 9 e 10 do P68): flutuantes dourados sobre casa
  dourada, partículas das estrelas em 1080×2400 e "véu bege"/estrela cinza. Corrigir só se a
  captura confirmar; a cor do flutuante continua a do guardião (P50) e a duração não muda.

### 7.12 Casos de teste (P68)

Telas em 720×1280 e 720×1600, com arte, Progressão, todos os guardiões em Nível 1, salvo quando
dito. "Não cruza" = `Rect2.intersects()` falso entre os retângulos globais. Referência dos
números "iguais": o `main` do P67.

**P68-01 · Plurais (puro)**: `combo_text(0) == "Combo: nenhum golpe."`, `(1) == "Combo: 1
golpe."`, `(2) == "Combo: 2 golpes."`, `(-1) == combo_text(0)`; `left_text(0) == "Nenhum invasor
de pé."`, `(1) == "Sobrou 1 invasor de pé."`, `(2) == "Sobraram 2 invasores de pé."`. Em
`scripts/`: nenhum texto de interface com plural entre parênteses `(es)`; o literal `Combo: %d golpes.` aparece uma vez só (dentro
de `combo_text`). Mesma entrada = mesma saída.

**P68-02 · Plurais na tela**: Desafio perdido sem nenhum dano → `overlay_text` contém
`Combo: nenhum golpe.`; o painel de já jogado também. Infinito perdido com 1 vivo →
`Sobrou 1 invasor de pé.`; com 2 → `Sobraram 2 invasores de pé.` (o `test_infinito` linha 893
passa a esperar `left_text(vivos)`, sem afrouxar). Vitória da campanha → contém
`combo_text(int(result["combo"]))`.

**P68-03 · Prévia**: `PREVIEW_TEXT == "Prévia: só este guardião, sem os outros."` (40); com o
balão aberto e alcance ligado, `preview_label` em 1 linha, visível inteira. A legenda antiga
(a que o P68, tarefa 3, em `docs/PROMPTS.md`, manda trocar) não aparece em `scripts/`.

**P68-04 · Nenhum balão cobre o tabuleiro** (matriz): telas `c1-01`, `c1-03`, `c1-16`,
`c2-18`, `c2-20`, `c3-19`, Desafio do Dia e Infinito fase 1, nos dois tamanhos. (a) Ao abrir:
`goal_popup.visible`, retângulo não cruza `board_rect()`. (b) `select(gid)` para cada gid da mão:
`card_bubble` não cruza `board_rect()`. (c) Posicionar, um a um, o exemplo de
`Rules.solve(level, 1)` (tirar e repor também): depois de cada toque, idem. Em todos:
`side == BalloonLayout.place(...)["side"]` com as alturas medidas.

**P68-05 · Ordem da faixa (puro)**: `cells = Rect2(18, 181, 654, 654)`, `msg_top = 972`,
`top_min = 18` (lower 841→966 = 125; upper 18→175 = 157):
`place(110, 80, …)` → lower, não compacto, y 856; `place(125, 90, …)` → lower, y 841 (empate
cabe); `place(145, 114, …)` → upper, y 30; `place(160, 114, …)` → lower, compacto, y 852;
`place(160, 130, …)` → upper, compacto, y 45. Com `msg_top = 897` (lower = 50):
`place(110, 80, …)` → upper, y 65. Mesma entrada = mesma saída.

**P68-06 · Balão e mensagem de girar juntos**: `c1-01`, perfil novo (guia ligado), 720×1280:
`tap_cell((1,0))` → `msg_label.text == "Caramelo posicionado. Toque nele para girar."`,
`card_bubble.visible`, o balão não cruza `msg_plate` nem `board_rect()`,
`msg_label.get_visible_line_count() == msg_label.get_line_count()`, e nenhum dos 2 retângulos
de `guide_rects()` cruza o balão. Nos passos (a) e (b) do guia, idem com `goal_popup` e
`card_bubble`. `c1-03`: posicionar o Caramelo → mesma checagem; posicionar a Iara →
`Iara posicionada.` e o balão não cruza `msg_plate`.

**P68-07 · Reserva acima da grade**: `c1-05` com o Caramelo desbloqueado em Nível 2 (`evo_row`
visível), 720×1280: `select("caramelo")` → `card_bubble_side` igual ao `place(...)` medido; se
`"upper"`, o fundo do balão ≤ `board_rect().position.y − GAP`. Em 720×1600 → `"lower"`. Modo
Teste (fileira de Nv) e objetivo do Desafio: mesma conferência. Em todos, o balão não cruza
`board_rect()`, `msg_plate`, `hand_bar` nem a fileira de ações.

**P68-08 · `evo_row`**: puro: `shows_evo_row(false, false, {caramelo: {level: 1}}, [caramelo])`
falso; com `level: 2` verdadeiro; com `testing = true` ou `daily = true` falso; gid fora de
`guardians` não conta. Tela: `c1-05` todos em Nível 1 → `evo_row.visible == false`,
`hand_power_label.text == "Poder: Caramelo 1 · Saci 1"`, `power_warn_label.text == ""`.
Caramelo Nível 2 → visível, textos iguais aos do P67. P36-14 (Nível 10, evolução ligada,
Caramelo posicionado) → `Com evoluído: vale no máximo ★.` como antes. Infinito: mesma regra.
Modo Teste: `evo_row` escondido e `power_row` visível. Desafio: os dois escondidos.

**P68-09 · Tabuleiro não diminui**: em cada tela da P68-04, no Modo Teste e com Nível 2:
`board.cell_size()` ≥ o do P67 e `board.size.y + tall_shift` (§7.7.1) ≥ o do P67 na mesma tela; `board.size.y ≥ board.size.x`;
`board_rect().position.y == board.global_position.y + FRAME_PAD·cs` com arte (`+ 0` sem arte);
centro x de `board_rect()` = centro x do `board` (±0,5). `board.size` igual antes e depois de
abrir e fechar cada balão.

**P68-10 · Mão, mensagem e ações nunca cobertas**: em todos os casos da P68-04 e P68-07, cada
balão aberto não cruza `hand_bar`, `msg_plate`, `clear_btn`, `hint_btn` (quando visível) nem
`resolve_btn`.

**P68-11 · Opções de desenvolvimento**: `feature_check` falso com `{}` (editor): cartões
`Modo de jogo` e `Modo debug`, `art_btn` e a nota dele visíveis. Com `{"teste_humano"}`, com
`{"lancamento"}` e com as duas: os quatro escondidos; `Dados do teste` com `export_btn`
visível, `Mostrar alcance` e `Velocidade padrão da resolução` visíveis. A string
`teste_humano` só aparece em `main.gd` em `scripts/`. Padrões: `Settings.new()` com `debug`
falso e `arte` verdadeiro; perfil novo em Progressão; tela inicial com `mode_plate`
escondida e `app.chapter_count() == app.game_chapter_count()` (sem Sandbox).

**P68-12 · Sair**: `{"android"}` → `quit_btn.visible == false`; `{}` e `{"windows"}` → `true`;
`{"ios"}` e `{"web"}` → `false` (como hoje).

**P68-13 · Vitória**: P53-09 (`c1-05`, 1ª vitória 3★), depois de `skip_result_anim()`, nos dois
tamanhos: critérios da §7.11. Última fase aberta (sem próxima): `overlay_next` escondido,
`retry_btn` `PRIMARY` na mesma linha do `list_btn`. Derrota do P36-01: textos e botões da §5.1
iguais. Infinito, 1ª vitória: `Próxima` em linha própria, `Jogar de novo` e `Voltar` embaixo.
Desafio: `daily_row` igual. P53-10 passa com o botão no lugar novo.

**P68-14 · Nada muda fora da interface**: `Rules.resolve` e `Rules.solve` das 70 fases, goldens e
hash de `determinism` iguais aos do P67; perfil (`to_dict()`) igual depois de abrir e fechar
balões; Modo Teste com o mesmo fluxo; `test_clareza` continua achando só as linhas de cartão
da §2 (nenhuma linha nova começa com pipe + espaço + crase).

## 8. Galeria de Guardiões (P48)

Só interface. **Nenhuma regra muda**: `docs/RULES.md`, `scripts/rules*.gd`, goldens, hash de
`determinism`, fases, `Profile.evolve`/`raise_star`/`buy_guardian` e a `Economy` ficam
intocados. A tela Guardiões (PROGRESSAO §12, §15.6, §22.7) troca a lista de linhas por uma
**grade de miniaturas** e uma **página da carta grande**; os dados, botões e mensagens são os
de hoje, só mudam de lugar. Única mudança de comportamento visível: o guardião bloqueado perde o
botão desativado `Bloqueado` (vira uma linha de texto, 8.3). Escrito em 2026-12-16, conferido
contra `scripts/guardians_screen.gd`, `scripts/ui/guardian_card*.gd` (P47) e `main.gd`.

**Componentes que já existem (nada novo de arte)**: carta do P47
(`scenes/ui/guardian_card.tscn` + `guardian_card.gd`: `miniature`, `set_card`, `category()`,
`layer()`, `layer_source()`, `follow_pointer`, `tilt`); `guardian_card_data.gd`
(`from_profile`, `entry_of`, `resolve_layers`); `Kit` (`frame`, `header`, `button`, `label`,
`coins_box`, `image("ui_cadeado")`, `texture("icone_fragmento")`, `art_on`, `TOUCH`, `MARGIN`,
`PRIMARY`, `WARN`); `ArtCatalog` (por dentro do `Kit`); `Cards.text_of`; `Econ.visible_guardians`
(que já lê `LevelLoader.is_launch()`), `is_paid`, `card_tier`, `tier_name`, `star_cost`,
`level_cost`, `PRICE_LABELS`; `Sfx` (autoload, som `estrela`); `CPUParticles2D` e `ColorRect`
do Godot. Nenhum texto desta seção fala de dinheiro além do que o §15.6 já mostra no Debug.
Nenhuma linha desta seção começa com pipe + espaço + crase (o `test_clareza` lê só as 13 da §2).

### 8.1 Contratos (nomes fixos; código em inglês)

- `scripts/ui/card_ceremony.gd` (**novo**, `extends RefCounted`, só `static`, puro, sem `Time`
  nem `randi`): constantes de 8.4, `should_play(before_stars: int, after_stars: int) -> bool`,
  `total() -> float`, `flip_scale(t: float) -> float`, `swapped(t: float) -> bool`,
  `flash_alpha(t: float) -> float`, `burst_on(t: float) -> bool`.
- `scripts/guardians_screen.gd` (alterado). Continuam com o mesmo nome e comportamento:
  `closed`, `setup(...)`, `refresh()`, `evolve(gid)`, `raise_star(gid)`, `buy(gid)`,
  `coins_label`, `test_label`, `msg_label`, `SILHOUETTE`. Saem: `list_box` e `_row`. Novos:
  - Grade: `GRID_COLUMNS := 3`, `TILE_SIZE := Vector2(220, 318)`, `grid: GridContainer`,
    `tiles: Dictionary` (gid → `Button`), `grid_ids() -> Array`,
    `tile_state(gid) -> String` (`"aberto"`, `"bloqueado"`, `"pago"`; `""` fora da grade).
  - Carta grande: `card_view: Control`, `card_gid: String` (`""` fechada), `big_card: Control`
    (a carta P47; `null` sem arte), `card_title: Label`, `card_coins_label: Label`,
    `card_text: Label`, `card_info: VBoxContainer`, `card_actions: HBoxContainer`,
    `card_status: Label`, `card_msg: Label`, `open_card(gid)`, `close_card()`,
    `handle_back() -> bool`.
  - Cerimônia: `ceremony_fx: Control`, `ceremony_running: bool`, `ceremony_t: float`,
    `ceremony_from: int`, `ceremony_to: int` (categorias 0–4), `advance_ceremony(dt: float)`,
    `skip_ceremony()`.
- `scripts/main.gd`: `go_back()` no caso `"guardians"` chama primeiro
  `guardians_screen.handle_back()`; se devolver `true`, para aí (não vai à Início).

### 8.2 Grade de miniaturas

- **Ordem**: `grid_ids()` = `Econ.visible_guardians()`, na ordem fixa da PROGRESSAO §5.4. Fora
  do lançamento, os 12; no lançamento (`LevelLoader.is_launch()`), os 9 sem Mula, Lobisomem e
  Mãe-de-Ouro (§18.2). O ET nunca aparece (não está em `GUARDIAN_ORDER`). Os filhos de `grid`
  seguem a mesma ordem; `tiles` tem só esses gids.
- **Colunas**: `grid.columns = 3` em 720×1280 **e** em 1080×2400. Motivo: com `stretch
  canvas_items` + `aspect expand` a largura lógica é sempre 720 (5.7); a área útil é
  720 − 2·`Kit.MARGIN` = 684; 3 × 220 + 2 × 12 (`h_separation`) = 684. `v_separation` 12.
- **Rolagem**: a grade fica num `ScrollContainer` (rolagem horizontal desligada), abaixo do
  cabeçalho `Guardiões` (Voltar, título, moedas), de `test_label` e de `msg_label` (como hoje).
  12 miniaturas = 4 fileiras (4 × 318 + 3 × 12 = 1.308 px): rola em 720×1280 (sobra ≈ 1.100),
  cabe inteira em 720×1600 (sobra ≈ 1.420). No lançamento, 3 fileiras (978 px): cabe nas duas.
- **Miniatura** (`tiles[gid]`): `Kit.button("", open_card.bind(gid), 0, 220)` com
  `flat = true`, `custom_minimum_size = TILE_SIZE` (alvo de toque 220×318, bem acima de
  `Kit.TOUCH` = 72), `focus_mode = NONE`. Filhos (todos `mouse_filter = IGNORE`, para o toque
  ser do botão), com estes nomes:
  - `Miniatura`: com arte, a carta P47 com `miniature = true` **antes** de
    `set_card(Data.from_profile(profile, gid))` (categoria = estrelas − 1, parada, sem shader e
    sem partículas) e `custom_minimum_size = Vector2(200, 270)` **depois** do `set_card`. Sem
    arte (`Kit.art_on()` falso): o quadrado com a letra de hoje (`_plain_portrait`).
  - `Nome`: `Guardians.GUARDIANS[gid]["name"]`, 22, `CardTitle`, uma linha, `font_color` = `TEXT_LIGHT` (forçado na tela: o estilo é pensado para a face da carta, ilegível sobre o fundo escuro).
  - `Etiqueta` (só no estado pago): `Emprestado`, 20, `CardNote`, `font_color` = `TEXT_SOFT` (forçado, mesmo motivo).
  - `Cadeado` (só no estado bloqueado): `Kit.image("ui_cadeado", Vector2(56, 56))`, centro no
    ponto (0,5; 0,4) do retângulo da `Miniatura` (invisível sem arte, como todo `Kit.image`).

| Estado | Condição (perfil) | Miniatura | Por cima | Embaixo |
| --- | --- | --- | --- | --- |
| aberto | `unlocked` | carta da categoria atual | — | Nome |
| bloqueado | não `unlocked` e não `is_paid` | carta com a camada `Personagem` em `modulate = SILHOUETTE`; sem arte, o quadrado em `modulate` (0,45; 0,45; 0,45) | Cadeado | Nome |
| pago | não `unlocked` e `is_paid` (Curupira) | carta normal (é a prévia, sem silhueta) | — | Nome + Etiqueta |

- A miniatura não tem texto de preço nem botão próprio: `Comprar` fica na carta grande (8.3).
- Tocar qualquer miniatura (inclusive bloqueada e no modo Teste) abre a carta grande dela.
- `refresh()` refaz a grade inteira (moedas, estados, categorias) e, se `card_view` estiver
  aberta, preenche de novo a página da carta **sem fechá-la** (8.3).

### 8.3 Carta grande (`card_view`)

- **Página por cima da grade**: `card_view` é filho da tela Guardiões, montado com
  `Kit.frame(card_view, 12)` (fundo opaco, mesmo das outras telas) e `visible = false`. De cima
  para baixo:
  1. `Kit.header(col, <Nome>, close_card, chip)`: o `Voltar` do cabeçalho **fecha a carta**;
     `card_title` = o título; o chip é `Kit.coins_box(24)` com `card_coins_label` (mesmo texto
     de `coins_label`: `<N>` com arte, `Moedas: <N>` sem arte).
  2. `big_card`: a carta P47 **grande** (`miniature = false`), `set_card(Data.from_profile(
     profile, gid))`, `size_flags_vertical = EXPAND_FILL`, `mouse_filter = STOP` (tocar na
     carta não fecha nada; ela inclina como no P47). Bloqueado: depois de cada `set_card`,
     `big_card.layer("Personagem").modulate = SILHOUETTE` (se a camada existir) e um
     `Kit.image("ui_cadeado", Vector2(96, 96))` no ponto (0,5; 0,4) do retângulo da carta. Sem
     arte: `big_card = null` e nada no lugar (a página fica só com os textos e botões).
  3. `card_info` (`VBoxContainer`, separação 6), nesta ordem, os textos de hoje da linha:
     `card_text` = `Cards.text_of(gid)` (a habilidade em uma frase; 22, `CardText`, quebra
     ligada, até 2 linhas; vazio → `visible = false`); a linha de dados (`_stats_text`, §12/§15.6:
     `Nv 1 · Poder 1 · Fragmentos 4/10`); a categoria (`<S>★ <Categoria>`, §6); só no pago, a
     linha de empréstimo (`_lent_text`, §15.6). Cor forçada na tela, pelo mesmo motivo da
     miniatura: `card_text` = `TEXT_LIGHT`; linha de dados, categoria e empréstimo = `TEXT_SOFT`
     (`scripts/guardians_screen.gd:22-23`). Os estilos `CardText`/`CardNote` ficam só para a face.
  4. `card_actions` (`HBoxContainer` centrado, separação 12): os botões de hoje, lado a lado,
     cada um `custom_minimum_size` (300, 80), fonte 24; ativo = `Kit.PRIMARY`:

| Estado | 1º botão | 2º botão | `card_status` |
| --- | --- | --- | --- |
| dono, Nv < 30, ★ < 5 | Evoluir (C), C = `level_cost(Nv)` | Subir estrela (C), C = `star_cost(★)` | invisível |
| dono, Nv 30 | Máximo (desativado) | como acima | invisível |
| dono, 5★ | Evoluir (C) ou Máximo | Ultimate (desativado) | invisível |
| pago, provedor disponível | Comprar (ativo só na Progressão) | — | invisível |
| pago, sem provedor | Emprestado (desativado) | — | invisível |
| bloqueado | — | — | `Bloqueado` (22, `SoftLabel`), visível |

**Bloqueado não tem nenhum `Button` em `card_actions`** (antes era o botão desativado
`Bloqueado`). No modo Teste, todo botão que existe fica **desativado com o mesmo texto**.

  5. `card_msg` (24, `MsgLabel`, quebra ligada, altura mínima 64 = 2 linhas): toda mensagem vai
     para `card_msg` **e** para `msg_label`, com o mesmo texto e a mesma variação (`Kit.WARN` no
     erro). Ao abrir uma carta, `card_msg.text = ""`.
- **Botões**: chamam as funções de hoje da tela, sem mudança: `evolve(gid)` (→
  `Profile.evolve`, mensagem do §6, `save.call()` se deu certo), `raise_star(gid)` (→
  `Profile.raise_star`, mensagem do §22.3/§6, salva se deu certo), `buy(gid)` (→
  `provider.purchase` → `Profile.buy_guardian`, §15.6, salva se deu certo). No modo Teste as
  três voltam logo no começo (nada chama o `Profile` nem o provedor, nada gasta, nada salva).
  Depois de qualquer sucesso: `refresh()` (grade e página); a carta grande recebe os dados novos
  (`set_card`) na hora, **salvo** quando a cerimônia começa (8.4).
- **Abrir** (`open_card(gid)`): só se `gid` está em `grid_ids()` (senão não faz nada; no
  lançamento `open_card("mula")` não abre). `card_gid = gid`, preenche tudo, `_scroll.visible =
  false` (a rolagem da grade some), `card_view.visible = true`. Motivo: a face da miniatura usa
  `z_index = 1` (`scripts/ui/guardian_card.gd:304`) e desenharia por cima da página mesmo com
  fundo opaco. Abrir outra com uma aberta troca o conteúdo (uma página só).
- **Fechar** (`close_card()`): `Voltar` do cabeçalho da página, botão Voltar do Android / Esc
  (`handle_back()`), sair da tela (`closed`) e `setup` (reabrir a tela). Com a cerimônia
  rodando, aplica antes o estado final **sem** tocar o som que faltava. `card_gid = ""`,
  `card_view.visible = false`, `_scroll.visible = true` (a grade volta). `handle_back()` =
  `true` se havia carta aberta (e fechou), `false` se não havia (aí o `main` volta à Início, como hoje).
- O cabeçalho da grade (`Voltar`, título, moedas) fica coberto pela página enquanto ela está
  aberta. Não há "tocar fora para fechar": a página ocupa a tela.

### 8.4 Cerimônia de categoria

**Quando**: só depois de `raise_star` dar certo, com a carta grande daquele guardião aberta,
com arte (`big_card != null`) e `CardCeremony.should_play(antes, depois)` verdadeiro, onde
`should_play(a, b) = Econ.card_tier(a) != Econ.card_tier(b)`. **Nunca** em `Evoluir` (o Nível
não muda a categoria), em `Comprar` (`buy_guardian` não mexe em estrelas), em erro
(`Faltam N fragmentos.`, `Já é Ultimate.`), no modo Teste (nada sobe) nem sem arte (só a
mensagem). Observação: hoje a categoria **é** a estrela (PROGRESSAO §22.1: 1★ Bronze … 5★
Ultimate), então toda estrela subida muda a categoria e tem cerimônia; a condição é escrita pela
categoria para continuar certa se um dia houver estrela dentro da mesma categoria.

**Linha do tempo** (segundos, t = 0 no toque que subiu a estrela; constantes em
`card_ceremony.gd`):

```gdscript
const FLIP_OUT := 0.35      # a carta fecha (escala x 1 → 0), ainda na categoria antiga
const FLIP_IN := 0.35       # abre (0 → 1) já na nova: a moldura troca na virada
const FLASH_AT := 0.70      # clarão começa
const FLASH_RISE := 0.10
const FLASH_FALL := 0.40
const FLASH_ALPHA := 0.85
const BURST_AT := 0.70      # partículas: um estouro
const BURST_LIFE := 1.0
const BURST_AMOUNT := 24
const HOLD_END := 2.30      # fim da pose parada = total
const CEREMONY_MAX := 2.5
```

- `total()` = `HOLD_END` = 2,30 ≤ 2,5.
- `flip_scale(t)`: t < 0 → 1; 0 ≤ t < 0,35 → `cos(t / 0,35 · π/2)`; 0,35 ≤ t < 0,70 →
  `sin((t − 0,35) / 0,35 · π/2)`; t ≥ 0,70 → 1. No nó: `big_card.pivot_offset = size / 2`,
  `big_card.scale.x = maxf(flip_scale(t), 0.01)` (**a carta vira**).
- `swapped(t)` = `t ≥ FLIP_OUT`. Na primeira vez que fica verdadeiro: `big_card.set_card(dados
  depois)` (**a moldura troca**: metal, ornamentos, luz e, na Ultimate, a `pose_ultimate`) e
  toca `Sfx.play("estrela")` uma vez (som que já existe; sem som novo).
- `flash_alpha(t)`: 0 antes de 0,70; sobe linear até 0,85 em 0,80; desce linear até 0 em 1,20;
  0 depois. No nó: um `ColorRect` (1,0; 0,97; 0,85) do tamanho do `big_card`, por cima dele,
  com `color.a = flash_alpha(t)` (**clarão**).
- `burst_on(t)` = `0,70 ≤ t < 1,70`. Em 0,70: um `CPUParticles2D` (`one_shot`,
  `explosiveness = 1`, `amount = BURST_AMOUNT`, `lifetime = BURST_LIFE`, textura
  `Kit.texture("icone_fragmento")`, saindo do centro da carta para todos os lados, com
  gravidade para baixo, cor = metal da categoria nova da `guardian_card_styles.gd`; na Ultimate,
  (0,82; 0,55; 1,0) como o `card_preview`) (**partículas**: os fragmentos gastos viram brilho).
  Removido em 1,70 ou no pular.
- **Pose parada**: do início ao fim, `big_card.follow_pointer = false` e `big_card.tilt =
  Vector2.ZERO` (de novo depois do `set_card` da virada); a carta não balança e o personagem
  fica parado na pose da categoria nova. De 1,20 a 2,30 nada mais anima por cima (só os efeitos
  próprios da categoria do P47). No fim: `follow_pointer = true`.
- **Estado antes**: os dados de antes (`Data.from_profile` tirado **antes** de chamar
  `raise_star`) ficam na carta até a virada; textos, botões, `card_msg` (`Saci agora é Prata
  (2★)!`), grade e arquivo salvo já estão no estado novo desde o toque.
- `ceremony_from` / `ceremony_to` = `big_card.category()` antes / depois (estrelas − 1).
- **Relógio**: sem nó `Tween` (como P37 §14 e 7.5): `_process(delta)` chama
  `advance_ceremony(delta)` quando `ceremony_running`; soma em `ceremony_t` e desenha tudo pela
  linha do tempo; com `ceremony_t ≥ total()`, chama `skip_ceremony()`. Velocidade fixa 1× (o
  1×/2× é da resolução); não mexe em `Engine.time_scale`.
- **Pular**: `ceremony_fx` é um `Control` do tamanho de `card_view`, por cima de tudo, com
  `mouse_filter = STOP` enquanto roda e `IGNORE` depois. Qualquer toque nele (botão esquerdo ou
  toque de tela, `pressed`) é **engolido** (nenhum botão da página recebe) e chama
  `skip_ceremony()`: escala 1, `set_card(depois)` se ainda não virou, clarão 0, partículas
  removidas, `follow_pointer = true`, `ceremony_running = false`, `ceremony_fx.mouse_filter =
  IGNORE`. Se o `estrela` ainda não tinha tocado, toca agora (total sempre 1). Os botões voltam
  a funcionar a partir do toque seguinte.
- **Voltar / sair** no meio: estado final sem o som que faltava, e a carta fecha (8.3).
- **Reduzir movimento**: o projeto **não tem** esse ajuste (`settings.gd`: velocidade, alcance,
  debug, arrastar, tremor, volumes, mudo, arte, telemetria, vibrar) e o P48 não cria. `tremor`
  é o tremor da tela no tabuleiro e não vale aqui. Quem desliga a `arte` não vê carta nem
  cerimônia. Se um ajuste de movimento entrar no futuro, a cerimônia passa direto ao estado
  final (como o pular), sem mudar o resto desta seção.

### 8.5 Mão do tabuleiro continua compacta

A carta P47 (grande ou miniatura) **só** aparece na tela Guardiões (e no `card_preview` de
desenvolvimento). A tela de jogo não muda: mão com as fichas de hoje, balão do guardião de texto
(7.3), `Cards.text_of` no `card_label`. `game_screen.gd` e `board.gd` não citam
`guardian_card`. Nada do P48 muda o tamanho do tabuleiro (7.4 continua valendo).

### 8.6 Textos (lista final, todos já existem)

Nenhum texto novo. A tela usa, sem mudar palavra:

| Onde | Texto | Origem |
| --- | --- | --- |
| Cabeçalho da grade | Guardiões · Voltar · moedas | §12 |
| Linha do Teste | Modo Teste: evoluir só na Progressão. | §12 |
| Miniatura | nome do guardião; Emprestado (pago) | guardians.gd; §15.6 |
| Cabeçalho da carta | nome do guardião · Voltar · moedas | guardians.gd; Kit |
| Habilidade | a frase da §2 | Cards.text_of |
| Dados | Nv N · Poder P · Fragmentos F (ou F/10) | §12, §15.6 |
| Categoria | S★ Categoria | §6 |
| Empréstimo | Emprestado nas fases · R$ 4,90 (compra de teste) / Emprestado nas fases | §15.6 |
| Botões | Evoluir (C) · Máximo · Subir estrela (C) · Ultimate · Comprar · Emprestado | §12, §15.6, §6 |
| Bloqueado | Bloqueado (agora linha de texto, não botão) | §12 |
| Mensagens | as do §6 (evoluir), §15.4/§15.6 (comprar), §22.3 e §6 desta CARTOES (estrela) | — |
| Face da carta | nome, nível, PODER, ALCANCE, FRAGMENTOS, categoria | P47 |

Maior título de página: `Mula sem Cabeça` (15) na placa de 336 px, uma linha. Maior mensagem:
`O Curupira está emprestado: só sobe de estrela quando for seu.` (62, até 2 linhas no
`card_msg`). Conferir em 720×1280 e 720×1600 como na 5.7.

### 8.7 Tamanhos (720×1280 e 720×1600)

- Miniatura 220×318; botões da página ≥ 300×80; `Voltar` 164×72 (Kit). Todo alvo ≥ 72 px.
- `big_card.size.y ≥ 560` em 720×1280 (sobra ≈ 800 depois de cabeçalho, textos, botões e
  mensagem) e **maior** em 720×1600 (limitado pela largura de 684). O `card_info`, os botões e o
  `card_msg` ficam inteiros dentro da tela nas duas; `card_text` ≤ 2 linhas para os 12 cartões da galeria.
- O ornamento épico da Ultimate pode passar da borda da carta (`BLEED` do P47); por isso
  `card_info` e os botões vêm **depois** do `big_card` na árvore (desenham por cima).

### 8.8 Testes existentes reescritos (sem apagar caso, sem afrouxar; registrar em DECISOES)

Só muda **como chegar** ao nó: `_row(app, nome)` passa a ser `open_card(gid)` e ler
`card_title` + `card_info` + `card_actions` + `card_status`; os textos esperados não mudam.
- `tests/test_guardiao_pago.gd`: `_row`, `_row_button`, `_check_button` (o 1º botão de
  `card_actions`); `_check_no_money` continua varrendo a tela inteira (grade + página).
- `tests/test_estrelas.gd`: `_row`, `_buttons`. **Única expectativa que muda**: Iara bloqueada
  `["Bloqueado"]` → botões `[]` e `card_status.text == "Bloqueado"` visível.
- `tests/test_clareza.gd`: `test_tela_guardioes_mostra_o_cartao_de_cada_um` (para cada gid,
  `open_card(gid)` e `card_text.text == Cards.text_of(gid)`); `_body_screens` (nomes pelos
  `Nome` das miniaturas; os 3 escondidos fora de `tiles` e `open_card` sem efeito).
- `tests/test_p29_ajustes.gd::test_tela_guardioes_mostra_os_retratos_aprovados`: com arte, a
  `Miniatura` de cada gid tem `layer_source("Personagem")` igual à `pose_carta` resolvida do P47
  (`resolve_layers(gid, entry_of(gid))["pose_carta"]`, que cai no mesmo `_base_v3.png` quando o
  guardião não tem pose própria). `test_arte_desligada_nao_mostra_retrato` não muda.
- `tools/playtest.gd`: rola `grid` no lugar de `list_box`; capturas `guardioes_grade` e
  `guardioes_carta` (Caramelo aberto) nos dois tamanhos.
- Não mudam: `test_navegacao`, `test_salvar_carregar` (chama `evolve` direto),
  `test_interface_arte` (miniaturas são `Button` planos com o estilo do tema, ≥ 72 px),
  `test_energia`.

### 8.9 Casos de teste (P48, ≥ 10)

Notação: `G[gid] = (dono?, ★, fragmentos, Nv)`; perfil novo = só o Caramelo dono. Telas em
720×1280 e 720×1600, Progressão e arte ligada, salvo quando dito. `launch_override` volta para
−1 no fim de cada caso que o muda.

**P48-01 · Grade na ordem fixa**
Perfil novo, `launch_override = 0`, abrir Guardiões. `grid_ids()` == `["caramelo", "saci",
"iara", "curupira", "batatao", "boitata", "cobra", "boto", "galafuz", "mula", "lobisomem",
"mae_de_ouro"]`; os filhos de `grid` na mesma ordem; `grid.columns == 3` nos dois tamanhos;
cada `tiles[gid]` com `size` ≥ (220, 318) e o `Nome` certo; nenhum `et_varginha`.

**P48-02 · Lançamento esconde os 3 do Interior**
`launch_override = 1`. `grid_ids()` == os 9 sem `mula`, `lobisomem`, `mae_de_ouro`, na ordem
fixa; nenhum `Label` da tela com `Mula sem Cabeça`, `Lobisomem`, `Mãe-de-Ouro` nem com o cartão
deles; `open_card("mula")` → `card_view.visible == false`, `card_gid == ""`.

**P48-03 · Estados das miniaturas**
Perfil novo. `tile_state`: caramelo `aberto`, saci `bloqueado`, curupira `pago`, `"x"` → `""`.
Saci: tem `Cadeado` visível, `Miniatura.layer("Personagem").modulate == SILHOUETTE`, sem
`Etiqueta`. Curupira: sem `Cadeado`, `Personagem` sem silhueta, `Etiqueta` = `Emprestado`.
Caramelo: sem `Cadeado` nem `Etiqueta`; `Miniatura.category() == 0`. Com `G[saci] = (sim, 3,
0, 1)`, depois de `refresh()`: saci `aberto`, `category() == 2`.

**P48-04 · Bloqueado sem botões de ação**
`G[iara] = (não, 1, 4, 1)`. `open_card("iara")`: `card_view.visible`, `card_title.text ==
"Iara"`, `card_text.text == Cards.text_of("iara")`, `card_info` contém `Nv 1 · Poder 1 ·
Fragmentos 4/10` e `1★ Bronze`; `card_actions` sem nenhum `Button`; `card_status` visível com
`Bloqueado`; `big_card.layer("Personagem").modulate == SILHOUETTE`. `to_dict()` igual antes e
depois; o arquivo do perfil não foi regravado.

**P48-05 · Pago com "Comprar" (Debug, build de debug, provedor espião respondendo `true`)**
`G[curupira] = (não, 1, 4, 1)`, 100 moedas. `open_card("curupira")`: `card_info` contém `Nv 1 ·
Poder 1 · Fragmentos 4` e `Emprestado nas fases · R$ 4,90 (compra de teste)`; botões ==
`["Comprar"]`, ativo. Tocar: espião chamado 1 vez com `curupira`; `unlocked == true`; moedas 100;
`card_msg.text == msg_label.text == "O Curupira agora é seu! Já pode evoluir."`; a página continua
aberta com botões `["Evoluir (25)", "Subir estrela (10)"]`; `tile_state("curupira") == "aberto"`;
perfil salvo com `desbloqueado=true`; `ceremony_running == false`.
Sem Debug: botões == `["Emprestado"]` desativado; nenhum `Label`/`Button` da tela (grade e
página) com `R$`, `Comprar` ou `compra`.

**P48-06 · Abrir e fechar a carta**
`open_card("caramelo")`: `card_gid == "caramelo"`, `big_card` é a carta P47 com `miniature ==
false` e `category() == 0`; `card_msg.text == ""`. `open_card("saci")` com ela aberta → `card_gid
== "saci"`, uma página só. `Voltar` da página → `card_view.visible == false`, `card_gid == ""`,
`app.current == "guardians"`. Abrir de novo e `app.go_back()` → fecha a carta e continua em
`guardians`; outro `app.go_back()` → `home`. Tocar no `big_card` não fecha. `tiles["iara"]`
`pressed.emit()` → abre a Iara.

**P48-07 · Evoluir chama o Profile e salva**
`G[saci] = (sim, 1, 0, 1)`, 100 moedas, `open_card("saci")`, tocar `Evoluir (25)`: Nv 2, 75
moedas, `card_msg.text == msg_label.text == "Saci subiu para o Nv 2."`, botões ==
`["Evoluir (<level_cost(2)>)", "Subir estrela (10)"]`, `card_coins_label` e `coins_label` com 75,
arquivo com `nivel=2`; `ceremony_running == false`; `big_card.texts()["level"] == "2"`.
Com 10 moedas: `Faltam 15 moedas.` em `Kit.WARN`; `to_dict()` e arquivo iguais.

**P48-08 · Subir estrela chama o Profile, salva e faz a cerimônia**
`G[saci] = (sim, 1, 14, 1)`, `open_card("saci")`, tocar `Subir estrela (10)`: perfil
`(sim, 2, 4, 1)`; `card_msg.text == "Saci agora é Prata (2★)!"`; arquivo com `estrelas=2`,
`fragmentos=4`; `card_info` com `2★ Prata`, botões `["Evoluir (25)", "Subir estrela (30)"]`
logo no toque; `tile_state` aberto com `Miniatura.category() == 1`. Cerimônia:
`ceremony_running`, `ceremony_from == 0`, `ceremony_to == 1`, `big_card.category() == 0`,
`big_card.follow_pointer == false`. `advance_ceremony(0.20)` → ainda 0, `scale.x ≈ cos(0.2 /
0.35 · π/2)`; `advance_ceremony(0.16)` → `category() == 1`, `Sfx.spy_log` ganhou 1 `estrela`;
`advance_ceremony(2.0)` → `ceremony_running == false`, `scale.x == 1`, `follow_pointer == true`,
nenhum `CPUParticles2D` em `ceremony_fx`, 1 `estrela` no total.

**P48-09 · Cerimônia só quando a categoria muda**
Puro: `should_play(1, 2)`, `(2, 3)`, `(4, 5)` → `true`; `(2, 2)`, `(5, 5)`, `(1, 1)` → `false`.
Tela: `Evoluir` com sucesso → `ceremony_running == false`; `Subir estrela` com
`G[saci] = (sim, 2, 3, 1)` → `Faltam 27 fragmentos.`, sem cerimônia, nada salvo; `G[boitata] =
(sim, 5, 999, 1)` → botão `Ultimate` desativado (tocar não faz nada); `Comprar` com sucesso →
sem cerimônia; arte desligada e estrela subida com sucesso → mensagem e salvamento iguais,
`big_card == null`, `ceremony_running == false`.

**P48-10 · Pular cerimônia**
Mesmo começo do P48-08; `advance_ceremony(0.10)`; um clique em cima do botão `Subir estrela (30)`
(evento pelo `ceremony_fx`): `ceremony_running == false`, `category() == 1`, escala 1, clarão 0,
sem partículas, 1 `estrela` no total, perfil `(sim, 2, 4, 1)` (o clique **não** subiu outra
estrela), `card_view` aberta. O clique seguinte no `Subir estrela (30)` mostra `Faltam 26
fragmentos.` Com `app.go_back()` no meio de outra cerimônia: estado final, carta fechada, 0
`estrela` a mais além das que já tinham tocado.

**P48-11 · Linha do tempo (puro)**
`total() == 2.30` (±0,001) e `≤ CEREMONY_MAX`; `flip_scale`: 0 → 1; 0,175 → 0,7071; 0,35 → 0;
0,525 → 0,7071; 0,70 → 1; 3,0 → 1. `swapped(0.34) == false`, `swapped(0.35) == true`.
`flash_alpha`: 0,69 → 0; 0,80 → 0,85; 1,00 → 0,425; 1,20 → 0; 2,0 → 0. `burst_on`: 0,69 →
falso; 0,70 → verdadeiro; 1,69 → verdadeiro; 1,70 → falso. Mesma entrada = mesma saída;
`card_ceremony.gd` sem `Time`, `randi`, `randf`.

**P48-12 · Modo Teste só consulta**
`set_mode("teste")`, provedor espião disponível; `G[saci] = (sim, 1, 40, 1)`, `G[curupira] =
(não, 1, 4, 1)`, 500 moedas. `test_label` visível. `open_card("saci")`: botões `Evoluir (25)` e
`Subir estrela (10)` **desativados**; `pressed.emit()` em cada um e chamadas diretas a
`evolve("saci")` e `raise_star("saci")` → `to_dict()` e arquivo iguais, sem mensagem, sem
cerimônia. `open_card("curupira")`: `Comprar` desativado; tocar → espião com 0 chamadas.
`open_card("iara")` (bloqueada) → sem botões, `Bloqueado`.

**P48-13 · Mão do tabuleiro continua compacta**
Abrir Guardiões, abrir a carta do Caramelo, voltar e jogar a c1-05: nenhum nó da subárvore de
`app.game` usa o script `guardian_card.gd`; `game_screen.gd` e `board.gd` sem a palavra
`guardian_card`; `board.cell_size() ≥ 108` (P53-07) e `card_label.text` ainda é texto
(`Cards.text_of`) ao selecionar.

**P48-14 · Tamanhos nos dois formatos**
720×1280 e 720×1600, perfil com Saci dono: todo `Button` visível da grade e da página com
`get_combined_minimum_size()` ≥ 72 × 72; `big_card.size.y ≥ 560` em 720×1280 e maior em
720×1600; `card_actions` e `card_msg` inteiros dentro da tela; para os 12 gids, `card_text`
com `get_line_count() ≤ 2` e `get_visible_line_count() == get_line_count()`; `card_msg` com a
mensagem do Curupira emprestado em ≤ 2 linhas.

**P48-15 · Sem arte**
`Kit.art_on()` falso: cada `Miniatura` é o quadrado com a letra (nenhum nó com o script da carta
na tela), bloqueado em cinza, sem `Cadeado` visível; `open_card("saci")` com `big_card == null`,
`card_info` e botões como no P48-07; `Evoluir` e `Subir estrela` funcionam e salvam; nenhuma
cerimônia.

**P48-16 · Nada muda fora da interface**
Para o mesmo perfil, `to_dict()` depois de `Subir estrela` pela página == `to_dict()` depois de
`profile.raise_star(gid)` direto (idem `Evoluir`/`evolve` e `Comprar`/`buy_guardian`);
`profile.gd`, `economy.gd`, `scripts/rules*.gd` e `guardian_card*.gd` sem diferença no diff;
goldens e hash de `determinism` iguais; os testes da 8.8 passam com as expectativas de hoje
(menos a do `Bloqueado`, escrita lá).

## 9. Tela inicial (P51)

Só interface. **Nenhuma regra muda**: `docs/RULES.md`, `scripts/rules*.gd`, goldens, hash de
`determinism`, fases, `Profile`, `Economy`, `Daily`, `Infinite`, `Energy` e a tela de jogo ficam
intocados. A Início **só lê** o perfil: nunca chama `save`, `record_result`, `ensure_open`,
`open_chapters`, `spend_*` (o gasto de energia continua só em `main.open_infinite`, §19.7). Escrito
em 2026-12-16, conferido contra `scripts/ui/home_screen.gd`, `scripts/main.gd`,
`scripts/ui/chapters_screen.gd`, `scripts/guardians_screen.gd` (P48) e os testes que leem a Início.
Fica aqui (e não na PROGRESSAO) porque é tela, como as §7 e §8; a "fase atual" é uma **leitura**
derivada do perfil, sem regra de progressão nova. PROGRESSAO §16.1/§19.7 e DESAFIO §7 só apontam
para cá. Nenhuma linha desta seção começa com pipe + espaço + crase (o `test_clareza` lê só a §2).

**Arte**: nada novo. Usa `caramelo_idle_v3` e `caramelo_comemora_v3` (entrada `caramelo` de
`data/arte.json`, pelo `ArtCatalog` do `Kit.catalog()`), o pacote de interface (P29) e a carta P47
na miniatura (P48). Sem arte (`Kit.art_on()` falso ou sem `has_art("caramelo")`): formas e texto
(9.2, 9.6). A arte A4 (placas) não é pré-requisito.

### 9.1 Contratos (nomes fixos; código em inglês)

- `scripts/map/trail_state.gd` (**novo**, `extends RefCounted`, só `static`, puro: sem `Node`,
  `Time`, `randi`, `randf`, arquivo nem `ProjectSettings`). O P52 acrescenta as funções da trilha
  neste mesmo arquivo. `static func continue_target(levels: Array, profile: Profile, mode: String,
  launch: bool) -> Dictionary` (9.3).
- `scripts/ui/home_data.gd` (**novo**, `extends RefCounted`, só `static`, puro salvo
  `shop_enabled`): `top_cards(guardians: Dictionary, ids: Array) -> Array` (9.7),
  `fragment_total(guardians: Dictionary, ids: Array) -> int` (9.8), `wait_text(seconds_of_day:
  int) -> String`, `daily_strip(date: String, level_error: String, saved: Dictionary,
  seconds_of_day: int) -> Dictionary` (9.4), `news_items(raw: String, today: String) -> Array`
  (9.9), `continue_lines(target: Dictionary, chapter_names: Array, missing_stars: int) -> Array`
  (9.3), `mode_text(testing: bool, debug: bool) -> String` (9.8), `const SHOP_SETTING :=
  "caramelo/loja_ligada"`, `static var shop_override := -1`, `shop_enabled() -> bool` (9.10).
- `scripts/ui/card_tile.gd` (**novo**, `extends RefCounted`, só `static`): a miniatura do P48
  **extraída** de `guardians_screen.gd` (`_tile`, `_miniature`, `_plain_portrait`, `_silhouette`,
  `_place`, `_ignore_mouse`), sem mudar nada do desenho: `make(profile: Profile, gid: String,
  tile_size: Vector2, mini_rect: Rect2, name_font: int, cb: Callable) -> Button` (filhos
  `Miniatura`, `Nome`, `Etiqueta`, `Cadeado` como na 8.2) e `state_of(profile, gid) -> String`
  (`"aberto"`/`"bloqueado"`/`"pago"`). Posições derivadas: `Miniatura` em `mini_rect`; `Nome` em
  `Rect2(0, mini_rect.end.y, tile_size.x, 28)`; `Etiqueta` em `Rect2(0, tile_size.y − 24,
  tile_size.x, 24)`; `Cadeado` com lado `L = min(56, mini_rect.size.x · 0,35)`, centro no ponto
  (0,5; 0,4) de `mini_rect`. Com os valores do P48 (`TILE_SIZE` 220×318, `MINI_RECT` (10, 2, 200,
  270), fonte 22) dá exatamente as posições de hoje (272, 294, 56): a Galeria passa a chamar
  `make` e os testes do P48 passam sem mudança.
- `scripts/main.gd` (alterado; nada muda no que existe): `var clock_override := -1` (segundos
  desde a meia-noite local; −1 = relógio), `func seconds_of_day() -> int` (único lugar novo que lê
  o relógio: `Time.get_time_dict_from_system()`, `h·3600 + m·60 + s`; com `clock_override ≥ 0`,
  devolve ele), `var news_path := "res://data/novidades.json"`, `func continue_game()` (9.3),
  `func open_gallery(gid: String)` = `open_guardians()` e depois
  `guardians_screen.open_card(gid)`.
- `scripts/ui/home_screen.gd` (reescrito). Continuam com o mesmo nome e o mesmo comportamento:
  `setup`, `refresh`, `set_msg`, `update_energy`, `msg_label`, `coins_label`, `mode_label`,
  `quit_btn`, `sound_btn`, `energy_panel`, `MSG_ENERGY_GAINED`, `ENERGY_TICK` e o **único** `Timer`
  de 30 s (o `test_energia` conta exatamente um). Saem: `WIDTH`, `_build_menu`, `_menu_button`,
  `_energy_plate`, `_energy_label`. Novos: `hints_label`, `frags_label`, `mode_plate`, `hero_row`,
  `caramelo_btn`, `caramelo_view`, `caramelo_plain`, `caramelo_reacting`, `caramelo_t`,
  `caramelo_react_t`, `poke_caramelo()`, `advance_caramelo(dt: float)`, `continue_btn`,
  `continue_label`, `continue_target`, `daily_btn`, `daily_label`, `daily_state`, `update_daily()`,
  `infinite_btn`, `infinite_label`, `top_cards`, `top_ids`, `top_tiles`, `news_strip`,
  `news_label`, `settings_btn`, `about_btn`, `bottom_bar`, `play_btn`, `guardians_btn`, `shop_btn`,
  `pass_btn`; constantes `REACT_FALLBACK := 0.6`, `REACT_SCALE := 0.12`,
  `MINI_TILE := Vector2(140, 198)`, `MINI_RECT := Rect2(7, 2, 126, 168)`.

### 9.2 Leiaute (de cima para baixo, na coluna de `Kit.frame(self, 10)`)

| # | Nó (`name`) | O quê | Altura (720×1280) |
| --- | --- | --- | --- |
| 1 | `Recursos` (HBox, à esquerda) | chips `Moedas`, `Dicas`, `Fragmentos` (9.8); o `sound_btn` (`Som`) continua sobreposto no canto de cima à direita, 88×88, **último botão visível** da árvore, como hoje (o `energy_panel`, fechado, vem depois) | 88 |
| 2 | `mode_plate` (`Modo`) | só em Teste ou Debug (9.8) | 40 (só se visível) |
| 3 | `hero_row` (`Destaque`, HBox) | `caramelo_btn` (200 de largura) à esquerda; à direita o logo `logo_titulo_v3` (com arte) ou o título `Caramelo\ne os Lendários` (sem arte, 48, estilo `title`, meta `plain_only`; o nó existe nos dois modos, como hoje) | ≥ 200, cresce (razão 1) |
| 4 | espaçador A | `EXPAND_FILL`, razão 1 | sobra |
| 5 | `continue_btn` (`Continuar`) | 9.3 | 124 |
| 6 | `daily_btn` (`Desafio do Dia`) | 9.4 | 92 |
| 7 | `infinite_btn` (`Modo Infinito`) | 9.5 | 92 |
| 8 | `msg_label` | `MsgLabel`, 22, quebra ligada; `visible = text != ""` (`set_msg` liga/desliga) | 0 ou ≤ 60 |
| 9 | `top_cards` (`Cartas`, HBox centrado, separação 24) | 3 miniaturas (9.7) | 198 |
| 10 | `news_strip` (`Novidades`, `Plate`) | 9.9; some se não houver item | 0 ou ≤ 60 |
| 11 | espaçador B | `EXPAND_FILL`, razão 1 | sobra |
| 12 | `Rodapé` (HBox centrado, separação 14) | `settings_btn` `Configurações` (`icone_config`), `about_btn` `Sobre o jogo`, `quit_btn` `Sair` (`Kit.DANGER`, `icone_fechar`; escondido em iOS/web e, desde o P68, no Android: §7.10); fonte 24, altura 72 | 72 |
| 13 | `bottom_bar` (`BarraInferior`, HBox, separação 10) | 9.10 | 96 |

- Botões com rótulo de estado (`continue_btn`, `daily_btn`, `infinite_btn`): o título é o `text`
  do botão; a linha de estado é um `Label` **filho** do botão (`mouse_filter = IGNORE`, o toque é
  do botão), ancorado embaixo (`anchor_top = anchor_bottom = 1`, `offset_top = −36`,
  `offset_bottom = −8`, largura toda), e os `StyleBox` do botão ganham `content_margin_bottom +=
  30` para o título subir (mesma técnica do `chapters_screen._decorate`). Largura: toda a coluna
  (684). Título 40 (`continue_btn`, `Kit.PRIMARY`) ou 28; linha de estado 26 (`continue_label`) ou
  20 (`CardNote`).
- Soma fixa em 720×1280 (10 filhos visíveis, contando os 2 espaçadores com 0): 88 + 200 + 124
  + 92 + 92 + 198 + 72 + 96 + 9 × 10 = 1.052 de 1.244 úteis (1.280 − 2 × 18). Com **todos** os
  opcionais visíveis (modo 40, mensagem de 2 linhas 60, novidade de 2 linhas 60, cada um + 10 de
  separação) = 1.052 + 190 = 1.242: cabe. A sobra vai 1/3 para o `hero_row` e 1/3 para cada
  espaçador.
- **Tamanhos** (como a 8.7: `stretch canvas_items` + `aspect expand`, largura lógica sempre 720):
  720×1280 e 1080×2400 (= 720×1600 lógicos). Em 720×1600 o `hero_row` fica **mais alto** que em
  720×1280. Todo `Button` visível com `get_combined_minimum_size()` ≥ 72×72; nenhum nó visível da
  coluna passa da borda (largura ≤ 684, fundo ≤ altura − 18).

### 9.3 "Continuar" — `TrailState.continue_target` e o botão

**Decisão (PROGRESSAO §21):** o Treino é opcional e fora do caminho principal; perfil novo
**começa em `c1-01`**, nunca em `p01`. "Fase atual" segue a A §3.4, só nos capítulos de `book ≥ 1`.

`continue_target(levels, profile, mode, launch)` — lê só `lv["id"]`, `lv["book"]`,
`lv["number"]`, `profile.liberadas` e `profile.stars`; não muda nada (nem o perfil):

1. `n = LevelLoader.LAUNCH_CHAPTERS` (3) se `launch`, senão `LevelLoader.GAME_CHAPTERS.size()` (4)
   (constantes; a função não chama `is_launch`). **Candidatas** = as fases de `levels` com
   `1 ≤ book < n`, na ordem de `levels`. Ficam de fora o Treino (`book` 0), o sandbox
   (`book ≥ n`, que o `main` põe no fim) e, com `launch`, O Interior.
2. **continue**: a primeira candidata com `id` em `liberadas` e `stars.get(id, 0) == 0`.
3. Senão, **gate**: o menor `b` em `2 … n − 1` cuja primeira fase **não** está em `liberadas` e
   cuja última fase de `b − 1` tem `stars ≥ 1` (só a chave de estrelas segura o capítulo, §17.2).
   Alvo = a primeira fase de `b − 1` com `stars < 3`; `gate_book = b`.
4. Senão, **replay**: a última candidata (na ordem) com `stars ≥ 1` ("tudo vencido").
5. Senão, **none** (lista vazia ou perfil sem nada aberto nos capítulos).

Devolve `{"index": int, "id": String, "book": int, "number": int, "kind": "continue" | "gate" |
"replay" | "none", "gate_book": int}`; `index` = posição em `levels`; no `none`, `index = −1`,
`id = ""`, `book = −1`, `number = 0`; `gate_book = −1` fora do `gate`.

- **`mode` não muda o alvo.** Teste e Debug usam o mesmo progresso salvo que a Progressão
  (`liberadas`/`stars` não mudam no Teste, §12): o alvo nunca é "a primeira das abertas" do
  Teste/Debug. `mode` fica na assinatura porque o P52 usa o mesmo contrato para o estado dos nós;
  valor desconhecido = Progressão.
- **Lançamento**: o `main` passa `LevelLoader.is_launch()`. Com `launch`, uma fase de O Interior
  em `liberadas` (perfil vindo do build completo) é ignorada.
- **Portão**: a função **não abre** capítulo (não chama `open_chapters`); com todos os mínimos 0
  (hoje), o passo 3 nunca acontece.

`continue_lines(target, chapter_names, missing_stars) -> [título, linha]` (`chapter_names` =
`name` de `LevelLoader.game_chapters()`, por `book`):

| Tipo (`kind`) | Título (`continue_btn.text`) | Linha (`continue_label.text`) |
| --- | --- | --- |
| continue | Continuar | `<capítulo> · Fase <number>` (ex.: `A Mata · Fase 7`) |
| replay | Rejogar | `<capítulo> · Fase <number>` (ex.: `O Interior · Fase 20`) |
| gate | Rejogar | `<capítulo> · Fase <number> · faltam <N> ★ para <capítulo de gate_book>`; com `N ≤ 0`, só `<capítulo> · Fase <number>` |
| none | Jogar | `""` (o rótulo some) |

`N` = `missing_stars`, que a Início calcula por `app.chapter_key(gate_book)`: `need − have`.

**Tocar** (`main.continue_game()`): recalcula o alvo; `index ≥ 0` e `is_open(index)` →
`play_level(index)` (abre o tabuleiro direto: 1 toque, B §2.2); senão `open_chapters()`. Não
gasta energia, não salva. `Voltar` da fase vai para a lista de fases do capítulo, como hoje.
Depois do P52, o mesmo alvo serve ao foco da trilha (C §7.4); o P51 não depende disso. Desde o
P52: sem fase aberta, `open_chapters()` abre a trilha, e o `Voltar` da fase volta para a trilha
com foco nela (PROGRESSAO §23.10).

### 9.4 Faixa do Desafio do Dia (`daily_btn`)

`text = "Desafio do Dia"`, `icone_calendario` (como hoje). `daily_label` =
`daily_strip(...)["line"]`; `daily_state` = `["state"]`. A Início chama `Daily.level_for(date)` só
quando `date` muda (guarda o erro da data) e passa `level_error = str(lv.get("error", ""))` e
`saved = profile.daily.get(date, {})`; `date = app.today()`, `seconds_of_day =
app.seconds_of_day()`.

`daily_strip(date, level_error, saved, s)`, nesta ordem:

| Estado (`state`) | Quando | Linha (`line`) | Botão |
| --- | --- | --- | --- |
| feito | `saved` não vazio | `Feito <★★☆> · próximo em <T>` (estrelas = `saved["stars"]` de 0 a 3; derrota `☆☆☆`) | ativo: abre o painel de já jogado (DESAFIO §7) |
| fora | `level_error != ""`, data antes de `2027-01-01` | `Começa em 01/01/2027` | **desativado** |
| fora | `level_error != ""`, outros casos | `Sem desafio hoje · atualize o jogo` | **desativado** |
| novo | o resto | `Novo desafio · acaba em <T>` | ativo: abre o desafio |

`wait_text(s)` (`<T>`), com `s` saturado em 0–86.399: `min = ceil((86.400 − s) / 60)` (1 a
1.440), `h = min / 60`, `m = min % 60`: `h > 0` e `m > 0` → `<h> h <m> min`; `m = 0` → `<h> h`;
`h = 0` → `<m> min`. Ex.: 18:48:00 → `5 h 12 min`; 23:59:30 → `1 min`; 00:00:00 → `24 h`.

- A data e a hora vêm do `main` (`today()`, `seconds_of_day()`, trocáveis nos testes); a
  `home_data.gd` não lê relógio. O `Timer` de 30 s que já existe chama `update_energy()` **e**
  `update_daily()`; virar o dia troca o estado no próximo tique.
- `open_daily()` não muda (os erros dele continuam iguais). Nenhuma trava nova para o jogador
  novo (o B §7 P1 fica para o PX1 e o Marco).
- Antes de 01/01/2027 a R1 vê `Começa em 01/01/2027` na faixa, sem precisar tocar (B §5.4 item 8).

### 9.5 Modo Infinito (`infinite_btn`)

`text = "Modo Infinito"`, `icone_tentar_de_novo`, tocar = `app.open_infinite()` sem mudança
(§16.1, §19.7: mensagens, painel `Sem energia`, gasto). `infinite_label` (a linha de estado):

- Infinito aberto (`Infinite.lock_message(profile, inf_current, app.chapter_last_ids()) == ""`):
  `EnergyPanel.energy_text(profile, app.now())` — `Energia N/5` ou `Energia N/5 · +1 em M min`,
  igual à linha de hoje; atualiza ao mostrar a Início e no tique de 30 s.
- Trancado: o próprio `lock_message` (ex.: `Vença A Mata na campanha para abrir o Modo
  Infinito.`). **Mudança visível**: antes a linha só sumia; a linha de energia continua sumindo.
- A linha fica depois do `infinite_btn` e antes do `guardians_btn` na árvore (o `test_energia`
  confere a ordem).

### 9.6 Caramelo animado (`caramelo_btn`)

- `caramelo_btn` = `Kit.button("", poke_caramelo, 0, 200)`, `flat = true`, `focus_mode = NONE`,
  `custom_minimum_size = (200, 200)`, `size_flags_vertical = EXPAND_FILL`; filhos com
  `mouse_filter = IGNORE`.
- **Com arte** (`Kit.art_on()` e `Kit.catalog().has_art("caramelo")`): `caramelo_view` =
  `TextureRect` (`EXPAND_IGNORE_SIZE`, `STRETCH_KEEP_ASPECT_CENTERED`, tela cheia do botão) com um
  `AtlasTexture`. Parado: atlas = `texture_path("caramelo")` (`caramelo_idle_v3.png`), região =
  `frame_region("caramelo", caramelo_t)` (12 quadros, 8 fps, em laço). `caramelo_plain = null`.
- **Sem arte**: `caramelo_view = null`; `caramelo_plain` = o quadrado da cor do Caramelo com a
  letra `C` (o `_plain_portrait` do P48, via `card_tile.gd`), 160×160 no centro do botão.
- **Relógio** sem `Tween` (como 8.4): `_process(delta)` chama `advance_caramelo(delta)` só com a
  Início visível. `advance_caramelo(dt)`: `caramelo_t += dt`; reagindo, `caramelo_react_t += dt` e,
  com `caramelo_react_t ≥ duração`, `caramelo_reacting = false` (volta ao parado).
- **Toque** (`poke_caramelo()`): reagindo → **nada** (sem voz repetida). Senão
  `caramelo_reacting = true`, `caramelo_react_t = 0` e `Sfx.play_voice("caramelo")` (respeita
  mudo e volume; com o espião, registra `voz_caramelo`). Duração = `anim_duration("caramelo",
  "comemora")` se > 0, senão `REACT_FALLBACK` (0,6 s).
  - Com arte e a animação `comemora` existindo: desenha `pose("caramelo", "comemora",
    caramelo_react_t, caramelo_t)` (sem laço, para no último quadro até acabar).
  - Sem arte, ou sem `comemora`: pulinho no nó desenhado (`caramelo_plain` ou `caramelo_view`),
    `pivot_offset = size / 2`, `scale = Vector2.ONE * (1 + REACT_SCALE · sin(π · t / duração))`;
    no fim, escala 1.
- Não navega, não salva, não mexe no perfil. Ligar/desligar a arte (`apply_art` → `refresh`) troca
  `caramelo_view`/`caramelo_plain` na hora.

### 9.7 Três cartas (`top_cards`)

`top_ids = HomeData.top_cards(profile.guardians, Econ.visible_guardians())`:

1. **Donos**: os `gid` de `ids` com `unlocked == true`, em ordem de `stars` (1–5, saturado)
   **decrescente**; empate = posição em `ids` (a ordem fixa da PROGRESSAO §5.4). Até 3.
2. Menos de 3 donos → completa com os **bloqueados não pagos** (`not unlocked` e
   `not Econ.is_paid(gid)`), na ordem de `ids`, até 3. O Curupira emprestado nunca entra (B §5.4
   item 9); comprado, é dono e entra pelo passo 1.
3. `gid` fora de `ids` (os 3 escondidos no lançamento) ou fora de `guardians` nunca entra.

- Perfil novo → `["caramelo", "saci", "iara"]` (Saci e Iara em silhueta com cadeado).
- Cada miniatura: `top_tiles[gid] = CardTile.make(profile, gid, MINI_TILE, MINI_RECT, 18,
  app.open_gallery.bind(gid))` (alvo 140×198; cadeado 44); mesmo desenho da Galeria (categoria, silhueta,
  cadeado; sem arte, o quadrado com a letra). Filhos de `top_cards` na ordem de `top_ids`.
- Tocar → `app.open_gallery(gid)`: Galeria aberta **com a carta grande daquele guardião**. Voltar
  segue o P48 (fecha a carta; outro Voltar → Início). No modo Teste a Galeria abre só para consulta
  (§12, 8.3).
- `refresh()` refaz as 3 (estrelas novas, desbloqueios, arte ligada/desligada).

### 9.8 Topo e modo

- Chips (`Kit.panel("Chip")`, como o `coins_box`), da esquerda: `Moedas` (`icone_moeda`,
  `coins_label`), `Dicas` (`icone_dica`, `hints_label`), `Fragmentos` (`icone_fragmento`,
  `frags_label`). Com arte, só o número; sem arte: `Moedas: <N>`, `Dicas: <N>`, `Fragmentos: <N>`.
  Fonte 24 (com arte) / 22 (sem arte); ícones 36. Não são botões (tocar não faz nada).
- `<N>` das dicas = `profile.hints`; dos fragmentos = `HomeData.fragment_total(profile.guardians,
  Econ.visible_guardians())` = soma de `guardians[gid]["fragments"]` dos `gid` de `ids` (ausente
  conta 0; inclui bloqueados e o pago, que juntam fragmentos).
- **Modo**: a plaqueta `Modo: Progressão` **sai** da Início. `mode_text(testing, debug)`:
  Progressão sem Debug → `""` (`mode_plate` invisível); Teste → `Modo Teste: tudo aberto, nada é
  salvo.` (+ ` · debug` com Debug); Progressão com Debug → `Modo: Progressão · debug`.
- A escolha do modo continua no cartão `Modo de jogo` das Configurações, **sempre visível** (hoje
  não é só no Debug, e continua assim; nada muda em `settings_screen.gd`).

### 9.9 Novidades (`news_strip`) — `data/novidades.json`

Arquivo local, sem rede. Formato 1:

```json
{"format": 1, "itens": [
  {"id": "galeria", "texto": "Nova Galeria de Guardiões: toque nas cartas!", "de": "2026-12-16", "ate": "2027-01-31"}
]}
```

`news_items(raw, today) -> Array` (os `texto` ativos, na ordem do arquivo):

- `raw` vazio, JSON inválido (lido com `JSON.new().parse`, que não imprime erro), raiz que não é
  objeto, `format != 1` ou `itens` que não é lista → `[]`.
- Item vale se: é objeto; `texto` é `String` com 1 a 80 caracteres depois de `strip_edges()`, sem
  `\n`; `de` e `ate`, quando existem, são `String` com `Calendar.is_valid`. Item inválido é pulado
  (os outros continuam). `id` e chaves desconhecidas são ignorados.
- Ativo: `de` ausente ou `de ≤ today`, **e** `ate` ausente ou `today ≤ ate` (comparação de texto
  `AAAA-MM-DD`, inclusiva).
- A Início lê `app.news_path` (arquivo ausente → `raw = ""`), mostra **só o primeiro** ativo em
  `news_label` (22, `CardText`, quebra ligada, até 2 linhas) e `news_strip.visible = not
  itens.is_empty()`. Sem erro, sem aviso no log, sem toque (não é botão).
- Arquivo inicial do P51: `{"format": 1, "itens": []}` (a faixa não aparece). O texto das
  novidades é do Marco.

### 9.10 Barra inferior (`bottom_bar`)

Botões em ordem: `play_btn` `Jogar` (`icone_velocidade`) → `app.open_chapters()`;
`guardians_btn` `Guardiões` (`icone_fragmento`) → `app.open_guardians()` (grade, sem carta
aberta); `shop_btn` `Loja` (`icone_moeda`); `pass_btn` `Passe` (`ui_estrela_cheia`). Cada um
`EXPAND_FILL` (larguras iguais), altura 96, fonte 22, ícone **acima** do texto
(`vertical_icon_alignment = TOP`, `icon_alignment = CENTER`, `icon_max_width` 40). Com 4
visíveis: (684 − 30) / 4 = 163 ≥ 72.

- `shop_btn` e `pass_btn` existem sempre e têm `visible = HomeData.shop_enabled()`.
- **Onde mora a opção**: configuração de projeto `caramelo/loja_ligada` (bool, **padrão `false`**;
  ausente do `project.godot` = `false`), não um ajuste do jogador. `shop_enabled()`:
  `shop_override ≥ 0` → `shop_override == 1` (só testes e playtest mudam, e voltam para −1);
  senão `ProjectSettings.get_setting(SHOP_SETTING, false)`. Nenhum outro arquivo lê a opção. A
  Fase L liga (PROMPTS).
- Ligada, antes da Fase L: tocar `Loja` ou `Passe` → `set_msg("Em breve.")`; fica na Início, nada
  muda. Nenhum texto de preço, moeda real ou compra na Início.

### 9.11 Onde ficaram os botões da Início antiga

| Antes | Agora |
| --- | --- |
| Jogar (grande) | `Continuar` (grande, 9.3) + `Jogar` na barra inferior (Capítulos) |
| Desafio do Dia | faixa `daily_btn` (9.4), mesmo texto e ícone |
| Modo Infinito + linha de energia | `infinite_btn` com a linha de estado (9.5), mesmo texto e ícone |
| Guardiões | barra inferior + as 3 cartas (9.7) |
| Configurações, Sobre o jogo, Sair | fileira `Rodapé` (9.2), mesmos textos, ícones e regras (Sair só onde o sistema deixa; P68: nunca no Android, §7.10) |
| botão de som | igual, sobreposto no canto, último botão visível |
| plaqueta `Modo: …` | só em Teste ou Debug (9.8); escolha nas Configurações |
| linha de mensagem `msg_label` (altura fixa 64) | some quando vazia (9.2) |

### 9.12 Textos (lista final)

| Onde | Texto exato | Novo? |
| --- | --- | --- |
| Continuar | Continuar · Rejogar · Jogar | novo |
| Linha do Continuar | `<capítulo> · Fase <n>`; `<capítulo> · Fase <n> · faltam <N> ★ para <capítulo>` | novo |
| Faixa do Desafio | Desafio do Dia | já existe |
| Estado do Desafio | `Novo desafio · acaba em <T>` · `Feito <★★☆> · próximo em <T>` · `Começa em 01/01/2027` · `Sem desafio hoje · atualize o jogo` | novo |
| Tempo `<T>` | `<h> h <m> min` · `<h> h` · `<m> min` | novo |
| Infinito | Modo Infinito; `Energia N/5` / `Energia N/5 · +1 em M min` (§19.7); as mensagens de `Infinite.lock_message` | já existem |
| Topo (sem arte) | `Moedas: <N>` · `Dicas: <N>` · `Fragmentos: <N>` | `Dicas:` e `Fragmentos:` novos |
| Modo | `Modo Teste: tudo aberto, nada é salvo.` (§12) · ` · debug` · `Modo: Progressão · debug` | já existem |
| Título sem arte | `Caramelo\ne os Lendários` | já existe |
| Miniatura | nome do guardião; `Emprestado` nunca aparece aqui (9.7) | já existe |
| Rodapé | Configurações · Sobre o jogo · Sair | já existem |
| Barra | Jogar · Guardiões · Loja · Passe | Loja e Passe novos |
| Loja/Passe ligados | Em breve. | novo |
| Som (sem arte) | Som: ligado · Som: mudo | já existem |
| Mensagens da Início | as de hoje (perfil, Infinito, energia, Desafio) | já existem |

Maior linha do Continuar: `O Interior · Fase 20` (20) ou, no portão, `O Rio · Fase 20 · faltam
40 ★ para O Interior` (45; no portão todas as fases de `b − 1` já têm ≥ 1★, então N ≤ 40) em 26:
cabe em 684 numa linha. Maior estado do Desafio: `Sem desafio hoje ·
atualize o jogo` (34) em 20: uma linha.

### 9.13 Testes existentes que mudam (sem apagar caso, sem afrouxar; registrar em DECISOES)

- `tests/test_interface_arte.gd`: comentário do item 5 do cabeçalho; `HOME_TEXTS` e
  `test_inicio_tem_os_8_botoes_na_ordem_nos_dois_modos` → **expectativa nova** (lista da P51-12:
  13 botões visíveis no perfil novo, desktop, loja desligada; o último continua sendo o
  `sound_btn`, `""` com arte e texto sem arte). Não mudam (mesmo texto e mesmo nó):
  `test_configuracoes_e_o_unico_nome_no_botao_e_no_titulo`, `test_sair_*`,
  `test_sobre_o_jogo_*`, `test_botao_de_som_*`, `test_icones_nos_botoes_com_arte`
  (`Configurações`, `Desafio do Dia`, som), `test_arte_ligada_poe_fundo_logo_*`, `_tour`.
- `tests/test_infinito.gd::test_botao_modo_infinito_fica_entre_desafio_e_guardioes` → a mesma
  lista nova (`Modo Infinito` continua depois de `Desafio do Dia` e antes de `Guardiões`).
- **Não mudam**: `test_energia` (`Modo Infinito`, `Jogar`, `Desafio do Dia` com o mesmo texto;
  `Energia …` depois de `Modo Infinito` e antes de `Guardiões`; um só `Timer` de 30 s;
  `msg_label`; painel), `test_navegacao`, `test_clareza` (não lê a Início), `test_treino`,
  `test_salvar_carregar`, `test_tipografia` (acha o título pelo texto), `test_sensacao`,
  `test_audio_p38`, `test_galeria` e os outros testes do P48 (a `card_tile.gd` mantém o desenho).
- `tools/playtest.gd`: `find_child("Modo Infinito")` continua valendo; capturas novas `inicio`
  (perfil novo) e `inicio_meio` (meio da Mata, Desafio feito, novidade de teste por `news_path`)
  em 720×1280 e 1080×2400.

### 9.14 Casos de teste (P51, ≥ 10)

Notação: `L` = `liberadas`, `S` = `stars`; índices de `app.levels` fora do lançamento: `p01`–`p10`
= 0–9, `c1-01` = 10, `c1-07` = 16, `c2-01` = 30, `c2-20` = 49, `c3-01` = 50, `c3-20` = 69, sandbox
a partir de 70. `app.today_override = "2027-01-04"` e `app.clock_override = 67.680` (18:48:00)
salvo quando dito. `launch_override` e `shop_override` voltam para −1 no fim de cada caso.

**P51-01 · Continuar no perfil novo**
Abrir o jogo sem arquivos (`L = ["p01", "c1-01"]`). `continue_target(app.levels, app.profile,
"progressao", false)` == `{"index": 10, "id": "c1-01", "book": 1, "number": 1, "kind":
"continue", "gate_book": -1}`; `continue_btn.text == "Continuar"`, `continue_label.text == "A Mata
· Fase 1"`. Tocar: `app.current == "game"`, `game.level["id"] == "c1-01"`; `app.go_back()` →
`levels`. `to_dict()` e bytes do arquivo do perfil iguais antes e depois de `open_home()`.

**P51-02 · Meio do capítulo (e o Treino não conta)**
(a) `L = [p01, c1-01..c1-07]`, `S = {p01: 2, c1-01..c1-06: 3}` → `c1-07`, `index` 16, `A Mata ·
Fase 7`. (b) `L = [p01..p05, c1-01]`, `S = {p01..p04: 3}` → `c1-01` (o Treino no meio não
muda). (c) `L = [p01, c1-01..c1-05]`, `S = {c1-01: 3, c1-02: 3, c1-04: 2}` → `c1-03` (a primeira
aberta sem estrela). (d) A Mata inteira com ≥ 1★ e `c2-01` em `L` → `c2-01`, `O Rio · Fase 1`.

**P51-03 · Fim do jogo**
`L` = os 70 ids, `S` = 1★ em todos → `{"index": 69, "id": "c3-20", "book": 3, "number": 20,
"kind": "replay", "gate_book": -1}`; `continue_btn.text == "Rejogar"`, `continue_label.text ==
"O Interior · Fase 20"`; tocar abre `c3-20`. Com Debug ligado (sandbox em `levels`, aberto e sem
estrela): o mesmo resultado (sandbox nunca).

**P51-04 · Versão de lançamento**
Puro: `levels` de `load_game()` com `launch_override = 0` (70); `L` = todos de `book` 1 e 2 +
`c3-01`, `S` = 2★ em `c1-*` e `c2-*`. `launch = true` → `replay`, `c2-20`, `index` 49; `launch =
false` → `continue`, `c3-01`, `index` 50. Tela com `launch_override = 1` e o mesmo perfil:
`Rejogar` / `O Rio · Fase 20`; nenhum texto da Início com `O Interior`.

**P51-05 · Portão de estrelas**
`app.min_stars = [0, 0, 50, 0]`; `L = [p01, c1-01..c1-20]`, `S` = 2★ em `c1-01..c1-20` (40). →
`{"index": 10, "id": "c1-01", "book": 1, "number": 1, "kind": "gate", "gate_book": 2}`;
`continue_lines(...)` == `["Rejogar", "A Mata · Fase 1 · faltam 10 ★ para O Rio"]`. Com `S[c1-01]
= 3` → `c1-02` e `faltam 9 ★`. A função não acrescenta `c2-01` a `L`. Com `app.min_stars =
[0, 0, 0, 0]` e `app.open_due_chapters()`, `c2-01` entra em `L` e o alvo vira `continue`
`c2-01` (`index` 30).

**P51-06 · Modo Teste e Debug só consultam**
Perfil do P51-02(a). `continue_target` com `mode` `"teste"`, `"progressao"` e `"xyz"` → os três
iguais (`c1-07`), embora `app.is_open(17)` seja verdadeiro no Teste. Depois de
`set_mode("teste")`, guardar `to_dict()` e os bytes do arquivo; `open_home()`, tique do `Timer`,
`poke_caramelo()` e `advance_caramelo(1.0)` → os dois iguais; `mode_label.text == "Modo Teste:
tudo aberto, nada é salvo."`, `mode_plate` visível. Tocar na 1ª miniatura → `guardians`,
`card_gid == "caramelo"`, `test_label` visível, `Evoluir (25)` e `Subir estrela (10)` desativados.
Progressão sem Debug: `mode_plate` invisível e nenhum `Label`/`Button` visível da Início contém
`Modo:` nem `Progressão`. Progressão com Debug: `Modo: Progressão · debug`. Perfil novo no
Teste: alvo `c1-01`.

**P51-07 · Faixa do Desafio nos 3 estados (puro)**
`s = 67.680`. `daily_strip("2027-01-04", "", {}, s)` == `{"state": "novo", "line": "Novo desafio
· acaba em 5 h 12 min"}`; com `saved = {"won": true, "stars": 2, "combo": 3, "text": "x"}` →
`{"state": "feito", "line": "Feito ★★☆ · próximo em 5 h 12 min"}`; `saved` de derrota (`stars`
0) → `Feito ☆☆☆ · próximo em 5 h 12 min`; `("2026-12-16", "O Desafio do Dia começa em
01/01/2027.", {}, s)` → `{"state": "fora", "line": "Começa em 01/01/2027"}`; `("2027-04-01",
"Ainda não há desafio para 01/04/2027. Atualize o jogo.", {}, s)` → `{"state": "fora", "line":
"Sem desafio hoje · atualize o jogo"}`; `saved` não vazio **e** erro → `feito`. `wait_text`: 0 →
`24 h`; 43.201 → `12 h`; 82.800 → `1 h`; 86.339 → `2 min`; 86.370 → `1 min`; 86.399 → `1 min`;
−5 → `24 h`; 90.000 → `1 min`. Mesma entrada = mesma saída; `home_data.gd` e `trail_state.gd`
sem `Time`, `randi`, `randf`.

**P51-08 · Faixa do Desafio na tela**
Perfil novo: `daily_label.text == "Novo desafio · acaba em 5 h 12 min"`, `daily_state == "novo"`,
`daily_btn.disabled == false`; tocar → `game` com `daily_mode`. Vencer com 2★, `go_back()` →
`Feito ★★☆ · próximo em 5 h 12 min`; tocar → painel de já jogado. `clock_override = 86.370` e
emitir o `timeout` do `Timer` de 30 s → `Feito ★★☆ · próximo em 1 min`. `today_override =
"2027-01-05"`, `clock_override = 0`, tique → `Novo desafio · acaba em 24 h`. `today_override =
"2026-12-16"`, `open_home()` → `Começa em 01/01/2027`, `daily_btn.disabled == true`,
`daily_btn.text == "Desafio do Dia"`.

**P51-09 · Três cartas na ordem certa**
Puro, `ids = GUARDIAN_ORDER`: perfil novo → `["caramelo", "saci", "iara"]`; donos caramelo 1★,
saci 3★, iara 2★, boto 3★ e cobra 5★ **bloqueada** → `["saci", "boto", "iara"]`; todos os 12
donos em 5★ → `["caramelo", "saci", "iara"]`; só Caramelo dono e Curupira bloqueado (pago) →
`["caramelo", "saci", "iara"]`; Curupira dono 4★ → `["curupira", "caramelo", "saci"]`; com
`ids = visible_guardians()` no lançamento e a Mula dona em 5★ → a Mula não entra. Tela: `top_ids`
igual ao puro; filhos de `top_cards` na mesma ordem; perfil novo com `Cadeado` visível em saci e
iara e nenhum `Etiqueta`; cada tile ≥ 140×198. Tocar `top_tiles["saci"]` → `app.current ==
"guardians"`, `card_gid == "saci"`; `go_back()` → fecha a carta; `go_back()` → `home`.

**P51-10 · Novidades**
Puro (`today = "2027-01-04"`): `""`, `"{"`, `"[]"`, `{"format": 2, "itens": []}`, `{"format": 1,
"itens": {}}`, `{"format": 1, "itens": []}` → `[]`. Itens `[{"texto": "Oi"}, {"texto": "Fim",
"ate": "2027-01-01"}, {"texto": "Depois", "de": "2027-02-01"}, {"texto": ""}, {"texto": 5},
{"texto": "a\nb"}, {"texto": <81 letras "a">}, {"texto": "Data ruim", "de": "2027-13-01"}, 7]` →
`["Oi"]`; mesmo arquivo com `today = "2026-12-20"` → `["Oi", "Fim"]`; com `"2027-02-01"` →
`["Oi", "Depois"]`. Tela: `news_path` = arquivo que não existe → `news_strip.visible == false` e
nenhum erro; arquivo `{"format": 1, "itens": [{"texto": "Oi"}, {"texto": "Tchau"}]}` →
visível, `news_label.text == "Oi"`; arquivo inválido → invisível. `data/novidades.json` do jogo
existe e tem `format` 1.

**P51-11 · Loja e Passe**
`shop_override = -1` (sem a opção no projeto) e `= 0`: `shop_btn` e `pass_btn` existem com
`visible == false`; botões visíveis de `bottom_bar` == `["Jogar", "Guardiões"]`; nenhum nó
visível da Início com `Loja`, `Passe`, `R$` ou `compra`. `shop_override = 1`, `open_home()`:
`["Jogar", "Guardiões", "Loja", "Passe"]`, cada um ≥ 72×72 em 720×1280 e 720×1600; tocar
`Loja` → `msg_label.text == "Em breve."`, `app.current == "home"`, `to_dict()` igual; idem
`Passe`.

**P51-12 · Navegação de cada botão**
Perfil novo, desktop (`feature_check` falso), arte ligada. Botões visíveis na ordem da árvore
(textos): `["", "Continuar", "Desafio do Dia", "Modo Infinito", "", "", "", "Configurações",
"Sobre o jogo", "Sair", "Jogar", "Guardiões", ""]` (Caramelo, 3 cartas e som sem texto; sem arte
o último é `Som: ligado`). Cada um: `Caramelo` → continua em `home`, `caramelo_reacting`;
`Continuar` → `game` (`c1-01`); `Desafio do Dia` → `game`; `Modo Infinito` → `home` com
`Vença A Mata na campanha para abrir o Modo Infinito.` em `msg_label` (e em `infinite_label`);
carta → `guardians` com carta; `Configurações` → `settings`; `Sobre o jogo` → `about`; `Sair` →
`quit_handler` chamado 1 vez; `Jogar` → `chapters`; `Guardiões` → `guardians` com `card_gid ==
""`; som → `settings.mudo` alterna e salva. De cada tela, `go_back()` volta a `home` (do jogo do
`Continuar`, como hoje: `levels` → `chapters` → `home`).

**P51-13 · Topo**
`coins = 125`, `hints = 4`, fragmentos saci 7, iara 3, mula 5. Com arte: `coins_label.text ==
"125"`, `hints_label.text == "4"`, `frags_label.text == "15"`; sem arte: `Moedas: 125`, `Dicas:
4`, `Fragmentos: 15`. `launch_override = 1` → `10`. `fragment_total({}, ids) == 0`.

**P51-14 · Caramelo e reação ao toque**
`Sfx.spy = true`. Com arte: `caramelo_view.texture.atlas.resource_path ==
Kit.catalog().texture_path("caramelo")`; região em `caramelo_t = 0` ≠ região depois de
`advance_caramelo(0.125)` (quadro 1). `poke_caramelo()` → `caramelo_reacting`, 1
`voz_caramelo` no `spy_log`; outro `poke_caramelo()` logo depois → ainda 1; `advance_caramelo`
até passar `anim_duration("caramelo", "comemora")` → `caramelo_reacting == false` e o atlas de
novo é o `caramelo_idle_v3.png`. Sem arte: nenhum `TextureRect` com textura de
`res://assets/sprites/` na Início; `caramelo_plain` visível com a letra `C`; `poke_caramelo()`,
`advance_caramelo(0.3)` → `caramelo_plain.scale.x ≈ 1.12`; `advance_caramelo(0.4)` → escala 1,
não reagindo; 1 `voz_caramelo`. Com `settings.mudo`: 0 vozes. Ligar a arte em Configurações e
voltar: `caramelo_view` existe e `caramelo_plain == null`.

**P51-15 · Tamanhos**
720×1280 e 720×1600, perfil do P51-06 no Teste com Debug, `msg_label` com `Fase 101 do Infinito:
vença O Rio na campanha para seguir.`, novidade de 80 letras e `shop_override = 1` (todos os
opcionais): todo `Button` visível ≥ 72×72; todo nó visível de `Kit.frame` dentro da tela
(`get_global_rect()` com x ≥ 18, fim x ≤ 702 e fim y ≤ altura − 18); `continue_label`,
`daily_label`, `infinite_label` com `get_line_count() == 1`; `news_label` e `msg_label` com ≤ 2
linhas; `hero_row.size.y ≥ 200` nas duas e maior em 720×1600.

**P51-16 · Nada muda fora da interface**
`profile.gd`, `economy.gd`, `daily.gd`, `infinite.gd`, `energy.gd`, `scripts/rules*.gd`,
`game_screen.gd`, `settings_screen.gd` sem diferença no diff; goldens e hash de `determinism`
iguais; os testes da 9.13 que "não mudam" passam sem edição; a Galeria com `card_tile.gd` passa os
P48-01..P48-16 sem mudança.

## 10. Mapa em trilha (P52) — textos

A especificação da tela (estados, portão, token, rolagem, `data/mapa.json`, arte, testes) está na
PROGRESSAO §23; aqui ficam só os textos, com o mesmo padrão da 9.12. Escrito em 2026-12-16.
Regras: português do Brasil, sem emoji, nenhum texto dentro de imagem, nenhum nome de lugar ou
capítulo escrito à mão no código (vem de `LevelLoader.game_chapters()`), nenhuma linha desta seção
começa com pipe + espaço + crase (o `test_clareza` lê só a §2). Nenhum texto novo cita O Interior,
loja, preço ou data.

### 10.1 Textos (lista final)

| Onde | Texto exato | Novo? |
| --- | --- | --- |
| Título da tela (cabeçalho) | Trilha | novo |
| Faixa do capítulo aberto | `Cap. <b> · <nome>\n<D>/<T> fases · <S>/<3T> ★` (ex.: `Cap. 1 · A Mata\n7/20 fases · 18/60 ★`) | já existe (botão da tela Capítulos) |
| Faixa do capítulo fechado | `Cap. <b> · <nome>\nbloqueado` · `Cap. <b> · <nome>\n★ <X>/<Y> para abrir` (§17.4) | já existem |
| Treino (pé da trilha) | `Treino\n<D>/10 fases · <S>/30 ★` (§21.2) | já existe |
| Sandbox (cabeçalho, só Debug) | Sandbox | já existe |
| Nó | o número da fase (`1` a `20`); estrelas: com arte, as 3 do kit; sem arte, `Kit.stars_text` (`★★☆`, `☆☆☆`) | já existem |
| Marco (fases 5, 10, 15) | `<S>/<M> ★` (ex.: `12/15 ★`) | novo |
| Placa do portal com capítulo vencido | `A mata está a salvo!` · `O rio está a salvo!` · `O interior está a salvo!` (o `win` de cada capítulo) | já existem |
| Placa do portal preso pela chave | `★ <X>/<Y>` (ex.: `★ 40/50`) | novo |
| Placa do fim da trilha no lançamento | Em breve. (com o `win` de O Rio na linha de cima quando `c2-20` está vencida) | já existe (P51, 9.10) |
| Toque em nó bloqueado ou portal fechado | Vença as fases anteriores para abrir. | novo |
| Toque em nó ou portal preso pela chave | `Faltam <N> ★ em <capítulo b − 1> para abrir <capítulo b>.` (§17.4) | já existe |
| Botão "Fase atual" sem arte (com arte é só a pata) | Fase atual | novo |
| Botão do resultado de fase de capítulo (era `Lista de fases`) | Trilha | novo |
| Botão do resultado no Treino e no Sandbox | Lista de fases | já existe |

Textos que **não** aparecem na trilha: `Capítulos` (a tela sai), `Protótipo`, `Treino de equipe`,
qualquer frase de introdução de capítulo (a proposta C §4.2 fica para o P52b, com aprovação do
Marco), `Capítulo aberto: <nome>!` (continua só no resultado, §17.4).

### 10.2 Tamanhos (720×1280 e 720×1600; largura lógica 720)

| Peça | Fonte | Caixa | Maior texto | Cabe |
| --- | --- | --- | --- | --- |
| Faixa do capítulo | 26 (`CardTitle`; `GoldLabel` no capítulo do token), 2 linhas | 480×100 | `Cap. 3 · O Interior` (19) / `20/20 fases · 60/60 ★` (21) | 1 linha cada |
| Treino | 22, 2 linhas | 320×100 | `10/10 fases · 30/30 ★` (21) | 1 linha cada |
| Número do nó | 34 (`prova` 40) | disco 104 (144) | `20` | sim |
| Marco | 18 | placa 72×36 | `45/45 ★` (7) | 1 linha |
| Placa do portal | 22 (`CardText`), até 2 linhas | 240 de largura | `O interior está a salvo!` (24) | até 2 linhas |
| Mensagem (`msg_label`) | 22 (`MsgLabel`), até 2 linhas | largura da coluna (684) | `Faltam 40 ★ em O Rio para abrir O Interior.` (44) | 1 linha |
| Fase atual (sem arte) | 22 | 160×72 | `Fase atual` (10) | 1 linha |

Todo `Button` visível ≥ 72×72 (`Kit.TOUCH`); nós ≥ 104×104. Os testes P52-11 e P52-13
(PROGRESSAO §23.14) conferem os textos desta lista; um texto novo aqui só entra com caso de
teste.

## 11. Verso da carta (P43) — textos

Escrito em 2026-12-18 (P43, C1). **Só texto**: a tela que mostra o verso é a do P44 ou de um
P48b (D5 do PROGRESSAO §22.12, ainda sem decisão). Regras: PROGRESSAO §20 (com a §22 por cima),
§20.8 (feitos) e RULES 3.3. Nenhuma linha desta seção começa com pipe + espaço + crase (o
`test_clareza` lê só a §2). Português do Brasil, sem emoji.

### 11.1 Partes do verso, de cima para baixo

1. **Habilidade**: a frase da tabela 11.2 (o que muda nas Provas, únicas fases em que o Poder do
   guardião muda; PROGRESSAO §20.5). Curupira, ET e Cuca (e, no sandbox, Caipora e Boi-bumbá):
   `O golpe do <Nome> é o mesmo em toda categoria.` (`da` com `article == "a"`). É o texto do
   §22.10, que substitui o "a mesma em todo nível" do §20.5: com o M1 e a §22 não existe mais
   Nível de guardião.
2. **Feitos**: 3 linhas (bronze, prata, ouro), textos da 11.3. Ganho: `✓ <texto>`; não ganho:
   o texto em `TEXT_SOFT`. Bronze é sempre `Vencer com <o/a> <Nome>.`
3. **Álbum** (só Caramelo): `Álbum: <k>/<N> parcerias`, `N` = guardiões de
   `Econ.visible_guardians()` menos o Caramelo (11 no build completo, 8 no lançamento, 12 depois
   do P64); abaixo, os nomes dos parceiros já ganhos na ordem fixa.
4. **Posse** (uma linha): dono `Seu`/`Sua`; pago não comprado `Emprestado`/`Emprestada`;
   bloqueado não pago `Bloqueado`/`Bloqueada`; Caipora e Boi-bumbá `Temporada · só sandbox`
   (gênero pelo `article`).

### 11.2 Frase da habilidade (≤ 70 caracteres)

| Guardião | Frase |
| --- | --- |
| Caramelo | Na Prova, o latido tira o Poder da fase; o Bateu continua 1. |
| Saci | Na Prova, cada raio do redemoinho tira o Poder da fase. |
| Iara | Na Prova, afoga com o dobro do Poder; quem está colado leva o Poder. |
| Curupira | O golpe do Curupira é o mesmo em toda categoria. |
| Batatão | Na Prova, a bola de fogo tira o Poder da fase de cada invasor. |
| Boitatá | Na Prova, a trilha queima com o dobro do Poder da fase. |
| Cobra Grande | Na Prova, o aperto tira o Poder da fase; o puxão não fere. |
| Boto | Na Prova, o encantado bate com o Poder da fase. |
| Galafuz | Na Prova, o fogo no rio tira o Poder da fase. |
| Mula sem Cabeça | Na Prova, a investida tira o Poder da fase; o fogo no chão tira 1. |
| Lobisomem | Na Prova, ataca com o Poder da fase; à noite, o triplo. |
| Mãe-de-Ouro | Na Prova, finaliza quem tem vida até o Poder da fase. |
| ET de Varginha | O golpe do ET de Varginha é o mesmo em toda categoria. |
| Cuca | O golpe da Cuca é o mesmo em toda categoria. |
| Caipora (sandbox) | O golpe da Caipora é o mesmo em toda categoria. |
| Boi-bumbá (sandbox) | O golpe do Boi-bumbá é o mesmo em toda categoria. |

### 11.3 Feitos (prata e ouro; ids e condição exata na PROGRESSAO §20.8)

| Guardião | Prata | Ouro |
| --- | --- | --- |
| Caramelo | Fazer um invasor bater. | Juntar 3 parcerias no Álbum. |
| Saci | Derrubar um drone com o redemoinho. | Derrubar 3 invasores num redemoinho. |
| Iara | Afogar e derrubar um invasor. | Afogar quem caiu no rio. |
| Curupira | Deixar um invasor tonto. | Deixar invasores tontos 2 vezes. |
| Batatão | Acertar alguém depois do ricochete. | Derrubar um drone depois do ricochete. |
| Boitatá | Derrubar um invasor na trilha em chamas. | Derrubar na trilha quem já tinha andado. |
| Cobra Grande | Puxar um invasor para o rio. | Puxar e ver a Iara ou o Galafuz derrubar. |
| Boto | Encantar um invasor. | Derrubar 2 invasores num encanto. |
| Galafuz | Acertar alguém no rio sujo. | Acertar 3 invasores de uma vez. |
| Mula sem Cabeça | Fazer um invasor queimar no fogo. | Derrubar um invasor no fogo. |
| Lobisomem | Vencer à noite com o Lobisomem. | Derrubar 3 invasores num ataque. |
| Mãe-de-Ouro | Achar ouro. | Achar 3 ouros numa fase. |
| ET de Varginha | Soltar um invasor. | Soltar um invasor onde ele se machuca. |
| Cuca | Virar um invasor em sapo. | Derrubar um sapo. |
| Caipora (sandbox) | Derrubar o marcado. | Derrubar o marcado com o golpe +1. |
| Boi-bumbá (sandbox) | Chamar alguém pra dançar. | Fechar a festa: o último golpe é de um par. |

Feitos do ET, da Caipora e do Boi-bumbá são gravados mas não pagam fragmento (não estão em
`GUARDIAN_ORDER`) e, enquanto eles só existirem no sandbox, nunca são ganhos (o sandbox não grava).

### 11.4 Carta grande do P48 a partir do P43b (M1)

Linha de dados `Fragmentos F` (bloqueado não pago `Fragmentos F/10`), sem `Nv` nem `Poder`; sai o
1º botão `Evoluir (C)`/`Máximo` da tabela do §8.3 (o dono fica com `Subir estrela (C)`/
`Ultimate`); a mensagem do Modo Teste vira `Modo Teste: só consulta.` (PROGRESSAO §12). Os casos
P48-07 e os que esperam `["Evoluir (25)", "Subir estrela (10)"]` são reescritos no P43b, sem
apagar caso (DECISOES 2026-12-18).

## 12. Guia da primeira partida (P67)

Só interface. **Nenhuma regra muda**: `Rules.resolve`, `scripts/rules*.gd`, goldens, hash de
`determinism`, Poder e `Economy.rewards_for` ficam intocados. **Nenhum texto novo**: o guia é só
desenho (contorno que pulsa); quem fala é a dica da fase (§12.7) e as mensagens de hoje.
**Nenhum campo novo no perfil**: o guia lê as estrelas que já existem. Escrito em 2026-12-21,
conferido contra `scripts/ui/game_screen.gd` do `main` (`select`, `tap_cell`, `_place_selected`,
`drag_from_hand`, `_on_clear`, `retry`, `_records`).

### 12.1 Contratos (nomes fixos; código em inglês)

- `scripts/ui/first_guide.gd` (`extends RefCounted`, só `static`, puro):
  - `const LEVEL_ID := "c1-01"`, `const GID := "caramelo"`.
  - `const PERIOD := 1.4` (s, um pulso), `const LOW := 0.2`, `const HIGH := 0.7` (ficha, Caramelo
    no tabuleiro, RESOLVER), `const CELL_HIGH := 0.45` (casas: mais fraco, porque são muitas).
  - `campaign_stars(stars: Dictionary, campaign_ids: Array) -> int` = soma de
    `int(stars.get(id, 0))` para cada id de `campaign_ids`.
  - `active(level_id: String, context: String, testing: bool, stars: Dictionary,
    campaign_ids: Array) -> bool` = `level_id == LEVEL_ID` **e** `context == "campaign"` **e**
    `not testing` **e** `campaign_stars(stars, campaign_ids) == 0`. `context` ∈ `"campaign"`,
    `"treino"`, `"sandbox"`, `"infinite"`, `"daily"`, `"daily_saved"`.
  - `step(on: bool, placed: bool, touched: bool) -> String`: `""` se `not on`; senão `"board"` se
    `placed`; senão `"cells"` se `touched`; senão `"hand"`.
  - `cells(level: Dictionary, placements: Array) -> Array`: todas as casas `Vector2i` (ordem de
    leitura: y, depois x) com `Rules.placement_error(level, placements, GID, c, i) == ""`, onde
    `i` = índice do Caramelo em `placements` ou -1.
  - `alpha(t: float, high: float) -> float` = `LOW + (high − LOW)·(0,5 − 0,5·cos(2π·t / PERIOD))`
    (começa fraco em t = 0, pico em t = 0,7, volta em 1,4).
- Tela de jogo (`game_screen.gd`): `guide_step: String`, `guide_touched: bool`,
  `guide_cells: Array`, `guide_layer` (`Control` por cima de tudo, fora da coluna,
  `mouse_filter = IGNORE`, sem fundo), `guide_rects() -> Array` (os `Rect2` **globais** que pulsam
  agora; `[]` quando nada pulsa).

### 12.2 Quando aparece

Na tela de jogo, `context`:
- `"campaign"`: aberta por `start_level` (ou `next_level`), fase de `book ≥ 1`, sem sandbox;
- `"treino"`: `book == 0`; `"sandbox"`: `app.is_sandbox(level_index)`;
- `"infinite"`, `"daily"`, `"daily_saved"`: `infinite_mode`, `daily_mode`, `daily_saved`.

`campaign_ids` = ids de `app.levels` com `book ≥ 1` (sem sandbox). `testing` = `app.testing()`.
`stars` = `app.profile.stars`.

- **Liga** só na `c1-01`, na Progressão, enquanto **nenhuma fase dos capítulos 1 a 3 tem
  estrela**. Estrela do Treino (`p01`–`p10`) **não conta**: o pedido diz "na campanha", e o Treino
  é fora do caminho principal (PROGRESSAO §21); quem fez o Treino vê o pulso uma vez, sem
  prejuízo. Modo Debug (Progressão) segue a mesma regra.
- **Nunca** em outra fase, no Treino (inclusive `p01`), no sandbox, no Infinito, no Desafio do Dia
  (nem no painel de já jogado) e no **Modo Teste** (lá a vitória não grava estrela, `_records()`
  é falso, e o guia nunca sumiria).
- `active(...)` é recalculado em todo `_refresh()`. Como a vitória grava a estrela antes de abrir
  o Resultado, **depois da primeira vitória o guia nunca mais volta**: nem em `Tentar de novo`,
  nem ao reabrir a `c1-01`. Qualquer vitória serve (na `c1-01`, toda vitória dá ≥ 1★).

### 12.3 Os três passos (um por vez)

`guide_step = FirstGuide.step(on, placed, guide_touched)`, com `on = active(...)` e
`placed = placement_index("caramelo") >= 0`.

| Passo | `guide_step` | O que pulsa (`guide_rects()`) | Alfa de pico |
| --- | --- | --- | --- |
| (a) | `"hand"` | a ficha do Caramelo na mão: `hand_buttons["caramelo"]`, retângulo crescido 4 px | `HIGH` |
| (b) | `"cells"` | **todas** as casas de `guide_cells = FirstGuide.cells(level, board.placements)`, uma por casa, retângulo da casa encolhido 8 % | `CELL_HIGH` |
| (c) | `"board"` | a casa do Caramelo (retângulo da casa encolhido 4 px) **e** `resolve_btn` (crescido 4 px), juntos, mesma fase | `HIGH` |

- **`guide_touched`** vira `true` quando o jogador toca a ficha (`select(gid)`: é chamado só pelo
  botão da mão). Apertar a ficha para um possível arrasto (`_hand_down`) não conta sozinho.
  Volta a `false` ao abrir a fase (`_show_level`) e em `Limpar`. Nada mais muda esse valor.
- Na abertura o Caramelo **já vem selecionado** (`_rebuild_hand`), mas o passo é (a): o guia
  ensina o gesto, não o estado. Quem toca direto numa casa (ou arrasta da mão) posiciona e pula
  para (c); o guia nunca exige seguir a ordem.
- Girar (toque no Caramelo posicionado) e arrastar o posicionado para outra casa mantêm (c).
- (c) mostra os dois juntos porque o latido já sai virado para a melhor direção (`_best_dir`):
  girar é opcional e o RESOLVER não pode esperar um giro.
- **Nunca aponta a solução**: em (b) pulsam todas as casas livres, com o mesmo alfa no mesmo
  instante; nenhuma casa é diferente das outras. Na `c1-01` (sem pedra, 2 lenhadores) são 34
  casas, das quais 3 são soluções.

### 12.4 Voltar um passo

| O que o jogador faz | Passo depois |
| --- | --- |
| Aperta Limpar | (a): tudo como ao abrir a fase (tira o Caramelo, `guide_touched = false`) |
| Tira o Caramelo do tabuleiro com outro guardião selecionado (na `c1-01` não acontece: a mão só tem ele) | (b) se já tinha tocado a ficha; senão (a) |
| Derrota → `Tentar de novo` (o posicionamento fica, como hoje) | (c) |
| Derrota → `Ver passo a passo` | escondido durante o passo a passo; (c) ao sair dele |
| Sai da fase e volta (sem vitória) | (a) |
| Vitória (qualquer) | nenhum, para sempre (§12.2) |

### 12.5 Quando fica escondido (o passo continua o mesmo)

`guide_rects() == []` enquanto: resolve (`busy`), passo a passo (`stepping`), Resultado aberto
(`overlay.visible`), painel de dicas aberto (`hint_panel.visible`). No passo (b), também enquanto
a marca da Dica estiver no tabuleiro (`board.hint` não vazio): a Dica já diz onde, e duas marcas
pulsando confundem. Os balões (`goal_popup`, `card_bubble`) **não** escondem o guia. Desde o
P68 nenhum balão cobre casa, mão nem RESOLVER (§7.7), então nenhum retângulo de `guide_rects()`
fica embaixo de um balão aberto, em nenhum passo.

### 12.6 Como pulsa (e o que não faz)

- Só **contorno**, sem preenchimento: linha de 4 px (3 px nas casas), cor `Token.CREAM`, alfa
  `FirstGuide.alpha(t, pico)`, com `t` = segundos desde a última troca de passo (volta a 0 a cada
  troca). Diferente da marca da Dica (amarela, com preenchimento, `board.gd` `_draw_hint`): o
  jogador não confunde as duas.
- Desenho por código (sem arte nova), igual com arte ligada e desligada.
- **Não bloqueia toque**: `guide_layer` e tudo dentro dele com `mouse_filter = IGNORE`; nenhum
  `Button`; `screen_pressed`, `select`, `tap_cell`, `drag_from_hand` e os balões fazem
  exatamente o que fazem sem o guia.
- **Não escurece**: nenhum retângulo de cor cobrindo a tela; só os contornos da tabela de 12.3.
- **Não muda layout**: `board.size`, mão e botões iguais com e sem guia.
- Telemetria, perfil (`to_dict()`), arquivo salvo e recompensa: nada muda.

### 12.7 Textos confirmados (designer, 2026-12-21)

| Onde | Campo | Texto | Caracteres |
| --- | --- | --- | --- |
| c1-01 | `hint` | `Toque no Caramelo, depois numa casa. Toque nele de novo para girar.` | 67 |
| c1-03 | `name` | `Todo mundo pra água!` | 20 |
| c1-03 | `hint` | `O latido joga na água. A Iara afoga quem caiu no rio.` | 53 |
| c1-03 | `meta.teaches` | `Combo: o latido empurra para o rio e a Iara afoga quem caiu` | 59 |

Nenhuma linha desta seção começa com pipe + espaço + crase (o `test_clareza` conta essas linhas
como cartões, §2.1).

- `c1-01`: igual à `p01` (pedido do Marco). Confere com o jogo: na `c1-01` a mão só tem o
  Caramelo, então ele continua selecionado depois de posicionado e o segundo toque gira
  (`tap_cell`). Sai a dica antiga (`O latido empurra todo mundo da linha. Alinhe os
  lenhadores!`); o `teaches` (`O latido empurra e acerta todos na linha`) continua.
- `c1-03`: os três ficam como no pedido. Dica sem posição, ≤ 90 caracteres (cap1, decisão 6);
  "joga na água" é o que acontece (o latido empurra 1 casa e o grileiro cai no rio, `splash`) e
  "afoga" é a palavra do cartão da Iara (§2). O `meta` numérico é recalculado pelo
  `level-designer` com a ferramenta.

### 12.8 Casos de teste (P67, guia)

Perfil novo = `Profile.fresh` + `open_due_chapters` (`liberadas = [p01, c1-01]`, `stars = {}`),
Progressão, 720×1280 e 720×1600. `c1-01` = mapa vazio, lenhadores em (1,1) e (1,3), mão
`[caramelo]`.

**G-01 · Puro**: `campaign_stars({}, ids) == 0`; `campaign_stars({"p01": 3}, ["c1-01"]) == 0`;
`campaign_stars({"c1-02": 1}, ["c1-01", "c1-02"]) == 1`. `active("c1-01", "campaign", false, {},
ids)` verdadeiro; falso com `"treino"`, `"sandbox"`, `"infinite"`, `"daily"`, `"daily_saved"`,
com `testing = true`, com `level_id = "c1-02"` ou `"p01"`, e com `{"c1-01": 1}`. `step(false, *, *)
== ""`; `step(true, true, *) == "board"`; `step(true, false, true) == "cells"`; `step(true, false,
false) == "hand"`. `alpha(0, HIGH) == LOW`; `alpha(0.7, HIGH) == HIGH`; `alpha(1.4, CELL_HIGH) ==
LOW` (±0,001). Mesma entrada = mesma saída.

**G-02 · Abre no passo (a)**: perfil novo, `play_level(c1-01)`: `selected == "caramelo"`,
`guide_step == "hand"`, `guide_rects()` = 1 retângulo que contém
`hand_buttons["caramelo"].get_global_rect()` e cabe nele crescido 4 px.

**G-03 · Passo (b): todas as casas**: `select("caramelo")` → `guide_step == "cells"`,
`guide_cells.size() == 34`, igual à lista de casas com `placement_error == ""` (ordem de
leitura); contém as 3 casas das soluções de Poder 1 (`Rules.solve`) **e** pelo menos uma casa
que não é solução; `guide_rects().size() == 34`, um por casa.

**G-04 · Passo (c) e giro**: `tap_cell((1,0))` → `guide_step == "board"`, `guide_rects()` = 2
retângulos (casa (1,0) e `resolve_btn`). `tap_cell((1,0))` de novo → o Caramelo gira (mensagem
`Caramelo virou para …` de hoje) e o passo continua `"board"`.

**G-05 · Pula passo**: perfil novo, sem tocar a ficha, `tap_cell((1,4))` → `"board"`. Com
`arrastar` ligado, `drag_from_hand("caramelo", (1,5))` → `"board"`; arrasto solto fora do grid →
passo não muda.

**G-06 · Voltar**: no passo (c), `Limpar` → `guide_step == "hand"`, `guide_touched == false`,
`board.placements == []`. Derrota (Caramelo em (0,0): nenhuma direção acerta), `retry()` →
`"board"`. `Ver passo a passo` → `guide_rects() == []` durante; ao sair, 2 retângulos. Sair da
fase e reabrir → `"hand"`.

**G-07 · Some na 1ª vitória**: vencer com o Caramelo em (1,0) para baixo → antes do Resultado,
`stars["c1-01"] ≥ 1`; com o Resultado aberto `guide_rects() == []`; `retry()` → `guide_step ==
""`; `play_level(c1-01)` de novo → `""`.

**G-08 · Ausente fora da regra**: `guide_step == ""` e `guide_rects() == []` em: `c1-02` (perfil
com `c1-01` vencida), `c1-03`, `p01` (perfil novo), sandbox, Infinito fase 1, Desafio do Dia,
painel de já jogado, `c1-01` no Modo Teste, `c1-01` com `stars = {"c1-02": 1}` (Debug). `c1-01`
com `stars = {"p01": 3}` (Treino feito, campanha sem estrela) → `"hand"`.

**G-09 · Não consome toque**: `guide_layer.mouse_filter == IGNORE` e todo descendente também;
nenhum `Button` dentro dele. Mesmo roteiro (tocar a ficha, tocar (1,4), girar, RESOLVER) na
`c1-01` com o guia ligado (perfil novo) e com o guia desligado (mesmo perfil no Modo Teste, ou
`stars = {"c1-02": 1}`): mesmas `board.placements`, `selected`, `msg_label.text`,
`card_bubble.visible` e o mesmo `Rules.resolve` a cada passo.

**G-10 · Não escurece nem mexe no layout**: em cada passo, todo retângulo de `guide_rects()` está
dentro do alvo da tabela 12.3 (ficha, casas, `resolve_btn`), nenhum tem o tamanho da tela;
`board.size`, `hand_scroll.size` e `resolve_btn.size` iguais com e sem guia.

**G-11 · Escondido sem mudar o passo**: durante `resolve()` (`busy`) e com `hint_panel` aberto,
`guide_rects() == []` e `guide_step` igual ao de antes. No passo (b), usar a Dica (`board.hint`
preenchido) → `guide_rects() == []`; posicionar na casa da Dica → `"board"` com 2 retângulos.

**G-12 · Nada no perfil**: `to_dict()` depois de abrir a `c1-01`, tocar a ficha e sair é igual ao
de antes; depois de vencer, difere só pelo que `record_result` já grava hoje (estrelas, moedas,
fragmentos, `liberadas`). Nenhuma chave nova no arquivo salvo.

## 13. Celular de verdade (P71)

- **Área segura:** `main.measure_safe_area()` lê `DisplayServer.get_display_safe_area()` e guarda em
  `Kit.safe_insets` (unidades da interface); cada tela afasta o conteúdo do recorte da câmera e da barra
  de gestos (`Kit.safe_margin`, `Kit.keep_safe`). O fundo continua até a borda. Sem recorte nada muda:
  720x1280 e 1080x2400 ficam iguais ao P70b.
- **Arrastar** começa ligado (toque-toque continua valendo). Soltar fora do tabuleiro devolve à mão.
- **Trilha:** os fundos vizinhos se misturam em 300 px (`shaders/band_blend.gdshader`) no lugar da
  emenda reta com névoa.
- **Carta:** máscara da janela e medidas vêm prontas (`tools/bake_cards.gd`, `data/cartas_medidas.json`,
  `moldura_janela.png`). Trocou uma moldura: rodar `bash tools/godot.sh cartas`; `--check` acusa carta velha.
- **Sobre o jogo:** créditos finais, `Privacidade` e `Licenças` com leitor próprio; o Voltar fecha o leitor
  antes da tela. O texto de privacidade é `scripts/ui/legal_texts.gd` e a página pública
  `docs/loja/politica_privacidade.html` precisa dizer o mesmo (testado).
- **Texto flutuante:** `Trilha em chamas!` sai uma vez por evento, no meio do trecho.
- Testes: `tests/test_versao_loja.gd`.
