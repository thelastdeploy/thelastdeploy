#!/usr/bin/env bash
set -euo pipefail

OUT="$HOME/oci-labs/index/platforms.txt"
if [ ! -f "$OUT" ] || ! grep -qx "linux/amd64" "$OUT" || ! grep -qx "linux/arm64" "$OUT"; then
  echo "FAIL: $OUT must contain 'linux/amd64' and 'linux/arm64'."
  exit 1
fi

echo "PASS: Multi-platform OCI Image Index inspected."

