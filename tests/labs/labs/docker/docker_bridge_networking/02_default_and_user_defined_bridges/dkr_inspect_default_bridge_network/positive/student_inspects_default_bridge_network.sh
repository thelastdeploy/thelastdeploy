#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Inspects Default Bridge Network
# Module: docker-bridge-networking
# Section: 02-default-and-user-defined-bridges
# Lab ID: dkr-inspect-default-bridge-network
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-inspect-default-bridge-network"

# Step 1: Inspect default bridge network
student_exec \
  --step-name "Inspect default bridge network properties" \
  --cmd "docker network inspect bridge --format 'driver={{.Driver}} subnet={{(index .IPAM.Config 0).Subnet}} iface={{index .Options \"com.docker.network.bridge.name\"}}'" \
  --expect-exit-code 0 \
  --expect-stdout-contains "driver=bridge"

# Step 2: Record inspected values to default_bridge.txt
student_exec \
  --step-name "Write default bridge properties to \$HOME/br-labs/default_bridge.txt" \
  --cmd "mkdir -p \"\$HOME/br-labs\" && printf 'driver=%s\nsubnet=%s\niface=%s\n' \"\$(docker network inspect bridge --format '{{.Driver}}')\" \"\$(docker network inspect bridge --format '{{(index .IPAM.Config 0).Subnet}}')\" \"\$(docker network inspect bridge --format '{{index .Options \"com.docker.network.bridge.name\"}}')\" > \"\$HOME/br-labs/default_bridge.txt\"" \
  --expect-exit-code 0

# Step 3: Self-verify file contents
student_exec \
  --step-name "Verify default_bridge.txt" \
  --cmd "cat \"\$HOME/br-labs/default_bridge.txt\"" \
  --expect-exit-code 0 \
  --expect-stdout-contains "iface=docker0"

# Step 4: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Default bridge network properties inspected."

