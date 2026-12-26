#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Recovers Docker Daemon Startup
# Module: docker-installation-and-configuration
# Section: 06-docker-installation-troubleshooting
# Lab ID: dkr-recover-docker-daemon-startup
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-recover-docker-daemon-startup"

# Step 1: Inspect broken daemon.json and run dockerd --validate
student_exec \
  --step-name "Inspect /etc/docker/daemon.json and observe validation error" \
  --cmd "cat /etc/docker/daemon.json && (sudo dockerd --validate --config-file /etc/docker/daemon.json 2>&1 || true)" \
  --expect-exit-code 0 \
  --expect-stdout-contains "unknown-option"

# Step 2: Remove invalid option and validate daemon.json
student_exec \
  --step-name "Fix /etc/docker/daemon.json and validate with dockerd" \
  --cmd "echo '{}' | sudo tee /etc/docker/daemon.json >/dev/null && sudo dockerd --validate --config-file /etc/docker/daemon.json" \
  --expect-exit-code 0

# Step 3: Start docker.service and verify docker info
student_exec \
  --step-name "Start docker.service and verify docker info" \
  --cmd "sudo systemctl start docker.service && systemctl is-active docker.service && docker info --format '{{.ServerVersion}}'" \
  --expect-exit-code 0 \
  --expect-stdout-contains "active"

# Step 4: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Docker daemon startup recovered."
