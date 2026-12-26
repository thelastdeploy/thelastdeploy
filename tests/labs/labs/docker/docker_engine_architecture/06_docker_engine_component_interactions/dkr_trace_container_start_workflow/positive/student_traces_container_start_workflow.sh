#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Traces Container Start Workflow
# Module: docker-engine-architecture
# Section: 06-docker-engine-component-interactions
# Lab ID: dkr-trace-container-start-workflow
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-trace-container-start-workflow"

# Step 1: Create container without starting it and inspect initial state
student_exec \
  --step-name "Create arch-start-flow container" \
  --cmd "docker create --name arch-start-flow alpine:3.18.5 sleep 1000" \
  --expect-exit-code 0

student_exec \
  --step-name "Verify created state and pid=0 before start" \
  --cmd "docker inspect arch-start-flow --format 'status={{.State.Status}} pid={{.State.Pid}}'" \
  --expect-exit-code 0 \
  --expect-stdout-contains "status=created pid=0"

# Step 2: Start the container and record running state and PID
student_exec \
  --step-name "Start arch-start-flow container" \
  --cmd "docker start arch-start-flow" \
  --expect-exit-code 0 \
  --expect-stdout-contains "arch-start-flow"

student_exec \
  --step-name "Save running status and pid to start_workflow.txt" \
  --cmd 'mkdir -p "$HOME/docker-arch" && printf "status=%s\npid=%s\n" "$(docker inspect arch-start-flow --format "{{.State.Status}}")" "$(docker inspect arch-start-flow --format "{{.State.Pid}}")" > "$HOME/docker-arch/start_workflow.txt"' \
  --expect-exit-code 0

# Step 3: Self-verify start_workflow.txt
student_exec \
  --step-name "Verify start_workflow.txt contents" \
  --cmd "cat \"\$HOME/docker-arch/start_workflow.txt\"" \
  --expect-exit-code 0 \
  --expect-stdout-contains "status=running"

# Step 4: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Container start workflow verified."
