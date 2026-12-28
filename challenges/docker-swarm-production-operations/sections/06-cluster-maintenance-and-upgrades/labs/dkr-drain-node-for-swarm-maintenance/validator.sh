#!/bin/bash
set -euo pipefail

OUT="$HOME/swops-labs/drain-maint/state.txt"
if [[ ! -f "$OUT" ]]; then
  echo "FAIL: $OUT does not exist."
  exit 1
fi

AVAIL=$(docker node inspect self -f '{{.Spec.Availability}}')
RUN_CNT=$(docker ps -qf name=swops-maint-svc | wc -l | tr -d ' ')
if [[ "$AVAIL" != "drain" || "$RUN_CNT" -ne 0 ]]; then
  echo "FAIL: Node must be drained with 0 running tasks (got $AVAIL / $RUN_CNT)."
  exit 1
fi

grep -q "^AVAILABILITY=drain$" "$OUT" || { echo "FAIL: AVAILABILITY=drain missing"; exit 1; }
grep -q "^RUNNING_TASKS=0$" "$OUT" || { echo "FAIL: RUNNING_TASKS=0 missing"; exit 1; }

echo "PASS: Node drained for maintenance."

