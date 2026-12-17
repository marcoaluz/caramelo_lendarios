# Caramelo e os Lendários

Puzzle tático por turnos: posicione os guardiões num grid 6×6, aperte **Resolver**
e assista à reação em cadeia que expulsa os invasores. Hoje estão implementados
Curupira, Mula sem Cabeça, Caramelo, Cobra Grande, ET de Varginha (temporada, sandbox), Boto, Saci, Batatão, Boitatá, Galafuz, Iara e Lobisomem, com as 20 fases do
Capítulo 1 (A Mata) e as 20 fases do Capítulo 2 (O Rio). O jogo carrega 50 fases: protótipo (cap0), Capítulo 1 e Capítulo 2.
Feito em **Godot 4.7** (GDScript), arte provisória em formas e letras.

O objetivo deste protótipo é responder a uma pergunta só:
**posicionar e assistir à reação em cadeia dá prazer?**

## Como abrir

1. Abra o Godot 4.7, clique em **Importar** e escolha `project.godot`.
2. Aperte **F5** para jogar. A janela abre em pé (formato de celular).
3. Para testar no Android: *Projeto → Exportar → Android* (precisa do modelo de exportação Android instalado no Godot).

## Como jogar

- Toque num guardião na barra de baixo e depois numa casa do grid.
- Toque no Caramelo já posicionado para girar a direção do latido.
- Toque em outro guardião já posicionado para devolvê-lo à mão.
- As casas coloridas mostram o alcance de cada guardião antes de resolver.
- Regras de posição: **um guardião por linha e por coluna**; a Iara só fica no rio; ninguém fica na pedra.
- Os guardiões agem sempre na ordem **Mula sem Cabeça → Caramelo → Cobra Grande → ET de Varginha → Boto → Saci → Batatão → Boitatá → Galafuz → Iara → Lobisomem → Mãe-de-Ouro** (campo `order` em `scripts/data/guardians.gd`). O Curupira é passivo e fica fora da ordem: as pegadas já valem antes da primeira ação.

| Guardião | Ação |
| --- | --- |
| Mula sem Cabeça | Terrestre, direcional, ordem 1. Investe em linha reta e dá dano `P` em cada invasor terrestre do caminho, do mais perto ao mais longe; não acerta drone. Deixa fogo em toda Mata e Trilha da linha: quem entra numa casa com fogo leva 1 de dano (Queimou). |
| Caramelo | Late em linha reta até pedra, guardião ou borda. Acerta todos na linha e empurra 1 casa. Não fere nem empurra o Caçador de Drone. |
| Saci | Redemoinho nas 4 diagonais, até 2 casas. |
| Iara | Afoga quem está no rio (dano dobrado) e acerta quem está colado nela. |
| Curupira | Terrestre, direcional e passivo. Deixa pegadas (até 3 casas) na linha à frente, sem passar de pedra, guardião ou borda; invasor que tenta entrar numa pegada leva 1 de dano (Tonto) e fica onde está. |
| Galafuz | Aquático, não direcional. Só fica no rio. Acerta todo invasor terrestre que está em qualquer casa de rio (suja ou não), com 1 de dano. |
| Boitatá | Terrestre, não direcional. Incendeia a trilha (`=`) alcançável a partir das casas de trilha ortogonalmente vizinhas a ele; invasores terrestres nessas casas levam 2× o dano. |
| Batatão | Terrestre, não direcional. Lança uma bola de fogo que percorre a linha ou, se bater numa pedra, gira 90° no sentido horário e segue; para na 2ª pedra, em guardião ou na borda. Dá 1 de dano em cada casa por onde passa, incluindo invasores. |
| Cobra Grande | Aquática, não direcional. Só fica no rio. Puxa para o rio da sua região (rios ligados por rio, sem pedra ou terra no meio) os invasores terrestres da margem que tiverem casa livre nele; depois dá dano `P` em todo invasor terrestre que está nessa região, inclusive os puxados. O puxão não causa dano; drone não é afetado. |
| ET de Varginha | Terrestre, não direcional, ordem 4, guardião de **temporada** (Mítico, só no sandbox por enquanto). Tem alvo obrigatório: pega o invasor mais perto, a 1 a 3 casas (distância Manhattan), e o solta na casa que você marcou. Só fica em Mata. Não causa dano; a soltura não empurra nem fere. Sem alvo marcado, a fase não resolve. |
| Boto | Terrestre, não direcional. Encanta o invasor terrestre mais próximo, a até 3 casas (distância Manhattan). O encantado golpeia os invasores terrestres nas 4 casas ortogonais vizinhas a ele, com dano igual ao Poder; o próprio encantado não leva dano. O encanto dura só a ação. Sem invasor a até 3 casas, não acontece nada. |
| Lobisomem | Terrestre, não direcional, só fica em Mata. Acerta os invasores terrestres nas 8 casas ao redor dele, em ordem de leitura, com dano `P` de dia e `3×P` à noite. Não acerta o Caçador de Drone nem guardiões. |
| Mãe-de-Ouro | Terrestre, não direcional, ordem 11 (a última). Acerta só o invasor terrestre vivo, a área de Chebyshev até 2 casas, sem bloqueio, em ordem de leitura, e só se a vida atual dele for ≤ P (escudo não conta nessa condição). Quem ela derrota leva `P`; a derrota dela dispara o evento `gold` ("Brilha!", "+ouro"). |

| Terreno | Símbolo | Regra |
| --- | --- | --- |
| Mata | `.` | Terra: guardiões terrestres e invasores ficam. |
| Rio | `~` | Água: guardiões aquáticos e invasores ficam (invasor que entra cai na água). Pode ficar sujo pelo Garimpeiro: a Iara não afoga ninguém em rio sujo, que conta como terra para ela. |
| Pedra | `#` | Ninguém fica; bloqueia linhas, raios e movimento. |
| Trilha | `=` | Para invasores é terra comum. Nenhum guardião fica nela; só o Boitatá reage a ela. |

| Invasor | Vida | Regra |
| --- | --- | --- |
| Lenhador | 1 | — |
| Grileiro | 2 | — |
| Turista | 2 | Empurrado, desliza até parar em algo |
| Tratorzão | 3 | Não é empurrado |
| Garimpeiro de Draga | 2 | Suja o rio colado a ele na fase 0 e cada rio em que entra |
| Influencer do Mato | 1 | Na fase 0, dá escudo aos invasores ortogonalmente vizinhos. Escudo absorve 1 ponto do próximo dano e some; os escudos dele somem se o Influencer for derrotado (regras em `docs/RULES.md` 5.2) |
| Caçador de Drone | 1 | Voa: só Saci e Batatão o acertam; os demais guardiões não o afetam. Nunca se move nem entra no rio, e ocupa a casa como qualquer invasor (bloqueia). |

Empurrão contra pedra, borda, guardião ou outro invasor = **Bateu!** (1 de dano).
Empurrão para o rio = o invasor cai na água (e a Iara agradece).

**Dia e noite:** cada fase é de dia (padrão) ou de noite (faixa "☾ Noite" na tela). À noite o terreno fica mais escuro e o Lobisomem bate com o triplo do Poder.

**Estrelas:** ★ vencer · ★★ vencer no Poder Nv1 · ★★★ Nv1 com o mínimo de guardiões.
O seletor **Poder Nv1–3** simula guardiões evoluídos (o que seria comprado no jogo final):
dá margem de erro, mas vale no máximo 1★.

## Estrutura

```
project.godot
scenes/main.tscn          cena principal (só aponta para main.gd)
scripts/rules.gd          REGRAS PURAS + solucionador (usado pelo jogo e pelas ferramentas)
scripts/level_loader.gd   carrega as fases de data/levels/*/*.json
data/levels/              fases em JSON: cap0_prototipo/p01..p10, cap1_mata/c1-01..c1-20 (Capítulo 1, A Mata) e cap2_rio/c2-01..c2-20 (Capítulo 2, O Rio)
docs/capitulos/cap1.md    specs das 20 fases do Capítulo 1
docs/capitulos/cap2.md    plano e specs das 20 fases do Capítulo 2
scripts/board.gd          desenho do tabuleiro e efeitos
scripts/main.gd           interface, animação da resolução, estrelas, progresso salvo
tools/validate_levels.gd  confere que toda fase tem solução pura e o "par" certo
tools/generate_levels.gd  gera fases candidatas com solução única e o combo pedido (specs do cap1 com `generate cap1`, do cap2 com `generate cap2`; `--audit` confere as fases do cap2)
tools/playtest.gd         joga uma fase sozinho e salva capturas de tela
tools/check_level.gd      lista todas as soluções de uma fase e o que acontece em cada uma
tools/margin_report.gd    mede quantas posições vencem em Poder Nv1, Nv2 e Nv3
tools/make_golden.gd      regenera tests/golden/prototipo.json (usado pelo test_golden)
tools/bench_solver.gd     mede o tempo do solucionador (subcomando `bench` do godot.sh)
tools/generate_daily.gd   gera o Desafio do Dia (`data/daily/2027.json`; subcomando `daily` do godot.sh, `daily --check` confere)
tools/make_hints.gd       gera `data/hint_examples.json` das Dicas (subcomando `hints` do godot.sh)
tools/generate_infinite.gd gera as 300 fases do Modo Infinito em `data/infinite/bloco_1.json` (subcomando `infinite` do godot.sh; `infinite --check` confere)
tools/gen_mapa.gd         gera `data/mapa.json`, a geometria da trilha de todas as fases (subcomando `mapa` do godot.sh; `mapa --check` só confere)
tools/ui_driver.gd        dirige a interface nos testes e no playtest (compartilhado)
tests/test_capitulos.gd   confere a lista de capítulos do jogo (`LevelLoader.GAME_CHAPTERS`) e as 50 fases carregadas
tests/test_lobisomem.gd   testes do Lobisomem (dia, noite, alcance e terreno)
```

## Ferramentas (linha de comando)

Troque `godot` pelo caminho do executável do Godot 4.7.

```bash
# Validar as 10 fases (todas precisam dar OK)
godot --headless --path . --script res://tools/validate_levels.gd

# Gerar candidatas para uma fase (ex.: fase 9)
godot --headless --path . --script res://tools/generate_levels.gd -- 9

# Jogar a fase 7 sozinho e salvar 3 capturas na pasta indicada
godot --path . --rendering-method gl_compatibility --script res://tools/playtest.gd -- 7 /caminho/da/pasta

# Pelo wrapper (recomendado): gerar candidatas do Capítulo 1
bash tools/godot.sh generate cap1 [--only c1-07[,c1-08]] [--tries N] [--seconds S] [--keep K] [--seed B]

# Jogar as 20 fases do Capítulo 1 pela interface (~87 s)
bash tools/godot.sh playtest cap1

# Jogar as 20 fases do Capítulo 2 pela interface
bash tools/godot.sh playtest cap2

# Regerar as soluções das Dicas (data/hint_examples.json) depois de mudar uma fase
bash tools/godot.sh hints

# Gerar as 300 fases do Modo Infinito (data/infinite/bloco_1.json; ~17 min); `infinite --check` confere
bash tools/godot.sh infinite

# Gerar o mapa da trilha (data/mapa.json, geometria de todas as fases); `mapa --check` só confere
bash tools/godot.sh mapa

# Conferir o Desafio do Dia da opção de lançamento (data/daily/2027_lancamento.json)
bash tools/godot.sh daily --check --lancamento

# Auditar as fases (relatório em reports/auditoria/; fora do gate); --equipes inclui as equipes (~36 s)
bash tools/godot.sh audit [filtro] [--equipes]
```

Opção de lançamento: a chave `caramelo/launch_chapters` (em `project.godot`) tira o capítulo 3, deixa 9 guardiões, usa o Desafio próprio e o Infinito com 200 fases.

As ferramentas aceitam o id da fase (ex.: `9`) ou o caminho do arquivo JSON (ex.: `res://data/levels/cap0_prototipo/p09.json`).

A suíte atual tem 389 testes, e `bash tools/godot.sh validate` confere as 67 fases (as 50 do jogo e as do sandbox).

**Regra de ouro:** nenhuma fase entra no jogo sem passar no `validate_levels.gd`.

## Desenvolvimento com Claude Code

O projeto vem com um time de agentes (`.claude/agents/`), skills (`.claude/skills/`) e uma
fila de prompts (`docs/PROMPTS.md` + `docs/STATUS.md`). Modelos permitidos: Haiku, Sonnet e
Opus (travado em `.claude/settings.json`). Leia `CLAUDE.md` para as regras do time.

```bash
export GODOT="/c/Godot/Godot_v4.7-stable_win64_console.exe"   # uma vez, no Git Bash
bash tools/check_all.sh                                        # precisa dar GATE: OK
bash tools/run_queue.sh 6 60                                   # roda a fila sozinho (US$ 6 por prompt, US$ 60 no total)
```

Para pausar a fila: crie um arquivo `STOP` na raiz. Bloqueios ficam em `docs/BLOQUEIOS.md`.

## Teste de aceitação

5 pessoas jogam as 10 fases sem explicação.
Passa se pelo menos 4 terminam pedindo mais fases e pelo menos 3 voltam
a uma fase vencida para buscar 3 estrelas.

Anote em cada sessão: onde a pessoa travou, quanto tempo levou até o primeiro
**Resolver** e quais fases ela repetiu.
