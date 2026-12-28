#!/bin/bash
set -euo pipefail

OUT="$HOME/swops-labs/res-pressure/status.txt"
if [[ ! -f "$OUT" ]]; then
  echo "FAIL: $OUT does not exist."
  exit 1
fi

RMEM=$(docker service inspect -f '{{.Spec.TaskTemplate.Resources.Reservations.MemoryBytes}}' swops-heavy-svc 2>/dev/null || echo 0)
REPS=$(docker service ls --format '{{.Name}} {{.Replicas}}' | awk '$1=="swops-heavy-svc"{print $2}' 2>/dev/null || true)
if [[ "$RMEM" -ne 16777216 || "$REPS" != "1/1" ]]; then
  echo "FAIL: Expected 16m (16777216 bytes) and 1/1 replicas (got $RMEM / $REPS)."
  exit 1
fi

grep -q "^FIXED_RESERVATION=16m$" "$OUT" || { echo "FAIL: FIXED_RESERVATION=16m missing"; exit 1; }
grep -q "^REPLICAS=1/1$" "$OUT" || { echo "FAIL: REPLICAS=1/1 missing"; exit 1; }

echo "PASS: Swarm node resource pressure diagnosed and resolved."

