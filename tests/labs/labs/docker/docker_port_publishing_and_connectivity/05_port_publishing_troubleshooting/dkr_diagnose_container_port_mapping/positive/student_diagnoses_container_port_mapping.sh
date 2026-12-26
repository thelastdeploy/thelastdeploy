#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Diagnoses Container Port Mapping
# Module: docker-port-publishing-and-connectivity
# Section: 05-port-publishing-troubleshooting
# Lab ID: dkr-diagnose-container-port-mapping
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-diagnose-container-port-mapping"

# Step 1: Inspect current port mapping on port-wrong-map
student_exec \
  --step-name "Inspect port mapping on port-wrong-map" \
  --cmd "docker port port-wrong-map" \
  --expect-exit-code 0 \
  --expect-stdout-contains "8080/tcp"

# Step 2: Recreate port-wrong-map with -p 8084:80
student_exec \
  --step-name "Recreate port-wrong-map publishing 8084:80" \
  --cmd "docker rm -f port-wrong-map && docker run -d --name port-wrong-map -p 8084:80 nginx:alpine" \
  --expect-exit-code 0

# Step 3: Verify HTTP response on localhost:8084
student_exec \
  --step-name "Verify HTTP response on http://localhost:8084" \
  --cmd "curl -sf http://localhost:8084" \
  --expect-exit-code 0 \
  --expect-stdout-contains "nginx"

# Step 4: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Container port mapping diagnosed and fixed."

