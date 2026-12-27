#!/usr/bin/env bash
set -euo pipefail

LAB_ID="dkr-investigate-cgroup-resource-accounting"

student_exec --step-name "Read container cgroup resource limits and accounting" \
  --cmd 'PID=$(docker inspect -f "{{.State.Pid}}" nc-diag-cg-target)
if [ -f /sys/fs/cgroup/cgroup.controllers ]; then
  CG_VER="v2"
  REL=$(awk -F: "\$1==\"0\"{print \$3}" "/proc/$PID/cgroup")
  CG_DIR="/sys/fs/cgroup${REL}"
  MEM_LIMIT=$(cat "$CG_DIR/memory.max")
  MEM_CURR=$(cat "$CG_DIR/memory.current")
  PIDS_LIMIT=$(cat "$CG_DIR/pids.max")
else
  CG_VER="v1"
  MEM_REL=$(awk -F: "\$2 ~ /(^|,)memory(,|\$)/{print \$3}" "/proc/$PID/cgroup")
  PIDS_REL=$(awk -F: "\$2 ~ /(^|,)pids(,|\$)/{print \$3}" "/proc/$PID/cgroup")
  MEM_LIMIT=$(cat "/sys/fs/cgroup/memory${MEM_REL}/memory.limit_in_bytes")
  MEM_CURR=$(cat "/sys/fs/cgroup/memory${MEM_REL}/memory.usage_in_bytes")
  PIDS_LIMIT=$(cat "/sys/fs/cgroup/pids${PIDS_REL}/pids.max")
fi
cat << EOF > "$HOME/nc-labs/diag-cgroup/accounting.txt"
CGROUP_VERSION=$CG_VER
MEMORY_LIMIT_BYTES=$MEM_LIMIT
MEMORY_CURRENT_BYTES=$MEM_CURR
PIDS_LIMIT=$PIDS_LIMIT
EOF
cat "$HOME/nc-labs/diag-cgroup/accounting.txt"' \
  --expect-exit-code 0 \
  --expect-stdout-contains "CGROUP_VERSION="

student_exec --step-name "Verify lab check passes" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Cgroup resource accounting verified."

