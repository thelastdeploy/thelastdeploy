#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Configures Private Registry Access
# Module: docker-registry-and-image-distribution
# Section: 04-registry-authentication-and-access
# Lab ID: dkr-configure-private-registry-access
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-configure-private-registry-access"

# Step 1: Log in to localhost:5001 and pull private image
student_exec \
  --step-name "Log in to localhost:5001" \
  --cmd "echo 'tldpass123' | docker login localhost:5001 -u tlduser --password-stdin" \
  --expect-exit-code 0 \
  --expect-stdout-contains "Login Succeeded"

student_exec \
  --step-name "Pull localhost:5001/private/tool:1.0" \
  --cmd "docker pull localhost:5001/private/tool:1.0" \
  --expect-exit-code 0

# Step 2: Log out of localhost:5001
student_exec \
  --step-name "Log out of localhost:5001" \
  --cmd "docker logout localhost:5001" \
  --expect-exit-code 0

# Step 3: Self-verify image is present and credentials are removed
student_exec \
  --step-name "Verify pulled image exists locally" \
  --cmd "docker image inspect localhost:5001/private/tool:1.0 --format '{{.RepoTags}}'" \
  --expect-exit-code 0 \
  --expect-stdout-contains "localhost:5001/private/tool:1.0"

# Step 4: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Private image pulled and registry session logged out cleanly."

