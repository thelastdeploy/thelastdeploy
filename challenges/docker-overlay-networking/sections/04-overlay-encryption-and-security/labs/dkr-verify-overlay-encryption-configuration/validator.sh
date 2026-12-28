#!/bin/bash
set -euo pipefail

OUT="$HOME/on-labs/enc-audit/audit.txt"
if [[ ! -f "$OUT" ]]; then
  echo "FAIL: $OUT does not exist."
  exit 1
fi

grep -q "^ON_AUDIT_PLAIN_ENCRYPTED=false$" "$OUT" || { echo "FAIL: ON_AUDIT_PLAIN_ENCRYPTED=false missing"; exit 1; }
grep -q "^ON_AUDIT_ENC_ENCRYPTED=true$" "$OUT" || { echo "FAIL: ON_AUDIT_ENC_ENCRYPTED=true missing"; exit 1; }
grep -q "^REQUIRED_IP_PROTOCOL=50$" "$OUT" || { echo "FAIL: REQUIRED_IP_PROTOCOL=50 missing"; exit 1; }

echo "PASS: Overlay encryption configuration audited."

