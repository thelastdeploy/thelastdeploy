#!/usr/bin/env bash
set -euo pipefail

LAB_ID="dkr-inspect-overlay-network-configuration"

student_exec --step-name "Inspect overlay network configuration and record fields" \
  --cmd 'DRV=$(docker network inspect -f "{{.Driver}}" on-inspect-net)
SCOPE=$(docker network inspect -f "{{.Scope}}" on-inspect-net)
ATT=$(docker network inspect -f "{{.Attachable}}" on-inspect-net)
SUB=$(docker network inspect -f "{{range .IPAM.Config}}{{.Subnet}}{{end}}" on-inspect-net)
cat << EOF > "$HOME/on-labs/inspect-overlay/config.txt"
DRIVER=$DRV
SCOPE=$SCOPE
ATTACHABLE=$ATT
SUBNET=$SUB
EOF
cat "$HOME/on-labs/inspect-overlay/config.txt"' \
  --expect-exit-code 0 \
  --expect-stdout-contains "DRIVER=overlay"

student_exec --step-name "Verify lab check passes" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Overlay network configuration inspected."

