#!/usr/bin/env bash
set -euo pipefail

if [ "$(docker inspect --format '{{.State.Running}}' log-rot-json 2>/dev/null || true)" != "true" ]; then
  echo "FAIL: Container 'log-rot-json' is not running."
  exit 1
fi

CFG=$(docker inspect --format '{{json .HostConfig.LogConfig}}' log-rot-json)
if ! echo "$CFG" | jq -e '.Type=="json-file" and .Config["max-size"]=="1m" and .Config["max-file"]=="3"' >/dev/null 2>&1; then
  echo "FAIL: Expected json-file with max-size=1m and max-file=3, got: $CFG"
  exit 1
fi

echo "PASS: json-file log rotation configured."

