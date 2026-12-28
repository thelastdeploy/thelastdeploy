#!/bin/bash
# validator.sh — docker-volumes-and-persistent-data / 05-volume-troubleshooting-and-data-integrity / dkr-investigate-volume-mount-issues
set -euo pipefail

if ! docker inspect vol-ro-broken >/dev/null 2>&1 || [ "$(docker inspect vol-ro-broken --format '{{.State.Running}}')" != "true" ]; then
  echo "FAIL: Container 'vol-ro-broken' must exist and be running."
  exit 1
fi

MOUNTS=$(docker inspect vol-ro-broken --format '{{json .Mounts}}')
if ! echo "$MOUNTS" | jq -e '.[] | select(.Name=="vol-ro-target" and .Destination=="/data" and .RW==true)' >/dev/null 2>&1; then
  echo "FAIL: 'vol-ro-target' must be mounted at '/data' read-write (RW==true)."
  exit 1
fi

STATUS=$(docker exec vol-ro-broken cat /data/status.txt 2>/dev/null | tr -d '\r\n' | xargs || true)
if [ "$STATUS" != "fixed" ]; then
  echo "FAIL: Expected /data/status.txt to contain 'fixed', got '${STATUS:-<missing>}'."
  exit 1
fi

echo "PASS: Read-only mount issue fixed and verified."
exit 0

