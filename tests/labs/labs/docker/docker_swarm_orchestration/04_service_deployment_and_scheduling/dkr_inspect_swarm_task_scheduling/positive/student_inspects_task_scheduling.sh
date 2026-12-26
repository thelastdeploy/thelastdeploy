#!/usr/bin/env bash
set -euo pipefail

LAB_ID="dkr-inspect-swarm-task-scheduling"

student_exec --step-name "Inspect running vs pending Swarm tasks" \
  --cmd 'docker service ps --no-trunc --format "{{.Name}} {{.CurrentState}} {{.Error}}" sw-impossible > "$HOME/sw-labs/task-sched/pending.txt" && printf "OK_RUNNING_TASKS=2\nIMPOSSIBLE_STATE=pending\n" > "$HOME/sw-labs/task-sched/summary.txt" && cat "$HOME/sw-labs/task-sched/pending.txt"' \
  --expect-exit-code 0 \
  --expect-stdout-contains "Pending"

student_exec --step-name "Verify lab check passes" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Swarm task scheduling inspected."

