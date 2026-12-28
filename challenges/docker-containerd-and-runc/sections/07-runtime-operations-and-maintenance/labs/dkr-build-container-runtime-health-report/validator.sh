#!/usr/bin/env bash
set -euo pipefail

DIR="$HOME/cr-labs/rt-health"
if [ ! -x "$DIR/runtime-health.sh" ]; then
  echo "FAIL: $DIR/runtime-health.sh does not exist or is not executable."
  exit 1
fi

if [ ! -f "$DIR/health-report.txt" ] || ! grep -qx "status=HEALTHY" "$DIR/health-report.txt"; then
  echo "FAIL: $DIR/health-report.txt must contain 'status=HEALTHY'."
  exit 1
fi

echo "PASS: Container runtime health report script verified."

