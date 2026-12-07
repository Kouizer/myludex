# Plan: <Task ID> — <Title>

- **Task:** `task.md`
- **Status:** Draft | Approved | In progress | Superseded
- **Author:** <name/agent>
- **Created:** YYYY-MM-DD
- **Last updated:** YYYY-MM-DD

## 1. Approach

Summarize the technical approach in a short paragraph. Name the layers and the
data flow. Explain why this approach fits the architecture.

## 2. Preconditions

- [ ] Task scope approved.
- [ ] Relevant `AGENTS.md` files read.
- [ ] Existing implementation inspected.
- [ ] Architecture/feature docs consulted.
- [ ] Required decisions approved (schema, dependency, backup format).
- [ ] Working tree inspected; user changes preserved.
- [ ] Baseline gates recorded.

## 3. Detailed steps

### Step 1 — <name>

- **Files:** ...
- **Changes:** ...
- **Verification:** ...

### Step 2 — <name>

- **Files:** ...
- **Changes:** ...
- **Verification:** ...

### Step 3 — Tests

- **Files:** ...
- **Cases:** ...
- **Verification:** ...

### Step 4 — Documentation and task updates

- **Docs:** ...
- **Task:** ...

Add/remove steps as needed. Keep each step independently reviewable.

## 4. Data and schema impact

- Tables/columns affected:
- Migration required: Yes/No
- Migration plan:
- Data backfill:
- Rollback:

If no schema impact, write "None."

## 5. State/provider impact

- Providers added/changed:
- Repository methods:
- UI states:
- Refresh/invalidations:

## 6. Platform impact

| Platform | Impact | Verification |
| --- | --- | --- |
| Windows | ... | ... |
| Android | ... | ... |

## 7. Test plan

| Layer | Cases | Command |
| --- | --- | --- |
| Unit | ... | `flutter test test/unit/...` |
| Database | ... | `flutter test test/database/...` |
| Widget | ... | `flutter test test/widget/...` |
| Manual | ... | ... |
| Build | ... | `flutter build ...` |

## 8. Risks and mitigations

| Risk | Mitigation |
| --- | --- |
| ... | ... |

## 9. Approval gates

- [ ] Scope approved.
- [ ] Schema/dependency change approved (if applicable).
- [ ] Plan approved before implementation.
- [ ] User approval for destructive/irreversible operations.

## 10. Open questions

- ...
- ...

Resolve before starting the affected step, or record the assumption in
`task.md`.

## 11. Progress log

| Date | Step | Result | Notes |
| --- | --- | --- | --- |
| YYYY-MM-DD | ... | ... | ... |

## 12. Deviations

Record any change from the approved plan, why it was necessary, and whether it
expands scope. Scope expansion requires approval.
