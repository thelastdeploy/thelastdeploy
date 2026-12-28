#!/usr/bin/env bash
set -euo pipefail

if [ "$(docker inspect --format '{{.State.Running}}' obs-metrics-app 2>/dev/null || true)" != "true" ]; then
  echo "FAIL: Container 'obs-metrics-app' is not running."
  exit 1
fi

if ! curl -fsS http://localhost:8120/metrics 2>/dev/null | grep -q "app_requests_total 42"; then
  echo "FAIL: http://localhost:8120/metrics did not return 'app_requests_total 42'."
  exit 1
fi

echo "PASS: Container /metrics endpoint exposed and verified."

