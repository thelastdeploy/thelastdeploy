#!/usr/bin/env bash
set -euo pipefail

LOG_FILE="$HOME/bk-labs/progress-out/plain-build.log"
if ! docker image inspect bk-progress:1.0 >/dev/null 2>&1; then
  echo "FAIL: Image 'bk-progress:1.0' not found."
  exit 1
fi

if [ ! -f "$LOG_FILE" ]; then
  echo "FAIL: $LOG_FILE does not exist."
  exit 1
fi

if ! grep -q "PROGRESS_STEP_OUTPUT" "$LOG_FILE"; then
  echo "FAIL: $LOG_FILE does not contain 'PROGRESS_STEP_OUTPUT'. Make sure you used --no-cache --progress=plain and redirected stderr (2>&1)."
  exit 1
fi

echo "PASS: BuildKit plain progress output captured cleanly."

