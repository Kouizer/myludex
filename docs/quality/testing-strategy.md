# Testing Strategy

- **Status:** defined; not yet implemented
- **Related:** `../development/testing.md`, `quality-gates.md`,
  `../architecture/architecture-review.md`

## 1. Risk-based approach

Testing effort follows data-loss and user-visible risk, not an arbitrary coverage
percentage. The highest-risk areas are:

1. **Persistence integrity:** schema, migrations, foreign keys, transactions.
2. **Backup/restore:** partial failure, corrupt archives, version mismatch.
3. **Poster files:** missing/corrupt files, replacement, cleanup, cross-platform
   paths.
4. **Standalone games and collection deletion:** nullable relationships.
5. **Score independence:** collection scores never overwritten by averages.
6. **Offline behaviour:** no core workflow depends on the network.
7. **Cross-platform:** Windows file locking and Android scoped storage.

## 2. Test pyramid for MyLudex

```text
        Manual smoke / platform builds
          Integration tests (few)
        Widget tests (navigation, forms, states)
      Database tests (schema, queries, migrations)
    Unit tests (models, validation, parsing, formatting)
```

- **Many unit tests:** fast, deterministic, cover nulls and boundaries.
- **Focused database tests:** every repository query and migration.
- **Widget tests:** key screens and state transitions, not every pixel.
- **A few integration tests:** end-to-end persistence and backup/restore.
- **Manual platform checks:** file pickers, storage, window resizing, release
  builds.

## 3. What must be unit-tested

- Model `toMap`/`fromMap` round-trips for every field, including nulls.
- Null-clearing update APIs.
- Score parsing, validation, formatting, thresholds.
- Search query object construction and filter composition.
- Backup manifest serialization/validation.
- Archive path safety rules (pure validation).
- Any date/time conversion policy.

## 4. What must be database-tested

- `onCreate` creates both tables and indexes.
- `onConfigure` enables foreign keys.
- Insert/read/update/delete for collections and games.
- Standalone game with `collectionId = null`.
- Collection delete sets `collectionId = null` and does not delete games.
- Invalid FK insert is rejected.
- Transactions roll back on failure.
- Migrations from every supported schema version.
- `DatabaseHelper.close()` and reopen behaviour.
- Search/filter/sort queries return correct rows and stable order.
- Corrupt row data fails predictably (not a silent wrong value).

Use `sqflite_common_ffi` with an in-memory database or temporary directory. Never
use the real app database.

## 5. What must be widget-tested

- App shell builds with `ProviderScope`.
- Navigation switches between Collections, All Games, and Settings at narrow
  and wide widths.
- Collection/game lists render loading, empty, error, and data states.
- Create/edit forms validate and show errors.
- Save buttons disable while an operation is in progress.
- Delete confirmation can be cancelled.
- Missing poster renders the placeholder.
- Score badges use the correct colours at boundaries.

Override providers with fakes. Do not open real files or SQLite in widget tests.

## 6. What must be integration-tested

- Create a collection and game, restart, verify persistence.
- Move a game to standalone and back.
- Delete a collection; verify games remain standalone.
- Attach a poster, restart, verify display; delete the file, verify placeholder.
- Export a backup; restore it; verify counts, nulls, scores, and posters.
- Corrupt a backup and verify the live library is unchanged.
- Restore on a second platform if feasible.

Integration tests need an isolated data directory. Do not run them against the
developer's real library.

## 7. Backup/restore test matrix

Follow the matrix in `../architecture/backup-system.md` section 9. At minimum:

- empty library,
- standalone games,
- missing posters,
- corrupt ZIP,
- invalid/missing manifest,
- future schema,
- checksum mismatch,
- path traversal,
- zip bomb limits,
- cancel before install,
- failure during install with rollback,
- double restore.

These are release-blocking tests.

## 8. Cross-platform testing

| Area | Windows | Android |
| --- | --- | --- |
| App launch | Required | Required |
| DB open/read/write | Required | Required |
| Poster attach/display | Required | Required |
| File picker cancel/URI | Required | Required on device |
| Backup save/open | Required | Required on device |
| Restore rollback | Required | Required on device |
| Window/layout | Resize to narrow/wide | Phone portrait/landscape |
| Release build | Required | Required |

A Windows-only result is not sufficient for release.

## 9. Test data policy

- No real personal library data in fixtures.
- Use fixed UTC dates.
- Include Turkish characters and locale-sensitive input.
- Include boundary scores and null optional fields.
- Include a small "large library" fixture (for example 500 games) for search
  performance sanity, not for unit tests.
- Keep golden images small and stable.

## 10. Coverage and quality metrics

Coverage is a diagnostic, not a target. Suggested focus:

- 100% of model serialization branches (including nulls).
- 100% of repository methods have at least one test.
- Every migration has a test.
- Every backup/restore failure path has a test.
- Every bug fix has a regression test.

Do not chase a percentage by testing getters or generated code.

## 11. Test environment

- Local host: Windows 11, Flutter 3.50.0.
- Database tests: FFI on host.
- Android: emulator or physical device; file picker/storage must be on a real
  device if the emulator differs.
- No network is required for any test.
- No CI exists yet. If added, run G1–G3 on every change and G4 on release
  branches.

## 12. Milestone test focus

| Milestone | Focus |
| --- | --- |
| M0 | Baseline smoke tests, model round-trip, DB schema creation, FK test |
| M1 | Repositories, migrations, null-clearing, transactions |
| M2 | Collections CRUD and deletion semantics |
| M3 | Games CRUD, standalone, move, scoring independence |
| M4 | Poster validation, storage, replacement, missing files, cleanup |
| M5 | Widget states, responsive layout, accessibility basics |
| M6 | Search/filter/sort correctness, Turkish characters, performance |
| M7 | Backup/restore matrix, rollback, cross-platform archives |
| M8 | Platform builds and manual flows on Windows and Android |
| M9 | Release smoke test, upgrade path, signing |

## 13. Exit criteria for a release

- All quality gates pass.
- No known data-loss bug.
- Backup/restore has been tested on both platforms.
- Migration from the previous released schema is tested.
- A manual smoke test covers create/edit/delete/search/poster/backup/restore.
- Results are recorded with commands, devices, and dates.
- Known limitations are documented in the release notes.

## 14. Anti-patterns

- Empty or disabled tests to make the gate green.
- Asserting only that a widget exists when the behaviour is the point.
- Using the real database in tests.
- Depending on test order or wall-clock time.
- Testing private methods instead of behaviour.
- Treating analyze as a substitute for tests or builds.
- Claiming cross-platform support from one platform's result.
