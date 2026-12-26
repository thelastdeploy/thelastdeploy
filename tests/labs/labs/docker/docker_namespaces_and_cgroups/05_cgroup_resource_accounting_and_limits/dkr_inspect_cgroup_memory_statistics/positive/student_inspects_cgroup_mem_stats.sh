#!/usr/bin/env bash
set -euo pipefail

LAB_ID="dkr-inspect-cgroup-memory-statistics"

student_exec --step-name "Read container cgroup memory limit and current usage" \
  --cmd 'docker exec nc-mem-stat sh -c "if [ -f /sys/fs/cgroup/memory.max ]; then echo limit=\$(cat /sys/fs/cgroup/memory.max); echo current=\$(cat /sys/fs/cgroup/memory.current); else echo limit=\$(cat /sys/fs/cgroup/memory/memory.limit_in_bytes); echo current=\$(cat /sys/fs/cgroup/memory/memory.usage_in_bytes); fi" > "$HOME/nc-labs/cg-mem/mem-stats.txt" && cat "$HOME/nc-labs/cg-mem/mem-stats.txt"' \
  --expect-exit-code 0 \
  --expect-stdout-contains "limit=67108864"

student_exec --step-name "Verify lab check passes" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Cgroup memory limit and current usage inspected."

