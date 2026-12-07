---
name: Code Review
description: Review MyLudex changes for correctness, architectural violations, regressions, data-integrity risks, missing tests, and scope creep.
---

# Code Review

Use this skill after implementation and validation, before a task moves to
completed or is merged.

## Preconditions

- The change is described by a task (`task.md`) and plan (`plan.md`).
- The diff is available (`git diff`, commit, or file list).
- Validation evidence exists or can be reproduced.

## Workflow

### 1. Inspect the change in context

```powershell
git status
git diff
git diff --stat
```

- Read the task's objective and acceptance criteria.
- Read the affected code, not just the diff.
- Check whether unrelated files, formatting, or user work were touched.
- Confirm the change does not silently expand scope.

### 2. Verify correctness

- Does it implement the requested behaviour?
- Are loading, empty, error, and data states handled?
- Are nullable/absent values handled explicitly?
- Are boundary values correct (scores, dates, empty titles)?
- Is async work awaited, cancelled, or guarded after disposal?
- Are resources closed (database, files, streams)?
- Is there a regression risk in adjacent flows?

### 3. Check architecture

- UI -> provider -> repository -> data source -> SQLite/files.
- No SQL in widgets, screens, or providers.
- No file I/O or `dart:io` in presentation/models.
- Riverpod used consistently; no second state solution.
- Models plain Dart, no Flutter/Riverpod/sqflite imports.
- No unnecessary abstraction or duplicated capability.
- New dependency justified and compatible with both platforms.
- No mass rename/refactor mixed with behavior.

### 4. Check data integrity

- Schema change has a version bump and migration.
- Foreign keys enabled and tested (if relevant).
- Multi-step writes use transactions.
- `collectionId = null` (standalone) preserved.
- Collection score independent from game scores.
- Nullable fields can be cleared, not just set.
- Poster references are filenames; files live in persistent storage.
- Missing/corrupt poster handling is non-fatal.
- Backup/restore stages validate and roll back.
- No destructive operation without confirmation.

### 5. Check tests

- New behaviour has tests.
- Bug fix has a regression test.
- Tests are deterministic, isolated, and meaningful.
- Database tests use `sqflite_common_ffi` and temporary/in-memory storage.
- Widget tests override providers; no real I/O.
- No weakened assertions, skipped tests, or empty suite.
- Test names describe behaviour.

### 6. Check platform impact

- Windows layout/paths/FFI considered.
- Android scoped storage/picker/permissions considered.
- No hardcoded machine paths.
- Builds run where required (or limitation recorded).
- File locking and rename-on-Windows considered.
- Picker cancellation/content URI handled.

### 7. Check security and privacy

- Parameterized SQL.
- Untrusted archives validated (path traversal, size, manifest).
- Image inputs validated.
- No secrets, keystores, or personal data committed.
- No personal titles/paths in logs.
- Offline-first contract preserved; no hidden network dependency.

### 8. Check documentation and scope

- Feature/architecture docs match reality.
- `docs/PROJECT.md` updated if the inventory changed.
- `tasks/todo.md` and `roadmap.md` updated.
- Lesson recorded if warranted.
- No unrelated changes or user work modified.
- Evidence recorded, including failures.

## Severity

| Severity | Meaning | Ship? |
| --- | --- | --- |
| Critical | Data loss, corruption, security breach, crash on core flow | No |
| High | Incorrect behaviour, architecture violation, missing migration | No |
| Medium | Edge case, poor error handling, missing test for risk | Fix or explicitly accept |
| Low | Minor UX, naming, maintainability | Follow-up acceptable |
| Nit | Style preference | Optional |

Reference file and line, or command output, for every finding. A finding without
evidence is not a finding.

## Output

Use `tasks/templates/review-template.md`. At minimum:

```markdown
# Review: <task>
- Verdict: Approved | Approved with follow-ups | Changes required
- Scope reviewed / not reviewed

## Findings
| ID | Severity | Area | Finding | Action |

## Checklist
- correctness
- architecture
- data integrity
- tests
- platform
- security
- docs/scope

## Evidence
- format:
- analyze:
- test:
- builds:

## Follow-ups
- ...
```

## Verdict rules

- **Approved:** no blocking findings; evidence supports the acceptance criteria.
- **Approved with follow-ups:** only Low/Medium non-blocking items; follow-ups
  recorded in `todo.md`.
- **Changes required:** any Critical/High finding, missing migration, missing
  test for a high-risk path, or unverified claim.
- **Rejected:** wrong approach or scope; return to planning.

## Guardrails

- Review the code, not the author.
- Do not edit code during review unless the user explicitly asks for fixes.
- Do not approve based on a summary alone.
- Do not accept "will add tests later" for data-integrity work.
- Do not let unrelated user changes be reverted or reformatted.
- Do not approve a task with a failing gate unless the user explicitly accepts
  the failure and it is recorded.

## High-risk review triggers

Require extra scrutiny when the diff touches:

- `database_helper.dart`, migrations, schema, transactions,
- backup/restore/archive extraction,
- poster/file storage or deletion,
- nullable relationship fields,
- platform configuration, FFI, or permissions,
- release signing or versioning.
