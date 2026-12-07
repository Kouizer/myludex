# Feature: Games

- **Status:** Not implemented (schema and model fields exist; no UI or repository)
- **Target milestones:** M3 (core), M5 (visual), M6 (search/filter)
- **Related:** `collections.md`, `scoring-system.md`, `poster-management.md`,
  `../architecture/database-schema.md`, `../architecture/data-flow.md`

## 1. Summary

A game is an individual entry in the library. It may belong to one collection
or be **standalone** (`collectionId = NULL`). A game stores its title, poster,
independent score, platform, status, optional play time, optional notes,
optional release year, and creation timestamp.

Standalone games are a first-class product requirement. They are not a special
case to be hidden or discouraged.

## 2. Verified current state

- `games` table exists with all fields listed above.
- `GameModel` exists with `toMap`, `fromMap`, `copyWith`.
- `AllGamesScreen` is a placeholder that renders static text.
- No game repository, provider, list, form, or detail screen exists.
- `copyWith` cannot clear `collectionId`, `posterFileName`, `playTimeHours`,
  `notes`, or `releaseYear`.
- `platform` and `status` are `TEXT NOT NULL` with no allowed values.
- No average score logic exists.

## 3. Functional requirements

| ID | Requirement |
| --- | --- |
| FR-GAM-01 | The user can create a game with a title. |
| FR-GAM-02 | The user can create a standalone game without a collection. |
| FR-GAM-03 | The user can create a game inside a collection. |
| FR-GAM-04 | The user can edit all game metadata. |
| FR-GAM-05 | The user can assign an independent game score. |
| FR-GAM-06 | The user can record platform and status. |
| FR-GAM-07 | The user can optionally record play time, notes, and release year. |
| FR-GAM-08 | The user can attach/replace/remove a game poster. |
| FR-GAM-09 | The user can view all games across collections. |
| FR-GAM-10 | The user can view games scoped to a collection. |
| FR-GAM-11 | The user can view standalone games as their own scope. |
| FR-GAM-12 | The user can move a game into or out of a collection. |
| FR-GAM-13 | The user can delete a game with confirmation. |
| FR-GAM-14 | Lists refresh after create/edit/delete without restart. |

## 4. Business rules

1. **Title is required.** Trim whitespace; reject empty/whitespace-only.
2. **`collectionId` is nullable.** `null` means standalone. An empty string is
   not a valid substitute for `null`.
3. **One collection per game.** No many-to-many relationship in v1.
4. **Moving a game** updates `collectionId` and must not duplicate the game.
5. **A game's score is independent** from its collection's score and from other
   games. Do not derive or overwrite it.
6. **Platform is required today** (`TEXT NOT NULL`). The allowed values are an
   open decision: free text or a fixed list. If a fixed list is chosen, store
   stable codes and render labels separately.
7. **Status is required today.** Common values might be Backlog, Playing,
   Completed, Dropped, On Hold. Confirm and define stable codes before adding
   validation or a `CHECK` constraint.
8. **Play time** is optional and, if present, must be >= 0. Unit is hours
   (`REAL`). Consider integer minutes later to avoid floating-point drift.
9. **Release year** is optional and, if present, must be a plausible year.
10. **Notes** are optional free text, with a reasonable length bound.
11. **IDs are UUID v4 strings**, opaque and immutable.
12. **`createdAt` is immutable** and stored as ISO-8601 text.
13. **Deleting a game** removes only that game. Its poster becomes an orphan
    candidate; do not delete it inline unless cleanup policy says so.
14. **Deleting a collection does not delete games**; it detaches them.

## 5. Data model touchpoints

```text
games
  id             TEXT PK
  collectionId   TEXT NULL  -> collections.id ON DELETE SET NULL
  title          TEXT NOT NULL
  posterFileName TEXT NULL
  userScore      REAL NOT NULL
  platform       TEXT NOT NULL
  status         TEXT NOT NULL
  playTimeHours  REAL NULL
  notes          TEXT NULL
  releaseYear    INTEGER NULL
  createdAt      TEXT NOT NULL
```

Repository operations (planned):

```text
getAll({sort, filters})
getById(id)
getByCollection(collectionId)
getStandalone()
create(game)
update(game)
delete(id)
moveToCollection(id, collectionId?)   // explicit null support
updatePoster(id, fileName?)
```

## 6. Edge cases

- Standalone game creation from the global "All Games" screen.
- Moving a game from a collection to standalone.
- Moving a game between two collections.
- Deleting the last game in a collection.
- Deleting a collection with many games.
- Empty/whitespace title.
- Score boundary values (0.0, 5.0, 8.0, 10.0).
- Zero play time vs "not recorded" (`0.0` vs `null`).
- Release year in the future or before the first commercial video game.
- Very long notes.
- Missing or corrupt poster.
- A stale list after editing from a detail screen.
- Duplicate titles (allowed unless decided otherwise).
- App killed during create/update/move/delete.
- Database transaction failure during a move.

## 7. UI expectations

- A unified list with a clear indication of collection membership or standalone
  status.
- A collection-scoped list in collection detail.
- A standalone scope or filter.
- Create/edit form:
  - title (required),
  - collection picker with a "None / Standalone" option,
  - score input,
  - platform and status selectors,
  - optional play time, release year, notes,
  - poster picker.
- Delete confirmation.
- Empty, loading, and error states.
- Score badge using the shared colour helper.
- Desktop and mobile layouts; forms must scroll and handle the keyboard.

## 8. Acceptance criteria

- [ ] A standalone game can be created and survives restart.
- [ ] A game can be created inside a collection and appears in both scopes.
- [ ] A game can be moved out of a collection and remains in the library.
- [ ] A game can be moved between collections without duplication.
- [ ] Title validation rejects empty values.
- [ ] All optional fields round-trip through the database, including `null`.
- [ ] `copyWith`/update APIs can clear nullable fields.
- [ ] Deleting a game removes only that game.
- [ ] Deleting a collection keeps its games as standalone (database test).
- [ ] The all-games list refreshes after create/edit/delete.
- [ ] Score colour thresholds render correctly at boundaries.
- [ ] Missing poster falls back without an exception.
- [ ] Tests cover CRUD, move, detach, validation, and null round-trips.
- [ ] Windows and Android builds pass after the feature lands.

## 9. Out of scope

- Multiple collections per game.
- DLC/expansion hierarchies.
- Automatic metadata lookup from the internet.
- Achievements, play sessions, or timers.
- Multi-user ownership.
- Import from other trackers (backup restore is separate).

## 10. Open questions

- Fixed platform list or free text?
- Fixed status list or free text? What are the canonical values?
- Is a score required for every game, or can a game be unrated?
- Should play time be stored in minutes instead of fractional hours?
- Should release year be a full release date?
- Are duplicate game titles allowed?
- Should "All Games" include standalone games by default? (Assumed yes.)
- What is the default sort order?

## 11. Related documents

- `collections.md` — collection lifecycle and detach semantics.
- `scoring-system.md` — score scale, independence, colours.
- `poster-management.md` — image storage.
- `search-and-filter.md` — list queries and sorting.
- `../architecture/data-flow.md` — target flows.
