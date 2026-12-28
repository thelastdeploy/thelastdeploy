#!/usr/bin/env bash
set -euo pipefail

OUT="$HOME/oci-labs/mounts/mounts.txt"
if [ ! -f "$OUT" ] || ! grep -qx "/proc:proc" "$OUT" || ! grep -qx "/dev:tmpfs" "$OUT"; then
  echo "FAIL: $OUT must contain mount definitions including '/proc:proc' and '/dev:tmpfs'."
  exit 1
fi

echo "PASS: OCI mount definitions extracted."

