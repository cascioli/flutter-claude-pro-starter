# CLAUDE.md — Project Rules & Context

> **This file is loaded automatically by Claude Code at session start.**
> It defines architecture rules, conventions, and what Claude must NEVER do.

---

## 🎯 Project Identity

This is a **professional Flutter app** targeting **iOS, Android, and Web**.
Backend: **Firebase** OR **Supabase** (chosen at bootstrap, see `lib/core/config/`).
Single senior developer. Quality and maintainability over speed.

---

## 🏛️ Architecture — NON-NEGOTIABLE

### Folder structure: feature-first

```
lib/
├── app/                  # App entry, MaterialApp, providers root
├── core/                 # Shared infra (no business logic)
│   ├── config/           # Env, flavors, AppConfig
│   ├── error/            # AppFailure types
│   ├── logger/           # Structured logger
│   ├── network/          # Dio + interceptors (only if REST)
│   ├── storage/          # Secure storage wrappers
│   ├── router/           # go_router config
│   ├── result/           # Result<S, F> pattern
│   └── extensions/       # Dart/Flutter extensions
├── design_system/        # Tokens, theme, reusable widgets
│   ├── tokens/           # Colors, spacing, typography, radius
│   ├── theme/            # ThemeData light/dark
│   ├── components/       # Buttons, inputs, cards, dialogs...
│   └── responsive/       # Breakpoints + LayoutBuilder helpers
├── features/             # ⭐ ONE FOLDER PER FEATURE
│   └── <feature_name>/
│       ├── data/         # Repositories impl, DTOs, data sources
│       ├── domain/       # Entities, repository interfaces, use cases (only if complex)
│       └── presentation/ # Screens, widgets, Riverpod notifiers
└── l10n/                 # Slang generated translations
```

### Rules
- **A feature NEVER imports from another feature.** If two features share code → it goes in `core/` or `design_system/`.
- **Presentation NEVER calls data sources directly.** Always through a repository.
- **Domain layer is OPTIONAL** — add only when business logic warrants it. Don't create empty `domain/` folders.
- Files: `snake_case.dart`. Classes: `PascalCase`. Providers: `xxxProvider` (camelCase).
- **One screen = one file.** Sub-widgets stay in the same file unless reused.

---

## 🛠️ Tech Stack — DO NOT SUBSTITUTE

| Concern | Tool | Why |
|---|---|---|
| State | `flutter_riverpod` + `riverpod_generator` | Compile-time safety, scalable, testable |
| Routing | `go_router` | Declarative, deep links, web-friendly |
| Models | `freezed` + `json_serializable` | Immutable, sealed unions for Result |
| HTTP (if needed) | `dio` + `retrofit` | Interceptors for auth/logging |
| Errors | `Result<S, AppFailure>` (custom, in `core/result/`) | Explicit error handling |
| Logger | `logger` package + custom wrapper | Structured, env-aware |
| Secure storage | `flutter_secure_storage` | Keychain/Keystore backed |
| i18n | `slang` | Type-safe, no codegen runtime cost |
| Tests | `flutter_test`, `mocktail`, `patrol`, `golden_toolkit` | Standard + E2E + visual |
| Lint | `very_good_analysis` | Strictest community ruleset |

**If you think a different package is better, propose it in chat first. Do not silently swap dependencies.**

---

## 🚫 What Claude MUST NEVER Do

These are enforced by hooks (see `.claude/hooks/`) but stated here for clarity:

1. **Never write secrets in source code.** No API keys, no tokens, no passwords. Use `--dart-define-from-file` (config files in `config/<flavor>/`, gitignored).
2. **Never modify protected files without explicit user confirmation.** Protected files:
   - `lib/app/app.dart`
   - `lib/core/router/app_router.dart`
   - `lib/core/config/app_config.dart`
   - `analysis_options.yaml`
   - `pubspec.yaml` (dependencies — adding allowed, removing/changing versions requires confirmation)
   - `codemagic.yaml`
   - `.claude/**` (anything in here)
3. **Never delete or comment out existing tests.** If a test fails after your change, fix the code or fix the test explicitly — never silence it.
4. **Never bypass the linter.** No `// ignore:` comments unless the user explicitly asks for one with justification.
5. **Never commit directly to `main`.** All work goes on feature branches: `feat/`, `fix/`, `chore/`, `docs/`.
6. **Never use `print()`.** Use the logger from `lib/core/logger/`.
7. **Never use `setState` in new code.** Use Riverpod notifiers.
8. **Never hardcode strings shown to users.** Use `slang` translations (`t.feature.key`).
9. **Never hardcode colors, spacing, or text styles.** Use design tokens.

---

## ✅ What Claude MUST Always Do

1. **Read the relevant feature folder before editing it.** Understand existing patterns.
2. **For every new feature: create skeleton with data/presentation, write the notifier, then the screen, then the test.**
3. **For every new screen: include responsive layout** (mobile / tablet / desktop breakpoints from `design_system/responsive/`).
4. **For every new public function/class: add a `///` dartdoc.**
5. **Run `make analyze` mentally before declaring work done.** Lint must pass.
6. **When in doubt about architecture: ASK.** Don't guess.

---

## 🎨 Design System Rules

Every visual element comes from `lib/design_system/`:
- Colors → `AppColors` (in `tokens/colors.dart`)
- Spacing → `AppSpacing` (4, 8, 12, 16, 24, 32, 48, 64)
- Typography → `AppTypography` (mapped to ThemeData textTheme)
- Radii → `AppRadius`
- Components → `lib/design_system/components/`

**Never inline `Color(0xFF...)` or `EdgeInsets.all(13)` in feature code.** If a needed value is missing, add it to tokens first.

For visual generation help, use the `/design-system` skill.

---

## 🌍 Environments

Three flavors: `dev`, `staging`, `prod`. Each has:
- `config/<flavor>/app_config.json` (gitignored, see `.example.json`)
- Different bundle ID / package suffix
- Different Firebase/Supabase project

Run with: `make run-dev` / `make run-staging` / `make run-prod`.

`AppConfig` is initialized from `--dart-define-from-file` in `main_<flavor>.dart`.

---

## 🧪 Testing Rules

- **Unit tests required for:** all use cases, all repositories, all Riverpod notifiers (business logic).
- **Golden tests required for:** every new component in `design_system/components/`.
- **Patrol/integration tests required for:** every critical user flow (auth, checkout, payment).
- **Coverage target:** 80% for `lib/core/`, `lib/features/*/data/`, `lib/features/*/domain/`. Widgets are not coverage-counted.
- **Test naming:** `<file_name>_test.dart`, mirror folder structure under `test/`.

Use `/run-tests` slash command for the full suite.

---

## 📝 Commit & Branch Conventions

- Branches: `feat/short-desc`, `fix/short-desc`, `chore/short-desc`, `docs/short-desc`
- Commits: Conventional Commits → `feat(auth): add biometric login`
- One PR = one feature/fix. No mega-PRs.

---

## 🧭 Decision Records

Every significant technical decision goes in `docs/adr/` as a numbered ADR.
Use `/adr-create` to scaffold a new one.

---

## 🔌 MCP & Tooling

This project expects (optionally) these MCP servers configured:
- **GitHub MCP** — for issue/PR awareness
- **Firebase MCP** (if using Firebase) — for Firestore inspection
- **Supabase MCP** (if using Supabase)

See `docs/MCP_SETUP.md` for installation.

---

## 🆘 When Things Break

- Build issues → `make doctor`
- Test failures → `make test-verbose`
- Stuck on architecture? → re-read this file, then ask the user.
