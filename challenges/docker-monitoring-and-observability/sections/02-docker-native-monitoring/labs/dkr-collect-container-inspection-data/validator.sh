#!/usr/bin/env bash
set -euo pipefail

OUT="$HOME/obs-labs/collect/state.json"
if [ ! -f "$OUT" ] || ! jq -e '.Running==true and .Status=="running"' "$OUT" >/dev/null 2>&1; then
  echo "FAIL: $OUT must contain valid .State JSON with Running=true."
  exit 1
fi

echo "PASS: Structured container state JSON collected."

