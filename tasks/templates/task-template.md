# Task: <Task ID> — <Title>

- **Status:** Draft | Planned | In progress | Blocked | Review | Completed |
  Cancelled
- **Milestone:** M0–M9 or OPS
- **Owner:** <name/agent>
- **Created:** YYYY-MM-DD
- **Last updated:** YYYY-MM-DD
- **Task directory:** `tasks/active/<task-id>/`
- **Related:** <docs, ADRs, debt IDs>

## 1. Objective

One or two sentences. What outcome does this task produce, and why does it
matter?

## 2. Scope

### In scope

- ...

### Out of scope

- ...

### Explicitly not changing

- Database schema? Dependencies? UI design? Platform config? State so.

## 3. Requirements

| ID | Requirement | Source |
| --- | --- | --- |
| R-01 | ... | `docs/features/...` |
| R-02 | ... | ... |

Functional and non-functional requirements. Include data-integrity and
cross-platform requirements where relevant.

## 4. Dependencies

- **Milestones:** <e.g., requires M1 complete>
- **Tasks:** <task IDs>
- **Decisions:** <ADR or open decision>
- **Environment:** <toolchain, device, NDK, etc.>
- **Blockers:** <if any>

## 5. Affected files

```text
lib/...
test/...
docs/...
```

List files to add/modify/delete. If unknown, list expected areas and refine
during planning.

## 6. Implementation steps

1. ...
2. ...
3. ...

High-level steps. Detailed sequencing belongs in `plan.md`.

## 7. Acceptance criteria

- [ ] ...
- [ ] ...
- [ ] ...

Each criterion must be observable and verifiable. Include tests, persistence,
null handling, error states, and platform checks where relevant.

## 8. Testing strategy

- **Unit:**
- **Database:**
- **Widget:**
- **Integration/manual:**
- **Platforms:**
- **Commands:**

## 9. Risks

| Risk | Likelihood | Impact | Mitigation |
| --- | --- | --- | --- |
| ... | Low/Medium/High | Low/Medium/High | ... |

## 10. Rollback / recovery

If the change is risky (schema, backup, storage), describe how to revert or
recover. For simple changes, write "Revert the commit."

## 11. Evidence and completion

- **Implementation evidence:** <commands, outputs, screenshots, test names>
- **Documentation updated:** <files>
- **Review:** `review.md` verdict
- **Completion status:** Not complete | Complete (verified YYYY-MM-DD)

> Do not mark complete until the quality gates and acceptance criteria are
> verified. Link to exact evidence, not intentions.
