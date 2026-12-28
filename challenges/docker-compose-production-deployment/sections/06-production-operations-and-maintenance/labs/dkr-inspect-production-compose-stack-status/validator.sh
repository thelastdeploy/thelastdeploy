#!/usr/bin/env bash
set -euo pipefail

REPORT="$HOME/cpd-labs/inspect-stack/status-report.txt"
if [ ! -f "$REPORT" ]; then
  echo "FAIL: $REPORT does not exist."
  exit 1
fi

if ! grep -q "web" "$REPORT" || ! grep -q "worker" "$REPORT"; then
  echo "FAIL: $REPORT must include both 'web' and 'worker' services from docker compose ps -a."
  exit 1
fi

echo "PASS: Production Compose stack status inspected and recorded."

