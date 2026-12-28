#!/usr/bin/env bash
set -euo pipefail

OUT="$HOME/rti-labs/hier/shim-parent.txt"
if [ ! -f "$OUT" ] || ! grep -q "containerd-shim" "$OUT"; then
  echo "FAIL: $OUT must contain the containerd-shim parent process line from ps."
  exit 1
fi

echo "PASS: Container process hierarchy traced to containerd-shim."

