#!/bin/bash
# validator.sh — docker-compose-dependencies-and-healthchecks / 02-depends-on-and-startup-order / dkr-define-compose-service-dependency
set -euo pipefail

FILE="$HOME/cdh-labs/dep/compose.yaml"
if [ ! -f "$FILE" ]; then
  echo "FAIL: $FILE not found."
  exit 1
fi

if ! docker compose -f "$FILE" config --format json | jq -e '.services.api.depends_on | has("db")' >/dev/null 2>&1; then
  echo "FAIL: Service 'api' must depend on 'db'."
  exit 1
fi

RUNNING=$(docker compose -p cdh-dep ps --services --filter status=running)
for svc in db api; do
  if ! echo "$RUNNING" | grep -qx "$svc"; then
    echo "FAIL: Service '$svc' is not running in 'cdh-dep'."
    exit 1
  fi
done

echo "PASS: Compose service dependency defined and running."
exit 0

