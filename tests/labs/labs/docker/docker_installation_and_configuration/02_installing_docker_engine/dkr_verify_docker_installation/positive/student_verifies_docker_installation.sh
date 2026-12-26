#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Verifies Docker Installation End-to-End
# Module: docker-installation-and-configuration
# Section: 02-installing-docker-engine
# Lab ID: dkr-verify-docker-installation
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-verify-docker-installation"

# Step 1: Verify docker CLI and compose plugin
student_exec \
  --step-name "Verify docker and docker compose versions" \
  --cmd "docker --version && docker compose version" \
  --expect-exit-code 0 \
  --expect-stdout-contains "Docker Compose"

# Step 2: Run alpine:3.18.5 container and capture output
student_exec \
  --step-name "Run test container and save output to verify.txt" \
  --cmd "mkdir -p \"\$HOME/docker-install\" && docker run --rm alpine:3.18.5 echo 'docker-ok' > \"\$HOME/docker-install/verify.txt\"" \
  --expect-exit-code 0

# Step 3: Self-verify verify.txt
student_exec \
  --step-name "Verify verify.txt contains docker-ok" \
  --cmd "cat \"\$HOME/docker-install/verify.txt\"" \
  --expect-exit-code 0 \
  --expect-stdout-contains "docker-ok"

# Step 4: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Docker Engine installation verified end-to-end."
