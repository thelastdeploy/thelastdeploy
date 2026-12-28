#!/usr/bin/env bash
set -euo pipefail

STATUS=$(docker inspect --format '{{.State.Health.Status}}' obs-hc-web 2>/dev/null || true)
if [ "$STATUS" != "healthy" ]; then
  echo "FAIL: Expected obs-hc-web health status 'healthy', got '$STATUS'."
  exit 1
fi

echo "PASS: Container 'obs-hc-web' healthcheck is healthy."

