# Lessons Learned

Active, reusable lessons from MyLudex work. Each entry records the context, the
root cause, and a concrete prevention. Move retired lessons to
`lessons-archive.md`; do not delete them.

---

## L-001 — A declared dependency is not an implemented feature

- **Date:** 2026-12-07
- **Context:** Repository analysis found `archive`, `file_picker`, `image`,
  `uuid`, `http`, `shared_preferences`, and `flutter_markdown_plus` in
  `pubspec.yaml`, but no imports or call sites.
- **Mistake / risk:** Reading the dependency list as a feature inventory. This
  would overstate backup, poster, preferences, and network capabilities.
- **Root cause:** `pubspec.yaml` records intent, not implementation. Unused
  packages can sit in a project indefinitely.
- **Prevention:** Verify every claim against imports/call sites and tests.
  Maintain the "declared vs used" table in `docs/PROJECT.md`. Remove unused
  packages only with a deliberate dependency decision.
- **Related:** TD-09, `docs/PROJECT.md` section 4.

---

## L-002 — An empty test file is a failing test gate

- **Date:** 2026-12-07
- **Context:** `test/widget_test.dart` contained only an empty `main()`.
  `flutter test` exited 1 with "No tests ran. No tests were found."
- **Mistake / risk:** Assuming a test file means the suite is green, or that a
  test command is optional because "there are no tests yet".
- **Root cause:** The file was a placeholder created during project setup and
  never replaced. No gate ran it in CI.
- **Prevention:** `flutter test` must exit 0 with meaningful tests before M0 is
  complete. Replace the placeholder; do not append a no-op test. Record the
  exact result in quality gates.
- **Related:** TD-02, M0-003.

---

## L-003 — Formatting drift becomes noise in every future diff

- **Date:** 2026-12-07
- **Context:** `dart format --output=none --set-exit-if-changed .` reported all
  10 Dart files would change, including the user-modified `lib/main.dart`.
- **Mistake / risk:** Formatting was never enforced. A later formatter run will
  touch unrelated lines and obscure real changes.
- **Root cause:** No format gate; files were written without running the
  formatter.
- **Prevention:** Fix formatting in a dedicated, approved change (including
  uncommitted work), then enforce the gate. Never reformat unrelated user files
  inside a feature task.
- **Related:** TD-01, M0-002.

---

## L-004 — Declaring a foreign key does not enable enforcement

- **Date:** 2026-12-07
- **Context:** The schema declares
  `ON DELETE SET NULL`, but `openDatabase` has no `onConfigure` and no
  `PRAGMA foreign_keys = ON`.
- **Mistake / risk:** Assuming collection deletion detaches games because the
  DDL says so. SQLite defaults to foreign-key enforcement off per connection.
- **Root cause:** SQLite's default behavior; sqflite does not enable it
  automatically in this setup.
- **Prevention:** Enable the pragma in `onConfigure`, verify
  `PRAGMA foreign_keys` returns 1, and test a real delete/insert cycle in a
  database test. Never rely on DDL intent alone.
- **Related:** TD-03, F-03, M1-001.

---

## L-005 — `copyWith` cannot express "set this nullable field to null"

- **Date:** 2026-12-07
- **Context:** Both models use `field ?? this.field`, so passing `null` means
  "leave unchanged". A game cannot detach from a collection, a poster cannot be
  cleared, and notes cannot be erased.
- **Mistake / risk:** Using the standard copyWith idiom for a domain that
  requires explicit null transitions.
- **Root cause:** Dart cannot distinguish "argument omitted" from "argument
  explicitly null" with a nullable parameter and `??`.
- **Prevention:** Add explicit methods such as `detachFromCollection()` and
  `clearPoster()`, or use sentinel-based copyWith semantics. Test every null
  transition.
- **Related:** TD-08, F-10, M1-006.

---

## L-006 — Preserve uncommitted work before analysis or formatting

- **Date:** 2026-12-07
- **Context:** `lib/main.dart` was modified and `lib/screens/` was untracked
  when infrastructure work began.
- **Mistake / risk:** Running a repository-wide formatter or a reset command
  would have modified or deleted the user's navigation work.
- **Root cause:** The working tree was not clean; it contained a feature in
  progress.
- **Prevention:** Run `git status` and `git diff` first. Treat untracked code as
  user work. Use `--output=none` for format checks. Never run destructive Git
  commands without explicit instruction.
- **Related:** `AGENTS.md` section 13.

---

## L-007 — Analyze passing is not a build passing

- **Date:** 2026-12-07
- **Context:** `flutter analyze` reported no issues. The Windows build passed,
  but the Android build failed on a missing NDK (`28.2.13676358`).
- **Mistake / risk:** Reporting the project as "working" from a static analysis
  result.
- **Root cause:** Analysis does not exercise native toolchains, plugins, or
  platform configuration.
- **Prevention:** Run the relevant build for platform-affecting changes. Record
  exact commands and outcomes. Treat a missing toolchain as a blocker, not a
  pass.
- **Related:** `docs/quality/quality-gates.md`, ENV-001.

---

## L-008 — The database path and FFI setup differ by platform

- **Date:** 2026-12-07
- **Context:** Windows uses `getApplicationSupportDirectory()` and
  `sqflite_common_ffi`; Android uses `getDatabasesPath()` and the platform
  sqflite implementation.
- **Mistake / risk:** Writing a Windows-only path or initializing FFI on
  Android, then assuming both targets behave the same.
- **Root cause:** Flutter desktop and mobile have different SQLite backends and
  storage conventions.
- **Prevention:** Resolve paths at runtime behind one abstraction. Gate FFI
  initialization by platform. Test database open/read/write on both targets.
- **Related:** `docs/architecture/cross-platform-compatibility.md`.

---

## L-009 — `material_ui` is the project's Material library, not an accident

- **Date:** 2026-12-07
- **Context:** Every UI file imports
  `package:material_ui/material_ui.dart`; `flutter_riverpod` 3.5.0 also depends
  on it. The package identifies itself as the official Flutter Material UI
  library.
- **Mistake / risk:** "Fixing" imports to `package:flutter/material.dart` or
  flagging the dependency as suspicious without checking.
- **Root cause:** Flutter 3.50-era Material packaging differs from older
  tutorials.
- **Prevention:** Verify package metadata before changing imports. Follow the
  existing convention unless an ADR approves a change.
- **Related:** `docs/PROJECT.md` section 4.

---

## L-010 — A schema with no migration path is a data-loss trap

- **Date:** 2026-12-07
- **Context:** The database opens at version 1 with `onCreate` only. There is no
  `onUpgrade`, version constant, or migration test.
- **Mistake / risk:** Editing the v1 DDL for the next feature and assuming
  existing installs will adapt. They will not.
- **Root cause:** The initial schema was created before a migration policy
  existed.
- **Prevention:** Add a version constant and ordered migrations before the first
  schema change. Test from every supported version. Document each change.
- **Related:** TD-04, F-04, M1-002.

---

## L-011 — Documentation must distinguish current state from target design

- **Date:** 2026-12-07
- **Context:** The product brief describes collections, posters, search, and
  backup. The repository implements none of those workflows.
- **Mistake / risk:** Writing feature docs as if everything were complete, or
  letting target architecture read like current architecture.
- **Root cause:** Requirements and implementation lived in different contexts
  with no explicit status labels.
- **Prevention:** Every feature/architecture document carries a status and a
  "verified current state" section. `docs/PROJECT.md` is the inventory of what
  exists. Never mark a requirement as done without evidence.
- **Related:** `AGENTS.md`, `docs/PROJECT.md`.

---

## L-012 — Long-lived database singletons need an explicit lifecycle

- **Date:** 2026-12-07
- **Context:** `DatabaseHelper.close()` closes the database but leaves
  `_database` non-null; subsequent access returns a closed handle.
- **Mistake / risk:** Assuming close/reopen works because a close method exists.
- **Root cause:** The singleton caches the handle and does not invalidate it.
- **Prevention:** Set the cached handle to null on close, guard concurrent
  opens, and expose a test-only reset. Test close/reopen behavior.
- **Related:** TD-07, F-05, M1-005.

---

## Adding a lesson

Use this structure:

```markdown
## L-NNN — Short title

- **Date:** YYYY-MM-DD
- **Context:** What happened, with evidence.
- **Mistake / risk:** What went wrong or could go wrong.
- **Root cause:** Why it happened (system, not blame).
- **Prevention:** A concrete rule, test, or checklist item.
- **Related:** Task IDs, debt IDs, files.
```

Keep lessons specific and reusable. If a lesson becomes obsolete, move it to
`lessons-archive.md` with a note.
