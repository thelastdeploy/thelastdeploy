#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Investigates Container Process Hierarchy
# Module: docker-runtime-internals
# Section: 04-container-process-and-execution-model
# Lab ID: dkr-investigate-container-process-hierarchy
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-investigate-container-process-hierarchy"

# Step 1: Trace host PPID of rti-hier to containerd-shim
student_exec \
  --step-name "Trace rti-hier parent process to containerd-shim" \
  --cmd "HPID=\$(docker inspect --format '{{.State.Pid}}' rti-hier)
HPPID=\$(ps -o ppid= -p \"\$HPID\" | tr -d ' ')
ps -o pid,ppid,comm -p \"\$HPPID\" > \$HOME/rti-labs/hier/shim-parent.txt" \
  --expect-exit-code 0

# Step 2: Verify shim-parent.txt contains containerd-shim
student_exec \
  --step-name "Verify shim-parent.txt contents" \
  --cmd "cat \$HOME/rti-labs/hier/shim-parent.txt" \
  --expect-exit-code 0 \
  --expect-stdout-contains "containerd-shim"

# Final step: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Container process hierarchy traced to containerd-shim."
