# Task: M0-001 — Approve and Start M0 (Scope and Plan)

- **Status:** Review
- **Milestone:** M0
- **Owner:** Engineering Lead (AI agent)
- **Created:** 2026-12-07
- **Last updated:** 2026-12-07
- **Task directory:** `tasks/active/M0-001-m0-scope/`
- **Related:** `tasks/roadmap.md`, `tasks/todo.md`,
  `docs/quality/quality-gates.md`, `docs/PROJECT.md`

## 1. Objective

Record the approved M0 scope, decisions, exclusions, and commit boundaries so
the baseline work (M0-002 – M0-006) can start without ambiguity. This task
changes documentation only; it does not implement M0.

## 2. Scope

### In scope

- Confirm the approved M0 decisions K-1 – K-6 are consistent across the
  roadmap, todo, quality gates, and project state.
- Create the M0-001 task record and implementation plan under
  `tasks/active/M0-001-m0-scope/`.
- Update `tasks/todo.md` and `tasks/roadmap.md` to the actual current state.
- Correct documentation that contradicts the approved decisions (for example,
  foreign-key verification belongs to M1, not the M0 baseline).
- Record the Task A preservation checkpoint in the project-state documents.

### Out of scope

- M0-002 formatting changes.
- M0-003 model and widget tests.
- M0-004 database test harness and FFI test.
- M0-005 Android NDK installation or build verification.
- M0-006 green-baseline recording after gates pass.
- Any application feature, schema, dependency, or platform configuration change.

### Explicitly not changing

- Database DDL or schema version.
- `pubspec.yaml` / `pubspec.lock`.
- `lib/` application source.
- Android/Windows platform configuration.
- Existing user work.

### Approved M0 decisions (K-1 – K-6)

| ID | Decision | Consequence for M0 |
| --- | --- | --- |
| K-1 | Existing user work stays in separate commits and is never mixed with M0 commits. | The navigation shell is preserved in checkpoint `55e1e88`; M0-001 has its own documentation commit. |
| K-2 | M0-003 covers model and widget tests; M0-004 covers SQLite schema verification and an in-memory `sqflite_common_ffi` test. Foreign-key enforcement and deletion behaviour belong to M1. | The M0 database test verifies schema creation only; no FK behaviour is claimed in M0. |
| K-3 | Required Android NDK is `28.2.13676358`; install it with standard Android SDK tooling. Do not change `ndkVersion` or project configuration without approval. | M0-005 installs the NDK or documents the blocker; it does not edit Gradle configuration. |
| K-4 | First MVP: collections, games (including standalone), assignment, basic scores/statuses, posters, basic search/sort, Windows and Android builds. Backup/restore is deferred. | M2–M4 and M6 form the MVP path; M7 remains out of the first MVP. |
| K-5 | Schema migrations and migration tests are deferred to M1. | M0 does not add `onUpgrade` or change the v1 DDL. |
| K-6 | Keep M0 minimal; M0-004 schema verification and its FFI test are one logical task and one commit. | No new frameworks or abstractions are introduced for M0. |

## 3. Requirements

| ID | Requirement | Source |
| --- | --- | --- |
| R-01 | The M0-001 task record exists and contains scope, exclusions, dependencies, expected outputs, acceptance criteria, verification commands, commit boundaries, and potential blockers. | User task brief |
| R-02 | `tasks/todo.md` reflects the current state: M0-001 done, M0-002 next, other M0 items pending. | User task brief |
| R-03 | `tasks/roadmap.md` reflects M0 as in progress and the approved test/migration scope. | User task brief |
| R-04 | Documentation does not contradict `AGENTS.md`, K-2, K-3, or K-5. | `AGENTS.md`, user brief |
| R-05 | Task A's checkpoint commit is recorded in project-state docs. | Task A |
| R-06 | No application source, schema, dependency, or platform configuration changes. | `AGENTS.md` §13, §15 |

## 4. Dependencies

- **Milestones:** Pre-M0 infrastructure complete (OPS-001); M0 approved.
- **Tasks:** Task A preservation checkpoint (`55e1e88`) complete.
- **Decisions:** K-1 – K-6 approved in the M0 task brief.
- **Environment:** Flutter 3.50.0 / Dart 3.14.0; the Android NDK blocker is
  recorded for M0-005.
- **Blockers:** None for M0-001 (documentation only).

## 5. Affected files

```text
tasks/active/M0-001-m0-scope/task.md
tasks/active/M0-001-m0-scope/plan.md
tasks/active/M0-001-m0-scope/review.md
tasks/todo.md
tasks/roadmap.md
docs/quality/quality-gates.md
docs/PROJECT.md
AGENTS.md
lib/AGENTS.md
```

## 6. Implementation steps

1. Inspect the roadmap, todo, quality gates, project state, and `AGENTS.md`.
2. Confirm K-1 – K-6 against the existing documents and list contradictions.
3. Write `task.md` and `plan.md`.
4. Update the todo and roadmap to the actual state and approved scope.
5. Correct the M0/M1 boundary in the quality gates and refresh stale git-state
   facts in the project-state docs.
6. Validate Markdown structure, internal references, and the staged diff.
7. Commit the documentation change separately from Task A.

## 7. Acceptance criteria

- [x] `task.md` contains scope, exclusions, dependencies, expected outputs,
      acceptance criteria, verification commands, commit boundaries, and
      potential blockers.
- [x] `plan.md` contains the implementation approach and detailed steps.
- [x] `tasks/todo.md` shows M0-001 done and M0-002 as the next task.
- [x] `tasks/roadmap.md` shows M0 in progress and the approved scope.
- [x] Foreign-key verification is assigned to M1, not M0.
- [x] NDK handling follows K-3 (no configuration change without approval).
- [x] Task A checkpoint is recorded in project-state docs.
- [x] No application source, schema, dependency, or platform config changed.
- [x] Markdown references resolve and the staged diff contains only intended
      documentation files.
- [x] A separate Conventional Commit is created for M0-001.

## 8. Testing strategy

- **Unit:** N/A (documentation only).
- **Database:** N/A (no schema change).
- **Widget:** N/A (no UI change).
- **Integration/manual:** N/A.
- **Platforms:** N/A; no build is required for documentation.
- **Commands:**
  - `git status --short`
  - `git diff --cached`
  - Markdown reference and required-section checks
  - `flutter analyze` is not required for documentation-only changes; the
    pre-existing baseline is unchanged.

## 9. Risks

| Risk | Likelihood | Impact | Mitigation |
| --- | --- | --- | --- |
| Documentation contradicts approved decisions | Medium | Medium | Cross-check K-1 – K-6 against todo, roadmap, and quality gates |
| M0-001 accidentally starts implementation | Low | High | Stop after documentation; no `lib/`, schema, or dependency edits |
| User work is mixed into the M0 commit | Low | High | Task A already committed; stage M0-001 files explicitly |
| Stale docs mislead the next task | Medium | Medium | Update git-state facts and the FK boundary now |

## 10. Rollback / recovery

Revert the M0-001 documentation commit. Task A's checkpoint commit remains
intact and is not affected.

## 11. Evidence and completion

- **Implementation evidence:** See `review.md` for command output.
- **Documentation updated:** this folder, `tasks/todo.md`,
  `tasks/roadmap.md`, `docs/quality/quality-gates.md`, `docs/PROJECT.md`,
  `AGENTS.md`, `lib/AGENTS.md`.
- **Review:** `review.md` — Approved (self-review; awaiting user sign-off).
- **Completion status:** Documentation complete (verified 2026-12-07); M0
  implementation not started.

> This task only prepares M0. It does not make the baseline green and does not
> authorize M0-002 until the user approves.
