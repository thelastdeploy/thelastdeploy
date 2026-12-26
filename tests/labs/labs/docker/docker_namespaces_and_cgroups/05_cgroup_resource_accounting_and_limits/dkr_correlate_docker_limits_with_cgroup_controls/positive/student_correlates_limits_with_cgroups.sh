#!/usr/bin/env bash
set -euo pipefail

LAB_ID="dkr-correlate-docker-limits-with-cgroup-controls"

student_exec --step-name "Correlate Docker limits with kernel cgroup files" \
  --cmd 'docker exec nc-corr-lim sh -c "if [ -f /sys/fs/cgroup/memory.max ]; then echo memory_bytes=\$(cat /sys/fs/cgroup/memory.max); echo cpu_quota_us=\$(awk \"{print \\\$1}\" /sys/fs/cgroup/cpu.max); else echo memory_bytes=\$(cat /sys/fs/cgroup/memory/memory.limit_in_bytes); echo cpu_quota_us=\$(cat /sys/fs/cgroup/cpu/cpu.cfs_quota_us); fi" > "$HOME/nc-labs/cg-corr/limits.txt" && cat "$HOME/nc-labs/cg-corr/limits.txt"' \
  --expect-exit-code 0 \
  --expect-stdout-contains "cpu_quota_us=50000"

student_exec --step-name "Verify lab check passes" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Docker flags correlated with kernel cgroup controls."

