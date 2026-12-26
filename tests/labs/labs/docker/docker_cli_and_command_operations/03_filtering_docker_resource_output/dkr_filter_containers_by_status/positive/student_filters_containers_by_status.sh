#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Filters Containers by Status
# Module: docker-cli-and-command-operations
# Section: 03-filtering-docker-resource-output
# Lab ID: dkr-filter-containers-by-status
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-filter-containers-by-status"

# Step 1: List all cli- containers to observe statuses
student_exec \
  --step-name "Inspect all cli- containers" \
  --cmd "docker ps -a --filter name=cli-" \
  --expect-exit-code 0 \
  --expect-stdout-contains "cli-job-done"

# Step 2: Filter running and exited cli- containers into files
student_exec \
  --step-name "Save running cli- container names to running.txt" \
  --cmd "mkdir -p \"\$HOME/docker-cli\" && docker ps -a --filter name=cli- --filter status=running --format '{{.Names}}' | sort > \"\$HOME/docker-cli/running.txt\"" \
  --expect-exit-code 0

student_exec \
  --step-name "Save exited cli- container names to exited.txt" \
  --cmd "docker ps -a --filter name=cli- --filter status=exited --format '{{.Names}}' | sort > \"\$HOME/docker-cli/exited.txt\"" \
  --expect-exit-code 0

# Step 3: Self-verify both files
student_exec \
  --step-name "Verify running.txt and exited.txt" \
  --cmd "cat \"\$HOME/docker-cli/running.txt\" && cat \"\$HOME/docker-cli/exited.txt\"" \
  --expect-exit-code 0 \
  --expect-stdout-contains "cli-web-1"

# Step 4: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Containers filtered by status accurately."

