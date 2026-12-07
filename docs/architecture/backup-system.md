# Backup and Restore Design

- **Status:** design only — not implemented
- **Target milestone:** M7
- **Related:** `database-schema.md`, `data-flow.md`, `../features/backup-restore.md`

> This document specifies the required behaviour for a future implementation.
> No backup, archive, export, or restore code exists in the repository today.
> The `archive` and `file_picker` packages are declared but unused.

## 1. Goals

- Create a single portable backup file of the entire library.
- Restore safely, even if the archive is corrupt or the process is interrupted.
- Never destroy the current library before a replacement is validated.
- Keep the format understandable and versioned.
- Work offline on Windows and Android.
- Include enough metadata to diagnose incompatible or damaged backups.

## 2. Non-goals

- Cloud sync or automatic remote backup.
- Merging two libraries.
- Incremental or differential backups.
- Encryption of the backup archive (may be added later as an option).
- Preserving platform-specific absolute paths.
- Backing up application settings, caches, or build artifacts.

## 3. Backup format

Suggested filename:

```text
myludex-backup-YYYYMMDD-HHmmss.zip
```

Suggested archive layout:

```text
manifest.json
myludex.db
posters/
  <poster-file-1>
  <poster-file-2>
```

- The archive is a standard ZIP file with forward-slash entry names.
- `manifest.json` is at the archive root.
- `myludex.db` is a consistent SQLite snapshot.
- Only poster files referenced by the database are included.
- Missing poster files are not fatal; they are recorded as warnings.

### Manifest schema (format version 1)

```json
{
  "formatVersion": 1,
  "app": "myludex",
  "appVersion": "1.0.0+1",
  "schemaVersion": 1,
  "createdAt": "2026-12-07T14:30:00.000Z",
  "platform": "windows",
  "database": "myludex.db",
  "counts": {
    "collections": 12,
    "games": 87,
    "posters": 74
  },
  "posters": [
    "3f2a....png",
    "91bc....jpg"
  ],
  "missingPosters": [
    "a1d4....png"
  ],
  "checksums": {
    "myludex.db": "sha256:<hex>",
    "3f2a....png": "sha256:<hex>"
  }
}
```

Rules:

- `formatVersion` controls the archive layout, independent of the DB schema.
- `schemaVersion` must be present. An archive from a newer schema may be
  rejected or migrated only by an explicit, tested path.
- `checksums` are recommended. If present, they must be verified.
- `counts` are informational and used for sanity checks, not as the source of
  truth.
- No absolute paths, usernames, device IDs, or secrets.

## 4. Export flow

```text
1. User chooses "Create backup" and a destination.
2. Acquire a library-level write lock (or otherwise quiesce writes).
3. Create a temporary working directory.
4. Produce a consistent database snapshot:
   - preferred: SQLite `VACUUM INTO '<temp>/myludex.db'`, or
   - close the database, copy the file, and reopen it.
   Verify the snapshot with `PRAGMA integrity_check`.
5. Query all referenced poster filenames from `collections` and `games`.
6. Copy existing poster files into `<temp>/posters/`.
   Record referenced-but-missing files as warnings.
7. Write `manifest.json` with versions, counts, references and checksums.
8. Create the ZIP archive in a temporary file next to the destination.
9. Re-open the archive and validate:
   - manifest parses,
   - expected entries exist,
   - database passes `integrity_check`,
   - no path traversal entries.
10. Atomically move the temporary archive to the chosen destination.
11. Delete temporary files.
12. Report success, file location, and any missing-poster warnings.
```

If any step fails, delete temporary files and leave the live library untouched.

### Destination handling

- Never overwrite an existing file without an explicit confirmation.
- If the destination is on a different volume and an atomic move is not
  possible, copy to a temporary file in the destination directory, validate,
  then rename.
- Respect the platform file picker's returned path/URI. On Android, do not
  assume a writable raw filesystem path; use the picker's supported output
  mechanism or copy via the returned URI.

## 5. Restore flow

### Mode

The first implementation should support **replace-all restore only**. Merging
into an existing library is a separate feature with conflict rules and is
explicitly out of scope.

### Algorithm

```text
1. User selects an archive.
2. Validate the file exists, has a plausible size, and is a ZIP.
3. Extract to a fresh staging directory with:
   - path traversal protection,
   - entry-count and uncompressed-size limits,
   - rejection of absolute paths, drive letters, "..", and symlinks.
4. Read and validate manifest.json:
   - app == "myludex",
   - supported formatVersion,
   - schemaVersion present and compatible,
   - database entry name is exactly the expected value.
5. Verify checksums if present.
6. Open the staged database read-only and run:
   - PRAGMA integrity_check,
   - required table/column checks,
   - schema version check,
   - basic row/count sanity checks.
7. Verify every referenced poster either exists in the archive or is listed as
   missing. Missing files produce a warning; they do not abort by default.
8. Ask the user to confirm replacement. Explain that current data will be
   replaced.
9. Prepare a rollback area:
   - close the live database,
   - move the current database file to a rollback path,
   - move the current poster directory to a rollback path.
10. Install the staged database and poster directory.
11. Reopen the database. Run migrations if the archive schema is older and a
    tested migration path exists.
12. Verify the reopened library (counts, a sample read, poster resolution).
13. On success: delete the rollback area and staging directory, invalidate
    providers, refresh the UI.
14. On any failure: close the database, restore the rollback area, reopen the
    previous library, and report the failed stage.
```

### Why this is safe enough

- The current library is not deleted; it is moved aside and kept until the new
  library is verified.
- The archive is fully validated before the live database is touched.
- Database version compatibility is checked before installation.
- Poster installation is a directory-level replacement, so a partial file copy
  cannot leave a half-merged poster set.
- A failure path always attempts to restore the previous library.

### Limitations

- Filesystem renames are not transactional across files. The rollback area is
  the safety net.
- On Windows, an open database file cannot be replaced. The sequence must close
  it first and handle failures to reopen.
- Android storage access via a content URI may require copying the archive into
  app-controlled storage before extraction. Verify with `file_picker` on the
  target API level.
- A power loss during the swap can still leave the app in a recoverable but
  inconsistent state. On next launch, detect a leftover rollback marker and
  offer recovery.

## 6. Validation rules

Reject an archive when:

- It is not a readable ZIP.
- `manifest.json` is missing, malformed, or has an unknown app identifier.
- The format version is unsupported.
- The schema version is newer than the app supports (unless a migration exists).
- Required entries are missing.
- A checksum mismatch is found.
- The database fails `PRAGMA integrity_check`.
- Required tables/columns are missing.
- Extraction would exceed safety limits or escape the staging directory.
- The archive contains symlinks or absolute paths.

Warn but continue when:

- A referenced poster is missing.
- `counts` differ from the actual database (log it; the database is authoritative).
- Optional metadata (app version, platform) is absent.

## 7. UX requirements

- Backup screen explains what is included and where the file will be saved.
- Export shows progress for large libraries and a success path with the file
  location.
- Restore shows a destructive confirmation that names what will be replaced.
- Errors name the failed stage: read, extract, validate, install, reopen.
- The user can cancel before the install step without changing the library.
- After restore, all screens refresh; no stale provider state remains.
- Missing posters are reported without blocking a successful restore.

## 8. Security and robustness

- Treat every archive as untrusted input.
- Prevent ZIP-slip: normalize each entry and require it to remain inside the
  staging directory.
- Reject or ignore symlinks and hard links.
- Limit total uncompressed size and entry count to avoid zip bombs.
- Do not execute or render archive contents beyond known file types.
- Do not log the full manifest or personal titles; log counts and stage names.
- Do not accept a database from an archive without `integrity_check`.
- Keep the backup format documented and versioned; never silently change it.

## 9. Test matrix

| Case | Expected |
| --- | --- |
| Empty library export | Valid archive; manifest counts zero |
| Library with collections, games and posters | All rows and referenced files restored |
| Library with standalone games | `collectionId` remains null |
| Missing poster file at export | Warning; archive still valid |
| Missing poster at restore | Warning; DB restored |
| Corrupt ZIP | Rejected before install |
| Manifest missing/invalid | Rejected before install |
| Unsupported future schema version | Rejected with clear message |
| Older schema with migration | Migrated successfully or rejected if unsupported |
| Checksum mismatch | Rejected |
| Path traversal entry | Rejected, staging cleaned |
| Zip bomb / oversized archive | Rejected by limits |
| Cancel before install | Live library unchanged |
| Failure during DB swap | Previous library restored |
| Failure during poster swap | Previous library restored |
| Restore a valid backup twice | Idempotent replace-all result |
| Large library | Progress shown; no UI freeze |

Tests should use temporary directories and `sqflite_common_ffi`, not the user's
real database. Integration tests on Windows and Android are required before
release.

## 10. Open decisions

- Exact ZIP compression level and whether to store the database uncompressed.
- Checksum algorithm (SHA-256 recommended; `crypto` is already transitive via
  `uuid`, but add it explicitly only with justification).
- Whether to include a human-readable `README.txt` inside the archive.
- Whether to support optional encryption later.
- How to expose backup to Android scoped storage.
- Whether to keep automatic pre-restore backups (recommended, but storage cost).
- Recovery UX for a leftover rollback marker after a crash.

Record decisions in `docs/decisions/` before implementation.
