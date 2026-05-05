# ADR-0001: Use feature-first folder structure

- **Status**: Accepted
- **Date**: 2026-05-05
- **Deciders**: Project owner

## Context

A Flutter app of any non-trivial size needs a clear folder convention. The two common patterns are layer-first (`models/`, `services/`, `screens/` at the top) and feature-first (one folder per business capability, with internal layering).

Layer-first is simple at the start but becomes painful as the app grows: code that conceptually belongs together (e.g., everything for "checkout") ends up scattered across five top-level folders. Cross-feature coupling becomes invisible.

## Options Considered

### Option 1: Layer-first
- Pros: Familiar, easy for newcomers in the first hour.
- Cons: Doesn't scale; encourages cross-feature coupling; renaming/removing a feature touches every folder.

### Option 2: Feature-first
- Pros: Each feature is self-contained; easy to delete or extract; coupling between features is explicit (an import from another feature is immediately visible).
- Cons: Requires discipline at the start to decide what counts as a feature.

## Decision

We chose **feature-first**.

Each feature lives under `lib/features/<feature_name>/` with internal `data/`, `presentation/`, and optional `domain/` subfolders. Code shared across features is promoted to `lib/core/` or `lib/design_system/`.

A hard rule enforced by code review and (where possible) lint: **a feature must never import from another feature**.

## Consequences

### Positive
- Features are deletable as units.
- New developers can find everything related to a capability in one place.
- Refactoring is localized.

### Negative / trade-offs
- Requires occasional judgment calls about where a piece of code belongs.
- Shared code that's promoted to `core/` or `design_system/` needs a clear API boundary.

## References

- Related: ADR-0002 (Riverpod), ADR-0003 (go_router)
- External: [Reso Coder's Flutter Architecture series](https://resocoder.com/flutter-clean-architecture-tdd/)
