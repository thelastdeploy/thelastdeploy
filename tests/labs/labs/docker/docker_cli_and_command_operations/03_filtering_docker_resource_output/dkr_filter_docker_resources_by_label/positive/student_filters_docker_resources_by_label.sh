#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Filters Docker Resources by Label
# Module: docker-cli-and-command-operations
# Section: 03-filtering-docker-resource-output
# Lab ID: dkr-filter-docker-resources-by-label
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-filter-docker-resources-by-label"

# Step 1: Explore containers and volumes by label
student_exec \
  --step-name "Inspect containers and volumes with env=prod label" \
  --cmd "docker ps -a --filter label=env=prod && docker volume ls --filter label=env=prod" \
  --expect-exit-code 0 \
  --expect-stdout-contains "cli-lbl-prod1"

# Step 2: Save filtered container and volume names
student_exec \
  --step-name "Save prod container names to prod_containers.txt" \
  --cmd "mkdir -p \"\$HOME/docker-cli\" && docker ps -a --filter label=env=prod --format '{{.Names}}' | sort > \"\$HOME/docker-cli/prod_containers.txt\"" \
  --expect-exit-code 0

student_exec \
  --step-name "Save prod volume names to prod_volumes.txt" \
  --cmd "docker volume ls --filter label=env=prod --format '{{.Name}}' | sort > \"\$HOME/docker-cli/prod_volumes.txt\"" \
  --expect-exit-code 0

# Step 3: Self-verify output files
student_exec \
  --step-name "Verify prod_containers.txt and prod_volumes.txt" \
  --cmd "cat \"\$HOME/docker-cli/prod_containers.txt\" && cat \"\$HOME/docker-cli/prod_volumes.txt\"" \
  --expect-exit-code 0 \
  --expect-stdout-contains "cli-vol-prod"

# Step 4: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Containers and volumes filtered by label accurately."

