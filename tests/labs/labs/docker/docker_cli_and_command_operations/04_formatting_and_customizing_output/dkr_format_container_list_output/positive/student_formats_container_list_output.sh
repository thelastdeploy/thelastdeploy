#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Formats Container List Output
# Module: docker-cli-and-command-operations
# Section: 04-formatting-and-customizing-output
# Lab ID: dkr-format-container-list-output
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-format-container-list-output"

# Step 1: Inspect running cli-fmt- containers
student_exec \
  --step-name "List cli-fmt- containers" \
  --cmd "docker ps --filter name=cli-fmt-" \
  --expect-exit-code 0 \
  --expect-stdout-contains "cli-fmt-api"

# Step 2: Format output with Go template and save sorted lines
student_exec \
  --step-name "Save formatted container list to formatted_ps.txt" \
  --cmd "mkdir -p \"\$HOME/docker-cli\" && docker ps --filter name=cli-fmt- --format '{{.Names}}|{{.Image}}|{{.State}}' | sort > \"\$HOME/docker-cli/formatted_ps.txt\"" \
  --expect-exit-code 0

# Step 3: Self-verify formatted_ps.txt
student_exec \
  --step-name "Verify formatted_ps.txt contents" \
  --cmd "cat \"\$HOME/docker-cli/formatted_ps.txt\"" \
  --expect-exit-code 0 \
  --expect-stdout-contains "cli-fmt-db|alpine:3.18.5|running"

# Step 4: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Formatted container list output verified."

