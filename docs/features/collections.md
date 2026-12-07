# Feature: Collections

- **Status:** Not implemented (schema and model fields exist; no UI or repository)
- **Target milestones:** M2 (core), M5 (visual), M6 (search/filter)
- **Related:** `../architecture/data-flow.md`,
  `../architecture/database-schema.md`, `games.md`, `scoring-system.md`,
  `poster-management.md`

## 1. Summary

A collection is a user-curated group of games, for example "Zelda", "Soulslike
marathon", or "Backlog 2026". A collection has its own title, optional
description, optional poster, independent score, and creation timestamp. It
contains zero or more games.

Collections are a first-class entity, not a tag or a computed view.

## 2. Verified current state

- `collections` table exists with `id`, `title`, `posterFileName`, `userScore`,
  `description`, `createdAt`.
- `CollectionModel` exists with `toMap`, `fromMap`, `copyWith`.
- `CollectionsScreen` is a placeholder that renders static text.
- No repository, provider, list, form, detail screen, or delete flow exists.
- `copyWith` cannot clear `posterFileName` or `description` to `null`.
- No collection score is derived from games anywhere.

## 3. Functional requirements

| ID | Requirement |
| --- | --- |
| FR-COL-01 | The user can create a collection with a title. |
| FR-COL-02 | The user can optionally add a description. |
| FR-COL-03 | The user can optionally attach a poster. |
| FR-COL-04 | The user can assign a collection score independent of its games. |
| FR-COL-05 | The user can view a list/grid of all collections. |
| FR-COL-06 | The user can open a collection and see its games. |
| FR-COL-07 | The user can edit title, description, poster, and score. |
| FR-COL-08 | The user can delete a collection with explicit confirmation. |
| FR-COL-09 | Deleting a collection must not delete its games. |
| FR-COL-10 | The user can create a game directly inside a collection. |
| FR-COL-11 | The user can move a game into or out of a collection. |
| FR-COL-12 | The collection list shows a useful empty state. |
| FR-COL-13 | The collection list reflects changes without a manual app restart. |

## 4. Business rules

1. **Title is required.** Trim whitespace; reject an empty or
   whitespace-only title.
2. **Title length.** Use a reasonable bound (for example 1–120 characters).
   Confirm the final limit before enforcing it in SQL.
3. **Score is required.** The current schema has `userScore REAL NOT NULL`.
   Until a migration changes this, every collection needs a score. Confirm
   whether "unrated" is a valid state.
4. **Score is independent.** Never compute, overwrite, or synchronize a
   collection score from game scores. An average may be *displayed* as a
   separate derived value in a future feature, but it is not the stored score.
5. **Score range.** 0.0–10.0, one decimal place (working assumption; see
   `scoring-system.md`).
6. **Deletion is non-destructive to games.** Games become standalone
   (`collectionId = NULL`). This requires foreign-key enforcement.
7. **Poster is optional.** A missing poster falls back to the placeholder.
8. **IDs are stable and opaque.** Generate UUID v4 strings; never reuse IDs.
9. **Creation time is immutable.** `createdAt` is set once. There is no
   `updatedAt` today.
10. **No duplicate-title restriction today.** Decide whether duplicate names
    are allowed; if not, add validation and a migration.

## 5. Data model touchpoints

```text
collections
  id             TEXT PK
  title          TEXT NOT NULL
  posterFileName TEXT NULL
  userScore      REAL NOT NULL
  description    TEXT NULL
  createdAt      TEXT NOT NULL
```

Relationships:

- One collection -> many games (`games.collectionId`).
- Collection deletion -> `games.collectionId = NULL`.

Repository operations (planned):

```text
getAll()
getById(id)
create(collection)
update(collection)
delete(id)                 // transaction; games detach
watch?                     // optional, not required for v1
countGames(collectionId)
```

Do not put these queries in a widget or provider.

## 6. Edge cases

- Empty title or whitespace only.
- Very long title or description.
- Duplicate collection names.
- Deleting a collection that contains games.
- Deleting a collection with no games.
- Deleting a collection whose poster is shared by a game (should not happen,
  but the file must not be deleted inline).
- A game is moved out and the collection becomes empty.
- Missing poster file on disk.
- Corrupt poster file.
- A collection score of 0.0, 5.0, 8.0, or 10.0 (colour boundaries).
- App killed during create/update/delete.
- Database failure during delete transaction.
- Collection list refresh after a game is added/removed elsewhere.

## 7. UI expectations

- List/grid with title, score badge, game count, and poster.
- Empty state with a create action.
- Create/edit form with validation and a save-in-progress state.
- Detail screen with collection metadata and its games.
- Delete confirmation that explains games will be kept as standalone.
- Loading, error, and retry states.
- Desktop and mobile layouts both usable; no hover-only actions.

## 8. Acceptance criteria

- [ ] A collection can be created with a title and persisted after restart.
- [ ] Empty/whitespace titles are rejected with a visible message.
- [ ] Description and score can be edited and persist.
- [ ] A poster can be attached, replaced, and removed (if M4 is complete).
- [ ] The collection list updates after create/edit/delete without restart.
- [ ] A collection detail shows only its games, including standalone handling.
- [ ] Deleting a collection keeps its games and sets their `collectionId` to
      `null` (verified by a database test).
- [ ] A collection score is not changed when a game score changes.
- [ ] The empty state is shown when no collections exist.
- [ ] A database error produces an error state with retry, not a crash.
- [ ] Tests cover create, update, delete, validation, detach, and empty list.
- [ ] Windows and Android builds pass after the feature lands.

## 9. Out of scope

- Nested collections or collection hierarchies.
- Sharing collections or importing from a community catalog.
- Automatic collection score averaging.
- Drag-and-drop reordering of games within a collection (revisit in M5/M6).
- Cloud sync.

## 10. Open questions

- Is a collection allowed to be unrated?
- Must collection titles be unique?
- Should the collection list show an average game score separately?
- Should deleting a collection offer "delete games too" as an option?
- Should collections support tags/genres?
- What is the maximum title/description length?
- Is a collection poster independent from game posters? (Yes in the schema;
  confirm product intent.)

## 11. Related documents

- `games.md` — game lifecycle and standalone games.
- `scoring-system.md` — score scale and independence rules.
- `poster-management.md` — poster storage lifecycle.
- `search-and-filter.md` — collection filters and sorting.
- `../architecture/data-flow.md` — target read/write flows.
