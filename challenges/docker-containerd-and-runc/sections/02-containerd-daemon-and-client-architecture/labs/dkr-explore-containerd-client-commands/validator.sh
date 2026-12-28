#!/usr/bin/env bash
set -euo pipefail

OUT="$HOME/cr-labs/ctr-cmds/namespaces.txt"
if [ ! -f "$OUT" ] || ! grep -qx "moby" "$OUT"; then
  echo "FAIL: $OUT must list containerd namespaces including 'moby'."
  exit 1
fi

echo "PASS: containerd namespaces listed with ctr."

