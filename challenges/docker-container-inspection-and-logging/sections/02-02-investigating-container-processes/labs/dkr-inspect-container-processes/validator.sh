#!/bin/bash
# validator.sh — docker-container-inspection-and-logging / 02-investigating-container-processes / dkr-inspect-container-processes
set -euo pipefail

FILE="$HOME/insp-labs/top_procs.txt"

if [ ! -f "$FILE" ] || [ ! -s "$FILE" ]; then
  echo "FAIL: $FILE not found or is empty."
  exit 1
fi

if ! grep -q 'sleep' "$FILE"; then
  echo "FAIL: Expected 'sleep' process in $FILE."
  exit 1
fi

COUNT=$(grep -c 'sleep' "$FILE" || true)
if [ "$COUNT" -lt 2 ]; then
  echo "FAIL: Expected at least 2 'sleep' processes in $FILE, found $COUNT."
  exit 1
fi

echo "PASS: Container processes inspected via docker top."
exit 0

