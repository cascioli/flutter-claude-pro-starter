# 🚀 ClauDart Pro
**The Secure Flutter-Claude-Pro-Starter Template**

> A production-grade starter template for Flutter apps targeting **iOS, Android, and Web**, optimized for development with **Claude Code**.

This template encodes a single senior developer's opinions about how a serious Flutter app should be built. It is intentionally opinionated. If you disagree with a choice, fork the template and change it — but read the corresponding ADR first to understand the trade-off.

---

## What's in the box

### Architecture
- **Feature-first** folder structure (no Clean Architecture cargo cult)
- **Riverpod** for state management with code generation
- **go_router** for navigation (deep links work on web out of the box)
- **`Result<S, AppFailure>`** sealed type — no thrown exceptions in business logic
- **One backend at a time** — pick Firebase or Supabase at bootstrap; both ship as canonical examples

### Design
- Token-based design system (colors, spacing, typography, radius)
- Light + dark themes built from tokens
- Responsive helpers based on Material 3 window size classes
- Built-in accessibility (Semantics, 48dp touch targets, RTL support)
- Golden tests for every design system component

### Quality & Safety
- `very_good_analysis` strict linting + custom rules
- Coverage gate (80%) on logic only — not widgets (see ADR-0006)
- Lefthook pre-commit / pre-push / commit-msg hooks
- Conventional Commits enforced
- Secrets scanner (`make secrets-scan`)
- Three Flutter flavors: `dev` / `staging` / `prod` with compile-time config

### Claude Code integration ⭐
- **`CLAUDE.md`** — comprehensive project rules loaded automatically
- **Hooks** that block real footguns:
  - Secrets in source code
  - Edits to architectural files without approval
  - `setState` and `print()` in feature code
  - Hardcoded colors / spacing
  - Commenting out tests
  - `rm -rf` on critical paths
  - Force pushes, direct commits to `main`
  - Bypassing `--no-verify`
- **Skills** (custom slash commands):
  - `/new-feature` — scaffold a complete feature with all layers
  - `/new-screen` — add a screen with route, golden test, translations
  - `/design-system` — work with the design system tokens, no inline styles
  - `/check-security` — audit secrets, storage, network, build hardening
  - `/run-tests` — full suite + coverage report
  - `/adr-create` — scaffold an Architecture Decision Record
- Auto-format + analyze after every Claude edit
- Pre-handoff checklist injected automatically

### CI/CD
- Codemagic workflows for dev / staging / prod
- Quality gate on every build (format, analyze, test, coverage, secrets)
- Auto-deploy: dev → APK artifact, staging → TestFlight + Internal track, prod → tagged release
- App size budget warnings
- Obfuscation + symbol upload for prod

---

## Quick start

```bash
# 1. Clone and bootstrap
git clone <your-repo> myapp
cd myapp
make bootstrap          # asks Firebase or Supabase, installs deps, runs codegen

# 2. Configure your backend (see docs/SETUP.md)
flutterfire configure ...   # if you chose Firebase
# or set SUPABASE_URL/ANON_KEY in config/<flavor>/app_config.json

# 3. Run
make run-dev
```

Then open the project in Claude Code and try `/new-feature`.

---

## Project structure

```
.
├── .claude/                  Claude Code config (hooks, skills, settings)
├── android/                  Android native (configure flavors here once)
├── ios/                      iOS native (configure schemes here once)
├── web/                      Web build target
├── config/                   Per-flavor config (gitignored; .example.json committed)
│   ├── dev/
│   ├── staging/
│   └── prod/
├── docs/
│   ├── adr/                  Architecture Decision Records
│   ├── SETUP.md              One-time setup guide
│   └── MCP_SETUP.md          MCP server recommendations
├── integration_test/         Patrol E2E tests
├── lib/
│   ├── app/                  Root MaterialApp
│   ├── core/                 Shared infrastructure (no business logic)
│   ├── design_system/        Tokens, theme, components, responsive
│   ├── features/             One folder per business capability
│   ├── l10n/                 slang i18n source files + generated
│   ├── main_dev.dart         Entry points per flavor
│   ├── main_staging.dart
│   └── main_prod.dart
├── scripts/                  Bootstrap, coverage, secrets, size budget
├── test/
│   ├── unit/                 Logic tests (coverage-gated)
│   ├── golden/               Visual regression tests
│   └── helpers/              Shared test utilities
├── analysis_options.yaml     very_good_analysis + custom rules
├── codemagic.yaml            CI/CD workflows
├── CLAUDE.md                 ⭐ project rules for Claude Code
├── lefthook.yml              git hooks
├── Makefile                  every common command
├── pubspec.yaml              dependencies
└── slang.yaml                i18n config
```

---

## Common commands

```bash
make help                # list all commands
make run-dev             # run dev flavor
make build-prod          # release build with obfuscation
make test                # unit + golden
make test-integration    # patrol E2E
make coverage            # with coverage report
make analyze             # dart analyze (strict)
make check               # format + analyze + test (full local CI)
make secrets-scan        # scan repo for committed secrets
make doctor              # flutter doctor + project sanity checks
```

---

## Architecture Decision Records

All major decisions are documented and immutable. Start with `docs/adr/README.md`.

Notable ADRs:
- **0001** — Why feature-first
- **0002** — Why Riverpod over Bloc
- **0003** — Why go_router
- **0004** — Why `Result<S, F>` instead of exceptions
- **0005** — Three flavors (dev / staging / prod)
- **0006** — Coverage gate on logic only, not widgets

---

## Working with Claude Code

Open this folder in Claude Code. Everything wires up automatically:

1. `CLAUDE.md` is read at session start — Claude knows the rules.
2. Hooks load from `.claude/settings.json` — dangerous actions are blocked.
3. Skills appear as slash commands — try `/new-feature` first.
4. After every edit, the post-tool hook runs `dart format` + `dart analyze` and reports back.
5. When Claude thinks it's done, the stop hook injects a checklist.

The skills do most of the heavy lifting. Don't ask Claude "create a new feature called orders with these screens..." — type `/new-feature` and let the skill walk you through it.

---

## Maintaining the template

- Every new architectural choice gets an ADR.
- Every new design-system primitive gets a golden test.
- Every new use case gets a unit test before being merged.
- Every flagged hook block gets a postmortem comment in code or in an ADR — don't just "work around" the hook.

---

## Contributing

We welcome and appreciate contributions from the community! Whether you want to fix a bug, improve the documentation, or propose a new feature, your help makes **ClauDart Pro** better.

Because this template is highly opinionated and prioritizes security, we enforce strict architectural guidelines and a **Developer Certificate of Origin (DCO)** for all commits. 

Before you start writing code or submit a Pull Request, please read our [Contributing Guidelines](CONTRIBUTING.md) to ensure a smooth review process.

---

## License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.
