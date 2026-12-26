#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Overrides Development Service Commands
# Module: docker-compose-development-workflows
# Section: 03-development-specific-configuration
# Lab ID: dkr-override-development-service-commands
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-override-development-service-commands"

# Step 1: Create compose.dev.yaml overriding app command
student_exec \
  --step-name "Create \$HOME/cdw-labs/cmd-ovr/compose.dev.yaml" \
  --cmd "cat <<'EOF' > \"\$HOME/cdw-labs/cmd-ovr/compose.dev.yaml\"
services:
  app:
    command: [\"sh\", \"-c\", \"echo dev-watch-mode > /tmp/mode && sleep 1000\"]
EOF" \
  --expect-exit-code 0

# Step 2: Start project with compose.yaml and compose.dev.yaml
student_exec \
  --step-name "Start cdw-cmd using compose.yaml and compose.dev.yaml" \
  --cmd "cd \"\$HOME/cdw-labs/cmd-ovr\" && docker compose -f compose.yaml -f compose.dev.yaml up -d" \
  --expect-exit-code 0

# Step 3: Verify /tmp/mode inside app
student_exec \
  --step-name "Verify /tmp/mode inside app" \
  --cmd "cd \"\$HOME/cdw-labs/cmd-ovr\" && docker compose exec -T app cat /tmp/mode" \
  --expect-exit-code 0 \
  --expect-stdout-contains "dev-watch-mode"

# Step 4: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Development command override verified."

