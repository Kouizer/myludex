# Architecture Review

- **Review date:** 2026-12-07
- **Scope:** entire working tree (tracked files, user changes, dependencies,
  platform configuration, baseline commands)
- **Type:** read-only architecture and technical-debt review
- **Code changed by this review:** none

## 1. Method

1. Inspected every Dart file in `lib/` and `test/`.
2. Inspected `pubspec.yaml`, `pubspec.lock`, `analysis_options.yaml`,
   `.metadata`, `.gitignore`, `README.md`.
3. Inspected Android and Windows build configuration and manifests.
4. Ran `git status`, `git diff`, and reviewed the commit history.
5. Ran baseline `dart format` check, `flutter analyze`, and `flutter test`.
6. Cross-checked declared dependencies against actual imports/call sites.
7. Compared the verified implementation with the intended product scope.

No runtime execution, database interaction, or manual UI walkthrough was part of
this review. Statements about runtime behaviour are marked as unverified.

## 2. Summary

The repository is a clean, small Flutter foundation with a sensible offline
direction and a reasonable initial schema. It is not yet an application: there
is no data-access layer, no feature state, no CRUD, no poster handling, no
backup, and no tests. Several quality gates fail at baseline.

**Overall maturity:** early foundation (pre-M0).
**Release readiness:** not close.
**Highest-risk area:** persistence integrity (foreign keys, migrations, no
repository boundary, no tests).

## 3. Findings

### F-01 — No repository or data-access boundary

- **Severity:** High
- **Evidence:** `lib/core/database/database_helper.dart` is the only data file;
  no `repository`, `dao`, `data source`, or query methods exist. No screen
  imports the helper.
- **Impact:** The first feature will be tempted to put SQL in a widget/provider
  or grow `DatabaseHelper` into a god object. Both violate the target
  architecture and make testing hard.
- **Recommendation:** Introduce `CollectionRepository` and `GameRepository`
  (or feature-local equivalents) that own SQL and return models. Inject them
  through Riverpod. Keep `DatabaseHelper` responsible only for opening,
  configuring, migrating and closing the database.
- **Milestone:** M1

### F-02 — Riverpod is installed but unused

- **Severity:** High
- **Evidence:** `lib/main.dart` has `ProviderScope`; there are no `Provider`,
  `Notifier`, `AsyncNotifier`, or `ref` usages anywhere else.
- **Impact:** The stated state-management architecture is unproven. Adding
  feature state ad hoc later risks inconsistent patterns.
- **Recommendation:** Establish one reference feature slice (likely
  collections) with a repository provider and an `AsyncNotifier`, including
  loading/empty/error states, before duplicating the pattern.
- **Milestone:** M1/M2

### F-03 — Foreign-key enforcement is not configured

- **Severity:** High
- **Evidence:** `_createDB` declares
  `FOREIGN KEY (collectionId) REFERENCES collections (id) ON DELETE SET NULL`,
  but `openDatabase` has no `onConfigure` and no `PRAGMA foreign_keys = ON`.
- **Impact:** SQLite foreign keys are off by default per connection. Deleting a
  collection may leave games pointing at a missing collection instead of
  becoming standalone. The declared behaviour is unverified.
- **Recommendation:** Add `onConfigure: (db) => db.execute('PRAGMA foreign_keys
  = ON')`, then a database test that deletes a collection and asserts the game
  remains with `collectionId == null`. Also verify with
  `PRAGMA foreign_keys` returning `1`.
- **Milestone:** M1

### F-04 — No migration mechanism

- **Severity:** High
- **Evidence:** `openDatabase(path, version: 1, onCreate: _createDB)` has no
  `onUpgrade`, `onDowngrade`, or version constant.
- **Impact:** Any schema change will either fail on existing installs or require
  destructive reinstall. This is a data-loss risk before the first release.
- **Recommendation:** Introduce a schema version constant and ordered migration
  steps. Add a migration test from v1 to v2 using a temporary database. Record
  every migration in `database-schema.md`.
- **Milestone:** M1

### F-05 — Database lifecycle is fragile

- **Severity:** Medium
- **Evidence:** `DatabaseHelper.close()` awaits the database and closes it but
  does not set `_database = null`. The singleton then returns a closed handle.
- **Impact:** Tests, hot restart scenarios, or future "close/reopen" features
  can hit `DatabaseException: database_closed`.
- **Recommendation:** Set `_database = null` after closing, guard concurrent
  opens, and expose a test-only reset. Consider owning the lifecycle through a
  provider instead of a static singleton.
- **Milestone:** M1

### F-06 — No tests, and the test gate fails

- **Severity:** High
- **Evidence:** `test/widget_test.dart` has an empty `main()` and no imports.
  `flutter test` exits 1 with "No tests ran. No tests were found."
- **Impact:** No protection for model mapping, schema, FK behaviour, navigation,
  or future repositories. A failing gate is worse than no gate because it
  normalizes red builds.
- **Recommendation:** Add real smoke tests immediately in M0:
  - a model round-trip unit test,
  - a widget test that pumps `MyLudexApp` and finds the three destinations,
  - a database test using `sqflite_common_ffi` that creates the schema in a
    temporary directory.
- **Milestone:** M0/M1

### F-07 — Formatting gate fails on all Dart files

- **Severity:** Medium
- **Evidence:** `dart format --output=none --set-exit-if-changed .` reports 10
  files would change and exits 1. Files include `lib/main.dart` (user-modified),
  models, screens, and the empty test.
- **Impact:** Formatting is not enforced; future diffs carry noise. The
  user-modified file must not be reformatted blindly.
- **Recommendation:** After user approval, run `dart format` once on the
  existing Dart files (including the uncommitted work), commit formatting
  separately, then enforce the check in the workflow.
- **Milestone:** M0

### F-08 — Declared dependencies overstate implemented capability

- **Severity:** Medium
- **Evidence:** `archive`, `file_picker`, `image`, `uuid`, `http`,
  `shared_preferences`, `flutter_markdown_plus`, and `intl` have no imports or
  call sites.
- **Impact:** A reader may assume backup, posters, HTTP, or preferences exist.
  Unused packages increase supply-chain and maintenance surface.
- **Recommendation:** Do not remove blindly; each is plausibly needed for a
  planned feature. Mark them in the dependency table and only keep a package
  when the feature that uses it lands. Remove `http` unless an online metadata
  feature is explicitly approved.
- **Milestone:** M0 decision / per feature

### F-09 — No error-handling or logging strategy

- **Severity:** Medium
- **Evidence:** No error types, no result type, no logger, no try/catch around
  database open or path resolution.
- **Impact:** A failed database open, permission error, or corrupt file will
  surface as an unhandled exception or a blank screen.
- **Recommendation:** Define a small domain error type and a single logging
  entry point. Add a startup error state for database initialization. Do not add
  a heavy logging package without an ADR.
- **Milestone:** M1

### F-10 — `copyWith` cannot clear nullable fields

- **Severity:** Medium
- **Evidence:** `CollectionModel.copyWith` uses `posterFileName ?? this
  .posterFileName` and `description ?? this.description`; `GameModel.copyWith`
  does the same for `collectionId`, `posterFileName`, `playTimeHours`, `notes`,
  and `releaseYear`.
- **Impact:** A game cannot be moved to standalone (`collectionId = null`), a
  poster cannot be removed, and notes cannot be cleared through `copyWith`.
  This directly conflicts with standalone-game and poster-removal requirements.
- **Recommendation:** Add explicit methods (`detachFromCollection()`,
  `clearPoster()`, `clearNotes()`) or sentinel-based `copyWith` semantics. Test
  the null transitions.
- **Milestone:** M1

### F-11 — Score rules are undefined beyond colour thresholds

- **Severity:** Medium
- **Evidence:** `AppColors.getScoreColor` maps >= 8.0 to high, >= 5.0 to medium,
  else low. Both models store `userScore` as `REAL NOT NULL` with no range
  constraint or validation. No scoring UI or average logic exists.
- **Impact:** The scale (0–10 vs 0–5 vs 0–100), precision, and rounding are
  undocumented. Collection score independence is a stated rule but not tested.
- **Recommendation:** Record a scoring ADR/spec: scale 0.0–10.0 (inferred from
  colour thresholds), allowed precision (one decimal), validation, and explicit
  independence from game averages. Add a `CHECK` constraint only with a
  migration.
- **Milestone:** M3

### F-12 — Poster lifecycle is entirely missing

- **Severity:** High
- **Evidence:** `posterFileName` columns exist; `assets/images/
  placeholder_poster.png` exists; `image` and `file_picker` are unused. No
  storage directory, copy, validation, replacement, or cleanup logic exists.
- **Impact:** The central visual feature has no implementation. Naive future
  implementations risk storing absolute paths, using cache directories, or
  losing files on restore.
- **Recommendation:** Build a `PosterStorage` service around the app support
  directory, with collision-resistant names, temp-write-then-rename, image
  validation, and an explicit orphan-cleanup operation. Add tests using a temp
  directory.
- **Milestone:** M4

### F-13 — Backup/restore is not implemented and has no integrity design

- **Severity:** High
- **Evidence:** No archive, manifest, export, import, or restore code. The
  `archive` and `file_picker` packages are unused.
- **Impact:** The product promises local backups; without a staged restore
  design, a future implementation can corrupt the only copy of the library.
- **Recommendation:** Follow `backup-system.md`: manifest, staged extraction,
  schema validation, staged swap, rollback, version checks. Test corrupt and
  partial archives.
- **Milestone:** M7

### F-14 — Navigation is local state with hardcoded strings and breakpoint

- **Severity:** Low
- **Evidence:** `MainNavigationScreen` uses `_selectedIndex` and an 800 px
  width check; labels are Turkish literals; no router.
- **Impact:** Acceptable for a three-tab shell today. It will not support deep
  links, per-tab navigation stacks, or localization without refactoring.
- **Recommendation:** Do not adopt a router until a concrete need exists. When
  adding localization, centralize strings. Revisit the breakpoint with real
  layout testing.
- **Milestone:** M5

### F-15 — Default project metadata and release configuration

- **Severity:** Low (High at release)
- **Evidence:** `pubspec.yaml` description is "A new Flutter project.";
  `README.md` is the Flutter template; Android label is `myludex`; Windows
  product name is `myludex`; Android release uses the debug signing config.
- **Impact:** Not user-facing during development; blocks a credible release.
- **Recommendation:** Set product name, description, icons, versioning, and a
  real release signing configuration in M9. Record signing secrets outside the
  repository.
- **Milestone:** M9

### F-16 — No schema constraints for data quality

- **Severity:** Low
- **Evidence:** No `CHECK` constraints for score range, non-empty title, or
  valid `playTimeHours >= 0`; `status` and `platform` are free text.
- **Impact:** Invalid data can enter through future repositories unless every
  write path validates manually.
- **Recommendation:** Validate in repositories first; add `CHECK` constraints
  with a migration if the rules are stable. Consider enums in Dart while
  storing stable string codes.
- **Milestone:** M1/M3

### F-17 — Unverified runtime and platform behaviour

- **Severity:** Medium
- **Evidence:** No app run, database integration test, or platform build was
  recorded before this review. `flutter doctor` passes for Windows and Android,
  but that is not proof the app builds or opens its database.
- **Impact:** Path, FFI, and plugin issues can hide until a real feature lands.
- **Recommendation:** Run Windows and Android builds during M0 and record
  results. Add a database open/read/write smoke test under `sqflite_common_ffi`.
- **Milestone:** M0/M8

## 4. Positive observations

- The schema already models nullable `collectionId` correctly for standalone
  games.
- `ON DELETE SET NULL` expresses the right product intent, even if enforcement
  is not configured yet.
- Indexes on `games.collectionId` and `games.title` anticipate real queries.
- Model serialization is explicit; there is no reflection or code generation
  to maintain.
- Desktop FFI initialization is correctly gated by `Platform.isWindows ||
  Platform.isLinux`.
- The responsive shell is a reasonable starting point for a dual-target app.
- `.gitignore` correctly excludes build output and local tooling.
- The codebase is small enough that a disciplined M0/M1 can establish clean
  boundaries without a risky rewrite.

## 5. Recommended sequence

1. **M0:** Fix format and test gates; add baseline smoke tests; verify both
   platform builds; keep scope free of feature work.
2. **M1:** Split database connection from repositories; enable foreign keys;
   add migrations; add model null-handling; add DB tests.
3. **M2–M3:** Build collections and games end-to-end through Riverpod and
   repositories, with scoring rules.
4. **M4:** Poster storage.
5. **M5–M6:** UI, search/filter/sort.
6. **M7:** Backup/restore with integrity tests.
7. **M8–M9:** Platform validation and release.

## 6. Review limitations

- No device/emulator run.
- No database opened at runtime.
- No manual UI walkthrough.
- No performance profiling.
- Build results are recorded separately in `docs/quality/quality-gates.md`
  after infrastructure verification.
