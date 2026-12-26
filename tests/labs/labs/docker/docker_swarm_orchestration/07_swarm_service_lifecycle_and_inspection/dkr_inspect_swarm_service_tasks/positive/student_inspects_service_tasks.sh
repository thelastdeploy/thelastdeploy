#!/usr/bin/env bash
set -euo pipefail

LAB_ID="dkr-inspect-swarm-service-tasks"

student_exec --step-name "Count running tasks for sw-tasks-svc" \
  --cmd 'CNT=$(docker service ps -q --filter desired-state=running sw-tasks-svc | wc -l | tr -d " ") && printf "RUNNING_TASKS=%s\nSERVICE=sw-tasks-svc\n" "$CNT" > "$HOME/sw-labs/tasks/tasks.txt" && cat "$HOME/sw-labs/tasks/tasks.txt"' \
  --expect-exit-code 0 \
  --expect-stdout-contains "SERVICE=sw-tasks-svc"

student_exec --step-name "Verify lab check passes" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Swarm service tasks inspected."

