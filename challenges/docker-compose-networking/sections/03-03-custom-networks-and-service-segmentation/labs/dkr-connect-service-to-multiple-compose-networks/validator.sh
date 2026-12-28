#!/bin/bash
# validator.sh — docker-compose-networking / 03-custom-networks-and-service-segmentation / dkr-connect-service-to-multiple-compose-networks
set -euo pipefail

API_ID=$(docker compose -p cn-multi ps -q api 2>/dev/null || true)
if [ -z "$API_ID" ]; then
  echo "FAIL: Service 'api' in 'cn-multi' is not running."
  exit 1
fi

if ! docker inspect "$API_ID" --format '{{json .NetworkSettings.Networks}}' | jq -e 'has("cn-multi_frontend-net") and has("cn-multi_backend-net")' >/dev/null 2>&1; then
  echo "FAIL: 'api' must be attached to both frontend-net and backend-net."
  exit 1
fi

if ! docker compose -p cn-multi exec -T api nc -zv -w 2 db 5432 >/dev/null 2>&1; then
  echo "FAIL: 'api' cannot reach 'db:5432'."
  exit 1
fi

if docker compose -p cn-multi exec -T proxy nc -zv -w 2 db 5432 >/dev/null 2>&1; then
  echo "FAIL: 'proxy' should remain isolated from 'db:5432'."
  exit 1
fi

echo "PASS: Service 'api' connected to multiple Compose networks."
exit 0

