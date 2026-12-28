#!/usr/bin/env bash
set -euo pipefail

OUT="$HOME/nc-labs/cg-pids/pids.txt"
if [ ! -f "$OUT" ] || ! grep -qx "max=24" "$OUT" || ! grep -qE "^current=[0-9]+$" "$OUT"; then
  echo "FAIL: $OUT must contain 'max=24' and numeric 'current=<n>'."
  exit 1
fi

echo "PASS: Cgroup pids.max and pids.current inspected."

