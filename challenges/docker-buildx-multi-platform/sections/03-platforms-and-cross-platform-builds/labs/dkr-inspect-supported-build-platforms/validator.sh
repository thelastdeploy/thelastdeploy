#!/usr/bin/env bash
set -euo pipefail

OUT="$HOME/bx-labs/platforms/supported.txt"
if [ ! -f "$OUT" ]; then
  echo "FAIL: $OUT does not exist."
  exit 1
fi

if ! grep -q "Platforms:" "$OUT" || ! grep -q "linux/" "$OUT"; then
  echo "FAIL: $OUT must contain the 'Platforms:' line with at least one linux/ architecture."
  exit 1
fi

echo "PASS: Supported Buildx platforms inspected and recorded."

