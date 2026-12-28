#!/usr/bin/env bash
set -euo pipefail

OUT="$HOME/cpd-labs/render-prod/effective-prod.yaml"
if [ ! -f "$OUT" ]; then
  echo "FAIL: $OUT does not exist."
  exit 1
fi

if ! grep -q "APP_ENV: production" "$OUT" || ! grep -q "unless-stopped" "$OUT" || ! grep -q "8101" "$OUT"; then
  echo "FAIL: $OUT does not reflect merged production config (APP_ENV: production, unless-stopped, port 8101)."
  exit 1
fi

echo "PASS: Effective production Compose configuration rendered."

