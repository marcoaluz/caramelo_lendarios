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
   - **OBRIGAÇÃO dos contratos do solucionador:** `reach_<id>` só depende de mapa, casa e
     ocupação (`occ.has`); é superconjunto de toda casa cujo invasor a ação fere, move ou
     derrota; e só encolhe com mais ocupação. As otimizações (f)(g)(h)(i) de `scripts/rules.gd`
     dependem disso. Guardiões que violam isso exigem alcance ampliado ou desligar a otimização:
     Boto (encanto acerta vizinhos do alvo até Manhattan 4); Cobra Grande (puxa invasores de terra
     vizinhos à região de rio R); Influencer (`shield_lost` mexe em escudos fora do alcance, mas não
     derrota). Os testes `test_acao_so_altera_invasores_no_alcance` e
     `test_alcance_so_encolhe_com_ocupacao` pegam a violação.
   - **Fase 0 de invasor** (`phase0_enemy_<id>(st, e)`, P10): não pode depender dos guardiões
     (nada de `st.occ.has`, `st.is_free`, `st.move`, `placements`). O solucionador a roda uma
     vez no estado inicial (otimização 7). Se a regra nova precisar da ocupação na fase 0, a
     busca volta sozinha para a direta (lenta): avise o `solver-engineer`.
     `test_fase0_de_invasor_nao_depende_dos_guardioes` confere.
   - **Alcance largo** (como o Boto e a Cobra Grande): se `reach_<id>` cobre quase o mapa, as podas não cortam
     nada. Crie `touch_<id>(st, p)` (opcional): com o estado do começo da ação, as casas cujos
     invasores a ação pode alterar, com qualquer ocupação; sem ler `occ` nem escrever em `st`,
     e usando as MESMAS funções auxiliares da ação (nunca uma cópia da regra).
     `test_touch_cobre_tudo_que_a_acao_altera` confere.
   - **Nunca derruba o último** (como o Boto, cujo alvo não leva dano): declare
     `never_clears_<id>() -> true` com a prova ao lado da ação; o solucionador poda a folha.
     `test_never_clears_nunca_derruba_o_ultimo_invasor` confere. Mudou a ação? Revise a prova.
   - **Teto de dano** (P11; declare sempre que der): `max_dmg_<id>(power, etype) -> int` = o máximo
     de vida que um invasor do tipo `etype` perde numa ação do guardião (num passivo, na fase 0),
     com qualquer casa, ocupação e estado; `-1` = sem teto (ex.: empurrão que soma Bateu/Tonto).
     Não pode olhar estado, casa nem ocupação. Conte tudo que a ação causa, inclusive dano de
     ambiente de quem ela move. O solucionador pula subconjunto/folha/penúltimo quando algum vivo
     não cai nem somando os tetos (otimização 9). `test_max_dmg_e_teto_da_vida_perdida_numa_acao`
     confere. Mudou a ação ou o dano de ambiente? Revise o teto.
   - **Fase 0 de passivo** (como o Curupira): `phase0_<id>` não altera invasores (casa, vida,
     vivo), só marca o mapa. A otimização 4 depende disso; o mesmo teste confere.
   - **Ação por classe** (P11, opcional, hoje a Cobra): `act_class_<id>(level, p)` quando a ação
     só depende da casa por meio de algo maior (a Cobra: a região de rio) e `reach_<id>` não lê
     `occ`. Folhas e passos da mesma classe reaproveitam o resultado (otimização 10).
     `test_act_class_mesma_acao_na_mesma_classe` confere.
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
- [ ] Contratos do solucionador respeitados: `reach_<id>` só depende de mapa, casa e `occ.has`, é superconjunto das casas que a ação fere/move/derrota e só encolhe com mais ocupação (ou otimização desligada/alcance ampliado); `test_acao_so_altera_invasores_no_alcance` e `test_alcance_so_encolhe_com_ocupacao` verdes; `phase0_enemy_<id>` não depende dos guardiões; `touch_<id>` (se houver) cobre tudo que a ação altera; `never_clears_<id>` (se houver) é verdade; `max_dmg_<id>` declarado (ou `-1`) e verde no teste; `phase0_<id>` de passivo não altera invasores; `act_class_<id>` (se houver) verde no teste; caso de pior tempo no `tools/bench_solver.gd`
- [ ] Interface mostra a mecânica (texto/cor) sem erro
- [ ] `GATE: OK` e `APROVADO`
