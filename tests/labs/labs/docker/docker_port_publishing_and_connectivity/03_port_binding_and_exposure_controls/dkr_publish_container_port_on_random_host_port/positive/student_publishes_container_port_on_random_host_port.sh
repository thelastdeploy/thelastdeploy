#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Publishes Container Port on Random Host Port
# Module: docker-port-publishing-and-connectivity
# Section: 03-port-binding-and-exposure-controls
# Lab ID: dkr-publish-container-port-on-random-host-port
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-publish-container-port-on-random-host-port"

# Step 1: Run nginx:alpine with -P (--publish-all)
student_exec \
  --step-name "Run port-ephemeral-web with -P" \
  --cmd "docker run -d --name port-ephemeral-web -P nginx:alpine" \
  --expect-exit-code 0

# Step 2: Inspect assigned host port and record port number
student_exec \
  --step-name "Discover assigned host port with docker port and save to random_port.txt" \
  --cmd "mkdir -p \"\$HOME/port-labs\" && docker port port-ephemeral-web 80/tcp | head -n1 | awk -F: '{print \$NF}' > \"\$HOME/port-labs/random_port.txt\"" \
  --expect-exit-code 0

# Step 3: Self-verify recorded port
student_exec \
  --step-name "Verify random_port.txt" \
  --cmd "cat \"\$HOME/port-labs/random_port.txt\"" \
  --expect-exit-code 0

# Step 4: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Ephemeral host port published and recorded."

