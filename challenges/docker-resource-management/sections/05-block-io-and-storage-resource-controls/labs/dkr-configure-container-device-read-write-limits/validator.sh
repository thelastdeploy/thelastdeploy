#!/usr/bin/env bash
set -euo pipefail

STATUS="$HOME/res-labs/blkio-bps/status.txt"
if [ "$(docker inspect --format '{{.State.Running}}' res-blkio-bps 2>/dev/null || true)" = "true" ]; then
  RBPS=$(docker inspect --format '{{len .HostConfig.BlkioDeviceReadBps}}' res-blkio-bps)
  WBPS=$(docker inspect --format '{{len .HostConfig.BlkioDeviceWriteBps}}' res-blkio-bps)
  if [ "$RBPS" -ge 1 ] && [ "$WBPS" -ge 1 ]; then
    echo "PASS: Container 'res-blkio-bps' configured with device read/write bps limits."
    exit 0
  fi
  echo "FAIL: 'res-blkio-bps' is missing --device-read-bps or --device-write-bps."
  exit 1
fi

if ! grep -qw "io" /sys/fs/cgroup/cgroup.controllers 2>/dev/null && [ ! -d /sys/fs/cgroup/blkio ]; then
  if [ -f "$STATUS" ] && [ -s "$STATUS" ]; then
    echo "PASS: Kernel io/blkio controller unavailable; status recorded."
    exit 0
  fi
fi

echo "FAIL: Container 'res-blkio-bps' is not running with --device-read-bps and --device-write-bps."
exit 1

