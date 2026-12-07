# Feature: Search, Filter and Sort

- **Status:** Not implemented (two indexes exist)
- **Target milestone:** M6
- **Related:** `games.md`, `collections.md`, `scoring-system.md`,
  `../architecture/database-schema.md`

## 1. Summary

The user can find games quickly in a local library using text search, filters,
and sorting. All queries run against the local SQLite database and must work
offline.

The library is personal-scale, but the implementation must avoid full-table
scans where practical and must keep the UI responsive while typing.

## 2. Verified current state

- `idx_games_collectionId` and `idx_games_title` exist.
- `AllGamesScreen` is a placeholder; there is no search field or list.
- No repository query methods exist.
- No debounce, filter state, or sort state exists.
- No test data or performance measurement exists.

## 3. Functional requirements

| ID | Requirement |
| --- | --- |
| FR-SRC-01 | The user can search games by title. |
| FR-SRC-02 | Search is case-insensitive for Latin/Turkish text as appropriate. |
| FR-SRC-03 | The user can filter by collection, including standalone. |
| FR-SRC-04 | The user can filter by status. |
| FR-SRC-05 | The user can filter by platform. |
| FR-SRC-06 | The user can filter by score range. |
| FR-SRC-07 | The user can sort by title, score, release year, and creation date. |
| FR-SRC-08 | Sort direction (ascending/descending) is selectable. |
| FR-SRC-09 | Active filters are visible and individually clearable. |
| FR-SRC-10 | A "clear all" action resets search and filters. |
| FR-SRC-11 | Empty results show a distinct no-results state. |
| FR-SRC-12 | Search/filter state survives navigation within the session. |
| FR-SRC-13 | Queries are parameterized and safe. |
| FR-SRC-14 | Typing does not issue a query on every keystroke. |
| FR-SRC-15 | Results are stable and deterministically ordered. |

## 4. Search behaviour

### Fields

- v1: game title.
- Optional: notes, platform, collection title. Adding fields changes query
  complexity and indexes; decide explicitly.

### Matching

- Trim input.
- Empty/whitespace query means "no text filter".
- Case-insensitive matching. SQLite's default `LIKE` is case-insensitive for
  ASCII only; Turkish characters need care. Options:
  - normalize a lowercase search column,
  - use `COLLATE NOCASE` (ASCII-only limits),
  - use FTS5 if full-text search is required.
- Substring search (`%term%`) is user-friendly but cannot use a normal B-tree
  index. For personal-scale libraries this may be acceptable; measure before
  optimizing.
- Do not build SQL by string interpolation. Use `?` parameters.

### Debounce

- Debounce text input (suggested 250–300 ms).
- Cancel or ignore stale results when a newer query is in flight.
- Show a subtle loading indicator without clearing the current results
  immediately.

## 5. Filters

| Filter | Values | Notes |
| --- | --- | --- |
| Collection | All, each collection, Standalone | Standalone maps to `collectionId IS NULL` |
| Status | All, defined statuses | Depends on the status decision |
| Platform | All, defined platforms | Depends on the platform decision |
| Score | Min/max or buckets | Buckets should match colour thresholds only if intentional |
| Release year | Range or exact year | Optional |

Rules:

- Filters compose with AND.
- A filter with no selection means "all".
- Unknown/stale filter values (for example a deleted collection) must not crash;
  treat as "all" or clear with a message.
- Filter counts (optional) must be computed consistently with the active query.

## 6. Sorting

| Sort | Default direction | Tie-breaker |
| --- | --- | --- |
| Title | Ascending | `id` |
| Score | Descending | Title, then `id` |
| Release year | Descending | Title, then `id` |
| Created date | Descending (newest first) | `id` |

- Always add a deterministic tie-breaker so pagination/refresh does not reorder
  equal values unpredictably.
- Use `ORDER BY` in SQL, not in-memory sorting, unless the result set is small
  and already loaded.
- Null release years sort last (define this explicitly).

## 7. UI expectations

- A search field with a clear button.
- Filter chips or a filter sheet, usable on mobile and desktop.
- Sort menu.
- Result count (optional but helpful).
- Empty library vs no-results are different states.
- Active filter summary.
- No layout jank while typing.
- Keyboard support on desktop (Enter to search, Escape to clear).
- Touch-friendly targets on Android.

## 8. Data access design

Repository method shape (illustrative):

```dart
Future<List<GameModel>> searchGames({
  String? query,
  String? collectionId,
  bool standaloneOnly = false,
  Set<String> statuses = const {},
  Set<String> platforms = const {},
  double? minScore,
  double? maxScore,
  int? releaseYear,
  GameSort sort = GameSort.title,
  bool descending = false,
});
```

- The repository builds parameterized SQL.
- The provider holds query/filter/sort state and maps results to `AsyncValue`.
- The UI never constructs SQL.
- Keep the query object immutable and equatable enough for provider caching.

## 9. Performance

- Personal libraries are expected to be small, but do not assume it.
- Use `EXPLAIN QUERY PLAN` on realistic data before adding indexes.
- `%term%` search will scan; if it becomes slow, consider FTS5 or a normalized
  search column with a prefix index.
- Add indexes for filter columns only when measurements justify them.
- Avoid loading all rows into memory to filter in Dart when SQL can do it.
- Consider pagination if a library exceeds a few thousand games.

## 10. Edge cases

- Empty query with no filters (show all).
- Whitespace-only query.
- Turkish characters (`ı`, `İ`, `ş`, `ğ`, `ü`, `ö`, `ç`) and case folding.
- Query with `%`, `_`, or `'` characters (escape/parameterize correctly).
- No results.
- Deleted collection still selected as a filter.
- Score range with min > max.
- Null release years.
- Equal scores/titles (stable order).
- Rapid typing (stale response arrives late).
- Very long query strings.
- Changing filters while a query is in flight.
- Switching between "All", a collection, and "Standalone".

## 11. Acceptance criteria

- [ ] Searching by title returns matching games.
- [ ] Search is case-insensitive for the supported character set.
- [ ] Empty query shows the unfiltered list.
- [ ] Collection, standalone, status, platform, and score filters work and
      compose.
- [ ] Sort options produce deterministic order with tie-breakers.
- [ ] Clearing filters restores the full list.
- [ ] No-results and empty-library states are distinct.
- [ ] Typing is debounced and stale results are ignored.
- [ ] SQL uses parameters; a query containing `'` does not break.
- [ ] Turkish characters behave as specified (test).
- [ ] Active filter state is visible and clearable.
- [ ] Tests cover query building, filters, sorting, nulls, and edge input.
- [ ] Windows and Android builds pass; the UI is usable on both.

## 12. Out of scope

- Full-text search across reviews by default (consider later).
- Fuzzy typo correction.
- Saved searches.
- Search history.
- Cross-library search.
- Server-side search.

## 13. Open questions

- Which fields are searchable in v1?
- Should Turkish case folding use a normalized search column?
- Are score filters buckets or a min/max range?
- Should filter state persist across app restarts (`shared_preferences`) or only
  the session?
- What is the default sort for "All Games" and for a collection?
- Should standalone games appear in collection-filtered results? (No.)
- Is FTS5 available and stable on the minimum Android version? (Verify before
  relying on it.)

## 14. Related documents

- `games.md` — game fields and scopes.
- `collections.md` — collection filter semantics.
- `scoring-system.md` — score ranges and thresholds.
- `../architecture/database-schema.md` — indexes and query considerations.
- `../architecture/data-flow.md` — search flow.
