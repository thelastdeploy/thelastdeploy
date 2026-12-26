#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Investigates Privileged Container Risks
# Module: docker-security-fundamentals
# Section: 03-container-privileges-and-capabilities
# Lab ID: dkr-investigate-privileged-container-risks
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-investigate-privileged-container-risks"

# Step 1: Inspect HostConfig.Privileged on sec-std-demo and sec-priv-demo
student_exec \
  --step-name "Inspect HostConfig.Privileged on running containers" \
  --cmd "docker inspect --format '{{.Name}} privileged={{.HostConfig.Privileged}}' sec-std-demo sec-priv-demo" \
  --expect-exit-code 0 \
  --expect-stdout-contains "privileged=true"

# Step 2: Record privileged container name
student_exec \
  --step-name "Write sec-priv-demo to privileged-container.txt" \
  --cmd "echo 'sec-priv-demo' > \$HOME/sec-labs/priv-risks/privileged-container.txt" \
  --expect-exit-code 0

# Final step: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Privileged container identified."

