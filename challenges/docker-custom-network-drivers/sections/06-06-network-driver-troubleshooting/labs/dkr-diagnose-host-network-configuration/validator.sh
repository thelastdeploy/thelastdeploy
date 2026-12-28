#!/bin/bash
# validator.sh — docker-custom-network-drivers / 06-network-driver-troubleshooting / dkr-diagnose-host-network-configuration
set -euo pipefail

for c in drv-host-conflict drv-bridge-web; do
  if ! docker inspect "$c" >/dev/null 2>&1 || [ "$(docker inspect "$c" --format '{{.State.Running}}')" != "true" ]; then
    echo "FAIL: Container '$c' must exist and be running."
    exit 1
  fi
done

if ! curl -sf http://localhost:80 >/dev/null; then
  echo "FAIL: http://localhost:80 (drv-host-conflict) is not responding."
  exit 1
fi

if ! curl -sf http://localhost:8096 >/dev/null; then
  echo "FAIL: http://localhost:8096 (drv-bridge-web) is not responding."
  exit 1
fi

echo "PASS: Host and bridge containers running without port conflict."
exit 0

