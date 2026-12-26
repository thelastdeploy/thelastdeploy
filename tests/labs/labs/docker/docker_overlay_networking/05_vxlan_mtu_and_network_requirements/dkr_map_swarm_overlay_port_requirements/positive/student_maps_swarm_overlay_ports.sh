#!/usr/bin/env bash
set -euo pipefail

LAB_ID="dkr-map-swarm-overlay-port-requirements"

student_exec --step-name "Inspect Swarm sockets and record firewall port requirements" \
  --cmd 'ss -tuln | grep -E "2377|7946" || true
cat << "EOF" > "$HOME/on-labs/ports/requirements.txt"
SWARM_CONTROL_PORT=2377/tcp
GOSSIP_PORTS=7946/tcp,7946/udp
VXLAN_PORT=4789/udp
ENCRYPTED_PROTOCOL=50
EOF
cat "$HOME/on-labs/ports/requirements.txt"' \
  --expect-exit-code 0 \
  --expect-stdout-contains "VXLAN_PORT=4789/udp"

student_exec --step-name "Verify lab check passes" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Swarm overlay port requirements mapped."

