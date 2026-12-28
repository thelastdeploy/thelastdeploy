#!/usr/bin/env bash
set -euo pipefail

OUT="$HOME/cr-labs/ctrd-content/blobs.txt"
if [ ! -f "$OUT" ] || ! grep -q "sha256:" "$OUT"; then
  echo "FAIL: $OUT must contain sha256: blob entries from ctr -n tld-lab content ls."
  exit 1
fi

echo "PASS: containerd content store inspected."

