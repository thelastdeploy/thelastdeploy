#!/usr/bin/env bash
set -euo pipefail

if [ "$(docker inspect --format '{{.State.Running}}' log-rot-local 2>/dev/null || true)" != "true" ]; then
  echo "FAIL: Container 'log-rot-local' is not running."
  exit 1
fi

CFG=$(docker inspect --format '{{json .HostConfig.LogConfig}}' log-rot-local)
if ! echo "$CFG" | jq -e '.Type=="local" and .Config["max-size"]=="2m" and .Config["max-file"]=="4" and .Config["compress"]=="true"' >/dev/null 2>&1; then
  echo "FAIL: Expected local driver with max-size=2m, max-file=4, compress=true; got: $CFG"
  exit 1
fi

echo "PASS: local logging driver retention options configured."

