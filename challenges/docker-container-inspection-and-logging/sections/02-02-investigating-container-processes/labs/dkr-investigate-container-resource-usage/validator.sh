#!/bin/bash
# validator.sh — docker-container-inspection-and-logging / 02-investigating-container-processes / dkr-investigate-container-resource-usage
set -euo pipefail

FILE="$HOME/insp-labs/stats.txt"

if [ ! -f "$FILE" ] || [ ! -s "$FILE" ]; then
  echo "FAIL: $FILE not found or is empty."
  exit 1
fi

LINE=$(tr -d '\r\n' < "$FILE" | xargs)
if [[ "$LINE" != insp-stats-app\|* ]]; then
  echo "FAIL: Expected '$FILE' to start with 'insp-stats-app|', got '$LINE'."
  exit 1
fi

if [[ "$LINE" != *"128MiB"* ]] && [[ "$LINE" != *"128"* ]]; then
  echo "FAIL: Expected memory limit (128MiB) in '$FILE', got '$LINE'."
  exit 1
fi

echo "PASS: Container resource usage snapshot recorded."
exit 0

