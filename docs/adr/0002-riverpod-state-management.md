# ADR-0002: Use Riverpod for state management

- **Status**: Accepted
- **Date**: 2026-05-05
- **Deciders**: Project owner

## Context

Flutter has multiple mature state management options. The choice locks in a programming model and shapes how every feature is written.

## Options Considered

### Option 1: Bloc / Cubit
- Pros: Very explicit event/state separation, well-documented, large community.
- Cons: Verbose for simple cases; events + states + bloc + provider for every feature; harder to compose async dependencies.

### Option 2: Riverpod (chosen)
- Pros: Compile-time safety with code generation, no `BuildContext` required for reads, excellent async primitives (`AsyncValue`, `AsyncNotifier`), trivial overrides for testing, scales from tiny to large apps without changing patterns.
- Cons: Learning curve around providers and code generation; codegen adds a build step.

### Option 3: GetX
- Pros: Concise, "everything in one package".
- Cons: Encourages anti-patterns (global state, navigation outside the framework), unclear long-term maintenance, polarising community reputation.

### Option 4: Vanilla `setState` + `InheritedWidget`
- Pros: No dependency.
- Cons: Doesn't scale beyond a small app; manual wiring of every dependency.

## Decision

We chose **Riverpod** with `riverpod_generator` for compile-time provider generation.

Patterns:
- Notifiers expose state via `AsyncValue<T>` for IO-bound work.
- Repositories are exposed via `Provider<RepositoryInterface>`, never the impl.
- Tests override providers via `ProviderScope.overrides`.

## Consequences

### Positive
- Type-safe access to providers without `context`.
- Async state machine (`loading / data / error`) handled by `AsyncValue`.
- Easy testability: every dependency is a provider that can be overridden.

### Negative / trade-offs
- Requires running `build_runner` (one-shot or watch mode).
- Generated `.g.dart` files everywhere — handled by analyzer excludes.

## References

- Related: ADR-0001 (feature-first), ADR-0004 (Result pattern)
- External: [riverpod.dev](https://riverpod.dev/)
