# Coding Standards

- **Applies to:** all Dart and configuration changes
- **Related:** `../../AGENTS.md`, `../../lib/AGENTS.md`,
  `../../test/AGENTS.md`, `../architecture/overview.md`

## 1. Formatting and lints

- `dart format` is the formatter. Do not hand-format around it.
- `analysis_options.yaml` includes `package:flutter_lints/flutter.yaml`.
- Do not disable a lint globally to avoid a local fix. If suppression is
  justified, use the narrowest `// ignore:` with a reason.
- Keep files free of trailing whitespace and ensure a final newline.
- The existing code does not currently pass the format check; fix formatting in
  a dedicated, approved change, not as a side effect.

## 2. Naming

| Element | Convention | Example |
| --- | --- | --- |
| File | `lower_snake_case.dart` | `game_repository.dart` |
| Class / enum | `UpperCamelCase` | `GameRepository` |
| Extension | `UpperCamelCase` | `GameX` |
| Function / variable | `lowerCamelCase` | `loadGames` |
| Constant | `lowerCamelCase` or `SCREAMING_SNAKE_CASE` if already local | `defaultScore` |
| Private | leading underscore | `_selectedIndex` |
| Provider | descriptive + `Provider` | `gamesProvider` |
| Notifier | entity + `Notifier` | `GameListNotifier` |
| Test | behaviour description | `detaches games when a collection is deleted` |

Use names that describe domain meaning, not UI mechanics. Prefer
`standaloneGames` over `nullCollectionGames`.

## 3. Imports

- Dart SDK imports first, then package imports, then relative imports, each
  group alphabetized.
- Use `package:myludex/...` for cross-feature imports.
- Use relative imports within the same feature/folder.
- Avoid unused imports; the analyzer will flag them in most cases.
- Do not import `package:flutter/material.dart`; use
  `package:material_ui/material_ui.dart`.
- Do not import `dart:io` in presentation code or models.

## 4. Widgets

- Prefer `StatelessWidget` unless local mutable state is genuinely needed.
- Keep `build` methods short; extract private widgets or methods when a tree
  becomes hard to read.
- Use `const` constructors wherever possible.
- Pass callbacks upward; do not let a child mutate parent state directly.
- Do not perform I/O, database access, or long computation in `build`.
- Handle loading, empty, error, and data states explicitly.
- Provide `Key`s for list items only when identity/reordering requires them.
- Use `MediaQuery`/`LayoutBuilder` for responsive decisions; the existing 800 px
  breakpoint is a local convention, not a universal rule.
- Avoid hardcoded colors outside `AppColors`; add new semantic colors there.
- Use `Theme.of(context)` for typography and spacing where practical.

## 5. State management (Riverpod 3)

- One provider file per feature slice, named `*_providers.dart`.
- Use `Provider` for dependencies (repository, storage, clock).
- Use `AsyncNotifier` for async list/detail state and `Notifier` for synchronous
  state.
- Expose immutable state. Do not mutate a list/model in place.
- Keep business rules in the notifier/service, not in the widget.
- Use `ref.watch` for state the UI renders and `ref.read` for actions.
- Guard async work after disposal.
- Invalidate/refresh affected providers after mutations.
- Do not create a provider per widget for ephemeral UI state.

Example wiring:

```dart
final databaseProvider = Provider<DatabaseHelper>((ref) {
  return DatabaseHelper.instance;
});

final gameRepositoryProvider = Provider<GameRepository>((ref) {
  return GameRepository(ref.watch(databaseProvider));
});

final gamesProvider = AsyncNotifierProvider<GamesNotifier, List<GameModel>>(
  GamesNotifier.new,
);
```

The names above are illustrative; match the actual implementation when it
exists.

## 6. Models

- Use `final` fields and a `const` constructor when possible.
- Keep models free of Flutter, Riverpod, `sqflite`, and `dart:io`.
- Implement `toMap`/`fromMap` explicitly; do not use reflection.
- Be strict about types when reading rows. Do not cast blindly; validate.
- Add `==`/`hashCode` when models are used as provider keys or compared in
  tests. Today they do not implement equality.
- Handle nullable fields explicitly.
- Do not use `copyWith` as the only way to clear a value. Add named methods
  such as `clearPoster()` or `detachFromCollection()`.
- Keep serialization keys in one place (constants) once the schema grows.

## 7. Null safety and errors

- Avoid `!` unless the invariant is proven locally. Prefer early returns.
- Distinguish "absent" (`null`) from "empty" (`''`, `0`).
- Catch specific exceptions where possible.
- Do not catch `Object` and ignore it. Log and rethrow or convert.
- Convert storage/platform exceptions at the repository boundary into a small
  app error type when the UI needs to react.
- User-facing errors should be actionable and free of stack traces.
- Never expose absolute paths or personal data in error messages.

## 8. Asynchronous code

- Use `async`/`await`; avoid raw `.then` chains.
- Do not leave unawaited futures. If intentional, mark with `unawaited` and
  explain.
- Use `Future.wait` for independent parallel work when appropriate.
- Guard against setState/ref use after dispose.
- Provide cancellation or stale-result handling for search.
- Use timeouts only for I/O that can genuinely hang; do not mask bugs.

## 9. SQL and persistence

- Parameterize all values: `where: 'collectionId = ?', whereArgs: [id]`.
- Never concatenate user input into SQL.
- Wrap multi-statement writes in `db.transaction`.
- Use `ConflictAlgorithm` deliberately; do not silently replace rows.
- Map rows to models in the repository, not in providers/widgets.
- Keep schema creation/migration in dedicated functions so they can be tested.
- Enable foreign keys in `onConfigure`.
- Do not open a second database connection ad hoc.

## 10. File I/O

- Use `path` and `path_provider`.
- Write to a temp file and rename into place for atomic replacement.
- Close file handles; avoid holding locks.
- Validate untrusted archives and images.
- Handle missing files as a normal state, not an exception in the UI.
- Do not use the cache directory for user data.

## 11. Comments and documentation

- Comments explain *why*, trade-offs, and non-obvious invariants.
- Public APIs that are not self-explanatory get a short doc comment.
- Do not comment every line or restate the code.
- Do not leave commented-out code, `TODO` without an owner/issue, or debug
  prints.
- Update the relevant `docs/` file when behaviour or architecture changes.

## 12. Tests

- Test behaviour, not private implementation.
- One logical assertion group per test.
- Use descriptive test names.
- Keep tests deterministic and isolated.
- Add a regression test for every bug fix.
- Do not weaken a test to make a build pass.

## 13. Dependencies

- Prefer the SDK and existing packages.
- A new dependency needs a concrete need, both-platform support, maintenance
  health, and a note in the task/ADR.
- Do not upgrade packages as part of unrelated work.
- Do not add a package that duplicates an existing capability without a reason.

## 14. Commit and change hygiene

- One concern per change.
- Do not mix formatting, renaming, and behaviour changes.
- Preserve user changes; inspect `git diff` before editing.
- Do not commit build output, local SDK paths, or secrets.
- Reference the task ID in the commit message when the workflow is in use.
- Report actual validation results, including failures.

## 15. UI text and localization

- The current shell uses Turkish literals.
- Do not add a second localization mechanism ad hoc.
- New user-facing strings should be centralized once a localization decision is
  recorded.
- Avoid concatenating sentences from fragments; use full messages with
  placeholders.
- Format scores/dates with a deliberate locale policy.

## 16. Review checklist

- [ ] Naming and file placement match the conventions.
- [ ] No SQL or file I/O in widgets/providers.
- [ ] Nullable fields round-trip correctly.
- [ ] Error and loading states are handled.
- [ ] Tests cover the new behaviour and edge cases.
- [ ] Formatting and analysis pass for touched code.
- [ ] Documentation is updated.
- [ ] No unrelated changes or user work were modified.
