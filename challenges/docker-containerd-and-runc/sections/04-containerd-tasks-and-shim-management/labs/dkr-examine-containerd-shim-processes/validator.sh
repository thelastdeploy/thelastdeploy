#!/usr/bin/env bash
set -euo pipefail

OUT="$HOME/cr-labs/shims/shim-proc.txt"
CID=$(docker inspect --format '{{.Id}}' cr-shim-ctr)

if [ ! -f "$OUT" ] || ! grep -q "containerd-shim" "$OUT" || ! grep -q "$CID" "$OUT"; then
  echo "FAIL: $OUT must contain the containerd-shim process line for $CID."
  exit 1
fi

echo "PASS: containerd-shim process examined."

