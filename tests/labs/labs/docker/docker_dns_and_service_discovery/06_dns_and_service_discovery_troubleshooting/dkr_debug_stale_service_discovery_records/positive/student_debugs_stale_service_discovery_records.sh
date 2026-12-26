#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Debugs Stale Service Discovery Records
# Module: docker-dns-and-service-discovery
# Section: 06-dns-and-service-discovery-troubleshooting
# Lab ID: dkr-debug-stale-service-discovery-records
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-debug-stale-service-discovery-records"

# Step 1: Inspect dns-stale-net to identify containers sharing app-backend alias
student_exec \
  --step-name "Inspect dns-stale-net containers" \
  --cmd "docker network inspect dns-stale-net --format '{{range .Containers}}{{.Name}} {{end}}'" \
  --expect-exit-code 0 \
  --expect-stdout-contains "dns-v1"

# Step 2: Remove stale container dns-v1
student_exec \
  --step-name "Remove stale container dns-v1" \
  --cmd "docker rm -f dns-v1" \
  --expect-exit-code 0

# Step 3: Verify http://app-backend resolves exclusively to dns-v2
student_exec \
  --step-name "Verify dns-probe-client reaches http://app-backend" \
  --cmd "docker exec dns-probe-client wget -qO- http://app-backend" \
  --expect-exit-code 0 \
  --expect-stdout-contains "nginx"

# Step 4: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Stale service discovery record removed."

