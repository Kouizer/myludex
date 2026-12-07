# Architecture Decision Records

This directory records significant technical decisions for MyLudex: the
context, the choice, the alternatives, and the consequences. ADRs explain
**why** the code looks the way it does. They are not feature specifications.

## Index

| ADR | Title | Status | Date |
| --- | --- | --- | --- |
| [ADR-001](ADR-001-database-selection.md) | SQLite with sqflite and sqflite_common_ffi | Accepted | 2026-12-07 (retrospective) |

## When to write an ADR

Write one when a decision:

- Changes the data store, state-management system, navigation approach, or
  platform boundary.
- Adds a significant dependency or removes one.
- Changes the backup format or restore strategy.
- Changes the database schema in a way that affects compatibility.
- Establishes a project-wide convention that future code must follow.
- Reverses an earlier ADR.

Do not write an ADR for local implementation details, naming preferences, or
changes that are cheap to reverse.

## Naming and format

```text
ADR-NNN-short-kebab-title.md
```

Use the next zero-padded number. Keep the file immutable once accepted; to
change a decision, add a new ADR that supersedes it and update the old ADR's
status to `Superseded by ADR-NNN`.

Template:

```markdown
# ADR-NNN: Title

- **Status:** Proposed | Accepted | Superseded by ADR-NNN | Deprecated
- **Date:** YYYY-MM-DD
- **Deciders:** ...
- **Related:** ...

## Context

What forces are at play? What constraints, requirements, or existing state
makes a decision necessary?

## Decision

What was decided, stated precisely.

## Alternatives considered

| Alternative | Why not chosen |
| --- | --- |
| ... | ... |

## Consequences

### Positive

- ...

### Negative

- ...

### Neutral / follow-ups

- ...

## References

- ...
```

## Status meanings

- **Proposed:** under discussion; not yet binding.
- **Accepted:** the project follows this decision.
- **Superseded:** replaced by a newer ADR; kept for history.
- **Deprecated:** no longer recommended, but not yet replaced.

## Review

Revisit an ADR when its assumptions change, not on a fixed schedule. Record the
new decision rather than silently editing history.
