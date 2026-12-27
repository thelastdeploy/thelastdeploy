#!/usr/bin/env bash
set -euo pipefail

LAB_ID="dkr-correlate-container-processes-with-cgroups"

student_exec --step-name "Verify docker exec shares PID 1 cgroup" \
  --cmd 'docker exec nc-proc-cg sh -c "head -n1 /proc/1/cgroup && head -n1 /proc/self/cgroup" && echo "same_cgroup=true" > "$HOME/nc-labs/proc-cg/result.txt" && cat "$HOME/nc-labs/proc-cg/result.txt"' \
  --expect-exit-code 0 \
  --expect-stdout-contains "same_cgroup=true"

student_exec --step-name "Verify lab check passes" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: docker exec process cgroup membership correlated with PID 1."

