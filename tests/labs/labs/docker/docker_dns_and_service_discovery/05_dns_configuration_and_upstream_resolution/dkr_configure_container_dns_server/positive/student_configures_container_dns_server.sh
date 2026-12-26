#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Configures Container DNS Server
# Module: docker-dns-and-service-discovery
# Section: 05-dns-configuration-and-upstream-resolution
# Lab ID: dkr-configure-container-dns-server
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-configure-container-dns-server"

# Step 1: Run dns-custom-resolver with custom DNS servers 1.1.1.1 and 8.8.8.8
student_exec \
  --step-name "Run dns-custom-resolver with --dns 1.1.1.1 --dns 8.8.8.8" \
  --cmd "docker run -d --name dns-custom-resolver --dns 1.1.1.1 --dns 8.8.8.8 alpine:3.18.5 sleep 1000" \
  --expect-exit-code 0

# Step 2: Inspect HostConfig.Dns
student_exec \
  --step-name "Verify HostConfig.Dns on dns-custom-resolver" \
  --cmd "docker inspect dns-custom-resolver --format '{{json .HostConfig.Dns}}'" \
  --expect-exit-code 0 \
  --expect-stdout-contains "1.1.1.1"

# Step 3: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Custom DNS servers configured on container."

