#!/usr/bin/env bash
set -euo pipefail

LAB_ID="dkr-inspect-cgroup-v2-hierarchy"

student_exec --step-name "Read /proc/<pid>/cgroup for running container" \
  --cmd 'PID=$(docker inspect --format "{{.State.Pid}}" nc-cg-hier) && cat "/proc/$PID/cgroup" > "$HOME/nc-labs/cg-hier/cgroup-path.txt" && cat "$HOME/nc-labs/cg-hier/cgroup-path.txt"' \
  --expect-exit-code 0

student_exec --step-name "Verify lab check passes" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Container cgroup hierarchy path inspected."

