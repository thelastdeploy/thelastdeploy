#!/usr/bin/env bash
set -euo pipefail

COLD="$HOME/bk-labs/analyze-steps/cold.log"
WARM="$HOME/bk-labs/analyze-steps/warm.log"

if [ ! -f "$COLD" ] || [ ! -f "$WARM" ]; then
  echo "FAIL: Both $COLD and $WARM must exist."
  exit 1
fi

if grep -q "CACHED" "$COLD"; then
  echo "FAIL: cold.log contains CACHED steps. Did you pass --no-cache for the cold build?"
  exit 1
fi

if ! grep -q "CACHED" "$WARM"; then
  echo "FAIL: warm.log does not contain CACHED steps."
  exit 1
fi

echo "PASS: Cold and warm BuildKit step logs captured and verified."

