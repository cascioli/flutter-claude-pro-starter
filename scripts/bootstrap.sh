#!/usr/bin/env bash
set -euo pipefail

# ─────────────────────────────────────────────────────────────────
# Flutter Starter — Bootstrap
# Run once after cloning. Configures backend choice, copies example
# configs, installs deps, and runs codegen.
# ─────────────────────────────────────────────────────────────────

cyan()  { printf "\033[36m%s\033[0m\n" "$*"; }
green() { printf "\033[32m%s\033[0m\n" "$*"; }
yellow(){ printf "\033[33m%s\033[0m\n" "$*"; }
red()   { printf "\033[31m%s\033[0m\n" "$*"; }

cd "$(dirname "$0")/.."

cyan "═════════════════════════════════════════════"
cyan "  Flutter Starter Bootstrap"
cyan "═════════════════════════════════════════════"

# 1. Check tooling
command -v flutter >/dev/null 2>&1 || { red "✗ flutter not found in PATH"; exit 1; }
command -v dart >/dev/null 2>&1 || { red "✗ dart not found in PATH"; exit 1; }
command -v python3 >/dev/null 2>&1 || { yellow "⚠ python3 not found — Claude hooks will not work"; }

green "✓ tooling present"

# 2. Choose backend
if [[ -z "${BACKEND:-}" ]]; then
  echo ""
  echo "Choose your backend:"
  echo "  1) Firebase  (Auth + Firestore + Crashlytics + Remote Config)"
  echo "  2) Supabase  (Auth + Postgres + Realtime + Storage)"
  read -rp "Selection [1/2]: " backend_choice
  case "$backend_choice" in
    1) BACKEND=firebase ;;
    2) BACKEND=supabase ;;
    *) red "Invalid selection"; exit 1 ;;
  esac
fi
green "✓ backend: $BACKEND"

# 3. Copy example configs (if they don't already exist)
for env in dev staging prod; do
  src="config/$env/app_config.example.json"
  dst="config/$env/app_config.json"
  if [[ ! -f "$dst" ]]; then
    cp "$src" "$dst"
    # Substitute backend in the config
    if command -v sed >/dev/null 2>&1; then
      sed -i.bak "s/\"BACKEND\": \"[a-z]*\"/\"BACKEND\": \"$BACKEND\"/" "$dst" && rm "$dst.bak"
    fi
    yellow "→ created $dst (edit it with your real values; it is gitignored)"
  fi
done

# 4. Comment out the unused backend in pubspec.yaml
if [[ "$BACKEND" == "firebase" ]]; then
  yellow "→ Supabase deps left in pubspec.yaml — remove them manually if not needed"
else
  yellow "→ Firebase deps left in pubspec.yaml — remove them manually if not needed"
fi

# 5. Install deps
cyan "→ flutter pub get"
flutter pub get

# 6. Code generation
cyan "→ build_runner"
dart run build_runner build --delete-conflicting-outputs || yellow "  (codegen failed — run 'make gen' once you've configured your models)"

# 7. Make hooks executable
chmod +x .claude/hooks/*.py 2>/dev/null || true
chmod +x scripts/*.sh 2>/dev/null || true
green "✓ hook scripts marked executable"

# 8. Init git if not already
if [[ ! -d .git ]]; then
  cyan "→ git init"
  git init -q
  git checkout -b main -q
fi

# 9. Suggest next steps
echo ""
green "═════════════════════════════════════════════"
green "  Bootstrap complete!"
green "═════════════════════════════════════════════"
echo ""
echo "Next steps:"
echo "  1. Edit config/{dev,staging,prod}/app_config.json with real values"
echo "  2. Set up your $BACKEND project and add credentials"
echo "     - Firebase: run 'flutterfire configure' for each flavor"
echo "     - Supabase: add SUPABASE_URL and SUPABASE_ANON_KEY to each app_config.json"
echo "  3. Configure flavors in android/app/build.gradle and ios/Runner.xcodeproj"
echo "     (see docs/SETUP.md for step-by-step)"
echo "  4. Run 'make run-dev' to launch"
echo ""
echo "For Claude Code:"
echo "  - Open this folder in Claude Code; CLAUDE.md and hooks load automatically"
echo "  - Try /new-feature, /design-system, /check-security"
echo ""
