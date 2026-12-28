#!/usr/bin/env bash
set -euo pipefail

OUT="$HOME/sec-labs/seccomp-inspect/seccomp-compare.txt"
if [ ! -f "$OUT" ]; then
  echo "FAIL: $OUT does not exist."
  exit 1
fi

if ! grep -qE "Seccomp:\s*2" "$OUT" || ! grep -qE "Seccomp:\s*0" "$OUT"; then
  echo "FAIL: $OUT must contain both 'Seccomp: 2' (default) and 'Seccomp: 0' (unconfined)."
  exit 1
fi

echo "PASS: Seccomp filter modes inspected and compared."

