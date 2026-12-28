#!/bin/bash
# validator.sh — docker-compose-files-and-overrides / 07-compose-configuration-maintenance / dkr-migrate-legacy-compose-file-format
set -euo pipefail

NEW_F="$HOME/cmp-labs/migrate/compose.yaml"
OLD_F="$HOME/cmp-labs/migrate/docker-compose.yml"

if [ -f "$OLD_F" ]; then
  echo "FAIL: Legacy file $OLD_F still exists."
  exit 1
fi

if [ ! -f "$NEW_F" ]; then
  echo "FAIL: Migrated file $NEW_F not found."
  exit 1
fi

if grep -qE '^version:' "$NEW_F"; then
  echo "FAIL: Obsolete 'version:' field still present in $NEW_F."
  exit 1
fi

PNAME=$(docker compose -f "$NEW_F" config --format json | jq -r '.name // empty')
if [ "$PNAME" != "migrated-app" ]; then
  echo "FAIL: Expected top-level name 'migrated-app', got '${PNAME:-<missing>}'."
  exit 1
fi

echo "PASS: Legacy Compose file migrated to modern Compose Specification."
exit 0

