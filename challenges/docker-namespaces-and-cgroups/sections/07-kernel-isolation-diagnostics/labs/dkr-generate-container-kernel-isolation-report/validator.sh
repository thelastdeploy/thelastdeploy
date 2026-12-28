#!/bin/bash
set -euo pipefail

REPORT="$HOME/nc-labs/isolation-report/kernel-isolation.txt"
if [[ ! -f "$REPORT" ]]; then
  echo "FAIL: $REPORT does not exist."
  exit 1
fi

CID=$(docker inspect -f '{{.Id}}' nc-report-app 2>/dev/null || true)
PID=$(docker inspect -f '{{.State.Pid}}' nc-report-app 2>/dev/null || true)
if [[ -z "$CID" || -z "$PID" || "$PID" == "0" ]]; then
  echo "FAIL: Container nc-report-app is not running."
  exit 1
fi

PID_NS=$(readlink "/proc/$PID/ns/pid")
MNT_NS=$(readlink "/proc/$PID/ns/mnt")
NET_NS=$(readlink "/proc/$PID/ns/net")

if [[ -f /sys/fs/cgroup/cgroup.controllers ]]; then
  CG_VER="v2"
  CG_PATH=$(awk -F: '$1=="0"{print $3}' "/proc/$PID/cgroup")
else
  CG_VER="v1"
  CG_PATH=$(awk -F: '$2 ~ /(^|,)memory(,|$)/{print $3}' "/proc/$PID/cgroup")
fi

grep -qxF "CONTAINER_NAME=nc-report-app" "$REPORT" || { echo "FAIL: CONTAINER_NAME mismatch"; exit 1; }
grep -qxF "CONTAINER_ID=$CID" "$REPORT" || { echo "FAIL: CONTAINER_ID mismatch"; exit 1; }
grep -qxF "HOST_PID=$PID" "$REPORT" || { echo "FAIL: HOST_PID mismatch"; exit 1; }
grep -qxF "PID_NS=$PID_NS" "$REPORT" || { echo "FAIL: PID_NS mismatch"; exit 1; }
grep -qxF "MNT_NS=$MNT_NS" "$REPORT" || { echo "FAIL: MNT_NS mismatch"; exit 1; }
grep -qxF "NET_NS=$NET_NS" "$REPORT" || { echo "FAIL: NET_NS mismatch"; exit 1; }
grep -qxF "CGROUP_VERSION=$CG_VER" "$REPORT" || { echo "FAIL: CGROUP_VERSION mismatch"; exit 1; }
grep -qxF "CGROUP_PATH=$CG_PATH" "$REPORT" || { echo "FAIL: CGROUP_PATH mismatch"; exit 1; }

echo "PASS: Container kernel isolation report verified."

