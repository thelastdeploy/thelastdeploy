#!/usr/bin/env bash
set -euo pipefail

OUT="$HOME/hrd-labs/seccomp-def/seccomp.txt"
if [ ! -f "$OUT" ] || ! grep -qE "Seccomp:\s*2" "$OUT"; then
  echo "FAIL: $OUT must contain 'Seccomp: 2'."
  exit 1
fi

echo "PASS: Default Seccomp BPF filter verified."

