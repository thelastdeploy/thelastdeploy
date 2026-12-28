#!/usr/bin/env bash
set -euo pipefail

if [ "$(docker inspect --format '{{.State.Running}}' obs-hc-timed 2>/dev/null || true)" != "true" ]; then
  echo "FAIL: Container 'obs-hc-timed' is not running."
  exit 1
fi

HC=$(docker inspect --format '{{json .Config.Healthcheck}}' obs-hc-timed)
if ! echo "$HC" | jq -e '.Interval==5000000000 and .Timeout==2000000000 and .Retries==3 and .StartPeriod==10000000000' >/dev/null 2>&1; then
  echo "FAIL: Healthcheck timing mismatch on obs-hc-timed: $HC"
  exit 1
fi

echo "PASS: Healthcheck interval, timeout, retries, and start-period configured."

