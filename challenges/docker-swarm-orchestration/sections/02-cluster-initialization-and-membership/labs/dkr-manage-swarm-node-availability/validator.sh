#!/bin/bash
set -euo pipefail

OUT="$HOME/sw-labs/availability/state.txt"
if [[ ! -f "$OUT" ]]; then
  echo "FAIL: $OUT does not exist."
  exit 1
fi

CUR=$(docker node inspect self -f '{{.Spec.Availability}}')
if [[ "$CUR" != "active" ]]; then
  echo "FAIL: Node availability must be restored to active (got $CUR)."
  exit 1
fi

grep -q "^PAUSED_STATE=pause$" "$OUT" || { echo "FAIL: PAUSED_STATE=pause missing"; exit 1; }
grep -q "^RESTORED_STATE=active$" "$OUT" || { echo "FAIL: RESTORED_STATE=active missing"; exit 1; }

echo "PASS: Swarm node availability transitions verified."

