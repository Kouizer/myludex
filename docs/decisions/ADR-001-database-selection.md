# ADR-001: SQLite with sqflite and sqflite_common_ffi

- **Status:** Accepted
- **Date:** 2026-12-07 (retrospective; the choice predates this ADR)
- **Deciders:** MyLudex engineering
- **Related:** `../architecture/database-schema.md`,
  `../architecture/cross-platform-compatibility.md`

## Context

MyLudex stores a personal game library: collections, games, scores, notes,
poster references, and related metadata. The application is offline-first and
targets Windows desktop and Android. The data is relational in nature:

- A collection has zero or more games.
- A game may belong to zero or one collection.
- Games and collections have independent scores.
- Future search/filtering will query across fields and relations.
- Backup/restore needs a consistent, portable snapshot.

The repository already depends on `sqflite` 2.4.6 and
`sqflite_common_ffi` 2.4.7, and the version-1 schema is implemented with raw
SQL. This ADR records and evaluates that existing decision rather than
pretending it is new.

Constraints at the time of the decision:

- No server or remote database.
- No requirement for real-time sync or multi-user access.
- A small team/single developer; minimizing code generation and tooling helps.
- Windows support is mandatory, and Android must share the same data model.
- The data volume is expected to be personal-scale (hundreds to low thousands
  of games), not massive.

## Decision

Use **SQLite** as the local database, accessed through:

- `sqflite` on Android (platform SQLite implementation).
- `sqflite_common_ffi` on Windows (FFI-backed SQLite), initialized in
  `main.dart` before the app starts.

Schema changes are managed with SQLite's `user_version`/`version` mechanism
(via `openDatabase(version: ...)` and `onUpgrade`). SQL is written explicitly in
repository/data-source classes. The database stores poster **filenames**, while
image bytes live in application-owned file storage.

## Alternatives considered

| Alternative | Why not chosen |
| --- | --- |
| **Drift** (SQLite + code generation) | Strong type safety and migrations, but adds build_runner/codegen and a steeper toolchain. The project is small and values direct, inspectable SQL. Could be revisited if schema complexity grows substantially. |
| **Isar** | Fast NoSQL object store, but weaker relational querying, its own query language, and less direct support for the relational collection/game model and SQL-based reporting. |
| **Hive** | Simple key-value store; poor fit for relational queries, filtering, joins, and ad-hoc maintenance. |
| **Realm** | Powerful object database, but heavier dependency, licensing/operational considerations, and overkill for a local single-user library. |
| **JSON files** | Trivial to start, but no transactions, indexes, partial updates, or integrity guarantees. Backup/restore and concurrent writes become fragile. |
| **Remote database (Firebase/Supabase)** | Violates offline-first as the primary contract and adds accounts, network, privacy, and operational complexity. |

## Consequences

### Positive

- Mature, well-understood storage engine with ACID transactions.
- Relational model maps naturally to collections and games.
- SQL indexes support title search, collection filtering, and sorting.
- No code generation; schema and queries are readable in the repository.
- Same schema on Windows and Android.
- The database file is a single portable artifact for backup.
- Existing dependencies and models already align with this choice.
- `sqflite_common_ffi` enables fast database tests on the host machine.

### Negative

- SQL and row mapping are written by hand; typos are caught at runtime unless
  tested.
- Migrations must be designed and tested manually.
- Foreign-key enforcement is off by default and must be enabled per connection;
  the current code does not do this yet.
- No compile-time query validation.
- Platform SQLite versions can differ, so advanced SQL features need care.
- The singleton helper currently mixes concerns and must be split from
  repositories.

### Neutral / follow-ups

- Keep `sqflite_common_ffi` initialization desktop-only.
- Add `PRAGMA foreign_keys = ON` and verify `ON DELETE SET NULL`.
- Introduce `onUpgrade` before the first schema change (M1).
- Add database tests using temporary directories/in-memory databases.
- Revisit this ADR only if relational complexity, migration burden, or query
  needs grow beyond what hand-written SQL can maintain safely.

## Compliance

All persistence code must follow this decision:

- No second database library.
- No direct SQL in widgets or providers.
- Poster bytes are not stored as BLOBs in SQLite; use file storage.
- Backup uses a consistent SQLite snapshot, not a raw copy of an open file.
- Schema changes require a migration and an update to
  `docs/architecture/database-schema.md`.

## References

- `lib/core/database/database_helper.dart`
- `lib/main.dart`
- `pubspec.yaml` / `pubspec.lock`
- `docs/architecture/architecture-review.md` (F-03, F-04, F-05)
