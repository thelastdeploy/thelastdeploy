#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Compares JSON-File and Local Drivers
# Module: docker-logging-drivers
# Section: 02-built-in-logging-drivers
# Lab ID: dkr-compare-json-file-and-local-drivers
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-compare-json-file-and-local-drivers"

# Step 1: Inspect LogConfig.Type and LogPath on log-cmp-json and log-cmp-local
student_exec \
  --step-name "Inspect log-cmp-json and log-cmp-local drivers" \
  --cmd "printf 'log-cmp-json=%s\nlog-cmp-local=%s\n' \"\$(docker inspect --format '{{.HostConfig.LogConfig.Type}}' log-cmp-json)\" \"\$(docker inspect --format '{{.HostConfig.LogConfig.Type}}' log-cmp-local)\" > \$HOME/log-labs/cmp-drivers/comparison.txt" \
  --expect-exit-code 0

# Step 2: Verify comparison.txt contents
student_exec \
  --step-name "Verify comparison.txt contents" \
  --cmd "cat \$HOME/log-labs/cmp-drivers/comparison.txt" \
  --expect-exit-code 0 \
  --expect-stdout-contains "log-cmp-local=local"

# Final step: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: json-file and local drivers compared."

