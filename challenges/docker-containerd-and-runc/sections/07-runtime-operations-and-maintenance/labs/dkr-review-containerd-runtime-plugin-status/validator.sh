#!/usr/bin/env bash
set -euo pipefail

OUT="$HOME/cr-labs/plugins/plugins.txt"
if [ ! -f "$OUT" ] || ! grep -q "overlayfs" "$OUT"; then
  echo "FAIL: $OUT must contain ctr plugins ls output including overlayfs."
  exit 1
fi

echo "PASS: containerd plugin status reviewed."

