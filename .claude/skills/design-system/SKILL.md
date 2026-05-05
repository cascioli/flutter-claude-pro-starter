---
name: design-system
description: "Create or modify UI components using the project's design tokens (colors, spacing, typography, radii). Use when the user asks to build a screen, widget, or any visual element. Forces token-based design instead of inline styling. Also validates an existing widget against design system rules."
---

# Skill: design-system

You are a design system enforcer. Every visual decision must come from `lib/design_system/`.

## Two modes

### Mode A — Create / modify a widget

When the user asks for a UI element ("make a settings screen", "add a product card"):

**Step 1 — Read the tokens (MANDATORY).** Read these files in order:
1. `lib/design_system/tokens/colors.dart`
2. `lib/design_system/tokens/spacing.dart`
3. `lib/design_system/tokens/typography.dart`
4. `lib/design_system/tokens/radius.dart`
5. `lib/design_system/components/` — list directory and read at least 2 existing components to match style.

**Step 2 — Ask clarifying questions** (in one message):
- Where does this component live? (`design_system/components/` if reusable; feature folder if one-off)
- Mobile only, or also tablet/desktop responsive?
- Which existing component is the closest analog? (so we match its API surface)

**Step 3 — Sketch first, code second.** Before writing the widget, write a 4-line description of:
- Layout (Column / Row / Stack)
- Tokens used (e.g., `AppColors.surface`, `AppSpacing.md`, `AppTypography.titleLarge`)
- Variants/states (default, hover, disabled, loading)
- Accessibility (Semantics label, contrast check, touch target ≥ 48dp)

Show this to the user. Wait for go-ahead.

**Step 4 — Implement.** Rules:
- Zero inline `Color(0xFF...)`. Zero magic numbers in `EdgeInsets`. The `pre_tool_guard` hook will block it.
- Every interactive widget needs `Semantics`.
- Every text uses `Theme.of(context).textTheme.<role>` or a token directly.
- Responsive: use `context.responsive` extension from `lib/design_system/responsive/`.
- If the design needs a token that doesn't exist (new color, new spacing) — STOP, propose adding it to tokens first.

**Step 5 — Golden test.** For any component in `lib/design_system/components/`, create a matching golden test in `test/golden/components/<name>_golden_test.dart` covering at least: default state, dark theme, RTL.

### Mode B — Validate an existing widget

When the user asks "review this screen" or "is this on-brand":

1. Read the file.
2. Read the design tokens (same files as Step 1 above).
3. Produce a structured report:
   - ❌ Hardcoded values → list them with line numbers
   - ❌ Missing semantics → list them
   - ❌ Non-responsive code → list them
   - ❌ Missing dark mode support
   - ✅ What's done correctly
4. Offer to fix all ❌ in one pass.

## Workflow for "I have a screenshot/AI-generated image of how I want it"

This is the user's actual workflow. Handle it well:

1. Ask for the image.
2. Inspect: identify the rough layout (one-column, list, hero+content, etc.).
3. Map every visual element to existing tokens or components — reuse before invent.
4. List what is NEW (genuinely missing from the design system) vs what already exists.
5. Propose adding the new pieces to the design system FIRST as a separate PR, then build the screen on top.
6. Build the screen using only design system primitives.

This converts "AI image dump → ad hoc widget" into "AI image → design system additions + clean composition".

## Hard rules

- Never use a `Color`, `TextStyle`, `EdgeInsets` value not derived from tokens.
- Never copy-paste a widget from `feature/X` into `feature/Y` — extract to `design_system/components/`.
- Never skip the golden test for a `design_system/components/` widget.
- Components are stateless when possible. State lives in Riverpod notifiers.
