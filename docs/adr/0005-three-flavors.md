# ADR-0005: Three flavors — dev / staging / prod

- **Status**: Accepted
- **Date**: 2026-05-05
- **Deciders**: Project owner

## Context

Any non-trivial app needs at least two environments (dev and prod). Production-bound code paths must never accidentally point at dev infrastructure, and vice versa.

We need:
- Different backend projects (Firebase project / Supabase URL).
- Different bundle IDs / package names (so all three can coexist on one device).
- Different app icons + names (so the user knows which build is which).
- Compile-time configuration with no runtime indirection (faster, more secure).

## Options Considered

### Option 1: Single environment, switched by env vars at runtime
- Pros: Simple build pipeline.
- Cons: One slip in a `.env` file ships dev URLs to prod; can't install multiple builds on the same device.

### Option 2: Two flavors — dev and prod
- Pros: Half the work of three.
- Cons: No staging means QA tests in prod or in dev. QA in dev = unrealistic (debug overlays, fake data). QA in prod = scary.

### Option 3: Three flavors — dev / staging / prod (chosen)
- Pros: Industry standard; clean separation; staging is "prod-shaped" with internal users.
- Cons: Three of every config file; three Codemagic workflows.

## Decision

Three flavors: `dev`, `staging`, `prod`.

Each has:
- Its own `lib/main_<flavor>.dart` entry point.
- Its own `config/<flavor>/app_config.json` (gitignored; `.example.json` is committed).
- Its own bundle ID suffix (`.dev`, `.staging`, none for prod).
- Its own Firebase project / Supabase project.
- Its own Codemagic workflow with appropriate triggers (push to `develop` → dev, push to `staging` → staging, tag `v*` → prod).

Compile-time config flows through `--dart-define-from-file=config/<flavor>/app_config.json` and is read once via `AppConfig.fromEnvironment()`.

## Consequences

### Positive
- All three builds installable side-by-side.
- Impossible to ship dev URLs in a prod build (compile-time check).
- CI workflows are independently tuneable.

### Negative / trade-offs
- Three `app_config.json` files to keep aligned.
- Native flavor configuration in Android (`build.gradle`) and iOS (`Runner.xcodeproj`) requires manual setup once.

## References

- Related: ADR-0001
- External: [Flutter flavors guide](https://docs.flutter.dev/deployment/flavors)
