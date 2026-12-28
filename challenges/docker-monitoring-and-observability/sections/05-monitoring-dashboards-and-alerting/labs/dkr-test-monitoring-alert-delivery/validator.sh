#!/usr/bin/env bash
set -euo pipefail

OUT="$HOME/obs-labs/alert-test/alerts.json"
if [ ! -f "$OUT" ] || ! grep -q "TargetDown" "$OUT"; then
  echo "FAIL: $OUT must contain the TargetDown alert from /api/v1/alerts."
  exit 1
fi

echo "PASS: Monitoring alert evaluation tested and captured."

