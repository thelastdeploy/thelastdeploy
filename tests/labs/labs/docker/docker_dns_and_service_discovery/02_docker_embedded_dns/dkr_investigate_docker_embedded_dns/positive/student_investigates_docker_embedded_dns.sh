#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Investigates Docker Embedded DNS
# Module: docker-dns-and-service-discovery
# Section: 02-docker-embedded-dns
# Lab ID: dkr-investigate-docker-embedded-dns
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-investigate-docker-embedded-dns"

# Step 1: Inspect /etc/resolv.conf inside dns-probe
student_exec \
  --step-name "Inspect /etc/resolv.conf inside dns-probe" \
  --cmd "docker exec dns-probe cat /etc/resolv.conf" \
  --expect-exit-code 0 \
  --expect-stdout-contains "127.0.0.11"

# Step 2: Write nameserver IP to embedded_dns.txt
student_exec \
  --step-name "Record embedded DNS nameserver in \$HOME/dns-labs/embedded_dns.txt" \
  --cmd "mkdir -p \"\$HOME/dns-labs\" && printf 'nameserver=%s\n' \"\$(docker exec dns-probe awk '/^nameserver/ {print \$2; exit}' /etc/resolv.conf)\" > \"\$HOME/dns-labs/embedded_dns.txt\"" \
  --expect-exit-code 0

# Step 3: Self-verify file contents
student_exec \
  --step-name "Verify embedded_dns.txt" \
  --cmd "cat \"\$HOME/dns-labs/embedded_dns.txt\"" \
  --expect-exit-code 0 \
  --expect-stdout-contains "nameserver=127.0.0.11"

# Step 4: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Embedded DNS nameserver 127.0.0.11 identified."

