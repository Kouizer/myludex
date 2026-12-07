# Database Schema

- **Engine:** SQLite
- **Current schema version:** 1
- **Database file:** `myludex.db`
- **Source of truth:** `lib/core/database/database_helper.dart`
- **Verified on:** 2026-12-07
- **Status:** version-1 schema exists; no migrations, repositories, or queries
  exist yet

## 1. Connection and location

```text
Windows / Linux:
  getApplicationSupportDirectory() + myludex.db

Android:
  getDatabasesPath() + myludex.db
```

`main.dart` calls `sqfliteFfiInit()` and sets
`databaseFactory = databaseFactoryFfi` on Windows/Linux. Android uses the
standard `sqflite` platform implementation.

`DatabaseHelper` is a lazy singleton. The first access opens the database with
`version: 1` and `onCreate: _createDB`.

Gaps:

- No `onConfigure` and no explicit `PRAGMA foreign_keys = ON`.
- No `onUpgrade`, `onDowngrade`, or migration registry.
- No busy timeout, WAL mode, or journal-mode decision.
- `close()` does not clear the cached handle.

## 2. Entity relationship

```mermaid
erDiagram
    COLLECTIONS ||--o{ GAMES : contains
    COLLECTIONS {
        TEXT id PK
        TEXT title
        TEXT posterFileName
        REAL userScore
        TEXT description
        TEXT createdAt
    }
    GAMES {
        TEXT id PK
        TEXT collectionId FK
        TEXT title
        TEXT posterFileName
        REAL userScore
        TEXT platform
        TEXT status
        REAL playTimeHours
        TEXT notes
        INTEGER releaseYear
        TEXT createdAt
    }
```

A game has zero or one collection. A collection has zero or more games.
Deleting a collection is intended to set `games.collectionId` to `NULL`, not to
delete the games.

## 3. DDL (version 1)

```sql
CREATE TABLE collections (
  id TEXT PRIMARY KEY,
  title TEXT NOT NULL,
  posterFileName TEXT,
  userScore REAL NOT NULL,
  description TEXT,
  createdAt TEXT NOT NULL
);

CREATE TABLE games (
  id TEXT PRIMARY KEY,
  collectionId TEXT,
  title TEXT NOT NULL,
  posterFileName TEXT,
  userScore REAL NOT NULL,
  platform TEXT NOT NULL,
  status TEXT NOT NULL,
  playTimeHours REAL,
  notes TEXT,
  releaseYear INTEGER,
  createdAt TEXT NOT NULL,
  FOREIGN KEY (collectionId) REFERENCES collections (id) ON DELETE SET NULL
);

CREATE INDEX idx_games_collectionId ON games(collectionId);
CREATE INDEX idx_games_title ON games(title);
```

## 4. Column reference

### `collections`

| Column | Type | Null | Notes |
| --- | --- | --- | --- |
| `id` | `TEXT` | No | Primary key. Intended to be a UUID string. |
| `title` | `TEXT` | No | Display name. No uniqueness constraint. |
| `posterFileName` | `TEXT` | Yes | Filename only, not an absolute path. Resolved against poster storage. |
| `userScore` | `REAL` | No | Independent user-authored score. No range constraint. |
| `description` | `TEXT` | Yes | Free-form description. |
| `createdAt` | `TEXT` | No | ISO-8601 string written by `DateTime.toIso8601String()`. |

### `games`

| Column | Type | Null | Notes |
| --- | --- | --- | --- |
| `id` | `TEXT` | No | Primary key. Intended to be a UUID string. |
| `collectionId` | `TEXT` | Yes | `NULL` means a standalone game. FK to `collections.id`. |
| `title` | `TEXT` | No | Display name. Indexed. |
| `posterFileName` | `TEXT` | Yes | Filename only. |
| `userScore` | `REAL` | No | Independent user score. No range constraint. |
| `platform` | `TEXT` | No | Free-form text today; no enum or lookup table. |
| `status` | `TEXT` | No | Free-form text today (for example playing/completed); no enum. |
| `playTimeHours` | `REAL` | Yes | Hours played. No non-negative constraint. |
| `notes` | `TEXT` | Yes | Review/notes. |
| `releaseYear` | `INTEGER` | Yes | No range constraint. |
| `createdAt` | `TEXT` | No | ISO-8601 string. |

## 5. Indexes

| Index | Columns | Purpose |
| --- | --- | --- |
| `idx_games_collectionId` | `games.collectionId` | Collection detail and standalone-game queries. |
| `idx_games_title` | `games.title` | Title sorting/searching prefix queries. |

Missing indexes to consider when search lands:

- `games(status)`, `games(platform)`, `games(releaseYear)` if used as filters.
- A case-insensitive search strategy (`COLLATE NOCASE` or normalized lowercase
  column) for `title`. A plain `LIKE '%term%'` cannot use the title index.
- `collections(title)` for ordering, unless collections are few.

Do not add indexes speculatively; validate with `EXPLAIN QUERY PLAN` on realistic
data.

## 6. Foreign-key behaviour

The DDL declares:

```sql
FOREIGN KEY (collectionId) REFERENCES collections (id) ON DELETE SET NULL
```

SQLite enforces foreign keys only when `PRAGMA foreign_keys = ON` is set for the
connection. The current code does not set it, so the declared action may be
inactive. This is **unverified at runtime** and must be tested.

Required M1 change:

```dart
openDatabase(
  path,
  version: schemaVersion,
  onConfigure: (db) async {
    await db.execute('PRAGMA foreign_keys = ON');
  },
  onCreate: _createDB,
  onUpgrade: _upgradeDB,
)
```

Required test:

1. Open a temporary database with the production configuration.
2. Insert a collection and a game referencing it.
3. Delete the collection.
4. Assert the game still exists and `collectionId IS NULL`.
5. Assert `PRAGMA foreign_keys` returns `1`.

## 7. Data semantics and rules

### Identifiers

- `id` is a `TEXT` primary key. New rows should use UUID v4 (`uuid` package is
  already declared for this purpose). Do not use auto-increment integers.
- IDs are opaque; never parse them.

### Scores

- Stored as `REAL`, intended range 0.0–10.0 (inferred from
  `AppColors.getScoreColor` thresholds at 5.0 and 8.0).
- Collection and game scores are independent. No average is stored.
- Precision: one decimal place is the working assumption; confirm in the
  scoring spec before adding constraints.
- No `CHECK (userScore BETWEEN 0 AND 10)` exists yet. Add it only through a
  migration with a data-cleanup plan.

### Timestamps

- `createdAt` is ISO-8601 text, e.g. `2026-12-07T14:30:00.000`.
- There is no `updatedAt`. Add it with a migration if change tracking is needed.
- Store local or UTC consistently; `toIso8601String()` preserves the
  `DateTime`'s UTC flag. Decide and document one convention before adding
  cross-timezone logic.

### Nullable game fields

- `collectionId = NULL` is valid and means standalone.
- `posterFileName = NULL` means use the placeholder asset.
- `playTimeHours`, `notes`, `releaseYear` may be absent.

### Poster references

- Database stores a filename, not a path.
- A referenced file may be missing (for example after a partial manual copy).
  The UI must degrade to the placeholder; the database must not crash.
- Orphan files are allowed until explicit cleanup.

## 8. Migration strategy

There is no migration mechanism today. The first schema change must introduce
one.

Rules:

1. Define `const schemaVersion = 1` (increment for each change).
2. Keep ordered migrations, e.g. a `Map<int, Future<void> Function(Database)>`
   from old version to new version, or explicit `if (oldVersion < 2)` branches.
3. Never edit the version-1 DDL to add columns for existing installs without an
   `onUpgrade` path.
4. Migrations run inside the `onUpgrade` callback, which sqflite wraps in a
   transaction (verify per platform; do not assume nested transactions).
5. Back up user data before destructive migrations when feasible.
6. Add a migration test that creates a v1 database, runs the upgrade, and
   asserts both schema and data.
7. Update this document and the ADR/decision log.

### Version history

| Version | Date | Change | Migration |
| --- | --- | --- | --- |
| 1 | before 2026-12-07 | Initial `collections` and `games` schema | None (onCreate only) |

## 9. Test strategy

Database tests must not use the user's real database. Use
`sqflite_common_ffi` with:

- a temporary directory per test, or
- an in-memory database (`inMemoryDatabasePath`) where file persistence is not
  under test.

Cases to cover:

1. Schema creation succeeds and reports version 1.
2. Both tables and both indexes exist.
3. Collection insert/read round-trip.
4. Game insert/read round-trip, including nulls.
5. Standalone game with `collectionId = null`.
6. Game attached to a collection.
7. Collection delete sets `collectionId = null` (after FK fix).
8. Invalid FK insert is rejected (after FK fix).
9. Model `fromMap`/`toMap` round-trip for all nullable fields.
10. Migration from each supported version.
11. Duplicate primary key behaviour.
12. `createdAt` round-trip preserves the instant.

## 10. Open decisions

- Timezone convention for `createdAt`.
- Whether to add `updatedAt`.
- Score range and precision.
- Allowed `status` values and whether to store codes or localized labels.
- Allowed `platform` values: free text or enumerations.
- Whether collection titles are unique.
- Whether `playTimeHours` should be `INTEGER` minutes instead of `REAL` hours to
  avoid floating-point drift.
- Case-insensitive search implementation.
- Foreign-key enforcement and cascade policy for future tables (for example
  tags).

Record decisions in `docs/decisions/` before implementing them.
