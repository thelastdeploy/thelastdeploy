#!/usr/bin/env bash
set -euo pipefail

OUT="$HOME/nc-labs/cg-ctrl/controllers.txt"
if [ ! -f "$OUT" ] || ! grep -qE "cpu|memory|pids" "$OUT"; then
  echo "FAIL: $OUT must list available cgroup controllers (cpu, memory, pids)."
  exit 1
fi

echo "PASS: Cgroup controller availability examined."

