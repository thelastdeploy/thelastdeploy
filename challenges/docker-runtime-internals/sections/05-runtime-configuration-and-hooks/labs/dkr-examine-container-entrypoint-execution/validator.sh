#!/usr/bin/env bash
set -euo pipefail

OUT="$HOME/rti-labs/ep-exec/pid1-comms.txt"
if [ ! -f "$OUT" ] || ! grep -qx "exec_form=sleep" "$OUT" || ! grep -qx "shell_form=sh" "$OUT"; then
  echo "FAIL: $OUT must contain 'exec_form=sleep' and 'shell_form=sh'."
  exit 1
fi

echo "PASS: Exec-form vs. shell-form PID 1 execution verified."

