# Plan: OPS-001 — Engineering Infrastructure Setup

- **Task:** `task.md`
- **Status:** Completed
- **Author:** Engineering Lead (AI agent)
- **Created:** 2026-12-07
- **Last updated:** 2026-12-07

## 1. Approach

Treat the existing repository as the source of truth. Analyze first, then write
documentation that separates verified current state from target design. Do not
touch application code, schema, dependencies, or platform configuration. Use the
existing structure and conventions rather than imposing a rewrite.

The infrastructure is organized into four layers:

1. **Agent instructions** — root and scoped `AGENTS.md`.
2. **Knowledge** — `docs/` for architecture, decisions, features, development,
   and quality.
3. **Process** — `tasks/` for roadmap, todo, lessons, and task records.
4. **Reusable workflows** — `.opencode/skills/` for analysis, planning,
   implementation, validation, and review.

## 2. Preconditions

- [x] Repository inspected (`git status`, history, all Dart files, pubspec,
      platform config).
- [x] Baseline gates run without modifying files.
- [x] Existing user changes identified and preserved.
- [x] No application feature work approved or started.

## 3. Detailed steps

### Step 1 — Analysis

- **Files:** `lib/**`, `test/**`, `pubspec.yaml`, `pubspec.lock`,
  `analysis_options.yaml`, `android/**`, `windows/**`, `.metadata`,
  `README.md`, `.gitignore`.
- **Result:** verified inventory and technical-debt findings.

### Step 2 — Baseline validation

- **Commands:** format check, analyze, test, Windows build, Android build.
- **Result:** format fail, analyze pass, test fail, Windows pass, Android blocked
  by missing NDK.
- **Note:** no files rewritten.

### Step 3 — Documentation

- **Files:** `docs/PROJECT.md`, `docs/architecture/*`, `docs/decisions/*`,
  `docs/features/*`, `docs/development/*`, `docs/quality/*`.
- **Approach:** each document states status, verified current state, target
  design where relevant, edge cases, and acceptance criteria.
- **Verification:** relative links, table consistency, code fences, UTF-8.

### Step 4 — Task workflow

- **Files:** `tasks/README.md`, `roadmap.md`, `todo.md`, `lessons.md`,
  `lessons-archive.md`, templates, active/completed folders.
- **Approach:** milestone-based roadmap, prioritized todo, evidence-driven task
  records, reusable lessons.
- **Verification:** M0–M9 present; templates contain required sections.

### Step 5 — Agent instructions

- **Files:** `AGENTS.md`, `lib/AGENTS.md`, `test/AGENTS.md`.
- **Approach:** root rules for identity, architecture, data, testing, Git,
  workflow; scoped rules for application and test directories.
- **Verification:** cross-references resolve; no contradictions with docs.

### Step 6 — OpenCode skills

- **Files:** five `SKILL.md` files.
- **Approach:** official `name`/`description` frontmatter; project-specific
  workflows, commands, guardrails, and output formats.
- **Verification:** YAML parse; skill loads by ID.

### Step 7 — Final verification

- **Checks:** file inventory, links, frontmatter, tables, fences, encoding,
  git status.
- **Result:** see `review.md`.

## 4. Data and schema impact

- Tables/columns affected: none.
- Migration required: No.
- Data backfill: none.
- Rollback: remove created documentation files.

## 5. State/provider impact

None. No Dart code or providers were added or changed.

## 6. Platform impact

| Platform | Impact | Verification |
| --- | --- | --- |
| Windows | None to source; build validation | `flutter build windows` passed |
| Android | None to source; build validation | Blocked by missing NDK `28.2.13676358` |

## 7. Test plan

| Layer | Cases | Command |
| --- | --- | --- |
| Format | Baseline | `dart format --output=none --set-exit-if-changed .` |
| Analyze | Baseline | `flutter analyze` |
| Tests | Baseline | `flutter test` |
| Build | Windows | `flutter build windows` |
| Build | Android | `flutter build apk --debug` |
| Docs | Links/YAML/tables/encoding | scripts/inspection |
| Git | User work preserved | `git status`, `git diff` |

## 8. Risks and mitigations

| Risk | Mitigation |
| --- | --- |
| Formatting check rewrites user work | Always `--output=none`; no `dart format` write |
| Docs drift from code | Verify imports, schema, build config directly |
| Overclaiming features | Status labels and "verified current state" sections |
| Invalid skills | YAML parse and load test |
| Scope creep into M0 | Stop after infrastructure; todo tracks M0 |

## 9. Approval gates

- [x] User requested the infrastructure scope explicitly.
- [x] No schema/dependency/architecture change requiring separate approval.
- [x] No destructive operation.
- [x] M0 explicitly not started.

## 10. Open questions

None blocking this task. Product decisions (score scale, status/platform values,
localization, backup encryption) are recorded as open questions in feature docs
and `todo.md` for later approval.

## 11. Progress log

| Date | Step | Result | Notes |
| --- | --- | --- | --- |
| 2026-12-07 | Analysis | Complete | All Dart sources and config inspected |
| 2026-12-07 | Baseline validation | Complete | Fail/pass/fail/pass/blocked recorded |
| 2026-12-07 | Documentation | Complete | 25 docs |
| 2026-12-07 | Task workflow | Complete | Roadmap, todo, lessons, templates |
| 2026-12-07 | Agent instructions | Complete | Root + lib + test |
| 2026-12-07 | Skills | Complete | 5 valid skills |
| 2026-12-07 | Final verification | Complete | Links/frontmatter/tables/encoding OK |

## 12. Deviations

- The Android build could not be completed because the host lacks NDK
  `28.2.13676358`. This was recorded as an environment blocker rather than
  installing a large toolchain component without approval.
- Existing format and test gates were not fixed because that would modify
  application code and belongs to M0.
