#!/usr/bin/env bash
set -euo pipefail

if [ "$(docker inspect --format '{{.State.Running}}' log-fluentd-app 2>/dev/null || true)" != "true" ]; then
  echo "FAIL: Container 'log-fluentd-app' is not running."
  exit 1
fi

CFG=$(docker inspect --format '{{json .HostConfig.LogConfig}}' log-fluentd-app)
if ! echo "$CFG" | jq -e '.Type=="fluentd" and .Config["fluentd-address"]=="127.0.0.1:24224"' >/dev/null 2>&1; then
  echo "FAIL: Expected fluentd driver with fluentd-address=127.0.0.1:24224, got: $CFG"
  exit 1
fi

echo "PASS: Container configured to forward logs to local Fluentd endpoint."

