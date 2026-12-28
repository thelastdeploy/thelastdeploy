#!/usr/bin/env bash
set -euo pipefail

DIR="$HOME/rti-labs/diag-report"
if [ ! -x "$DIR/rt-diag.sh" ]; then
  echo "FAIL: $DIR/rt-diag.sh does not exist or is not executable."
  exit 1
fi

if [ ! -f "$DIR/report.json" ] || ! jq -e '.status=="running" and (.pid > 0) and (.exit_code == 0) and (.oom_killed == false)' "$DIR/report.json" >/dev/null 2>&1; then
  echo "FAIL: $DIR/report.json missing or does not contain valid runtime diagnostic fields."
  exit 1
fi

echo "PASS: Container runtime diagnostic report script verified."

