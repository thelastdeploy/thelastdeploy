#!/bin/bash
# validator.sh — docker-compose-storage / 04-bind-mounts-and-tmpfs-in-compose / dkr-configure-read-only-compose-mounts
set -euo pipefail

CID=$(docker compose -p cs-ro ps -q web 2>/dev/null || true)
if [ -z "$CID" ]; then
  echo "FAIL: Service 'web' in 'cs-ro' is not running."
  exit 1
fi

if ! docker inspect "$CID" --format '{{json .Mounts}}' | jq -e '.[] | select(.Type=="bind" and .Destination=="/usr/share/nginx/html" and .RW==false)' >/dev/null 2>&1; then
  echo "FAIL: Expected read-only bind mount at '/usr/share/nginx/html' (RW==false)."
  exit 1
fi

HTML=$(docker compose -p cs-ro exec -T web cat /usr/share/nginx/html/index.html 2>/dev/null | tr -d '\r\n' | xargs || true)
if [ "$HTML" != "<h1>ro-ok</h1>" ]; then
  echo "FAIL: Expected index.html='<h1>ro-ok</h1>', got '${HTML:-<missing>}'."
  exit 1
fi

echo "PASS: Read-only Compose mount configured."
exit 0

