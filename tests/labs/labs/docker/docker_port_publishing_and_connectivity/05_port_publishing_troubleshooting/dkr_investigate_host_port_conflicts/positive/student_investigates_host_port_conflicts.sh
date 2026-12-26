#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Investigates Host Port Conflicts
# Module: docker-port-publishing-and-connectivity
# Section: 05-port-publishing-troubleshooting
# Lab ID: dkr-investigate-host-port-conflicts
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-investigate-host-port-conflicts"

# Step 1: Inspect running containers to see which port is already in use
student_exec \
  --step-name "Check running containers and published ports" \
  --cmd "docker ps --format '{{.Names}} {{.Ports}}'" \
  --expect-exit-code 0 \
  --expect-stdout-contains "8087"

# Step 2: Start port-app-2 on non-conflicting host port 8089
student_exec \
  --step-name "Start port-app-2 publishing host port 8089 to container port 80" \
  --cmd "docker run -d --name port-app-2 -p 8089:80 nginx:alpine" \
  --expect-exit-code 0

# Step 3: Verify both services respond
student_exec \
  --step-name "Verify both port-conflict-holder (8087) and port-app-2 (8089) respond" \
  --cmd "curl -sf http://localhost:8087 >/dev/null && curl -sf http://localhost:8089" \
  --expect-exit-code 0 \
  --expect-stdout-contains "nginx"

# Step 4: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Host port conflict resolved by assigning port 8089 to port-app-2."

