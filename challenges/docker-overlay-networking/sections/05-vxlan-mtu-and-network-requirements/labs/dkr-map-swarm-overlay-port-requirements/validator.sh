#!/bin/bash
set -euo pipefail

OUT="$HOME/on-labs/ports/requirements.txt"
if [[ ! -f "$OUT" ]]; then
  echo "FAIL: $OUT does not exist."
  exit 1
fi

grep -q "^SWARM_CONTROL_PORT=2377/tcp$" "$OUT" || { echo "FAIL: SWARM_CONTROL_PORT=2377/tcp missing"; exit 1; }
grep -q "^GOSSIP_PORTS=7946/tcp,7946/udp$" "$OUT" || { echo "FAIL: GOSSIP_PORTS=7946/tcp,7946/udp missing"; exit 1; }
grep -q "^VXLAN_PORT=4789/udp$" "$OUT" || { echo "FAIL: VXLAN_PORT=4789/udp missing"; exit 1; }
grep -q "^ENCRYPTED_PROTOCOL=50$" "$OUT" || { echo "FAIL: ENCRYPTED_PROTOCOL=50 missing"; exit 1; }

echo "PASS: Swarm overlay port requirements mapped."

