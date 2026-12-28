#!/bin/bash
set -euo pipefail

OUT="$HOME/swops-labs/worker-unavail/sim.txt"
if [[ ! -f "$OUT" ]]; then
  echo "FAIL: $OUT does not exist."
  exit 1
fi

AVAIL=$(docker node inspect self -f '{{.Spec.Availability}}')
if [[ "$AVAIL" != "active" ]]; then
  echo "FAIL: Node availability must be restored to active (got $AVAIL)."
  exit 1
fi

grep -q "^DRAINED_AVAILABILITY=drain$" "$OUT" || { echo "FAIL: DRAINED_AVAILABILITY=drain missing"; exit 1; }
grep -q "^PENDING_TASKS=1$" "$OUT" || { echo "FAIL: PENDING_TASKS=1 missing"; exit 1; }

echo "PASS: Swarm node unavailability simulated and restored."

