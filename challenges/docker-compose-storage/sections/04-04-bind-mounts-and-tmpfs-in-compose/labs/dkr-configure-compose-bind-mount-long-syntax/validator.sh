#!/bin/bash
# validator.sh — docker-compose-storage / 04-bind-mounts-and-tmpfs-in-compose / dkr-configure-compose-bind-mount-long-syntax
set -euo pipefail

FILE="$HOME/cs-labs/bind/compose.yaml"
if [ ! -f "$FILE" ] || ! grep -q 'type: bind' "$FILE"; then
  echo "FAIL: Expected long syntax 'type: bind' in $FILE."
  exit 1
fi

CID=$(docker compose -p cs-bind ps -q app 2>/dev/null || true)
if [ -z "$CID" ]; then
  echo "FAIL: Service 'app' in 'cs-bind' is not running."
  exit 1
fi

if ! docker inspect "$CID" --format '{{json .Mounts}}' | jq -e '.[] | select(.Type=="bind" and .Destination=="/etc/app")' >/dev/null 2>&1; then
  echo "FAIL: Bind mount at '/etc/app' not found on 'app'."
  exit 1
fi

CONF=$(docker compose -p cs-bind exec -T app cat /etc/app/app.conf 2>/dev/null | tr -d '\r\n' | xargs || true)
if [ "$CONF" != "port=7070" ]; then
  echo "FAIL: Expected /etc/app/app.conf to contain 'port=7070', got '${CONF:-<missing>}'."
  exit 1
fi

echo "PASS: Compose long-syntax bind mount configured."
exit 0

