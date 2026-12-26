#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Diagnoses Docker Installation
# Module: docker-installation-and-configuration
# Section: 06-docker-installation-troubleshooting
# Lab ID: dkr-diagnose-docker-installation
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-diagnose-docker-installation"

# Step 1: Confirm docker.service is initially inactive
student_exec \
  --step-name "Check docker.service initial state" \
  --cmd "systemctl is-active docker.service || true" \
  --expect-exit-code 0 \
  --expect-stdout-contains "inactive"

# Step 2: Start docker.service and verify socket
student_exec \
  --step-name "Start docker.service and verify socket" \
  --cmd "sudo systemctl start docker.service && ls -l /var/run/docker.sock" \
  --expect-exit-code 0 \
  --expect-stdout-contains "docker.sock"

# Step 3: Write diagnostic summary to diag.txt
student_exec \
  --step-name "Write diagnostic summary to diag.txt" \
  --cmd "mkdir -p \"\$HOME/docker-install\" && printf 'service=%s\nsocket=/var/run/docker.sock\nserver_version=%s\n' \"\$(systemctl is-active docker.service)\" \"\$(docker info --format '{{.ServerVersion}}')\" > \"\$HOME/docker-install/diag.txt\"" \
  --expect-exit-code 0

# Step 4: Self-verify diag.txt
student_exec \
  --step-name "Verify diag.txt contents" \
  --cmd "cat \"\$HOME/docker-install/diag.txt\"" \
  --expect-exit-code 0 \
  --expect-stdout-contains "service=active"

# Step 5: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Docker installation diagnosed and service restored."
