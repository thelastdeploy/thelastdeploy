#!/bin/bash
# validator.sh — docker-container-inspection-and-logging / 04-container-logs-and-log-management / dkr-filter-container-logs-by-time
set -euo pipefail

FILE="$HOME/insp-labs/recent.log"

if [ ! -f "$FILE" ] || [ ! -s "$FILE" ]; then
  echo "FAIL: $FILE not found or is empty."
  exit 1
fi

if ! grep -q 'recent-event' "$FILE"; then
  echo "FAIL: Expected 'recent-event' in $FILE."
  exit 1
fi

if grep -q 'early-event' "$FILE"; then
  echo "FAIL: $FILE should not contain 'early-event'."
  exit 1
fi

echo "PASS: Filtered container logs to recent output."
exit 0

