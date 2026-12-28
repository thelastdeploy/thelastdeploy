#!/usr/bin/env bash
set -euo pipefail

if [ "$(docker inspect --format '{{.State.Running}}' res-pid-limit 2>/dev/null || true)" != "true" ]; then
  echo "FAIL: Container 'res-pid-limit' is not running."
  exit 1
fi

PIDS=$(docker inspect --format '{{.HostConfig.PidsLimit}}' res-pid-limit)
if [ "$PIDS" -ne 32 ]; then
  echo "FAIL: Expected PidsLimit=32, got '$PIDS'."
  exit 1
fi

echo "PASS: Container 'res-pid-limit' configured with --pids-limit=32."

