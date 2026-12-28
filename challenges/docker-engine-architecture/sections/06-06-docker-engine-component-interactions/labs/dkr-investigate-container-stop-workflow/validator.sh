#!/bin/bash
# validator.sh — docker-engine-architecture / 06-docker-engine-component-interactions / dkr-investigate-container-stop-workflow
set -euo pipefail

FILE="$HOME/docker-arch/stop_workflow.txt"

if ! docker inspect arch-stop-flow >/dev/null 2>&1; then
  echo "FAIL: Container 'arch-stop-flow' does not exist."
  exit 1
fi

EXPECTED_STATUS=$(docker inspect arch-stop-flow --format '{{.State.Status}}')
EXPECTED_EXIT=$(docker inspect arch-stop-flow --format '{{.State.ExitCode}}')

if [ "$EXPECTED_STATUS" != "exited" ]; then
  echo "FAIL: Container 'arch-stop-flow' is not stopped (status='$EXPECTED_STATUS')."
  exit 1
fi

if [ ! -f "$FILE" ] || [ ! -s "$FILE" ]; then
  echo "FAIL: $FILE not found or is empty."
  exit 1
fi

ACTUAL_STATUS=$(grep -E '^status=' "$FILE" | head -n1 | cut -d'=' -f2- | tr -d '\r' | xargs || true)
ACTUAL_EXIT=$(grep -E '^exit_code=' "$FILE" | head -n1 | cut -d'=' -f2- | tr -d '\r' | xargs || true)

if [ "$ACTUAL_STATUS" != "$EXPECTED_STATUS" ]; then
  echo "FAIL: Expected status='$EXPECTED_STATUS', got '${ACTUAL_STATUS:-<missing>}'."
  exit 1
fi

if [ "$ACTUAL_EXIT" != "$EXPECTED_EXIT" ]; then
  echo "FAIL: Expected exit_code='$EXPECTED_EXIT', got '${ACTUAL_EXIT:-<missing>}'."
  exit 1
fi

echo "PASS: Container stop workflow verified."
exit 0

