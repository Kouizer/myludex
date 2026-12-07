# Review: <Task ID> — <Title>

- **Reviewer:** <name/agent>
- **Review date:** YYYY-MM-DD
- **Task:** `task.md`
- **Plan:** `plan.md`
- **Verdict:** Pending | Approved | Approved with follow-ups | Changes required |
  Rejected

## 1. Scope reviewed

- **Files/areas:**
- **Commit/diff reference:** <if available>
- **Not reviewed:**
- **User changes present:** <describe any uncommitted work and confirm it was
  preserved>

## 2. Summary

A short, factual summary of what changed and whether it meets the task's
objective.

## 3. Findings

Use severity: **Critical**, **High**, **Medium**, **Low**, **Nit**.

| ID | Severity | Area | Finding | Required action |
| --- | --- | --- | --- | --- |
| R-01 | ... | ... | ... | ... |

A finding without evidence is not a finding. Reference file/line, command
output, or a test.

## 4. Checklist

### Correctness

- [ ] Implements the requested behaviour.
- [ ] Handles empty, loading, error, and data states.
- [ ] Handles null/absent values explicitly.
- [ ] No off-by-one, boundary, or rounding errors.
- [ ] Async work is awaited/cancelled correctly.

### Architecture

- [ ] No SQL in widgets/providers.
- [ ] Repository/data-source boundary respected.
- [ ] Riverpod used consistently.
- [ ] Models remain presentation-free.
- [ ] No unnecessary abstraction or duplicate capability.
- [ ] Dependencies justified.

### Data integrity

- [ ] Schema changes have a migration.
- [ ] Foreign keys/constraints handled.
- [ ] Multi-step writes use transactions.
- [ ] Standalone games (`collectionId = null`) preserved.
- [ ] Collection scores independent from game averages.
- [ ] Nullable fields can be cleared.
- [ ] Poster references are filenames, not absolute paths.
- [ ] Backup/restore failure paths are safe.

### UI and platform

- [ ] Windows and Android layout considered.
- [ ] File picker/storage behavior handled.
- [ ] Accessibility (contrast, semantics, text scale) considered.
- [ ] No hardcoded machine paths.
- [ ] No platform-specific crash paths.

### Tests and gates

- [ ] New behaviour has tests.
- [ ] Bug fix has a regression test.
- [ ] Tests are deterministic and isolated.
- [ ] Format gate result:
- [ ] Analyze result:
- [ ] Test result:
- [ ] Windows build result:
- [ ] Android build result:

### Documentation and scope

- [ ] `docs/` updated to match reality.
- [ ] `tasks/todo.md` and `roadmap.md` updated.
- [ ] `lessons.md` updated if warranted.
- [ ] No unrelated changes.
- [ ] No user work modified.
- [ ] No secrets or personal data added.

## 5. Test evidence

```text
Command:
Date:
Result:
Output:
Notes:
```

Repeat per command. Include failures verbatim.

## 6. Acceptance criteria verification

| Criterion | Verified? | Evidence |
| --- | --- | --- |
| ... | Yes/No | ... |

## 7. Follow-ups

| Item | Priority | Task/TODO |
| --- | --- | --- |
| ... | P0/P1/P2/P3 | ... |

## 8. Verdict and rationale

State the verdict and why. If changes are required, list the blocking findings.
A task cannot be completed with unresolved Critical/High findings.

## 9. Completion record

- **Moved to completed:** YYYY-MM-DD
- **Final gates:** ...
- **Documentation updated:** ...
- **Lessons recorded:** ...
