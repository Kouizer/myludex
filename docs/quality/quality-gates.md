# Quality Gates

- **Verified:** 2026-12-07
- **Related:** `../development/testing.md`, `testing-strategy.md`,
  `release-checklist.md`, `../development/build.md`

## 1. Principle

A task is not complete because code was written. It is complete when the
relevant gates have been executed and their actual results are recorded.

A gate can be:

- **Pass** — command executed successfully.
- **Fail** — command executed and returned a failure.
- **Not run** — deliberately skipped; state why.
- **Blocked** — environment/tooling prevents execution; state why.

Never report "pass" for a gate that was not run. A static analysis pass does not
imply a test or build pass.

## 2. Gates

### G0 — Scope and task record

- The request and scope are understood.
- A task exists for non-trivial work (`tasks/active/<id>/task.md`).
- The plan lists affected files and acceptance criteria.
- Significant architecture/schema changes have approval.

**Applies to:** all non-trivial work.

### G1 — Formatting

```powershell
dart format --output=none --set-exit-if-changed .
```

- Must report zero changed files.
- Do not rewrite unrelated user files to satisfy this gate; scope the command
  to changed files while the baseline is being cleaned up:

```powershell
dart format --output=none --set-exit-if-changed lib\features\collections
```

**Applies to:** all Dart changes.

### G2 — Static analysis

```powershell
flutter analyze
```

- Must report "No issues found!" for the repository, or at minimum no issues in
  changed code with pre-existing issues documented.
- New warnings are failures unless justified and recorded.

**Applies to:** all Dart changes.

### G3 — Tests

```powershell
flutter test
```

- Must run real tests and exit 0.
- New behaviour needs tests; bug fixes need regression tests.
- An empty suite is a failure, not a pass.
- Database changes need database tests.
- UI changes need widget tests where practical.

**Applies to:** all logic, data, and UI changes.

### G4 — Platform builds

```powershell
flutter build windows
flutter build apk --debug
```

- Required for changes touching platform config, plugins, storage, FFI, assets,
  navigation shell, or release metadata.
- Record the exact command and outcome.
- A build failure is a failure even if analysis passes.

**Applies to:** platform-affecting changes and release candidates.

### G5 — Manual smoke test

- Launch on Windows and Android (or the affected platform).
- Verify the changed flow and one adjacent flow.
- Check restart persistence for data changes.
- Check empty/loading/error states.
- Record device/emulator and OS version.

**Applies to:** user-visible features and release candidates.

### G6 — Documentation and task evidence

- Update relevant `docs/` files.
- Update `tasks/todo.md` and `tasks/roadmap.md`.
- Record commands, outputs, and limitations in the task's `review.md`.
- Record a lesson if something non-obvious was learned.

**Applies to:** all tasks.

### G7 — Code review

- Review correctness, architecture, data integrity, error handling, tests, and
  scope.
- No unresolved high-severity findings.
- Review evidence is stored in the task's `review.md`.

**Applies to:** all non-trivial work.

## 3. Gate matrix by change type

| Change | G0 | G1 | G2 | G3 | G4 | G5 | G6 | G7 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| Documentation only | Optional | No | No | No | No | No | Yes | Optional |
| Typo/one-line fix | Optional | Yes | Yes | Relevant | No | No | Yes | Optional |
| Pure Dart logic | Yes | Yes | Yes | Yes | Recommended | Recommended | Yes | Yes |
| UI change | Yes | Yes | Yes | Widget tests | Yes | Yes | Yes | Yes |
| Database/schema | Yes | Yes | Yes | DB tests | Yes | Yes | Yes | Yes |
| Poster/storage | Yes | Yes | Yes | Unit + widget | Yes | Yes | Yes | Yes |
| Backup/restore | Yes | Yes | Yes | Strong integration | Yes | Yes | Yes | Yes |
| Release candidate | Yes | Yes | Yes | Full suite | Both | Both | Yes | Yes |

## 4. Baseline results (2026-12-07)

These are the actual results on the current working tree before any application
feature work. They are **not** a green baseline.

| Gate | Command | Result | Evidence |
| --- | --- | --- | --- |
| G1 | `dart format --output=none --set-exit-if-changed .` | **Fail (exit 1)** | "Formatted 10 files (10 changed)"; no files rewritten |
| G2 | `flutter analyze` | **Pass** | "No issues found!" (36.6s) |
| G3 | `flutter test` | **Fail (exit 1)** | "No tests ran. No tests were found." |
| G4 Windows | `flutter build windows` | **Pass** | "Built build\windows\x64\runner\Release\myludex.exe" (62.9s) |
| G4 Android | `flutter build apk --debug` | **Fail / blocked (exit 1)** | Missing NDK `28.2.13676358`; see log below |

### Infrastructure verification log

| Date | Command | Result | Notes |
| --- | --- | --- | --- |
| 2026-12-07 | `flutter build windows` | Pass | Release build succeeded in 62.9s; no source changes were made for the build |
| 2026-12-07 | `flutter build apk --debug` | Fail / blocked | `Android sdkmanager did not install NDK 28.2.13676358 into C:\Users\Enes\AppData\Local\Android\sdk`; Gradle `assembleDebug` exited 1 |

Android failure detail:

```text
Package ndk not found.
Package 28.2.13676358 not found.

FAILURE: Build failed with an exception.
* Where:
Build file 'C:\app\myludex\android\build.gradle.kts' line: 19
* What went wrong:
A problem occurred configuring project ':app'.
> Android sdkmanager did not install NDK 28.2.13676358 into C:\Users\Enes\AppData\Local\Android\sdk.
```

This is an environment/toolchain blocker, not a source-code failure. Resolve it
before claiming Android build readiness. Do not change `ndkVersion` casually;
verify plugin compatibility first.

> Do not mark Android green until the command exits 0.

## 5. Definition of a green baseline

The M0 exit target:

M0-003 covers model and widget tests; M0-004 covers the SQLite schema test.
Foreign-key enforcement is an M1 concern.

- [ ] G1 passes for all Dart files.
- [ ] G2 passes.
- [ ] G3 passes with meaningful tests (not an empty suite).
- [ ] G4 passes on Windows.
- [ ] G4 passes on Android.
- [ ] Baseline database test opens the schema and verifies table creation
      (foreign-key enforcement and deletion behaviour belong to M1).
- [ ] Results are recorded with dates and commands.
- [ ] `tasks/todo.md` reflects remaining debt.

Until then, describe the repository as "analyze-clean, test-red, format-red".

## 6. Environmental limitations

Honest constraints observed on the current host:

- Chrome/web tooling is unavailable; web is not a target.
- Only Windows and Android platform folders exist.
- Android emulator/physical device availability was not confirmed during
  infrastructure setup; build success does not prove runtime behavior.
- No CI service is configured; gates are run locally by the agent/developer.
- The database has not been exercised at runtime; only static inspection was
  performed.
- Formatting failures are pre-existing and intentionally not auto-fixed during
  infrastructure setup to avoid modifying user work.

## 7. Recording results

Use this format in a task's `review.md`:

```text
Command: flutter test
Date: 2026-12-07
Result: FAIL
Output: 00:03 +0 -1: Some tests failed. (example)
Notes: repository_provider_test.dart: expected ... 
```

Include the full failing test name and a short reason. Do not paste secrets or
personal data.

## 8. Gate enforcement

- A task cannot move to `tasks/completed/` with a failing gate, unless the
  failure is explicitly accepted by the user and recorded.
- Do not merge/commit a change that fails G1/G2 for touched files.
- Do not claim a release candidate without both platform builds and a manual
  smoke test.
- If a gate is blocked by the environment, record the block and do not
  substitute a weaker check silently.
