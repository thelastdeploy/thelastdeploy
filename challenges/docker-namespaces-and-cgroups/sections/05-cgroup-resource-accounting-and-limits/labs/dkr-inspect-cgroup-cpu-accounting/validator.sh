#!/usr/bin/env bash
set -euo pipefail

OUT="$HOME/nc-labs/cg-cpu/cpu-acct.txt"
if [ ! -f "$OUT" ] || ! grep -qE "usage_usec|user" "$OUT"; then
  echo "FAIL: $OUT must contain cpu.stat or cpuacct.stat accounting lines."
  exit 1
fi

echo "PASS: Cgroup CPU accounting inspected."

