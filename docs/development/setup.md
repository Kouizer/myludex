# Development Setup

- **Verified environment:** 2026-12-07
- **Related:** `build.md`, `debugging.md`, `../quality/quality-gates.md`

## 1. Prerequisites

| Tool | Required | Verified version |
| --- | --- | --- |
| Flutter SDK | Stable, supporting Dart 3.14 | 3.50.0 |
| Dart | Bundled with Flutter | 3.14.0 |
| Git | Any recent | Present |
| Windows C++ toolchain | Visual Studio with "Desktop development with C++" | VS Community 2026 18.12.1 |
| Windows SDK | Required by the Windows runner | 10.0.26100.0 |
| Android SDK | Required for Android builds | SDK 36.0.0 |
| JDK | Compatible with the Android Gradle setup | Java 25.0.4 (Android Studio JBR) |
| Android licenses | Accepted | Yes |

Web/Chrome is not required and is not a target. iOS/macOS/Linux are not targets.

## 2. First-time setup

From the repository root in PowerShell:

```powershell
flutter --version
flutter doctor -v
flutter pub get
```

`flutter doctor -v` must show a working Windows toolchain and Android toolchain
for this project. A missing Chrome warning is irrelevant to MyLudex.

Do not run `flutter pub upgrade` as part of setup. The repository uses
`pubspec.lock` to keep a reproducible dependency set. Upgrades require an
approved task and a validation pass.

## 3. Open the project

- **VS Code / Cursor:** open the repository root. The Flutter and Dart
  extensions are recommended.
- **Android Studio / IntelliJ:** open the repository root as a Flutter project.
- **CLI only:** all standard Flutter commands work from the root.

The project uses `package:material_ui/material_ui.dart`, not
`package:flutter/material.dart`. Imports that assume the SDK Material path will
fail analysis; use the existing convention.

## 4. Run the app

```powershell
flutter devices
flutter run -d windows
```

For Android, start an emulator or connect a device, then:

```powershell
flutter devices
flutter run -d <device-id>
```

The app currently opens to the navigation shell. It does not open the database
until a future feature accesses `DatabaseHelper`.

## 5. Database location

The app uses `myludex.db`:

- **Windows:** under `getApplicationSupportDirectory()` (typically
  `%APPDATA%\<app>\...`; resolve it at runtime, do not hardcode).
- **Android:** under the app's database directory (`getDatabasesPath()`).

To inspect or reset local data during development:

1. Close the app.
2. Locate the directory using the platform conventions.
3. Back up the file before deleting it.
4. Never delete a user's real library to "fix" a test.

Do not commit database files.

## 6. Platform setup notes

### Windows

- Install the Visual Studio "Desktop development with C++" workload.
- The runner expects CMake and the Windows SDK.
- Build output is under `build\windows\x64\runner\`.
- If CMake cannot find the toolchain, open the "x64 Native Tools Command
  Prompt" or repair the Visual Studio installation.

### Android

- Install Android SDK platform/build tools and accept licenses with
  `flutter doctor --android-licenses`.
- The app ID is `com.myludex.myludex`.
- The Android build targets Java 17 bytecode via Gradle. A compatible JDK is
  required.
- Release builds currently use the debug signing config (a release blocker, not
  a setup issue).

## 7. Verification after setup

```powershell
dart format --output=none --set-exit-if-changed .
flutter analyze
flutter test
```

Expected at the current baseline:

- format check **fails** on pre-existing files (do not reformat user work
  without approval),
- analyze passes,
- test fails because no tests exist.

These are known baseline issues tracked in `../PROJECT.md` and
`../quality/quality-gates.md`. Do not report a green setup until they are
resolved.

## 8. Common setup problems

| Symptom | Likely cause | Action |
| --- | --- | --- |
| `flutter` not recognized | SDK not on PATH | Add `C:\src\flutter\bin` or the local SDK path |
| Windows build cannot find CMake/VS | Missing C++ workload | Install it in Visual Studio Installer |
| Android license error | Licenses not accepted | `flutter doctor --android-licenses` |
| Gradle/JDK mismatch | Incompatible JDK | Use the Android Studio JBR or set `flutter config --jdk-dir` |
| `sqflite` fails on Windows | FFI not initialized | Ensure `main.dart` initializes FFI on desktop |
| Material import errors | Using `package:flutter/material.dart` | Use `package:material_ui/material_ui.dart` |
| Pub resolve fails | Network/pub cache | Check connectivity and `flutter pub get` output |

## 9. Repository conventions

- Read `AGENTS.md` and the nearest scoped `AGENTS.md` before editing.
- Preserve uncommitted user work (`lib/main.dart`, `lib/screens/`).
- Do not add dependencies without justification.
- Do not change the schema without a migration.
- Use the task workflow for non-trivial work.

## 10. What not to do

- Do not commit `.dart_tool/`, `build/`, `.idea/`, or local SDK paths.
- Do not edit `windows/flutter/ephemeral/` files.
- Do not edit generated plugin registrants by hand.
- Do not run destructive database commands against a real library.
- Do not "fix" formatting by rewriting unrelated files in the same change.
