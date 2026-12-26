#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Manages Docker Service
# Module: docker-installation-and-configuration
# Section: 03-docker-service-management
# Lab ID: dkr-manage-docker-service
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-manage-docker-service"

# Step 1: Verify docker.service is initially inactive
student_exec \
  --step-name "Check initial docker.service state" \
  --cmd "systemctl is-active docker.service || true" \
  --expect-exit-code 0 \
  --expect-stdout-contains "inactive"

# Step 2: Start docker.service
student_exec \
  --step-name "Start docker.service" \
  --cmd "sudo systemctl start docker.service" \
  --expect-exit-code 0

# Step 3: Self-verify service is active and docker info responds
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
  --expect-stdout-contains "PASS: docker.service is active and responding."
