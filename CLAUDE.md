# Caramelo e os Lendários — instruções para o Claude Code

Puzzle tático por turnos para celular, em **Godot 4.7 + GDScript**. Fase atual:
**demo grátis pronta e jogo completo com loja e passe em modo de teste** (P72, 2026-12-31). Arte e som estão LIBERADOS (Marco, 2026-12-06; pela skill /gerar-arte e pela ElevenLabs). A feature `lancamento` (demo) não tem loja, passe, missões, convidados nem compra: não deixe nada disso vazar para ela. No completo a compra é de teste (`docs/MONETIZACAO.md`). Continuam FORA do escopo até ordem do Marco: cobrança real ligada, anúncios reais, sorteio pago (proibido) e servidor.

## GodotPrompter
Antes de implementar qualquer sistema do Godot, consulte a skill `godot-prompter:*` correspondente (agente sem a ferramenta Skill: leia o `SKILL.md` dela, com o caminho passado pelo orquestrador).

## Onde está cada coisa
- `docs/RULES.md` — especificação das regras (fonte única da verdade)
- `docs/PROMPTS.md` — fila de prompts de desenvolvimento · `docs/STATUS.md` — andamento
- `docs/MONETIZACAO.md` — loja, passe, preços e como ligar a cobrança (`scripts/live/`, `scripts/purchases/`)
- `docs/DECISOES.md` — decisões de design · `docs/BLOQUEIOS.md` — o que travou e por quê
- `scripts/rules.gd` — regras puras + solucionador · `scripts/level_loader.gd` + `data/levels/` — fases (JSON)
- `scripts/main.gd`, `scripts/board.gd` — interface · `tests/` — testes · `tools/` — ferramentas

## Comandos (sempre pelo wrapper)
```bash
bash tools/check_all.sh            # gate completo: precisa terminar em "GATE: OK"
bash tools/godot.sh test [filtro]  # testes
bash tools/godot.sh validate       # solucionador em todas as fases
bash tools/godot.sh playtest all reports/shots   # joga tudo pela interface
bash tools/godot.sh cartas         # refaz as medidas das cartas (depois de trocar moldura)
BUNDLETOOL=... bash tools/aab.sh   # pacote da Play Store, sem assinatura (docs/loja/PUBLICAR.md)
```
O executável vem da variável `GODOT` (no Windows, a versão *console* do Godot 4.7).

## Time de agentes — quem faz o quê
| Tarefa | Agente | Modelo |
| --- | --- | --- |
| Decidir/escrever regra nova, resolver ambiguidade | `designer-regras` | Opus |
| Solucionador, gerador, desempenho, determinismo | `solver-engineer` | Opus |
| Revisar diff antes do commit | `revisor` | Opus |
| Escrever testes a partir da regra | `test-writer` | Sonnet |
| Implementar código GDScript | `dev-gdscript` | Sonnet |
| Criar e ajustar fases | `level-designer` | Sonnet |
| Rodar gate, playtest e relatar | `qa-runner` | Haiku |
| STATUS, CHANGELOG, README | `doc-keeper` | Haiku |
| Analisar um pedido, separar em atividades e definir agente/modelo/esforço (`/tarefa`) | `gerente` | Opus |
| Preparar lotes de arte e revisar imagens (Ludo) | `diretor-arte` | Sonnet |
| Gerar, baixar e importar arte (CLI `ludo`) | `arte-runner` | Haiku |

**Modelos permitidos: Haiku, Sonnet e Opus. O Fable não é usado neste projeto.**
O modelo padrão de cada agente está no arquivo dele. Só passe o parâmetro `model` quando a
skill `roteador-modelo` mandar descer (atividade mecânica) ou subir (falhas repetidas ou
atividade difícil).
Comando `/tarefa <pedido>`: o `gerente` (Opus, só planeja) separa o pedido em atividades e
define agente, modelo e esforço de cada uma; a sessão executa o plano. Vale também para
vários pedidos de uma vez e para códigos de prompt (`/tarefa P52`).
Regra de economia: escolha sempre o agente mais barato capaz da tarefa. A sessão
principal (orquestrador) roda em Sonnet e não escreve código grande: delega.

## Fluxo padrão de uma mecânica
designer-regras → test-writer (testes falhando) → dev-gdscript → `/gate-validacao`
→ revisor → doc-keeper → commit `Pxx: <título>`. Detalhes na skill `nova-mecanica`.

## Regras que não se quebram
1. Regras puras e determinísticas: nada de `randi`/`Time` em `scripts/rules*.gd`.
2. Mudou regra? Primeiro `docs/RULES.md` (só o designer), depois testes, depois código.
3. Nunca apagar ou afrouxar teste para passar o gate. Goldens só mudam com registro em `docs/DECISOES.md`.
4. Toda fase passa em `bash tools/godot.sh validate`.
5. Pronto = `GATE: OK` + revisor `APROVADO` + STATUS/CHANGELOG atualizados + commit.
6. Travou 2 vezes no mesmo erro? Registre em `docs/BLOQUEIOS.md`, marque `[!]` e siga.
7. Nada de `git push --force`, `reset --hard` ou apagar arquivos fora do projeto.
8. Textos de interface em português do Brasil; código em inglês.

## GDScript 4.7 — pegadinhas
- Valor vindo de Array/Dictionary precisa de tipo explícito: `var x: Array = d["k"]`.
- `duplicate(true)` para copiar posicionamentos.
- Scripts de ferramenta: `extends SceneTree`, `_initialize()`, terminar com `quit(código)`.
