#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Diagnoses Container Name Resolution Failure
# Module: docker-dns-and-service-discovery
# Section: 06-dns-and-service-discovery-troubleshooting
# Lab ID: dkr-diagnose-container-name-resolution-failure
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-diagnose-container-name-resolution-failure"

# Step 1: Inspect dns-broken-2 /etc/resolv.conf to see why name resolution fails
student_exec \
  --step-name "Inspect /etc/resolv.conf inside dns-broken-2" \
  --cmd "docker exec dns-broken-2 cat /etc/resolv.conf" \
  --expect-exit-code 0

# Step 2: Create dns-fixed-net and connect both containers
student_exec \
  --step-name "Create dns-fixed-net and connect dns-broken-1 and dns-broken-2" \
  --cmd "docker network create dns-fixed-net && docker network connect dns-fixed-net dns-broken-1 && docker network connect dns-fixed-net dns-broken-2" \
  --expect-exit-code 0

# Step 3: Verify dns-broken-2 can reach http://dns-broken-1
student_exec \
  --step-name "Verify dns-broken-2 reaches http://dns-broken-1" \
  --cmd "docker exec dns-broken-2 wget -qO- http://dns-broken-1" \
  --expect-exit-code 0 \
  --expect-stdout-contains "nginx"

# Step 4: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Container name resolution restored via user-defined network."

