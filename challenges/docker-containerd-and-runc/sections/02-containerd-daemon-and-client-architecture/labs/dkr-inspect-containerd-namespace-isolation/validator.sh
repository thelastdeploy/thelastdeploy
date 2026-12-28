#!/usr/bin/env bash
set -euo pipefail

OUT="$HOME/cr-labs/ns-iso/isolation.txt"
if [ ! -f "$OUT" ] || ! grep -qx "moby=present" "$OUT" || ! grep -qx "default=absent" "$OUT"; then
  echo "FAIL: $OUT must contain 'moby=present' and 'default=absent'."
  exit 1
fi

echo "PASS: containerd namespace isolation verified."

