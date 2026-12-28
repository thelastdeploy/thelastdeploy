#!/bin/bash
# validator.sh — docker-compose-dependencies-and-healthchecks / 03-healthchecks-and-health-status / dkr-define-container-healthcheck-in-compose
set -euo pipefail

CID=$(docker compose -p cdh-hc ps -q web 2>/dev/null || true)
if [ -z "$CID" ]; then
  echo "FAIL: Service 'web' in 'cdh-hc' is not running."
  exit 1
fi

HEALTH=$(docker inspect "$CID" --format '{{.State.Health.Status}}' 2>/dev/null || true)
if [ "$HEALTH" != "healthy" ]; then
  echo "FAIL: Expected 'web' health status 'healthy', got '${HEALTH:-<none>}'."
  exit 1
fi

echo "PASS: Container healthcheck defined and healthy."
exit 0

