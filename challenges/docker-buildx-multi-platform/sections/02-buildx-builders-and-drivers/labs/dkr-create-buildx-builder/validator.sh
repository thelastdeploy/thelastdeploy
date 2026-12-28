#!/usr/bin/env bash
set -euo pipefail

INSPECT=$(docker buildx inspect mp-container-builder 2>/dev/null || true)
if [ -z "$INSPECT" ]; then
  echo "FAIL: Builder 'mp-container-builder' does not exist."
  exit 1
fi

if ! echo "$INSPECT" | grep -q "Driver:.*docker-container"; then
  echo "FAIL: Builder 'mp-container-builder' must use the docker-container driver."
  exit 1
fi

if ! echo "$INSPECT" | grep -q "Status:.*running"; then
  echo "FAIL: Builder 'mp-container-builder' is not running. Run: docker buildx inspect mp-container-builder --bootstrap"
  exit 1
fi

echo "PASS: Buildx builder 'mp-container-builder' created and running."

