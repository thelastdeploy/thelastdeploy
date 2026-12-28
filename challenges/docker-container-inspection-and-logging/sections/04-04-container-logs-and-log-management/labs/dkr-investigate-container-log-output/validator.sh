#!/bin/bash
# validator.sh — docker-container-inspection-and-logging / 04-container-logs-and-log-management / dkr-investigate-container-log-output
set -euo pipefail

FILE="$HOME/insp-labs/error_line.txt"

if [ ! -f "$FILE" ] || [ ! -s "$FILE" ]; then
  echo "FAIL: $FILE not found or is empty."
  exit 1
fi

if ! grep -q 'ERROR: connection refused to db:5432' "$FILE"; then
  echo "FAIL: Expected 'ERROR: connection refused to db:5432' in $FILE."
  exit 1
fi

echo "PASS: Error log line identified and saved."
exit 0

