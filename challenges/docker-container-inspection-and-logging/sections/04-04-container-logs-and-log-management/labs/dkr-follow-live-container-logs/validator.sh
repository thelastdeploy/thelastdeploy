#!/bin/bash
# validator.sh — docker-container-inspection-and-logging / 04-container-logs-and-log-management / dkr-follow-live-container-logs
set -euo pipefail

FILE="$HOME/insp-labs/live.log"

if [ ! -f "$FILE" ] || [ ! -s "$FILE" ]; then
  echo "FAIL: $FILE not found or is empty."
  exit 1
fi

if ! grep -qE 'tick-[0-9]+' "$FILE"; then
  echo "FAIL: Expected 'tick-<n>' lines in $FILE."
  exit 1
fi

echo "PASS: Live container logs followed and captured."
exit 0

