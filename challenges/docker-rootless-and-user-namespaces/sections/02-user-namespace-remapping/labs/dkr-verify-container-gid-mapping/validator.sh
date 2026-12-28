#!/usr/bin/env bash
set -euo pipefail

OUT="$HOME/rl-labs/gid-map/gid-check.txt"
if [ ! -f "$OUT" ] || [ ! -s "$OUT" ]; then
  echo "FAIL: $OUT does not exist or is empty."
  exit 1
fi

if ! grep -qE "[0-9]+[[:space:]]+[0-9]+[[:space:]]+[0-9]+" "$OUT"; then
  echo "FAIL: $OUT does not contain a valid /proc/self/gid_map entry."
  exit 1
fi

echo "PASS: Container /proc/self/gid_map inspected and saved."

