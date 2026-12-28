#!/bin/bash
# validator.sh — dockerfile-fundamentals / 03-image-metadata-and-runtime-defaults / dkr-expose-container-ports
set -euo pipefail

if ! docker image inspect df-expose:1.0 >/dev/null 2>&1; then
  echo "FAIL: Image 'df-expose:1.0' not found."
  exit 1
fi

PORTS=$(docker image inspect df-expose:1.0 --format '{{json .Config.ExposedPorts}}')
if ! echo "$PORTS" | jq -e 'has("8080/tcp") and has("8443/tcp")' >/dev/null 2>&1; then
  echo "FAIL: Expected ExposedPorts to include 8080/tcp and 8443/tcp, got: $PORTS"
  exit 1
fi

echo "PASS: EXPOSE ports 8080/tcp and 8443/tcp verified."
exit 0

