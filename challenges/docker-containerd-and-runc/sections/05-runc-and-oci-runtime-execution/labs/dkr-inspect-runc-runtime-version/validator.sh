#!/usr/bin/env bash
set -euo pipefail

OUT="$HOME/cr-labs/runc-ver/runc-version.txt"
if [ ! -f "$OUT" ] || ! grep -q "runc version" "$OUT" || ! grep -q "spec:" "$OUT"; then
  echo "FAIL: $OUT must contain runc --version output (runc version and spec:)."
  exit 1
fi

echo "PASS: runc runtime version inspected."

