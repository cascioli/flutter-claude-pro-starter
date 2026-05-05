#!/usr/bin/env bash
set -euo pipefail

# Filtered coverage report for the starter template.
# Only counts business-logic files; UI widgets are not coverage-gated.

THRESHOLD=80
LCOV=coverage/lcov.info

if [[ ! -f "$LCOV" ]]; then
  echo "✗ $LCOV not found. Run 'make coverage' first." >&2
  exit 1
fi

# Tracked patterns
INCLUDE_PATTERNS=(
  "lib/core/"
  "lib/features/.*/data/"
  "lib/features/.*/domain/"
)
EXCLUDE_PATTERNS=(
  "\\.g\\.dart$"
  "\\.freezed\\.dart$"
  "\\.gr\\.dart$"
  "lib/l10n/"
)

awk -v include="$(printf "%s|" "${INCLUDE_PATTERNS[@]}" | sed 's/|$//')" \
    -v exclude="$(printf "%s|" "${EXCLUDE_PATTERNS[@]}" | sed 's/|$//')" '
BEGIN { keep = 0; total_lines = 0; hit_lines = 0; }
/^SF:/ {
  file = substr($0, 4)
  keep = (file ~ include) && !(file ~ exclude)
  if (keep) printf "\n[%s]\n", file
  file_lines = 0; file_hits = 0;
  next
}
/^DA:/ && keep {
  split(substr($0, 4), parts, ",")
  hits = parts[2] + 0
  file_lines++; total_lines++
  if (hits > 0) { file_hits++; hit_lines++ }
}
/^end_of_record/ && keep {
  pct = file_lines == 0 ? 0 : (file_hits * 100.0 / file_lines)
  printf "  %d/%d lines covered (%.1f%%)\n", file_hits, file_lines, pct
  keep = 0
}
END {
  pct = total_lines == 0 ? 0 : (hit_lines * 100.0 / total_lines)
  printf "\n──────────────────────────────────────────\n"
  printf "Tracked coverage: %d/%d lines = %.1f%%\n", hit_lines, total_lines, pct
  printf "Threshold: %d%%\n", '"$THRESHOLD"'
  if (pct < '"$THRESHOLD"') {
    printf "❌ BELOW THRESHOLD\n"
    exit 1
  } else {
    printf "✅ OK\n"
  }
}
' "$LCOV" | tee coverage/coverage_summary.txt
