#!/bin/bash
set -euo pipefail

OUT="$HOME/sw-labs/tasks/tasks.txt"
if [[ ! -f "$OUT" ]]; then
  echo "FAIL: $OUT does not exist."
  exit 1
fi

CNT=$(docker service ps -q --filter desired-state=running sw-tasks-svc | wc -l | tr -d ' ')
grep -q "^RUNNING_TASKS=$CNT$" "$OUT" || { echo "FAIL: RUNNING_TASKS mismatch (expected $CNT)"; exit 1; }
grep -q "^SERVICE=sw-tasks-svc$" "$OUT" || { echo "FAIL: SERVICE=sw-tasks-svc missing"; exit 1; }

echo "PASS: Swarm service tasks inspected."

