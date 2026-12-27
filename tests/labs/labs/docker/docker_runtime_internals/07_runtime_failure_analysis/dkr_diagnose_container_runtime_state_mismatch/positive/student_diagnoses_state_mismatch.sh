#!/usr/bin/env bash
set -euo pipefail

LAB_ID="dkr-diagnose-container-runtime-state-mismatch"

student_exec --step-name "Inspect container initial state" \
  --cmd 'docker inspect -f "{{.State.Status}} pid={{.State.Pid}}" rti-mismatch' \
  --expect-exit-code 0 \
  --expect-stdout-contains "created pid=0"

student_exec --step-name "Start container to resolve mismatch" \
  --cmd 'docker start rti-mismatch && docker inspect -f "{{.State.Status}} pid={{.State.Pid}}" rti-mismatch' \
  --expect-exit-code 0 \
  --expect-stdout-contains "running pid="

student_exec --step-name "Verify lab check passes" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Container state transitioned to running with active host PID"
