#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Configures Docker Group Access
# Module: docker-installation-and-configuration
# Section: 05-docker-user-access-and-permissions
# Lab ID: dkr-configure-docker-group-access
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-configure-docker-group-access"

# Step 1: Verify user devops exists and check initial groups
student_exec \
  --step-name "Check devops user and initial group membership" \
  --cmd "id -nG devops" \
  --expect-exit-code 0 \
  --expect-stdout-contains "devops"

# Step 2: Add devops to the docker group
student_exec \
  --step-name "Add devops to docker group" \
  --cmd "sudo usermod -aG docker devops" \
  --expect-exit-code 0

# Step 3: Self-verify devops group membership
student_exec \
  --step-name "Verify devops is in docker group" \
  --cmd "id -nG devops" \
  --expect-exit-code 0 \
  --expect-stdout-contains "docker"

# Step 4: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: User 'devops' added to the 'docker' group."
