# Decisões de design

Registro de decisões que mudam ou detalham o GDD. Uma linha por decisão, mais recente no topo.

| Data | Decisão | Motivo |
| --- | --- | --- |
| 2026-10-21 | Ordem global de ação dos 12 guardiões fixada (RULES 3.2); a interface mostra a ordem relativa | Ordem precisa existir para combos previsíveis; números relativos são mais fáceis de ler |
| 2026-10-21 | Cobra Grande é aquática (além de Iara e Galafuz) | Coerência com a lenda e cria jogo novo no rio |
| 2026-10-21 | Dano de ambiente (Bateu, Tonto, Queimou) é sempre 1, sem multiplicar por Poder | Evita que o Poder comprado inflacione combos de ambiente |
| 2026-10-21 | Turista com 2 de vida (era 1 no GDD) | Com 1 de vida o latido derrotava antes do deslize importar |
| 2026-10-21 | Modelos do projeto: Haiku, Sonnet e Opus; Fable não é usado | Pedido do Marco; travado com `availableModels` em `.claude/settings.json` |
| 2026-10-21 | Golden passa a ser verificado por replay dos placements gravados (`make_golden.gd::replay`), não pelo solucionador; JSON inalterado | Mudança de motor/solucionador não deve alterar o golden; ele testa só `resolve` (P02 passo 1) |
