---
name: godot-headless
description: Como rodar o Godot 4.7 deste projeto pela linha de comando (import, testes, validar fases, gerar fases, playtest com capturas) no Windows (Git Bash) e no Linux, e como ler os erros do GDScript. Use antes de executar qualquer comando Godot.
user-invocable: false
---

# Rodando o Godot pela linha de comando

Sempre use o wrapper `tools/godot.sh`. Ele acha o executável na variável `GODOT`
(ou `godot`/`godot4` no PATH), usa `--headless` quando dá e `xvfb-run` no Linux sem tela.

| Comando | O que faz |
| --- | --- |
| `bash tools/godot.sh import` | Importa o projeto e mostra erros de parse |
| `bash tools/godot.sh test [filtro]` | Roda `tests/test_*.gd` (filtro opcional no nome do arquivo) |
| `bash tools/godot.sh validate [-- --write-meta]` | Regras 1-4 da RULES 10 em todas as fases de `data/levels/*`; `--write-meta` grava `meta` |
| `bash tools/godot.sh margin [all\|<id>]` | Vitórias em Poder 1/2/3 por fase |
| `bash tools/godot.sh check <id\|caminho>` | Lista todas as soluções de uma fase (ex.: `p05`) |
| `bash tools/godot.sh generate cap1 [--only c1-07,c1-08] [--tries N] [--seconds S] [--keep K] [--seed B]` | Gera candidatas das specs de `docs/capitulos/cap1.md` e grava cada uma na hora em `data/levels/_candidatas/<id>_<tentativa>.json` (determinístico; `--seconds` é por fase; detalhes no cabeçalho de `tools/generate_levels.gd`). `generate <slot>` ainda roda as specs do protótipo |
| `bash tools/godot.sh playtest <id\|all\|cap0\|cap1> <pasta>` | Joga pela interface e salva PNGs (abre janela). `all` = as 70 fases do jogo (cap0–cap3) + sandbox (89 fases), no modo Progressão com perfil isolado `user://playtest_perfil.cfg` (apagado no fim); `cap1` = as 20 fases de cap1_mata (~90 s); id avulso (`c1-05`) funciona |
| `bash tools/godot.sh hints` | Gera `data/hint_examples.json` (soluções pré-calculadas das Dicas da interface). Rodar de novo quando uma fase mudar; `tests/test_dicas.gd` falha o gate se o arquivo estiver desatualizado |
| `bash tools/godot.sh determinism [--dump arq]` | Determinismo nas 89 fases: resolve cada solução-exemplo em duas ordens (A/B) e compara eventos; imprime SHA-256 (comparar entre execuções). `--dump` grava o texto da passada A para `diff`. Só mede |
| `bash tools/godot.sh perf [arq.md] [--todas]` | Desempenho: tempo de `solve` Nv1/Nv2 e de `resolve` por fase, média por capítulo, 10 fases mais lentas em Markdown; `--todas` inclui uma linha por fase. Só mede |
| `bash tools/godot.sh fps cap1 [--sem-vsync]` | FPS médio e pior quadro num playtest curto pela interface (720x1280; perfil isolado `user://fps_*.cfg`). `--sem-vsync` mostra a folga acima do monitor. FPS de celular não é medido aqui |
| `bash tools/godot.sh stars` | Simulação determinística das estrelas do guardião (§22.9), fora do gate; `--selftest` confere a própria simulação |
| `bash tools/godot.sh video <cap> <arquivo.avi> [quadros]` | Grava vídeo AVI de um capítulo pela interface (P37); o arquivo fica fora do git |
| `bash tools/godot.sh test salvar` | Roda só o teste de salvar/carregar (`tests/test_salvar_carregar.gd`), filtro por nome do arquivo |
| `bash tools/check_all.sh` | **Gate completo**: import + testes + validate + margem. Termina com `GATE: OK` ou `GATE: FALHOU` |

No Windows, configure uma vez (Git Bash): `export GODOT="/c/Godot/Godot_v4.7-stable_win64_console.exe"`
— use a versão **console** para ver a saída no terminal.

## Lendo erros
- `SCRIPT ERROR: Parse Error: ...` + `at: GDScript::reload (res://arquivo.gd:LINHA)` → erro de
  sintaxe/tipo naquela linha. Nada rodou.
- `Cannot infer the type of "x" variable because the value doesn't have a set type` → troque
  `var x := algo_de_Array_ou_Dictionary` por `var x: Tipo = ...`.
- `Invalid access to property or key` → chave inexistente num Dictionary; use `.get(k, padrão)`.
- `ALSA lib ...`, `Could not set V-Sync`, `All audio drivers failed` → ruído de ambiente sem
  som/tela. Ignore.

## Pegadinhas do GDScript 4.7
- `:=` só infere tipo de expressões tipadas. Valores vindos de Array/Dictionary precisam de tipo explícito.
- `Array.duplicate()` é raso; use `duplicate(true)` para posicionamentos com Dictionary dentro.
- Divisão entre `int` arredonda para baixo; use `float()` quando precisar.
- Lambdas capturam variáveis por valor no momento da criação.
- Em `SceneTree` scripts (`extends SceneTree`), use `_initialize()` e `await process_frame`;
  termine com `quit(código)`.
- `OS.get_cmdline_user_args()` lê o que vem depois de `--`.
