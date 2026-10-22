# Decisões de design

Registro de decisões que mudam ou detalham o GDD. Uma linha por decisão, mais recente no topo.

| Data | Decisão | Motivo |
| --- | --- | --- |
| 2026-10-21 | p09 "Turista no rio" refeita de novo (reprovada pelo revisor: nenhuma solução fazia o turista escorregar): mapa `....~.` / `..###.` / `#...~#` / `..###.` / `....~.` / `....~.`; turista (3,2) em beco de pedras com o rio a leste, grileiro (3,5), lenhador (5,5); mão caramelo/saci/iara e par=3 mantidos; dica mantida ("Empurre o turista: ele escorrega até parar no rio ou numa pedra.", 63 car.). Antes: nv1=3, nv2=47, sem splash. Depois: nv1=4, nv2=71, mínimo 2 guardiões em Poder 2. Golden regenerado só para proto-09; BASE_COUNTS[8]=4 | As 4 soluções de Poder 1 têm o turista levando latido de oeste, deslizando e dando splash no rio (pedras ao norte/sul e pedras nas diagonais barram Bateu e Saci; o turista só cai com o latido). Iara (4,5) e Saci cuidam do grileiro e do lenhador. Regra 4 ok (71 <= 25x4; economiza só 1 guardião). `tools/generate_levels.gd` ganhou a exigência `turista_splash_all` (toda solução com splash) |
| 2026-10-21 | Ordem global de ação dos 12 guardiões fixada (RULES 3.2); a interface mostra a ordem relativa | Ordem precisa existir para combos previsíveis; números relativos são mais fáceis de ler |
| 2026-10-21 | Cobra Grande é aquática (além de Iara e Galafuz) | Coerência com a lenda e cria jogo novo no rio |
| 2026-10-21 | Dano de ambiente (Bateu, Tonto, Queimou) é sempre 1, sem multiplicar por Poder | Evita que o Poder comprado inflacione combos de ambiente |
| 2026-10-21 | Turista com 2 de vida (era 1 no GDD) | Com 1 de vida o latido derrotava antes do deslize importar |
| 2026-10-21 | Modelos do projeto: Haiku, Sonnet e Opus; Fable não é usado | Pedido do Marco; travado com `availableModels` em `.claude/settings.json` |
| 2026-10-21 | Golden passa a ser verificado por replay dos placements gravados (`make_golden.gd::replay`), não pelo solucionador; JSON inalterado | Mudança de motor/solucionador não deve alterar o golden; ele testa só `resolve` (P02 passo 1) |
