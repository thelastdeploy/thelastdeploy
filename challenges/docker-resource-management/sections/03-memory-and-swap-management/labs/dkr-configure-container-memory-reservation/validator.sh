#!/usr/bin/env bash
set -euo pipefail

if [ "$(docker inspect --format '{{.State.Running}}' res-mem-reserve 2>/dev/null || true)" != "true" ]; then
  echo "FAIL: Container 'res-mem-reserve' is not running."
  exit 1
fi

MEM=$(docker inspect --format '{{.HostConfig.Memory}}' res-mem-reserve)
RES=$(docker inspect --format '{{.HostConfig.MemoryReservation}}' res-mem-reserve)
if [ "$MEM" -ne 134217728 ] || [ "$RES" -ne 67108864 ]; then
  echo "FAIL: Expected Memory=134217728 and MemoryReservation=67108864, got $MEM / $RES."
  exit 1
fi

echo "PASS: Container 'res-mem-reserve' configured with soft reservation 64m and hard limit 128m."

