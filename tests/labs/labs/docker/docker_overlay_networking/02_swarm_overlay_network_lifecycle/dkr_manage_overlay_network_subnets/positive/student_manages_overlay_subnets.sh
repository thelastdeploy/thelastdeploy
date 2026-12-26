#!/usr/bin/env bash
set -euo pipefail

LAB_ID="dkr-manage-overlay-network-subnets"

student_exec --step-name "Create overlay network with custom subnet and gateway" \
  --cmd 'docker network create --driver overlay --subnet 10.77.0.0/24 --gateway 10.77.0.1 on-subnet-net && SUB=$(docker network inspect -f "{{range .IPAM.Config}}{{.Subnet}}{{end}}" on-subnet-net) && GW=$(docker network inspect -f "{{range .IPAM.Config}}{{.Gateway}}{{end}}" on-subnet-net) && printf "SUBNET=%s\nGATEWAY=%s\n" "$SUB" "$GW" > "$HOME/on-labs/subnets/ipam.txt" && cat "$HOME/on-labs/subnets/ipam.txt"' \
  --expect-exit-code 0 \
  --expect-stdout-contains "SUBNET=10.77.0.0/24"

student_exec --step-name "Verify lab check passes" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Overlay network subnet and gateway verified."

