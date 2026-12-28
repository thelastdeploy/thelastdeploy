#!/usr/bin/env bash
set -euo pipefail

if [ "$(docker inspect --format '{{.State.Running}}' res-cpu-limit 2>/dev/null || true)" != "true" ]; then
  echo "FAIL: Container 'res-cpu-limit' is not running."
  exit 1
fi

NANO=$(docker inspect --format '{{.HostConfig.NanoCpus}}' res-cpu-limit)
if [ "$NANO" -ne 500000000 ]; then
  echo "FAIL: Expected NanoCpus=500000000 (--cpus=0.5), got '$NANO'."
  exit 1
fi

echo "PASS: Container 'res-cpu-limit' configured with --cpus=0.5."

