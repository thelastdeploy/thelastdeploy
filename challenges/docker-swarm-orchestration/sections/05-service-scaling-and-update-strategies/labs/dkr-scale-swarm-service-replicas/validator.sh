#!/bin/bash
set -euo pipefail

OUT="$HOME/sw-labs/scale/scale.txt"
if [[ ! -f "$OUT" ]]; then
  echo "FAIL: $OUT does not exist."
  exit 1
fi

REPS=$(docker service inspect -f '{{.Spec.Mode.Replicated.Replicas}}' sw-scale-svc 2>/dev/null || echo 0)
if [[ "$REPS" -ne 4 ]]; then
  echo "FAIL: sw-scale-svc must have 4 replicas (got $REPS)."
  exit 1
fi

grep -q "^SERVICE=sw-scale-svc$" "$OUT" || { echo "FAIL: SERVICE=sw-scale-svc missing"; exit 1; }
grep -q "^REPLICAS=4$" "$OUT" || { echo "FAIL: REPLICAS=4 missing"; exit 1; }

echo "PASS: Swarm service scaled to 4 replicas."

