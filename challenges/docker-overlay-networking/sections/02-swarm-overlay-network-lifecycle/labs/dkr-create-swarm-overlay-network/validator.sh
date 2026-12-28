#!/bin/bash
set -euo pipefail

OUT="$HOME/on-labs/create-overlay/result.txt"
if [[ ! -f "$OUT" ]]; then
  echo "FAIL: $OUT does not exist."
  exit 1
fi

DRV=$(docker network inspect -f '{{.Driver}}' on-app-net 2>/dev/null || true)
SCOPE=$(docker network inspect -f '{{.Scope}}' on-app-net 2>/dev/null || true)
if [[ "$DRV" != "overlay" || "$SCOPE" != "swarm" ]]; then
  echo "FAIL: on-app-net must have Driver=overlay and Scope=swarm (got $DRV / $SCOPE)."
  exit 1
fi

grep -q "^DRIVER=overlay$" "$OUT" || { echo "FAIL: DRIVER=overlay missing"; exit 1; }
grep -q "^SCOPE=swarm$" "$OUT" || { echo "FAIL: SCOPE=swarm missing"; exit 1; }

echo "PASS: Swarm overlay network created."

