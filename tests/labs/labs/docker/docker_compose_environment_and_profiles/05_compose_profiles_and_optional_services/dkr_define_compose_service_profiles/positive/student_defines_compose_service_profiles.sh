#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Defines Compose Service Profiles
# Module: docker-compose-environment-and-profiles
# Section: 05-compose-profiles-and-optional-services
# Lab ID: dkr-define-compose-service-profiles
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-define-compose-service-profiles"

# Step 1: Write compose.yaml with web (default) and debug-tools (debug profile)
student_exec \
  --step-name "Create \$HOME/ce-labs/profiles/compose.yaml with debug profile" \
  --cmd "mkdir -p \"\$HOME/ce-labs/profiles\" && cat <<'EOF' > \"\$HOME/ce-labs/profiles/compose.yaml\"
name: ce-profiles

services:
  web:
    image: alpine:3.18.5
    command: [\"sleep\", \"1000\"]
  debug-tools:
    image: alpine:3.18.5
    command: [\"sleep\", \"1000\"]
    profiles: [\"debug\"]
EOF" \
  --expect-exit-code 0

# Step 2: Start project without --profile
student_exec \
  --step-name "Start ce-profiles without activating debug profile" \
  --cmd "cd \"\$HOME/ce-labs/profiles\" && docker compose up -d" \
  --expect-exit-code 0

# Step 3: Verify only web is running
student_exec \
  --step-name "Verify only default service web is running" \
  --cmd "cd \"\$HOME/ce-labs/profiles\" && docker compose ps --services --filter status=running" \
  --expect-exit-code 0 \
  --expect-stdout-contains "web"

# Step 4: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Compose service profiles defined and default services started."

