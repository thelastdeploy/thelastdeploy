#!/usr/bin/env bash
set -euo pipefail

OUT="$HOME/sc-labs/prov-verify/provenance.json"
if [ ! -f "$OUT" ] || ! jq -e 'type=="object" and length >= 1' "$OUT" >/dev/null 2>&1; then
  echo "FAIL: $OUT must contain non-empty Provenance JSON."
  exit 1
fi

echo "PASS: Image build provenance inspected and exported."

