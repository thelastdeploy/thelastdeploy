#!/usr/bin/env bash
set -euo pipefail

LAB_ID="dkr-examine-cgroup-pid-controller"

student_exec --step-name "Read container cgroup pids.max and pids.current" \
  --cmd 'docker exec nc-pids-ctrl sh -c "if [ -f /sys/fs/cgroup/pids.max ]; then echo max=\$(cat /sys/fs/cgroup/pids.max); echo current=\$(cat /sys/fs/cgroup/pids.current); else echo max=\$(cat /sys/fs/cgroup/pids/pids.max); echo current=\$(cat /sys/fs/cgroup/pids/pids.current); fi" > "$HOME/nc-labs/cg-pids/pids.txt" && cat "$HOME/nc-labs/cg-pids/pids.txt"' \
  --expect-exit-code 0 \
  --expect-stdout-contains "max=24"

student_exec --step-name "Verify lab check passes" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Cgroup pids.max and pids.current inspected."

