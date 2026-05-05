#!/usr/bin/env bash
set -euo pipefail

# Lightweight secret scanner. Run before commit.
# For more thorough scans, integrate trufflehog or gitleaks in CI.

cd "$(dirname "$0")/.."

PATTERNS=(
  # AWS Access Key
  'AKIA[0-9A-Z]{16}'
  # Google API Key
  'AIza[0-9A-Za-z_-]{35}'
  # Stripe live secret key
  'sk_live_[0-9A-Za-z]{24,}'
  # Stripe test secret key (warn only)
  'sk_test_[0-9A-Za-z]{24,}'
  # Slack tokens
  'xox[baprs]-[A-Za-z0-9-]{10,}'
  # Generic bearer tokens
  'bearer\s+[a-zA-Z0-9._-]{20,}'
  # Private keys
  '-----BEGIN (RSA |EC |DSA |OPENSSH )?PRIVATE KEY-----'
  # Generic assignments
  '(api[_-]?key|apikey|secret|password|passwd|token)\s*[:=]\s*["'"'"'][A-Za-z0-9_-]{16,}["'"'"']'
)

EXCLUDE_DIRS=(
  '.git' '.dart_tool' 'build' 'ios/Pods' 'android/.gradle'
  'config' 'scripts' '.claude/hooks'
)

EXCLUDE_FILES=(
  '*.example.json' '*.example.yaml' '*.lock' '*.lockb' '*.png' '*.jpg' '*.jpeg' '*.gif' '*.webp' '*.ico'
)

# Build exclude args
exc_dirs=""; for d in "${EXCLUDE_DIRS[@]}"; do exc_dirs="$exc_dirs --exclude-dir=$d"; done
exc_files=""; for f in "${EXCLUDE_FILES[@]}"; do exc_files="$exc_files --exclude=$f"; done

found=0
for p in "${PATTERNS[@]}"; do
  # shellcheck disable=SC2086
  if matches=$(grep -rEnIH $exc_dirs $exc_files "$p" . 2>/dev/null); then
    if [[ -n "$matches" ]]; then
      echo "⚠️  Possible secret matching pattern: $p"
      echo "$matches" | sed 's/^/    /'
      echo
      found=$((found + 1))
    fi
  fi
done

if [[ $found -gt 0 ]]; then
  echo "❌ Found $found pattern(s) with potential secrets. Review above and remediate." >&2
  exit 1
else
  echo "✅ No obvious secrets found"
fi
