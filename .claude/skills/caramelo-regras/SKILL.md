---
name: caramelo-regras
description: Arquitetura e invariantes do motor de regras do Caramelo e os Lendários (grid 6x6, guardiões, invasores, eventos, solucionador). Use sempre que ler ou alterar scripts/rules*.gd, levels, solver ou a interface que consome eventos.
user-invocable: false
---

# Motor de regras — como está organizado

- **Especificação**: `docs/RULES.md` é a fonte única da verdade. Código cita a seção (`# RULES 4.4`).
- **Regras puras**: `scripts/rules.gd` (e futuros `scripts/rules/*.gd`). Funções `static`,
  sem Node, sem cena, sem `randi`, sem `Time`. Entrada: fase (Dictionary), posicionamentos
  (Array de `{type, cell: Vector2i, dir}`), Poder. Saída: `{win, events, combo, enemies}`.
- **Fases**: em `data/levels/<capitulo>/*.json`, carregadas por `scripts/level_loader.gd`
  (`LevelLoader`).
- **Solucionador**: `Rules.solve(level, power, max_size, limit)` testa os posicionamentos
  válidos chamando o mesmo `resolve` do jogo (com casas pré-calculadas, busca incremental,
  poda e dedupe). `limit` interrompe a busca cedo; o resultado informa `complete`.
  `Rules.solutions` devolve as soluções encontradas. Nunca crie uma cópia "rápida" das regras.
  Benchmark: `bash tools/godot.sh bench`.
- **Interface**: `scripts/main.gd` + `scripts/board.gd` só leem eventos e desenham.
  Nenhuma regra mora na interface.

## Invariantes (o revisor reprova se quebrar)
1. Determinismo: mesma entrada → mesma lista de eventos.
2. Dano de ambiente (Bateu, Tonto, Queimou) = 1 sempre. Dano de guardião = multiplicador × Poder.
3. Ordem global de ação = tabela 3.2 do RULES.md. A UI mostra a ordem **relativa**.
4. Invasor derrotado sai do grid na hora e libera a casa.
5. Toda fase do jogo passa em `bash tools/godot.sh validate`.
6. Todo novo `kind` de evento é documentado na seção 8 do RULES.md e tratado
   (mesmo que com um texto simples) em `main.gd::_animate`.

## Pegadinhas conhecidas
- `Vector2i` como chave de Dictionary funciona; use para ocupação (`occ[cell] = true`).
- Empurrões numa linha: processar do mais distante para o mais próximo (senão um invasor
  bate no outro que ainda vai andar).
- O Turista desliza; para no rio, em obstáculo (leva Bateu) ou ao ser derrotado.
- O Tratorzão nunca se move e não leva Bateu (evento `firm`).

## Como adicionar algo
Use a skill `nova-mecanica` (guardião, invasor, terreno) ou `nova-fase` (fases).
