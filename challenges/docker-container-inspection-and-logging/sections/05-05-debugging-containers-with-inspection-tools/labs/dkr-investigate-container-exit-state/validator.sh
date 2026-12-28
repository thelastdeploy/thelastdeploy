#!/bin/bash
# validator.sh — docker-container-inspection-and-logging / 05-debugging-containers-with-inspection-tools / dkr-investigate-container-exit-state
set -euo pipefail

FILE="$HOME/insp-labs/exit_state.txt"

if [ ! -f "$FILE" ] || [ ! -s "$FILE" ]; then
  echo "FAIL: $FILE not found or is empty."
  exit 1
fi

ST=$(grep -E '^status=' "$FILE" | head -n1 | cut -d'=' -f2- | tr -d '\r' | xargs || true)
EC=$(grep -E '^exit_code=' "$FILE" | head -n1 | cut -d'=' -f2- | tr -d '\r' | xargs || true)
OOM=$(grep -E '^oom_killed=' "$FILE" | head -n1 | cut -d'=' -f2- | tr -d '\r' | xargs || true)

if [ "$ST" != "exited" ] || [ "$EC" != "42" ] || [ "$OOM" != "false" ]; then
  echo "FAIL: Expected status=exited, exit_code=42, oom_killed=false in $FILE."
  exit 1
fi

echo "PASS: Container exit state and OOM status verified."
exit 0

