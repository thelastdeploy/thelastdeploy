#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Configures Docker Daemon
# Module: docker-installation-and-configuration
# Section: 04-docker-daemon-configuration
# Lab ID: dkr-configure-docker-daemon
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-configure-docker-daemon"

# Step 1: Inspect /etc/docker directory
student_exec \
  --step-name "Check /etc/docker directory" \
  --cmd "ls -la /etc/docker" \
  --expect-exit-code 0

# Step 2: Write daemon.json with log-driver and log-opts
student_exec \
  --step-name "Configure /etc/docker/daemon.json log rotation" \
  --cmd "printf '{\n  \"log-driver\": \"json-file\",\n  \"log-opts\": {\n    \"max-size\": \"20m\",\n    \"max-file\": \"5\"\n  }\n}\n' | sudo tee /etc/docker/daemon.json >/dev/null" \
  --expect-exit-code 0

# Step 3: Validate config and restart docker.service
student_exec \
  --step-name "Validate daemon.json and restart docker.service" \
  --cmd "sudo dockerd --validate --config-file /etc/docker/daemon.json && sudo systemctl restart docker.service" \
  --expect-exit-code 0

# Step 4: Self-verify live LoggingDriver
student_exec \
  --step-name "Verify live LoggingDriver is json-file" \
  --cmd "docker info --format '{{.LoggingDriver}}'" \
  --expect-exit-code 0 \
  --expect-stdout-contains "json-file"

# Step 5: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Docker daemon log-driver and log-opts configured and active."
