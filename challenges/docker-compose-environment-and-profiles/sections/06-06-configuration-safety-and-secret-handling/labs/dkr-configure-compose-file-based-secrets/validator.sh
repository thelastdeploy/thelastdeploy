#!/bin/bash
# validator.sh — docker-compose-environment-and-profiles / 06-configuration-safety-and-secret-handling / dkr-configure-compose-file-based-secrets
set -euo pipefail

CID=$(docker compose -p ce-file-secret ps -q app 2>/dev/null || true)
if [ -z "$CID" ]; then
  echo "FAIL: Service 'app' in project 'ce-file-secret' is not running."
  exit 1
fi

SECRET_VAL=$(docker exec "$CID" cat /run/secrets/db_password 2>/dev/null | tr -d '\r\n' | xargs || true)
if [ "$SECRET_VAL" != "s3cr3t-file-pw" ]; then
  echo "FAIL: Expected /run/secrets/db_password to contain 's3cr3t-file-pw', got '${SECRET_VAL:-<missing>}'."
  exit 1
fi

if docker inspect "$CID" --format '{{range .Config.Env}}{{println .}}{{end}}' | grep -q 's3cr3t-file-pw'; then
  echo "FAIL: Secret value should not appear in container environment variables."
  exit 1
fi

echo "PASS: Compose file-based secret mounted at /run/secrets/db_password."
exit 0

