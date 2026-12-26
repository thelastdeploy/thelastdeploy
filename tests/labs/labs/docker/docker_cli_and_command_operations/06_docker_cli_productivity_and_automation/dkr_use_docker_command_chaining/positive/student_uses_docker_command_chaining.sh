#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Uses Docker Command Chaining
# Module: docker-cli-and-command-operations
# Section: 06-docker-cli-productivity-and-automation
# Lab ID: dkr-use-docker-command-chaining
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-use-docker-command-chaining"

# Step 1: Preview exited cli-chain- containers before removing
student_exec \
  --step-name "List exited cli-chain- containers" \
  --cmd "docker ps -a --filter name=cli-chain- --filter status=exited" \
  --expect-exit-code 0 \
  --expect-stdout-contains "cli-chain-1"

# Step 2: Remove exited cli-chain- containers via command substitution
student_exec \
  --step-name "Remove exited cli-chain- containers using command chaining" \
  --cmd "docker rm \$(docker ps -aq --filter name=cli-chain- --filter status=exited)" \
  --expect-exit-code 0

# Step 3: Self-verify cli-chain-keep is still running
student_exec \
  --step-name "Verify cli-chain-keep remains running" \
  --cmd "docker ps --filter name=cli-chain-" \
  --expect-exit-code 0 \
  --expect-stdout-contains "cli-chain-keep"

# Step 4: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Exited containers removed via command chaining while running container preserved."

