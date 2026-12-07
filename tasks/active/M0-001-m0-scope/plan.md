# Plan: M0-001 — Approve and Start M0 (Scope and Plan)

- **Task:** `task.md`
- **Status:** Completed
- **Author:** Engineering Lead (AI agent)
- **Created:** 2026-12-07
- **Last updated:** 2026-12-07

## 1. Approach

Documentation-only preparation. The plan aligns the roadmap, todo, quality
gates, and project state with the approved M0 decisions K-1 – K-6, then records
the boundaries for M0-002 – M0-006. No code, schema, dependency, or platform
configuration is touched. M0-002 starts from this record only after user
approval.

## 2. Preconditions

- [x] Task scope approved.
- [x] Relevant `AGENTS.md` files read.
- [x] Existing implementation inspected.
- [x] Architecture/feature docs consulted.
- [x] Required decisions approved (K-1 – K-6).
- [x] Working tree inspected; user changes preserved (Task A checkpoint).
- [x] Baseline gates recorded (pre-existing format/test failures unchanged).

## 3. Detailed steps

### Step 1 — Read and compare current M0 definitions

- **Files:** `tasks/roadmap.md`, `tasks/todo.md`,
  `docs/quality/quality-gates.md`, `docs/PROJECT.md`, `AGENTS.md`,
  `lib/AGENTS.md`.
- **Changes:** None; identify contradictions with K-1 – K-6.
- **Verification:** Findings recorded in `review.md`.

### Step 2 — Create the M0-001 record

- **Files:** `tasks/active/M0-001-m0-scope/task.md`,
  `tasks/active/M0-001-m0-scope/plan.md`.
- **Changes:** Scope, exclusions, decisions, dependencies, outputs, acceptance
  criteria, verification commands, commit boundaries, blockers.
- **Verification:** Required sections present.

### Step 3 — Update the todo and roadmap

- **Files:** `tasks/todo.md`, `tasks/roadmap.md`.
- **Changes:** Mark M0-001 complete; make M0-002 next; align M0-003/M0-004 test
  scope, NDK handling, MVP focus, and the M1 migration boundary.
- **Verification:** No remaining contradiction with K-2, K-3, K-4, or K-5.

### Step 4 — Correct stale state documentation

- **Files:** `docs/quality/quality-gates.md`, `docs/PROJECT.md`, `AGENTS.md`,
  `lib/AGENTS.md`.
- **Changes:** Assign foreign-key verification to M1; record the Task A
  checkpoint and remove the "untracked user work" wording.
- **Verification:** `git status` and diff review.

### Step 5 — Validate and commit

- **Files:** all M0-001 documentation files.
- **Changes:** Stage explicitly; review the staged diff.
- **Verification:** Markdown structure/reference checks; `git diff --cached`;
  separate Conventional Commit.

## 4. Data and schema impact

- Tables/columns affected: None.
- Migration required: No.
- Migration plan: Deferred to M1 (K-5).
- Data backfill: None.
- Rollback: Revert the M0-001 documentation commit.

## 5. State/provider impact

- Providers added/changed: None.
- Repository methods: None.
- UI states: None.
- Refresh/invalidations: None.

## 6. Platform impact

| Platform | Impact | Verification |
| --- | --- | --- |
| Windows | None | No build required for documentation |
| Android | None | NDK blocker remains for M0-005 |

## 7. Test plan

| Layer | Cases | Command |
| --- | --- | --- |
| Unit | N/A | — |
| Database | N/A | — |
| Widget | N/A | — |
| Manual | Markdown structure, references, todo/roadmap consistency | PowerShell checks |
| Build | N/A | — |

## 8. Risks and mitigations

| Risk | Mitigation |
| --- | --- |
| Docs drift from approved decisions | Cross-check K-1 – K-6 and record in `review.md` |
| Scope creep into M0-002+ | Stop after documentation; no code edits |
| User work mixed into commit | Task A already committed; explicit staging |

## 9. Approval gates

- [x] Scope approved.
- [x] Schema/dependency change approved (N/A; no change).
- [x] Plan approved before implementation.
- [ ] User approval before M0-002.

## 10. Open questions

- None for M0-001. M0-002 can start only after user approval.

## 11. Progress log

| Date | Step | Result | Notes |
| --- | --- | --- | --- |
| 2026-12-07 | Step 1 | Done | Read roadmap, todo, quality gates, project state, AGENTS.md |
| 2026-12-07 | Step 2 | Done | Created task record and plan |
| 2026-12-07 | Step 3 | Done | Todo and roadmap updated |
| 2026-12-07 | Step 4 | Done | FK boundary and checkpoint recorded |
| 2026-12-07 | Step 5 | Done | Validation passed; commit created separately |

## 12. Deviations

None.
