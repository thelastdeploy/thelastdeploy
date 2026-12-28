#!/usr/bin/env bash
set -euo pipefail

OUT="$HOME/nc-labs/map-bnd/boundaries.txt"
PID=$(docker inspect --format '{{.State.Pid}}' nc-map-ctr)
PNS=$(readlink "/proc/$PID/ns/pid")
NNS=$(readlink "/proc/$PID/ns/net")
CG=$(head -n1 "/proc/$PID/cgroup")

if [ ! -f "$OUT" ] || ! grep -qxF "pid_ns=$PNS" "$OUT" || ! grep -qxF "net_ns=$NNS" "$OUT" || ! grep -qxF "cgroup=$CG" "$OUT"; then
  echo "FAIL: $OUT does not match container's kernel namespace and cgroup boundaries."
  exit 1
fi

echo "PASS: Container mapped to kernel namespace and cgroup boundaries."

