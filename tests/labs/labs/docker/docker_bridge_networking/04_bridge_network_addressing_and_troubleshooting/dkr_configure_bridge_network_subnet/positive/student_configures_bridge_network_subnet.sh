#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Configures Bridge Network Subnet
# Module: docker-bridge-networking
# Section: 04-bridge-network-addressing-and-troubleshooting
# Lab ID: dkr-configure-bridge-network-subnet
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-configure-bridge-network-subnet"

# Step 1: Create bridge network with custom subnet and gateway
student_exec \
  --step-name "Create bridge network br-custom-cidr with subnet and gateway" \
  --cmd "docker network create --driver bridge --subnet 172.28.0.0/24 --gateway 172.28.0.1 br-custom-cidr" \
  --expect-exit-code 0

# Step 2: Inspect IPAM configuration
student_exec \
  --step-name "Verify subnet and gateway on br-custom-cidr" \
  --cmd "docker network inspect br-custom-cidr --format '{{(index .IPAM.Config 0).Subnet}} {{(index .IPAM.Config 0).Gateway}}'" \
  --expect-exit-code 0 \
  --expect-stdout-contains "172.28.0.0/24 172.28.0.1"

# Step 3: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Custom bridge subnet and gateway configured."

