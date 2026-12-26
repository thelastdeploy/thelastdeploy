#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Configures Docker Data Root
# Module: docker-installation-and-configuration
# Section: 04-docker-daemon-configuration
# Lab ID: dkr-configure-docker-data-root
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-configure-docker-data-root"

# Step 1: Check current DockerRootDir
student_exec \
  --step-name "Inspect current DockerRootDir" \
  --cmd "docker info --format '{{.DockerRootDir}}'" \
  --expect-exit-code 0 \
  --expect-stdout-contains "/var/lib/docker"

# Step 2: Create /var/lib/docker-custom and configure daemon.json
student_exec \
  --step-name "Create /var/lib/docker-custom and update daemon.json" \
  --cmd "sudo mkdir -p /var/lib/docker-custom && printf '{\n  \"data-root\": \"/var/lib/docker-custom\"\n}\n' | sudo tee /etc/docker/daemon.json >/dev/null" \
  --expect-exit-code 0

# Step 3: Restart docker.service and verify DockerRootDir
student_exec \
  --step-name "Restart docker.service and verify new data-root" \
  --cmd "sudo systemctl restart docker.service && docker info --format '{{.DockerRootDir}}'" \
  --expect-exit-code 0 \
  --expect-stdout-contains "/var/lib/docker-custom"

# Step 4: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Docker data-root configured to /var/lib/docker-custom."
