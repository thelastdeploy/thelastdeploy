#!/bin/bash
set -euo pipefail

OUT="$HOME/on-labs/peer-state/peers.txt"
if [[ ! -f "$OUT" ]]; then
  echo "FAIL: $OUT does not exist."
  exit 1
fi

PEERS=$(docker network inspect -f '{{len .Peers}}' on-peer-net)
NODES=$(docker node ls -q | wc -l | tr -d ' ')
TOPO="single-node"
[[ "$NODES" -ge 2 ]] && TOPO="multi-node"

grep -q "^PEER_COUNT=$PEERS$" "$OUT" || { echo "FAIL: PEER_COUNT mismatch (expected $PEERS)"; exit 1; }
grep -q "^NODE_COUNT=$NODES$" "$OUT" || { echo "FAIL: NODE_COUNT mismatch (expected $NODES)"; exit 1; }
grep -q "^TOPOLOGY=$TOPO$" "$OUT" || { echo "FAIL: TOPOLOGY mismatch (expected $TOPO)"; exit 1; }

echo "PASS: Overlay network peer state inspected."

