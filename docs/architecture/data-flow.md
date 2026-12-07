# Data Flow

- **Status:** current flow verified; target flows are design requirements
- **Related:** `overview.md`, `database-schema.md`, `backup-system.md`,
  `../features/`

## 1. Current flow (as built)

```text
User launches app
  -> main() initializes FFI on desktop
  -> ProviderScope
  -> MyLudexApp
  -> MainNavigationScreen (local _selectedIndex)
  -> placeholder screens (static text)
```

There is no data flow between the UI and SQLite. `DatabaseHelper` is never
called. No provider reads or writes state.

This means the app currently exercises only widget construction and theming.

## 2. Target dependency path

```text
Widget
  -> Riverpod provider / notifier
    -> Repository
      -> SQLite data source
        -> DatabaseHelper (connection)
```

Rules:

- Widgets watch state and call notifier methods. They never run SQL.
- Notifiers coordinate validation and UI state. They do not open files or
  databases directly.
- Repositories own queries, transactions, and row/model mapping.
- `DatabaseHelper` owns connection, configuration, versioning, and migrations.

## 3. Collection read flow

```mermaid
sequenceDiagram
    participant W as CollectionListScreen
    participant P as CollectionListNotifier
    participant R as CollectionRepository
    participant D as DatabaseHelper
    participant S as SQLite

    W->>P: watch collectionsProvider
    P->>P: state = AsyncLoading
    P->>R: getAll()
    R->>D: database
    D->>S: SELECT ... FROM collections ORDER BY title
    S-->>R: rows
    R-->>P: List<CollectionModel>
    P-->>W: AsyncData(collections)
```

Expected UI states:

- **Loading:** progress indicator or skeleton.
- **Empty:** explanatory empty state with a create action.
- **Error:** message plus retry.
- **Data:** list/grid of collections.

## 4. Collection write flow

```text
User submits form
  -> notifier.validate(input)
  -> repository.insert/update(model)
  -> transaction (if related writes)
  -> invalidate/refresh list provider
  -> form closes only after success
  -> error shown in form on failure
```

Validation belongs in one place (notifier or a pure validator) and must also be
enforced at the repository/database boundary where practical.

### Collection deletion

Required semantics:

1. Delete the collection row.
2. Games in that collection must remain and become standalone
   (`collectionId = NULL`).
3. Collection poster becomes an orphan candidate; do not delete it inline
   without an approved cleanup policy.
4. The operation is transactional.

This depends on foreign-key enforcement, which is currently not configured. See
`architecture-review.md` F-03.

## 5. Game read flow

Games can be read in three scopes:

| Scope | Query intent |
| --- | --- |
| All games | No collection filter, ordered by title or created date |
| Collection detail | `WHERE collectionId = ?` |
| Standalone | `WHERE collectionId IS NULL` |

The same `GameModel` is used in all scopes. A standalone game is not a separate
entity type.

## 6. Game write flow

```text
Create:
  validate title/score/platform/status
  -> repository.insert(game)
  -> refresh affected list(s)

Update:
  load current model
  -> apply explicit changes (including clearing nullable fields)
  -> repository.update(game)
  -> refresh

Delete:
  confirm in UI
  -> repository.delete(id)
  -> refresh
```

Nullable transitions that must work:

- `collectionId: <id> -> null` (detach from collection).
- `collectionId: null -> <id>` (attach to collection).
- `posterFileName: <name> -> null` (remove poster).
- `playTimeHours`, `notes`, `releaseYear: value -> null`.

Current `copyWith` cannot perform these transitions. They need explicit APIs.

## 7. Scoring flow

- Scores are edited through a dedicated input (slider, numeric field, or both).
- Domain range is 0.0–10.0, one decimal place (inferred from the existing
  colour thresholds; confirm in the scoring spec).
- Stored as `REAL`.
- `AppColors.getScoreColor` is a presentation helper only; it does not define
  business validity.
- Game scores and collection scores are stored independently.
- No automatic average is computed or written. If an average is ever displayed,
  it is a derived read-only value and must never overwrite the collection score.

## 8. Poster flow

### Add/replace

```text
File picker
  -> validate extension, decodability, and size
  -> copy bytes to <appSupport>/posters/<uuid>.<ext>.tmp
  -> rename to <uuid>.<ext>
  -> repository.updatePoster(ownerId, fileName)
  -> if DB update fails: delete new file, keep old reference
  -> old file becomes orphan candidate
```

### Display

```text
posterFileName == null -> bundled placeholder asset
file exists            -> Image.file
file missing/corrupt   -> placeholder + non-fatal diagnostic
```

### Remove

```text
repository.clearPoster(ownerId)
  -> posterFileName = null
  -> file becomes orphan candidate
```

### Cleanup

Orphan cleanup is an explicit maintenance operation that:

1. Lists files under the poster directory.
2. Collects all referenced filenames from both tables.
3. Deletes only unreferenced files older than a safety window.
4. Reports what was deleted; never runs implicitly on startup.

## 9. Search and filter flow

Target:

```text
Search field changes
  -> debounce (e.g. 250-300 ms)
  -> update query state
  -> repository.search(query, filters, sort)
  -> AsyncValue<List<GameModel>>
```

Rules:

- Search is local SQL; no network.
- Empty query returns the normal list.
- Filters compose (collection, status, platform, score range).
- Sort is explicit and stable; default is defined.
- Query input is parameterized; never concatenated into SQL.
- Search must not block the UI thread for large libraries; keep queries indexed
  and paginate/virtualize if needed.

## 10. Backup/restore flow

See `backup-system.md` for the full contract. Summary:

```text
Export:
  repository snapshot -> temp DB copy -> manifest + posters -> zip
  -> verify -> move to destination

Restore:
  archive -> staging extraction -> validate manifest/schema/references
  -> staged DB replace -> staged poster replace -> verify
  -> on failure: rollback, preserve current library
```

## 11. Error and loading propagation

- Repository throws typed exceptions; notifier converts them to state.
- `AsyncValue` exposes loading/error/data to the UI.
- Mutations should expose an operation state so buttons can disable and errors
  can be shown without losing form input.
- A failed refresh must not erase the last successful data silently; consider
  `AsyncValue` with previous data or a dedicated error banner.
- Restore failures must be reported with the specific stage that failed
  (extract, validate, database, posters).

## 12. State ownership

| State | Owner | Lifetime |
| --- | --- | --- |
| Selected navigation tab | Shell local state (for now) | App session |
| Collections list | `AsyncNotifier` | While screen is alive / cached |
| Game list and filters | `AsyncNotifier` | Per list scope |
| Form draft | Form widget or notifier | Until submit/cancel |
| Database handle | `DatabaseHelper` / provider | App lifetime |
| Poster files | Filesystem | Until explicit cleanup |
| Backup operation | Dedicated notifier | Until completion |

## 13. Future considerations

- Pagination or virtualized lists only if real libraries are large enough to
  need them.
- A `updatedAt` field and optimistic concurrency are not required for a
  single-user local app unless a concrete sync feature appears.
- Do not introduce a network cache; there is no remote source of truth.
