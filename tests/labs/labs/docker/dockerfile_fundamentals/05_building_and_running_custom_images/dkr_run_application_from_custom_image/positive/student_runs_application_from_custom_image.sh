#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Runs Application from Custom Image
# Module: dockerfile-fundamentals
# Section: 05-building-and-running-custom-images
# Lab ID: dkr-run-application-from-custom-image
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-run-application-from-custom-image"

# Step 1: Inspect df-run-app:1.0 default ENV
student_exec \
  --step-name "Inspect df-run-app:1.0 default environment" \
  --cmd "docker image inspect df-run-app:1.0 --format '{{.Config.Env}}'" \
  --expect-exit-code 0 \
  --expect-stdout-contains "SERVICE_NAME=billing"

# Step 2: Launch df-billing-svc with overridden env and label
student_exec \
  --step-name "Run df-billing-svc with SERVICE_NAME=billing-v2 and env=staging" \
  --cmd "docker run -d --name df-billing-svc -e SERVICE_NAME=billing-v2 -l env=staging df-run-app:1.0" \
  --expect-exit-code 0

# Step 3: Self-verify running container configuration
student_exec \
  --step-name "Verify df-billing-svc env and label" \
  --cmd "docker inspect df-billing-svc --format '{{.State.Running}} {{index .Config.Labels \"env\"}}'" \
  --expect-exit-code 0 \
  --expect-stdout-contains "true staging"

# Step 4: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Custom image launched with runtime overrides."

