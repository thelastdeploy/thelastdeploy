#!/usr/bin/env bash
set -euo pipefail

OUT="$HOME/cr-labs/unpack/snapshots.txt"
if [ ! -f "$OUT" ] || ! grep -q "Committed" "$OUT"; then
  echo "FAIL: $OUT must show Committed snapshots from ctr -n tld-lab snapshots ls."
  exit 1
fi

echo "PASS: containerd image unpacking into snapshots traced."

