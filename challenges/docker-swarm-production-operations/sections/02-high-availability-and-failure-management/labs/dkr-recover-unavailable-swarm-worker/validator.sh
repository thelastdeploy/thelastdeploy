#!/bin/bash
set -euo pipefail

OUT="$HOME/swops-labs/worker-recover/recovered.txt"
if [[ ! -f "$OUT" ]]; then
  echo "FAIL: $OUT does not exist."
  exit 1
fi

AVAIL=$(docker node inspect self -f '{{.Spec.Availability}}')
REPS=$(docker service ls --format '{{.Name}} {{.Replicas}}' | awk '$1=="swops-rec-svc"{print $2}' 2>/dev/null || true)
if [[ "$AVAIL" != "active" || "$REPS" != "2/2" ]]; then
  echo "FAIL: Expected availability=active and replicas=2/2 (got $AVAIL / $REPS)."
  exit 1
fi

grep -q "^AVAILABILITY=active$" "$OUT" || { echo "FAIL: AVAILABILITY=active missing"; exit 1; }
grep -q "^REPLICAS=2/2$" "$OUT" || { echo "FAIL: REPLICAS=2/2 missing"; exit 1; }

echo "PASS: Unavailable Swarm node recovered and service converged."

