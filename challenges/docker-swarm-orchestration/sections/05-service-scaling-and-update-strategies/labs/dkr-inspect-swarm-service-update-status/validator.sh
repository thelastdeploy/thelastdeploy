#!/bin/bash
set -euo pipefail

OUT="$HOME/sw-labs/update-status/status.txt"
if [[ ! -f "$OUT" ]]; then
  echo "FAIL: $OUT does not exist."
  exit 1
fi

USTATE=$(docker service inspect -f '{{.UpdateStatus.State}}' sw-upd-svc 2>/dev/null || true)
grep -q "^STATE=$USTATE$" "$OUT" || { echo "FAIL: STATE mismatch (expected $USTATE)"; exit 1; }
grep -q "^HAS_MESSAGE=true$" "$OUT" || { echo "FAIL: HAS_MESSAGE=true missing"; exit 1; }

echo "PASS: Swarm service update status inspected."

