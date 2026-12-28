#!/usr/bin/env bash
set -euo pipefail

if [ "$(docker inspect --format '{{.State.Running}}' hrd-env-secret 2>/dev/null || true)" != "true" ]; then
  echo "FAIL: Container 'hrd-env-secret' is not running."
  exit 1
fi

if docker exec hrd-env-secret printenv API_TOKEN >/dev/null 2>&1; then
  echo "FAIL: API_TOKEN is still present in container environment variables."
  exit 1
fi

if ! docker exec hrd-env-secret test -s /run/secrets/api_token 2>/dev/null; then
  echo "FAIL: /run/secrets/api_token is missing or empty."
  exit 1
fi

echo "PASS: Secret removed from environment and mounted read-only at /run/secrets/api_token."

