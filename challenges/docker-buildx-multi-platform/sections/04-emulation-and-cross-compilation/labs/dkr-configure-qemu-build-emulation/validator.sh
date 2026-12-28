#!/usr/bin/env bash
set -euo pipefail

OUT="$HOME/bx-labs/qemu/qemu-status.txt"
if [ ! -f "$OUT" ]; then
  echo "FAIL: $OUT does not exist."
  exit 1
fi

if ! grep -q "Platforms:" "$OUT"; then
  echo "FAIL: $OUT does not contain the 'Platforms:' output from docker buildx inspect --bootstrap."
  exit 1
fi

echo "PASS: Buildx platform/emulation status inspected and recorded."

