#!/usr/bin/env bash
set -euo pipefail

LAB_ID="dkr-inspect-cgroup-cpu-accounting"

student_exec --step-name "Read container cgroup CPU accounting file" \
  --cmd 'docker exec nc-cpu-acct sh -c "cat /sys/fs/cgroup/cpu.stat 2>/dev/null || cat /sys/fs/cgroup/cpuacct/cpuacct.stat" > "$HOME/nc-labs/cg-cpu/cpu-acct.txt" && cat "$HOME/nc-labs/cg-cpu/cpu-acct.txt"' \
  --expect-exit-code 0

student_exec --step-name "Verify lab check passes" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Cgroup CPU accounting inspected."

