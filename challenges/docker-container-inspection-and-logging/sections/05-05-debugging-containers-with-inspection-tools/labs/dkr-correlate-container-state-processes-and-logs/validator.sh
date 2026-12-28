#!/bin/bash
# validator.sh — docker-container-inspection-and-logging / 05-debugging-containers-with-inspection-tools / dkr-correlate-container-state-processes-and-logs
set -euo pipefail

FILE="$HOME/insp-labs/correlation.txt"

if [ ! -f "$FILE" ] || [ ! -s "$FILE" ]; then
  echo "FAIL: $FILE not found or is empty."
  exit 1
fi

ST=$(grep -E '^status=' "$FILE" | head -n1 | cut -d'=' -f2- | tr -d '\r' | xargs || true)
PR=$(grep -E '^process=' "$FILE" | head -n1 | cut -d'=' -f2- | tr -d '\r' | xargs || true)
LG=$(grep -E '^log=' "$FILE" | head -n1 | cut -d'=' -f2- | tr -d '\r' | xargs || true)

if [ "$ST" != "running" ] || [ "$PR" != "sleep" ] || [ "$LG" != "service-ready:port=9000" ]; then
  echo "FAIL: Expected status=running, process=sleep, log=service-ready:port=9000 in $FILE."
  exit 1
fi

echo "PASS: Container state, processes, and logs correlated."
exit 0

