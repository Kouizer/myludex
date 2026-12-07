# Build Guide

- **Targets:** Windows desktop, Android
- **Related:** `setup.md`, `../quality/quality-gates.md`,
  `../architecture/cross-platform-compatibility.md`

## 1. Pre-build checks

```powershell
git status
flutter --version
flutter pub get
flutter analyze
```

- Confirm you are not about to build over unrelated user changes.
- `flutter pub get` must succeed.
- Analyze must be clean for changed code. The existing baseline passes analyze.
- Do not run `flutter pub upgrade`; dependency changes require a task.

## 2. Windows build

### Debug

```powershell
flutter build windows
```

The default build mode for `flutter build windows` is release. For a debug
build:

```powershell
flutter build windows --debug
```

### Run

```powershell
flutter run -d windows
```

### Output

```text
build\windows\x64\runner\Release\myludex.exe
build\windows\x64\runner\Debug\myludex.exe
```

The exact directory can vary with architecture and Flutter version. Use the
path printed by the command.

### Requirements

- Visual Studio with the Desktop development with C++ workload.
- Windows SDK.
- CMake (bundled with the Flutter Windows toolchain).
- The FFI SQLite library must be packaged correctly for release.

### Common failures

| Failure | Action |
| --- | --- |
| CMake/Visual Studio not found | Install the C++ workload; use a developer prompt |
| Missing DLL at runtime | Check FFI/SQLite packaging and plugin registration |
| Build fails only in release | Test both debug and release; inspect CMake output |
| Antivirus locks files | Retry or exclude the build directory |

## 3. Android build

### Debug APK

```powershell
flutter build apk --debug
```

### Release APK / App Bundle

```powershell
flutter build apk --release
flutter build appbundle --release
```

**Current blocker:** `android/app/build.gradle.kts` uses
`signingConfig = signingConfigs.getByName("debug")` for release. Do not ship a
release build until a real signing configuration is added and documented.

### Output

```text
build\app\outputs\flutter-apk\app-debug.apk
build\app\outputs\flutter-apk\app-release.apk
build\app\outputs\bundle\release\app-release.aab
```

### Run on a device

```powershell
flutter devices
flutter run -d <device-id>
```

### Requirements

- Android SDK and accepted licenses.
- Compatible JDK.
- Gradle can download dependencies on the first build; subsequent builds work
  offline if the cache is populated.

### Common failures

| Failure | Action |
| --- | --- |
| SDK/licenses missing | `flutter doctor --android-licenses` |
| JDK mismatch | Set `flutter config --jdk-dir` or use the Android Studio JBR |
| Gradle download failure | Check network/proxy; retry |
| `minSdk`/plugin incompatibility | Inspect the plugin requirements before changing config |
| Release signing error | Add a real signing config (release task) |

## 4. Validation matrix

Run before declaring a platform-affecting task complete:

| Change type | `flutter analyze` | `flutter test` | Windows build | Android build | Manual run |
| --- | --- | --- | --- | --- | --- |
| Docs only | Optional | No | No | No | No |
| Dart logic | Yes | Yes | Recommended | Recommended | Recommended |
| Widget/UI | Yes | Yes (widget tests) | Yes | Yes | Yes |
| Database/schema | Yes | Yes (DB tests) | Yes | Yes | Yes |
| Storage/FFI/plugins | Yes | Yes | Yes | Yes | Yes |
| Platform config | Yes | Yes | Yes | Yes | Yes |

A successful analyze does not prove a build. A successful build does not prove
the feature works.

## 5. Build hygiene

```powershell
flutter clean
flutter pub get
```

Use `flutter clean` only when diagnosing stale artifacts; it deletes generated
build output. It does not delete source or the user's database.

Do not commit:

- `build/`
- `.dart_tool/`
- `.flutter-plugins-dependencies`
- IDE metadata
- local SDK paths (`android/local.properties` is ignored)

## 6. Build status log

Record actual results in `../quality/quality-gates.md` with the command, date,
and outcome. At the time this document was written, the baseline had not
recorded platform build results; the infrastructure verification run is the
first recorded attempt.

| Date | Command | Result | Notes |
| --- | --- | --- | --- |
| 2026-12-07 | `flutter build windows` | **Pass** | Release build, 62.9s |
| 2026-12-07 | `flutter build apk --debug` | **Fail / blocked** | Missing NDK `28.2.13676358`; no source error |

## 7. Release build checklist

- [ ] Version bumped in `pubspec.yaml`.
- [ ] Real Android signing config; keystore not committed.
- [ ] Windows product metadata and icon updated.
- [ ] `flutter analyze` clean.
- [ ] `flutter test` passes with real tests.
- [ ] Windows release build succeeds.
- [ ] Android release build succeeds.
- [ ] Manual smoke test on both platforms.
- [ ] Backup/restore verified before release.
- [ ] Release notes prepared.
