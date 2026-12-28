#!/bin/bash
set -euo pipefail

OUT="$HOME/swops-labs/capacity/node-capacity.txt"
if [[ ! -f "$OUT" ]]; then
  echo "FAIL: $OUT does not exist."
  exit 1
fi

CPUS=$(docker node inspect self -f '{{.Description.Resources.NanoCPUs}}')
MEM=$(docker node inspect self -f '{{.Description.Resources.MemoryBytes}}')

grep -q "^NANO_CPUS=$CPUS$" "$OUT" || { echo "FAIL: NANO_CPUS mismatch (expected $CPUS)"; exit 1; }
grep -q "^MEMORY_BYTES=$MEM$" "$OUT" || { echo "FAIL: MEMORY_BYTES mismatch (expected $MEM)"; exit 1; }

echo "PASS: Swarm cluster capacity evaluated."

