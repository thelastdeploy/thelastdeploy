#!/usr/bin/env bash
set -euo pipefail

OUT="$HOME/sc-labs/compliance/compliance-report.json"
if [ ! -f "$OUT" ] || ! jq -e '.image=="localhost:5000/api:1.0" and .critical_count==1 and .status=="NON_COMPLIANT"' "$OUT" >/dev/null 2>&1; then
  echo "FAIL: $OUT must contain image, critical_count=1, and status=NON_COMPLIANT."
  exit 1
fi

echo "PASS: Image compliance report generated."

