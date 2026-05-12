## Work Log Harness

For every non-trivial task, create or reuse:

```text
docs/work-log/<task-slug>/
  context.md
  plan.md
  checklist.md
```

Run this before implementation, refactors, bug investigations, schema/data changes, UI flows, coordinated worker lanes, or multi-file edits:

```bash
ensure-work-log-task --title "<task title>" --json
```

Use `--project-layout` only when the repository should also receive `fe/`, `db/`, and `.project/` placeholders.
Do not overwrite existing work-log files. Keep the active task folder updated with context, plan, checklist, validation evidence, and remaining risks.
