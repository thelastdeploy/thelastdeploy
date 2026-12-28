#!/usr/bin/env bash
set -euo pipefail

PROJECT_DIR="$HOME/cdw-labs/interactive-run"
OUT_FILE="$PROJECT_DIR/workspace/task-output.txt"

if [ ! -f "$OUT_FILE" ]; then
  echo "FAIL: $OUT_FILE does not exist. Run the one-off task using docker compose run --rm toolbox."
  exit 1
fi

ACTUAL=$(tr -d '\r\n' < "$OUT_FILE")
if [ "$ACTUAL" != "verified-version=2.4.1" ]; then
  echo "FAIL: Expected 'verified-version=2.4.1' in $OUT_FILE, got '$ACTUAL'."
  exit 1
fi

cd "$PROJECT_DIR"
LEFTOVER=$(docker compose ps -a --format '{{.Name}}' 2>/dev/null || true)
if [ -n "$LEFTOVER" ]; then
  echo "FAIL: Leftover containers found in project ($LEFTOVER). Use --rm with docker compose run."
  exit 1
fi

echo "PASS: One-off interactive task executed cleanly with --rm and wrote $OUT_FILE."

