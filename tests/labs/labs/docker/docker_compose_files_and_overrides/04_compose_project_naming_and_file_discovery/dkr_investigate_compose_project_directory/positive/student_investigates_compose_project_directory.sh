#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Investigates Compose Project Directory
# Module: docker-compose-files-and-overrides
# Section: 04-compose-project-naming-and-file-discovery
# Lab ID: dkr-investigate-compose-project-directory
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-investigate-compose-project-directory"

# Step 1: Render deploy/compose.yaml with --project-directory . as JSON
student_exec \
  --step-name "Render deploy/compose.yaml with --project-directory . to projdir_rendered.json" \
  --cmd "cd \"\$HOME/cmp-labs/projdir\" && docker compose -f deploy/compose.yaml --project-directory . config --format json > \"\$HOME/cmp-labs/projdir_rendered.json\"" \
  --expect-exit-code 0

# Step 2: Self-verify project name in rendered JSON
student_exec \
  --step-name "Verify project name in projdir_rendered.json" \
  --cmd "jq -r '.name' \"\$HOME/cmp-labs/projdir_rendered.json\"" \
  --expect-exit-code 0 \
  --expect-stdout-contains "projdir"

# Step 3: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Compose --project-directory resolution verified."

