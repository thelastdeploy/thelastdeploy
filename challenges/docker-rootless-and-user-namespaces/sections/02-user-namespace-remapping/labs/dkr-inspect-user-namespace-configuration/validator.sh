#!/usr/bin/env bash
set -euo pipefail

OUT="$HOME/rl-labs/userns-inspect/userns-report.txt"
if [ ! -f "$OUT" ]; then
  echo "FAIL: $OUT does not exist."
  exit 1
fi

SECOPTS=$(docker info --format '{{.SecurityOptions}}')
EXPECTED_FLAG="userns-enabled=false"
if [[ "$SECOPTS" == *"name=userns"* ]]; then
  EXPECTED_FLAG="userns-enabled=true"
fi

if ! grep -qF "$SECOPTS" "$OUT" || ! grep -qx "$EXPECTED_FLAG" "$OUT"; then
  echo "FAIL: $OUT must contain SecurityOptions and '$EXPECTED_FLAG'."
  exit 1
fi

echo "PASS: User namespace configuration inspected and recorded."

