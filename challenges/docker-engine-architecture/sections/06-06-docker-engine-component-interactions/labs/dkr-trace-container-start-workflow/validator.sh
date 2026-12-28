#!/bin/bash
# validator.sh — docker-engine-architecture / 06-docker-engine-component-interactions / dkr-trace-container-start-workflow
set -euo pipefail

FILE="$HOME/docker-arch/start_workflow.txt"

if ! docker inspect arch-start-flow >/dev/null 2>&1; then
  echo "FAIL: Container 'arch-start-flow' does not exist."
  exit 1
fi

EXPECTED_STATUS=$(docker inspect arch-start-flow --format '{{.State.Status}}')
EXPECTED_PID=$(docker inspect arch-start-flow --format '{{.State.Pid}}')

if [ "$EXPECTED_STATUS" != "running" ] || [ "$EXPECTED_PID" -le 0 ] 2>/dev/null; then
  echo "FAIL: Container 'arch-start-flow' must be running (status='$EXPECTED_STATUS', pid='$EXPECTED_PID')."
  exit 1
fi

if [ ! -f "$FILE" ] || [ ! -s "$FILE" ]; then
  echo "FAIL: $FILE not found or is empty."
  exit 1
fi

ACTUAL_STATUS=$(grep -E '^status=' "$FILE" | head -n1 | cut -d'=' -f2- | tr -d '\r' | xargs || true)
ACTUAL_PID=$(grep -E '^pid=' "$FILE" | head -n1 | cut -d'=' -f2- | tr -d '\r' | xargs || true)

if [ "$ACTUAL_STATUS" != "$EXPECTED_STATUS" ]; then
  echo "FAIL: Expected status='$EXPECTED_STATUS', got '${ACTUAL_STATUS:-<missing>}'."
  exit 1
fi

if [ "$ACTUAL_PID" != "$EXPECTED_PID" ]; then
  echo "FAIL: Expected pid='$EXPECTED_PID', got '${ACTUAL_PID:-<missing>}'."
  exit 1
fi

echo "PASS: Container start workflow verified."
exit 0

