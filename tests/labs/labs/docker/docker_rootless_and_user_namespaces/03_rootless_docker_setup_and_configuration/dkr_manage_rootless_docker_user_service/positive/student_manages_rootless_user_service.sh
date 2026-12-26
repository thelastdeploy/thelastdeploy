#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Manages Rootless Docker User Service
# Module: docker-rootless-and-user-namespaces
# Section: 03-rootless-docker-setup-and-configuration
# Lab ID: dkr-manage-rootless-docker-user-service
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-manage-rootless-docker-user-service"

# Step 1: Complete staged systemd user unit docker.service
student_exec \
  --step-name "Configure staged rootless docker.service unit" \
  --cmd "cat <<'EOF' > \$HOME/rl-labs/user-svc/.config/systemd/user/docker.service
[Unit]
Description=Docker Application Container Engine (Rootless)

[Service]
ExecStart=/usr/bin/dockerd-rootless.sh
Restart=always

[Install]
WantedBy=default.target
EOF" \
  --expect-exit-code 0

# Step 2: Record DOCKER_HOST socket URI in docker-host.txt
student_exec \
  --step-name "Write DOCKER_HOST socket URI to docker-host.txt" \
  --cmd "echo 'unix:///run/user/1000/docker.sock' > \$HOME/rl-labs/user-svc/docker-host.txt" \
  --expect-exit-code 0

# Final step: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Rootless Docker systemd user unit and DOCKER_HOST URI verified."
