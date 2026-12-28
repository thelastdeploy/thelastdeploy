#!/usr/bin/env bash
set -euo pipefail

if [ "$(docker inspect --format '{{.State.Running}}' res-mem-limit 2>/dev/null || true)" != "true" ]; then
  echo "FAIL: Container 'res-mem-limit' is not running."
  exit 1
fi

MEM=$(docker inspect --format '{{.HostConfig.Memory}}' res-mem-limit)
if [ "$MEM" -ne 67108864 ]; then
  echo "FAIL: Expected Memory=67108864 (64m), got '$MEM'."
  exit 1
fi

echo "PASS: Container 'res-mem-limit' configured with --memory=64m."

