#!/bin/bash
# validator.sh — docker-bind-mounts-and-tmpfs / 01-bind-mount-fundamentals / dkr-mount-host-directory-into-container
set -euo pipefail

if ! docker inspect bm-web-app >/dev/null 2>&1 || [ "$(docker inspect bm-web-app --format '{{.State.Running}}')" != "true" ]; then
  echo "FAIL: Container 'bm-web-app' must exist and be running."
  exit 1
fi

MOUNTS=$(docker inspect bm-web-app --format '{{json .Mounts}}')
if ! echo "$MOUNTS" | jq -e '.[] | select(.Type=="bind" and .Destination=="/srv/www")' >/dev/null 2>&1; then
  echo "FAIL: Expected a bind mount at '/srv/www' on 'bm-web-app'."
  exit 1
fi

OUT=$(docker exec bm-web-app cat /srv/www/index.html 2>/dev/null | tr -d '\r\n' | xargs || true)
if [ "$OUT" != "<h1>v1</h1>" ]; then
  echo "FAIL: Expected /srv/www/index.html to contain '<h1>v1</h1>', got '${OUT:-<missing>}'."
  exit 1
fi

echo "PASS: Host directory mounted into container."
exit 0

