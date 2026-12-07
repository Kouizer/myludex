# Feature: Offline-First Operation

- **Status:** Architectural direction verified; no feature workflows exist yet
- **Applies to:** every milestone
- **Related:** `backup-restore.md`, `../architecture/overview.md`,
  `../architecture/data-flow.md`

## 1. Summary

MyLudex is a local-first application. The user's library lives on their device
and every core workflow must work without a network connection. There is no
account, no server, and no remote source of truth.

"Offline-first" here means more than "the app opens offline": creating,
reading, editing, deleting, searching, backing up, and restoring must all work
with the network disabled.

## 2. Verified current state

- Data storage is SQLite on-device.
- UI uses no network calls.
- `http` 1.6.0 is declared but **unused**.
- No authentication, sync, telemetry, analytics, or remote configuration
  exists.
- No feature workflow exists to test offline behaviour.

## 3. Functional requirements

| ID | Requirement |
| --- | --- |
| FR-OFF-01 | The app launches and shows the library with no network. |
| FR-OFF-02 | All CRUD operations work with no network. |
| FR-OFF-03 | Search, filter, and sort work with no network. |
| FR-OFF-04 | Poster attach/display works with no network. |
| FR-OFF-05 | Backup and restore work with no network. |
| FR-OFF-06 | No core action blocks on a network request. |
| FR-OFF-07 | A network failure cannot corrupt or erase local data. |
| FR-OFF-08 | The app does not require an account or sign-in. |
| FR-OFF-09 | No telemetry or analytics is sent by default. |
| FR-OFF-10 | Any future online feature is optional and clearly separated. |
| FR-OFF-11 | The app handles offline/online transitions without data loss. |

## 4. Business rules

1. **Local database is the source of truth.** There is no remote copy to
   reconcile.
2. **No network prerequisite.** Do not show a blocking "connect to continue"
   state for any core feature.
3. **No account requirement.** The app is usable immediately after install.
4. **Local files are owned by the user.** Posters and backups live in
   app-accessible locations; the user can export them.
5. **Privacy by default.** Do not add analytics, crash reporting, or remote
   logging without an explicit decision and user disclosure.
6. **Optional online features must be additive.** For example, a future
   metadata lookup may enhance an entry, but the entry must be fully editable
   without it. Such a feature needs an ADR, a clear opt-in, and a fallback.
7. **No silent background sync.** If sync is ever added, it must not replace
   local data without validation and user control.
8. **Backups are local files.** The app does not upload them.
9. **Network errors are non-fatal.** If an optional call fails, the local
   workflow continues.

## 5. Data ownership

| Data | Location | Portable via |
| --- | --- | --- |
| Collections and games | SQLite `myludex.db` | In-app backup |
| Poster files | App support directory `posters/` | In-app backup |
| Backup archives | User-chosen destination | File system |
| Settings | Not implemented; likely `shared_preferences` | Not backed up in v1 |

The user must be able to recover the library on a new device using the backup
file, without a server account.

## 6. Failure modes

| Failure | Expected behaviour |
| --- | --- |
| No network at launch | App opens normally; no error banner for core use |
| Network drops mid-session | No effect on core workflows |
| Optional online lookup fails | Show a non-blocking error; keep local data |
| Database open fails | Show a recovery/error state; do not silently lose data |
| Disk full during write | Abort the operation; keep previous data |
| Disk full during backup | Delete partial temp file; keep library |
| Interrupted restore | Roll back to previous library |
| Corrupt poster | Placeholder; no crash |
| Corrupt database | Report; offer restore from backup (future) |

## 7. Testing offline behaviour

- Run the app with the network adapter disabled / airplane mode.
- Verify create, edit, delete, search, poster attach, backup, and restore.
- Verify cold start with no network.
- Verify that no request is attempted during core flows (inspect logs/proxy).
- Verify the app does not hang on a DNS timeout.
- On Android, test airplane mode and a metered connection with data disabled.
- On Windows, disable the adapter or use a firewall rule.

Automated tests should not require network access.

## 8. UI expectations

- Do not show a global "offline" warning for a fully local app; it implies lost
  functionality.
- If an optional online feature exists, show its availability separately.
- Errors should describe the local operation that failed, not a network state.
- The library remains navigable during any background failure.

## 9. Acceptance criteria

- [ ] Cold start with no network shows the library (once a library screen exists).
- [ ] Create/edit/delete work with no network.
- [ ] Search/filter/sort work with no network.
- [ ] Poster attach/display works with no network.
- [ ] Backup/restore work with no network.
- [ ] No core workflow waits on a network timeout.
- [ ] No account or sign-in is required.
- [ ] No analytics/telemetry request is made by default.
- [ ] A failed optional online call does not affect local data.
- [ ] Offline behaviour is tested on Windows and Android.

## 10. Out of scope

- Cloud sync.
- Multi-device conflict resolution.
- Online metadata providers (unless separately approved).
- Social features.
- Remote backup.

## 11. Open questions

- Should settings ever sync? (No, unless a future requirement appears.)
- Should the app offer an optional metadata lookup? If yes, which provider,
  what privacy disclosure, and what caching policy?
- Should crash reporting be opt-in?
- How should a corrupt database be recovered without a server?

## 12. Related documents

- `../architecture/overview.md` — offline-first constraints.
- `../architecture/backup-system.md` — local backup design.
- `backup-restore.md` — user-facing backup requirements.
- `../decisions/ADR-001-database-selection.md` — local SQLite choice.
