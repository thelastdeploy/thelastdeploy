#!/bin/bash
set -euo pipefail

OUT="$HOME/sw-labs/converge/report.txt"
if [[ ! -f "$OUT" ]]; then
  echo "FAIL: $OUT does not exist."
  exit 1
fi

REPS=$(docker service ls --format '{{.Name}} {{.Replicas}}' 2>/dev/null | awk '$1=="sw-conv-svc"{print $2}' || true)
if [[ "$REPS" != "3/3" ]]; then
  echo "FAIL: sw-conv-svc has not converged to 3/3 (got $REPS)."
  exit 1
fi

grep -q "^SERVICE=sw-conv-svc$" "$OUT" || { echo "FAIL: SERVICE=sw-conv-svc missing"; exit 1; }
grep -q "^REPLICAS=3/3$" "$OUT" || { echo "FAIL: REPLICAS=3/3 missing"; exit 1; }
grep -q "^CONVERGED=true$" "$OUT" || { echo "FAIL: CONVERGED=true missing"; exit 1; }

echo "PASS: Swarm service convergence verified."

