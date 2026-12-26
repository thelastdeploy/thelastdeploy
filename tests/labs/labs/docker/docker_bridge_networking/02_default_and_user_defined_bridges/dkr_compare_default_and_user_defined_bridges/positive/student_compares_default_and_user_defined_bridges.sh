#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Compares Default and User-Defined Bridges
# Module: docker-bridge-networking
# Section: 02-default-and-user-defined-bridges
# Lab ID: dkr-compare-default-and-user-defined-bridges
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-compare-default-and-user-defined-bridges"

# Step 1: Verify container-name resolution fails on default bridge
student_exec \
  --step-name "Test container-name ping on default bridge (expected to fail)" \
  --cmd "if docker exec br-def-1 ping -c 1 -W 1 br-def-2 >/dev/null 2>&1; then echo default_dns=yes; else echo default_dns=no; fi" \
  --expect-exit-code 0 \
  --expect-stdout-contains "default_dns=no"

# Step 2: Verify container-name resolution succeeds on user-defined bridge
student_exec \
  --step-name "Test container-name ping on user-defined bridge (expected to succeed)" \
  --cmd "if docker exec br-usr-1 ping -c 1 -W 2 br-usr-2 >/dev/null 2>&1; then echo user_defined_dns=yes; else echo user_defined_dns=no; fi" \
  --expect-exit-code 0 \
  --expect-stdout-contains "user_defined_dns=yes"

# Step 3: Record comparison results to bridge_compare.txt
student_exec \
  --step-name "Write comparison results to \$HOME/br-labs/bridge_compare.txt" \
  --cmd "mkdir -p \"\$HOME/br-labs\" && { if docker exec br-def-1 ping -c 1 -W 1 br-def-2 >/dev/null 2>&1; then echo default_dns=yes; else echo default_dns=no; fi; if docker exec br-usr-1 ping -c 1 -W 2 br-usr-2 >/dev/null 2>&1; then echo user_defined_dns=yes; else echo user_defined_dns=no; fi; } > \"\$HOME/br-labs/bridge_compare.txt\"" \
  --expect-exit-code 0

# Step 4: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Default vs user-defined bridge DNS behavior verified."

