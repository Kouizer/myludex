# lib/ — Application Code Instructions

Read the root `AGENTS.md` first. These rules apply to everything under `lib/`.

## 1. Current state (2026-12-07)

- `main.dart` is the composition root: bindings, desktop FFI, `ProviderScope`,
  theme, and the navigation shell.
- `core/` contains shared constants and the database helper.
- `models/` contains pure Dart entity models.
- `screens/` contains the existing shell screens, committed as a preservation
  checkpoint (`55e1e88`). Treat them as user work: do not delete, move, or
  reformat them without explicit approval.
- There are no repositories, providers (beyond `ProviderScope`), or feature
  workflows.

## 2. Layer boundaries

```text
lib/
├── main.dart            # composition root only
├── app/                 # app wiring, theme, navigation (planned)
├── core/                # shared infrastructure
├── features/<name>/     # feature-local data + presentation (planned)
├── models/              # shared plain Dart models
└── screens/             # existing shell; migrate deliberately
```

Rules:

1. **Presentation -> state -> repository -> data source.** Do not skip layers.
2. **No SQL outside `core/database/` or a feature's `data/` folder.**
3. **No file I/O in widgets or providers.** Use a storage service.
4. **No `dart:io` in models or presentation.** Resolve paths in infrastructure.
5. **Core must not import features.** Features may import core.
6. **Models must not import Flutter, Riverpod, `sqflite`, or `dart:io`.**
7. Do not add empty layer folders. Add code first, folder as a consequence.

## 3. Imports

- Use `package:myludex/...` for cross-feature/shared imports.
- Use relative imports within the same feature.
- UI imports `package:material_ui/material_ui.dart`. Do not switch to
  `package:flutter/material.dart`.
- Keep import groups ordered: Dart SDK, packages, relative.
- Remove unused imports.

## 4. Widgets and screens

- Prefer `StatelessWidget`; use `StatefulWidget` only for local ephemeral state.
- Keep `build` free of I/O, database calls, and heavy computation.
- Extract private widgets when a build method grows.
- Use `const` where possible.
- Handle all states: loading, empty, error, data.
- Do not hardcode colours outside `core/constants/app_colors.dart`.
- Do not hardcode paths.
- Use `LayoutBuilder`/`MediaQuery` for responsive behaviour.
- Preserve the existing Turkish UI text until a localization decision is made.
- Do not add a router package for the three-tab shell without approval.

## 5. Riverpod

- One `*_providers.dart` file per feature slice.
- Use `Provider` for dependencies, `AsyncNotifier`/`Notifier` for state.
- Widgets `watch` state and call notifier methods; they do not run SQL.
- Keep state immutable; replace lists/models instead of mutating.
- Invalidate/refresh affected providers after writes.
- Guard async work after disposal.
- Do not create a second state-management solution or a service locator.
- Do not use `ref` inside `build` to perform a write.

## 6. Models

- `final` fields, explicit constructors, no Flutter imports.
- Implement `toMap`/`fromMap` explicitly and validate row types.
- Keep nullable fields nullable end to end.
- Add explicit clear/detach methods; do not rely on `copyWith(field: null)` to
  clear a value.
- Add `==`/`hashCode` before using models as map keys or in equality tests.
- Do not store absolute paths or raw bytes in models.

## 7. Database access

- Use the shared `DatabaseHelper` connection; do not open ad hoc databases.
- Put queries in repositories/data sources, not in `main.dart` or screens.
- Parameterize all values.
- Wrap multi-statement writes in a transaction.
- Enable foreign keys in `onConfigure` (M1 fix).
- Add a migration for every schema change; never edit the v1 DDL for existing
  installs without `onUpgrade`.
- Map rows to models in the data layer.
- Do not expose `Map<String, dynamic>` to the UI.
- Fix `DatabaseHelper.close()` to reset the cached handle when touching it.

## 8. Files and posters

- Store user files under an application-owned directory resolved with
  `path_provider`.
- Store only a filename in SQLite.
- Validate image type/size before copying; decode failures are non-fatal.
- Write temp then rename; never delete the old poster before the DB update
  succeeds.
- Use the bundled placeholder when a file is missing.
- Orphan cleanup is explicit, tested, and never runs on startup.

## 9. Error handling and logging

- Catch I/O and database errors at the repository/service boundary.
- Convert to a small app error type when the UI needs to distinguish cases.
- Show actionable user messages; keep stack traces out of the UI.
- Do not swallow errors silently.
- Do not use `print`; use `debugPrint` only for temporary debugging and remove
  it before committing.
- Do not log personal titles, full paths, or file bytes.

## 10. Formatting and analysis

- Run `dart format` on touched files.
- Run `flutter analyze`; do not introduce new issues.
- Follow `package:flutter_lints/flutter.yaml`.
- Do not disable lints globally.
- Do not reformat unrelated files.

## 11. Tests

- Put unit tests in `test/unit/`, widget tests in `test/widget/`, database tests
  in `test/database/`.
- Test models for null round-trips.
- Test repositories against a temporary/in-memory database.
- Test widgets with provider overrides; never hit real storage.
- Every bug fix gets a regression test.
- Do not claim a feature works without a test or a recorded manual check.

## 12. Before finishing

- [ ] Scope matches the approved task.
- [ ] No SQL/file I/O leaked into UI.
- [ ] Nullable fields handled.
- [ ] Loading/empty/error states implemented.
- [ ] Format + analyze clean for touched code.
- [ ] Tests added and run.
- [ ] Relevant platform build run (if platform-affecting).
- [ ] Docs/task evidence updated.
- [ ] User work preserved.
