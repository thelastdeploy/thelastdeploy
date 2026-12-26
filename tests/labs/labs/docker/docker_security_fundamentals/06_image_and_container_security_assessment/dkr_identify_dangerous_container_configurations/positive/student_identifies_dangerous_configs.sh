#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Identifies Dangerous Container Configurations
# Module: docker-security-fundamentals
# Section: 06-image-and-container-security-assessment
# Lab ID: dkr-identify-dangerous-container-configurations
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-identify-dangerous-container-configurations"

# Step 1: Inspect Privileged and PidMode across sec-chk-1, sec-chk-2, sec-chk-3
student_exec \
  --step-name "Inspect Privileged and PidMode across containers" \
  --cmd "docker inspect --format '{{.Name}} priv={{.HostConfig.Privileged}} pid={{.HostConfig.PidMode}}' sec-chk-1 sec-chk-2 sec-chk-3" \
  --expect-exit-code 0 \
  --expect-stdout-contains "pid=host"

# Step 2: Record dangerous containers to findings.txt
student_exec \
  --step-name "Write sec-chk-2 and sec-chk-3 to findings.txt" \
  --cmd "printf 'sec-chk-2\nsec-chk-3\n' > \$HOME/sec-labs/danger-id/findings.txt" \
  --expect-exit-code 0

# Final step: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Dangerous container configurations identified."

