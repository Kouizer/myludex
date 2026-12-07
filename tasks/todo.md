# TODO

- **Last updated:** 2026-12-07
- **Ordering:** P0 blocks a trustworthy baseline; P1 delivers the product;
  P2 is polish/decisions; P3 is deferred.
- **Rule:** when work is completed, check the box, record evidence in a task,
  and update `roadmap.md` if a milestone changed.

## P0 — Baseline and safety (before feature work)

- [x] **M0-001 — Approve and start M0.** Scope and decisions K-1 – K-6 recorded;
  M0 is approved for baseline work only. Record:
  `tasks/active/M0-001-m0-scope/` (self-reviewed; awaiting user approval before
  M0-002).
- [x] **M0-002 — Fix formatting drift.** Ran `dart format` on the 10 reported
  Dart files (including the committed navigation shell); G1 now exits 0, analyze
  and the Windows build pass. Record: `tasks/completed/M0-002-format-drift/`.
  (TD-01)
- [ ] **M0-003 — Replace the empty test suite.** Delete/replace the no-op
  `test/widget_test.dart`; add model round-trip (including nulls) and app shell
  widget tests. `flutter test` must exit 0. Database coverage belongs to
  M0-004. (TD-02, K-2)
- [ ] **M0-004 — Add a database test harness.** Use `sqflite_common_ffi` with
  an in-memory/temp database; verify schema creation; extract schema creation
  for testability if needed. Foreign-key enforcement and deletion behaviour
  stay in M1. One logical task and one commit. (TD-02, K-2, K-6)
- [ ] **M0-005 — Verify both platform builds.** Windows passes; Android is
  currently blocked by missing NDK `28.2.13676358`. Install it with standard
  Android SDK tooling; if blocked, document the exact blocker and resolution.
  Do not change `ndkVersion` or project configuration without approval.
  (ENV-001, K-3)
- [ ] **M0-006 — Establish the green baseline.** Record actual gate results in
  `docs/quality/quality-gates.md` (G1 already passes after M0-002) and update
  `docs/PROJECT.md` and the `AGENTS.md` baseline snapshot.

## P1 — Core product milestones

### M1 — Database and data models

- [ ] **M1-001 — Enable foreign keys.** Add `onConfigure` with
  `PRAGMA foreign_keys = ON`; test collection deletion detaches games. (TD-03)
- [ ] **M1-002 — Add migrations.** Schema version constant and ordered
  `onUpgrade`; migration test from v1. (TD-04)
- [ ] **M1-003 — Split data access.** Add `CollectionRepository` and
  `GameRepository`; keep SQL out of UI/providers. (TD-05)
- [ ] **M1-004 — Add Riverpod data wiring.** Database/repository providers and
  one `AsyncNotifier` slice. (TD-06)
- [ ] **M1-005 — Fix database lifecycle.** `close()` resets the cached handle;
  add a test reset; guard concurrent opens. (TD-07)
- [ ] **M1-006 — Fix nullable model updates.** Add explicit clear/detach APIs
  for `collectionId`, `posterFileName`, `playTimeHours`, `notes`,
  `releaseYear`, `description`. (TD-08)
- [ ] **M1-007 — Add persistence errors.** A small typed error boundary for
  open/migrate/query failures. (TD-12)
- [ ] **M1-008 — Decide score/status/platform rules.** Record decisions before
  constraints: score range/precision, unrated state, status values, platform
  values. (F-11)

### M2 — Collections

- [ ] **M2-001 — Collection list/grid** with loading, empty, error, data states.
- [ ] **M2-002 — Create/edit collection form** with validation.
- [ ] **M2-003 — Collection detail** with its games and empty state.
- [ ] **M2-004 — Delete collection** with confirmation and game detach.
- [ ] **M2-005 — Collection tests** (widget + DB) and docs update.

### M3 — Games and scoring

- [ ] **M3-001 — All Games / collection / standalone scopes.**
- [ ] **M3-002 — Game create/edit form** with all fields.
- [ ] **M3-003 — Move/detach game** between collections and standalone.
- [ ] **M3-004 — Delete game** with confirmation.
- [ ] **M3-005 — Score input/validation/format/colour.**
- [ ] **M3-006 — Score independence tests.**
- [ ] **M3-007 — Game tests and docs update.**

### M4 — Posters

- [ ] **M4-001 — Poster storage service** (app support dir, UUID names,
  temp-write + rename). (TD-13)
- [ ] **M4-002 — Picker integration** with cancel/content-URI handling.
- [ ] **M4-003 — Image validation** (format, size, decode).
- [ ] **M4-004 — Attach/replace/remove UI** for games and collections.
- [ ] **M4-005 — Placeholder and error fallback.**
- [ ] **M4-006 — Orphan cleanup** (explicit, safe).
- [ ] **M4-007 — Poster tests and platform validation.**

### M5 — UI and visual design

- [ ] **M5-001 — Finalize theme, spacing, typography.**
- [ ] **M5-002 — Responsive layouts** for phone and desktop.
- [ ] **M5-003 — Empty/loading/error/confirmation states everywhere.**
- [ ] **M5-004 — Accessibility pass** (contrast, semantics, text scale,
  keyboard/touch).
- [ ] **M5-005 — Localization decision** and ADR. (TD-11)

### M6 — Search, filter, sort

- [ ] **M6-001 — Search by title** with debounce and stale-result handling.
- [ ] **M6-002 — Filters** (collection/standalone, status, platform, score).
- [ ] **M6-003 — Sorting** with stable tie-breakers.
- [ ] **M6-004 — Turkish case-folding test** and query edge cases.
- [ ] **M6-005 — Performance check** with a realistic fixture.

### M7 — Backup and restore

> Deferred beyond the first MVP (approved M0 decision K-4).

- [ ] **M7-001 — Versioned ZIP format + manifest.**
- [ ] **M7-002 — Export** with consistent snapshot and archive verification.
- [ ] **M7-003 — Restore** with staging, validation, rollback, refresh.
- [ ] **M7-004 — Corrupt/future/path-traversal/zip-bomb handling.**
- [ ] **M7-005 — Backup/restore test matrix.**
- [ ] **M7-006 — Cross-platform restore validation.**
- [ ] **M7-007 — Interrupted-restore recovery.** (TD-14)

### M8 — Platform validation

- [ ] **M8-001 — Windows release build + clean-profile smoke test.**
- [ ] **M8-002 — Android debug/release build + device smoke test.**
- [ ] **M8-003 — Manual flows on both platforms.**
- [ ] **M8-004 — Storage/picker/permission checks.**
- [ ] **M8-005 — Window resize / rotation / process-death checks.**
- [ ] **M8-006 — Performance sanity.**

### M9 — Release

- [ ] **M9-001 — Product metadata, icons, README.** (TD-10, TD-18)
- [ ] **M9-002 — Real Android signing config.** (TD-15)
- [ ] **M9-003 — Version bump and release notes.**
- [ ] **M9-004 — Upgrade-from-previous-version test.**
- [ ] **M9-005 — Artifacts + checksums.**
- [ ] **M9-006 — Final release checklist.**

## P2 — Decisions and quality improvements

- [ ] **DEC-001 — Record score scale/precision ADR.** (F-11)
- [ ] **DEC-002 — Record status/platform value policy.**
- [ ] **DEC-003 — Record localization policy.** (TD-11)
- [ ] **DEC-004 — Record backup format/security decisions** (encryption,
  checksums, compression).
- [ ] **DEC-005 — Re-evaluate unused dependencies** (`http`,
  `flutter_markdown_plus`, `shared_preferences`, `intl`, `cupertino_icons`).
  Remove only when a feature decision is final. (TD-09)
- [ ] **Q-001 — Add `updatedAt`/schema metadata** if needed. (TD-17)
- [ ] **Q-002 — Add `CHECK` constraints** after rules stabilize. (F-16)
- [ ] **Q-003 — Improve search indexing** (`LIKE`/FTS5) after measurement.
- [ ] **Q-004 — Add CI** for format/analyze/test and release builds.
- [ ] **Q-005 — Add golden tests** for key visual states (optional).

## P3 — Deferred / explicitly out of scope

- [ ] Cloud sync or accounts.
- [ ] Multi-user libraries.
- [ ] Automatic metadata lookup.
- [ ] Backup encryption.
- [ ] Incremental backups.
- [ ] Collection hierarchies or tags.
- [ ] iOS/macOS/Linux/Web support.
- [ ] Router package / deep links (revisit only with a concrete need).

## Environment blockers

- [ ] **ENV-001 — Android NDK missing.** `flutter build apk --debug` failed:
  `Android sdkmanager did not install NDK 28.2.13676358` into
  `C:\Users\Enes\AppData\Local\Android\sdk`. Install the NDK with standard
  Android SDK tooling, then re-run. Do not change `ndkVersion` or other project
  configuration without explicit approval (K-3).
- [ ] **ENV-002 — Android runtime device not confirmed.** Build success does not
  prove file-picker/storage behaviour. Confirm an emulator or physical device
  for M8.
- [ ] **ENV-003 — Chrome unavailable.** Web is not a target; no action unless
  the product scope changes.

## Completed

- [x] **OPS-001 — Engineering infrastructure.** `AGENTS.md`, scoped agent
  instructions, `docs/`, `tasks/`, five OpenCode skills, quality-gate
  definition. Verified 2026-12-07. No application code changed. Record:
  `tasks/completed/OPS-001-engineering-infrastructure/`.

## How to use this list

1. Work top-down within P0/P1 unless a dependency says otherwise.
2. Create a task folder for anything non-trivial.
3. Record evidence; do not check a box based on intent.
4. Move completed task folders to `tasks/completed/`.
5. Keep this list short enough to be trusted; archive or delete stale items.
