#!/bin/bash
# validator.sh — docker-compose-dependencies-and-healthchecks / 07-dependency-diagnostics-and-best-practices / dkr-debug-compose-healthcheck-configuration
set -euo pipefail

WEB_ID=$(docker compose -p cdh-hc-bug ps -q web 2>/dev/null || true)
if [ -z "$WEB_ID" ]; then
  echo "FAIL: Service 'web' in 'cdh-hc-bug' is not running."
  exit 1
fi

HEALTH=$(docker inspect "$WEB_ID" --format '{{.State.Health.Status}}' 2>/dev/null || true)
if [ "$HEALTH" != "healthy" ]; then
  echo "FAIL: Expected 'web' health status 'healthy', got '${HEALTH:-<none>}'."
  exit 1
fi

echo "PASS: Compose healthcheck probe fixed and service healthy."
exit 0

