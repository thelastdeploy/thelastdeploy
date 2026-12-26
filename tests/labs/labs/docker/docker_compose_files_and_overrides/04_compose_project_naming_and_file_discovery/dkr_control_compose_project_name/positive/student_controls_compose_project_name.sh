#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Controls Compose Project Name
# Module: docker-compose-files-and-overrides
# Section: 04-compose-project-naming-and-file-discovery
# Lab ID: dkr-control-compose-project-name
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-control-compose-project-name"

# Step 1: Start cmp-alpha and cmp-beta instances from $HOME/cmp-labs/naming
student_exec \
  --step-name "Start isolated Compose projects cmp-alpha and cmp-beta" \
  --cmd "cd \"\$HOME/cmp-labs/naming\" && docker compose -p cmp-alpha up -d && docker compose -p cmp-beta up -d" \
  --expect-exit-code 0

# Step 2: Verify both projects are running independently
student_exec \
  --step-name "Verify cmp-alpha and cmp-beta services are running" \
  --cmd "docker compose -p cmp-alpha ps --services --filter status=running && docker compose -p cmp-beta ps --services --filter status=running" \
  --expect-exit-code 0 \
  --expect-stdout-contains "web"

# Step 3: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Isolated Compose projects 'cmp-alpha' and 'cmp-beta' running."

