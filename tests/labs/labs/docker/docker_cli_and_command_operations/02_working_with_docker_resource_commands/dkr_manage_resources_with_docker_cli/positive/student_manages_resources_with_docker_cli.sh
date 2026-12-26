#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Manages Resources with Docker CLI
# Module: docker-cli-and-command-operations
# Section: 02-working-with-docker-resource-commands
# Lab ID: dkr-manage-resources-with-docker-cli
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-manage-resources-with-docker-cli"

# Step 1: Inspect existing containers to find cli-manage-old
student_exec \
  --step-name "List running containers" \
  --cmd "docker container ls" \
  --expect-exit-code 0 \
  --expect-stdout-contains "cli-manage-old"

# Step 2: Remove legacy container, create volume and network, and run cli-app-worker
student_exec \
  --step-name "Remove legacy container cli-manage-old" \
  --cmd "docker container rm -f cli-manage-old" \
  --expect-exit-code 0

student_exec \
  --step-name "Create volume cli-app-data and network cli-app-net" \
  --cmd "docker volume create cli-app-data && docker network create cli-app-net" \
  --expect-exit-code 0

student_exec \
  --step-name "Run cli-app-worker attached to network and volume" \
  --cmd "docker container run -d --name cli-app-worker --network cli-app-net -v cli-app-data:/data alpine:3.18.5 sleep 1000" \
  --expect-exit-code 0

# Step 3: Self-verify running container
student_exec \
  --step-name "Verify cli-app-worker is running" \
  --cmd "docker container ls --filter name=cli-app-worker" \
  --expect-exit-code 0 \
  --expect-stdout-contains "cli-app-worker"

# Step 4: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Docker resources created, wired, and legacy container removed."

