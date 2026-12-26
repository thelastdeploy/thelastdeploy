#!/usr/bin/env bash
set -euo pipefail

LAB_ID="dkr-generate-container-kernel-isolation-report"

student_exec --step-name "Generate container kernel isolation report" \
  --cmd 'CID=$(docker inspect -f "{{.Id}}" nc-report-app)
PID=$(docker inspect -f "{{.State.Pid}}" nc-report-app)
if [ -f /sys/fs/cgroup/cgroup.controllers ]; then
  CG_VER="v2"
  CG_PATH=$(awk -F: "\$1==\"0\"{print \$3}" "/proc/$PID/cgroup")
else
  CG_VER="v1"
  CG_PATH=$(awk -F: "\$2 ~ /(^|,)memory(,|\$)/{print \$3}" "/proc/$PID/cgroup")
fi
cat << EOF > "$HOME/nc-labs/isolation-report/kernel-isolation.txt"
CONTAINER_NAME=nc-report-app
CONTAINER_ID=$CID
HOST_PID=$PID
PID_NS=$(readlink "/proc/$PID/ns/pid")
MNT_NS=$(readlink "/proc/$PID/ns/mnt")
NET_NS=$(readlink "/proc/$PID/ns/net")
CGROUP_VERSION=$CG_VER
CGROUP_PATH=$CG_PATH
EOF
cat "$HOME/nc-labs/isolation-report/kernel-isolation.txt"' \
  --expect-exit-code 0 \
  --expect-stdout-contains "CONTAINER_NAME=nc-report-app"

student_exec --step-name "Verify lab check passes" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Container kernel isolation report verified."

