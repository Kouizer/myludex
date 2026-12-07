# Folder Structure

- **Status:** current tree verified 2026-12-07; target tree is a plan
- **Related:** `overview.md`, `../development/coding-standards.md`

## 1. Current repository tree

```text
myludex/
├── AGENTS.md
├── README.md
├── analysis_options.yaml
├── pubspec.yaml
├── pubspec.lock
├── .gitignore
├── .metadata
├── assets/
│   └── images/
│       └── placeholder_poster.png
├── android/                     # standard Flutter Android host
├── windows/                     # standard Flutter Windows host
├── lib/
│   ├── main.dart
│   ├── core/
│   │   ├── constants/
│   │   │   └── app_colors.dart
│   │   └── database/
│   │       └── database_helper.dart
│   ├── models/
│   │   ├── collection_model.dart
│   │   └── game_model.dart
│   └── screens/
│       ├── all_games_screen.dart
│       ├── collections_screen.dart
│       ├── main_navigation_screen.dart
│       └── settings_screen.dart
├── test/
│   └── widget_test.dart         # empty placeholder
├── docs/                        # engineering documentation (added)
├── tasks/                       # task workflow (added)
└── .opencode/
    └── skills/                  # project skills (added)
```

`lib/screens/` is currently untracked user work. Do not move it as part of an
unrelated task.

## 2. Target feature-oriented tree

The target is a pragmatic layered structure, not a full Clean Architecture
scaffold. Folders appear only when their feature exists.

```text
lib/
├── main.dart                    # composition root: bindings, FFI, ProviderScope
├── app/
│   ├── app.dart                 # MyLudexApp / MaterialApp
│   ├── theme/
│   │   └── app_theme.dart
│   └── navigation/
│       └── main_navigation_screen.dart
├── core/
│   ├── constants/
│   │   └── app_colors.dart
│   ├── database/
│   │   ├── database_helper.dart # open/configure/migrate/close only
│   │   ├── migrations.dart      # ordered migrations
│   │   └── schema.dart          # table/column constants
│   ├── errors/
│   │   └── app_exception.dart
│   ├── logging/
│   │   └── app_logger.dart
│   ├── storage/
│   │   └── app_paths.dart       # DB and poster directories
│   └── utils/
│       └── ...
├── features/
│   ├── collections/
│   │   ├── data/
│   │   │   └── collection_repository.dart
│   │   └── presentation/
│   │       ├── collection_list_screen.dart
│   │       ├── collection_form_screen.dart
│   │       └── collection_providers.dart
│   ├── games/
│   │   ├── data/
│   │   │   └── game_repository.dart
│   │   └── presentation/
│   │       ├── game_list_screen.dart
│   │       ├── game_form_screen.dart
│   │       └── game_providers.dart
│   ├── search/
│   │   └── ...
│   ├── posters/
│   │   ├── data/
│   │   │   └── poster_storage.dart
│   │   └── presentation/
│   │       └── poster_picker.dart
│   └── backup/
│       ├── data/
│       │   ├── backup_archive.dart
│       │   └── restore_service.dart
│       └── presentation/
│           └── backup_settings_screen.dart
├── models/
│   ├── collection_model.dart
│   └── game_model.dart
└── screens/                      # legacy shell; migrate deliberately
```

### Rules

- **Do not pre-create empty folders.** A folder exists because code lives there.
- **Models stay in `lib/models/` for now.** They are shared by collections,
  games, posters, and backup. Move them only with an approved refactor.
- **Repositories are feature-local** unless they are genuinely cross-cutting.
- **One repository per aggregate.** Collection and game persistence are
  separate; a backup service may compose both.
- **No `domain/` folder by default.** Add it only when a rule is shared across
  features or needs isolated unit tests.
- **No barrel files** unless import lists become painful; avoid circular
  exports.
- **Platform-specific code** is isolated in `core/storage` or a small
  `platform/` adapter, not scattered through widgets.
- **Screens vs presentation:** new feature UI belongs under
  `features/<name>/presentation/`. `lib/screens/` is the existing shell and may
  remain until a deliberate migration.

## 3. Import rules

- Use package imports for cross-feature/shared code:
  `import 'package:myludex/models/game_model.dart';`
- Use relative imports inside the same feature/folder.
- Presentation may import models, providers, and repositories.
- Repositories may import models, database helpers, and core utilities.
- Core must not import features.
- Models must not import Flutter widgets, Riverpod, `sqflite`, or `dart:io`.
- Tests import the package under test, never reach into private state.

## 4. File naming

| Kind | Convention | Example |
| --- | --- | --- |
| Screen | `*_screen.dart` | `collection_list_screen.dart` |
| Widget | `*_widget.dart` or descriptive | `score_badge.dart` |
| Provider | `*_providers.dart` | `collection_providers.dart` |
| Repository | `*_repository.dart` | `game_repository.dart` |
| Service | `*_service.dart` | `restore_service.dart` |
| Model | `*_model.dart` | `game_model.dart` |
| Test | `*_test.dart` | `game_repository_test.dart` |

## 5. Migration policy

When moving existing files:

1. Create a task with an explicit file-move list.
2. Use `git mv` so history is preserved.
3. Update imports in the same commit.
4. Run `flutter analyze`, `flutter test`, and both platform builds.
5. Update this document and any architecture references.
6. Do not combine a move with behaviour changes.

## 6. What not to add

- Empty `domain/`, `usecases/`, `entities/`, `mappers/` trees.
- A service locator alongside Riverpod.
- A second database library.
- Generated code infrastructure before a concrete need.
- Feature folders for unimplemented features.
- A router package for a three-tab shell unless deep linking is required.

## 7. Maintenance

Update this file whenever a folder is added, moved, or removed. The tree should
match reality after every approved structural change.
