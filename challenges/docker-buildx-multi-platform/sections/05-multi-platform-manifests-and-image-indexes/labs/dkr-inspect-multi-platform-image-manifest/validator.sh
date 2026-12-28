#!/usr/bin/env bash
set -euo pipefail

OUT="$HOME/bx-labs/manifests/manifest-inspect.txt"
if [ ! -f "$OUT" ]; then
  echo "FAIL: $OUT does not exist."
  exit 1
fi

if ! grep -q "linux/amd64" "$OUT" || ! grep -q "linux/arm64" "$OUT"; then
  echo "FAIL: $OUT must list both linux/amd64 and linux/arm64."
  exit 1
fi

echo "PASS: Multi-platform image manifest inspected."

