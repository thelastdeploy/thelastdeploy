#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Inspects Docker Daemon Service
# Module: docker-engine-architecture
# Section: 03-docker-daemon-and-engine
# Lab ID: dkr-inspect-docker-daemon-service
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-inspect-docker-daemon-service"

# Step 1: Inspect docker.service systemd unit
student_exec \
  --step-name "Inspect docker.service systemd properties" \
  --cmd "systemctl show docker.service -p ActiveState -p FragmentPath" \
  --expect-exit-code 0 \
  --expect-stdout-contains "ActiveState="

# Step 2: Save ActiveState and FragmentPath values
student_exec \
  --step-name "Save ActiveState to service_state.txt" \
  --cmd "mkdir -p \"\$HOME/docker-arch\" && systemctl show docker.service -p ActiveState --value > \"\$HOME/docker-arch/service_state.txt\"" \
  --expect-exit-code 0

student_exec \
  --step-name "Save FragmentPath to service_unit.txt" \
  --cmd "systemctl show docker.service -p FragmentPath --value > \"\$HOME/docker-arch/service_unit.txt\"" \
  --expect-exit-code 0

# Step 3: Self-verify output files
student_exec \
  --step-name "Verify service_state.txt and service_unit.txt" \
  --cmd "cat \"\$HOME/docker-arch/service_state.txt\" \"\$HOME/docker-arch/service_unit.txt\"" \
  --expect-exit-code 0 \
  --expect-stdout-contains "docker.service"

# Step 4: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: docker.service systemd state and unit path verified."
