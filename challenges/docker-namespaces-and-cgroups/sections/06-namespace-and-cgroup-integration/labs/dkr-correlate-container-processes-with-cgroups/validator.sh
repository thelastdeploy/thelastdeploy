#!/usr/bin/env bash
set -euo pipefail

OUT="$HOME/nc-labs/proc-cg/result.txt"
if [ ! -f "$OUT" ] || [ "$(tr -d '\r\n' < "$OUT")" != "same_cgroup=true" ]; then
  echo "FAIL: $OUT must contain 'same_cgroup=true'."
  exit 1
fi

echo "PASS: docker exec process cgroup membership correlated with PID 1."

