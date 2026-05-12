#!/usr/bin/env bash
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BIN_DIR="${AGENT_WORK_LOG_BIN_DIR:-$HOME/.local/bin}"
CODEX_SKILLS_DIR="${CODEX_SKILLS_DIR:-$HOME/.codex/skills}"
CLAUDE_SKILLS_DIR="${CLAUDE_SKILLS_DIR:-$HOME/.claude/skills}"

mkdir -p "$BIN_DIR" "$CODEX_SKILLS_DIR" "$CLAUDE_SKILLS_DIR"

ln -sfn "$REPO_DIR/bin/ensure-work-log-task.sh" "$BIN_DIR/ensure-work-log-task"
ln -sfn "$REPO_DIR/bin/ensure-work-log-task.sh" "$BIN_DIR/ensure-work-log-task.sh"
ln -sfn "$REPO_DIR/codex/skills/work-log-harness" "$CODEX_SKILLS_DIR/work-log-harness"
ln -sfn "$REPO_DIR/claude/skills/work-log-harness" "$CLAUDE_SKILLS_DIR/work-log-harness"

cat <<MSG
Installed agent-work-log-harness.

Command:
  $BIN_DIR/ensure-work-log-task --title "my task" --json

Skill links:
  $CODEX_SKILLS_DIR/work-log-harness
  $CLAUDE_SKILLS_DIR/work-log-harness
MSG

case ":$PATH:" in
  *":$BIN_DIR:"*) ;;
  *)
    cat <<MSG

Note: $BIN_DIR is not currently in PATH.
Add this to your shell profile if needed:
  export PATH="$BIN_DIR:\$PATH"
MSG
    ;;
esac
