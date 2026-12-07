# Plan: M0-002 — Fix Dart Formatting Drift

- **Task:** `task.md`
- **Status:** Done
- **Author:** Engineering Lead (AI agent)
- **Created:** 2026-12-07
- **Last updated:** 2026-12-07

## 1. Approach

The change is mechanical: run the canonical Dart formatter in write mode on the
exact files the check reports, then prove the diff is formatting-only. No layer,
provider, schema, or platform boundary is involved. The formatter is the only
actor that edits `lib/` and `test/`; all other edits are task records.

Sequencing matters in one place: the style commit must contain only Dart files,
so the task records and tracking files are committed afterwards, matching the
K-1 separation of unrelated changes.

## 2. Preconditions

- [x] Task scope approved (`build/sonraki.md`; M0-001 approved).
- [x] Relevant `AGENTS.md` files read (root, `lib/`, `test/`).
- [x] Existing implementation inspected (9 library files, 1 test file).
- [x] Architecture/feature docs consulted (`tasks/roadmap.md`,
  `docs/quality/quality-gates.md`, `tasks/lessons.md`).
- [x] No decisions required (no schema, dependency, or format policy change).
- [x] Working tree inspected; clean at `81e8b06`; user work committed in
  `55e1e88`.
- [x] Baseline gate recorded: format check fails with 10 changed files.

## 3. Detailed steps

### Step 1 — Inspect

- **Files:** repository-wide check.
- **Changes:** none.
- **Verification:** `git status --short` empty;
  `dart format --output=none --set-exit-if-changed .` lists 10 files and exits 1.

### Step 2 — Format the affected files only

- **Files:** the 10 files listed in `task.md` §5.
- **Changes:** pass those paths explicitly to `dart format`.
- **Verification:** `git status --short` shows only those 10 paths modified.

### Step 3 — Verify the diff is formatting-only

- **Files:** `git diff`.
- **Changes:** none.
- **Verification:** inspect whitespace, wrapping, and trailing commas only; no
  token, identifier, literal, import, or control-flow change.

### Step 4 — Gates

- **Files:** none.
- **Commands:** format check, `flutter analyze`, `flutter build windows`.
- **Verification:** all three exit 0. `flutter test` is not run as a gate here;
  the empty suite failure is M0-003's responsibility.

### Step 5 — Commits

- **Files:** first commit = 10 Dart files; second commit = task records and
  tracking files.
- **Verification:** `git show --stat` for each commit; no `git add -A`.

### Step 6 — Task closure

- **Docs:** `tasks/todo.md`, `tasks/roadmap.md` next-action line.
- **Task:** fill `review.md`, then move the folder to
  `tasks/completed/M0-002-format-drift/`.

## 4. Data and schema impact

- Tables/columns affected: None.
- Migration required: No.
- Migration plan: N/A.
- Data backfill: N/A.
- Rollback: Revert the formatting commit.

## 5. State/provider impact

- Providers added/changed: None.
- Repository methods: None.
- UI states: None.
- Refresh/invalidations: None.

## 6. Platform impact

| Platform | Impact | Verification |
| --- | --- | --- |
| Windows | Low — Dart source recompiled, no config change | `flutter build windows` |
| Android | None in this task; build blocked by ENV-001 | Not run; documented as out of scope |

## 7. Test plan

| Layer | Cases | Command |
| --- | --- | --- |
| Unit | N/A (no behaviour change) | — |
| Database | N/A (no schema change) | — |
| Widget | N/A (no behaviour change) | — |
| Manual | Diff review for formatting-only edits | `git diff` |
| Build | Windows debug build | `flutter build windows` |

## 8. Risks and mitigations

| Risk | Mitigation |
| --- | --- |
| Agent-style reformatting hides a semantic change | Full diff review; formatter is the only editor |
| Unrelated file enters the commit | Explicit staging; `git diff --cached --stat` check |
| Task records mixed into the style commit | Two commits, K-1 separation |

## 9. Approval gates

- [x] Scope approved.
- [x] Schema/dependency change approved (not applicable).
- [x] Plan approved before implementation.
- [ ] User approval for destructive/irreversible operations (not applicable).

## 10. Open questions

- None. The brief fixes the commit message and the gate list.

## 11. Progress log

| Date | Step | Result | Notes |
| --- | --- | --- | --- |
| 2026-12-07 | Baseline | Fail (exit 1) | 10 files reported by the check |
| 2026-12-07 | Format + gates | Pass | "Formatted 10 files (0 changed)"; analyze clean; Windows Release build OK |
| 2026-12-07 | Commit | `c2bb13c` | `style: format Dart source files`, 10 files only |
| 2026-12-07 | Records | Committed separately | See `review.md` |

## 12. Deviations

- The brief refers to an existing "M0-002 task record and plan"; none existed in
  the repository. Both were created as required by `tasks/README.md` §5 before
  implementation. No scope change.
- The brief specifies one Conventional Commit for the formatting change while
  also requiring task-record updates. Records are committed separately (K-1), so
  the style commit stays formatting-only.
