#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Protects Sensitive Host Paths
# Module: docker-container-hardening
# Section: 05-container-isolation-and-host-protection
# Lab ID: dkr-protect-sensitive-host-paths
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-protect-sensitive-host-paths"

# Step 1: Recreate hrd-path-risk mounting only app-config read-only at /etc/app
student_exec \
  --step-name "Recreate hrd-path-risk with scoped :ro mount" \
  --cmd "docker rm -f hrd-path-risk && docker run -d --name hrd-path-risk -v \$HOME/hrd-labs/paths/app-config:/etc/app:ro alpine:3.18.5 sleep infinity" \
  --expect-exit-code 0

# Step 2: Verify /etc/app/app.conf is readable inside container
student_exec \
  --step-name "Verify /etc/app/app.conf is mounted read-only" \
  --cmd "docker exec hrd-path-risk cat /etc/app/app.conf" \
  --expect-exit-code 0 \
  --expect-stdout-contains "mode=hardened"

# Final step: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Sensitive host /etc mount removed and replaced with scoped :ro mount."

