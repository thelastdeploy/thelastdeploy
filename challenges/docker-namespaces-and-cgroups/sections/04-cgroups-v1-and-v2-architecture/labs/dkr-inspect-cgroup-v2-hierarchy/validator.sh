#!/usr/bin/env bash
set -euo pipefail

OUT="$HOME/nc-labs/cg-hier/cgroup-path.txt"
PID=$(docker inspect --format '{{.State.Pid}}' nc-cg-hier)
EXPECTED=$(cat "/proc/$PID/cgroup")

if [ ! -f "$OUT" ] || [ "$(cat "$OUT")" != "$EXPECTED" ]; then
  echo "FAIL: $OUT does not match /proc/$PID/cgroup."
  exit 1
fi

echo "PASS: Container cgroup hierarchy path inspected."

