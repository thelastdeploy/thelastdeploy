#!/usr/bin/env bash
set -euo pipefail

OUT="$HOME/log-labs/verify-cfg/logconfig.json"
if [ ! -f "$OUT" ]; then
  echo "FAIL: $OUT does not exist."
  exit 1
fi

if ! jq -e '.Type=="json-file" and .Config["max-size"]=="2m" and .Config["max-file"]=="4"' "$OUT" >/dev/null 2>&1; then
  echo "FAIL: $OUT does not contain the expected LogConfig JSON for log-verify-ctr."
  exit 1
fi

echo "PASS: Container LogConfig JSON verified and saved."

