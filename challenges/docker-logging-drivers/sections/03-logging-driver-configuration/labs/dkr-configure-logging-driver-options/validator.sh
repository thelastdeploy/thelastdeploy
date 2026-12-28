#!/usr/bin/env bash
set -euo pipefail

if [ "$(docker inspect --format '{{.State.Running}}' log-opts-app 2>/dev/null || true)" != "true" ]; then
  echo "FAIL: Container 'log-opts-app' is not running."
  exit 1
fi

CFG=$(docker inspect --format '{{json .HostConfig.LogConfig.Config}}' log-opts-app)
if ! echo "$CFG" | jq -e '.["max-size"]=="5m" and .["max-file"]=="2" and .labels=="tier"' >/dev/null 2>&1; then
  echo "FAIL: LogConfig.Config does not match expected max-size=5m, max-file=2, labels=tier: $CFG"
  exit 1
fi

echo "PASS: Logging driver options configured and verified."

