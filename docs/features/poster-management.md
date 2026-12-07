# Feature: Poster Management

- **Status:** Not implemented (schema columns and a placeholder asset exist)
- **Target milestone:** M4
- **Related:** `collections.md`, `games.md`, `backup-restore.md`,
  `../architecture/data-flow.md`, `../architecture/cross-platform-compatibility.md`

## 1. Summary

Users can attach a poster image to a collection or a game. Images are copied
into persistent application-owned storage; the database stores only a filename.
A bundled placeholder is shown when no poster exists or the file cannot be
loaded.

Posters are the main visual element of the library, so correctness matters:
missing files, corrupt files, replaced files and restored backups must never
crash a screen.

## 2. Verified current state

- `collections.posterFileName TEXT NULL`.
- `games.posterFileName TEXT NULL`.
- `assets/images/placeholder_poster.png` exists and is declared in
  `pubspec.yaml` under `assets/images/`.
- `image` 4.13.1 and `file_picker` 13.5.0 are declared but **not used**.
- No storage directory, file service, picker UI, validation, display widget, or
  cleanup exists.
- No tests cover image handling.

## 3. Functional requirements

| ID | Requirement |
| --- | --- |
| FR-POS-01 | The user can attach a poster when creating/editing a collection. |
| FR-POS-02 | The user can attach a poster when creating/editing a game. |
| FR-POS-03 | The app copies the selected image into app-owned persistent storage. |
| FR-POS-04 | The database stores a filename, not an absolute path. |
| FR-POS-05 | The user can replace an existing poster. |
| FR-POS-06 | The user can remove a poster and fall back to the placeholder. |
| FR-POS-07 | Missing/corrupt poster files show the placeholder without a crash. |
| FR-POS-08 | Posters are included in backups and restored with the library. |
| FR-POS-09 | Unsupported or unreadable images are rejected with a clear message. |
| FR-POS-10 | Orphaned poster files can be cleaned up explicitly. |
| FR-POS-11 | Poster storage works on Windows and Android. |

## 4. Storage design

```text
<application support directory>/
  posters/
    <uuid>.png
    <uuid>.jpg
    <uuid>.webp
```

Rules:

1. Resolve the base directory at runtime with `path_provider`. Never hardcode
   `C:\...` or `/storage/...`.
2. Use `package:path` for joins and extension handling.
3. Generate a lowercase UUID filename (the `uuid` package is already declared
   for this purpose).
4. Preserve only a safe, normalized extension from the validated format.
5. Store the bare filename in `posterFileName`.
6. Do not store temporary picker paths.
7. Do not store image bytes in SQLite.
8. Do not reuse another entity's poster file; each attachment gets its own
   copy unless a deliberate deduplication feature is added.

## 5. Supported formats and validation

Recommended v1 policy:

| Format | Supported | Notes |
| --- | --- | --- |
| JPEG | Yes | Most common |
| PNG | Yes | Placeholder is PNG |
| WebP | Yes | Android and Windows support may vary; verify |
| GIF | No (v1) | Animation adds complexity |
| BMP/TIFF/HEIC | No (v1) | Reject with a clear message |

Validation steps:

1. Check file size against a limit (for example 15 MB; confirm).
2. Decode the image with the `image` package or a Flutter decoder.
3. Reject if decoding fails.
4. Check minimum dimensions (for example 200x200) and maximum dimensions.
5. Do not trust the file extension alone; derive the real format from bytes.
6. Optionally re-encode to a normalized format/size to bound storage. If
   re-encoding is added, record the quality/size policy.

## 6. Lifecycle

### Attach

```text
pick file -> validate -> copy to posters/<uuid>.<ext>.tmp
          -> rename to posters/<uuid>.<ext>
          -> update owner.posterFileName in SQLite
```

If the database update fails:

- delete the newly copied file,
- keep the old `posterFileName`,
- report the failure.

### Replace

```text
copy new file -> update DB -> old file becomes orphan candidate
```

Do not delete the old file before the database update succeeds.

### Remove

```text
update owner.posterFileName = null
old file becomes orphan candidate
```

Removal must be possible; the current `copyWith` cannot set null, so an
explicit clear API is required.

### Display

```text
posterFileName == null -> placeholder asset
file exists            -> Image.file (with errorBuilder)
file missing/corrupt   -> placeholder asset + diagnostic
```

Use `Image.file` with `errorBuilder`; never assume the file exists. Consider
caching only decoded images, not the source of truth.

### Cleanup

An explicit maintenance action:

1. Snapshot all referenced filenames from `collections` and `games`.
2. List files in `posters/`.
3. Delete only unreferenced files older than a safety window (for example 24
   hours) to avoid racing an in-progress attach.
4. Report the count and allow cancellation.
5. Never run automatically on startup.

## 7. UI expectations

- Poster preview in create/edit forms.
- "Choose image" and "Remove" actions.
- Clear error for unsupported/corrupt/oversized images.
- Placeholder in lists when no poster exists.
- Consistent aspect ratio (for example 2:3 portrait) with `BoxFit.cover`.
- Accessible labels; do not rely on colour alone.
- No blocking of the UI during copy/decode; show progress for large files.

## 8. Backup interaction

- The backup includes only poster files referenced by the database.
- The manifest lists included and missing files.
- Restore replaces the poster directory as part of the library replacement.
- A restored database must not reference files that were not restored; missing
  files fall back to the placeholder and are reported.

See `../architecture/backup-system.md`.

## 9. Edge cases

- User cancels the picker.
- Picker returns a content URI instead of a filesystem path (Android).
- File is deleted/moved between picking and copying.
- File is not an image despite its extension.
- File is corrupt or truncated.
- Huge image / decompression bomb.
- Animated image (reject or handle explicitly).
- Same image attached to multiple entities.
- Replace while the old image is open in a viewer (Windows file lock).
- App killed after file copy but before DB update (orphan file).
- App killed after DB update but before temp cleanup.
- Poster file manually deleted by the user.
- Poster filename collision (UUIDs make this unlikely; handle anyway).
- Restore brings a poster with a name that already exists.
- Case-insensitive Windows filesystem vs case-sensitive Android.

## 10. Acceptance criteria

- [ ] A poster can be attached to a game and a collection.
- [ ] The selected file is copied into app-owned persistent storage.
- [ ] The database stores only a filename.
- [ ] The poster displays after app restart.
- [ ] Replacing a poster updates the display and leaves the old file as an
      orphan candidate.
- [ ] Removing a poster falls back to the placeholder.
- [ ] A deleted/corrupt file shows the placeholder without an exception.
- [ ] Unsupported formats and oversized files are rejected with a message.
- [ ] Picker cancellation is handled without an error.
- [ ] Orphan cleanup deletes only unreferenced files.
- [ ] Posters are included in and restored from a backup (M7).
- [ ] Tests use temporary directories and cover validation, copy, replace,
      missing file, and cleanup.
- [ ] Windows and Android builds pass; Android picker/storage is verified on a
      device or emulator.

## 11. Out of scope

- Image cropping/editing.
- Multiple posters per entity.
- Remote poster download.
- AI image generation.
- Cloud image storage.
- Thumbnail generation (consider later for performance).

## 12. Open questions

- Maximum file size and dimensions?
- Re-encode uploads to a normalized size/format, or preserve originals?
- Is WebP reliable on the minimum Windows/Android targets?
- Should the placeholder be a single shared asset or per-entity initials?
- Should poster cleanup run automatically after backup, or only manually?
- Should poster files be content-addressed to deduplicate identical images?

## 13. Related documents

- `../architecture/data-flow.md` — poster write/display flow.
- `../architecture/cross-platform-compatibility.md` — storage and picker
  differences.
- `../architecture/backup-system.md` — archive inclusion.
- `collections.md`, `games.md` — owners of poster references.
