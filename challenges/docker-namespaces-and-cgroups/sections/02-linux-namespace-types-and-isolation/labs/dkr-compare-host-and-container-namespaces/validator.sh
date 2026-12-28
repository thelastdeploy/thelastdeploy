#!/usr/bin/env bash
set -euo pipefail

OUT="$HOME/nc-labs/ns-cmp/compare.txt"
CPID=$(docker inspect --format '{{.State.Pid}}' nc-cmp-ctr)
HNS=$(readlink /proc/1/ns/pid)
CNS=$(readlink "/proc/$CPID/ns/pid")

if [ ! -f "$OUT" ] || ! grep -qxF "host_pid_ns=$HNS" "$OUT" || ! grep -qxF "ctr_pid_ns=$CNS" "$OUT"; then
  echo "FAIL: $OUT must contain 'host_pid_ns=$HNS' and 'ctr_pid_ns=$CNS'."
  exit 1
fi

echo "PASS: Host and container PID namespaces compared."

