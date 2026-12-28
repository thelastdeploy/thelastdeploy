#!/usr/bin/env bash
set -euo pipefail

if [ "$(docker inspect --format '{{.State.Running}}' sec-bounded 2>/dev/null || true)" != "true" ]; then
  echo "FAIL: Container 'sec-bounded' is not running."
  exit 1
fi

PIDS=$(docker inspect --format '{{.HostConfig.PidsLimit}}' sec-bounded)
MEM=$(docker inspect --format '{{.HostConfig.Memory}}' sec-bounded)
NANO_CPUS=$(docker inspect --format '{{.HostConfig.NanoCpus}}' sec-bounded)

if [ "$PIDS" -ne 64 ] || [ "$MEM" -ne 67108864 ] || [ "$NANO_CPUS" -ne 500000000 ]; then
  echo "FAIL: Expected PidsLimit=64, Memory=67108864, NanoCpus=500000000; got $PIDS / $MEM / $NANO_CPUS."
  exit 1
fi

echo "PASS: Container 'sec-bounded' running with PID, memory, and CPU limits."

