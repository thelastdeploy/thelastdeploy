#!/usr/bin/env bash
set -euo pipefail

OUT="$HOME/sc-labs/policy-eval/results.txt"
if [ ! -f "$OUT" ] || ! grep -qx "sc-pol-good=PASS" "$OUT" || ! grep -qx "sc-pol-bad=FAIL" "$OUT"; then
  echo "FAIL: $OUT must contain 'sc-pol-good=PASS' and 'sc-pol-bad=FAIL'."
  exit 1
fi

echo "PASS: Images evaluated against security policy."

