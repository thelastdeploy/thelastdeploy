#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Inspects Container Runtime Metadata
# Module: docker-runtime-internals
# Section: 06-runtime-state-and-debugging
# Lab ID: dkr-inspect-container-runtime-metadata
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-inspect-container-runtime-metadata"

# Step 1: Export GraphDriver, SandboxKey, and State.Pid to metadata.json
student_exec \
  --step-name "Export runtime metadata JSON to metadata.json" \
  --cmd "DRV=\$(docker info --format '{{.Driver}}') && docker inspect --format \"{\\\"driver\\\":\\\"\$DRV\\\",\\\"sandbox\\\":\\\"{{.NetworkSettings.SandboxKey}}\\\",\\\"pid\\\":{{.State.Pid}}}\" rti-meta-ctr > \$HOME/rti-labs/meta/metadata.json" \
  --expect-exit-code 0

# Step 2: Verify metadata.json contents with jq
student_exec \
  --step-name "Verify metadata.json contents" \
  --cmd "jq -e '.pid > 0' \$HOME/rti-labs/meta/metadata.json" \
  --expect-exit-code 0 \
  --expect-stdout-contains "true"

# Final step: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Container runtime metadata exported and verified."
