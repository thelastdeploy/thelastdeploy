#!/bin/bash
set -euo pipefail

OUT="$HOME/sw-labs/constraints/placement.txt"
if [[ ! -f "$OUT" ]]; then
  echo "FAIL: $OUT does not exist."
  exit 1
fi

LBL=$(docker node inspect self -f '{{index .Spec.Labels "tier"}}' 2>/dev/null || true)
CONS=$(docker service inspect -f '{{json .Spec.TaskTemplate.Placement.Constraints}}' sw-pinned 2>/dev/null || true)
if [[ "$LBL" != "compute" ]]; then
  echo "FAIL: Node label tier=compute not set."
  exit 1
fi
echo "$CONS" | grep -q "node.labels.tier==compute" || { echo "FAIL: Placement constraint not found on sw-pinned (got $CONS)."; exit 1; }

grep -q "^CONSTRAINT=node.labels.tier==compute$" "$OUT" || { echo "FAIL: CONSTRAINT line missing in $OUT"; exit 1; }

echo "PASS: Swarm placement constraint configured."

