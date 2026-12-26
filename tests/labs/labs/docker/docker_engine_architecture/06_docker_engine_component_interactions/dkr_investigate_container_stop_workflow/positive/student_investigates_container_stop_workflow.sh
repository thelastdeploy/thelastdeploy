#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Investigates Container Stop Workflow
# Module: docker-engine-architecture
# Section: 06-docker-engine-component-interactions
# Lab ID: dkr-investigate-container-stop-workflow
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-investigate-container-stop-workflow"

# Step 1: Verify container is running before stopping
student_exec \
  --step-name "Check arch-stop-flow is running" \
  --cmd "docker inspect arch-stop-flow --format '{{.State.Status}}'" \
  --expect-exit-code 0 \
  --expect-stdout-contains "running"

# Step 2: Stop container with 2s grace period
student_exec \
  --step-name "Stop arch-stop-flow with -t 2" \
  --cmd "docker stop -t 2 arch-stop-flow" \
  --expect-exit-code 0 \
  --expect-stdout-contains "arch-stop-flow"

# Step 3: Record stopped status and exit code
student_exec \
  --step-name "Write stop_workflow.txt" \
  --cmd 'mkdir -p "$HOME/docker-arch" && printf "status=%s\nexit_code=%s\n" "$(docker inspect arch-stop-flow --format "{{.State.Status}}")" "$(docker inspect arch-stop-flow --format "{{.State.ExitCode}}")" > "$HOME/docker-arch/stop_workflow.txt"' \
  --expect-exit-code 0

# Step 4: Self-verify stop_workflow.txt
student_exec \
  --step-name "Verify stop_workflow.txt contents" \
  --cmd "cat \"\$HOME/docker-arch/stop_workflow.txt\"" \
  --expect-exit-code 0 \
  --expect-stdout-contains "status=exited"

# Step 5: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Container stop workflow verified."
