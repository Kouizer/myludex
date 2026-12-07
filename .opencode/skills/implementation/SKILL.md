---
name: Implementation
description: Implement an approved MyLudex plan in small steps while respecting architecture boundaries, data-integrity rules, existing conventions, and user changes.
---

# Implementation

Use this skill when a task and plan have been approved and code changes are
expected.

## Preconditions

- A task exists under `tasks/active/<task-id>/` (or the change is explicitly
  small and does not need one).
- `task.md` has scope and acceptance criteria.
- `plan.md` is approved.
- Required decisions (schema, dependency, backup format, destructive action)
  are approved.
- You have read `AGENTS.md`, `lib/AGENTS.md`, and `test/AGENTS.md`.

If any precondition is missing, stop and ask instead of guessing.

## Start-of-task checklist

```powershell
git status
git diff
flutter --version
flutter analyze
flutter test
```

- Record the baseline. The current baseline has a failing format gate and a
  failing test gate; do not pretend otherwise.
- Inspect the files you will touch.
- Confirm you will not modify unrelated user work (`lib/main.dart`,
  `lib/screens/` at the time of writing).

## Implementation loop

For each plan step:

1. **Read** the existing code and conventions in that area.
2. **Change the smallest surface** that satisfies the step.
3. **Add/update tests** with the change.
4. **Run focused validation** (format touched files, analyze, relevant tests).
5. **Update `plan.md` progress log** with the actual result.
6. Move to the next step only when the current one is verified.

Do not batch unrelated steps. Do not silently expand scope.

## Architecture rules to enforce

- UI -> notifier/provider -> repository -> data source -> SQLite/files.
- No SQL in widgets, screens, or providers.
- Repositories own queries, transactions, and row/model mapping.
- Models are plain Dart; no Flutter/Riverpod/sqflite/dart:io imports.
- Riverpod 3 only; no second state solution.
- Use `Provider` for dependencies and `AsyncNotifier`/`Notifier` for state.
- Keep provider state immutable and refresh affected providers after writes.
- Keep collection scores independent from game scores.
- Treat `collectionId = null` as standalone and valid.
- Store poster files in app-owned persistent storage; store filenames only.
- Resolve paths with `path`/`path_provider`; never hardcode.
- Enable/verify foreign keys when touching the database.
- Add a migration for every schema change; never edit v1 DDL for existing
  installs without `onUpgrade`.
- Stage and validate backup restores; fail closed.
- Preserve offline-first behavior.

## Data and null handling

- Every nullable field must round-trip.
- `copyWith(field: null)` cannot clear a value; add explicit methods such as
  `detachFromCollection()`, `clearPoster()`, `clearNotes()`.
- Use parameterized SQL.
- Wrap multi-statement writes in a transaction.
- Test collection deletion detaches games.
- Test score independence.

## Validation commands

```powershell
dart format lib\features\...
flutter analyze
flutter test
```

Platform-affecting change:

```powershell
flutter build windows
flutter build apk --debug
```

- Do not run `flutter pub upgrade`.
- Do not add a dependency without approval.
- Do not reformat unrelated files.
- If a gate fails, investigate; do not weaken the test or suppress the lint.

## When something unexpected appears

- **Adjacent bug or improvement:** add it to `tasks/todo.md`; do not fix it in
  this task.
- **Plan is wrong:** update `plan.md`, explain why, and get approval if scope or
  risk changes.
- **Schema change needed unexpectedly:** stop; require a migration task and
  approval.
- **User work conflicts:** stop; ask; never overwrite.
- **Test reveals an architecture problem:** fix the smallest safe part or raise
  it; do not layer a workaround.

## Finishing

1. Run the relevant gates and record exact output.
2. Review your own diff:
   - no debug prints,
   - no commented-out code,
   - no unrelated changes,
   - nulls handled,
   - errors handled,
   - tests meaningful.
3. Update docs and task files:
   - `task.md` evidence/status,
   - `plan.md` progress,
   - `review.md` (if reviewing),
   - `todo.md`,
   - `roadmap.md` if a milestone changed.
4. Record a lesson if something non-obvious was learned.
5. Report actual results, including failures and limitations.

## Definition of done

- Acceptance criteria verified.
- Relevant tests pass.
- Format/analyze clean for touched code.
- Platform builds run where required.
- No user work modified.
- Documentation and evidence updated.
- Review approved for non-trivial work.

## Anti-patterns

- Starting with the UI and discovering the data layer later.
- Putting SQL in a provider "temporarily".
- Using `!` to silence nulls instead of designing the state.
- Deleting or reformatting user files.
- Claiming completion without running tests.
- Mixing formatting, renaming, and behavior in one diff.
- Adding a package for something the SDK already provides.
