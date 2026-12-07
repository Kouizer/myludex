# Roadmap

- **Last updated:** 2026-12-07
- **Current stage:** M0 — implementation in progress (M0-001, M0-002 complete)
- **Next action:** start M0-003 (replace the empty test suite)

Status values: **Not started**, **Awaiting approval**, **In progress**,
**Blocked**, **Complete**.

## Pre-M0 — Engineering infrastructure

- **Status:** Complete (2026-12-07)
- **Scope:** repository analysis, documentation system, task workflow, OpenCode
  skills, quality-gate definition, scoped agent instructions.
- **Not included:** application features, schema changes, dependency upgrades,
  code rewrites, M0 implementation.
- **Output:** `AGENTS.md`, `docs/`, `tasks/`, `.opencode/skills/`,
  `lib/AGENTS.md`, `test/AGENTS.md`.
- **Record:** `tasks/completed/OPS-001-engineering-infrastructure/`.
- **Verification:** documentation inspected; `flutter analyze` passes; Windows
  release build passes; Android debug build blocked by missing NDK (environment,
  recorded in quality gates); baseline format/test gates fail and are tracked.

## Milestone summary

| Milestone | Name | Status | Depends on |
| --- | --- | --- | --- |
| M0 | Repository analysis and project foundation | In progress | Pre-M0 |
| M1 | Database and data models | Not started | M0 |
| M2 | Collection management | Not started | M1 |
| M3 | Game management and scoring | Not started | M1 |
| M4 | Poster management | Not started | M3 |
| M5 | UI and visual design | Not started | M2, M3 |
| M6 | Search, filtering and sorting | Not started | M3 |
| M7 | Backup and restore | Not started | M4 |
| M8 | Windows and Android validation | Not started | M2–M7 |
| M9 | Release preparation | Not started | M8 |

**MVP focus (approved):** collections, games (including standalone),
game-to-collection assignment, basic scores/play statuses, poster management,
basic search/sorting, and Windows/Android builds. Backup/restore (M7) is
deferred beyond the first MVP.

## M0 — Repository analysis and project foundation

**Objective:** establish a trustworthy, green baseline and a working test
harness before feature work.

**Why first:** the current format and test gates fail, the database is untested,
and no test infrastructure exists. Building features on a red baseline hides
regressions.

**Deliverables:**

- Approve the scope and the pre-M0 documentation (M0-001, complete).
- Fix formatting across the existing Dart files in a dedicated, approved change
  (including the committed navigation shell). Done in M0-002.
- Replace the empty test file with meaningful tests (M0-003):
  - model round-trip (including nulls),
  - app shell widget smoke test.
- Add a database test harness (M0-004): SQLite schema creation with
  `sqflite_common_ffi`; extract schema creation for testability if needed (no
  behaviour change).
- Verify Windows and Android builds (M0-005); if Android is blocked by a missing
  NDK, install it with standard Android SDK tooling or record a blocker. Do not
  change `ndkVersion` without approval.
- Establish a small debug logging/error boundary only if needed for tests; do
  not build a framework.
- Update `docs/PROJECT.md`, `AGENTS.md`, `tasks/todo.md`, and the quality-gate
  baseline (M0-006).

**Exit criteria:**

- [x] M0 scope and decisions approved (M0-001).
- [x] `dart format --output=none --set-exit-if-changed .` passes.
- [ ] `flutter analyze` passes.
- [ ] `flutter test` passes with real tests.
- [ ] Database schema-creation smoke test passes in memory/temporary storage
      (foreign-key enforcement belongs to M1).
- [ ] `flutter build windows` passes.
- [ ] `flutter build apk --debug` passes, or the environment blocker is
      documented with a concrete resolution.
- [ ] No feature behaviour was added.
- [ ] Results are recorded with commands and dates.

## M1 — Database and data models

**Objective:** make persistence safe, testable, and ready for features.

**Deliverables:**

- Split connection management from query/data-access code.
- Add `CollectionRepository` and `GameRepository` (or feature-local
  equivalents) with parameterized CRUD.
- Enable `PRAGMA foreign_keys = ON` in `onConfigure`; verify
  `ON DELETE SET NULL`.
- Add a schema version constant and ordered `onUpgrade` migrations.
- Fix `DatabaseHelper.close()` lifecycle and make test reset possible.
- Add explicit null-clearing APIs for nullable model fields.
- Add typed app errors for persistence failures.
- Database tests for schema, CRUD, nulls, FK, transactions, and migrations.
- Update the schema documentation and technical-debt register.

**Exit criteria:**

- [ ] No SQL outside the data layer.
- [ ] FK enforcement tested.
- [ ] Migration from v1 to the next version tested (even if the next version
      adds only metadata).
- [ ] Standalone games round-trip with `collectionId = null`.
- [ ] Collection deletion detaches games.
- [ ] Transaction rollback tested.
- [ ] No regressions in M0 gates.

## M2 — Collection management

**Objective:** deliver the first end-to-end feature slice.

**Deliverables:**

- Collection list/grid with loading, empty, error, and data states.
- Create/edit form with title, description, score, and poster placeholder.
- Collection detail with its games (or an empty state until M3).
- Delete with confirmation; games detach.
- Riverpod providers/notifiers wired to the repository.
- Widget tests for states, validation, and delete confirmation.
- Feature documentation updated to actual behaviour.

**Exit criteria:**

- [ ] CRUD works and persists across restart.
- [ ] Empty title rejected.
- [ ] Delete detaches games (DB test).
- [ ] Collection score independent from games.
- [ ] UI refreshes without restart.
- [ ] Windows and Android builds pass.

## M3 — Game management and scoring

**Objective:** deliver game CRUD, standalone games, moves, and scoring.

**Deliverables:**

- Game list scoped to all / collection / standalone.
- Create/edit form with collection picker, platform, status, score, play time,
  release year, notes, poster placeholder.
- Move into/out of a collection.
- Delete with confirmation.
- Score input, validation, formatting, and colour display.
- Independence tests for collection vs game scores.
- Widget/unit tests for validation, nulls, moves, and boundaries.

**Exit criteria:**

- [ ] Standalone games are first-class.
- [ ] Move/detach works without duplication.
- [ ] All optional fields round-trip, including clearing to null.
- [ ] Score rules enforced and tested.
- [ ] Collection score never changes when a game score changes.
- [ ] Windows and Android builds pass.

## M4 — Poster management

**Objective:** implement the complete poster lifecycle.

**Deliverables:**

- Persistent poster directory resolved via `path_provider`.
- File picker integration with cancel/URI handling.
- Image validation (format, size, decode).
- UUID filenames; temp-write + rename.
- Attach/replace/remove for collections and games.
- Placeholder fallback with `errorBuilder`.
- Explicit orphan cleanup.
- Tests with temporary directories.
- Backup inclusion contract documented/prepared.

**Exit criteria:**

- [ ] Posters persist across restart.
- [ ] Missing/corrupt files do not crash.
- [ ] Replace/remove leave no dangling database reference.
- [ ] Orphan cleanup is safe and explicit.
- [ ] Windows and Android picker/storage verified.
- [ ] Builds pass.

## M5 — UI and visual design

**Objective:** make the app coherent, accessible, and pleasant on both targets.

**Deliverables:**

- Finalized dark theme and spacing/typography scale.
- Responsive layouts for desktop and mobile.
- Consistent score badges and colour usage.
- Empty, loading, error, and confirmation states across the app.
- Accessibility pass: contrast, semantics, text scaling, keyboard/touch.
- Localization decision (hardcoded Turkish vs proper localization) recorded as
  an ADR.
- Visual consistency review.

**Exit criteria:**

- [ ] Core flows usable at phone and desktop sizes.
- [ ] No overflow at large text scale.
- [ ] Contrast and semantics checked.
- [ ] Localization approach documented.
- [ ] No functional regressions.

## M6 — Search, filtering and sorting

**Objective:** make a growing library easy to navigate.

**Deliverables:**

- Search field with debounce and stale-result protection.
- Filters: collection/standalone, status, platform, score.
- Sort: title, score, release year, created date; stable tie-breakers.
- Active filter UI and clear-all.
- Repository queries with parameters and tests.
- Turkish character/case-folding test.
- Performance check with a realistic fixture.

**Exit criteria:**

- [ ] Search/filter/sort work offline.
- [ ] Queries are parameterized.
- [ ] No-results vs empty-library states.
- [ ] Deterministic order.
- [ ] Tests cover edge input and nulls.
- [ ] Builds pass.

## M7 — Backup and restore

**Objective:** deliver safe local backup and restore.

**Deliverables:**

- Versioned ZIP format with manifest, database snapshot, and posters.
- Export with consistent snapshot and archive verification.
- Restore with staging, validation, rollback, and UI refresh.
- Compatibility checks for format/schema versions.
- Corrupt/partial/path-traversal/zip-bomb handling.
- Cross-platform restore tests.
- Recovery handling for interrupted restore.
- Feature and architecture docs updated.

**Exit criteria:**

- [ ] Full backup/restore matrix passes.
- [ ] Failed restore leaves the previous library intact.
- [ ] Corrupt/future archives rejected safely.
- [ ] Standalone games and scores survive round-trip.
- [ ] Windows and Android verified.
- [ ] Builds pass.

## M8 — Windows and Android validation

**Objective:** prove the app works on both targets, not just compiles.

**Deliverables:**

- Windows release build and clean-profile smoke test.
- Android debug/release build on a device or representative emulator.
- Manual flows: create, edit, delete, search, poster, backup, restore, restart.
- Storage/picker/permission verification.
- Window resizing and Android rotation/process death checks.
- Performance sanity on a realistic library.
- Defect list and fixes.

**Exit criteria:**

- [ ] All core flows pass on both platforms.
- [ ] No platform-specific data loss.
- [ ] Release builds launch.
- [ ] Known limitations documented.

## M9 — Release preparation

**Objective:** produce a credible, signed, documented release.

**Deliverables:**

- Product name, description, icons, and metadata.
- Real Android signing configuration (secrets outside the repo).
- Version/build number and release notes.
- Database upgrade path from the previous release.
- Clean-install and upgrade smoke tests.
- Release artifacts and checksums.
- README and user-facing backup/restore instructions.
- Final quality-gate and release-checklist sign-off.

**Exit criteria:**

- [ ] Release checklist complete.
- [ ] Signed artifacts produced.
- [ ] Upgrade preserves data.
- [ ] Backup/restore verified.
- [ ] Documentation matches the release.
- [ ] No known data-loss bug.

## Cross-cutting rules

- M0 must be approved and completed before M1.
- M1 must establish repositories, FK enforcement, migrations, and tests before
  feature data access.
- M2 and M3 may overlap only after M1 is stable.
- M4 depends on M3's entity forms and storage decisions.
- M6 can start after M3's queries exist.
- M7 must not start before poster storage is stable.
- M8 is a validation milestone, not a bug-fixing dump; defects found there
  return to their owning milestone.
- M9 is last; do not ship with default metadata or debug signing.

## Scope discipline

- Do not start a milestone without an approved task.
- Do not pull future-milestone work into the current one.
- Add discovered work to `todo.md` and let the roadmap decide priority.
- Update this roadmap when a milestone is completed or re-scoped.
