#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Checks Docker Engine Status
# Module: docker-engine-architecture
# Section: 03-docker-daemon-and-engine
# Lab ID: dkr-check-docker-engine-status
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-check-docker-engine-status"

# Step 1: Check systemd active status and docker info
student_exec \
  --step-name "Check docker service active state" \
  --cmd "systemctl is-active docker" \
  --expect-exit-code 0 \
  --expect-stdout-contains "active"

student_exec \
  --step-name "Check Docker ServerVersion" \
  --cmd "docker info --format '{{.ServerVersion}}'" \
  --expect-exit-code 0

# Step 2: Write engine_status.txt
student_exec \
  --step-name "Save state and version to engine_status.txt" \
  --cmd "mkdir -p \"\$HOME/docker-arch\" && printf 'state=%s\nversion=%s\n' \"\$(systemctl is-active docker)\" \"\$(docker info --format '{{.ServerVersion}}')\" > \"\$HOME/docker-arch/engine_status.txt\"" \
  --expect-exit-code 0

# Step 3: Self-verify engine_status.txt
student_exec \
  --step-name "Verify engine_status.txt contents" \
  --cmd "cat \"\$HOME/docker-arch/engine_status.txt\"" \
  --expect-exit-code 0 \
  --expect-stdout-contains "state=active"

# Step 4: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Docker Engine status and server version verified."
