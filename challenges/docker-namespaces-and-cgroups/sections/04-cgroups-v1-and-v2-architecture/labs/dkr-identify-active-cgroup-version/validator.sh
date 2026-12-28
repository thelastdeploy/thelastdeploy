#!/usr/bin/env bash
set -euo pipefail

OUT="$HOME/nc-labs/cg-ver/version.txt"
EXPECTED="cgroup_version=v1"
[ -f /sys/fs/cgroup/cgroup.controllers ] && EXPECTED="cgroup_version=v2"

if [ ! -f "$OUT" ] || [ "$(tr -d '\r\n' < "$OUT")" != "$EXPECTED" ]; then
  echo "FAIL: Expected '$EXPECTED' in $OUT."
  exit 1
fi

echo "PASS: Active cgroup version detected ($EXPECTED)."

