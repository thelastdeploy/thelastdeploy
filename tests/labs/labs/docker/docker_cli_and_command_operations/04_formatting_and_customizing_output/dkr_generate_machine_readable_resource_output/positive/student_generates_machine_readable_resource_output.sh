#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Generates Machine-Readable Resource Output
# Module: docker-cli-and-command-operations
# Section: 04-formatting-and-customizing-output
# Lab ID: dkr-generate-machine-readable-resource-output
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-generate-machine-readable-resource-output"

# Step 1: Verify cli-json-target is running
student_exec \
  --step-name "Check cli-json-target container" \
  --cmd "docker ps --filter name=cli-json-target" \
  --expect-exit-code 0 \
  --expect-stdout-contains "cli-json-target"

# Step 2: Generate JSON output using {{json .}}
student_exec \
  --step-name "Save JSON output for cli-json-target to container.json" \
  --cmd "mkdir -p \"\$HOME/docker-cli\" && docker ps --filter name=cli-json-target --format '{{json .}}' > \"\$HOME/docker-cli/container.json\"" \
  --expect-exit-code 0

# Step 3: Self-verify valid JSON with jq
student_exec \
  --step-name "Validate container.json with jq" \
  --cmd "jq '{Names, State}' \"\$HOME/docker-cli/container.json\"" \
  --expect-exit-code 0 \
  --expect-stdout-contains "cli-json-target"

# Step 4: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Machine-readable JSON output verified."

