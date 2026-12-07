---
name: Project Analysis
description: Analyze the MyLudex repository's code, architecture, dependencies, implementation status, and technical debt before planning or changing code.
---

# Project Analysis

Use this skill when you need an evidence-based picture of MyLudex before
planning work, reviewing a change, or answering "what exists?".

This is a **read-only** skill. Do not edit code, schema, dependencies, or user
work while analyzing.

## Inputs

- The user's question or scope.
- `AGENTS.md` and scoped `AGENTS.md` files.
- `docs/PROJECT.md`, `docs/architecture/`, `docs/features/`.
- `tasks/roadmap.md`, `tasks/todo.md`, `tasks/lessons.md`.

## Workflow

### 1. Establish repository state

```powershell
git status
git log --oneline -10
git diff
```

Record:

- current branch and commits,
- modified and untracked files,
- which changes are user work.

Never reset, stash, format, or overwrite user changes during analysis.

### 2. Inventory source and configuration

```powershell
Get-ChildItem lib,test -Recurse -File
Get-Content pubspec.yaml
Get-Content analysis_options.yaml
Get-Content README.md
```

List:

- Dart files and their responsibilities,
- platform folders present,
- assets,
- test files,
- CI or build configuration.

### 3. Verify dependencies against usage

For each direct dependency, search for imports and call sites:

```powershell
Get-ChildItem lib,test -Recurse -Filter *.dart |
  Select-String -Pattern "^import "
```

Report:

- declared vs actually used,
- resolved version from `pubspec.lock`,
- packages that imply a feature but have no implementation.

Do not assume a package is implemented because it is declared.

### 4. Inspect data layer

- Database helper: path, version, `onCreate`, `onConfigure`, `onUpgrade`.
- DDL: tables, columns, types, nullability, constraints, indexes, foreign keys.
- Models: fields, serialization, null handling, equality.
- Repositories/DAOs: existence, query coverage, transactions.
- Migration and foreign-key enforcement status.

State explicitly what is unverified at runtime.

### 5. Inspect state and UI

- Riverpod providers/notifiers and where they are used.
- Screens and navigation.
- Loading, empty, error, and data states.
- Hardcoded strings/paths/breakpoints.
- Any direct SQL or file I/O in UI.

### 6. Inspect tests and gates

```powershell
dart format --output=none --set-exit-if-changed .
flutter analyze
flutter test
```

Do **not** run `dart format` without `--output=none` during analysis. Record
actual results. If a platform build is relevant and safe, run it; otherwise say
it was not run.

### 7. Check documentation against reality

Compare `docs/PROJECT.md`, feature docs, and architecture docs with the code.
Flag:

- requirements described as implemented,
- features marked complete without evidence,
- stale file paths or commands,
- missing decisions for ambiguous behavior.

### 8. Report

Use this structure:

```markdown
# Analysis: <scope>
- Date / commit / branch
- Working tree state

## Verified environment
## Source inventory
## Dependency status (declared vs used)
## Implemented
## Partially implemented
## Missing
## Architecture findings (severity + evidence)
## Data integrity findings
## Test/build status (exact commands)
## Documentation gaps
## Risks and uncertainties
## Recommended next actions (with milestones)
```

## Guardrails

- Read-only: no edits, no dependency changes, no schema changes.
- Cite file paths and line numbers where possible.
- Distinguish verified facts from inferences.
- Do not claim a build/test passed unless you ran it.
- Do not describe target architecture as current architecture.
- Preserve and mention uncommitted user work.
- If the repository changed since `docs/PROJECT.md` was verified, say so and
  recommend an update.

## Anti-patterns

- Grepping only `lib/main.dart` and calling it analysis.
- Trusting `pubspec.yaml` as a feature list.
- Reporting "tests pass" from an empty suite.
- Running a formatter that rewrites files.
- Proposing a rewrite instead of the smallest safe next step.
