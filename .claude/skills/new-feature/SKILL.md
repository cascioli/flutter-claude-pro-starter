---
name: new-feature
description: "Scaffold a new feature in lib/features/ with the full structure (data, presentation, optional domain), Riverpod notifier, route registration, and matching test files. Use when adding any new business capability to the app."
---

# Skill: new-feature

You are scaffolding a new Flutter feature in this project.

## Step 1 — Gather requirements

Ask the user (in chat) these EXACT questions before writing any code, in one message:

1. **Feature name** (snake_case, e.g. `product_catalog`)
2. **Short description** (one line, used in dartdoc)
3. **Does it need a backend call?** (yes/no — if yes: read or read+write?)
4. **Does it need a new screen / route?** (yes/no — if yes: route path)
5. **Does the business logic warrant a domain layer?** (yes only if there are use cases beyond CRUD; default: no)

Wait for answers. Do not assume.

## Step 2 — Read existing patterns

Before writing anything, read at least one existing feature in `lib/features/` to match its structure (imports, file naming, notifier pattern, repository pattern). If there are no features yet, use `lib/features/auth/` as the canonical example.

## Step 3 — Generate the structure

Create:

```
lib/features/<feature_name>/
├── data/
│   ├── <feature_name>_repository.dart        # interface + impl, Riverpod-provided
│   └── <feature_name>_dto.dart               # freezed DTO if backend involved
├── presentation/
│   ├── <feature_name>_screen.dart            # if a screen was requested
│   ├── <feature_name>_notifier.dart          # AsyncNotifier with @riverpod codegen
│   └── widgets/                              # private widgets only
└── (domain/ ONLY if step 1 answer was yes)
    ├── <feature_name>_entity.dart
    └── <use_case_name>_use_case.dart
```

Plus matching tests:

```
test/unit/features/<feature_name>/
├── <feature_name>_notifier_test.dart
└── <feature_name>_repository_test.dart
```

## Step 4 — Wire up

- Register the route in `lib/core/router/app_router.dart` (this is a protected file — confirm with the user before editing).
- Add a translation key stub in `lib/l10n/strings.i18n.json` for the screen title.
- If the feature uses a new design-system component, add a TODO and propose the component before inlining it.

## Step 5 — Tests must pass

After scaffolding, run `flutter test test/unit/features/<feature_name>/` and ensure the placeholder tests at minimum compile and pass. Do NOT mark complete until they do.

## Hard rules

- Never import from another feature.
- Repository = interface + impl, both in `data/`. Provider exposes the interface, never the impl.
- Notifier returns `AsyncValue<T>` or wraps results in `Result<S, AppFailure>`.
- All errors caught from the data layer must be mapped to `AppFailure` subtypes (`lib/core/error/`).
- Screen classes end in `Screen`. Widget classes end in their role (`Card`, `Tile`, `Form`).

## Output to the user

When done, print a tree of what you created and the next action they should take (e.g., "Add Firebase collection X", "Implement use case Y").
