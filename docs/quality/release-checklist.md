# Release Checklist

- **Target:** Windows desktop and Android
- **Status:** pre-release; do not ship the current build
- **Related:** `quality-gates.md`, `../development/build.md`,
  `../architecture/backup-system.md`

> The current repository is an early foundation. It has no feature workflows,
> no tests, no release signing, and default app metadata. This checklist is the
> future release gate, not a statement that a release is ready.

## 1. Scope and versioning

- [ ] Release scope is agreed and listed.
- [ ] All planned features are implemented and documented.
- [ ] Out-of-scope items are explicitly deferred.
- [ ] `pubspec.yaml` version is bumped (semantic version + build number).
- [ ] Database schema version is bumped if the schema changed.
- [ ] Migration from the previous released schema is implemented and tested.
- [ ] Release notes are drafted (features, fixes, known issues, migration
      notes).

## 2. Code quality

- [ ] `dart format --output=none --set-exit-if-changed .` passes.
- [ ] `flutter analyze` reports no issues.
- [ ] `flutter test` passes with meaningful tests.
- [ ] No skipped/disabled tests without a recorded reason.
- [ ] No debug prints, temporary logging, or commented-out code.
- [ ] No unresolved high-severity code review findings.
- [ ] Dependencies are reviewed; no unused or unjustified packages added for
      the release.
- [ ] No dependency upgrades were mixed into the release without validation.

## 3. Data integrity

- [ ] Foreign keys are enabled and tested.
- [ ] Migrations run on a copy of a real v1 database.
- [ ] Transactions cover multi-step writes.
- [ ] Standalone games (`collectionId = null`) survive create/edit/restore.
- [ ] Deleting a collection keeps its games.
- [ ] Collection scores are independent from game averages (tested).
- [ ] Nullable fields can be cleared, not only set.
- [ ] Poster references are filenames, not absolute paths.
- [ ] Missing/corrupt posters fall back to the placeholder.
- [ ] Orphan cleanup is explicit and tested.

## 4. Backup and restore

- [ ] Backup export works with an empty library.
- [ ] Backup export works with collections, games, standalone games, and
      posters.
- [ ] Backup includes a versioned manifest.
- [ ] Backup verifies the archive before reporting success.
- [ ] Restore validates the archive before touching live data.
- [ ] Restore replaces the library and refreshes the UI.
- [ ] Corrupt archive is rejected; live library unchanged.
- [ ] Future schema is rejected with a clear message.
- [ ] Missing posters warn but do not abort.
- [ ] Cancellation before install leaves the library unchanged.
- [ ] Simulated install failure rolls back to the previous library.
- [ ] Backup/restore verified on Windows and Android.
- [ ] Cross-platform restore (Windows backup -> Android, and vice versa) is
      verified.

## 5. Platform builds

### Windows

- [ ] `flutter build windows` succeeds.
- [ ] Release executable launches on a clean machine/profile.
- [ ] App icon and product metadata are correct.
- [ ] Window title and default size are correct.
- [ ] FFI SQLite runtime is packaged and loads.
- [ ] File picker works.
- [ ] Poster storage persists across restart.
- [ ] Backup save/open dialogs work.
- [ ] No missing DLL/runtime errors.

### Android

- [ ] `flutter build apk --debug` succeeds.
- [ ] Release build succeeds with a real signing config.
- [ ] App ID, label, icon, and version are correct.
- [ ] Minimum/target SDK are intentional.
- [ ] Install and launch on a physical device or representative emulator.
- [ ] File picker works with scoped storage.
- [ ] Poster storage persists across restart.
- [ ] Backup save/open works.
- [ ] Rotation and process death do not lose data.
- [ ] No unnecessary permissions are requested.

## 6. UX and accessibility

- [ ] Empty states for collections and games.
- [ ] Loading states for async screens.
- [ ] Error states with retry for load/save/backup failures.
- [ ] Destructive actions require confirmation.
- [ ] Forms validate inline and keep input on failure.
- [ ] Long titles and notes do not overflow.
- [ ] Text scaling does not break layouts.
- [ ] Keyboard navigation works on Windows.
- [ ] Touch targets are usable on Android.
- [ ] Colours have sufficient contrast; score is not conveyed by colour alone.
- [ ] Desktop and mobile layouts are both tested at multiple sizes.
- [ ] Turkish characters render correctly.

## 7. Offline and privacy

- [ ] Core workflows pass with the network disabled.
- [ ] No account/sign-in is required.
- [ ] No analytics/telemetry is sent by default.
- [ ] No optional online feature is required for core use.
- [ ] Backup files are local; nothing is uploaded.
- [ ] No personal data appears in logs.

## 8. Security and safety

- [ ] SQL uses parameters.
- [ ] Archive extraction prevents path traversal and zip bombs.
- [ ] Image inputs are validated and size-limited.
- [ ] No secrets, keystores, or signing passwords are committed.
- [ ] File paths are not leaked in user-facing errors.
- [ ] Database files are not committed.
- [ ] Release signing keys are stored securely.

## 9. Documentation

- [ ] `docs/PROJECT.md` reflects the release state.
- [ ] Architecture docs match the implemented code.
- [ ] Feature docs match actual behaviour.
- [ ] `tasks/todo.md` has no release-blocking open items.
- [ ] `tasks/roadmap.md` milestones are updated.
- [ ] `tasks/lessons.md` captures significant lessons.
- [ ] README describes the product, not the Flutter template.
- [ ] Setup/build/test instructions are accurate.
- [ ] Known limitations are documented.

## 10. Release process

- [ ] Final commit/tag reviewed; no uncommitted user changes.
- [ ] Version tag created (if the process uses tags).
- [ ] Windows artifact archived with checksum.
- [ ] Android artifact archived with checksum.
- [ ] Release notes published.
- [ ] Backup/restore instructions included for users.
- [ ] Rollback plan documented.
- [ ] Post-release smoke test on a clean install.
- [ ] Upgrade test from the previous version (data preserved).

## 11. Current blockers

The following are known and must be resolved before any release:

- [ ] No feature workflows exist (collections, games, posters, search, backup).
- [ ] No real tests; `flutter test` fails.
- [ ] Format gate fails.
- [ ] Foreign keys and migrations are not implemented.
- [ ] Android release uses debug signing.
- [ ] App metadata, icons, and README are default.
- [ ] Runtime database and platform flows are unverified.
- [ ] No backup/restore implementation.

Do not publish a build while any of these remain open.
