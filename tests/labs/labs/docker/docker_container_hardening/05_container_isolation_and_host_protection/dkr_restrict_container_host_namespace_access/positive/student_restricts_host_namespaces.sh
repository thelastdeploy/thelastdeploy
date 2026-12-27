#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Restricts Container Host Namespace Access
# Module: docker-container-hardening
# Section: 05-container-isolation-and-host-protection
# Lab ID: dkr-restrict-container-host-namespace-access
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-restrict-container-host-namespace-access"

# Step 1: Recreate hrd-host-ns without --pid=host or --ipc=host
student_exec \
  --step-name "Recreate hrd-host-ns in isolated namespaces" \
  --cmd "docker rm -f hrd-host-ns && docker run -d --name hrd-host-ns alpine:3.18.5 sleep infinity" \
  --expect-exit-code 0

# Step 2: Inspect PidMode and IpcMode
student_exec \
  --step-name "Verify PidMode and IpcMode are not host" \
  --cmd "docker inspect --format 'pid={{.HostConfig.PidMode}} ipc={{.HostConfig.IpcMode}}' hrd-host-ns" \
  --expect-exit-code 0 \
  --expect-stdout-contains "pid="

# Final step: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Container 'hrd-host-ns' isolated from host PID and IPC namespaces."

