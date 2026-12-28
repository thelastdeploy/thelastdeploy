#!/usr/bin/env bash
set -euo pipefail

OUT="$HOME/nc-labs/cg-mem/mem-stats.txt"
if [ ! -f "$OUT" ] || ! grep -qx "limit=67108864" "$OUT" || ! grep -qE "^current=[0-9]+$" "$OUT"; then
  echo "FAIL: $OUT must contain 'limit=67108864' and numeric 'current=<bytes>'."
  exit 1
fi

echo "PASS: Cgroup memory limit and current usage inspected."

