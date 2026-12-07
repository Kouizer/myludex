# Cross-Platform Compatibility

- **Targets:** Windows desktop, Android
- **Verified environment:** Flutter 3.50.0, Dart 3.14.0, Windows 11 24H2,
  Android SDK 36.0.0
- **Related:** `../development/build.md`, `database-schema.md`, `backup-system.md`

## 1. Supported platforms

| Platform | Platform folder | Status |
| --- | --- | --- |
| Windows x64 | `windows/` | Present; build verification recorded in quality gates |
| Android | `android/` | Present; build verification recorded in quality gates |
| Linux | none | Not targeted; `main.dart` contains a Linux FFI branch but no host folder |
| iOS / macOS / Web | none | Not targeted |

Do not add a platform folder without an explicit product decision.

## 2. Compatibility matrix

| Concern | Windows | Android | Required handling |
| --- | --- | --- | --- |
| SQLite backend | `sqflite_common_ffi` | `sqflite` Android implementation | FFI init only on desktop; keep imports conditional in effect, even though `dart:io` is shared |
| Database directory | `getApplicationSupportDirectory()` | `getDatabasesPath()` | Resolve at runtime behind one path abstraction |
| Poster directory | App support directory child | App support/documents directory child | Persistent, app-owned; never cache |
| File picker | Native Windows dialog via `file_picker` | Android document picker | Handle cancel and null path/URI |
| File paths | Backslashes common; drive letters | POSIX-like app paths; content URIs possible | Use `package:path`; never hardcode separators |
| File replacement | Open files can block rename/delete | Similar, plus scoped-storage rules | Close handles; write temp then rename; handle retry |
| Permissions | Filesystem access generally available | Scoped storage / manifest permissions | Request minimum; use picker results |
| Build tool | CMake + Visual Studio C++ desktop workload | Gradle + Android SDK/JDK 17 target | Validate both after plugin changes |
| Window management | 1280x720 default runner window | Mobile app lifecycle | Responsive layout at 800 px boundary |
| Keyboard/mouse | Expected | Touch only | Do not require hover or right-click for core actions |
| Fonts | System fonts | System fonts | Bundle custom fonts if visual identity requires them |

## 3. Database path differences

Current implementation:

```dart
Future<String> _getDatabasesPath() async {
  if (Platform.isWindows || Platform.isLinux) {
    final appSupportDir = await getApplicationSupportDirectory();
    return appSupportDir.path;
  } else {
    return await getDatabasesPath();
  }
}
```

Implications:

- Windows data lives under the application support directory, not next to the
  executable. Uninstalling/reinstalling should not be assumed to delete it.
- Android data lives in the app's database directory and is removed when the app
  data is cleared or the app is uninstalled.
- The two locations have different backup/export behaviour. The in-app backup
  must be the portable path, not a manual file copy.
- Tests must not use either real location; use a temporary directory and
  `sqflite_common_ffi`.

## 4. SQLite/FFI differences

- On Windows, `sqfliteFfiInit()` and
  `databaseFactory = databaseFactoryFfi` are required before opening a
  database. The current `main.dart` does this for Windows and Linux.
- On Android, the platform `sqflite` implementation is used; do not call FFI
  initialization there.
- The FFI path loads a native SQLite library. Packaging, architecture (x64),
  and Visual Studio runtime dependencies can affect release builds.
- Android uses the device's SQLite version. Do not rely on very new SQLite
  features unless the minimum API level guarantees them. Verify any feature
  (for example `VACUUM INTO` or strict tables) on the lowest supported Android
  version.
- Date/time storage is text; SQLite has no native date type on either platform.

## 5. File picker and storage

`file_picker` 13.5.0 is declared but unused. When implementing posters and
backup:

- **Open:** handle `null` (user canceled), multiple files if allowed, and
  unreadable files.
- **Save:** use a save dialog on Windows; on Android, respect the returned URI
  or copy into app storage. Do not assume a raw path exists.
- **Copy immediately:** do not keep a picker path as long-term state. Copy
  bytes into app-owned storage.
- **Validate:** extension and decoded image format; enforce size limits.
- **Permissions:** prefer picker-mediated access over broad storage
  permissions.
- **Display:** `Image.file` works with app-owned paths; for content URIs, read
  bytes first.

## 6. Poster storage

- Use a single app-owned directory resolved through `path_provider`.
- Store a filename in SQLite, never a path.
- Use forward-slash-independent filename composition via `package:path`.
- Windows is case-insensitive; Android is typically case-sensitive. Treat
  filenames as case-sensitive identifiers and generate lowercase UUID names.
- Replace files using temp-write + rename. On Windows, retry briefly if a
  viewer or antivirus holds the file.
- Do not assume a file remains present; missing posters fall back to the
  bundled placeholder.

## 7. Backup/restore differences

- Use forward slashes inside ZIP entries on both platforms.
- Windows may lock open files; close the database before replacing it.
- Android may require copying the archive into app storage before extraction.
- Free-space checks are platform-specific; at minimum handle write failures
  gracefully.
- Test restore on both platforms before release; a Windows-only success is not
  sufficient.

## 8. UI/layout differences

- The shell switches to `NavigationRail` at width >= 800 and uses
  `BottomNavigationBar` below that.
- Test at narrow phone widths and at desktop window sizes, including resized
  windows.
- Avoid hover-only affordances; support touch and keyboard.
- Use `SafeArea` where Android system insets apply.
- Respect text scaling and long titles; do not hardcode heights for lists.
- Desktop windows can be resized to very small sizes; provide a sensible
  minimum or scrollable layouts.

## 9. Build and toolchain

Verified commands:

```powershell
flutter build windows
flutter build apk --debug
```

- Windows requires Visual Studio with the Desktop development with C++ workload
  and a Windows SDK.
- Android requires the Android SDK, accepted licenses, and a compatible JDK.
  The project targets Java 17 bytecode via Gradle.
- A successful `flutter analyze` does not prove either build works.
- Record exact results and timestamps in `docs/quality/quality-gates.md`.

## 10. Platform change checklist

Before merging a change that touches platform behaviour:

- [ ] Does it use `path`/`path_provider` instead of manual paths?
- [ ] Does it behave correctly when a file is missing or unreadable?
- [ ] Does it work when the database is closed and reopened?
- [ ] Does it avoid FFI initialization on Android?
- [ ] Does it handle picker cancellation and null results?
- [ ] Does it avoid broad storage permissions?
- [ ] Does it keep poster references relative?
- [ ] Was `flutter build windows` run?
- [ ] Was `flutter build apk --debug` run?
- [ ] Was the relevant flow exercised on both platforms (or the limitation
      recorded)?

## 11. Known limitations

- No runtime verification of the database on either platform has been recorded
  yet.
- No poster or backup implementation exists, so scoped-storage behaviour is
  unproven.
- Linux is referenced in code but is not a supported target.
- Chrome/web tooling is unavailable on the current host; web is not a target.
- Emulator availability is not guaranteed. Physical Android device testing may
  be required for file-picker and storage behaviour.
