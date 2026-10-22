#!/usr/bin/env bash
# Roda a fila de prompts sozinha: um prompt por sessão nova do Claude Code.
# Uso (Git Bash):  bash tools/run_queue.sh [orcamento_por_prompt_usd] [orcamento_total_usd]
# Para parar com segurança: crie um arquivo chamado STOP na raiz do projeto.
set -u
cd "$(dirname "$0")/.." || exit 2
POR_PROMPT="${1:-6}"
TOTAL_MAX="${2:-60}"
mkdir -p logs
gasto="0"
travadas=0

pendentes() { grep -c '^- \[ \] P' docs/STATUS.md 2>/dev/null || echo 0; }

while :; do
  [ -f STOP ] && { echo "STOP encontrado. Parando."; break; }
  antes="$(pendentes)"
  [ "$antes" -eq 0 ] && { echo "FILA CONCLUÍDA."; break; }
  if awk -v g="$gasto" -v m="$TOTAL_MAX" 'BEGIN{exit !(g>=m)}'; then
    echo "Orçamento total de US\$ $TOTAL_MAX atingido (gasto estimado: US\$ $gasto)."; break
  fi
  ts="$(date +%Y%m%d_%H%M%S)"
  echo "[$ts] Executando próximo prompt ($antes pendentes, gasto estimado US\$ $gasto)..."
  claude -p "/executar-fila 1" \
    --model sonnet \
    --permission-mode acceptEdits \
    --permission-prompts none \
    --max-budget-usd "$POR_PROMPT" \
    --output-format json > "logs/run_$ts.json" 2> "logs/run_$ts.err"
  codigo=$?
  custo="$(grep -o '"total_cost_usd":[0-9.]*' "logs/run_$ts.json" | tail -1 | cut -d: -f2)"
  gasto="$(awk -v g="$gasto" -v c="${custo:-0}" 'BEGIN{printf "%.2f", g+c}')"
  depois="$(pendentes)"
  echo "  código=$codigo custo=US\$ ${custo:-?} pendentes: $antes -> $depois"
  if [ "$depois" -ge "$antes" ]; then
    travadas=$((travadas + 1))
    echo "  Nenhum prompt saiu da fila ($travadas seguida(s))."
    [ $travadas -ge 2 ] && { echo "Travou 2 vezes seguidas. Veja logs/ e docs/BLOQUEIOS.md."; break; }
  else
    travadas=0
  fi
done
echo "Fim. Gasto estimado: US\$ $gasto. Relatórios: logs/, docs/STATUS.md, docs/BLOQUEIOS.md"
