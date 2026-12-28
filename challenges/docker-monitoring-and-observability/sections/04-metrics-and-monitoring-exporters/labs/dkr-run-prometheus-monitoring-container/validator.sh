#!/usr/bin/env bash
set -euo pipefail

if [ "$(docker inspect --format '{{.State.Running}}' obs-prom 2>/dev/null || true)" != "true" ]; then
  echo "FAIL: Container 'obs-prom' is not running."
  exit 1
fi

if ! curl -fsS http://localhost:9090/-/ready >/dev/null 2>&1; then
  echo "FAIL: Prometheus is not ready at http://localhost:9090/-/ready."
  exit 1
fi

echo "PASS: Local Prometheus container running and ready."

