#!/usr/bin/env bash
# Confere a cobertura de linhas de uma pasta a partir do lcov.info.
# Uso: tool/check_coverage.sh [pasta] [meta%] [arquivo lcov]
# Exemplo: tool/check_coverage.sh lib/core 90 coverage/lcov.info
set -euo pipefail

dir="${1:-lib/core}"
min="${2:-90}"
lcov="${3:-coverage/lcov.info}"

if [[ ! -f "$lcov" ]]; then
  echo "Arquivo $lcov não encontrado. Rode antes: flutter test --coverage" >&2
  exit 1
fi

awk -v dir="$dir" -v min="$min" '
  /^SF:/ { file = substr($0, 4); inside = index(file, dir "/") == 1 }
  /^LF:/ && inside { lf = substr($0, 4); total += lf }
  /^LH:/ && inside {
    lh = substr($0, 4); hit += lh
    printf "  %-40s %4d/%-4d %6.1f%%\n", file, lh, lf, (lf ? 100 * lh / lf : 100)
  }
  END {
    if (total == 0) { print "Nenhuma linha encontrada em " dir; exit 1 }
    pct = 100 * hit / total
    printf "Cobertura de %s: %d/%d linhas = %.1f%% (meta: %s%%)\n", dir, hit, total, pct, min
    if (pct < min) { print "Abaixo da meta."; exit 1 }
  }
' "$lcov"
