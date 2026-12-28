#!/bin/bash
# validator.sh — docker-dns-and-service-discovery / 06-dns-and-service-discovery-troubleshooting / dkr-debug-stale-service-discovery-records
set -euo pipefail

if docker inspect dns-v1 >/dev/null 2>&1; then
  echo "FAIL: Stale container 'dns-v1' still exists."
  exit 1
fi

if ! docker inspect dns-v2 >/dev/null 2>&1 || [ "$(docker inspect dns-v2 --format '{{.State.Running}}')" != "true" ]; then
  echo "FAIL: Container 'dns-v2' must exist and be running."
  exit 1
fi

if ! docker exec dns-probe-client wget -qO- http://app-backend >/dev/null 2>&1; then
  echo "FAIL: 'dns-probe-client' cannot reach 'http://app-backend'."
  exit 1
fi

echo "PASS: Stale service discovery record removed."
exit 0

