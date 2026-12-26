#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Validates Daemon Configuration
# Module: docker-installation-and-configuration
# Section: 04-docker-daemon-configuration
# Lab ID: dkr-validate-daemon-configuration
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-validate-daemon-configuration"

# Step 1: Inspect broken daemon.json and observe validation failure
student_exec \
  --step-name "Inspect /etc/docker/daemon.json" \
  --cmd "cat /etc/docker/daemon.json" \
  --expect-exit-code 0 \
  --expect-stdout-contains "live-restore"

# Step 2: Fix trailing comma syntax error in /etc/docker/daemon.json
student_exec \
  --step-name "Fix JSON syntax while preserving live-restore" \
  --cmd "printf '{\n  \"live-restore\": true\n}\n' | sudo tee /etc/docker/daemon.json >/dev/null" \
  --expect-exit-code 0

# Step 3: Self-verify with jq and dockerd --validate
student_exec \
  --step-name "Validate fixed daemon.json with jq and dockerd --validate" \
  --cmd "jq empty /etc/docker/daemon.json && sudo dockerd --validate --config-file /etc/docker/daemon.json" \
  --expect-exit-code 0

# Step 4: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: daemon.json syntax fixed and validated with dockerd --validate."
