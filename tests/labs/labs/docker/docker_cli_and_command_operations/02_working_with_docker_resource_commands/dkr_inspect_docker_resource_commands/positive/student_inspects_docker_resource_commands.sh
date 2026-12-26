#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Inspects Docker Resource Commands
# Module: docker-cli-and-command-operations
# Section: 02-working-with-docker-resource-commands
# Lab ID: dkr-inspect-docker-resource-commands
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-inspect-docker-resource-commands"

# Step 1: Explore containers, images, and networks
student_exec \
  --step-name "List Docker networks and images" \
  --cmd "docker network ls && docker image ls" \
  --expect-exit-code 0 \
  --expect-stdout-contains "bridge"

# Step 2: Count resources and save to resource_counts.txt
student_exec \
  --step-name "Write resource counts to resource_counts.txt" \
  --cmd "mkdir -p \"\$HOME/docker-cli\" && printf 'containers=%s\nimages=%s\nnetworks=%s\n' \"\$(docker container ls -aq | wc -l | xargs)\" \"\$(docker image ls -q | wc -l | xargs)\" \"\$(docker network ls -q | wc -l | xargs)\" > \"\$HOME/docker-cli/resource_counts.txt\"" \
  --expect-exit-code 0

# Step 3: Self-verify resource_counts.txt
student_exec \
  --step-name "Verify resource_counts.txt contents" \
  --cmd "cat \"\$HOME/docker-cli/resource_counts.txt\"" \
  --expect-exit-code 0 \
  --expect-stdout-contains "networks="

# Step 4: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Docker resource counts verified."

