#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Investigates Runtime Hook Execution
# Module: docker-runtime-internals
# Section: 05-runtime-configuration-and-hooks
# Lab ID: dkr-investigate-runtime-hook-execution
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-investigate-runtime-hook-execution"

# Step 1: Extract createRuntime and poststop hook paths from config.json
student_exec \
  --step-name "Extract hook paths to hook-report.txt" \
  --cmd "CR=\$(jq -r '.hooks.createRuntime[0].path' \$HOME/rti-labs/hooks/config.json)
PS=\$(jq -r '.hooks.poststop[0].path' \$HOME/rti-labs/hooks/config.json)
printf 'createRuntime=%s\npoststop=%s\n' \"\$CR\" \"\$PS\" > \$HOME/rti-labs/hooks/hook-report.txt" \
  --expect-exit-code 0

# Step 2: Verify hook-report.txt contents
student_exec \
  --step-name "Verify hook-report.txt contents" \
  --cmd "cat \$HOME/rti-labs/hooks/hook-report.txt" \
  --expect-exit-code 0 \
  --expect-stdout-contains "net-setup-hook"

# Final step: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: OCI runtime lifecycle hooks inspected."
