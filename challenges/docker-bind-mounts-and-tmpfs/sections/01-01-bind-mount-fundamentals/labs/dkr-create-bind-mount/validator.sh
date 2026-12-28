#!/bin/bash
# validator.sh — docker-bind-mounts-and-tmpfs / 01-bind-mount-fundamentals / dkr-create-bind-mount
set -euo pipefail

if ! docker inspect bm-basic-app >/dev/null 2>&1 || [ "$(docker inspect bm-basic-app --format '{{.State.Running}}')" != "true" ]; then
  echo "FAIL: Container 'bm-basic-app' must exist and be running."
  exit 1
fi

MOUNTS=$(docker inspect bm-basic-app --format '{{json .Mounts}}')
if ! echo "$MOUNTS" | jq -e '.[] | select(.Type=="bind" and .Destination=="/app/data")' >/dev/null 2>&1; then
  echo "FAIL: Expected a bind mount at '/app/data' on 'bm-basic-app'."
  exit 1
fi

OUT=$(docker exec bm-basic-app cat /app/data/hello.txt 2>/dev/null | tr -d '\r\n' | xargs || true)
if [ "$OUT" != "host-data" ]; then
  echo "FAIL: Expected /app/data/hello.txt to contain 'host-data', got '${OUT:-<missing>}'."
  exit 1
fi

echo "PASS: Bind mount created and verified."
exit 0

