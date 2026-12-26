#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Inspects Container Resolver Configuration
# Module: docker-dns-and-service-discovery
# Section: 02-docker-embedded-dns
# Lab ID: dkr-inspect-container-resolver-configuration
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-inspect-container-resolver-configuration"

# Step 1: Compare /etc/resolv.conf in dns-def-box and dns-usr-box and record result
student_exec \
  --step-name "Compare /etc/resolv.conf in dns-def-box and dns-usr-box" \
  --cmd "mkdir -p \"\$HOME/dns-labs\" && { if docker exec dns-def-box grep -q '127.0.0.11' /etc/resolv.conf; then echo default_uses_embedded=yes; else echo default_uses_embedded=no; fi; if docker exec dns-usr-box grep -q '127.0.0.11' /etc/resolv.conf; then echo user_uses_embedded=yes; else echo user_uses_embedded=no; fi; } > \"\$HOME/dns-labs/resolver_compare.txt\"" \
  --expect-exit-code 0

# Step 2: Self-verify resolver_compare.txt
student_exec \
  --step-name "Verify resolver_compare.txt contents" \
  --cmd "cat \"\$HOME/dns-labs/resolver_compare.txt\"" \
  --expect-exit-code 0 \
  --expect-stdout-contains "user_uses_embedded=yes"

# Step 3: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Container resolver configurations compared."

