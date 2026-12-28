#!/usr/bin/env bash
set -euo pipefail

OUT="$HOME/rti-labs/meta/metadata.json"
if [ ! -f "$OUT" ] || ! jq -e '.driver and .sandbox and (.pid > 0)' "$OUT" >/dev/null 2>&1; then
  echo "FAIL: $OUT must contain valid JSON with driver, sandbox, and pid > 0."
  exit 1
fi

echo "PASS: Container runtime metadata exported and verified."

