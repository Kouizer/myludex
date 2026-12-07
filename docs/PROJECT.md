# MyLudex — Project State

- **Status of this document:** verified snapshot
- **Verified on:** 2026-12-07
- **Repository state:** branch `main`, four commits; navigation shell committed
  as a preservation checkpoint
- **Verified by:** direct inspection of the working tree, `pubspec.yaml`,
  `pubspec.lock`, all Dart sources, platform folders, and baseline commands

This document describes **what exists today**. Target designs and requirements
live in `docs/architecture/` and `docs/features/`. Do not read a requirement in
those documents as proof that it is implemented.

## 1. Product summary

MyLudex is an offline-first Flutter application for managing a personal video
game library on Windows desktop and Android. The intended product scope covers
collections, individual games (including standalone games), ratings, reviews or
notes, posters, search/filtering, and local backup/restore.

The current repository is an **early foundation**: project shell, theme,
navigation skeleton, data models, and a version-1 SQLite schema. Feature
workflows are not implemented.

## 2. Verified environment

| Item | Verified value |
| --- | --- |
| Flutter | 3.50.0, stable channel |
| Dart | 3.14.0 |
| Flutter framework revision | `ab2912035e` |
| Host | Windows 11 24H2 |
| Windows toolchain | Visual Studio Community 2026 18.12.1, Windows SDK 10.0.26100.0 |
| Android toolchain | Android SDK 36.0.0, Java 25.0.4 (Android Studio JBR) |
| Git branch | `main`, tracking `origin/main` |
| Commits | `a2737c6`, `3da3a85`, `4777653`, `55e1e88` |

Only `android/` and `windows/` platform projects exist. There are no `ios/`,
`web/`, `linux/`, or `macos/` folders.

## 3. Repository inventory

### Source tree (tracked files)

```text
lib/
├── main.dart
├── core/
│   ├── constants/app_colors.dart
│   └── database/database_helper.dart
├── models/
│   ├── collection_model.dart
│   └── game_model.dart
└── screens/
    ├── all_games_screen.dart
    ├── collections_screen.dart
    ├── main_navigation_screen.dart
    └── settings_screen.dart
test/
└── widget_test.dart
assets/
└── images/placeholder_poster.png
```

### User work (committed preservation checkpoint)

The navigation shell was committed as checkpoint `55e1e88` on 2026-12-07. The
commit replaces the placeholder home page with `MainNavigationScreen`, adds its
import, and adds the four screen files. It is a preservation checkpoint, not a
claim that the navigation feature is complete. Do not revert, reformat, or
overwrite it without explicit approval.

## 4. Technology stack

### Verified direct dependencies

| Package | Declared | Resolved | Actually used today |
| --- | --- | --- | --- |
| `flutter` | SDK | SDK | Yes — UI framework |
| `flutter_localizations` | SDK | SDK | Not imported directly |
| `intl` | `any` | 0.20.3 | No |
| `cupertino_icons` | `^1.0.8` | 1.0.9 | No direct import |
| `flutter_riverpod` | `^3.5.0` | 3.5.0 | Only `ProviderScope` in `main.dart` |
| `sqflite` | `^2.4.6` | 2.4.6 | Yes — `database_helper.dart` |
| `sqflite_common_ffi` | `^2.4.7` | 2.4.7 | Yes — FFI init in `main.dart` |
| `path` | `^1.9.1` | 1.9.1 | Yes — path joining |
| `path_provider` | `^2.1.6` | 2.1.6 | Yes — application support directory |
| `image` | `^4.13.1` | 4.13.1 | No |
| `file_picker` | `^13.5.0` | 13.5.0 | No |
| `archive` | `^4.7.1` | 4.7.1 | No |
| `uuid` | `^4.6.0` | 4.6.0 | No |
| `http` | `^1.6.0` | 1.6.0 | No |
| `shared_preferences` | `^2.5.6` | 2.5.6 | No |
| `flutter_markdown_plus` | `^1.0.12` | 1.0.12 | No |
| `material_ui` | `^1.12.0` | 1.12.0 | Yes — every UI file |

Dev dependencies:

| Package | Declared | Resolved | Used today |
| --- | --- | --- | --- |
| `flutter_test` | SDK | SDK | Not imported; test file is empty |
| `flutter_lints` | `^6.0.0` | 6.0.0 | Yes, via `analysis_options.yaml` |

Notable transitive packages: `sqflite_common` 2.5.17, `sqlite3` 3.9.3,
`riverpod` 3.5.0, `state_notifier` 1.0.0.

**Important:** A declaration in `pubspec.yaml` is not an implementation.
`image`, `file_picker`, `archive`, `uuid`, `http`, `shared_preferences`,
`flutter_markdown_plus`, and `intl` currently have no call sites in `lib/` or
`test/`.

### `material_ui`

All Dart files import `package:material_ui/material_ui.dart`. The package
describes itself as "The official Flutter Material UI Library, implementing
Google's Material Design design system" and is a dependency of
`flutter_riverpod` 3.5.0. This is intentional in the current stack; do not
replace it with `package:flutter/material.dart` without an approved decision.

## 5. Implementation status

### Implemented

- Flutter application entry point with `WidgetsFlutterBinding`.
- Desktop SQLite bootstrap: `sqfliteFfiInit()` and
  `databaseFactory = databaseFactoryFfi` on Windows/Linux.
- `ProviderScope` around the app.
- Material 3 dark theme with a central `AppColors` palette and score colours.
- Responsive shell: `NavigationRail` at width >= 800, `BottomNavigationBar`
  below that; three destinations (Collections, All Games, Settings).
- Immutable `CollectionModel` and `GameModel` with `toMap`, `fromMap`, and
  `copyWith`.
- SQLite schema version 1: `collections` and `games` tables, foreign key
  declaration, indexes.
- Placeholder poster asset.

### Partially implemented

- **Persistence layer:** a single `DatabaseHelper` opens the database and
  creates the schema. There are no repositories, queries, inserts, updates,
  deletes, transactions, or migrations.
- **State management:** Riverpod is installed, but there is no feature state.
- **Scoring:** score columns and colour thresholds exist. No score editing,
  validation, aggregation, or display logic exists.
- **Navigation:** the three screens are placeholders with static text. There is
  no router, deep linking, or navigation state persistence.
- **Localization:** user-facing shell strings are Turkish literals. No
  localization setup is wired despite `flutter_localizations`/`intl`.

### Missing

- Collection CRUD and collection detail.
- Game CRUD, standalone game handling, moving games between collections.
- Score entry/editing, reviews/notes UI.
- Poster picking, validation, copy, display, replacement, orphan cleanup.
- Search, filter, and sort.
- Backup export/import/restore.
- Settings functionality.
- Error handling and logging infrastructure.
- Database migrations and foreign-key enforcement.
- Unit, widget, database, and integration tests.
- Release configuration: app name/description, icons, signing, versioning.

## 6. Database state

File: `myludex.db`, opened by `DatabaseHelper` at version 1.

- Windows/Linux path: `getApplicationSupportDirectory()` + `myludex.db`.
- Android path: `getDatabasesPath()` + `myludex.db`.

Schema (see `docs/architecture/database-schema.md` for the full DDL):

- `collections(id TEXT PK, title TEXT NOT NULL, posterFileName TEXT,
  userScore REAL NOT NULL, description TEXT, createdAt TEXT NOT NULL)`.
- `games(id TEXT PK, collectionId TEXT NULL, title TEXT NOT NULL,
  posterFileName TEXT, userScore REAL NOT NULL, platform TEXT NOT NULL,
  status TEXT NOT NULL, playTimeHours REAL, notes TEXT, releaseYear INTEGER,
  createdAt TEXT NOT NULL)`.
- `games.collectionId` references `collections.id` with `ON DELETE SET NULL`.
- Indexes: `idx_games_collectionId`, `idx_games_title`.

Known database gaps:

1. No `onConfigure`/`PRAGMA foreign_keys = ON`. SQLite foreign-key enforcement
   is off by default per connection, so the declared `ON DELETE SET NULL` may
   not take effect. This is unverified at runtime and must be fixed with a test.
2. No `onUpgrade` or migration mechanism.
3. `DatabaseHelper.close()` closes the database but does not reset the cached
   `_database`, so later access returns a closed handle.
4. No `CHECK` constraints on score range or non-empty titles.
5. No timestamps for updates (`updatedAt`), no soft deletion, no schema
   metadata table.
6. `status` and `platform` are free-form text; there are no enums or lookup
   tables.
7. `copyWith` cannot set nullable fields (`collectionId`, `posterFileName`,
   `notes`, `releaseYear`, `playTimeHours`) back to `null`.

## 7. UI state

- `main.dart` builds `MaterialApp` with a dark Material 3 theme and
  `MainNavigationScreen` as home.
- `MainNavigationScreen` is a `StatefulWidget` with local `_selectedIndex`.
- Desktop uses `NavigationRail`; mobile uses `BottomNavigationBar`. The 800 px
  breakpoint is hardcoded.
- `CollectionsScreen`, `AllGamesScreen`, and `SettingsScreen` are stateless
  placeholders.
- No lists, forms, dialogs, empty states, error states, or loading states.
- No routing package and no named routes.

## 8. Testing and build state

Verified baseline on 2026-12-07:

| Command | Result | Notes |
| --- | --- | --- |
| `dart format --output=none --set-exit-if-changed .` | **Failed (exit 1)** | Reported 10 files would change. No files were rewritten. |
| `flutter analyze` | **Passed** | "No issues found!" |
| `flutter test` | **Failed (exit 1)** | "No tests ran. No tests were found." |
| `flutter build windows` | **Passed** | Release build completed in 62.9s (infrastructure verification). |
| `flutter build apk --debug` | **Failed / blocked** | Missing NDK `28.2.13676358`; environment issue, not a source error. See `docs/quality/quality-gates.md`. |

`test/widget_test.dart` contains an empty `main()` and no imports. This is not a
passing test suite; the test gate is effectively absent.

`analysis_options.yaml` includes `package:flutter_lints/flutter.yaml` and
excludes `build/**`, `android/**`, and `windows/**`.

## 9. Architecture assessment

### Strengths

- Small, readable codebase with clear intent.
- Offline-first direction is explicit in the data layer choice.
- Nullable `collectionId` correctly models standalone games.
- `ON DELETE SET NULL` is the right intent for collection deletion.
- Indexes already anticipate title and collection lookups.
- Responsive shell shows awareness of both desktop and mobile layouts.
- Models are separated from the database helper.

### Weaknesses

- No data-access boundary: `DatabaseHelper` combines connection management,
  schema creation, and future query responsibility.
- No feature state or repository injection; Riverpod is effectively unused.
- No tests protect the schema or model serialization.
- Formatting is not enforced and the test gate fails.
- Declared dependencies suggest capabilities that do not exist.
- No migration path; the first schema change will be risky.
- Foreign-key intent is not enforced.
- Singleton database lifecycle is fragile (close does not reset state).
- No error/logging strategy.
- Default app metadata and package description remain in place.
- Turkish UI strings are hardcoded; localization decision is unrecorded.

### Technical debt register

| ID | Debt | Severity | Owner milestone |
| --- | --- | --- | --- |
| TD-01 | `dart format` gate fails on all existing Dart files | Medium | M0 |
| TD-02 | `flutter test` fails because no tests exist | High | M0 |
| TD-03 | Foreign keys declared but not explicitly enabled | High | M1 |
| TD-04 | No migration mechanism (`onUpgrade`) | High | M1 |
| TD-05 | No repository/DAO layer; UI has no data path | High | M1 |
| TD-06 | Riverpod installed but no providers | High | M1 |
| TD-07 | `DatabaseHelper.close()` leaves a closed cached handle | Medium | M1 |
| TD-08 | `copyWith` cannot clear nullable fields | Medium | M1 |
| TD-09 | Unused declared dependencies (`archive`, `file_picker`, `image`, `uuid`, `http`, `shared_preferences`, `flutter_markdown_plus`) | Low | Re-evaluate per feature |
| TD-10 | Default app metadata, README, description, labels | Low | M9 |
| TD-11 | Hardcoded Turkish strings; no localization decision | Medium | M5 |
| TD-12 | No error/logging infrastructure | Medium | M1/M5 |
| TD-13 | No poster storage lifecycle | High | M4 |
| TD-14 | No backup/restore implementation or integrity tests | High | M7 |
| TD-15 | Release signing uses debug config | High | M9 |
| TD-16 | Hardcoded 800 px desktop breakpoint | Low | M5 |
| TD-17 | No update timestamp / schema metadata | Low | M1 |
| TD-18 | `README.md` is still the Flutter template | Low | M0/M9 |

## 10. Risks and uncertainties

- **Unverified runtime database behaviour.** No app run or database test has
  confirmed the file path, schema creation, or foreign-key behaviour on either
  platform.
- **Unknown product decisions.** Score scale, allowed statuses/platforms,
  collection deletion semantics, backup format, and localization policy are not
  recorded as decisions.
- **Platform build verification is environment-dependent.** Windows and Android
  builds are attempted during infrastructure verification, but results can
  change with SDK/toolchain updates.
- **User work in progress.** The uncommitted navigation shell must be preserved;
  future refactors need to account for it rather than resetting it.
- **Dependency drift.** `pubspec.lock` pins working versions; do not run
  `flutter pub upgrade` as part of unrelated work.

## 11. Documentation map

| Concern | Document |
| --- | --- |
| Architecture overview | `docs/architecture/overview.md` |
| Review findings and debt | `docs/architecture/architecture-review.md` |
| Target folder layout | `docs/architecture/folder-structure.md` |
| Runtime data flow | `docs/architecture/data-flow.md` |
| Schema and migrations | `docs/architecture/database-schema.md` |
| Backup/restore design | `docs/architecture/backup-system.md` |
| Windows/Android differences | `docs/architecture/cross-platform-compatibility.md` |
| Architecture decisions | `docs/decisions/README.md`, ADR-001 |
| Feature requirements | `docs/features/` |
| Setup, build, test, debug | `docs/development/` |
| Quality gates and release | `docs/quality/` |
| Roadmap, todo, lessons | `tasks/` |
| Agent rules | `AGENTS.md`, `lib/AGENTS.md`, `test/AGENTS.md` |

## 12. Immediate next step

The engineering infrastructure is in place and the M0 scope is recorded in
`tasks/active/M0-001-m0-scope/`. Application work has not started. After user
approval, M0 begins with M0-002 (formatting), then M0-003/M0-004 (model, widget,
and database tests), M0-005 (platform builds), and M0-006 (green baseline).
