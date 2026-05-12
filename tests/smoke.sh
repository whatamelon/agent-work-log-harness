#!/usr/bin/env bash
set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

git -C "$TMP" init -q
OUT="$($SCRIPT_DIR/bin/ensure-work-log-task.sh --root "$TMP" --title "Harness Smoke Test" --json)"
python3 - "$OUT" <<'PY'
import json
import pathlib
import sys
payload = json.loads(sys.argv[1])
root = pathlib.Path(payload["root"])
work = pathlib.Path(payload["work_log_dir"])
required = [
    work / "context.md",
    work / "plan.md",
    work / "checklist.md",
    root / "docs/work-log/_template/context.md",
    root / "docs/work-log/_template/plan.md",
    root / "docs/work-log/_template/checklist.md",
]
missing = [str(path) for path in required if not path.exists()]
if missing:
    raise SystemExit("missing files: " + ", ".join(missing))
PY
# Idempotence: second run must not fail or rewrite existing files.
$SCRIPT_DIR/bin/ensure-work-log-task.sh --root "$TMP" --slug "smoke" --title "Smoke" >/dev/null
$SCRIPT_DIR/bin/ensure-work-log-task.sh --root "$TMP" --slug "smoke" --title "Smoke" >/dev/null

echo "smoke ok"
