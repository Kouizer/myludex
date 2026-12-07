# Task: OPS-001 — Engineering Infrastructure Setup

- **Status:** Completed
- **Milestone:** Pre-M0 / OPS
- **Owner:** Engineering Lead (AI agent)
- **Created:** 2026-12-07
- **Completed:** 2026-12-07
- **Task directory:** `tasks/completed/OPS-001-engineering-infrastructure/`
- **Related:** `docs/PROJECT.md`, `tasks/roadmap.md`,
  `docs/quality/quality-gates.md`

## 1. Objective

Establish a professional, AI-assisted engineering infrastructure for the
existing MyLudex repository: repository analysis, documentation, task workflow,
OpenCode skills, scoped agent instructions, and quality gates — without
implementing application features or changing application code.

## 2. Scope

### In scope

- Analyze the repository, dependencies, schema, UI, tests, and build config.
- Create root `AGENTS.md`, `lib/AGENTS.md`, and `test/AGENTS.md`.
- Create `docs/PROJECT.md`, architecture, decisions, features, development, and
  quality documentation.
- Create the `tasks/` workflow: roadmap, todo, lessons, templates, active and
  completed folders.
- Create five project-specific OpenCode skills under `.opencode/skills/`.
- Define and record baseline quality gates.
- Run non-destructive validation and record actual results.

### Out of scope

- Application features (collections, games, posters, search, backup UI).
- UI redesign.
- Rewriting existing Dart code.
- Database schema changes.
- Dependency upgrades.
- Technology-stack changes.
- Deleting existing files.
- Git history changes.
- M0 implementation.

### Explicitly not changing

- `lib/main.dart` and `lib/screens/` user work.
- `pubspec.yaml` / `pubspec.lock`.
- Database DDL.
- Android/Windows platform configuration.
- `README.md` (inspected; left as-is to avoid scope creep).

## 3. Requirements

| ID | Requirement | Source |
| --- | --- | --- |
| R-01 | Analyze the existing repository before writing docs. | User brief |
| R-02 | Document verified current state, not aspirational features. | User brief |
| R-03 | Provide architecture, data flow, schema, backup, and platform docs. | User brief |
| R-04 | Provide feature requirements, business rules, edge cases, acceptance criteria. | User brief |
| R-05 | Record ADR(s) with alternatives and consequences. | User brief |
| R-06 | Establish roadmap M0–M9, todo, lessons, and task templates. | User brief |
| R-07 | Provide five valid OpenCode skills. | User brief |
| R-08 | Define quality gates and run non-destructive validation. | User brief |
| R-09 | Preserve existing user changes and code. | User brief |
| R-10 | Do not start M0 or implement features. | User brief |

## 4. Dependencies

- Repository access and Flutter toolchain (verified).
- No application feature prerequisites.
- No dependency changes required.

## 5. Affected files

Created:

```text
AGENTS.md
lib/AGENTS.md
test/AGENTS.md
docs/**/*.md
tasks/**/*.md
tasks/active/.gitkeep
tasks/completed/.gitkeep
tasks/completed/OPS-001-engineering-infrastructure/*.md
.opencode/skills/*/SKILL.md
```

Modified: none of the existing application source.

Preserved user changes:

```text
M  lib/main.dart
?? lib/screens/
```

## 6. Implementation steps

1. Inspect the repository, dependencies, schema, models, UI, tests, and build
   configuration.
2. Verify the environment and run baseline gates.
3. Create the documentation structure and write project/architecture docs.
4. Write feature specs and the database ADR.
5. Write development and quality guides with honest baseline results.
6. Create the task workflow, roadmap, todo, lessons, and templates.
7. Write scoped `AGENTS.md` files.
8. Write five OpenCode skills with valid frontmatter.
9. Verify links, YAML, tables, and file inventory.
10. Run final non-destructive validation and record results.

## 7. Acceptance criteria

- [x] Repository analysis covers all Dart files, dependencies, schema, tests,
      and platform config.
- [x] Current state is distinguished from target design.
- [x] All requested directories/files exist.
- [x] Root and scoped `AGENTS.md` files are meaningful and consistent.
- [x] Five skills have valid YAML frontmatter and project-specific workflows.
- [x] Task templates contain all required sections.
- [x] Roadmap covers M0–M9 with exit criteria.
- [x] Todo is prioritized and links debt/blockers.
- [x] Lessons record real, reusable findings.
- [x] No application source was modified.
- [x] No schema/dependency/stack changes were made.
- [x] Validation results are recorded, including failures.
- [x] M0 was not started.

## 8. Testing strategy

- Documentation: relative link check, UTF-8 check, table/fence checks.
- Skills: YAML frontmatter parse and skill loading.
- Code: `dart format --output=none --set-exit-if-changed .`,
  `flutter analyze`, `flutter test`.
- Builds: `flutter build windows`, `flutter build apk --debug`.
- Git: verify only intended files changed and user work preserved.

## 9. Risks

| Risk | Likelihood | Impact | Mitigation |
| --- | --- | --- | --- |
| Accidentally modifying user work | Medium | High | `--output=none`, no code edits, git status checks |
| Overstating implemented features | Medium | High | Verified inventory and status labels |
| Broken doc links | Low | Low | Automated link check |
| Invalid skill frontmatter | Low | Medium | YAML parse + skill load |
| Android build environment blocker | High | Medium | Record exact NDK failure; do not claim pass |
| Scope creep into M0 | Medium | High | Explicit stop; todo tracks M0 |

## 10. Rollback / recovery

The change is documentation-only. Revert by removing the created files. No
application data or schema is affected. Existing code changes were not touched.

## 11. Evidence and completion

- **Analysis:** all Dart sources, `pubspec.yaml`, `pubspec.lock`, platform
  config, `git status`/`git log`.
- **Baseline gates:** format fail (10 files), analyze pass, tests fail (no
  tests), Windows build pass, Android build blocked by missing NDK.
- **Documentation:** 25 files under `docs/`, 3 task docs plus workflow/templates,
  5 skills, 3 `AGENTS.md` files.
- **Verification:** relative links resolve; frontmatter parses; tables/fences
  balanced; no U+FFFD.
- **Review:** `review.md` — Approved.
- **Completion status:** Complete (verified 2026-12-07).

> This is an infrastructure task. It does not make the application test-green;
> M0 remains the next approval gate.
