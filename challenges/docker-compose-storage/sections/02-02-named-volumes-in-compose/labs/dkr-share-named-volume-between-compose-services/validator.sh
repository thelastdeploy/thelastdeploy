#!/bin/bash
# validator.sh — docker-compose-storage / 02-named-volumes-in-compose / dkr-share-named-volume-between-compose-services
set -euo pipefail

WRITER_ID=$(docker compose -p cs-share ps -q writer 2>/dev/null || true)
READER_ID=$(docker compose -p cs-share ps -q reader 2>/dev/null || true)

if [ -z "$WRITER_ID" ] || [ -z "$READER_ID" ]; then
  echo "FAIL: Both 'writer' and 'reader' must be running in 'cs-share'."
  exit 1
fi

if ! docker inspect "$WRITER_ID" --format '{{json .Mounts}}' | jq -e '.[] | select(.Name=="cs-share_shared-logs" and .Destination=="/logs" and .RW==true)' >/dev/null 2>&1; then
  echo "FAIL: 'writer' must mount 'cs-share_shared-logs' at '/logs' read-write."
  exit 1
fi

if ! docker inspect "$READER_ID" --format '{{json .Mounts}}' | jq -e '.[] | select(.Name=="cs-share_shared-logs" and .Destination=="/logs" and .RW==false)' >/dev/null 2>&1; then
  echo "FAIL: 'reader' must mount 'cs-share_shared-logs' at '/logs' read-only."
  exit 1
fi

LOG_VAL=$(docker compose -p cs-share exec -T reader cat /logs/app.log 2>/dev/null | tr -d '\r\n' | xargs || true)
if [ "$LOG_VAL" != "log-ok" ]; then
  echo "FAIL: Expected /logs/app.log to contain 'log-ok', got '${LOG_VAL:-<missing>}'."
  exit 1
fi

echo "PASS: Shared named volume configured with read-write and read-only access."
exit 0

