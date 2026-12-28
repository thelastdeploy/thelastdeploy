#!/bin/bash
# validator.sh — docker-container-inspection-and-logging / 05-debugging-containers-with-inspection-tools / dkr-identify-container-startup-failures
set -euo pipefail

FILE="$HOME/insp-labs/startup_fail.txt"

if [ ! -f "$FILE" ] || [ ! -s "$FILE" ]; then
  echo "FAIL: $FILE not found or is empty."
  exit 1
fi

EXP_EC=$(docker inspect insp-fail-start --format '{{.State.ExitCode}}')

ACT_FAIL=$(grep -E '^failed=' "$FILE" | head -n1 | cut -d'=' -f2- | tr -d '\r' | xargs || true)
ACT_EC=$(grep -E '^exit_code=' "$FILE" | head -n1 | cut -d'=' -f2- | tr -d '\r' | xargs || true)

if [ "$ACT_FAIL" != "yes" ] || [ "$ACT_EC" != "$EXP_EC" ]; then
  echo "FAIL: Expected failed=yes and exit_code=$EXP_EC in $FILE."
  exit 1
fi

echo "PASS: Container startup failure identified."
exit 0

