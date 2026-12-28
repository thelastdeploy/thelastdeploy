#!/bin/bash
set -euo pipefail

OUT="$HOME/swops-labs/ha-topo/eval.txt"
if [[ ! -f "$OUT" ]]; then
  echo "FAIL: $OUT does not exist."
  exit 1
fi

MGRS=$(docker info --format '{{.Swarm.Managers}}')
NODES=$(docker info --format '{{.Swarm.Nodes}}')
HA="false"
if [[ "$MGRS" -ge 3 && $((MGRS % 2)) -eq 1 ]]; then
  HA="true"
fi

grep -q "^LIVE_MANAGERS=$MGRS$" "$OUT" || { echo "FAIL: LIVE_MANAGERS mismatch (expected $MGRS)"; exit 1; }
grep -q "^LIVE_NODES=$NODES$" "$OUT" || { echo "FAIL: LIVE_NODES mismatch (expected $NODES)"; exit 1; }
grep -q "^HA_READY=$HA$" "$OUT" || { echo "FAIL: HA_READY mismatch (expected $HA)"; exit 1; }
grep -q "^RECOMMENDED_PROD_MANAGERS=3$" "$OUT" || { echo "FAIL: RECOMMENDED_PROD_MANAGERS=3 missing"; exit 1; }

echo "PASS: Swarm manager HA topology evaluated."

