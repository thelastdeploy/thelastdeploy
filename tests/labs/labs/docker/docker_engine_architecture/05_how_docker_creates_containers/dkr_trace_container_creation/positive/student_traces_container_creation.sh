#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Traces Container Creation
# Module: docker-engine-architecture
# Section: 05-how-docker-creates-containers
# Lab ID: dkr-trace-container-creation
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-trace-container-creation"

# Step 1: Verify container is running and inspect its host PID
student_exec \
  --step-name "Check arch-trace-box container is running" \
  --cmd "docker ps --filter name=arch-trace-box" \
  --expect-exit-code 0 \
  --expect-stdout-contains "arch-trace-box"

student_exec \
  --step-name "Inspect host PID and parent shim process" \
  --cmd "CPID=\$(docker inspect arch-trace-box --format '{{.State.Pid}}') && ps -p \"\$CPID\" -o pid,ppid,comm" \
  --expect-exit-code 0 \
  --expect-stdout-contains "sleep"

# Step 2: Save container_pid and shim_pid
student_exec \
  --step-name "Write container_pid and shim_pid to trace_pids.txt" \
  --cmd "mkdir -p \"\$HOME/docker-arch\" && CPID=\$(docker inspect arch-trace-box --format '{{.State.Pid}}') && SPID=\$(ps -o ppid= -p \"\$CPID\" | xargs) && printf 'container_pid=%s\nshim_pid=%s\n' \"\$CPID\" \"\$SPID\" > \"\$HOME/docker-arch/trace_pids.txt\"" \
  --expect-exit-code 0

# Step 3: Self-verify trace_pids.txt
student_exec \
  --step-name "Verify trace_pids.txt contents" \
  --cmd "cat \"\$HOME/docker-arch/trace_pids.txt\"" \
  --expect-exit-code 0 \
  --expect-stdout-contains "shim_pid="

# Step 4: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Container PID and parent shim PID verified."
