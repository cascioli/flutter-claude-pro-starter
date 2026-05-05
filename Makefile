.PHONY: help bootstrap clean get gen watch \
        run-dev run-staging run-prod \
        build-dev build-staging build-prod \
        test test-verbose test-integration coverage coverage-report \
        analyze format check doctor \
        icons splash i18n \
        secrets-scan

help:
	@echo "Flutter Starter — common commands"
	@echo ""
	@echo "Setup:"
	@echo "  make bootstrap        First-time setup (deps, codegen, hooks, choose backend)"
	@echo "  make get              flutter pub get"
	@echo "  make gen              one-shot build_runner"
	@echo "  make watch            build_runner --watch"
	@echo ""
	@echo "Run:"
	@echo "  make run-dev          run dev flavor"
	@echo "  make run-staging      run staging flavor"
	@echo "  make run-prod         run prod flavor (locally — for smoke tests)"
	@echo ""
	@echo "Build:"
	@echo "  make build-dev        build dev (apk + appbundle + ipa + web)"
	@echo "  make build-staging    build staging"
	@echo "  make build-prod       build prod (obfuscated)"
	@echo ""
	@echo "Test:"
	@echo "  make test             unit + golden tests"
	@echo "  make test-verbose     verbose output"
	@echo "  make test-integration patrol E2E tests"
	@echo "  make coverage         run with coverage"
	@echo "  make coverage-report  filtered coverage report"
	@echo ""
	@echo "Quality:"
	@echo "  make analyze          dart analyze"
	@echo "  make format           dart format ."
	@echo "  make check            format + analyze + test (full pre-commit)"
	@echo "  make doctor           flutter doctor + sanity checks"
	@echo "  make secrets-scan     scan for committed secrets"
	@echo ""
	@echo "Assets:"
	@echo "  make icons            regenerate launcher icons"
	@echo "  make splash           regenerate splash screens"
	@echo "  make i18n             regenerate slang translations"

# ─── Setup ───────────────────────────────────────────────────────────────

bootstrap:
	@bash scripts/bootstrap.sh

clean:
	flutter clean
	rm -rf build/ .dart_tool/ coverage/

get:
	flutter pub get

gen:
	dart run build_runner build --delete-conflicting-outputs

watch:
	dart run build_runner watch --delete-conflicting-outputs

# ─── Run ─────────────────────────────────────────────────────────────────

run-dev:
	flutter run --flavor dev -t lib/main_dev.dart --dart-define-from-file=config/dev/app_config.json

run-staging:
	flutter run --flavor staging -t lib/main_staging.dart --dart-define-from-file=config/staging/app_config.json

run-prod:
	flutter run --flavor prod -t lib/main_prod.dart --dart-define-from-file=config/prod/app_config.json

# ─── Build ───────────────────────────────────────────────────────────────

build-dev:
	flutter build appbundle --flavor dev -t lib/main_dev.dart --dart-define-from-file=config/dev/app_config.json
	flutter build apk --flavor dev -t lib/main_dev.dart --dart-define-from-file=config/dev/app_config.json
	flutter build web -t lib/main_dev.dart --dart-define-from-file=config/dev/app_config.json --output build/web_dev

build-staging:
	flutter build appbundle --flavor staging -t lib/main_staging.dart --dart-define-from-file=config/staging/app_config.json
	flutter build ipa --flavor staging -t lib/main_staging.dart --dart-define-from-file=config/staging/app_config.json
	flutter build web -t lib/main_staging.dart --dart-define-from-file=config/staging/app_config.json --output build/web_staging

build-prod:
	flutter build appbundle --flavor prod -t lib/main_prod.dart --dart-define-from-file=config/prod/app_config.json --obfuscate --split-debug-info=build/symbols/prod
	flutter build ipa --flavor prod -t lib/main_prod.dart --dart-define-from-file=config/prod/app_config.json --obfuscate --split-debug-info=build/symbols/prod
	flutter build web -t lib/main_prod.dart --dart-define-from-file=config/prod/app_config.json --output build/web_prod --release

# ─── Test ────────────────────────────────────────────────────────────────

test:
	flutter test

test-verbose:
	flutter test --reporter expanded

test-integration:
	patrol test

coverage:
	flutter test --coverage

coverage-report:
	@bash scripts/coverage_report.sh

# ─── Quality ─────────────────────────────────────────────────────────────

analyze:
	dart analyze --fatal-infos --fatal-warnings

format:
	dart format --line-length 100 .

check: format analyze test

doctor:
	flutter doctor -v
	@echo ""
	@echo "─── Project sanity ───"
	@test -f config/dev/app_config.json || echo "⚠️  config/dev/app_config.json missing (copy from .example.json)"
	@test -f config/prod/app_config.json || echo "⚠️  config/prod/app_config.json missing"

secrets-scan:
	@bash scripts/secrets_scan.sh

# ─── Assets ──────────────────────────────────────────────────────────────

icons:
	dart run flutter_launcher_icons

splash:
	dart run flutter_native_splash:create

i18n:
	dart run slang
