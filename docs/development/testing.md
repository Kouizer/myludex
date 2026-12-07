# Testing Guide

- **Status:** no real tests exist; `flutter test` currently fails
- **Related:** `../quality/testing-strategy.md`,
  `../quality/quality-gates.md`, `../architecture/database-schema.md`

## 1. Current state

- `test/widget_test.dart` contains an empty `main()` and no imports.
- `flutter test` exits 1 with "No tests ran. No tests were found."
- No unit, widget, database, golden, or integration tests exist.
- `integration_test` is not a declared dependency.
- No coverage configuration or CI is present.

This document defines the target testing practice. Do not describe the suite as
passing until real tests exist and the command succeeds.

## 2. Test layers

| Layer | Location | Purpose | Speed |
| --- | --- | --- | --- |
| Unit | `test/unit/` | Models, validators, formatting, pure logic | Fast |
| Database | `test/database/` | Schema, queries, transactions, migrations, FK behaviour | Medium |
| Widget | `test/widget/` | Screens, forms, states, navigation | Medium |
| Integration | `integration_test/` | End-to-end flows on a device/desktop | Slow |
| Golden | `test/golden/` | Visual regressions (optional, later) | Medium |

## 3. Commands

```powershell
dart format --output=none --set-exit-if-changed .
flutter analyze
flutter test
```

Single file:

```powershell
flutter test test/unit/game_model_test.dart
```

With coverage:

```powershell
flutter test --coverage
```

Coverage output is written to `coverage/lcov.info` (ignored by git). Coverage
percentage alone is not a quality goal; critical paths and data integrity are.

## 4. Unit tests

Use for:

- `GameModel` / `CollectionModel` `toMap`/`fromMap` round-trips, including nulls.
- `copyWith` behaviour and the explicit null-clearing APIs.
- Score validation, formatting, and colour thresholds.
- Search/filter query object construction (without a database).
- Backup manifest parsing and validation (pure functions).

Example shape:

```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:myludex/models/game_model.dart';

void main() {
  test('standalone game round-trips a null collectionId', () {
    final game = GameModel(
      id: 'g1',
      collectionId: null,
      title: 'Standalone',
      userScore: 8.0,
      platform: 'PC',
      status: 'Completed',
      createdAt: DateTime.utc(2026, 12, 7),
    );

    final restored = GameModel.fromMap(game.toMap());

    expect(restored.collectionId, isNull);
    expect(restored.title, 'Standalone');
    expect(restored.userScore, 8.0);
  });
}
```

## 5. Database tests

Use `sqflite_common_ffi` on the host. Never touch a real user database.

Setup pattern:

```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  test('schema creates collections and games', () async {
    final db = await databaseFactory.openDatabase(
      inMemoryDatabasePath,
      options: OpenDatabaseOptions(
        version: 1,
        onCreate: (db, version) async {
          await db.execute('''
            CREATE TABLE collections (
              id TEXT PRIMARY KEY,
              title TEXT NOT NULL,
              posterFileName TEXT,
              userScore REAL NOT NULL,
              description TEXT,
              createdAt TEXT NOT NULL
            )
          ''');
          // ... games table ...
        },
      ),
    );

    final tables = await db.rawQuery(
      "SELECT name FROM sqlite_master WHERE type = 'table'",
    );
    expect(tables.map((row) => row['name']), containsAll(['collections', 'games']));
    await db.close();
  });
}
```

Ideally, tests call the production schema/migration functions rather than
duplicating DDL. That requires extracting schema creation into a testable
function during M1.

Required database cases:

- schema creation and version,
- indexes exist,
- CRUD for both tables,
- null round-trips,
- standalone game,
- FK enforcement (`PRAGMA foreign_keys = ON`),
- collection delete -> `collectionId = NULL`,
- migration from v1 to the next version,
- transaction rollback,
- corrupt/missing file handling.

Use temporary directories for file-based tests and clean them up in `tearDown`.

## 6. Widget tests

Use for:

- `MyLudexApp` builds without exceptions.
- Navigation destinations switch screens.
- Empty, loading, error, and data states render.
- Forms validate and show errors.
- Buttons disable while saving.
- Delete confirmation appears and can be cancelled.

Pattern:

```dart
testWidgets('shell shows the three destinations', (tester) async {
  await tester.pumpWidget(const ProviderScope(child: MyLudexApp()));

  expect(find.text('Koleksiyonlar'), findsWidgets);
  expect(find.text('Oyunlar'), findsWidgets);
  expect(find.text('Ayarlar'), findsWidgets);
});
```

Notes:

- Override repository providers with fakes; never hit real SQLite in widget
  tests.
- Use `pumpAndSettle` carefully with infinite animations; prefer bounded pumps.
- Test at both a narrow (mobile) and wide (desktop) surface size.
- Do not assert exact pixel positions unless using goldens.

## 7. Integration tests

Add only when a real end-to-end flow exists. Required dependency:

```yaml
dev_dependencies:
  integration_test:
    sdk: flutter
```

Run on a device:

```powershell
flutter test integration_test -d windows
flutter test integration_test -d <android-device>
```

Use for:

- Create a collection, add a game, restart, verify persistence.
- Attach a poster and verify it survives restart.
- Export and restore a backup.
- Delete a collection and verify games become standalone.

Integration tests must use an isolated test library/database, not the user's
data. Provide a way to point the app at a temporary directory under test.

## 8. Test data

- Build models with explicit values; avoid shared mutable fixtures.
- Use fixed dates in UTC for deterministic serialization.
- Include nulls, boundary scores, Turkish characters, long strings, and empty
  collections.
- Do not copy real personal library data into fixtures.
- Keep fixtures small and readable.

## 9. Determinism and isolation

- No network access.
- No reliance on the current time; inject a clock or use fixed values.
- No shared database file between tests.
- No dependence on test execution order.
- Clean up temporary directories.
- Avoid `sleep`; use fake async or await the actual future.

## 10. What to test first (M0/M1)

1. Model round-trip with nulls.
2. Widget smoke test for the app shell.
3. Database schema creation in memory.
4. Foreign-key enforcement and `ON DELETE SET NULL`.
5. `copyWith` null-clearing APIs.
6. Score boundary/colour helper.

These tests turn the red test gate green with meaningful coverage.

## 11. Reporting

When reporting test results, include:

- exact command,
- pass/fail count,
- failing test names and the reason,
- whether any test was skipped and why,
- platform/device for integration tests.

Never say "tests pass" based on an empty suite. Never say "should pass"
instead of running the command.

## 12. Known limitations

- No CI pipeline exists.
- No integration test dependency or harness exists.
- Database code is not yet structured for test injection; M1 must extract
  schema/migration functions.
- The current test file must be replaced with real tests, not appended with a
  no-op.
