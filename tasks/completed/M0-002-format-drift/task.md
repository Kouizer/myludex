# Task: M0-002 — Fix Dart Formatting Drift

- **Status:** Completed
- **Milestone:** M0
- **Owner:** Engineering Lead (AI agent)
- **Created:** 2026-12-07
- **Last updated:** 2026-12-07
- **Task directory:** `tasks/completed/M0-002-format-drift/`
- **Related:** TD-01, L-003, L-006, `docs/quality/quality-gates.md` (G1),
  `tasks/todo.md`

## 1. Objective

Remove the existing Dart formatting drift so that
`dart format --output=none --set-exit-if-changed .` passes, without changing
application behaviour. This unblocks a trustworthy baseline (M0-006) and stops
formatting noise from polluting future feature diffs.

## 2. Scope

### In scope

- Identify every Dart file that the formatter would rewrite.
- Apply `dart format` to exactly those files.
- Verify formatting, analysis, and the Windows build.
- Record evidence and update the task/todo/roadmap records.

### Out of scope

- Refactoring, renaming, or behavioural changes of any kind.
- Test creation (M0-003) and the database test harness (M0-004).
- The Android NDK blocker (ENV-001 / M0-005).
- Green-baseline documentation (M0-006): `docs/PROJECT.md`, `AGENTS.md`
  baseline snapshot, and `docs/quality/quality-gates.md` G1 result.
- Any application feature, schema, dependency, or platform change.

### Explicitly not changing

- Database schema, DDL, and version.
- `pubspec.yaml` / `pubspec.lock`.
- Android/Windows platform configuration.
- Imports, class names, widget structure, or logic.
- Markdown documentation unrelated to M0-002.

## 3. Requirements

| ID | Requirement | Source |
| --- | --- | --- |
| R-01 | `dart format --output=none --set-exit-if-changed .` must pass after the change. | `tasks/todo.md` M0-002, TD-01 |
| R-02 | Only Dart files that the formatter actually rewrites are modified. | User task brief §4 |
| R-03 | The diff must contain formatting-only changes; no logic, naming, import, schema, dependency, or platform change. | User task brief §4 |
| R-04 | `flutter analyze` must report no new issues. | `AGENTS.md` §12 |
| R-05 | `flutter build windows` must pass. | User task brief §5 |
| R-06 | The pre-existing absence of tests is not treated as an M0-002 failure. | User task brief §5 |
| R-07 | The formatting change and its task records are committed without mixing unrelated files. | `AGENTS.md` §13, K-1 |
| R-08 | The committed navigation shell (`55e1e88`) is preserved functionally; only whitespace/layout formatting changes are allowed. | L-003, L-006 |

## 4. Dependencies

- **Milestones:** M0-001 approved (scope and plan recorded in `81e8b06`).
- **Tasks:** Task A preservation checkpoint `55e1e88` (navigation shell).
- **Decisions:** K-1 (separate commits, no mixing of user work and M0 work).
- **Environment:** Flutter 3.50.0 / Dart 3.14.0 on Windows; Android NDK blocker
  documented separately (ENV-001).
- **Blockers:** None.

## 5. Affected files

Before formatting, the check reported exactly 10 files:

```text
lib/main.dart
lib/core/constants/app_colors.dart
lib/core/database/database_helper.dart
lib/models/collection_model.dart
lib/models/game_model.dart
lib/screens/all_games_screen.dart
lib/screens/collections_screen.dart
lib/screens/main_navigation_screen.dart
lib/screens/settings_screen.dart
test/widget_test.dart
```

All 10 are first-party project files; no generated, build, or third-party file
is included.

Task records and tracking files:

```text
tasks/active/M0-002-format-drift/task.md
tasks/active/M0-002-format-drift/plan.md
tasks/active/M0-002-format-drift/review.md
tasks/todo.md
tasks/roadmap.md
```

## 6. Implementation steps

1. Verify `git status` and the HEAD commits.
2. Run the format check and record the exact list of affected files.
3. Apply `dart format` to exactly those files.
4. Inspect the full `git diff` and confirm formatting-only changes.
5. Run the format check, `flutter analyze`, and `flutter build windows`.
6. Commit the Dart changes separately, then the task records.
7. Move this folder to `tasks/completed/` and point the next task at M0-003.

## 7. Acceptance criteria

- [x] The format check fails before the change with the 10 listed files.
- [x] The format check passes after the change (exit 0).
- [x] The diff of the 10 Dart files contains formatting-only changes.
- [x] No file outside the 10 Dart files is modified by the formatter.
- [x] `flutter analyze` reports no issues.
- [x] `flutter build windows` succeeds.
- [x] No schema, dependency, platform, or behaviour change is present.
- [x] A dedicated commit exists for the formatting change; task records are
      committed separately.
- [x] `tasks/todo.md` marks M0-002 done and shows M0-003 as the next task.
- [x] Evidence is recorded in `review.md`.

## 8. Testing strategy

- **Unit:** N/A — no behaviour change; test infrastructure belongs to M0-003.
- **Database:** N/A — no schema change.
- **Widget:** N/A — no UI behaviour change.
- **Integration/manual:** N/A.
- **Platforms:** Windows build required (Dart source is compiled there).
- **Commands:**
  - `dart format --output=none --set-exit-if-changed .`
  - `flutter analyze`
  - `flutter build windows`
  - `git diff --stat` / `git diff` inspection

## 9. Risks

| Risk | Likelihood | Impact | Mitigation |
| --- | --- | --- | --- |
| Formatter touches a generated or unrelated file | Low | High | Use the reported file list; inspect `git status` before staging |
| Formatting hides a real semantic change | Low | High | Review the full diff, not just the summary |
| User work in the navigation shell is damaged | Low | High | Shell already committed in `55e1e88`; diff restricted to whitespace/wrapping, plus a Windows build |
| Task records are mixed into the style commit | Medium | Medium | Stage Dart files explicitly; commit records separately |

## 10. Rollback / recovery

Revert the formatting commit. Because the working tree was clean at `81e8b06`,
the pre-format state is fully recoverable.

## 11. Evidence and completion

- **Implementation evidence:** `review.md` §5 (commands and verbatim results).
- **Formatting commit:** `c2bb13c style: format Dart source files`
  (10 files, 94 insertions, 70 deletions).
- **Documentation updated:** this folder, `tasks/todo.md`,
  `tasks/roadmap.md`.
- **Review:** `review.md` — Approved (self-review; awaiting user sign-off).
- **Completion status:** Complete (verified 2026-12-07). G1, G2 and the Windows
  build pass; G3 belongs to M0-003 and Android remains blocked by ENV-001.
