#!/bin/bash
set -euo pipefail

PEND="$HOME/sw-labs/task-sched/pending.txt"
SUM="$HOME/sw-labs/task-sched/summary.txt"
if [[ ! -f "$PEND" || ! -f "$SUM" ]]; then
  echo "FAIL: Missing $PEND or $SUM."
  exit 1
fi

grep -qi "pending" "$PEND" || { echo "FAIL: $PEND does not show pending state."; exit 1; }
grep -q "^OK_RUNNING_TASKS=2$" "$SUM" || { echo "FAIL: OK_RUNNING_TASKS=2 missing"; exit 1; }
grep -q "^IMPOSSIBLE_STATE=pending$" "$SUM" || { echo "FAIL: IMPOSSIBLE_STATE=pending missing"; exit 1; }

echo "PASS: Swarm task scheduling inspected."

