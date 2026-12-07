#!/usr/bin/env bash
# Gate completo: import + testes + validação de fases + relatório de margem.
# Termina com "GATE: OK" (código 0) ou "GATE: FALHOU" (código 1).
set -u
cd "$(dirname "$0")/.." || exit 2
mkdir -p reports
LOG="reports/gate.log"
: > "$LOG"
fail=0

step() {  # step <nome> <comando...>
  local name="$1"; shift
  echo "=== $name" | tee -a "$LOG"
  local out code
  out="$("$@" 2>&1)"; code=$?
  printf '%s\n' "$out" >> "$LOG"
  printf '%s\n' "$out" | grep -E "TESTES:|DESAFIO:|INFINITO:|^inf-[0-9]{4} |\[ERRO|FALHOU|RESULTADO:|Fase .*\[(SEM|SEM 3|PODER|PAR|MUITAS|MARGEM|ERRO)|Jogador sem gastar|Poder que facilita|SCRIPT ERROR|Parse Error|Failed to load script|^Fase " | grep -v "\[OK\]$"
  if [ $code -ne 0 ]; then echo "--- $name saiu com código $code"; fail=1; fi
  if printf '%s\n' "$out" | grep -qE "SCRIPT ERROR|Parse Error|Failed to load script"; then
    echo "--- $name teve erro de script"; fail=1
  fi
}

step "import"   bash tools/godot.sh import
step "testes"   bash tools/godot.sh test
step "fases"    bash tools/godot.sh validate
step "margem"   bash tools/godot.sh margin
step "desafio" bash tools/godot.sh daily --check

if [ $fail -eq 0 ]; then echo "GATE: OK"; exit 0; else echo "GATE: FALHOU (log completo em $LOG)"; exit 1; fi
