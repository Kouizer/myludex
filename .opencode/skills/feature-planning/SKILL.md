---
name: Feature Planning
description: Turn MyLudex feature requirements into small, independently verifiable tasks and implementation plans that respect the roadmap, architecture, and data-integrity rules.
---

# Feature Planning

Use this skill when the user asks for a feature, a milestone slice, or a
significant change. The output is a task specification and plan, **not code**.

## Preconditions

1. Read `AGENTS.md`, `lib/AGENTS.md`, and `test/AGENTS.md`.
2. Read `docs/PROJECT.md` and the relevant `docs/features/` and
   `docs/architecture/` documents.
3. Check `tasks/roadmap.md` and `tasks/todo.md`.
4. Inspect the current implementation of the area (see `project-analysis`).
5. Confirm the working tree state and preserve user changes.

## Workflow

### 1. Restate the request

Write:

- the user-visible outcome,
- the problem it solves,
- explicit non-goals,
- the milestone it belongs to.

If the request is ambiguous on scale, deletion semantics, status/platform
values, localization, or backup behavior, list the open questions. Do not
silently choose a product rule.

### 2. Check roadmap fit

- Is the milestone approved?
- Are its dependencies complete?
- Does this pull future-milestone work forward? If yes, stop and ask.
- Does it require a schema change, new dependency, or architectural change? If
  yes, flag it as an approval gate.

### 3. Slice into small tasks

Each task should:

- produce one independently verifiable outcome,
- be reviewable in one sitting,
- have a clear test strategy,
- avoid mixing refactoring with behaviour,
- fit the dependency order (data -> state -> UI -> platform).

Example slice for a feature:

```text
1. Repository + tests
2. Provider/notifier + tests
3. List screen + states
4. Form + validation
5. Delete/confirmation
6. Documentation + platform checks
```

### 4. Create the task folder

Choose an ID: `M<n>-<NNN>-<slug>` or `OPS-<NNN>-<slug>`.

```text
tasks/active/<task-id>/
├── task.md
├── plan.md
└── review.md   # stub is fine until review
```

Use `tasks/templates/task-template.md`,
`tasks/templates/plan-template.md`, and
`tasks/templates/review-template.md`.

### 5. Fill in `task.md`

Required sections:

- Objective
- Scope (in/out, not changing)
- Requirements with IDs
- Dependencies
- Affected files/areas
- Implementation steps
- Acceptance criteria
- Testing strategy
- Risks
- Rollback
- Completion status

Acceptance criteria must be observable. Include:

- persistence across restart,
- nullable/standalone behavior,
- collection score independence,
- loading/empty/error states,
- database migration/FK test if applicable,
- Windows and Android checks.

### 6. Fill in `plan.md`

- Approach and layer boundaries.
- Ordered steps with files and verification.
- Data/schema impact and migration plan.
- Provider/state impact.
- Platform impact.
- Test plan by layer.
- Risks and mitigations.
- Approval gates.
- Open questions.

### 7. Update `todo.md`

Add the task if it is not there. Do not reorder unrelated priorities without a
reason.

### 8. Stop for approval

Present:

- the task ID and scope,
- the plan summary,
- affected files,
- risks and decisions needed,
- what will be verified.

Wait for explicit approval before implementing significant architecture,
schema, dependency, or destructive changes.

## Planning rules

- Prefer the smallest change that satisfies the requirement.
- Do not introduce a domain layer, router, code generation, or new package
  unless the need is concrete.
- Reuse existing models and dependencies.
- Keep collection scores independent from game scores in every plan.
- Treat `collectionId = null` as a valid, first-class state.
- Plan null-clearing explicitly; `copyWith(field: null)` is not enough.
- Plan migrations before schema edits.
- Plan backup/restore failure and rollback paths.
- Plan tests with the implementation, not after.
- Keep documentation updates in the task.

## Anti-patterns

- Writing code before scope/acceptance criteria are agreed.
- One giant task for a whole milestone.
- Planning "refactor everything" as a prerequisite.
- Adding a package to avoid writing a small amount of code.
- Omitting tests because "it is simple".
- Marking a task complete in advance.
- Expanding scope to fix unrelated debt; add it to `todo.md` instead.

## Output format

```markdown
## Proposed task
- ID / milestone / status
- Objective
- In scope / out of scope
- Affected files
- Key decisions needed

## Plan summary
1. ...
2. ...

## Verification
- Unit:
- Database:
- Widget:
- Builds:

## Risks
- ...

## Approval requested
- ...
```
