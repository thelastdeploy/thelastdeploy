#!/usr/bin/env bash
set -euo pipefail

LAB_ID="dkr-inspect-overlay-network-peer-state"

student_exec --step-name "Inspect overlay peer count and Swarm node topology" \
  --cmd 'PEERS=$(docker network inspect -f "{{len .Peers}}" on-peer-net) && NODES=$(docker node ls -q | wc -l | tr -d " ") && TOPO="single-node"; [ "$NODES" -ge 2 ] && TOPO="multi-node"; printf "PEER_COUNT=%s\nNODE_COUNT=%s\nTOPOLOGY=%s\n" "$PEERS" "$NODES" "$TOPO" > "$HOME/on-labs/peer-state/peers.txt" && cat "$HOME/on-labs/peer-state/peers.txt"' \
  --expect-exit-code 0 \
  --expect-stdout-contains "PEER_COUNT="

student_exec --step-name "Verify lab check passes" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Overlay network peer state inspected."

