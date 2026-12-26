#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Exposes Container Ports
# Module: dockerfile-fundamentals
# Section: 03-image-metadata-and-runtime-defaults
# Lab ID: dkr-expose-container-ports
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-expose-container-ports"

# Step 1: Inspect workspace directory
student_exec \
  --step-name "Check $HOME/df-labs/expose workspace" \
  --cmd "ls -la \"\$HOME/df-labs/expose\"" \
  --expect-exit-code 0

# Step 2: Write Dockerfile with EXPOSE instructions and build df-expose:1.0
student_exec \
  --step-name "Write Dockerfile with EXPOSE 8080/tcp and 8443/tcp" \
  --cmd "printf 'FROM alpine:3.18.5\nEXPOSE 8080/tcp 8443/tcp\n' > \"\$HOME/df-labs/expose/Dockerfile\"" \
  --expect-exit-code 0

student_exec \
  --step-name "Build image df-expose:1.0" \
  --cmd "docker build -t df-expose:1.0 \"\$HOME/df-labs/expose\"" \
  --expect-exit-code 0

# Step 3: Self-verify ExposedPorts metadata
student_exec \
  --step-name "Inspect ExposedPorts on df-expose:1.0" \
  --cmd "docker image inspect df-expose:1.0 --format '{{json .Config.ExposedPorts}}'" \
  --expect-exit-code 0 \
  --expect-stdout-contains "8080/tcp"

# Step 4: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: EXPOSE ports 8080/tcp and 8443/tcp verified."
