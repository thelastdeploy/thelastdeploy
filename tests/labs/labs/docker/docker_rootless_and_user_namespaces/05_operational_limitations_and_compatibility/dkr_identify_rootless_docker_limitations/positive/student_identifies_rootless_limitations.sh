#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Identifies Rootless Docker Limitations
# Module: docker-rootless-and-user-namespaces
# Section: 05-operational-limitations-and-compatibility
# Lab ID: dkr-identify-rootless-docker-limitations
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-identify-rootless-docker-limitations"

# Step 1: Check /sys/fs/cgroup/cgroup.controllers and write cgroup-check.txt
student_exec \
  --step-name "Check cgroup version and write cgroup-check.txt" \
  --cmd "if [ -f /sys/fs/cgroup/cgroup.controllers ]; then echo 'cgroup_version=v2'; else echo 'cgroup_version=v1'; fi > \$HOME/rl-labs/limits/cgroup-check.txt" \
  --expect-exit-code 0

# Step 2: Verify cgroup-check.txt contents
student_exec \
  --step-name "Verify cgroup-check.txt contents" \
  --cmd "cat \$HOME/rl-labs/limits/cgroup-check.txt" \
  --expect-exit-code 0 \
  --expect-stdout-contains "cgroup_version="

# Final step: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Cgroup version checked for Rootless Docker compatibility."
