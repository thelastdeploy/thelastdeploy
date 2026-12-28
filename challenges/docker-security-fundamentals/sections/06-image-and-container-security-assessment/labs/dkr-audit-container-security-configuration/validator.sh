#!/usr/bin/env bash
set -euo pipefail

OUT="$HOME/sec-labs/ctr-audit/audit.txt"
if [ ! -f "$OUT" ]; then
  echo "FAIL: $OUT does not exist."
  exit 1
fi

if ! grep -q "priv=false" "$OUT" || ! grep -q "ro=true" "$OUT" || ! grep -q "ALL" "$OUT" || ! grep -q "no-new-privileges" "$OUT"; then
  echo "FAIL: $OUT does not contain the expected security audit fields for sec-audit-target."
  exit 1
fi

echo "PASS: Container security configuration audited."

