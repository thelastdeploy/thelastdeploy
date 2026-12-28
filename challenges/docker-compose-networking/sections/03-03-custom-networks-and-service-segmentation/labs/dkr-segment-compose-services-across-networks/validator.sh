#!/bin/bash
# validator.sh — docker-compose-networking / 03-custom-networks-and-service-segmentation / dkr-segment-compose-services-across-networks
set -euo pipefail

PROXY_ID=$(docker compose -p cn-segment ps -q proxy 2>/dev/null || true)
DB_ID=$(docker compose -p cn-segment ps -q db 2>/dev/null || true)

if [ -z "$PROXY_ID" ] || [ -z "$DB_ID" ]; then
  echo "FAIL: Both 'proxy' and 'db' must be running in 'cn-segment'."
  exit 1
fi

if ! docker inspect "$PROXY_ID" --format '{{json .NetworkSettings.Networks}}' | jq -e 'has("cn-segment_frontend-net") and (has("cn-segment_backend-net") | not)' >/dev/null 2>&1; then
  echo "FAIL: 'proxy' must be on frontend-net only."
  exit 1
fi

if ! docker inspect "$DB_ID" --format '{{json .NetworkSettings.Networks}}' | jq -e 'has("cn-segment_backend-net") and (has("cn-segment_frontend-net") | not)' >/dev/null 2>&1; then
  echo "FAIL: 'db' must be on backend-net only."
  exit 1
fi

if docker compose -p cn-segment exec -T proxy nc -zv -w 2 db 5432 >/dev/null 2>&1; then
  echo "FAIL: 'proxy' should NOT be able to reach 'db:5432'."
  exit 1
fi

echo "PASS: Compose services segmented with verified isolation."
exit 0

