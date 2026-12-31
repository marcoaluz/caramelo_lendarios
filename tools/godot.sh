#!/usr/bin/env bash
# Wrapper do Godot 4.7 para o projeto Caramelo e os Lendários.
# Uso: bash tools/godot.sh <import|test|validate|margin|check|generate|daily|infinite|golden|bench|hints|determinism|perf|stars|audit|fps|playtest|video|mapa|cartas|run|raw> [args...]
# Windows (Git Bash): export GODOT="/c/Godot/Godot_v4.7-stable_win64_console.exe"
# Teto de tempo: GT segundos (padrão 900; generate usa 86400). Ex.: GT=3600 bash tools/godot.sh generate cap1 --only c1-19
set -u
cd "$(dirname "$0")/.." || exit 2

GODOT_BIN="${GODOT:-}"
if [ -z "$GODOT_BIN" ]; then
  for c in godot4 godot Godot_v4.7-stable_win64_console.exe Godot_v4.7-stable_linux.x86_64; do
    if command -v "$c" >/dev/null 2>&1; then GODOT_BIN="$c"; break; fi
  done
fi
if [ -z "$GODOT_BIN" ]; then
  echo "ERRO: Godot não encontrado. Defina a variável GODOT com o caminho do executável 4.7 (versão console no Windows)." >&2
  exit 2
fi

TO=""
if command -v timeout >/dev/null 2>&1; then TO="timeout"; fi

headless() {  # roda sem janela
  if [ -n "$TO" ]; then $TO "${GT:-900}" "$GODOT_BIN" --headless --path . "$@"; else "$GODOT_BIN" --headless --path . "$@"; fi
}

windowed() {  # roda com janela (playtest com capturas)
  local pre=()
  if [ "$(uname -s)" = "Linux" ] && [ -z "${DISPLAY:-}" ] && command -v xvfb-run >/dev/null 2>&1; then
    pre=(xvfb-run -a -s "-screen 0 1280x1400x24")
  fi
  if [ -n "$TO" ]; then pre=($TO "${GT:-1800}" "${pre[@]}"); fi
  "${pre[@]}" "$GODOT_BIN" --path . --rendering-method gl_compatibility "$@"
}

cmd="${1:-}"; shift || true
case "$cmd" in
  import)   headless --import ;;
  test)     headless --script res://tools/run_tests.gd -- "$@" ;;
  validate) # fases dos capítulos e, depois, o bloco do Modo Infinito (P26, INFINITO §5.3)
            # e o Desafio do Dia do lançamento (P28, DESAFIO §8)
            headless --script res://tools/validate_levels.gd -- "$@"; vc=$?
            headless --script res://tools/generate_infinite.gd -- --check || vc=1
            headless --script res://tools/generate_daily.gd -- --check --lancamento || vc=1
            exit $vc ;;
  margin)   headless --script res://tools/margin_report.gd -- "$@" ;;
  check)    headless --script res://tools/check_level.gd -- "$@" ;;
  generate) GT="${GT:-86400}" headless --script res://tools/generate_levels.gd -- "$@" ;;
  daily)    GT="${GT:-86400}" headless --script res://tools/generate_daily.gd -- "$@" ;;
  infinite) GT="${GT:-86400}" headless --script res://tools/generate_infinite.gd -- "$@" ;;
  mapa)     headless --script res://tools/gen_mapa.gd -- "$@" ;;  # P52: grava data/mapa.json (PROGRESSAO §23.9); --check só confere
  cartas)   headless --script res://tools/bake_cards.gd -- "$@" ;;  # máscaras e medidas das cartas; --check só confere
  golden)   headless --script res://tools/make_golden.gd -- "$@" ;;
  bench)    headless --script res://tools/bench_solver.gd -- "$@" ;;
  hints)    headless --script res://tools/make_hints.gd -- "$@" ;;
  determinism) headless --script res://tools/determinism_check.gd -- "$@" ;;
  perf)     headless --script res://tools/perf_report.gd -- "$@" ;;
  stars)    headless --script res://tools/simulate_stars.gd -- "$@" ;;  # P46: só mede, fora do gate (PROGRESSAO §22.9)
  audit)    GT="${GT:-7200}" headless --script res://tools/audit_levels.gd -- "$@" ;;  # P32: só mede, fora do gate
  fps)      windowed --script res://tools/fps_playtest.gd -- "$@" ;;
  playtest) windowed --script res://tools/playtest.gd -- "$@" ;;
  video)    # P37: vídeo de ~30 s de um capítulo (Movie Maker, MJPEG em .avi); precisa de janela
            # Uso: bash tools/godot.sh video <cap1|cap2|cap3> <arquivo.avi> [pasta_quadros_png]
            if [ $# -lt 2 ]; then echo "Uso: bash tools/godot.sh video <cap1|cap2|cap3> <arquivo.avi> [pasta_quadros]"; exit 2; fi
            vcap="$1"; vout="$2"; shift 2
            mkdir -p "$(dirname "$vout")"
            vout="$(cd "$(dirname "$vout")" && pwd)/$(basename "$vout")"
            if command -v cygpath >/dev/null 2>&1; then vout="$(cygpath -m "$vout")"; fi
            vshots=()
            if [ $# -ge 1 ]; then
              mkdir -p "$1"; vshots=("$(cd "$1" && pwd)")
              if command -v cygpath >/dev/null 2>&1; then vshots=("$(cygpath -m "${vshots[0]}")"); fi
            fi
            # O Movie Maker usa o window_*_override do projeto (450x800) como tamanho do vídeo e a
            # janela é cortada à altura do monitor: um override.cfg temporário fixa 720x1280 e o
            # esticamento "viewport" (a tela é desenhada em 720x1280 exatos). Apagado no fim.
            if [ -e override.cfg ]; then echo "ERRO: override.cfg já existe; não vou sobrescrever." >&2; exit 2; fi
            trap 'rm -f override.cfg' EXIT
            printf '[display]\nwindow/size/window_width_override=720\nwindow/size/window_height_override=1280\nwindow/stretch/mode="viewport"\nwindow/stretch/aspect="keep"\n' > override.cfg
            GT="${GT:-600}" windowed --resolution 720x1280 --write-movie "$vout" --fixed-fps 30 \
              --script res://tools/record_demo.gd -- "$vcap" "${vshots[@]}" ;;
  run)      windowed ;;
  raw)      headless "$@" ;;
  *) echo "Uso: bash tools/godot.sh <import|test|validate|margin|check|generate|daily|infinite|golden|bench|hints|determinism|perf|stars|audit|fps|playtest|video|mapa|cartas|run|raw> [args]"; exit 2 ;;
esac
