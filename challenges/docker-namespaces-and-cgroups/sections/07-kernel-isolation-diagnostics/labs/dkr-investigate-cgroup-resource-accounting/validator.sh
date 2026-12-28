#!/bin/bash
set -euo pipefail

OUT="$HOME/nc-labs/diag-cgroup/accounting.txt"
if [[ ! -f "$OUT" ]]; then
  echo "FAIL: $OUT does not exist."
  exit 1
fi

PID=$(docker inspect -f '{{.State.Pid}}' nc-diag-cg-target 2>/dev/null || true)
if [[ -z "$PID" || "$PID" == "0" ]]; then
  echo "FAIL: Container nc-diag-cg-target is not running."
  exit 1
fi

if [[ -f /sys/fs/cgroup/cgroup.controllers ]]; then
  EXPECTED_VER="v2"
  REL=$(awk -F: '$1=="0"{print $3}' "/proc/$PID/cgroup")
  CG_DIR="/sys/fs/cgroup${REL}"
  MEM_LIMIT=$(cat "$CG_DIR/memory.max")
  PIDS_LIMIT=$(cat "$CG_DIR/pids.max")
else
  EXPECTED_VER="v1"
  MEM_REL=$(awk -F: '$2 ~ /(^|,)memory(,|$)/{print $3}' "/proc/$PID/cgroup")
  PIDS_REL=$(awk -F: '$2 ~ /(^|,)pids(,|$)/{print $3}' "/proc/$PID/cgroup")
  MEM_LIMIT=$(cat "/sys/fs/cgroup/memory${MEM_REL}/memory.limit_in_bytes")
  PIDS_LIMIT=$(cat "/sys/fs/cgroup/pids${PIDS_REL}/pids.max")
fi

grep -q "^CGROUP_VERSION=$EXPECTED_VER$" "$OUT" || { echo "FAIL: CGROUP_VERSION mismatch (expected $EXPECTED_VER)"; exit 1; }
grep -q "^MEMORY_LIMIT_BYTES=$MEM_LIMIT$" "$OUT" || { echo "FAIL: MEMORY_LIMIT_BYTES mismatch (expected $MEM_LIMIT)"; exit 1; }
grep -qE "^MEMORY_CURRENT_BYTES=[0-9]+$" "$OUT" || { echo "FAIL: MEMORY_CURRENT_BYTES missing or non-numeric"; exit 1; }
grep -q "^PIDS_LIMIT=$PIDS_LIMIT$" "$OUT" || { echo "FAIL: PIDS_LIMIT mismatch (expected $PIDS_LIMIT)"; exit 1; }

echo "PASS: Cgroup resource accounting verified."

