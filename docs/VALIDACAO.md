# Validação final (P20)

**Resumo: Pronto para teste humano na mecânica (gate OK, 89 fases validadas, playtest 89/89 em 720x1280 e 1080x2400). Android e FPS de celular são pendências não bloqueantes.**

Data das medições: 2026-12-06. Branch `p20-validacao-final`.

## 1. Gate e playtest

| Item | Resultado |
| --- | --- |
| `bash tools/check_all.sh` | GATE: OK · 551 testes, 0 falhas · 31 arquivos · ~4 min |
| Playtest `all` 720x1280 | 89 fases, 0 falhas, 403 s |
| Playtest `all` 1080x2400 | 89 fases, 0 falhas, rc=0, 275 capturas (rerun com `GT=5400`; o teto padrão de 1800 s do wrapper tinha estourado) |

## 2. Fases por capítulo

Origem: `bash tools/godot.sh validate` (colunas par, soluções Nv1 e vitórias Nv2 são médias por fase). Os tempos do solver vêm de `tools/perf_report.gd` (melhor de execuções), não da coluna `ms` do validate.

| Capítulo | Fases | Par médio | Soluções Nv1 (média) | Vitórias Nv2 (média) | Solve Nv1 média / máx (ms) | Solve Nv2 média (ms) | Resolve média (µs) |
| --- | --- | --- | --- | --- | --- | --- | --- |
| Cap 0 (protótipo) | 10 | 1,80 | 1,6 | 12,9 | 5,6 / 14,7 | 8,3 | 103,5 |
| Cap 1 (A Mata) | 20 | 2,20 | 3,3 | 29,2 | 35,5 / 439,2 | 37,8 | 120,7 |
| Cap 2 (O Rio) | 20 | 2,40 | 2,0 | 8,0 | 19,3 / 259,8 | 20,4 | 157,6 |
| Cap 3 (O Interior) | 20 | 2,30 | 2,8 | 36,6 | 18,0 / 116,1 | 21,4 | 145,6 |
| Sandbox | 19 | 1,84 | 5,6 | 72,4 | 5,6 / 39,1 | 5,3 | 113,3 |
| **Total** | **89** | | | | média Nv1 18,2 / Nv2 20,0 | | média 131,1 (pior nesta execução: c3-17, 277,2; ver nota) |

Notas:
- Tempos são de uma execução e variam cerca de 15% entre execuções. Outra execução deu: solve Nv1 médio 16,8 ms; c1-19 367,9 ms; resolve médio 128,1 µs; pior resolve c2-19 299,3 µs. O pior resolve não é valor fixo.
- "Vitórias Nv2" é a média, por fase, de posicionamentos vencedores em todos os tamanhos até a mão (não só o `par`), vindos da coluna `nv2` do validate. Não é a margem em pontos. Se a margem for pedida como outra medida, o `margin` tem os números por Poder.
- Soma do solve Nv1 das 89 fases: 1,6 s. Meta por fase: <5 s (4 guardiões) e <1 s (3 guardiões).
- Fases em que Poder 2 facilita acima de quem não gasta: 35 de 89. Com a mão de `par` guardiões sem gastar, 3★ em 70/70 fases da campanha.

### Piores fases (solve Nv1)

| Fase | ms |
| --- | --- |
| c1-19 | 439,2 |
| c2-19 | 259,8 |
| c3-20 | 116,1 |
| c1-20 | 113,2 |
| c3-08 | 94,9 |
| c3-15 | 50,8 |
| curupira_1 | 39,1 |
| c3-18 | 34,1 |
| c1-09 | 33,6 |
| c1-16 | 29,4 |

Todas as metas de tempo são atendidas.

## 3. Determinismo

Ferramenta: `bash tools/godot.sh determinism` (`tools/determinism_check.gd`).

- 89 fases, 534 resolve comparados, **0 diferenças** entre passada A (ordem normal) e B (ordem inversa).
- SHA-256 `7b8290d2…819cc7` igual entre dois processos.
- 0 soluções-exemplo que não vencem em Poder 1.
- 0 de 70 fases diferentes de `data/hint_examples.json`.

## 4. Desempenho

Ferramenta: `bash tools/godot.sh perf` (`tools/perf_report.gd`).

- Solve Nv1: média 18,2 ms; Nv2: média 20,0 ms; pior c1-19 com 439 ms nesta execução (outra execução: c1-19 367,9 ms, com solve Nv1 médio de 16,8 ms).
- Resolve: média 131,1 µs; pior c3-17 com 277,2 µs nesta execução (outra execução: média 128,1 µs e pior c2-19 com 299,3 µs). Os tempos variam cerca de 15% entre execuções.

## 5. FPS

Ferramenta: `bash tools/godot.sh fps cap1` (`tools/fps_playtest.gd`). Cap 1, 720x1280, RX 580, renderer gl_compatibility.

| Modo | FPS médio |
| --- | --- |
| Com V-Sync | 75,0 (teto do monitor de 75 Hz) |
| Sem V-Sync (`--sem-vsync`) | 860,6 |

Pior quadro: 28,5 ms. **FPS em celular não medido.**

## 6. Salvar e carregar

Teste novo: `tests/test_salvar_carregar.gd`, passa no gate. Cobre:
- 5 fases vencidas com 3★ e reabertura do jogo com tudo preservado (estrelas e moedas);
- derrota não grava;
- replay não paga de novo;
- evoluir do Caramelo 150 → 125 moedas;
- p06 depois de reabrir paga +30.

## 7. Android

**Não gerado.** Não há `export_presets.cfg` nem pasta `export/`. Passo a passo em `docs/BLOQUEIOS.md`. Não bloqueia o gate.

## 8. Ferramentas novas do P20

- `tools/determinism_check.gd`, `tools/perf_report.gd`, `tools/fps_playtest.gd`.
- Comandos `determinism`, `perf` e `fps` em `tools/godot.sh`; teste `test salvar` pelo filtro de `test`.
- Tabela de comandos atualizada em `.claude/skills/godot-headless/SKILL.md`.

## 9. Pendências

1. Android: APK debug não gerado (não bloqueante; passo a passo em `docs/BLOQUEIOS.md`).
2. FPS em celular não medido; só PC.
