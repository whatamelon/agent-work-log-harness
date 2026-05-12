# agent-work-log-harness

A tiny, portable work-log harness for AI-assisted development teams.

It creates one durable task folder per non-trivial task:

```text
docs/work-log/<task-slug>/
  context.md    # why this work exists: request, evidence, constraints, decisions
  plan.md       # how the work will proceed: approach, risks, validation
  checklist.md  # acceptance/completeness checklist and validation evidence
```

The goal is simple: keep large AI-agent workflows focused by moving project memory, plans, and validation evidence into explicit files instead of letting everything drift inside the chat context.

## Why use this?

Use this when your team wants:

- consistent planning artifacts across Codex, Claude Code, and human teammates
- cleaner agent context for complex work
- fewer "lost in the middle" failures during long sessions
- durable handoff files for team/worker orchestration
- repeatable validation evidence before a task is called done

## Install

```bash
git clone https://github.com/whatamelon/agent-work-log-harness.git ~/.config/agent-work-log-harness
~/.config/agent-work-log-harness/install.sh
```

The installer creates symlinks only:

```text
~/.local/bin/ensure-work-log-task
~/.codex/skills/work-log-harness
~/.claude/skills/work-log-harness
```

If `~/.local/bin` is not in your `PATH`, add:

```bash
export PATH="$HOME/.local/bin:$PATH"
```

## Quick start

From any project repository:

```bash
ensure-work-log-task --title "Add billing webhook validation" --json
```

Example output:

```json
{
  "root": "/path/to/repo",
  "work_log_dir": "/path/to/repo/docs/work-log/2026-05-12-add-billing-webhook-validation",
  "slug": "2026-05-12-add-billing-webhook-validation",
  "title": "Add billing webhook validation",
  "files": {
    "context": "/path/to/repo/docs/work-log/2026-05-12-add-billing-webhook-validation/context.md",
    "plan": "/path/to/repo/docs/work-log/2026-05-12-add-billing-webhook-validation/plan.md",
    "checklist": "/path/to/repo/docs/work-log/2026-05-12-add-billing-webhook-validation/checklist.md"
  }
}
```

## CLI

```bash
ensure-work-log-task [--root DIR] [--slug SLUG] [--title TITLE] [--json] [--project-layout] [--no-project-layout]
```

Options:

| Option | Description |
| --- | --- |
| `--root DIR` | Target project. Defaults to the current git root, then current directory. |
| `--title TITLE` | Human-readable task title. Used to generate a dated slug if `--slug` is omitted. |
| `--slug SLUG` | Stable folder name under `docs/work-log/`. Slug is normalized. |
| `--json` | Print machine-readable output for agents/scripts. |
| `--project-layout` | Also create `fe/`, `db/`, and `.project/` placeholders. |
| `--no-project-layout` | Default. Only creates `docs/work-log` files. |

The command is idempotent and never overwrites existing files.

## Agent usage

After installing, ask your agent to use the skill:

```text
Use work-log-harness for this task, then implement the change.
```

Recommended `AGENTS.md` snippet:

```md
For every non-trivial task, create or reuse:

docs/work-log/<task-slug>/
  context.md
  plan.md
  checklist.md

Run before implementation:

ensure-work-log-task --title "<task title>" --json
```

A fuller snippet is available at [`snippets/AGENTS.work-log.md`](snippets/AGENTS.work-log.md).

## Team workflow

1. Create the work-log folder before implementation.
2. Put the user request, constraints, decisions, and evidence in `context.md`.
3. Put the implementation approach and validation plan in `plan.md`.
4. Keep `checklist.md` updated as the source of truth for completion.
5. For multi-agent work, give each worker the same work-log folder and require final evidence updates.
6. Before claiming completion, verify the checklist and record test/lint/typecheck evidence or explicit validation gaps.

## Update

```bash
cd ~/.config/agent-work-log-harness
git pull
./install.sh
```

## Uninstall

```bash
~/.config/agent-work-log-harness/uninstall.sh
```

This removes symlinks only. Delete the checkout manually if you no longer need it.

## Development

```bash
bash -n bin/ensure-work-log-task.sh install.sh uninstall.sh
./tests/smoke.sh
```

## License

MIT
