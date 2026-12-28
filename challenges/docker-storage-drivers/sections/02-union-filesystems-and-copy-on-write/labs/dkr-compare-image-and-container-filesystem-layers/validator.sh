#!/bin/bash
set -euo pipefail

OUT="$HOME/sd-labs/cmp-layers/summary.txt"
if [[ ! -f "$OUT" ]]; then
  echo "FAIL: $OUT does not exist."
  exit 1
fi

EXPECTED_LAYERS=$(docker image inspect -f '{{len .RootFS.Layers}}' alpine:3.19)
docker diff sd-cmp-ctr | grep -q "/tmp/runtime-only.txt" || { echo "FAIL: /tmp/runtime-only.txt not found in docker diff sd-cmp-ctr."; exit 1; }

grep -q "^IMAGE_LAYERS=$EXPECTED_LAYERS$" "$OUT" || { echo "FAIL: IMAGE_LAYERS mismatch (expected $EXPECTED_LAYERS)"; exit 1; }
grep -q "^CONTAINER_DIFF_PRESENT=true$" "$OUT" || { echo "FAIL: CONTAINER_DIFF_PRESENT=true missing"; exit 1; }

echo "PASS: Image and container filesystem layers compared."

