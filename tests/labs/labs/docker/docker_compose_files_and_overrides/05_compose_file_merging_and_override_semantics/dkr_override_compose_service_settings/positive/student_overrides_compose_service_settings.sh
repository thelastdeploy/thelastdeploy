#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Overrides Compose Service Settings
# Module: docker-compose-files-and-overrides
# Section: 05-compose-file-merging-and-override-semantics
# Lab ID: dkr-override-compose-service-settings
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-override-compose-service-settings"

# Step 1: Create compose.prod.yaml overriding api command and restart policy
student_exec \
  --step-name "Create \$HOME/cmp-labs/override/compose.prod.yaml" \
  --cmd "cat <<'EOF' > \"\$HOME/cmp-labs/override/compose.prod.yaml\"
services:
  api:
    command: [\"sleep\", \"1000\"]
    restart: unless-stopped
EOF" \
  --expect-exit-code 0

# Step 2: Render merged config to override_rendered.yaml and start overridden project
student_exec \
  --step-name "Render override_rendered.yaml and start Compose project" \
  --cmd "cd \"\$HOME/cmp-labs/override\" && docker compose -f compose.yaml -f compose.prod.yaml config > \"\$HOME/cmp-labs/override_rendered.yaml\" && docker compose -f compose.yaml -f compose.prod.yaml up -d" \
  --expect-exit-code 0

# Step 3: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Compose service settings overridden and deployed."

