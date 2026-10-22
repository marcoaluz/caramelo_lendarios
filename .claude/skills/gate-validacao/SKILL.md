---
name: gate-validacao
description: Roda o gate completo de validação do Caramelo (import, testes, fases, margem de erro e, se pedido, playtest com capturas) num subagente Haiku barato e devolve o relatório curto. Use ao fim de toda tarefa de código e antes de qualquer commit.
argument-hint: [playtest]
context: fork
agent: qa-runner
---

Rode o gate do projeto.

1. Execute `bash tools/check_all.sh 2>&1 | tail -60`.
2. Se o argumento contiver `playtest`, execute também
   `bash tools/godot.sh playtest all reports/shots 2>&1 | grep -E "Vitória|ERROR|captura" | tail -80`.
3. Escreva `reports/ultimo_gate.md` com data (`date "+%F %H:%M"`), resultado, contagens e
   cada falha com a mensagem exata.
4. Responda em no máximo 15 linhas, começando por `GATE: OK` ou `GATE: FALHOU`.

Argumentos recebidos: $ARGUMENTS
