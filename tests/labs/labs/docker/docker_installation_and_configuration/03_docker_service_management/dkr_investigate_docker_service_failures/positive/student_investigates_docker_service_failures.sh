#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Investigates Docker Service Failures
# Module: docker-installation-and-configuration
# Section: 03-docker-service-management
# Lab ID: dkr-investigate-docker-service-failures
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-investigate-docker-service-failures"

# Step 1: Inspect service failure and malformed daemon.json
student_exec \
  --step-name "Inspect failed docker.service status and daemon.json" \
  --cmd "systemctl is-active docker.service || true; cat /etc/docker/daemon.json" \
  --expect-exit-code 0 \
  --expect-stdout-contains "invalid-json"

# Step 2: Fix /etc/docker/daemon.json with valid JSON and restart docker.service
student_exec \
  --step-name "Replace broken daemon.json with valid JSON and restart docker.service" \
  --cmd "echo '{}' | sudo tee /etc/docker/daemon.json >/dev/null && jq empty /etc/docker/daemon.json && sudo systemctl restart docker.service" \
  --expect-exit-code 0

# Step 3: Self-verify docker.service is active and responding
student_exec \
  --step-name "Verify docker.service is active and docker info succeeds" \
  --cmd "systemctl is-active docker.service && docker info --format '{{.ServerVersion}}'" \
  --expect-exit-code 0 \
  --expect-stdout-contains "active"

# Step 4: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Docker service failure diagnosed and recovered."
