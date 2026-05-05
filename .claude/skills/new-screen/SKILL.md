---
name: new-screen
description: "Scaffold a new screen widget with responsive layout, route registration, translation keys, and a golden test. Use when adding a UI page to an existing feature without creating a full new feature."
---

# Skill: new-screen

You are adding a screen to an existing feature.

## Step 1 — Ask in one message

1. **Which feature does this screen belong to?** (must already exist in `lib/features/`)
2. **Screen name** in PascalCase (e.g., `ProductDetailScreen`)
3. **Route path** (e.g., `/products/:id`)
4. **Does it require auth?** (yes/no — affects router guards)
5. **What data does it display / mutate?** (one sentence)

## Step 2 — Read

- `lib/features/<feature>/presentation/` — match patterns
- `lib/core/router/app_router.dart` — see route registration patterns
- `lib/design_system/responsive/` — to use breakpoints

## Step 3 — Generate

Create:
- `lib/features/<feature>/presentation/<screen_name_snake>.dart`
- Add a route entry in `lib/core/router/app_router.dart` (PROTECTED — confirm with user before editing)
- Add translation keys for screen title + key labels in `lib/l10n/strings.i18n.json`
- Create golden test `test/golden/screens/<screen_name_snake>_golden_test.dart`

## Step 4 — Screen template

The screen MUST:
- Be `ConsumerWidget` or `ConsumerStatefulWidget` (Riverpod)
- Use `Scaffold` from design system if available, else standard `Scaffold` with theme colors
- Use `context.responsive` for breakpoint-aware layout
- Have a `Semantics` wrapper on the root with a meaningful label
- Show loading / error / empty states explicitly (no silent failures)
- Use translations: never hardcode strings

## Step 5 — Verify

Run `flutter test test/golden/screens/<screen_name_snake>_golden_test.dart --update-goldens` once to generate baseline goldens. Show the user the path so they review them before committing.

## Hard rules

- One file per screen.
- Sub-widgets used only by this screen stay in the same file (private classes prefixed with `_`).
- A sub-widget reused elsewhere in the feature → move to `widgets/`.
- A sub-widget reused across features → move to `design_system/components/`.
