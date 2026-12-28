#!/usr/bin/env bash
set -euo pipefail

for tag in dev prod; do
  if ! docker image inspect "msb-app:$tag" >/dev/null 2>&1; then
    echo "FAIL: Image 'msb-app:$tag' not found."
    exit 1
  fi
done

DEV_MODE=$(docker run --rm msb-app:dev printenv APP_MODE 2>/dev/null | tr -d '\r\n' || true)
PROD_MODE=$(docker run --rm msb-app:prod printenv APP_MODE 2>/dev/null | tr -d '\r\n' || true)

if [ "$DEV_MODE" != "development" ] || [ "$PROD_MODE" != "production" ]; then
  echo "FAIL: Expected APP_MODE=development in msb-app:dev and production in msb-app:prod, got '$DEV_MODE' / '$PROD_MODE'."
  exit 1
fi

if ! docker run --rm msb-app:dev test -e /etc/dev-debug 2>/dev/null; then
  echo "FAIL: Expected /etc/dev-debug to exist in msb-app:dev."
  exit 1
fi

if docker run --rm msb-app:prod test -e /etc/dev-debug 2>/dev/null; then
  echo "FAIL: /etc/dev-debug should NOT exist in msb-app:prod."
  exit 1
fi

echo "PASS: Development and production target images built from one Dockerfile."

