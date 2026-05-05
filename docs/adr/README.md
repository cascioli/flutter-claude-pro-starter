# Architecture Decision Records

This folder contains all significant architectural decisions made on this project.

Each ADR captures: the context, the options considered, the choice, and the consequences.

ADRs are **immutable**. Once accepted, they are not edited. If a decision is later reversed or evolved, a new ADR is created that **supersedes** the old one (the old one is updated only to add a `Superseded by ADR-NNNN` line in its status).

## How to add a new ADR

Use the Claude Code skill: `/adr-create`. It will ask for context, generate the file, and update this index.

## Index

| #    | Title                                          | Status   | Date       |
|------|------------------------------------------------|----------|------------|
| 0001 | Use feature-first folder structure             | Accepted | 2026-05-05 |
| 0002 | Use Riverpod for state management              | Accepted | 2026-05-05 |
| 0003 | Use go_router for navigation                   | Accepted | 2026-05-05 |
| 0004 | Use Result<S,F> pattern instead of exceptions  | Accepted | 2026-05-05 |
| 0005 | Three flavors: dev / staging / prod            | Accepted | 2026-05-05 |
| 0006 | Coverage gate only on logic, not widgets       | Accepted | 2026-05-05 |

## Template

```markdown
# ADR-NNNN: <Title>

- **Status**: Proposed | Accepted | Superseded by ADR-XXXX
- **Date**: YYYY-MM-DD
- **Deciders**: <names>

## Context

<2-3 sentences: what problem are we solving, what constraints apply>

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

### Negative / trade-offs
- ...

## References

- Related: ADR-XXXX
- External: <links>
```
