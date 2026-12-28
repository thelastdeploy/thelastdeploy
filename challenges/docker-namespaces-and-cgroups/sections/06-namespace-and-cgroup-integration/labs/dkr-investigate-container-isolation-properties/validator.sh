#!/usr/bin/env bash
set -euo pipefail

OUT="$HOME/nc-labs/iso-prop/props.txt"
if [ ! -f "$OUT" ] || ! grep -qx "isolated=nc-iso-default" "$OUT" || ! grep -qx "shared_pid=nc-iso-hostpid" "$OUT"; then
  echo "FAIL: $OUT must contain 'isolated=nc-iso-default' and 'shared_pid=nc-iso-hostpid'."
  exit 1
fi

echo "PASS: Container PID namespace isolation properties investigated."

