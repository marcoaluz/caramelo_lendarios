---
name: nova-mecanica
description: Fluxo completo para adicionar um guardião, invasor ou terreno ao Caramelo e os Lendários - especificar, testar, implementar, integrar ao solucionador e à interface, validar e documentar. Use ao executar prompts P05 a P15.
argument-hint: [nome-da-mecanica]
---

# Nova mecânica: $ARGUMENTS

Siga as etapas em ordem. Cada etapa tem um dono (agente) e uma saída que a próxima usa.

1. **Especificar** — `designer-regras` (Opus)
   - Atualiza `docs/RULES.md` com a regra exata e devolve ≥ 8 casos de teste em ASCII.
   - Se mudar regra antiga, registra em `docs/DECISOES.md`.
2. **Testes primeiro** — `test-writer` (Sonnet)
   - Cria `tests/test_<mecanica>.gd` com os casos. Confirma que falham.
3. **Implementar** — `dev-gdscript` (Sonnet)
   - Regras em `scripts/rules*.gd`, dados na tabela de guardiões/invasores.
   - Novo evento → seção 8 do RULES.md + tratamento em `main.gd::_animate`
     (texto flutuante simples e cor; arte fica para depois).
   - Alcance para pré-visualização (`reach_cells`) atualizado.
   - Botão na mão: nome e cor provisória em `board.gd`.
4. **Solucionador** — confirmar que `Rules.solve` enxerga a mecânica (direções, terreno
   aquático, passivos). Se uma fase de 4 guardiões passar de 5 s, chamar `solver-engineer`.
5. **Fase de vitrine** — `level-designer` cria 2 fases de teste em
   `data/levels/sandbox/<mecanica>_*.json` que só se resolvem usando a mecânica nova.
6. **Gate** — `qa-runner` (Haiku) roda `/gate-validacao`. Precisa `GATE: OK`.
7. **Revisão** — `revisor` (Opus). Precisa `APROVADO`. Se reprovar: volta à etapa 3
   com a lista (máximo 2 voltas; na 3ª, marcar bloqueado).
8. **Fechar** — `doc-keeper` (Haiku) atualiza STATUS, CHANGELOG, README; commit
   `Pxx: <mecanica>`.

## Checklist de pronto
- [ ] RULES.md atualizado (regra + eventos)
- [ ] ≥ 8 testes novos, todos verdes
- [ ] Todos os testes antigos verdes, goldens intocados (ou mudança registrada)
- [ ] 2 fases sandbox validadas
- [ ] Interface mostra a mecânica (texto/cor) sem erro
- [ ] `GATE: OK` e `APROVADO`
