# test/ — Testing Instructions

Read the root `AGENTS.md` first. These rules apply to everything under `test/`
and `integration_test/` (when it exists).

## 1. Current state (2026-12-07)

- `test/widget_test.dart` contains an empty `main()` and no imports.
- `flutter test` fails with "No tests ran. No tests were found."
- No unit, widget, database, golden, or integration tests exist.
- `integration_test` is not a declared dependency.

The first testing task is to replace the placeholder with real tests. Do not
append a no-op test or disable the gate.

## 2. Layout

```text
test/
├── unit/          # models, validation, formatting, pure logic
├── widget/        # screens, forms, states, navigation
├── database/      # schema, queries, transactions, migrations
└── golden/        # optional visual regressions
integration_test/  # only after adding the dependency
```

One test file per unit under test, named `<subject>_test.dart`.

## 3. General rules

- Test behaviour, not private implementation.
- Test names describe the scenario and expected outcome.
- Keep tests deterministic: fixed dates, no network, no wall-clock dependence,
  no test-order dependence.
- Use `setUp`/`tearDown` to create and dispose resources.
- Do not share mutable fixtures between tests.
- Do not use the developer's real database or poster directory.
- Do not copy real personal library data into fixtures.
- Do not weaken or skip a test to make a build pass.
- Every bug fix gets a regression test.

## 4. Unit tests

Cover:

- `CollectionModel` / `GameModel` `toMap`/`fromMap` round-trips.
- Every nullable field, including null.
- Explicit null-clearing/detach APIs.
- Score validation, format, and colour thresholds.
- Search/filter query construction.
- Backup manifest parsing/validation.

Use `package:flutter_test/flutter_test.dart`. Pure Dart tests still run under
`flutter test`.

## 5. Database tests

- Use `sqflite_common_ffi`; initialize it in `setUpAll`.
- Use `inMemoryDatabasePath` or a unique temporary directory per test.
- Prefer calling production schema/migration functions over duplicating DDL.
- Close databases in `tearDown`.
- Delete temporary directories.
- Never point at the app's real database path.

Required cases:

- schema creation and version,
- tables and indexes,
- CRUD for collections and games,
- standalone game (`collectionId = null`),
- foreign-key enforcement and `ON DELETE SET NULL`,
- transaction rollback,
- migrations,
- null round-trips,
- close/reopen lifecycle.

## 6. Widget tests

- Wrap widgets in `ProviderScope`.
- Override repositories/storage with fakes; no real I/O.
- Test narrow (mobile) and wide (desktop) sizes where layout matters.
- Test loading, empty, error, and data states.
- Test validation messages and disabled buttons during save.
- Test delete confirmation cancel and confirm.
- Use bounded pumps; avoid unbounded `pumpAndSettle` with infinite animations.
- Do not assert exact pixel positions unless using a golden test.

## 7. Integration tests

Add only when a real end-to-end flow exists and `integration_test` is declared.

- Use an isolated temporary data directory.
- Cover persistence across restart, poster attach/display, backup/restore, and
  standalone-game detach.
- Run on Windows and a representative Android device/emulator.
- Record the device and OS in the evidence.

## 8. Commands

```powershell
flutter test
flutter test test/unit/game_model_test.dart
flutter test --coverage
flutter test integration_test -d windows
```

Also run `dart format` and `flutter analyze` for test code.

## 9. Evidence

When reporting:

- exact command,
- pass/fail counts,
- failing test names and reasons,
- skipped tests and why,
- platform/device for integration tests.

An empty suite is a failure. "Tests should pass" is not evidence.

## 10. Anti-patterns

- Tests that only assert a widget exists when behaviour is the point.
- A single giant test covering unrelated behavior.
- Depending on execution order or real time.
- Hitting the real SQLite database or filesystem.
- Catching exceptions in tests to hide failures.
- Commenting out assertions.
- Adding `skip: true` without a recorded reason.
- Mocking the thing under test.
