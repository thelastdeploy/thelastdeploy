#!/usr/bin/env bash
set -euo pipefail

OUT="$HOME/nc-labs/uts-cmp/uts-compare.txt"
HOST_HN=$(hostname)

if [ ! -f "$OUT" ] || ! grep -qx "isolated=isolated-uts" "$OUT" || ! grep -qx "host_shared=$HOST_HN" "$OUT"; then
  echo "FAIL: $OUT must contain 'isolated=isolated-uts' and 'host_shared=$HOST_HN'."
  exit 1
fi

echo "PASS: Isolated vs. host-shared UTS namespace behavior compared."

