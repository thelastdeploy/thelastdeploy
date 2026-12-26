#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Investigates Service Discovery With Multiple Networks
# Module: docker-dns-and-service-discovery
# Section: 04-service-discovery-across-network-memberships
# Lab ID: dkr-investigate-service-discovery-with-multiple-networks
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-investigate-service-discovery-with-multiple-networks"

# Step 1: Test resolution from dns-gateway and dns-svc-1 and record results
student_exec \
  --step-name "Test multi-network DNS resolution and write multi_net.txt" \
  --cmd "mkdir -p \"\$HOME/dns-labs\" && { if docker exec dns-gateway getent hosts dns-svc-1 >/dev/null 2>&1 && docker exec dns-gateway getent hosts dns-svc-2 >/dev/null 2>&1; then echo gateway_sees_both=yes; else echo gateway_sees_both=no; fi; if docker exec dns-svc-1 getent hosts dns-svc-2 >/dev/null 2>&1; then echo svc1_sees_svc2=yes; else echo svc1_sees_svc2=no; fi; } > \"\$HOME/dns-labs/multi_net.txt\"" \
  --expect-exit-code 0

# Step 2: Self-verify multi_net.txt
student_exec \
  --step-name "Verify multi_net.txt contents" \
  --cmd "cat \"\$HOME/dns-labs/multi_net.txt\"" \
  --expect-exit-code 0 \
  --expect-stdout-contains "gateway_sees_both=yes"

# Step 3: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Multi-network service discovery behavior verified."

