#!/bin/bash
set -euo pipefail

OUT="$HOME/swops-labs/degraded/resolution.txt"
if [[ ! -f "$OUT" ]]; then
  echo "FAIL: $OUT does not exist."
  exit 1
fi

REPS=$(docker service ls --format '{{.Name}} {{.Replicas}}' | awk '$1=="swops-degraded-svc"{print $2}' 2>/dev/null || true)
if [[ "$REPS" != "2/2" ]]; then
  echo "FAIL: swops-degraded-svc must converge to 2/2 (got $REPS)."
  exit 1
fi

grep -q "^ROOT_CAUSE=unsatisfied_constraint$" "$OUT" || { echo "FAIL: ROOT_CAUSE=unsatisfied_constraint missing"; exit 1; }
grep -q "^REPLICAS=2/2$" "$OUT" || { echo "FAIL: REPLICAS=2/2 missing"; exit 1; }

echo "PASS: Degraded Swarm service diagnosed and recovered."

