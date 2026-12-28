#!/bin/bash
set -euo pipefail

OUT="$HOME/swops-labs/dr-practice/status.txt"
if [[ ! -f "$OUT" ]]; then
  echo "FAIL: $OUT does not exist."
  exit 1
fi

docker secret inspect swops_dr_key >/dev/null 2>&1 || { echo "FAIL: Secret swops_dr_key missing."; exit 1; }
REPS=$(docker service ls --format '{{.Name}} {{.Replicas}}' | awk '$1=="swops-dr-web"{print $2}' 2>/dev/null || true)
if [[ "$REPS" != "2/2" ]]; then
  echo "FAIL: swops-dr-web must be at 2/2 replicas (got $REPS)."
  exit 1
fi

grep -q "^DR_COMPLETE=true$" "$OUT" || { echo "FAIL: DR_COMPLETE=true missing"; exit 1; }

echo "PASS: Swarm disaster recovery exercise verified."

