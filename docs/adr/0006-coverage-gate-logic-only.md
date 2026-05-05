# ADR-0006: Coverage gate applies only to business logic, not widgets

- **Status**: Accepted
- **Date**: 2026-05-05
- **Deciders**: Project owner

## Context

A blanket "80% coverage" gate sounds responsible but, applied to widget code, it produces low-value tests written purely to satisfy the metric. Widget tests that just call `tester.pumpWidget` and assert "the widget exists" don't catch real regressions.

The right tool for widget regressions is **golden tests**, which are visual diffs and don't fit the line-coverage model.

## Options Considered

### Option 1: 80% coverage on everything
- Pros: One number, easy to communicate.
- Cons: Encourages cargo-cult tests on widgets; teams game the number.

### Option 2: No coverage gate
- Pros: No bureaucracy.
- Cons: Coverage drifts toward zero over time without any feedback.

### Option 3: Coverage gate only on business logic, golden tests for UI (chosen)
- Pros: Aligns the gate with what the test type can actually verify; widget regressions caught visually.
- Cons: Requires custom coverage filtering script.

## Decision

The CI coverage gate (`scripts/coverage_report.sh`) counts only:
- `lib/core/**`
- `lib/features/**/data/**`
- `lib/features/**/domain/**`

Excluded:
- `lib/features/**/presentation/**` (widgets — covered by goldens)
- `lib/l10n/**` (generated)
- `**/*.g.dart`, `**/*.freezed.dart`, `**/*.gr.dart` (generated)

Threshold: **80%** on the tracked set. CI fails if it drops below.

For UI: every component in `lib/design_system/components/` requires a golden test. Every screen requires at least one golden test (default state).

## Consequences

### Positive
- Coverage number reflects logic actually exercised by tests.
- No incentive to write tautological widget tests.
- UI regressions caught by goldens with no line-counting overhead.

### Negative / trade-offs
- Custom script to maintain (small, simple `awk`).
- Goldens require image-diff review when the design changes intentionally.

## References

- Related: ADR-0002 (Riverpod — notifiers are testable, hence coverable)
