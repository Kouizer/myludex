---
name: Testing and Validation
description: Run MyLudex formatting, analysis, tests, database checks, and Windows/Android builds, then report exact results and environmental limitations without overstating confidence.
---

# Testing and Validation

Use this skill after implementation, before review, before moving a task to
completed, and when the user asks whether the project is healthy.

## Principle

A gate result is evidence, not an opinion. Report **Pass**, **Fail**,
**Not run**, or **Blocked** with the exact command and output. Never infer a
pass from related work.

## Command matrix

Run from the repository root. PowerShell does not support `&&`; run commands
separately.

```powershell
dart format --output=none --set-exit-if-changed .
flutter analyze
flutter test
```

Platform-affecting changes:

```powershell
flutter build windows
flutter build apk --debug
```

Focused runs:

```powershell
flutter test test\unit\game_model_test.dart
flutter test test\database
flutter test test\widget
flutter test --coverage
```

Do not use `dart format` without `--output=none` as a gate; it rewrites files.

## Workflow

### 1. Establish scope and baseline

- What changed?
- Which gates are required by `docs/quality/quality-gates.md`?
- Is the working tree clean or does it contain user work?
- What was the baseline result before the change?

### 2. Run gates in order

1. Format check.
2. Analyze.
3. Tests (focused first, then full).
4. Database tests if persistence changed.
5. Platform builds if platform-affecting.
6. Manual smoke test if user-visible.

### 3. Interpret results

- Any nonzero exit code is a failure.
- "No tests ran" is a failure.
- A build failure is a failure even if analyze passes.
- A skipped gate is "not run", not "pass".
- A warning introduced by the change is a finding.
- Distinguish a pre-existing failure from a regression. Re-run the baseline on
  an untouched tree only if safe; otherwise cite the recorded baseline.

### 4. Investigate failures

- Read the full error and stack trace.
- Identify the failing test/file/line.
- Determine whether it is code, test, environment, or flaky.
- Do not change assertions to match broken behavior.
- Do not suppress lints to make analyze green.
- Fix the cause or report it as blocked.

### 5. Platform validation

- **Windows:** `flutter build windows`; run the app if the flow is user-visible.
- **Android:** `flutter build apk --debug`; run on a device/emulator for storage
  or picker behavior. Build success does not prove runtime.
- Record the device, OS version, and build mode.
- If the toolchain is missing (for example NDK), record the exact package and
  version. Do not call it a pass.

### 6. Database validation

- Use `sqflite_common_ffi` and a temporary/in-memory database.
- Verify schema, CRUD, nulls, FK enforcement, transactions, and migrations.
- Verify `PRAGMA foreign_keys` behavior with an actual delete/insert cycle.
- Never run tests against the user's real database.
- If a required test cannot run, say so.

### 7. Manual smoke test

For user-visible changes, verify:

- launch,
- the changed flow,
- one adjacent flow,
- restart persistence for data changes,
- empty/loading/error states,
- both narrow and wide layouts,
- both platforms where applicable.

### 8. Record evidence

Use this format in `review.md`:

```text
Command: flutter test
Date: 2026-12-07
Result: PASS | FAIL | NOT RUN | BLOCKED
Output: <summary or failing test names>
Notes: <environment, device, limitation>
```

## Current baseline (2026-12-07)

- `dart format --output=none --set-exit-if-changed .` — **FAIL** (10 files).
- `flutter analyze` — **PASS**.
- `flutter test` — **FAIL** (no tests).
- `flutter build windows` — **PASS**.
- `flutter build apk --debug` — **BLOCKED** by missing NDK `28.2.13676358`
  (environment; see quality gates).

Do not describe the repository as green until the first three are resolved.

## Environmental limitations

- No CI.
- Android runtime device not confirmed.
- Web/Chrome not available and not a target.
- Database runtime behavior may be unverified.
- Build results can change with SDK/toolchain updates.

## Guardrails

- Do not modify application code just to make a gate pass unless the task is to
  fix that gate.
- Do not run destructive database commands.
- Do not use the real user library as test data.
- Do not claim a platform works from an analyze result.
- Do not hide failures in a summary; report them plainly.

## Output format

```markdown
# Validation: <task/change>
- Date / branch / commit
- Scope

## Gate results
| Gate | Command | Result | Evidence |
| --- | --- | --- | --- |

## Failures
- ...

## Environment limitations
- ...

## Verdict
- Ready for review? Yes/No
- Blocking issues: ...
```
