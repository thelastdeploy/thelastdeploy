#!/usr/bin/env bash
set -euo pipefail

LAB_ID="dkr-identify-active-cgroup-version"

student_exec --step-name "Detect active cgroup version (v1 or v2)" \
  --cmd 'if [ -f /sys/fs/cgroup/cgroup.controllers ]; then echo "cgroup_version=v2"; else echo "cgroup_version=v1"; fi > "$HOME/nc-labs/cg-ver/version.txt" && cat "$HOME/nc-labs/cg-ver/version.txt"' \
  --expect-exit-code 0 \
  --expect-stdout-contains "cgroup_version=v"

student_exec --step-name "Verify lab check passes" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Active cgroup version detected"

