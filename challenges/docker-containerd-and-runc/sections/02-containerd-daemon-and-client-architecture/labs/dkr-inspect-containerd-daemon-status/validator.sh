#!/usr/bin/env bash
set -euo pipefail

OUT="$HOME/cr-labs/ctrd-status/version.txt"
if [ ! -f "$OUT" ] || ! grep -q "Client:" "$OUT" || ! grep -q "Server:" "$OUT"; then
  echo "FAIL: $OUT must contain both Client: and Server: sections from ctr version."
  exit 1
fi

echo "PASS: containerd daemon status and version inspected."

