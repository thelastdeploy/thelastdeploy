#!/bin/bash
# validator.sh — docker-bind-mounts-and-tmpfs / 02-bind-mount-options-and-behavior / dkr-configure-read-only-bind-mount
set -euo pipefail

if ! docker inspect bm-ro-app >/dev/null 2>&1 || [ "$(docker inspect bm-ro-app --format '{{.State.Running}}')" != "true" ]; then
  echo "FAIL: Container 'bm-ro-app' must exist and be running."
  exit 1
fi

MOUNTS=$(docker inspect bm-ro-app --format '{{json .Mounts}}')
if ! echo "$MOUNTS" | jq -e '.[] | select(.Type=="bind" and .Destination=="/etc/app" and .RW==false)' >/dev/null 2>&1; then
  echo "FAIL: Expected read-only bind mount at '/etc/app' (RW==false) on 'bm-ro-app'."
  exit 1
fi

OUT=$(docker exec bm-ro-app cat /etc/app/app.conf 2>/dev/null | tr -d '\r\n' | xargs || true)
if [ "$OUT" != "env=prod" ]; then
  echo "FAIL: Expected /etc/app/app.conf to contain 'env=prod', got '${OUT:-<missing>}'."
  exit 1
fi

echo "PASS: Read-only bind mount configured and verified."
exit 0

