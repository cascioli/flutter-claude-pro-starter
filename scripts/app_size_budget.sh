#!/usr/bin/env bash
set -euo pipefail

# App size budget gate for CI.
# Warns (but doesn't fail) if release artifacts exceed configured limits.
# Tune these for your app.

BUDGET_AAB_MB=80
BUDGET_IPA_MB=120

shopt -s nullglob

over_budget=0

for f in build/app/outputs/bundle/prodRelease/*.aab build/**/outputs/**/*.aab; do
  [[ -f "$f" ]] || continue
  size_mb=$(($(stat -f%z "$f" 2>/dev/null || stat -c%s "$f") / 1024 / 1024))
  echo "AAB: $f → ${size_mb} MB (budget ${BUDGET_AAB_MB} MB)"
  if (( size_mb > BUDGET_AAB_MB )); then
    echo "  ⚠️ over budget"
    over_budget=$((over_budget + 1))
  fi
done

for f in build/ios/ipa/*.ipa; do
  [[ -f "$f" ]] || continue
  size_mb=$(($(stat -f%z "$f" 2>/dev/null || stat -c%s "$f") / 1024 / 1024))
  echo "IPA: $f → ${size_mb} MB (budget ${BUDGET_IPA_MB} MB)"
  if (( size_mb > BUDGET_IPA_MB )); then
    echo "  ⚠️ over budget"
    over_budget=$((over_budget + 1))
  fi
done

if (( over_budget > 0 )); then
  echo ""
  echo "⚠️  $over_budget artifact(s) over size budget. Consider splitting assets, removing unused deps, or enabling more aggressive obfuscation."
  # Don't fail the build, just warn. Change `exit 0` to `exit 1` to enforce.
fi
exit 0
