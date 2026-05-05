# ADR-0004: Use Result<S, F> pattern instead of throwing exceptions

- **Status**: Accepted
- **Date**: 2026-05-05
- **Deciders**: Project owner

## Context

Dart inherits the "throw exceptions for everything" model from Java/JS. In a Flutter app, this leads to two problems:

1. **Invisible failure paths.** A function signature `Future<User> signIn(...)` doesn't tell the caller what can go wrong, only what happens on success. Callers either wrap everything in `try/catch` or (more often) forget.
2. **Lossy error mapping.** Exceptions from Firebase, Supabase, Dio, and the platform all surface differently. Without an explicit conversion layer, error-handling code grows organically and inconsistently.

## Options Considered

### Option 1: Throw exceptions everywhere
- Pros: Idiomatic Dart; nothing extra to learn.
- Cons: See above.

### Option 2: `dartz` / `fpdart` `Either<L, R>`
- Pros: Battle-tested functional library, rich combinators.
- Cons: Adds an opinionated functional dependency; `Left`/`Right` is unfamiliar to most Flutter devs; `flatMap` chains can become hard to read.

### Option 3: Custom `Result<S, F>` sealed class (chosen)
- Pros: Zero dependencies, ~80 lines of code, uses Dart 3 sealed classes + pattern matching naturally, names (`Ok` / `Err`) are intuitive.
- Cons: We maintain it ourselves (small surface, low maintenance).

## Decision

We chose a **custom `Result<S, F extends AppFailure>`** in `lib/core/result/result.dart`, paired with a sealed `AppFailure` hierarchy in `lib/core/error/app_failure.dart`.

Repositories catch external exceptions and map them to `AppFailure` subtypes. Notifiers and use cases pass `Result` through. UI layer pattern-matches with `switch` to render success / failure states explicitly.

Exceptions are only thrown for **programmer errors** (assertions, invariants violated) — never for expected failure paths.

## Consequences

### Positive
- Function signatures document failure cases.
- The compiler enforces handling every branch of the sealed `AppFailure`.
- One canonical place (the repository) where external exceptions are mapped.

### Negative / trade-offs
- Slightly more boilerplate at repository boundaries.
- Devs new to the codebase need to learn the pattern (mitigated by examples + dartdoc).

## References

- Related: ADR-0002 (Riverpod — `AsyncValue` complements `Result`)
- External: Rust's `Result<T, E>`, Kotlin's `kotlin.Result`
