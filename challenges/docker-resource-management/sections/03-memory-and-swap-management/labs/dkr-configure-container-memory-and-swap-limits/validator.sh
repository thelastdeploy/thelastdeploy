#!/usr/bin/env bash
set -euo pipefail

if [ "$(docker inspect --format '{{.State.Running}}' res-mem-swap 2>/dev/null || true)" != "true" ]; then
  echo "FAIL: Container 'res-mem-swap' is not running."
  exit 1
fi

MEM=$(docker inspect --format '{{.HostConfig.Memory}}' res-mem-swap)
SWAP=$(docker inspect --format '{{.HostConfig.MemorySwap}}' res-mem-swap)
if [ "$MEM" -ne 67108864 ] || [ "$SWAP" -ne 134217728 ]; then
  echo "FAIL: Expected Memory=67108864 and MemorySwap=134217728, got $MEM / $SWAP."
  exit 1
fi

echo "PASS: Container 'res-mem-swap' configured with 64m RAM and 128m total RAM+swap."

