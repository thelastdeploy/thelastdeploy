#!/usr/bin/env bash
set -euo pipefail

REPORT="$HOME/msb-labs/compare-size/size-report.txt"

if ! docker image inspect msb-single:1.0 >/dev/null 2>&1 || ! docker image inspect msb-multi:1.0 >/dev/null 2>&1; then
  echo "FAIL: Both msb-single:1.0 and msb-multi:1.0 must exist."
  exit 1
fi

if [ ! -f "$REPORT" ]; then
  echo "FAIL: $REPORT does not exist."
  exit 1
fi

SINGLE_ACTUAL=$(docker image inspect --format '{{.Size}}' msb-single:1.0)
MULTI_ACTUAL=$(docker image inspect --format '{{.Size}}' msb-multi:1.0)

if [ "$MULTI_ACTUAL" -ge "$SINGLE_ACTUAL" ]; then
  echo "FAIL: Expected msb-multi:1.0 ($MULTI_ACTUAL) to be smaller than msb-single:1.0 ($SINGLE_ACTUAL)."
  exit 1
fi

if ! grep -q "single=$SINGLE_ACTUAL" "$REPORT" || ! grep -q "multi=$MULTI_ACTUAL" "$REPORT"; then
  echo "FAIL: $REPORT must contain 'single=$SINGLE_ACTUAL' and 'multi=$MULTI_ACTUAL'."
  exit 1
fi

echo "PASS: Single-stage ($SINGLE_ACTUAL B) vs multi-stage ($MULTI_ACTUAL B) sizes compared and recorded."

