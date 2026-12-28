#!/usr/bin/env bash
set -euo pipefail

OUT="$HOME/sc-labs/cosign-verify/verify-result.json"
if [ ! -f "$OUT" ] || ! jq -e '.[0].critical.identity."docker-reference"' "$OUT" >/dev/null 2>&1; then
  echo "FAIL: $OUT must contain valid Cosign verify JSON output."
  exit 1
fi

echo "PASS: Cosign image signature verified and recorded."

