#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Merges Multiple Compose Files
# Module: docker-compose-files-and-overrides
# Section: 05-compose-file-merging-and-override-semantics
# Lab ID: dkr-merge-multiple-compose-files
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-merge-multiple-compose-files"

# Step 1: Inspect automatic merge with docker compose config
student_exec \
  --step-name "Inspect automatic merge of compose.yaml and compose.override.yaml" \
  --cmd "cd \"\$HOME/cmp-labs/merge\" && docker compose config" \
  --expect-exit-code 0 \
  --expect-stdout-contains "frontend"

# Step 2: Start merged project in detached mode
student_exec \
  --step-name "Start merged project with docker compose up -d" \
  --cmd "cd \"\$HOME/cmp-labs/merge\" && docker compose up -d" \
  --expect-exit-code 0

# Step 3: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Automatic compose.yaml + compose.override.yaml merge verified."

