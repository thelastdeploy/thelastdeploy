#!/usr/bin/env bash
set -euo pipefail

OUT="$HOME/cr-labs/ctrd-imgs/images.txt"
if [ ! -f "$OUT" ] || ! grep -q "alpine:3.18.5" "$OUT"; then
  echo "FAIL: $OUT must contain ctr -n tld-lab images ls output showing alpine:3.18.5."
  exit 1
fi

echo "PASS: containerd-managed images listed."

