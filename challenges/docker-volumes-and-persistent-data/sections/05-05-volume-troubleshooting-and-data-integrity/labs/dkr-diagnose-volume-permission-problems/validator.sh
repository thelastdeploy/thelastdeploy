#!/bin/bash
# validator.sh — docker-volumes-and-persistent-data / 05-volume-troubleshooting-and-data-integrity / dkr-diagnose-volume-permission-problems
set -euo pipefail

if ! docker inspect vol-perm-app >/dev/null 2>&1 || [ "$(docker inspect vol-perm-app --format '{{.State.Running}}')" != "true" ]; then
  echo "FAIL: Container 'vol-perm-app' must exist and be running."
  exit 1
fi

PROBE=$(docker exec vol-perm-app cat /data/probe.txt 2>/dev/null | tr -d '\r\n' | xargs || true)
if [ "$PROBE" != "ok" ]; then
  echo "FAIL: Expected /data/probe.txt to contain 'ok', got '${PROBE:-<missing>}'."
  exit 1
fi

echo "PASS: Volume ownership fixed for non-root UID 1000."
exit 0

