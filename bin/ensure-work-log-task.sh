#!/usr/bin/env bash
# Create or reuse a per-task docs/work-log folder with context/plan/checklist.
# Standalone, idempotent, and intentionally not wired to shell/session startup.
set -euo pipefail

ROOT=""
SLUG=""
TITLE=""
JSON=0
PROJECT_LAYOUT="${WORK_LOG_PROJECT_LAYOUT:-0}"

usage() {
  cat <<'USAGE'
Usage: ensure-work-log-task [--root DIR] [--slug SLUG] [--title TITLE] [--json] [--project-layout] [--no-project-layout]

Creates or reuses:
  docs/work-log/<slug>/context.md
  docs/work-log/<slug>/plan.md
  docs/work-log/<slug>/checklist.md

Also creates docs/work-log/_template/*.md. With --project-layout, also creates:
  fe/.gitkeep
  db/.gitkeep
  .project/.gitkeep

The script is idempotent and never overwrites existing files.
USAGE
}

die() {
  printf 'error: %s\n' "$*" >&2
  exit 1
}

while [ "$#" -gt 0 ]; do
  case "$1" in
    --root)
      ROOT="${2:-}"; shift 2 ;;
    --slug)
      SLUG="${2:-}"; shift 2 ;;
    --title)
      TITLE="${2:-}"; shift 2 ;;
    --json)
      JSON=1; shift ;;
    --project-layout)
      PROJECT_LAYOUT=1; shift ;;
    --no-project-layout)
      PROJECT_LAYOUT=0; shift ;;
    -h|--help)
      usage; exit 0 ;;
    --*)
      die "unknown option: $1" ;;
    *)
      if [ -z "$TITLE" ]; then
        TITLE="$1"
      else
        TITLE="$TITLE $1"
      fi
      shift ;;
  esac
done

if [ -z "$ROOT" ]; then
  ROOT="$(git rev-parse --show-toplevel 2>/dev/null || pwd)"
fi

case "$ROOT" in
  /|/System|/System/*|/Library|/Library/*|/bin|/bin/*|/sbin|/sbin/*|/usr|/usr/bin|/usr/sbin|/private|/private/tmp|/tmp)
    die "refusing unsafe project root: $ROOT" ;;
esac

mkdir -p "$ROOT"
ROOT="$(cd "$ROOT" && pwd)"

if [ -z "$TITLE" ]; then
  TITLE="Task work log"
fi

slugify() {
  printf '%s' "$1" \
    | tr '[:upper:]' '[:lower:]' \
    | sed -E 's/[^a-z0-9._-]+/-/g; s/^-+//; s/-+$//; s/-{2,}/-/g' \
    | cut -c 1-80
}

if [ -z "$SLUG" ]; then
  base="$(slugify "$TITLE")"
  [ -n "$base" ] || base="task"
  SLUG="$(date +%Y-%m-%d)-$base"
else
  SLUG="$(slugify "$SLUG")"
fi
[ -n "$SLUG" ] || SLUG="$(date +%Y-%m-%d)-task"

create_if_missing() {
  local path="$1"
  local content="$2"
  if [ ! -e "$path" ]; then
    mkdir -p "$(dirname "$path")"
    printf '%s\n' "$content" > "$path"
  fi
}

today="$(date +%Y-%m-%d)"

mkdir -p "$ROOT/docs/work-log/_template"

create_if_missing "$ROOT/docs/work-log/_template/context.md" "# Context

- Task:
- Created:
- Request:
- Evidence:
- Constraints:
- Decisions:
- Related files:
"

create_if_missing "$ROOT/docs/work-log/_template/plan.md" "# Plan

- Target outcome:
- Approach:
- Expected change areas:
- Validation strategy:
- Rollback or risk notes:

## Steps

1. [ ] Capture context and acceptance criteria.
2. [ ] Implement the smallest safe change.
3. [ ] Run targeted validation.
4. [ ] Update checklist and remaining risks.
"

create_if_missing "$ROOT/docs/work-log/_template/checklist.md" "# Checklist

- [ ] Context captured in context.md
- [ ] Plan captured in plan.md
- [ ] Acceptance criteria are explicit
- [ ] Implementation completed or intentionally deferred
- [ ] Tests/lint/typecheck run as applicable
- [ ] Remaining risks documented
- [ ] Final outcome summarized
"

if [ "$PROJECT_LAYOUT" = "1" ] || [ "$PROJECT_LAYOUT" = "true" ]; then
  mkdir -p "$ROOT/fe" "$ROOT/db" "$ROOT/.project"
  : > "$ROOT/fe/.gitkeep"
  : > "$ROOT/db/.gitkeep"
  : > "$ROOT/.project/.gitkeep"
fi

WORKLOG_DIR="$ROOT/docs/work-log/$SLUG"
mkdir -p "$WORKLOG_DIR"

create_if_missing "$WORKLOG_DIR/context.md" "# Context

- Task: $TITLE
- Created: $today
- Request:
- Evidence:
- Constraints:
- Decisions:
- Related files:
"

create_if_missing "$WORKLOG_DIR/plan.md" "# Plan

- Target outcome:
- Approach:
- Expected change areas:
- Validation strategy:
- Rollback or risk notes:

## Steps

1. [ ] Capture context and acceptance criteria.
2. [ ] Implement the smallest safe change.
3. [ ] Run targeted validation.
4. [ ] Update checklist and remaining risks.
"

create_if_missing "$WORKLOG_DIR/checklist.md" "# Checklist

- [ ] Context captured in context.md
- [ ] Plan captured in plan.md
- [ ] Acceptance criteria are explicit
- [ ] Implementation completed or intentionally deferred
- [ ] Tests/lint/typecheck run as applicable
- [ ] Remaining risks documented
- [ ] Final outcome summarized
"

if [ "$JSON" -eq 1 ]; then
  python3 - "$ROOT" "$WORKLOG_DIR" "$SLUG" "$TITLE" <<'PY'
import json
import sys
root, path, slug, title = sys.argv[1:]
print(json.dumps({
    "root": root,
    "work_log_dir": path,
    "slug": slug,
    "title": title,
    "files": {
        "context": f"{path}/context.md",
        "plan": f"{path}/plan.md",
        "checklist": f"{path}/checklist.md",
    },
}, ensure_ascii=False))
PY
else
  printf '%s\n' "$WORKLOG_DIR"
fi
