#!/bin/bash
set -euo pipefail

OUT="$HOME/sw-labs/rolling/update.txt"
if [[ ! -f "$OUT" ]]; then
  echo "FAIL: $OUT does not exist."
  exit 1
fi

PAR=$(docker service inspect -f '{{.Spec.UpdateConfig.Parallelism}}' sw-roll-svc 2>/dev/null || echo 0)
ORD=$(docker service inspect -f '{{.Spec.UpdateConfig.Order}}' sw-roll-svc 2>/dev/null || true)
if [[ "$PAR" -ne 1 || "$ORD" != "start-first" ]]; then
  echo "FAIL: Expected Parallelism=1 and Order=start-first (got $PAR / $ORD)."
  exit 1
fi

grep -q "^PARALLELISM=1$" "$OUT" || { echo "FAIL: PARALLELISM=1 missing"; exit 1; }
grep -q "^ORDER=start-first$" "$OUT" || { echo "FAIL: ORDER=start-first missing"; exit 1; }

echo "PASS: Swarm rolling update configuration verified."

