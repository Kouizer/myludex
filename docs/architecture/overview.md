# Architecture Overview

- **Verified against:** working tree at 2026-12-07
- **Current maturity:** foundation / pre-M0
- **Related:** `architecture-review.md`, `folder-structure.md`, `data-flow.md`,
  `database-schema.md`, `../decisions/ADR-001-database-selection.md`

## 1. Purpose and constraints

MyLudex manages a personal video game collection entirely on the user's device.
The architecture must preserve:

- **Offline-first operation.** Reading, creating, editing and backing up the
  library must not require a network.
- **Local ownership.** Data lives in SQLite and application-owned files.
- **Cross-platform behaviour.** Windows desktop and Android share the Dart code
  but differ in database paths, file pickers, permissions and build tooling.
- **Data safety.** A failed write, import or restore must not corrupt or erase
  the existing library.
- **Pragmatism.** This is a single-user local application. Do not add
  distributed-system patterns, remote APIs, or abstractions that only forward
  calls.

## 2. Current architecture (as built)

```mermaid
flowchart TD
    A[main.dart] --> B[ProviderScope]
    B --> C[MyLudexApp]
    C --> D[MainNavigationScreen]
    D --> E[CollectionsScreen]
    D --> F[AllGamesScreen]
    D --> G[SettingsScreen]
    A --> H[DatabaseHelper singleton]
    H --> I[(SQLite myludex.db)]
    D -. local setState .-> D

    style E fill:#2c2c2c,color:#fff
    style F fill:#2c2c2c,color:#fff
    style G fill:#2c2c2c,color:#fff
```

Current reality:

- `main.dart` initializes desktop SQLite FFI, wraps the app in `ProviderScope`,
  and mounts a Material 3 dark theme.
- `MainNavigationScreen` owns navigation with local `StatefulWidget` state.
- The three feature screens are static placeholders.
- `DatabaseHelper` is a lazily initialized singleton that opens the database
  and creates the version-1 schema.
- No screen calls the database. There is no repository, provider, query, or
  write path.
- Models exist independently of the database helper.

This is a **shell plus schema**, not a working data application.

## 3. Target architecture

```mermaid
flowchart TD
    subgraph UI[Presentation]
        S[Screens / Widgets]
        P[Riverpod Notifiers / Providers]
    end

    subgraph Domain[Business rules]
        R[Repositories / Services]
        M[Models / Value rules]
    end

    subgraph Data[Data and platform]
        DS[SQLite data sources]
        FS[Poster / file storage]
        BK[Backup archive service]
        PL[Platform paths and pickers]
    end

    S -->|watch / call| P
    P -->|invoke| R
    R --> M
    R --> DS
    R --> FS
    BK --> DS
    BK --> FS
    DS --> DB[(SQLite)]
    FS --> ST[(App support directory)]
    PL --> R
```

### Layer responsibilities

| Layer | Owns | Must not own |
| --- | --- | --- |
| Presentation | Widgets, layout, user intent, loading/empty/error rendering | SQL, file copying, business rules |
| State | Riverpod providers/notifiers, async lifecycle, UI-facing state | Raw SQL, platform channel calls |
| Business/data | Repositories, validation, transactions, mapping rows to models | Widget context, UI strings |
| Platform/infrastructure | Database connection, paths, file pickers, archive I/O | Feature policy |

### Dependency direction

Presentation -> state -> repositories -> data sources -> SQLite/files.

Lower layers never import presentation. Models remain plain Dart and do not
depend on Flutter widgets, Riverpod, or `sqflite`.

### Why not a full Clean Architecture

A separate domain entity layer, use-case classes, and DTO/entity mappers would
add indirection without a second data source or a remote API. The project uses a
**feature-oriented layered architecture**: feature folders contain their own
repository and presentation code, while genuinely shared infrastructure stays
in `lib/core/`. Add a domain layer only when a real rule needs to be shared or
independently tested.

## 4. Runtime startup sequence (current)

1. `WidgetsFlutterBinding.ensureInitialized()`.
2. On Windows/Linux: `sqfliteFfiInit()` and
   `databaseFactory = databaseFactoryFfi`.
3. `runApp(ProviderScope(child: MyLudexApp()))`.
4. `MaterialApp` builds the dark theme and mounts `MainNavigationScreen`.
5. No database is opened at startup. It opens lazily on the first future access
   to `DatabaseHelper.instance.database` — which no current screen performs.

Implication: the app can launch without proving that the database path or
schema works. M1 must add a startup-safe database initialization path and a
failure state.

## 5. Target runtime flows

### Read

```text
Widget -> provider -> repository -> data source -> SQLite
       <- AsyncValue<List<Model>> <- mapped rows <-
```

### Write

```text
Widget -> notifier.save(input)
       -> validate
       -> repository transaction
       -> SQLite
       -> update provider state
       -> widget rebuilds
```

### Poster write

```text
Picker -> validate image -> copy to temp -> rename into app storage
       -> repository updates posterFileName -> SQLite commit
       -> old poster becomes an orphan candidate (explicit cleanup only)
```

### Backup

```text
Repository snapshot -> temp archive (manifest + db + posters)
                    -> verify archive -> move to user destination
```

### Restore

```text
User archive -> extract to staging -> validate manifest/schema/files
             -> transactionally replace database -> replace posters
             -> on any failure: rollback, keep previous library
```

These flows are **targets**, not implemented behaviour. See
`data-flow.md` and `backup-system.md`.

## 6. State management

- Riverpod 3 is the only state-management system.
- `ProviderScope` already wraps the app.
- Use `Notifier`/`AsyncNotifier` for feature state and `Provider` for
  dependency injection.
- Providers own async lifecycle and expose `AsyncValue` to the UI.
- Repositories are injected, not constructed in widgets.
- Local ephemeral UI state (for example a selected tab or a text field) may stay
  in `StatefulWidget` until it needs to survive rebuilds or be shared.
- The current `_selectedIndex` is acceptable local state; do not move it to
  Riverpod solely for consistency.

## 7. Platform boundary

| Concern | Windows | Android | Rule |
| --- | --- | --- | --- |
| SQLite backend | `sqflite_common_ffi` | `sqflite` platform implementation | Initialize FFI only on desktop. |
| Database directory | `getApplicationSupportDirectory()` | `getDatabasesPath()` | Resolve at runtime; never hardcode. |
| File picker | `file_picker` desktop implementation | Android document picker | Request the minimum permission. |
| Poster storage | App support directory | App support/documents directory | Persistent, app-owned, not cache. |
| Build | CMake/Visual Studio | Gradle/Android SDK | Validate both after platform changes. |

Details: `cross-platform-compatibility.md`.

## 8. Architectural invariants

1. No SQL in widgets, screens, or providers.
2. No raw row maps in the UI.
3. Collection score and game scores are independent.
4. `collectionId` may be null; standalone games are valid.
5. Poster bytes live in persistent app storage; the database stores references.
6. Schema changes require a version bump and migration.
7. Restore is staged and reversible.
8. Offline is the default; any network feature is additive and optional.
9. One state-management system.
10. New dependencies require justification.

## 9. Known architectural gaps

See `architecture-review.md` for evidence and severity. The critical gaps are:

- No repository/data-source layer.
- No Riverpod feature state.
- No migrations or foreign-key enforcement.
- No tests.
- No poster or backup implementation.
- No error/logging boundary.

## 10. Documentation maintenance

Update this document when:

- A new layer or feature folder becomes real.
- The startup sequence changes.
- A platform boundary changes.
- An ADR changes a core architectural rule.

Do not describe planned components as if they exist. Label status explicitly.
