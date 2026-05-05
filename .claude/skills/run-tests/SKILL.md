---
name: run-tests
description: "Run the full test suite (unit + golden + coverage) and report which files are below the coverage threshold. Use before creating a PR or when the user asks 'are the tests passing?'."
---

# Skill: run-tests

## Step 1 — Run unit + golden tests with coverage

Execute:
```bash
flutter test --coverage --reporter expanded
```

Capture pass/fail counts and the path to `coverage/lcov.info`.

## Step 2 — Compute coverage on tracked code only

Run:
```bash
make coverage-report
```

This produces `coverage/coverage_summary.txt` with per-file coverage filtered to:
- `lib/core/**` (excluding generated `.g.dart`, `.freezed.dart`)
- `lib/features/**/data/**`
- `lib/features/**/domain/**`

UI/widget files in `presentation/` are NOT included in the coverage gate.

## Step 3 — Threshold check

Coverage threshold: **80%** for tracked files (defined in `tool/coverage_check.dart`).

If below threshold, list every file under threshold with its current % and a one-line suggestion of what to test.

## Step 4 — Optional: integration tests

If the user asks for E2E or this is being run before release, also run:
```bash
make test-integration
```

Patrol tests live in `integration_test/`.

## Step 5 — Output format

```
📊 Test Report
─────────────
Unit tests:        N passed, M failed
Golden tests:      N passed, M failed (X goldens updated: Y/N)
Coverage tracked:  XX.X% (threshold: 80%)

❌ Below threshold:
  - lib/core/foo.dart (62%) — missing: error path tests
  - lib/features/auth/data/auth_repository.dart (71%) — missing: refresh token failure case

✅ Above threshold: 14 files
```

## Hard rules

- Never modify tests to make them pass. Fix the code or surface the bug to the user.
- If goldens fail because of intentional design changes, ask the user "regenerate goldens?" before running with `--update-goldens`.
- If coverage drops below threshold, BLOCK declaring the work done.
