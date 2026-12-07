# Debugging Guide

- **Related:** `setup.md`, `build.md`, `testing.md`,
  `../architecture/database-schema.md`

## 1. Start with evidence

Before changing code:

```powershell
git status
git diff
flutter --version
flutter analyze
```

Read the full error, including the stack trace and the failing file/line. Do not
guess at a fix or suppress an error to make the output quiet.

## 2. Run modes

```powershell
flutter run -d windows
flutter run -d <android-device>
```

Useful flags:

```powershell
flutter run -d windows --debug
flutter run -d windows --profile
flutter run -d windows --release
flutter run --verbose
```

- Debug enables asserts and hot reload.
- Profile/release reveal performance and build-only issues.
- `--verbose` is for tooling problems, not app logic; it is noisy.

## 3. Hot reload and hot restart

- `r` hot reload, `R` hot restart, `q` quit in the terminal.
- Hot reload preserves state; use hot restart when changing providers,
  database initialization, or constructors.
- A database schema change requires a full restart and, if the schema version
  changed, a migration path. Never rely on hot reload to test migrations.
- If hot reload produces stale state, stop and restart the app.

## 4. DevTools

```powershell
flutter pub global activate devtools
flutter pub global run devtools
```

Or use the DevTools link printed by `flutter run`.

Useful views:

- **Widget Inspector:** layout and widget tree.
- **Performance:** frame times and jank.
- **Memory:** leaks and retained objects.
- **Network:** only relevant if an optional online feature exists; core
  MyLudex flows should show no requests.
- **Logging:** runtime messages.

## 5. Logging

- There is no logging facility yet. Do not scatter `print` through production
  code.
- For temporary diagnosis, use `debugPrint` in debug code and remove it before
  committing.
- Do not log full file contents, poster bytes, personal titles, or absolute
  paths.
- When a logging facility is added, log at boundaries: database open/migrate,
  backup/restore stages, poster copy failures.

## 6. Database debugging

### Locate the database

- Windows: `getApplicationSupportDirectory()` (runtime-resolved; typically
  under `%APPDATA%`).
- Android: app database directory (`getDatabasesPath()`).

Do not hardcode a path in code or docs; print it in a debug-only diagnostic if
needed.

### Inspect safely

1. Close the app so the database is not locked.
2. Copy `myludex.db` to a scratch location.
3. Open the copy with a SQLite browser (for example DB Browser for SQLite) or
   the `sqlite3` CLI.
4. Never edit the live database by hand.
5. Never delete a user's database to "reset" a bug; ask first and back up.

Useful queries:

```sql
PRAGMA user_version;
PRAGMA foreign_keys;
PRAGMA integrity_check;
SELECT name, type FROM sqlite_master ORDER BY type, name;
SELECT COUNT(*) FROM collections;
SELECT COUNT(*) FROM games;
SELECT COUNT(*) FROM games WHERE collectionId IS NULL;
```

`PRAGMA foreign_keys` is per connection; a query from an external tool does not
tell you what the app connection used. Verify enforcement with an actual
delete-and-check test.

### Database test harness

Use `sqflite_common_ffi` with `inMemoryDatabasePath` or a temporary directory.
Do not point tests at the real app database. See `testing.md`.

## 7. Windows-specific issues

| Symptom | Likely cause | Action |
| --- | --- | --- |
| `databaseFactory not initialized` | FFI not initialized | Ensure desktop init runs before database access |
| `sqlite3.dll` missing | FFI packaging/runtime issue | Rebuild; inspect the runner output and plugin registrant |
| File locked | Another process/open handle | Close the app/viewer; use temp-write + rename |
| Window too small/large | Runner default size | Resize for layout testing; do not hardcode sizes in widgets |
| CMake build fails | Toolchain/workload | Repair Visual Studio C++ workload |
| Release-only crash | Missing asset/plugin | Test `flutter run --release` |

## 8. Android-specific issues

| Symptom | Likely cause | Action |
| --- | --- | --- |
| Gradle/JDK error | Incompatible JDK | Use the Android Studio JBR or set `flutter config --jdk-dir` |
| License error | Not accepted | `flutter doctor --android-licenses` |
| Picker returns no path | Content URI / scoped storage | Read bytes from the URI; do not assume a path |
| File not found after restart | Used a cache path | Move to persistent app storage |
| Database missing | App data cleared/uninstalled | Expected; restore from backup |
| Build too slow | First Gradle download | Wait; subsequent builds use cache |
| Emulator storage issue | Emulator config | Test on a physical device for storage behavior |

## 9. State/provider debugging

- Use the Riverpod observer in debug mode when providers are introduced.
- Inspect `AsyncValue` states: loading, data, error with stack trace.
- If a screen does not update, check:
  - the widget uses `ref.watch`, not `ref.read`;
  - the notifier updates state immutably;
  - the provider was invalidated after a mutation;
  - the widget is not holding a stale model.
- If a provider is disposed too early, check `autoDispose` usage and where it is
  watched.
- Do not "fix" stale state by rebuilding the whole app.

## 10. File and image debugging

- Log the logical operation (copy, validate, rename), not the full path.
- Check file existence and size explicitly.
- Use the placeholder on missing/corrupt files; do not let an image error
  bubble up through `build`.
- On Windows, retry a rename if a viewer/antivirus holds the file.
- On Android, verify the chosen URI can be read and copied.

## 11. Backup/restore debugging

- Reproduce with a small synthetic library, not real data.
- Test each stage independently: snapshot, manifest, zip, extract, validate,
  install, reopen.
- Keep the staging and rollback directories until the cause is understood.
- Simulate failures deliberately (corrupt zip, missing manifest, read-only
  destination, interruption).
- Never debug restore against the only copy of a real library.

## 12. Performance debugging

- Measure before optimizing.
- Use DevTools frame timings for jank.
- Avoid loading all rows/posters at once if the library grows.
- Use `const` widgets and avoid rebuilding large trees unnecessarily.
- Decode images at display size where practical.
- Do not add indexes without `EXPLAIN QUERY PLAN` evidence.

## 13. When to stop and ask

Stop and ask the user when:

- A fix requires a schema migration or data deletion.
- A dependency upgrade is proposed.
- The correct product behaviour is ambiguous (score scale, status values,
  deletion semantics).
- A bug only reproduces with the user's real data.
- A platform toolchain is broken in a way that requires installation changes.

## 14. Cleanup before reporting

- Remove temporary logs and debug code.
- Re-run `flutter analyze` and the relevant tests.
- Check `git diff` for unrelated changes.
- Record the actual reproduction, cause, fix, and verification in the task's
  `review.md`.
