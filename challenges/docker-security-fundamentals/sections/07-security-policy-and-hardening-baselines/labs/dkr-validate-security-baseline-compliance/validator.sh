#!/usr/bin/env bash
set -euo pipefail

OUT="$HOME/sec-labs/compliance/compliance-report.txt"
if [ ! -f "$OUT" ]; then
  echo "FAIL: $OUT does not exist."
  exit 1
fi

if ! grep -qx "sec-svc-a=COMPLIANT" "$OUT" || ! grep -qx "sec-svc-b=NON_COMPLIANT" "$OUT"; then
  echo "FAIL: $OUT must contain 'sec-svc-a=COMPLIANT' and 'sec-svc-b=NON_COMPLIANT'."
  exit 1
fi

echo "PASS: Security baseline compliance validated."

