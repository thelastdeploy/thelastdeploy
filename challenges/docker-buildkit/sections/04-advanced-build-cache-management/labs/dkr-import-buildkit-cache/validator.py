#!/usr/bin/env bash
set -euo pipefail

LOG_FILE="$HOME/bk-labs/cache-import/import.log"

if ! docker image inspect bk-cache-imp:1.0 >/dev/null 2>&1; then
  echo "FAIL: Image 'bk-cache-imp:1.0' not found."
  exit 1
fi

if [ ! -f "$LOG_FILE" ]; then
  echo "FAIL: $LOG_FILE does not exist."
  exit 1
fi

if ! grep -qi "importing cache manifest" "$LOG_FILE" && ! grep -q "CACHED" "$LOG_FILE"; then
  echo "FAIL: $LOG_FILE does not show cache import or CACHED steps."
  exit 1
fi

echo "PASS: BuildKit cache imported and verified in $LOG_FILE."

