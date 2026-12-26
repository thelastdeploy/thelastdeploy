#!/usr/bin/env bash
set -euo pipefail

LAB_ID="dkr-examine-cgroup-controller-availability"

student_exec --step-name "List available kernel cgroup controllers" \
  --cmd 'if [ -f /sys/fs/cgroup/cgroup.controllers ]; then cat /sys/fs/cgroup/cgroup.controllers; else cat /proc/cgroups; fi > "$HOME/nc-labs/cg-ctrl/controllers.txt" && cat "$HOME/nc-labs/cg-ctrl/controllers.txt"' \
  --expect-exit-code 0 \
  --expect-stdout-contains "memory"

student_exec --step-name "Verify lab check passes" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Cgroup controller availability examined."

