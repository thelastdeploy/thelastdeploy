#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Inspects Bridge Network Gateway
# Module: docker-bridge-networking
# Section: 04-bridge-network-addressing-and-troubleshooting
# Lab ID: dkr-inspect-bridge-network-gateway
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-inspect-bridge-network-gateway"

# Step 1: Inspect gateway in network IPAM and container routing table
student_exec \
  --step-name "Check br-gw-net gateway and br-gw-box routing table" \
  --cmd "docker exec br-gw-box ip route" \
  --expect-exit-code 0 \
  --expect-stdout-contains "172.30.0.1"

# Step 2: Record gateway IP to gateway.txt
student_exec \
  --step-name "Write gateway IP to \$HOME/br-labs/gateway.txt" \
  --cmd "mkdir -p \"\$HOME/br-labs\" && printf 'gateway=%s\n' \"\$(docker network inspect br-gw-net --format '{{(index .IPAM.Config 0).Gateway}}')\" > \"\$HOME/br-labs/gateway.txt\"" \
  --expect-exit-code 0

# Step 3: Self-verify gateway.txt
student_exec \
  --step-name "Verify gateway.txt" \
  --cmd "cat \"\$HOME/br-labs/gateway.txt\"" \
  --expect-exit-code 0 \
  --expect-stdout-contains "gateway=172.30.0.1"

# Step 4: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Bridge network gateway verified."

