# Desafio do Dia — offline (P18)

Especificação de `scripts/daily/daily.gd` e da interface do Desafio do Dia. Fonte única da
verdade para o `test-writer` e o `dev-gdscript`. Só o `designer-regras` edita este arquivo.
Já existem (não mudam aqui): `tools/generate_daily.gd` (formato de `data/daily/<AAAA>.json`
no cabeçalho dele), `scripts/daily/calendar.gd` (calendário puro) e
`LevelLoader.load_daily(date_str)`. Regras do tabuleiro: `docs/RULES.md`. Perfil e moedas:
`docs/PROGRESSAO.md` (o perfil passa para a versão 2 por causa deste arquivo, §9 de lá).

Tudo em `daily.gd` é **determinístico** e **sem `Time`**: a data entra sempre como texto
`"AAAA-MM-DD"`. Só `scripts/main.gd` lê o relógio (seção 7).

---

## 1. Constantes (`daily.gd`)

| Constante | Valor | Uso |
| --- | --- | --- |
| `POWER` | `1` | Poder igualado: todo guardião do desafio age em Poder 1, sempre |
| `COINS_PER_STAR` | `Economy.COINS_PER_STAR` (10) | moedas por estrela no desafio (seção 5) |
| `SITE` | `"gamedevm.com"` | rodapé do compartilhamento |
| `GUARDIAN_EMOJI` | tabela da seção 3.1 | um emoji por guardião |

`Calendar` = `preload("res://scripts/daily/calendar.gd")` (`EPOCH = "2027-01-01"`).

## 2. A fase do dia — `level_for(date_str: String) -> Dictionary`

Mesma data = mesma fase, para todo jogador (a fase vem do arquivo gerado, não é sorteada no
aparelho). Checagens nesta ordem; erro = `{"error": <texto exato>}` (+ `"detail"` no 3):

1. Data inválida (`Calendar.is_valid` falso): `Data inválida.`
2. `date_str < Calendar.EPOCH`: `O Desafio do Dia começa em 01/01/2027.`
3. `LevelLoader.load_daily(date_str)` devolveu erro (ano sem arquivo ou dia não gerado):
   `Ainda não há desafio para DD/MM/AAAA. Atualize o jogo.` (data do pedido, com zeros);
   `"detail"` = o `error` do carregador (para log, não aparece na tela).
4. Senão: devolve a fase de `load_daily` **sem mudar nada** (tem `id` `d<data>`, `date`,
   `weekday`, `n`, `daily: true`, `hand` de 3 na ordem de ação, `par` 2 ou 3, `period`).

O desafio **não lê o perfil**: guardião bloqueado ou evoluído na campanha não muda nada;
todos os 3 da mão estão disponíveis e agem em `POWER`.

## 3. Resultado e compartilhamento

### 3.1 Emoji de cada guardião (tabela fixa)

Um code point cada, sem seletor de variação (U+FE0F) e sem ZWJ:

| Guardião | Emoji | Code point |
| --- | --- | --- |
| `caramelo` | 🐕 | U+1F415 |
| `saci` | 🌀 | U+1F300 |
| `iara` | 🧜 | U+1F9DC |
| `curupira` | 👣 | U+1F463 |
| `batatao` | 🔥 | U+1F525 |
| `boitata` | 🐉 | U+1F409 |
| `cobra` | 🐍 | U+1F40D |
| `boto` | 🐬 | U+1F42C |
| `galafuz` | ✨ | U+2728 |
| `mula` | 🐴 | U+1F434 |
| `lobisomem` | 🐺 | U+1F43A |
| `mae_de_ouro` | 💰 | U+1F4B0 |
| `cuca` | 🐸 | U+1F438 |

Os 13 são distintos; as chaves são exatamente as de `Economy.GUARDIAN_ORDER`. A linha da **Cuca**
(sapo, confirmado pelo Marco em 2026-12-18) entra no código **junto com o P64**, quando `cuca` entra
no fim de `GUARDIAN_ORDER`; até lá o código tem os 12 de cima. A Cuca nunca aparece no Desafio
(RULES 4.14.14): a linha existe só para `GUARDIAN_EMOJI` continuar cobrindo todo `GUARDIAN_ORDER`
(`tests/test_desafio.gd` caso 18, que não muda). Caipora, Boi-bumbá e ET não estão em
`GUARDIAN_ORDER` e não têm emoji.

### 3.2 `make_result(level: Dictionary, placements: Array) -> Dictionary`

Resolve a tentativa com o Poder igualado. Não altera `level` nem `placements`.
`r = Rules.resolve(level, placements, POWER)`; devolve:

| Chave | Tipo | Valor |
| --- | --- | --- |
| `map` | Array[String] | cópia de `level.map` |
| `placements` | Array | `placements.duplicate(true)` (`{type, cell: Vector2i, dir}`) |
| `win` | bool | `r.win` |
| `stars` | int 0–3 | `Rules.stars(r.win, POWER, placements.size(), level.par)` |
| `combo` | int ≥ 0 | `r.combo` (seção 3.4) |
| `alive` | Array[Vector2i] | casa final de cada invasor de `r.enemies` com `alive == true`, em ordem de leitura (y, depois x) |
| `events` | Array | `r.events` (para a animação) |

### 3.3 `share_text(result: Dictionary, date_str: String) -> String`

Exatamente **9 linhas** separadas por `"\n"`, **sem** `"\n"` no fim. Data inválida → `""`.

```
Caramelo #<n>  <estrelas>  <k> <guardião|guardiões>
<emojis>
<grid linha y=0>
...
<grid linha y=5>
Combo x<c> · jogue em caramelo.app
```

1. **Linha 1**: `Caramelo #` + `n` + **dois espaços** + estrelas + **dois espaços** + `k` +
   espaço + palavra.
   - `n = Calendar.challenge_number(date_str)` (dias desde 2027-01-01 + 1).
   - estrelas = `"★" × stars + "☆" × (3 − stars)` (U+2605 / U+2606), como no título do
     resultado da campanha. Derrota = `☆☆☆` (vitória sempre tem ≥ 1★).
   - `k = result.placements.size()` (guardiões **posicionados**, usados). `k == 1` →
     `1 guardião`; outro valor → `<k> guardiões`.
2. **Linha 2**: os emojis (3.1) dos guardiões posicionados, **na ordem de ação**: ordenados
   por `Rules.order_index(type)` crescente (Curupira, que é passivo, tem índice 0 e vem
   primeiro). Empate (mesmo tipo duas vezes; não acontece no desafio, mão sem repetidos):
   ordem de leitura da `cell`. Sem separador entre emojis. `k == 0` → linha vazia.
3. **Linhas 3–8**: o **mapa inteiro** (6 linhas de 6 emojis, sem separador), linha `y = 0`
   primeiro, `x` da esquerda para a direita, no **estado final**. Para cada casa, o
   primeiro que valer:
   1. tem invasor vivo no fim (`result.alive`, qualquer terreno, inclusive drone): 🟥 U+1F7E5
   2. Pedra `#`: ⬛ U+2B1B
   3. Rio `~` (sujo ou não): 🟦 U+1F7E6
   4. Mata `.` ou Trilha `=`: 🟩 U+1F7E9
   **Guardiões não aparecem** (a casa deles mostra o terreno): o texto não entrega a
   solução, que é a mesma para todos no dia. Pegadas, fogo e rio sujo também não aparecem.
4. **Linha 9**: `Combo x` + `c` + ` · jogue em caramelo.app` (`·` = U+00B7), `c = result.combo`.

A função é pura: só lê `result` e `date_str` (não lê arquivo, perfil nem relógio).

### 3.4 Combo

`c` = o `combo` que `Rules.resolve` já devolve = número de eventos de dano com
`dmg ≥ 1` (`hit`, `drown`, `bump`, `tonto`, `burn`). `shield_block` que absorveu tudo não
conta. É o mesmo número da linha de combo do resultado da campanha (`Combo: 1 golpe.` /
`Combo: N golpes.`; 0 = `Combo: nenhum golpe.`; CARTOES §7.8, P68).

## 4. Sequência (streak) — `update_streak(profile, date_str: String, won: bool) -> Dictionary`

**Sequência = dias seguidos vencendo o desafio.** Campos do perfil (PROGRESSAO §9.1):
`streak`, `best_streak`, `daily_last` (último dia que contou; `""` = nunca).

1. Data inválida → nada muda; `counted: false`.
2. `daily_last != ""` e `date_str <= daily_last` (mesmo dia ou dia anterior, ex.: relógio
   atrasado) → nada muda; `counted: false`. **O mesmo dia nunca conta duas vezes**, nem com
   resultado diferente.
3. Vitória: `streak = streak + 1` se `daily_last != ""` e
   `Calendar.add_days(daily_last, 1) == date_str`; senão `streak = 1`.
   Derrota: `streak = 0` (**derrota zera**).
4. `best_streak = max(best_streak, streak)`; `daily_last = date_str`; `counted: true`.

Devolve `{"counted": bool, "streak": int, "best": int}` (valores depois da chamada).
"Seguido" é pelo calendário (`add_days`): a virada de ano (31/12 → 01/01) e o 29/02 contam
como dias seguidos normalmente. Datas fora dos dias gerados também valem aqui (a função não
lê fases).

**Pulo zera** — `current_streak(profile, today: String) -> int` (o que a tela mostra):
`streak` se `daily_last == today` ou `daily_last == Calendar.add_days(today, -1)`; senão `0`.
O campo `streak` só é corrigido na próxima tentativa (item 3 dá 1 numa vitória depois de um
pulo); a tela nunca mostra uma sequência quebrada.

## 5. Uma tentativa por dia — `record_attempt(profile, date_str: String, result: Dictionary) -> Dictionary`

A tentativa vale no **primeiro toque em RESOLVER** do dia. Sair antes de resolver não gasta.

1. Data inválida, ou `profile.daily.has(date_str)` (já jogou esse dia) → nada muda; devolve
   `{"recorded": false, "coins": 0, "counted": false, "streak": profile.streak, "best": profile.best_streak}`.
2. `text = share_text(result, date_str)`; grava
   `profile.daily[date_str] = {"won": result.win, "stars": result.stars, "combo": result.combo, "text": text}`.
3. `coins = COINS_PER_STAR × result.stars` (0 na derrota; no máximo 30 por dia);
   `profile.coins += coins`. Depois, os **fragmentos** da PROGRESSAO §22.5 (OK-P46, P46b): na
   vitória, 1 por estrela a cada tipo distinto posicionado (no máximo 9 por data), somados ao
   perfil; depois `unlocked = Economy.apply_unlocks(guardians, -1)` (juntou 10, é seu; nunca o
   pago nem os escondidos do lançamento). Derrota: `fragments {}`. Não libera fase.
4. `s = update_streak(profile, date_str, result.win)`.
5. Devolve `{"recorded": true, "coins": coins, "counted": s.counted, "streak": s.streak, "best": s.best, "fragments": fragments, "unlocked": unlocked}`
   (na recusa do item 1, também `"fragments": {}` e `"unlocked": []`; PROGRESSAO §22.5).

6. **Feitos e parcerias** (P43, vale a partir do P43b; PROGRESSAO §20.8): se a tentativa foi
   gravada (`recorded: true`) e `result.win`, a tela chama, depois de `record_attempt`,
   `Profile.record_feats(Feats.evaluate(level, result.placements, result.events, true))`.
   **Feito novo dá fragmentos** ao guardião do feito (bronze 2, prata 3, ouro 5; parceria 2 + 2),
   uma vez por perfil, e pode desbloquear (`apply_unlocks(guardians, -1)`, como no item 3). O
   retorno de `record_attempt` **não muda**. As **estrelas do Desafio continuam dando só o
   fragmento do item 3** (1 por estrela a cada tipo, PROGRESSAO §22.5): a frase antiga do P43
   "estrelas do Desafio continuam sem fragmento" foi substituída pelo OK-P46 (§22 por cima da
   §20). O Desafio **nunca** mostra a `Ajuda: Poder 2` (Poder igualado, §1).

`daily` guarda todos os dias jogados (uma entrada pequena por dia; o texto serve para
copiar de novo). Jogar um dia anterior ao `daily_last` (relógio atrasado) grava a entrada e
as moedas, mas não mexe na sequência (item 2 da seção 4). O jogo é offline e não tenta
impedir quem mexe no relógio.

O desafio **não depende do modo** (Progressão/Teste) nem da evolução (nem da Ajuda, a partir do
P43b): sempre `POWER` e sempre grava (se o perfil não for `read_only`). Não mexe em `stars`/`gold` da campanha.

**Energia** (MD6, PROGRESSAO §19): o Desafio **nunca gasta** (`ENERGY_COST_DAILY = 0`,
confirmado pelo Marco em 2026-12-09).

## 6. Dificuldade (já garantida pelo gerador; aqui só o contrato que os testes conferem)

Mão de 3 distintos; `par` 2 (seg, ter) ou 3 (qua–dom); 1 a 3 soluções em Poder 1 com `par`
guardiões; nada vence com `par − 1`; regras 10.1–10.4 da RULES com teto de 3 soluções. Tier
por dia da semana ISO em `TIERS` de `tools/generate_daily.gd` (seg: par 2, 2 invasores leves
… dom: par 3, 5 invasores de todos os tipos). Arquivo atual: `data/daily/2027.json`, 365 dias,
de 2027-01-01 (`n` 1, sexta) a 2027-12-31 (`n` 365). Os 90 primeiros não mudaram no P71.
**Gerar 2028 antes de 2027-12-31** (`bash tools/godot.sh daily`), senão o Desafio para.

## 7. Interface (sem arte)

- **Botão `Desafio do Dia`** na barra do topo da tela de jogo, ao lado de `Guardiões` (ainda
  não há tela inicial separada; quando houver, o botão vai para ela). Hoje fica na Início; desde
  o P51 é a faixa com o estado do dia (`Novo desafio`, `Feito ★★☆`, fora do período) e o tempo
  até o próximo (CARTOES §9.4). O toque continua sendo o desta seção.
- **Data de hoje**: só `main.gd` lê o relógio: `Time.get_date_string_from_system()` (data
  local do aparelho, `"AAAA-MM-DD"`), passada para `daily.gd`.
- Ao tocar:
  1. `level_for(hoje)` com erro → mostra o `error` na linha de mensagem e fica onde está.
  2. `profile.daily.has(hoje)` → painel `Desafio #<n> · já jogado hoje` com o `text` salvo
     (as 9 linhas), botões `Copiar resultado` e `Voltar`. Não abre o tabuleiro.
  3. Senão abre a fase no tabuleiro. Título em duas linhas: `Desafio do Dia · #<n>` /
     `<dia> DD/MM/AAAA` (`<dia>` = `Calendar.WEEKDAY_NAMES[weekday]`, ex.: `seg 04/01/2027`).
     Faixa do período normal. Some: seletor de modo, `Evolução`, fileira de Nv, ◀ ▶,
     `Recorde`. Linha fixa: `Poder igualado: todos em Poder 1 · uma tentativa.` e
     `3★ = Nv1 com <par> guardião(ões)`. Posicionar, girar e tirar como na campanha.
- **RESOLVER**: `make_result` → `record_attempt` → **salva o perfil antes da animação**
  (fechar o app no meio não devolve a tentativa) → anima `events`.
- **Resultado**: título = estrelas (vitória) ou `Invadiram a vila!` (derrota). Texto, uma
  linha cada: `Desafio #<n> vencido!` ou a linha de sobreviventes; a linha de combo (as duas
  no plural da CARTOES §7.8, P68: `Sobrou 1 invasor de pé.` / `Sobraram N invasores de pé.`,
  `Combo: nenhum golpe.` / `Combo: 1 golpe.` / `Combo: <c> golpes.`);
  `+<coins> moedas` (só se `coins > 0`), com a parte dos fragmentos quando houver
  (`+30 moedas · +3 fragmentos (Iara, Saci)`, mesma forma da campanha; PROGRESSAO §22.7 e
  CARTOES §6); `<Nome> desbloqueado!`/`desbloqueada!` para cada id de `unlocked`; `<Nome> pode
  subir para <Categoria>!` quando cruza o custo (PROGRESSAO §22.7 item 3, também no modo Teste);
  `Sequência: <S> · Melhor: <B>` (`S` =
  `current_streak(profile, hoje)`, `B` = `best_streak`). Botões: `Copiar resultado` e
  `Voltar` (volta à fase da campanha em que estava). Sem `Tentar de novo` e sem `Próxima`.
- **`Copiar resultado`**: `DisplayServer.clipboard_set(text)` com o `text` salvo do dia;
  mensagem `Resultado copiado!`.
- **`Compartilhar`** (P71, só no Android): copia o `text` e abre a folha de compartilhar do sistema
  (`scripts/ui/share.gd`, `ACTION_SEND`, `text/plain`). Fora do Android o botão não aparece; se o
  sistema recusar, fica a cópia e a mensagem `Resultado copiado!`.
- Perfil `read_only`: joga e mostra normalmente; a tentativa fica só na memória (bloqueia
  nova tentativa na mesma sessão); `save_to` já recusa.

## 8. Versão de lançamento (P28, PROGRESSAO §18)

- `LevelLoader.load_daily(date_str)` com `LevelLoader.is_launch()` lê
  `data/daily/<AAAA>_lancamento.json` no lugar de `<AAAA>.json`. Erros e textos iguais (§2).
  Fora do lançamento nada muda e nada lê `*_lancamento.json`.
- **Arquivo** `2027_lancamento.json`: mesmo formato e mesmos dias do `2027.json` (2027-01-01 a
  2027-12-31, `n` 1–365, `id` `d<data>`), mesmas `TIERS` (par, nº de invasores, dificuldade),
  mesmos filtros (1 a 3 soluções em Poder 1, RULES 10.1–10.4, 30 dias sem repetir **dentro do
  próprio arquivo**). Só muda o sorteio:
  1. mão de 3 entre **os 9**: `batatao, boitata, boto, caramelo, cobra, curupira, galafuz,
     iara, saci` (ordem alfabética fixa; Curupira entra, emprestado como todos, §2);
  2. tipos de invasor das tiers de sex–dom = `ALL_ENEMIES` **sem `influencer`**;
  3. período sempre `"dia"` (sem Lobisomem o sorteio do período não acontece, como hoje);
  4. semente da tentativa `_fnv("daily_lancamento:%d:%d" % [day_seed, t])` (fluxo próprio).
- Gerador: `generate_daily.gd` com uma opção `--lancamento` (nome sugerido) e o `--check`
  correspondente, que confere também: mão ⊂ os 9, nenhum `influencer`, `period == "dia"`.
  O `validate` cobre o arquivo do lançamento com essas checagens.
- Compartilhamento, emoji, sequência, uma tentativa por dia e moedas: iguais. O `daily` do
  perfil usa as mesmas chaves de data nos dois builds (trocar de build não apaga histórico).
