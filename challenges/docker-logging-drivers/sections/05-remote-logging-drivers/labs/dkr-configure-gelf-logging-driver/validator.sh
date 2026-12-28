#!/usr/bin/env bash
set -euo pipefail

if [ "$(docker inspect --format '{{.State.Running}}' log-gelf-app 2>/dev/null || true)" != "true" ]; then
  echo "FAIL: Container 'log-gelf-app' is not running."
  exit 1
fi

CFG=$(docker inspect --format '{{json .HostConfig.LogConfig}}' log-gelf-app)
if ! echo "$CFG" | jq -e '.Type=="gelf" and .Config["gelf-address"]=="udp://127.0.0.1:12201"' >/dev/null 2>&1; then
  echo "FAIL: Expected gelf driver with gelf-address=udp://127.0.0.1:12201, got: $CFG"
  exit 1
fi

if [ ! -s /tmp/gelf_rx.log ]; then
  echo "FAIL: /tmp/gelf_rx.log is empty or missing."
  exit 1
fi

echo "PASS: Container configured with GELF logging driver and packets received."

