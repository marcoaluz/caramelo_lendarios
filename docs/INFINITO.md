# Modo Infinito — offline (P26)

Especificação do bloco de fases do Modo Infinito: curva de dificuldade, gerador
(`tools/generate_infinite.gd`), restrições, recompensa e liberação. Fonte única da verdade
para o `solver-engineer`, o `test-writer` e o `dev-gdscript`. Só o `designer-regras` edita
este arquivo. Regras do tabuleiro: `docs/RULES.md` (nada muda lá). Perfil v4 (seção
`[infinito]`) e tela: `docs/PROGRESSAO.md` §9 e §16.

Ideia: **300 fases geradas no PC por semente**, jogadas em sequência no celular. O aparelho
**nunca gera nem resolve** fase do Infinito: lê o arquivo, inclusive a dica (§5, `meta.example`).

Tudo em `scripts/infinite/infinite.gd` (`Infinite`) é puro e determinístico (sem `Time`, sem
`randi`). O gerador usa só `RandomNumberGenerator` com semente fixa (§4.2).

---

## 1. Constantes (`Infinite`)

| Constante | Valor | Uso |
| --- | --- | --- |
| `SEED` | `1` | semente do bloco que o jogo usa (arquivo `data/infinite/bloco_1.json`) |
| `TOTAL` | `300` | fases do bloco |
| `BAND_SIZE` | `25` | fases por faixa (12 faixas) |
| `COINS_PER_WIN` | `5` | moedas na **primeira** vitória de cada fase (§7) |
| `MAX_SOLS` | `3` | soluções em Poder 1 por fase: 1 a 3 (§4.4) |
| `MARGIN_CAP` | `25` | `margin_cap` de toda fase (RULES 10.4) |
| `MAX_TRIES` | `4000` | tentativas por fase no gerador; esgotou = erro (§4.6) |
| `SOLVE_CAP_S` | `5` | teto de tempo do `solve` completo, aplicado de forma determinística (§4.5) |
| `ROOT` | `"res://data/infinite"` | pasta dos blocos |

## 2. Faixas e curva

Faixa `b = (n − 1) / 25 + 1` (divisão inteira; fase `n` de 1 a 300; faixa de 1 a 12).
**A cada faixa sobe exatamente uma coisa** e nada desce:

| Faixa | Fases | Mão | `par` | Folga (mão − par) | Invasores | Conteúdo (`chapter`) | O que subiu |
| --- | --- | --- | --- | --- | --- | --- | --- |
| 1 | 1–25 | 1 | 1 | 0 | 2 | Mata (1) | — |
| 2 | 26–50 | 1 | 1 | 0 | 3 | Mata (1) | invasores |
| 3 | 51–75 | 2 | 1 | 1 | 3 | Mata (1) | mão (1 sobra) |
| 4 | 76–100 | 2 | 2 | 0 | 3 | Mata (1) | par (sem folga) |
| 5 | 101–125 | 2 | 2 | 0 | 3 | Rio (2) | conteúdo |
| 6 | 126–150 | 3 | 2 | 1 | 3 | Rio (2) | mão |
| 7 | 151–175 | 3 | 2 | 1 | 4 | Rio (2) | invasores |
| 8 | 176–200 | 3 | 3 | 0 | 4 | Rio (2) | par |
| 9 | 201–225 | 3 | 3 | 0 | 4 | Interior (3) | conteúdo |
| 10 | 226–250 | 4 | 3 | 1 | 4 | Interior (3) | mão |
| 11 | 251–275 | 4 | 3 | 1 | 5 | Interior (3) | invasores |
| 12 | 276–300 | 4 | 3 | 1 | 6 | Interior (3) | invasores |

- **Mão** e **invasores** são exatos por faixa (não é média): os testes de "curva sem queda"
  conferem que a média por faixa nunca diminui, e aqui ela é constante dentro da faixa.
- **Mão de 4 só a partir da fase 226** (exigência: só depois da 150).
- **Folga** = guardiões da mão além do `par`. Mão sobe com o par parado = aparece um guardião
  que sobra (escolher quem fica de fora); par sobe = a folga some (todos precisam agir).
  "Menos folga de par" é esse segundo passo.
- **Conteúdo** segue os capítulos (Mata → Rio → Interior), tabela §3.

## 3. Conteúdo por faixa

Listas em ordem alfabética fixa (o sorteio nunca lê ordem de Dictionary):

| Conteúdo | Guardiões possíveis (`POOL`) | Guardiões novos (`NEW`) | Invasores possíveis |
| --- | --- | --- | --- |
| Mata (faixas 1–4) | `batatao, boitata, caramelo, curupira, iara, saci` | os 6 | mão de 1: `grileiro, lenhador, turista`; mão ≥ 2: + `trator` |
| Rio (5–8) | Mata + `boto, cobra, galafuz` | `boto, cobra, galafuz` | Mata + `drone, garimpeiro` |
| Interior (9–12) | Rio + `lobisomem, mae_de_ouro, mula` | `lobisomem, mae_de_ouro, mula` | Rio + `influencer` |

Regras fixas (valem para as 300 fases):

1. **Sem ET de Varginha** (`et_varginha` nunca entra em `POOL`) e **sem chefes**.
2. **Curupira entra normalmente** na mão. Quem não o comprou joga com ele emprestado em
   Poder 1 (PROGRESSAO §15.3); como toda fase tem solução em Poder 1, **nenhuma fase do
   Infinito exige pagamento**.
3. Mão sem repetidos, na **ordem de ação** (`Rules.order_index`).
4. **Guardião âncora** (`g1`): o primeiro sorteado, sempre de `NEW` do conteúdo, e sempre
   entre os que **agem** (nunca é o que sobra). Na Mata, com `par == 1`, `g1` não pode ser
   o Curupira (passivo: não fere sozinho). Assim toda fase do Rio usa um guardião do Rio e
   toda fase do Interior usa um do Interior. Leitura **estrita**: nenhuma solução de tamanho
   `par` em Poder 1 vence sem o `g1` (§4.4.7).
5. No máximo 1 de cada: `trator`, `garimpeiro`, `drone`, `influencer` (como no Desafio).
6. `drone` só se `saci` ou `batatao` **age** (RULES 5.3); `garimpeiro` só se o mapa tem rio.
7. **Rio** no mapa só se a mão tem guardião aquático (`iara`, `cobra`, `galafuz`):
   `water [3,6]`, `water_blobs [1,2]`, `enemies_on_river [0,1]`. Sem aquático: sem rio.
   O mínimo de 3 casas vale só no sorteio: o aperto pode trocar rio por pedra (como no
   Desafio), e a conferência cobra apenas o máximo.
8. **Trilha** só se `boitata` está na mão: `trail [3,5]`; se ele age, `enemies_on_trail 1`.
9. Pedras: `rock_density [1,5]` em todas as faixas.
10. **Período**: `"noite"` só se `lobisomem` está na mão, com 1 sorteio (0 = dia, 1 = noite);
    senão `"dia"`. Rio sujo, escudo, fogo e pegadas aparecem só pelos guardiões e invasores
    acima (nenhum terreno novo).

## 4. Gerador (`tools/generate_infinite.gd`)

### 4.1 Uso

```
bash tools/godot.sh infinite <semente> [<n>] [--out <pasta>] [--verbose]
bash tools/godot.sh infinite --check [<semente>]
```

- `<n>` de 1 a 300 (padrão 300): gera as fases 1..n. `--out` (padrão `res://data/infinite`)
  serve aos testes (ex.: `user://teste_infinito`).
- Herda de `tools/generate_daily.gd` (e este de `generate_levels.gd`), como o Desafio:
  `_random_level` (modo construtivo), `_evaluate`, `_tighten`, `_all_placeable`,
  `_key_hash`, `_fnv`, `_ints`. Nada muda nos geradores antigos.

### 4.2 Determinismo

- Fases geradas **em ordem** (n = 1, 2, …). Tentativa `t` da fase `n`: um
  `RandomNumberGenerator` novo com `seed = _fnv("inf:<semente>:<n>:<t>")`.
- Ordem dos sorteios de uma tentativa (fixa): `g1` → resto da mão → quem sobra (se folga 1) →
  invasores (um a um, lista de opções na ordem alfabética, filtrada pelas regras 5–6 do §3) →
  período → mapa e posições (`_random_level`).
- Entrada do gerador = semente + n + fases da campanha + arquivos de `data/daily/` (só para o
  "sem repetição", §4.4.6). Mesma entrada = arquivo **idêntico byte a byte**. A fase `k` não
  depende de `n` (rodar com n = 10 dá as mesmas 10 primeiras fases que n = 300).
- Nenhuma decisão usa relógio (§4.5). O tempo só é medido e impresso.

### 4.3 Uma tentativa

Spec no formato de `generate_levels` (como `_day_spec` do Desafio), com mão, par, invasores e
conteúdo da faixa (§2, §3). `acting` = mão sem o guardião que sobra. O modo construtivo
sorteia um posicionamento de `acting` que vence em Poder 1 sem guardião sobrando; o que sobra
precisa ter casa válida sozinho (`_all_placeable`).

### 4.4 Filtros (todos com `Rules.solve`/`Rules.solutions`/`Rules.resolve`)

1. Esquema válido (`LevelLoader.validate`).
2. RULES 10.2: nada vence em Poder 1 com `par − 1` guardiões (com `par == 1`, nada a checar).
3. RULES 10.1/10.3 do Infinito: **1 a 3 soluções em Poder 1** de tamanho `par` (somando os
   subconjuntos da mão, como o Desafio). 4 a 30: aperto (`_tighten`); 31+: recusa.
4. RULES 10.4: vitórias em Poder 2 ≤ 25 × vitórias em Poder 1; Poder 2 economiza no máximo 1.
5. **Teto de tempo** (§4.5).
6. **Sem repetição** (hash `_key_hash` = FNV-1a de `[mapa, mão ordenada]`, conferido antes e
   depois do aperto) contra: as fases 1..n−1 do bloco; todas as fases de
   `LevelLoader.load_game()`; todas as fases de todos os `data/daily/*.json`, **exceto**
   `*_lancamento.json` (P28, §9: arquivos de outro build; o bloco normal não muda).
7. **Âncora nunca sobra** (§3.4): recusa (`ancora_sobra`) se alguma solução de tamanho `par`
   em Poder 1 vence sem o `g1`. O `--check` refaz o sorteio por `meta.generator` e acusa
   `ANCORA SOBRA`.

Recusa = próxima tentativa (motivo contado no relatório). Aceita = registro §5.

### 4.5 Teto de 5 s (determinístico)

- Medido em: `Rules.solve(lv, 1)` e `Rules.solve(lv, 2)` **completos** (sem `max_size` nem
  `limit`), a busca que o validador faz.
- **O descarte nunca olha o relógio** (relógio perto de 5 s daria arquivos diferentes a cada
  rodada). O `solver-engineer` usa um **contador de trabalho** determinístico do solucionador
  (ex.: nº de resoluções/nós da busca, devolvido por `Rules.solve` numa chave nova, sem mudar
  as outras) e um teto `WORK_CAP` calibrado no PC de referência para que todo `solve` abaixo
  dele leve ≤ 5 s. Alternativa aceita: lista fixa de mãos proibidas (constante no gerador),
  medida uma vez por uma ferramenta. Valor e calibração vão para `docs/DECISOES.md`.
- Relatório: nº de candidatas descartadas pelo teto (total e por faixa), pior tempo de
  `solve` em Poder 1 e em Poder 2 (id e ms), tempo total da geração.
- Conferência (teste): amostra fixa de 20 fases, `n = 15, 30, …, 300`; cada
  `Rules.solve(lv, 1)` completo ≤ 5 s de relógio.

### 4.6 Esgotou as tentativas

`MAX_TRIES` sem fase aceita: `ERRO: fase <n> sem fase em 4000 tentativas; recusas=<motivos>`,
nada é gravado, código 1. O gerador **não muda a curva sozinho**: registrar em
`docs/BLOQUEIOS.md` e chamar o designer.

### 4.7 `--check`

Refaz para cada fase, pelo carregador do jogo (`LevelLoader.load_infinite`): §4.4 itens 1–4
e 6, campos do §5 (id em sequência, `n`, `band`, `chapter`, mão/par/invasores da faixa,
`POOL`/`NEW`/`g1`, sem ET, período), `meta` igual ao recalculado. Sai com 1 se algo falhar.
Imprime a tabela por faixa: média de mão, par, invasores e soluções.

## 5. Arquivo `data/infinite/bloco_<semente>.json`

```
{
  "format": 1,
  "seed": 1,
  "count": 300,
  "levels": [
    <fase 1>,          // uma por linha, JSON compacto, chaves em ordem alfabética
    ...
  ]
}
```

`<fase>` = formato da RULES 9 (passa em `LevelLoader.validate`) mais campos do Infinito:

| Chave | Valor |
| --- | --- |
| `id` | `"inf-%04d"` (`inf-0001` … `inf-0300`) |
| `n` | int 1–300 |
| `band` | int 1–12 |
| `infinite` | `true` |
| `chapter` | conteúdo da faixa: 1, 2 ou 3 (tabela §2) |
| `name` | `"Fase <n>"` |
| `hint` | mão 1: `Um guardião só resolve. Ache o lugar certo.` · folga 1: `Dá para vencer com só <par> dos <mão> guardiões.` · folga 0 e mão ≥ 2: `Os <mão> guardiões precisam agir juntos.` |
| `period`, `map`, `enemies`, `hand`, `par` | como RULES 9 |
| `margin_cap` | 25 |
| `meta` | `solutions_nv1`, `wins_nv2`, `par_nv2`, `recommended_power: 1`, `events` (comuns a todas as soluções, como o Desafio), `teaches` (`"Infinito, faixa <b>"`, RULES 10.5), `hash` (8 hex), `example` (§5.1), `generator: {"seed", "n", "try"}` |

Nada de tempo no arquivo (só no relatório).

### 5.1 `meta.example` (dica)

`Rules.solve(lv, 1, 99, 1)["example"]`, a mesma chamada do `tools/make_hints.gd`, no formato
de `data/hint_examples.json`: `[{"type", "x", "y", "dir"}]`. O jogo usa isto na dica e
**nunca** chama `Rules.solve` numa fase do Infinito.

### 5.2 Carregador — `LevelLoader.load_infinite(n: int, seed := Infinite.SEED, root := Infinite.ROOT) -> Dictionary`

Arquivo `<root>/bloco_<seed>.json`. Erros (`{"error", "path"}`), nesta ordem:

1. arquivo não existe: `<arquivo>: bloco do Modo Infinito não existe.`
2. JSON sem `levels` Array: `<arquivo>: JSON inválido (esperava {"levels": [...]}).`
3. `n < 1` ou sem entrada com `"n" == n`: `<arquivo>: sem a fase <n>.`
4. esquema (RULES 9): `<arquivo>#<n>: <erro do validate>`.

Senão: a fase normalizada (`normalize`), `path` = `"<arquivo>#<n>"`, mantendo `n` e `band`
(int). Pode guardar o arquivo lido em cache.

### 5.3 Validador

`bash tools/godot.sh validate` passa a cobrir `data/infinite/` com as checagens do
`--check` (§4.7). Se o gate ficar mais de 60 s mais lento, o validate só confere esquema,
ids e `meta.hash` e as buscas ficam no subcomando `infinite --check`, chamado pelo
`check_all.sh` (registrar em DECISOES).

## 6. Liberação

Pura: `Infinite.required_book(n) -> int` = 1 se `n ≤ 100`; 2 se `101 ≤ n ≤ 200`; 3 se
`n ≥ 201` (índice em `LevelLoader.GAME_CHAPTERS`: A Mata, O Rio, O Interior).

`Infinite.lock_message(profile, n, last_ids: Array) -> String` (`last_ids[b]` = id da última
fase do capítulo `b`; vazio = jogável). Capítulo vencido = `profile.stars.has(last_ids[b])`
(≥ 1★, como o desbloqueio de guardiões, PROGRESSAO §5.2):

1. A Mata não vencida: `Vença A Mata na campanha para abrir o Modo Infinito.` (vale para
   qualquer `n`).
2. `b = required_book(n)` não vencido: `Fase <n> do Infinito: vença <nome do capítulo b> na campanha para seguir.`
   (ex.: `Fase 101 do Infinito: vença O Rio na campanha para seguir.`)
3. Senão `""`.

Motivo: cada conteúdo novo só aparece depois do capítulo que o ensina (nenhuma fase do
Infinito apresenta guardião ou invasor que o jogador nunca viu). Nada é gravado: a liberação
é sempre recalculada.

## 7. Resultado e recompensa — `Infinite.record_win(profile, n: int, stars: int, used: Array = []) -> Dictionary`

Chamada só em vitória (`stars ≥ 1`). Derrota não chama nada e não muda o perfil. `used` = tipos
posicionados (a interface passa; vazio = sem fragmentos, como antes do P46b). Fragmentos e
desbloqueio: PROGRESSAO §22.5 (OK-P46, P46b).

1. `n < 1`, `n > TOTAL`, `stars < 1` ou `n > inf_best + 1` (pular à frente): nada muda;
   devolve `{"coins": 0, "first": false, "fragments": {}, "unlocked": []}`.
2. `id = "inf-%04d" % n`; `inf_stars[id] = max(inf_stars.get(id, 0), min(stars, 3))`.
3. Se `n == inf_best + 1` (primeira vitória desta fase): `coins = 5`, `profile.coins += 5`,
   `inf_best = n`, `inf_current = min(n + 1, TOTAL)`, `first = true`;
   `fragments = Economy.fragments_for(used, FRAGMENTS_PER_WIN)` (1 a cada tipo distinto, o ET
   fica de fora), somados ao perfil; `unlocked = Economy.apply_unlocks(guardians, -1)` (nunca o
   pago nem os escondidos do lançamento).
   Senão (rejogou fase já vencida): `coins = 0`, `first = false`, `fragments = {}`,
   `unlocked = []`.
4. Devolve `{"coins": coins, "first": first, "fragments": fragments, "unlocked": unlocked}`.

- **5 moedas por fase nova**, qualquer número de estrelas, e **1 fragmento** a cada tipo
  posicionado nela; sem dica, sem moedas por estrela nem por `gold`. O bloco inteiro dá 1.500
  moedas (a campanha dá 2.100 em 3★). Rejogar não paga moedas nem fragmentos (sem farm).
- **Não entra** na simulação do jogador sem gastar (PROGRESSAO §10): a tabela do §10 e a
  checagem 10.6 não mudam.
- **Fragmento por fase nova** (P43 confirma o M7, já implementado no P46b): **1 a cada tipo
  distinto posicionado** na primeira vitória da fase (`first == true`); rejogar dá 0.
- **Feitos e parcerias** (P43, vale a partir do P43b; PROGRESSAO §20.8): em **toda** vitória no
  Infinito (primeira ou não, em qualquer modo), depois de `record_win`, a tela chama
  `Profile.record_feats(Feats.evaluate(lv, placements, events, true))`. Feito novo dá fragmentos
  ao guardião do feito (bronze 2, prata 3, ouro 5; parceria 2 + 2), **uma vez por perfil**: rejogar
  a mesma fase não repete feito já ganho, então não há farm. O retorno de `record_win` não muda.

## 8. Poder, dica e modo

- **Poder — MUDANÇA DE REGRA (P43, M1), vale a partir do P43b**: **1** para todos; **2** para
  todos com a `Ajuda: Poder 2` ligada (PROGRESSAO §8 e §12). A Ajuda aparece depois de **2
  derrotas** na mesma fase do Infinito (`inf-NNNN`) na sessão; desliga ao abrir outra fase,
  inclusive por `Próxima` e por `Jogar de novo`; com ela a vitória vale **no máximo ★**. Nenhum
  Poder vem de nível, de ★ da carta ou de compra; Curupira não comprado joga igual a todos.
  Estrelas como RULES 7 (`Economy.power_in_use`). A energia (§8, último item) não muda: a Ajuda
  não gasta nem devolve energia.
- **Poder até o P43b** (texto antigo): o da Progressão (PROGRESSAO §8): evolução desligada →
  Poder 1; ligada → `power_dict(hand)` (desbloqueado = Poder do nível; **bloqueado ou Curupira
  não comprado = 1**). Estrelas como RULES 7 (`Economy.power_in_use`).
- **Não depende do modo** Progressão/Teste (como o Desafio): no modo Teste o Infinito também
  usa o Poder da Progressão, grava e respeita a liberação.
- **Dica**: igual à Progressão (PROGRESSAO §13.5, linhas 1–4 e 6–8: gasta 1 do saldo; saldo
  0 abre `Sem dicas`; a linha 5, "Teste grátis", não vale aqui), com o exemplo de
  `meta.example`. Sem "pular fase" (§13.7).
- Telemetria (P27): id `inf-NNNN`.
- **Energia** (MD6, a partir do P42; PROGRESSAO §19): **1 por entrada** pelo botão `Modo
  Infinito`, nunca por fase; `Próxima`, `Jogar de novo` e `Tentar de novo` não gastam. Fase
  trancada ou arquivo com erro não gastam. Nada disso entra no gerador, no `--check` nem nas
  fases.

## 9. Versão de lançamento (P28, PROGRESSAO §18)

- **200 fases**: `Infinite.LAUNCH_TOTAL = 200`; `Infinite.total() -> int` = `LAUNCH_TOTAL` se
  `LevelLoader.is_launch()`, senão `TOTAL`. O bloco é o **mesmo** `bloco_1.json`: no lançamento
  só as fases 1–200 (faixas 1–8, Mata e Rio) são jogáveis; as faixas 9–12 (Interior, fases
  201–300) **não existem** para o jogador. Nenhum arquivo novo, nada a gerar.
- Por que basta: pelo §3, as faixas 1–8 só sorteiam os 9 guardiões do lançamento (Mata + Rio,
  com o Curupira emprestado), nunca `influencer`, e o período é sempre `"dia"` (sem Lobisomem).
  Um teste confere isso nas fases 1–200 do arquivo.
- `TOTAL` continua 300 (tamanho do bloco, gerador, `--check`, saturação de `melhor` e das
  chaves de `estrelas` no perfil). Passam a usar `total()`: §7 item 1 (`n > total()` → nada
  muda) e item 3 (`inf_current = min(n + 1, total())`); a invariante e o item 5 do
  carregamento do perfil (`atual = min(melhor + 1, total())`, PROGRESSAO §9); a tela
  (PROGRESSAO §16.3 linhas 4–5 e botão `Próxima`; §16.4). Linha 4:
  `Você venceu as <total()> fases do Infinito!` (normal: 300, texto de hoje; lançamento: 200).
  Depois da 200 o botão abre a 200 (só rejogar).
- `required_book` e `lock_message` não mudam (n ≤ 200 só pede A Mata e O Rio).
- Atualização para o build completo: `inf_best` e `inf_stars` continuam valendo (`inf-0001` a
  `inf-0200` são as mesmas fases nos dois builds); a 201 pede O Interior pelo §6.
- O sem-repetição (§4.4.6) e o `--check` **ignoram** `data/daily/*_lancamento.json`.
