# Task Workflow

This directory is the working memory of MyLudex engineering. It records what is
being built, why, in what order, what was verified, and what was learned.

The workflow is intentionally lightweight for small changes and rigorous for
risky ones. Documentation is not bureaucracy if it prevents data loss and
repeated mistakes.

## 1. Directory layout

```text
tasks/
├── README.md                  # this file
├── roadmap.md                 # milestones M0–M9
├── todo.md                    # prioritized outstanding work
├── lessons.md                 # active technical lessons
├── lessons-archive.md         # older/retired lessons
├── active/                    # tasks currently being worked on
│   └── <task-id>/
│       ├── task.md
│       ├── plan.md
│       └── review.md
├── completed/                 # verified, finished tasks
│   └── <task-id>/
│       ├── task.md
│       ├── plan.md
│       └── review.md
└── templates/
    ├── task-template.md
    ├── plan-template.md
    └── review-template.md
```

## 2. Task IDs

Use a milestone prefix and a zero-padded sequence:

```text
M0-001-baseline-tests
M1-002-database-migrations
M2-001-collection-crud
OPS-001-readme-cleanup
```

- `M<n>` for roadmap work.
- `OPS` for repository/process chores that do not belong to a milestone.
- Lowercase kebab-case slug, short but descriptive.
- IDs are unique and never reused.

## 3. Lifecycle

```text
Draft -> Planned -> In progress -> Review -> Completed
                         |
                         +-> Blocked
                         +-> Cancelled
```

| Status | Meaning |
| --- | --- |
| Draft | Idea captured; scope not agreed |
| Planned | Scope, plan, and acceptance criteria approved |
| In progress | Implementation underway |
| Blocked | Waiting on a decision, dependency, or environment |
| Review | Implementation done; gates/review in progress |
| Completed | Gates passed, review recorded, docs updated |
| Cancelled | Abandoned with a recorded reason |

## 4. When a task folder is required

Required for:

- Any feature or user-visible behaviour.
- Schema, migration, storage, or backup changes.
- New dependencies or architectural changes.
- Changes spanning multiple files or layers.
- Risky bug fixes.

Not required for:

- Typo fixes.
- One-line documentation corrections.
- Formatting-only changes with no behavioural impact.
- A comment clarification.

For small changes, still run the relevant gates and report results.

## 5. Creating a task

1. Check `todo.md` and `roadmap.md` for an existing item.
2. Copy the templates into `tasks/active/<task-id>/`:
   - `task.md` — scope, requirements, acceptance criteria.
   - `plan.md` — implementation approach, files, tests, risks.
   - `review.md` — created before review/completion (may start as a stub).
3. Fill in every section of `task.md`; write "N/A" with a reason rather than
   leaving blanks.
4. Get approval for significant architecture or schema changes before coding.
5. Add the task to `todo.md` if it is not already tracked.

## 6. During implementation

- Follow `AGENTS.md` and the nearest scoped instructions.
- Keep changes within the task's scope.
- Update `plan.md` when the approach changes; note why.
- Add new discoveries to `todo.md`, not silently into the current task.
- Run gates incrementally, not only at the end.
- Record actual command output in `review.md` as you go.

## 7. Completing a task

A task moves to `tasks/completed/<task-id>/` only when:

- Every acceptance criterion is checked or explicitly waived by the user.
- Relevant gates in `../docs/quality/quality-gates.md` pass, or failures are
  recorded and accepted.
- The review verdict is `Approved`.
- Documentation (`docs/PROJECT.md`, feature/architecture docs) is updated.
- `todo.md` and `roadmap.md` are updated.
- A lesson is recorded if something non-obvious was learned.
- No unrelated user changes were modified.

Move the folder, do not copy it. Update links if any document points to the
active path.

## 8. Evidence rules

- Evidence is a command plus its actual result, not a claim.
- Include dates, platform, and tool versions where relevant.
- Include failing output when something fails.
- Do not paste secrets, personal data, or full user library contents.
- "Tests should pass" is not evidence.
- An empty test suite is not a pass.

## 9. Roadmap and todo

- `roadmap.md` defines milestones, not individual tasks.
- `todo.md` is the prioritized queue. Keep it current; stale lists are worse
  than short lists.
- A task may be added to `todo.md` before a folder exists.
- Do not mark a milestone complete because its tasks are "mostly done"; use its
  exit criteria.

## 10. Lessons

- `lessons.md` holds active, reusable lessons.
- Each lesson states context, root cause, and prevention.
- Move retired lessons to `lessons-archive.md` rather than deleting them.
- Do not record blame; record system conditions and concrete prevention.

## 11. Review

- Use `templates/review-template.md`.
- Review the diff, not just the summary.
- Check architecture, data integrity, null handling, error states, tests, and
  scope.
- Severity: Critical / High / Medium / Low.
- No unresolved Critical/High finding may ship.
- A review is not a rubber stamp; record what was actually inspected.

## 12. Relationship to docs

| Task artifact | Related documentation |
| --- | --- |
| Requirements | `docs/features/` |
| Architecture impact | `docs/architecture/` |
| Decisions | `docs/decisions/` |
| Test plan | `docs/development/testing.md`, `docs/quality/testing-strategy.md` |
| Gates | `docs/quality/quality-gates.md` |
| Release | `docs/quality/release-checklist.md` |

If a task changes a documented rule, update the document in the same task.
