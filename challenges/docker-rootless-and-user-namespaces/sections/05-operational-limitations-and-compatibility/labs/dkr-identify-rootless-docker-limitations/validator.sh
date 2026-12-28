#!/usr/bin/env bash
set -euo pipefail

OUT="$HOME/rl-labs/limits/cgroup-check.txt"
if [ ! -f "$OUT" ]; then
  echo "FAIL: $OUT does not exist."
  exit 1
fi

EXPECTED="cgroup_version=v1"
[ -f /sys/fs/cgroup/cgroup.controllers ] && EXPECTED="cgroup_version=v2"

ACTUAL=$(tr -d '\r\n' < "$OUT")
if [ "$ACTUAL" != "$EXPECTED" ]; then
  echo "FAIL: Expected '$EXPECTED' in $OUT, got '$ACTUAL'."
  exit 1
fi

echo "PASS: Cgroup version checked for Rootless Docker compatibility."

