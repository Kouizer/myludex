# Feature: Scoring System

- **Status:** Partially present (storage columns and colour thresholds only)
- **Target milestone:** M3
- **Related:** `collections.md`, `games.md`,
  `../architecture/database-schema.md`

## 1. Summary

MyLudex stores two independent user-authored scores:

- A **game score** for each game.
- A **collection score** for each collection.

Both are personal ratings, not aggregated review scores. A collection's score is
never derived from its games. A game's score is never derived from its
collection.

## 2. Verified current state

- `collections.userScore REAL NOT NULL`.
- `games.userScore REAL NOT NULL`.
- `AppColors.getScoreColor(double)` maps:
  - `>= 8.0` -> `scoreHigh` (emerald),
  - `>= 5.0` -> `scoreMedium` (amber),
  - else -> `scoreLow` (coral).
- No score input, validation, formatting, sorting, averaging, or persistence
  code exists.
- No score range is enforced in the database.
- No test covers score boundaries or independence.

## 3. Inferred score model

| Property | Working value | Evidence / status |
| --- | --- | --- |
| Scale | 0.0 – 10.0 | Inferred from thresholds 5.0 and 8.0; **not formally decided** |
| Storage type | `REAL` | Verified schema |
| Precision | One decimal place | Assumed; confirm |
| Required | Yes | `NOT NULL` in schema |
| Collection independence | Required | Stated product rule |
| Aggregation | None stored | No code exists |

The score model must be confirmed in an ADR or a dedicated decision before a
`CHECK` constraint is added.

## 4. Functional requirements

| ID | Requirement |
| --- | --- |
| FR-SCR-01 | The user can set a game score from 0.0 to 10.0. |
| FR-SCR-02 | The user can set a collection score from 0.0 to 10.0 independently. |
| FR-SCR-03 | Scores are displayed consistently (for example `8.5`, not `8.500000`). |
| FR-SCR-04 | Scores are colour-coded by the shared thresholds. |
| FR-SCR-05 | Changing a game score never changes a collection score. |
| FR-SCR-06 | Changing a collection score never changes game scores. |
| FR-SCR-07 | Invalid scores are rejected with a visible validation message. |
| FR-SCR-08 | Scores persist across restart. |
| FR-SCR-09 | Lists can be sorted/filtered by score (M6). |
| FR-SCR-10 | Any displayed average is clearly labelled and read-only. |

## 5. Business rules

1. **Range:** `0.0 <= score <= 10.0`. Reject `NaN`, infinity, and non-numeric
   input.
2. **Precision:** accept at most one decimal place. Round or reject extra
   precision; do not store inconsistent precision.
3. **Required:** every collection and game has a score under the current schema.
   If "unrated" is desired, it requires a schema migration (nullable column or
   a sentinel outside the range) and a product decision.
4. **Independence:** the stored collection score is always user-authored. Do
   not compute it from games during save, load, or display refresh.
5. **No implicit default:** do not silently default a new item to 0.0 or 5.0
   without the user seeing it. If a default is required by the schema, make it
   explicit in the form and confirm with the user.
6. **Display formatting:** show one decimal place (`7.0`, `8.5`, `10.0`).
7. **Colour thresholds:**
   - `score >= 8.0` -> high,
   - `5.0 <= score < 8.0` -> medium,
   - `score < 5.0` -> low.

   These are presentation thresholds, not validation rules.
8. **Averages:** if an average of game scores is ever shown for a collection,
   it is a derived read-only statistic:
   - exclude nothing silently; define whether unrated games exist,
   - state the rounding rule,
   - never write the result into `collections.userScore`.
9. **Sorting:** if sorting by score, define tie-breaking (for example title,
   then id) for stable ordering.

## 6. Data model touchpoints

```text
collections.userScore  REAL NOT NULL
games.userScore        REAL NOT NULL
```

No separate ratings table exists. A future review/rating history feature would
need a new table and a migration; do not overload the current column with
history.

## 7. Edge cases

- Score exactly 0.0, 5.0, 8.0, 10.0.
- Score 9.95 with one-decimal policy.
- Negative score or score above 10.
- `NaN`, `Infinity`, empty input, comma decimal separator (`8,5`) in a
  Turkish-locale UI.
- User clears the field.
- A collection with no games: no average is defined.
- A collection with one game: average equals that game, but the stored
  collection score remains independent.
- A game moved between collections: neither score changes.
- Bulk edits or imports (not in v1): validate every value.
- Locale-specific display (decimal comma) vs storage (dot).

## 8. Acceptance criteria

- [ ] Score range and precision are enforced in the form and repository.
- [ ] Invalid values show a clear error and are not saved.
- [ ] Scores persist and reload as the same numeric value.
- [ ] Collection score is unchanged after editing any game score (test).
- [ ] Game scores are unchanged after editing a collection score (test).
- [ ] Colour thresholds are correct at 4.9, 5.0, 7.9, 8.0, and 10.0.
- [ ] Display uses one decimal place consistently.
- [ ] Sorting by score (when implemented) is stable.
- [ ] No stored average exists; any average is labelled as derived.
- [ ] Unit tests cover validation, formatting, boundaries, and independence.

## 9. Out of scope

- Half-star or five-star visual scales (unless adopted as the input UI, stored
  as 0–10).
- Public review scores or Metacritic integration.
- Rating history/versioning.
- Weighted collection scores.
- Automatic score suggestions.

## 10. Open questions

- Confirm the 0.0–10.0 scale and one-decimal precision.
- Is "unrated" a valid state? This affects `NOT NULL`.
- Should the input use a slider, a numeric field, or both?
- Should scores be displayed with a decimal comma in Turkish?
- Should collection detail show an average game score? If yes, how are
  standalone games and empty collections handled?
- Should score changes record a timestamp or history?

## 11. Related documents

- `../architecture/database-schema.md` — columns and constraints.
- `../architecture/data-flow.md` — score write flow.
- `collections.md`, `games.md` — owning entities.
