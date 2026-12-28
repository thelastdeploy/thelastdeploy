#!/usr/bin/env bash
set -euo pipefail

INSPECT=$(docker buildx imagetools inspect localhost:5000/app-multi:1.0 2>/dev/null || true)
if [ -z "$INSPECT" ]; then
  echo "FAIL: localhost:5000/app-multi:1.0 not found in local registry."
  exit 1
fi

if ! echo "$INSPECT" | grep -q "linux/amd64" || ! echo "$INSPECT" | grep -q "linux/arm64"; then
  echo "FAIL: localhost:5000/app-multi:1.0 must contain both linux/amd64 and linux/arm64 manifests."
  exit 1
fi

echo "PASS: Multi-platform image pushed to local registry."

