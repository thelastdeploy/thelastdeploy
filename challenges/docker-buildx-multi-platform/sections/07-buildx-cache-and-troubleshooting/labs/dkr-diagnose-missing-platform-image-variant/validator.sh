#!/usr/bin/env bash
set -euo pipefail

INSPECT=$(docker buildx imagetools inspect localhost:5000/broken-mp:1.0 2>/dev/null || true)
if ! echo "$INSPECT" | grep -q "linux/amd64" || ! echo "$INSPECT" | grep -q "linux/arm64"; then
  echo "FAIL: localhost:5000/broken-mp:1.0 does not have both linux/amd64 and linux/arm64 manifests."
  exit 1
fi

echo "PASS: Missing linux/arm64 variant diagnosed and republished."

