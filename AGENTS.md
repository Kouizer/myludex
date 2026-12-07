# MyLudex — Agent Instructions

This file is the authoritative operating guide for AI agents working in this
repository. Read it before changing code. Scoped instructions in `lib/AGENTS.md`
and `test/AGENTS.md` add rules for those directories; read them when working
there.

## 1. Project identity

MyLudex is an **offline-first personal video game library** for Windows desktop
and Android. It manages:

- Collections (curated groups of games) with their own score and poster.
- Individual games, including standalone games that do not belong to a
  collection.
- Poster images stored in persistent application storage.
- Local backup and restore of the library.

The application must remain fully usable without a network connection. Network
dependencies are not part of the core product contract.

## 2. Verified baseline (2026-12-07)

Treat this as a snapshot, not a permanent guarantee. Re-verify before relying on
it.

- Flutter 3.50.0 stable, Dart 3.14.0.
- Platforms present in the repository: `android/`, `windows/`.
- UI imports `package:material_ui/material_ui.dart` (the official Flutter
  Material UI library), not `package:flutter/material.dart`.
- Riverpod 3 (`flutter_riverpod` 3.5.0) is installed. Only `ProviderScope`
  exists; there are no providers or notifiers yet.
- SQLite schema version 1 exists in
  `lib/core/database/database_helper.dart` with `collections` and `games`.
- There are **no repositories**, no DAOs, no migrations, no CRUD screens, no
  poster service, no backup implementation, and no real tests.
- `archive`, `file_picker`, `image`, `uuid`, `http`, `shared_preferences` and
  `flutter_markdown_plus` are declared dependencies but are **not used by any
  Dart file**. They are not evidence that a feature exists.
- `flutter analyze` passes. `dart format --output=none --set-exit-if-changed .`
  fails on the pre-existing Dart files. `flutter test` fails because no tests
  exist.
- The navigation shell (`lib/main.dart` and `lib/screens/`) was committed as a
  preservation checkpoint (`55e1e88`) on 2026-12-07. Treat it as user work: do
  not revert or reformat it without explicit approval.

Read `docs/PROJECT.md` for the full verified inventory and
`docs/architecture/architecture-review.md` for known debt.

### Repository exploration requirements

Before planning or editing, verify the repository yourself:

1. Run `git status` and inspect the diff; identify user work.
2. Inventory `lib/`, `test/`, `assets/`, and the platform folders.
3. Read `pubspec.yaml` and check each direct dependency's actual imports and
   call sites; do not equate declaration with implementation.
4. Read the database helper, models, and any repository code; verify the schema
   and lifecycle rather than trusting this snapshot.
5. Inspect `android/` and `windows/` configuration when a change touches
   platform behaviour.
6. Run read-only baseline gates (`dart format --output=none`,
   `flutter analyze`, `flutter test`) and record actual results.
7. Compare `docs/PROJECT.md` and the feature docs with the code; flag drift.
8. Check `tasks/roadmap.md`, `tasks/todo.md`, and `tasks/lessons.md` for related
   work and known pitfalls.

Do not assume a dependency, provider, repository, migration, or test exists
because it is mentioned in documentation. This snapshot can be stale; the
working tree is the source of truth.

## 3. Mandatory architecture rules

1. **Keep concerns separated.** UI widgets render and dispatch intent; business
   rules live in providers/services; SQL lives in repositories/data sources;
   platform-specific code stays behind a small platform boundary.
2. **Never access SQLite from a widget, screen, or provider.** Widgets and
   providers talk to repositories. Repositories own SQL and map rows to models.
3. **Use Riverpod consistently.** Prefer `Notifier`/`AsyncNotifier` (Riverpod 3)
   with immutable state. Do not introduce a second state-management solution.
   Do not create global mutable singletons for feature state.
4. **Preserve offline-first behaviour.** Every core workflow must work with no
   network. Do not make a network call a prerequisite for reading or writing
   the library.
5. **Collection scores are independent.** A collection's score is authored by
   the user. Never derive it from, or overwrite it with, the average of its
   games. Game scores and collection scores are separate fields.
6. **Standalone games are first-class.** `games.collectionId` is nullable. A
   game may exist without a collection. A game may move between collections.
   Deleting a collection must not delete its games.
7. **Posters live in persistent app storage.** Store image bytes in a stable
   application directory and keep only a filename/reference in SQLite. Never
   store absolute machine-specific paths in the database. Never rely on a
   temporary cache directory.
8. **Backups must be restartable and safe.** A failed restore must not leave a
   half-merged library. Use staging, validation, row-level transactions where
   applicable, and a file-swap rollback for full-library restore. Never delete
   the current library before the replacement has been validated.
9. **Windows and Android must both keep working.** Any change to paths, file
   pickers, FFI, storage or permissions must be checked on both platforms where
   the environment allows it.
10. **Schema changes require migrations.** Increment the database version and
    implement `onUpgrade` (and `onDowngrade` policy) before changing DDL. Never
    silently change the version-1 schema.
11. **No unjustified dependencies.** Do not add a package unless the need is
    concrete, documented, and the package is compatible with both targets.
    Prefer the Flutter/Dart SDK and existing dependencies.
12. **No fabricated results.** Never claim a command, test or build passed
    unless you ran it and saw the result. Report failures and environment
    limitations verbatim.

## 4. Target structure

The repository is currently small and flat. Evolve it pragmatically toward a
feature-oriented structure; do not perform a mass rename as a side effect of an
unrelated task.

```text
lib/
├── app/                    # App root, theme, navigation shell (planned)
├── core/                   # Shared infrastructure
│   ├── constants/
│   ├── database/
│   ├── errors/
│   ├── logging/
│   ├── storage/            # Persistent file/poster storage
│   └── utils/
├── features/
│   ├── collections/
│   │   ├── data/           # Repository, data source, SQL mapping
│   │   └── presentation/   # Screens, widgets, providers
│   ├── games/
│   ├── backup/
│   ├── posters/
│   └── search/
├── models/                 # Cross-feature entities (existing location)
└── screens/                # Existing shell screens (migrate deliberately)
```

Rules for the target structure:

- Create a feature folder only when that feature is actually being implemented.
- Do not create empty layer folders "for later".
- A small feature may keep its model, repository and provider close together;
  do not add a domain layer that only forwards calls.
- Existing files in `lib/models/` and `lib/screens/` are not moved unless the
  task explicitly includes the move and its import updates.

## 5. Coding conventions

- Follow `package:flutter_lints/flutter.yaml` and `dart format`.
- Use `lower_snake_case.dart` for files, `lowerCamelCase` for members,
  `UpperCamelCase` for types, `SCREAMING_SNAKE_CASE` only for constants if
  already local style.
- Prefer `const` constructors and widgets. Keep widgets small and extract
  private widgets when a build method grows.
- Use `final` fields for models. Models are immutable value objects.
- Keep public APIs typed. Avoid `dynamic` outside JSON/row boundaries.
- Use named parameters for constructors with more than two arguments.
- Handle `null` explicitly. Do not use `!` unless the invariant is obvious and
  documented.
- Use `DateTime` in models and ISO-8601 strings at the SQLite boundary.
- Use `double` for scores at the storage/domain boundary; format for display.
- Avoid `print`. Use the project logging approach once one exists; until then,
  keep diagnostic output out of production paths.
- Comments explain *why*, not *what*. Do not leave commented-out code.
- Turkish user-facing strings are currently used in the shell. Do not introduce
  a second ad-hoc localization mechanism; a localization decision must be
  recorded as an ADR.

## 6. Riverpod rules

- Providers belong near the feature that owns them, in a `*_providers.dart` or
  `*_provider.dart` file.
- Use `AsyncNotifier`/`Notifier` for state that has behaviour. Use plain
  providers for dependency injection and derived read-only values.
- Keep provider state immutable; copy models instead of mutating them.
- Repositories are injected through providers, not constructed inside widgets.
- Do not use `ref` from a widget to perform SQL; call a notifier method.
- Dispose controllers and subscriptions. Guard asynchronous work against
  `ref` use after disposal where applicable.
- Loading, empty, error and data states must all be represented in the UI.
  Never leave a screen blank on failure.

## 7. Database rules

- All SQL lives in `lib/core/database/` or a feature's `data/` layer.
- Use parameterized queries. Never interpolate user input into SQL.
- Wrap multi-statement writes in a transaction.
- Enable and verify `PRAGMA foreign_keys = ON` when the database is opened. The
  current code declares `ON DELETE SET NULL` but does not explicitly enable
  foreign-key enforcement; fix this under an approved database task.
- Every schema change needs: a version bump, an `onUpgrade` branch, a migration
  test, and a note in `docs/architecture/database-schema.md`.
- Keep the database file name and location stable. Windows uses the application
  support directory; Android uses the platform database directory. Do not
  hardcode paths.
- Models map rows explicitly. Do not pass raw `Map<String, dynamic>` into the
  UI.
- `createdAt` is stored as an ISO-8601 `TEXT` value. Keep it timezone-aware and
  consistent.
- Nullable columns must round-trip as `null`, including through `copyWith`.
  The current `copyWith` implementations cannot clear nullable fields; add
  explicit clear/update APIs when editing those models.

## 8. Error handling

- Catch errors at the boundary where they can be handled (repository for I/O,
  notifier for user-visible state, widget for presentation).
- Convert storage/platform exceptions into a small domain error type when the
  UI needs to react differently. Do not leak raw SQLite or `FileSystemException`
  messages to users.
- Always provide a user-visible error state with a retry path for operations
  that can fail (load, save, import, export, restore).
- Never swallow an exception silently. Log it with enough context to reproduce
  it, without personal data or absolute paths.
- For backup/restore, fail closed: abort and keep the previous library intact.

## 9. Logging

- Use a single logging facility once one exists; do not add a logging package
  without approval.
- Log at boundaries: database open/migration, backup start/end, restore
  start/end, poster file operations that fail.
- Never log full file contents, poster bytes, or the entire database.
- Do not log secrets or machine-specific absolute paths in user-facing output.
- Debug-only diagnostics must not become production noise.

## 10. Files, images and posters

- Store poster files under an application-owned directory, for example an
  `images/` or `posters/` subdirectory of the application support directory.
- Generate collision-resistant filenames (UUID or content hash). Store only the
  filename plus an extension in `posterFileName`.
- Validate image type and size before copying. Decode failures must not crash
  the library.
- Write to a temporary file and rename into place when replacing a poster.
- Delete or garbage-collect orphaned poster files only through an explicit,
  tested maintenance operation. Do not delete user files opportunistically.
- The bundled `assets/images/placeholder_poster.png` is a fallback asset, not a
  user poster.
- On Windows and Android, use `path`/`path_provider`; never concatenate paths
  manually.

## 11. Backup and restore integrity

- A backup is a single portable archive containing a manifest, the database
  snapshot, and referenced poster files.
- Include a format version and an app/schema version in the manifest.
- Export to a temporary file, verify it can be reopened/read, then move it to
  the destination chosen by the user.
- Restore into a staging directory first. Validate the manifest, schema
  compatibility, and file references before touching live data.
- Apply row-level database changes inside a transaction. For full-library
  restore, stage the database and posters and keep the previous files until the
  new library is verified (a filesystem swap is not a SQL transaction).
- On any failure, roll back and leave the previous library usable.
- Never overwrite a backup file without explicit user confirmation.
- Tests must cover corrupt archives, missing poster files, version mismatches,
  cancellation and partial failure.

## 12. Testing and quality gates

Run from the repository root. PowerShell does not support `&&`; run commands
separately.

```powershell
dart format --output=none --set-exit-if-changed .
flutter analyze
flutter test
flutter build windows
flutter build apk --debug
```

- `dart format --output=none --set-exit-if-changed .` is a check; it must not
  rewrite files when used as a gate.
- `flutter analyze` must report no issues for new/changed code.
- `flutter test` must run real tests. An empty test file is not a passing test
  suite.
- Build commands are required for changes that touch platform configuration,
  plugins, storage paths, FFI, or UI navigation. Do not claim a build passed
  from a static analysis result.
- If a gate cannot run in the current environment, say exactly which command
  failed or was skipped and why.
- The current baseline fails the format gate and the test gate. Do not describe
  the repository as "green" until those are fixed and re-verified.

Test placement:

- Unit tests: `test/unit/`
- Widget tests: `test/widget/`
- Database tests: `test/database/` using `sqflite_common_ffi`
- Integration tests: `integration_test/` only after adding the dependency.
- Test names describe behaviour, not implementation details.

## 13. Git safety

- Never rewrite history, force-push, or amend commits without explicit user
  instruction.
- Before editing, run `git status` and inspect the diff. The working tree may
  contain user work.
- Do not revert, format, or overwrite unrelated user changes.
- Do not commit unless the user asks. If asked, stage only the intended files.
- Do not add generated build output, local SDK paths, `.dart_tool/`, or IDE
  files.
- Keep changes small and reviewable. One task per branch/commit is preferred.
- If a file is untracked and looks like user work, treat it as user work.

## 14. Documentation and task workflow

For any non-trivial task:

1. Understand the request and restate the scope.
2. Read this file and the nearest scoped `AGENTS.md`.
3. Inspect the existing implementation before proposing changes.
4. Consult `docs/PROJECT.md` and the relevant architecture/feature docs.
5. Create or update a task under `tasks/active/<task-id>/` using
   `tasks/templates/task-template.md` and `plan-template.md`.
6. Get approval before significant architectural changes or schema changes.
7. Implement in small steps.
8. Run the relevant quality gates and record exact evidence.
9. Perform a code review using `tasks/templates/review-template.md`.
10. Update the feature/architecture documentation.
11. Update `tasks/todo.md` and `tasks/roadmap.md`.
12. Record a lesson in `tasks/lessons.md` if something non-obvious was learned.
13. Report what actually happened, including failures and limitations.

For small, explicitly requested changes (typo, one-line fix, doc correction),
skip the full task folder but still verify and report.

Never silently expand scope. If you discover adjacent work, add it to
`tasks/todo.md` instead of doing it.

## 15. Current non-goals

Do not implement application features, redesign the UI, change the schema, add
dependencies, or start milestone M0 unless the user explicitly approves it.
The current engineering infrastructure is documentation and process only.

## 16. Definition of done

A task is done only when:

- The requested behaviour is implemented within the agreed scope.
- Relevant tests exist and pass, or the absence is explicitly justified.
- Formatting and analysis gates pass for touched code.
- Database/platform changes have been validated on the affected targets.
- Documentation and task records reflect reality.
- No unrelated user changes were modified.
- Evidence (commands + outcomes) is recorded in the task's `review.md`.
