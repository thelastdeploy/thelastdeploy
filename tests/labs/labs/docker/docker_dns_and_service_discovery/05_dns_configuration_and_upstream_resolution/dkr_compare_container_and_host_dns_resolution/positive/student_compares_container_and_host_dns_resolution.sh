#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Compares Container and Host DNS Resolution
# Module: docker-dns-and-service-discovery
# Section: 05-dns-configuration-and-upstream-resolution
# Lab ID: dkr-compare-container-and-host-dns-resolution
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-compare-container-and-host-dns-resolution"

# Step 1: Inspect /etc/resolv.conf and HostConfig.Dns and record to dns_upstream.txt
student_exec \
  --step-name "Inspect container resolv.conf and HostConfig.Dns and write dns_upstream.txt" \
  --cmd "mkdir -p \"\$HOME/dns-labs\" && printf 'resolv_nameserver=%s\nconfigured_upstream=%s\n' \"\$(docker exec dns-cmp-box awk '/^nameserver/ {print \$2; exit}' /etc/resolv.conf)\" \"\$(docker inspect dns-cmp-box --format '{{index .HostConfig.Dns 0}}')\" > \"\$HOME/dns-labs/dns_upstream.txt\"" \
  --expect-exit-code 0

# Step 2: Self-verify dns_upstream.txt
student_exec \
  --step-name "Verify dns_upstream.txt contents" \
  --cmd "cat \"\$HOME/dns-labs/dns_upstream.txt\"" \
  --expect-exit-code 0 \
  --expect-stdout-contains "configured_upstream=9.9.9.9"

# Step 3: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Container embedded DNS vs upstream resolver verified."

