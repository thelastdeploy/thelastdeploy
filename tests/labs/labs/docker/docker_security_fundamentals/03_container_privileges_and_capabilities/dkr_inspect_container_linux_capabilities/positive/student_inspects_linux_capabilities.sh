#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Inspects Container Linux Capabilities
# Module: docker-security-fundamentals
# Section: 03-container-privileges-and-capabilities
# Lab ID: dkr-inspect-container-linux-capabilities
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-inspect-container-linux-capabilities"

# Step 1: Record CapEff from default and --cap-drop=ALL containers
student_exec \
  --step-name "Compare default and --cap-drop=ALL CapEff masks" \
  --cmd "docker run --rm alpine:3.18.5 grep '^CapEff:' /proc/self/status > \$HOME/sec-labs/caps-inspect/cap-compare.txt && docker run --rm --cap-drop=ALL alpine:3.18.5 grep '^CapEff:' /proc/self/status >> \$HOME/sec-labs/caps-inspect/cap-compare.txt" \
  --expect-exit-code 0

# Step 2: Verify cap-compare.txt contains zeroed CapEff
student_exec \
  --step-name "Verify cap-compare.txt contents" \
  --cmd "cat \$HOME/sec-labs/caps-inspect/cap-compare.txt" \
  --expect-exit-code 0 \
  --expect-stdout-contains "0000000000000000"

# Final step: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Container Linux capability masks inspected and compared."

