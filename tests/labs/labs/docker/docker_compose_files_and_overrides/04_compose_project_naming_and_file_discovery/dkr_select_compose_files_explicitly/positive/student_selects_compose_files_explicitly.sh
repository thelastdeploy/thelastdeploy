#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Selects Compose Files Explicitly
# Module: docker-compose-files-and-overrides
# Section: 04-compose-project-naming-and-file-discovery
# Lab ID: dkr-select-compose-files-explicitly
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-select-compose-files-explicitly"

# Step 1: Start cmp-explicit using explicit -f flags
student_exec \
  --step-name "Start cmp-explicit with compose.base.yaml and compose.qa.yaml" \
  --cmd "docker compose -p cmp-explicit -f \"\$HOME/cmp-labs/explicit/compose.base.yaml\" -f \"\$HOME/cmp-labs/explicit/compose.qa.yaml\" up -d" \
  --expect-exit-code 0

# Step 2: Verify merged qa label on app container
student_exec \
  --step-name "Verify env=qa label on cmp-explicit app container" \
  --cmd "docker inspect \"\$(docker compose -p cmp-explicit ps -q app)\" --format '{{index .Config.Labels \"env\"}}'" \
  --expect-exit-code 0 \
  --expect-stdout-contains "qa"

# Step 3: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Explicit Compose files selected and merged."

