#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Evaluates Docker Daemon Exposure Risks
# Module: docker-security-fundamentals
# Section: 02-daemon-access-and-trust-boundaries
# Lab ID: dkr-evaluate-docker-daemon-exposure-risks
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-evaluate-docker-daemon-exposure-risks"

# Step 1: Inspect container mounts to find which container mounts /var/run/docker.sock
student_exec \
  --step-name "Inspect mounts on sec-safe-app and sec-risky-sock" \
  --cmd "docker inspect --format '{{.Name}} {{range .Mounts}}{{.Source}} {{end}}' sec-safe-app sec-risky-sock" \
  --expect-exit-code 0 \
  --expect-stdout-contains "/var/run/docker.sock"

# Step 2: Record exposed container name in exposed-container.txt
student_exec \
  --step-name "Write exposed container name to exposed-container.txt" \
  --cmd "echo 'sec-risky-sock' > \$HOME/sec-labs/exposure/exposed-container.txt" \
  --expect-exit-code 0

# Final step: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Container exposing /var/run/docker.sock identified."

