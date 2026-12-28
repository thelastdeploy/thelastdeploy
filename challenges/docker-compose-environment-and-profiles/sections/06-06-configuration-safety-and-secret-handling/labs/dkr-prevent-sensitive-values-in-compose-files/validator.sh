#!/bin/bash
# validator.sh — docker-compose-environment-and-profiles / 06-configuration-safety-and-secret-handling / dkr-prevent-sensitive-values-in-compose-files
set -euo pipefail

DIR="$HOME/ce-labs/safe-cfg"

if grep -qE 'super-secret-inline|externalized-key' "$DIR/compose.yaml"; then
  echo "FAIL: compose.yaml must not contain hardcoded secret values."
  exit 1
fi

if [ ! -f "$DIR/.env" ] || [ ! -f "$DIR/.gitignore" ]; then
  echo "FAIL: Missing .env or .gitignore in $DIR."
  exit 1
fi

if ! grep -qx '\.env' "$DIR/.gitignore"; then
  echo "FAIL: .env is not listed in $DIR/.gitignore."
  exit 1
fi

KEY=$(docker compose -f "$DIR/compose.yaml" config --format json | jq -r '.services.api.environment.API_KEY // empty')
if [ "$KEY" != "externalized-key" ]; then
  echo "FAIL: Expected resolved API_KEY='externalized-key', got '${KEY:-<missing>}'."
  exit 1
fi

echo "PASS: Secret externalized from compose.yaml to gitignored .env."
exit 0

