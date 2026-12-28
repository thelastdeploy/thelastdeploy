#!/usr/bin/env bash
set -euo pipefail

if [ "$(docker inspect --format '{{.State.Running}}' obs-cadvisor 2>/dev/null || true)" != "true" ]; then
  echo "FAIL: Container 'obs-cadvisor' is not running."
  exit 1
fi

METRICS=$(curl -fsS http://localhost:8121/metrics 2>/dev/null || true)
if ! grep -q "cadvisor_version_info" <<< "$METRICS"; then
  echo "FAIL: http://localhost:8121/metrics did not return cadvisor_version_info."
  exit 1
fi

echo "PASS: cAdvisor container running and exposing /metrics."

