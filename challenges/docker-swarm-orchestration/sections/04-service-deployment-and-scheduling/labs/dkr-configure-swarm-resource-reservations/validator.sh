#!/bin/bash
set -euo pipefail

OUT="$HOME/sw-labs/resources/limits.txt"
if [[ ! -f "$OUT" ]]; then
  echo "FAIL: $OUT does not exist."
  exit 1
fi

RMEM=$(docker service inspect -f '{{.Spec.TaskTemplate.Resources.Reservations.MemoryBytes}}' sw-res-svc 2>/dev/null || echo 0)
LMEM=$(docker service inspect -f '{{.Spec.TaskTemplate.Resources.Limits.MemoryBytes}}' sw-res-svc 2>/dev/null || echo 0)
if [[ "$RMEM" -ne 33554432 || "$LMEM" -ne 67108864 ]]; then
  echo "FAIL: Expected 33554432 / 67108864 memory bytes (got $RMEM / $LMEM)."
  exit 1
fi

grep -q "^RESERVE_MEM_BYTES=33554432$" "$OUT" || { echo "FAIL: RESERVE_MEM_BYTES=33554432 missing"; exit 1; }
grep -q "^LIMIT_MEM_BYTES=67108864$" "$OUT" || { echo "FAIL: LIMIT_MEM_BYTES=67108864 missing"; exit 1; }

echo "PASS: Swarm resource reservations and limits verified."

