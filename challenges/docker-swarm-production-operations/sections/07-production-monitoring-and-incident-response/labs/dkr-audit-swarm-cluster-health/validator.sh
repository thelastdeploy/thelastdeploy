#!/bin/bash
set -euo pipefail

OUT="$HOME/swops-labs/health-audit/health.txt"
if [[ ! -f "$OUT" ]]; then
  echo "FAIL: $OUT does not exist."
  exit 1
fi

MGRS=$(docker info --format '{{.Swarm.Managers}}')
grep -q "^SWARM_STATE=active$" "$OUT" || { echo "FAIL: SWARM_STATE=active missing"; exit 1; }
grep -q "^NODE_STATE=ready$" "$OUT" || { echo "FAIL: NODE_STATE=ready missing"; exit 1; }
grep -q "^MANAGERS=$MGRS$" "$OUT" || { echo "FAIL: MANAGERS mismatch (expected $MGRS)"; exit 1; }
grep -q "^SWOPS_HEALTH_SVC=1/1$" "$OUT" || { echo "FAIL: SWOPS_HEALTH_SVC=1/1 missing"; exit 1; }

echo "PASS: Swarm cluster health audited."

