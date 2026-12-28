#!/bin/bash
# validator.sh — docker-volumes-and-persistent-data / 05-volume-troubleshooting-and-data-integrity / dkr-verify-volume-data-persistence
set -euo pipefail

if ! docker inspect vol-integrity-svc >/dev/null 2>&1 || [ "$(docker inspect vol-integrity-svc --format '{{.State.Running}}')" != "true" ]; then
  echo "FAIL: Container 'vol-integrity-svc' must exist and be running."
  exit 1
fi

MOUNTS=$(docker inspect vol-integrity-svc --format '{{json .Mounts}}')
if ! echo "$MOUNTS" | jq -e '.[] | select(.Name=="vol-integrity" and .Destination=="/data")' >/dev/null 2>&1; then
  echo "FAIL: 'vol-integrity' must be mounted at '/data' in 'vol-integrity-svc'."
  exit 1
fi

CHK=$(docker exec vol-integrity-svc cat /data/checksum.txt 2>/dev/null | tr -d '\r\n' | xargs || true)
VER=$(docker exec vol-integrity-svc cat /data/verify.txt 2>/dev/null | tr -d '\r\n' | xargs || true)

if [ "$CHK" != "v1-data" ]; then
  echo "FAIL: Expected /data/checksum.txt to contain 'v1-data', got '${CHK:-<missing>}'."
  exit 1
fi

if [ "$VER" != "v2-verified" ]; then
  echo "FAIL: Expected /data/verify.txt to contain 'v2-verified', got '${VER:-<missing>}'."
  exit 1
fi

echo "PASS: Volume data integrity and persistence verified."
exit 0

