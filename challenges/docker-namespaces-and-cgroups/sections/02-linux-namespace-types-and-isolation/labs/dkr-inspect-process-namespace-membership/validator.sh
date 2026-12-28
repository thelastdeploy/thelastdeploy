#!/usr/bin/env bash
set -euo pipefail

OUT="$HOME/nc-labs/ns-member/proc-ns.txt"
PID=$(docker inspect --format '{{.State.Pid}}' nc-ns-ctr)
PNS=$(readlink "/proc/$PID/ns/pid")
NNS=$(readlink "/proc/$PID/ns/net")

if [ ! -f "$OUT" ] || ! grep -qxF "$PNS" "$OUT" || ! grep -qxF "$NNS" "$OUT"; then
  echo "FAIL: $OUT must contain '$PNS' and '$NNS'."
  exit 1
fi

echo "PASS: Container process namespace membership inspected."

