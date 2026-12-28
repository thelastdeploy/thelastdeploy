#!/bin/bash
# validator.sh — docker-compose-dependencies-and-healthchecks / 02-depends-on-and-startup-order / dkr-configure-multiple-service-dependencies
set -euo pipefail

FILE="$HOME/cdh-labs/multi-dep/compose.yaml"
if [ ! -f "$FILE" ]; then
  echo "FAIL: $FILE not found."
  exit 1
fi

if ! docker compose -f "$FILE" config --format json | jq -e '.services.web.depends_on | has("db") and has("cache")' >/dev/null 2>&1; then
  echo "FAIL: Service 'web' must depend on both 'db' and 'cache'."
  exit 1
fi

RUNNING=$(docker compose -p cdh-multi ps --services --filter status=running)
for svc in db cache web; do
  if ! echo "$RUNNING" | grep -qx "$svc"; then
    echo "FAIL: Service '$svc' is not running in 'cdh-multi'."
    exit 1
  fi
done

echo "PASS: Multiple Compose service dependencies configured."
exit 0

