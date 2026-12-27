#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Inspects Default Compose Network
# Module: docker-compose-networking
# Section: 02-default-compose-network
# Lab ID: dkr-inspect-default-compose-network
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-inspect-default-compose-network"

# Step 1: Start cn-def-app in detached mode
student_exec \
  --step-name "Start cn-def-app Compose project" \
  --cmd "cd \"\$HOME/cn-labs/default\" && docker compose up -d" \
  --expect-exit-code 0

# Step 2: Inspect cn-def-app_default network and record name and driver
student_exec \
  --step-name "Inspect cn-def-app_default and write default_net.txt" \
  --cmd "printf 'network_name=%s\ndriver=%s\n' \"\$(docker network inspect cn-def-app_default --format '{{.Name}}')\" \"\$(docker network inspect cn-def-app_default --format '{{.Driver}}')\" > \"\$HOME/cn-labs/default_net.txt\"" \
  --expect-exit-code 0

# Step 3: Self-verify default_net.txt
student_exec \
  --step-name "Verify default_net.txt contents" \
  --cmd "cat \"\$HOME/cn-labs/default_net.txt\"" \
  --expect-exit-code 0 \
  --expect-stdout-contains "driver=bridge"

# Step 4: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Default Compose network inspected."

