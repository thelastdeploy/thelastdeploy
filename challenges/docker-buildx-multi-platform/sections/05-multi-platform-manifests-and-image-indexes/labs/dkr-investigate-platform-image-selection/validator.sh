#!/usr/bin/env bash
set -euo pipefail

OUT="$HOME/bx-labs/plat-select/digests.txt"
if [ ! -f "$OUT" ]; then
  echo "FAIL: $OUT does not exist."
  exit 1
fi

RAW=$(docker buildx imagetools inspect --raw localhost:5000/mp-select:1.0 2>/dev/null || true)
AMD_DIG=$(echo "$RAW" | jq -r '.manifests[] | select(.platform.architecture=="amd64") | .digest' | head -n1)
ARM_DIG=$(echo "$RAW" | jq -r '.manifests[] | select(.platform.architecture=="arm64") | .digest' | head -n1)

if [ -z "$AMD_DIG" ] || [ -z "$ARM_DIG" ]; then
  echo "FAIL: Could not resolve amd64/arm64 digests from localhost:5000/mp-select:1.0."
  exit 1
fi

if ! grep -q "amd64=$AMD_DIG" "$OUT" || ! grep -q "arm64=$ARM_DIG" "$OUT"; then
  echo "FAIL: $OUT does not match expected amd64=$AMD_DIG and arm64=$ARM_DIG."
  exit 1
fi

echo "PASS: Platform manifest digests verified."

