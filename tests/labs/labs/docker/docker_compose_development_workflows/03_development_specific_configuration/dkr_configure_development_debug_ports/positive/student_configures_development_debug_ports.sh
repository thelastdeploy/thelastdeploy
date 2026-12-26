#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Configures Development Debug Ports
# Module: docker-compose-development-workflows
# Section: 03-development-specific-configuration
# Lab ID: dkr-configure-development-debug-ports
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-configure-development-debug-ports"

# Step 1: Create compose.override.yaml publishing 127.0.0.1:9229:9229
student_exec \
  --step-name "Create \$HOME/cdw-labs/dbg-port/compose.override.yaml" \
  --cmd "cat <<'EOF' > \"\$HOME/cdw-labs/dbg-port/compose.override.yaml\"
services:
  app:
    ports:
      - \"127.0.0.1:9229:9229\"
EOF" \
  --expect-exit-code 0

# Step 2: Start project in detached mode
student_exec \
  --step-name "Start cdw-dbg project" \
  --cmd "cd \"\$HOME/cdw-labs/dbg-port\" && docker compose up -d" \
  --expect-exit-code 0

# Step 3: Verify loopback debug port 127.0.0.1:9229 is reachable
student_exec \
  --step-name "Verify 127.0.0.1:9229 is reachable" \
  --cmd "timeout 2 bash -c '</dev/tcp/127.0.0.1/9229'" \
  --expect-exit-code 0

# Step 4: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Loopback debug port 127.0.0.1:9229 configured."

