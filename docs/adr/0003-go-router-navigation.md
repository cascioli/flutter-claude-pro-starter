# ADR-0003: Use go_router for navigation

- **Status**: Accepted
- **Date**: 2026-05-05
- **Deciders**: Project owner

## Context

We support iOS, Android, and Web from a single codebase. Web requires real URL handling (deep links, browser back/forward), which the imperative `Navigator` API does poorly.

## Options Considered

### Option 1: `Navigator 1.0` (`Navigator.push/pop`)
- Pros: Familiar, simple.
- Cons: No real URL support on web; deep links require manual parsing; back-button behavior on web is broken.

### Option 2: `Navigator 2.0` raw
- Pros: Full power, declarative.
- Cons: Brutally verbose; everyone reinvents the same boilerplate.

### Option 3: `go_router` (chosen)
- Pros: Declarative routes, official Flutter team package, native deep-link support, route guards, named routes, type-safe arguments via codegen if desired.
- Cons: One more dependency.

### Option 4: `auto_route`
- Pros: Strong codegen, type-safe.
- Cons: More invasive (annotations everywhere); slower iteration than go_router for small changes.

## Decision

We chose **go_router**. Routes are centralized in `lib/core/router/app_router.dart`, exposed via a Riverpod provider so that navigation state can react to auth/feature-flag providers.

Route paths live as constants in `AppRoutes` to avoid stringly-typed bugs.

## Consequences

### Positive
- URLs work correctly on web out of the box.
- Deep links on iOS/Android with minimal config.
- Route guards composable with Riverpod for auth/role gating.

### Negative / trade-offs
- Refresh-on-auth requires plumbing a `refreshListenable` (small one-time cost).

## References

- Related: ADR-0001
- External: [pub.dev/packages/go_router](https://pub.dev/packages/go_router)
