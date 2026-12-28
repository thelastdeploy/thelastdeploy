#!/bin/bash
set -euo pipefail

OUT="$HOME/sw-labs/replicated/service.txt"
if [[ ! -f "$OUT" ]]; then
  echo "FAIL: $OUT does not exist."
  exit 1
fi

REPS=$(docker service inspect -f '{{.Spec.Mode.Replicated.Replicas}}' sw-web 2>/dev/null || echo 0)
if [[ "$REPS" -ne 3 ]]; then
  echo "FAIL: sw-web must have 3 replicas (got $REPS)."
  exit 1
fi

grep -q "^SERVICE=sw-web$" "$OUT" || { echo "FAIL: SERVICE=sw-web missing"; exit 1; }
grep -q "^REPLICAS=3$" "$OUT" || { echo "FAIL: REPLICAS=3 missing"; exit 1; }

echo "PASS: Replicated Swarm service created."

