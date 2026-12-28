#!/usr/bin/env bash
set -euo pipefail

TARGETS=$(curl -fsS http://localhost:9095/api/v1/targets 2>/dev/null || true)
if ! echo "$TARGETS" | jq -e '.data.activeTargets[] | select(.labels.job=="exporter" and .health=="up")' >/dev/null 2>&1; then
  echo "FAIL: Prometheus target 'exporter' is not 'up' at http://localhost:9095/api/v1/targets."
  exit 1
fi

echo "PASS: Missing container metrics diagnosed and Prometheus target is up."

