#!/usr/bin/env bash
set -euo pipefail
BIN_DIR="${AGENT_WORK_LOG_BIN_DIR:-$HOME/.local/bin}"
CODEX_SKILLS_DIR="${CODEX_SKILLS_DIR:-$HOME/.codex/skills}"
CLAUDE_SKILLS_DIR="${CLAUDE_SKILLS_DIR:-$HOME/.claude/skills}"
rm -f "$BIN_DIR/ensure-work-log-task" "$BIN_DIR/ensure-work-log-task.sh"
rm -f "$CODEX_SKILLS_DIR/work-log-harness" "$CLAUDE_SKILLS_DIR/work-log-harness"
echo "Uninstalled agent-work-log-harness links. The checkout itself was not removed."
