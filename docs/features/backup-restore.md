# Feature: Backup and Restore

- **Status:** Not implemented
- **Target milestone:** M7
- **Design:** `../architecture/backup-system.md`
- **Related:** `offline-first.md`, `poster-management.md`,
  `../architecture/database-schema.md`

> The implementation design, archive layout, and restore algorithm live in the
> architecture document. This file defines the user-facing requirements and
> acceptance criteria.

## 1. Summary

The user can export the entire MyLudex library into a single backup file and
restore it later, including on a different machine or after reinstalling the
app. Backup and restore are local operations and must work offline.

A restore must never leave the library half-replaced. If anything goes wrong,
the previous library must remain usable.

## 2. Verified current state

- No backup, export, import, archive, or restore code exists.
- `archive` 4.7.1 and `file_picker` 13.5.0 are declared but unused.
- `path_provider` is used only for the database directory.
- No backup UI exists in `SettingsScreen` (placeholder).
- No tests cover archives or restore safety.

## 3. Functional requirements

| ID | Requirement |
| --- | --- |
| FR-BAK-01 | The user can create a backup of the entire library. |
| FR-BAK-02 | The backup includes collections, games, and referenced posters. |
| FR-BAK-03 | The backup is a single portable file. |
| FR-BAK-04 | The user can choose the backup destination. |
| FR-BAK-05 | The app reports success and the backup location. |
| FR-BAK-06 | The user can select a backup file to restore. |
| FR-BAK-07 | Restore validates the archive before changing live data. |
| FR-BAK-08 | Restore replaces the library only after validation. |
| FR-BAK-09 | A failed restore leaves the previous library intact. |
| FR-BAK-10 | Incompatible or corrupt backups are rejected with a clear reason. |
| FR-BAK-11 | Missing poster files produce a warning but do not corrupt data. |
| FR-BAK-12 | Restore refreshes the UI; no stale data remains. |
| FR-BAK-13 | Backup and restore work on Windows and Android. |
| FR-BAK-14 | Backup files are versioned for future compatibility. |

## 4. Business rules

1. **Local only.** No cloud upload, account, or network requirement.
2. **One file.** The backup is a ZIP containing a manifest, a database
   snapshot, and poster files.
3. **Consistent snapshot.** The database snapshot must be produced safely (for
   example `VACUUM INTO` or a closed-file copy), not by copying an open file.
4. **Validate before install.** Never replace the live library based on an
   unverified archive.
5. **Replace-all restore.** Merging is out of scope for v1.
6. **Rollback.** Keep the previous database and poster directory until the new
   library is verified.
7. **No silent overwrite.** Ask before overwriting an existing backup file.
8. **Destructive confirmation.** Restore must clearly state that current data
   will be replaced.
9. **Version compatibility.** Reject newer unsupported schemas; allow older
   schemas only through tested migrations.
10. **Missing posters are non-fatal.** The database is authoritative; the UI
    falls back to the placeholder.
11. **Security.** Treat archives as untrusted: reject path traversal, symlinks,
    oversized entries, and malformed manifests.
12. **Cancellation.** Cancelling before the install step leaves the library
    unchanged.

## 5. User experience

### Backup

- Entry point in Settings: "Create backup".
- Explanation of what is included.
- Save dialog / destination choice.
- Progress for large libraries.
- Success message with the file path and any warnings.
- Failure message naming the failed stage.

### Restore

- Entry point in Settings: "Restore from backup".
- Archive picker.
- Validation progress.
- A confirmation dialog:
  - archive date and counts if available,
  - explicit warning that current data will be replaced,
  - cancel and restore actions.
- Progress through validation, installation, and reopening.
- Success message with counts.
- Failure message with the stage and a statement that the previous library was
  kept (or recovered).

### Recovery

If the app detects a leftover rollback marker after a crash, show a recovery
prompt on next launch: retry cleanup or restore the previous library. This is a
design requirement for M7; the exact mechanism is open.

## 6. Edge cases

- Empty library backup.
- Library with standalone games.
- Library with missing poster files.
- Corrupt or truncated ZIP.
- ZIP with an invalid/missing manifest.
- ZIP with a newer schema version.
- ZIP with path traversal or symlinks.
- ZIP bomb / oversized archive.
- Wrong app identifier.
- Checksum mismatch.
- User cancels the picker or the restore.
- Destination file already exists.
- Destination not writable / disk full.
- App killed during export.
- App killed during restore (including during the database swap).
- Windows file locks on the open database.
- Android content URI instead of a filesystem path.
- Restore on a device with a different screen/locale.
- Restore a backup created by an older app version with a supported schema.
- Replacing a poster directory that contains extra orphan files.

## 7. Acceptance criteria

- [ ] A backup can be created and the resulting file is a valid ZIP.
- [ ] The archive contains a manifest, database, and referenced posters.
- [ ] The manifest contains format and schema versions.
- [ ] A backup can be restored on the same platform.
- [ ] A backup can be restored on the other platform (database/poster paths
      are relative).
- [ ] Standalone games survive backup/restore with `collectionId = null`.
- [ ] Collection/game scores are unchanged after round-trip.
- [ ] A corrupt archive is rejected before live data changes.
- [ ] A newer-schema archive is rejected with a clear message.
- [ ] A missing poster produces a warning and a successful restore.
- [ ] Cancelling before install leaves the library unchanged.
- [ ] A simulated failure during install restores the previous library.
- [ ] Restore refreshes all screens without a restart.
- [ ] Archive path traversal is rejected in a test.
- [ ] Windows and Android builds pass; restore is exercised on both platforms.
- [ ] Integration tests use temporary directories, not real user data.

## 8. Out of scope

- Cloud backup/sync.
- Automatic scheduled backups (revisit after v1).
- Merge/import into an existing library.
- Incremental backups.
- Encryption or password protection (revisit).
- Selective export of a single collection.
- Backup of app settings.

## 9. Open questions

- Should the app create an automatic pre-restore backup? (Recommended.)
- Where should backups default to on each platform?
- Should backups be compressed or stored (faster)?
- Is encryption required for a future release?
- Should the app remember the last backup location?
- How should a crash during restore be detected and recovered?
- Should the manifest contain a human-readable summary?

## 10. Related documents

- `../architecture/backup-system.md` — archive format and algorithms.
- `../architecture/database-schema.md` — schema versioning.
- `poster-management.md` — poster storage.
- `offline-first.md` — no-network contract.
