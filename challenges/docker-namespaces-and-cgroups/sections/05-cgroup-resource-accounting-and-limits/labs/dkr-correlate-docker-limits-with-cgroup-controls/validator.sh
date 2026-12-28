#!/usr/bin/env bash
set -euo pipefail

OUT="$HOME/nc-labs/cg-corr/limits.txt"
if [ ! -f "$OUT" ] || ! grep -qx "memory_bytes=67108864" "$OUT" || ! grep -qx "cpu_quota_us=50000" "$OUT"; then
  echo "FAIL: $OUT must contain 'memory_bytes=67108864' and 'cpu_quota_us=50000'."
  exit 1
fi

echo "PASS: Docker flags correlated with kernel cgroup controls."

