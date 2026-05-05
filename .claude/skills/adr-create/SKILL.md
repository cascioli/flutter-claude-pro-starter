---
name: adr-create
description: "Create a new Architecture Decision Record (ADR) in docs/adr/. Use whenever a non-trivial technical decision is made (choice of library, major refactor, pattern adoption)."
---

# Skill: adr-create

## Step 1 — Ask

In one message ask:
1. **Title** of the decision (short, e.g., "Use Riverpod over Bloc")
2. **Context**: what problem are we solving? (2-3 sentences)
3. **Options considered** (at least 2)
4. **Chosen option** + reasoning
5. **Consequences** (positive and negative)
6. **Status**: proposed / accepted / superseded

## Step 2 — Find next number

List `docs/adr/` and find the highest `NNNN-*.md` number. Next ADR number = highest + 1, zero-padded to 4 digits.

## Step 3 — Generate file

`docs/adr/NNNN-<kebab-title>.md` using this template:

```markdown
# ADR-NNNN: <Title>

- **Status**: <status>
- **Date**: YYYY-MM-DD
- **Deciders**: <author>

## Context

<context>

## Options Considered

### Option 1: <name>
- Pros: ...
- Cons: ...

### Option 2: <name>
- Pros: ...
- Cons: ...

## Decision

We chose **Option N** because <reasoning>.

## Consequences

### Positive
- ...

### Negative
- ...

## References

- Related ADR: ...
- External: ...
```

## Step 4 — Update index

Update `docs/adr/README.md` (the ADR index) by appending the new entry.

## Hard rules

- Never overwrite an existing ADR. Old decisions are immutable. Mark them as `superseded by ADR-XXXX` and create a new one.
- Keep ADRs SHORT. If it's longer than one screen, you're explaining too much.
