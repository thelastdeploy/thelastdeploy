#!/usr/bin/env bash
set -euo pipefail

OUT="$HOME/bx-labs/inspect-results/platforms.txt"
if [ ! -f "$OUT" ]; then
  echo "FAIL: $OUT does not exist."
  exit 1
fi

if ! grep -qx "linux/amd64" "$OUT" || ! grep -qx "linux/arm64" "$OUT"; then
  echo "FAIL: $OUT must contain 'linux/amd64' and 'linux/arm64' on separate lines."
  exit 1
fi

echo "PASS: Platform-specific OCI manifests inspected and recorded."

