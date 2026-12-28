#!/usr/bin/env bash
set -euo pipefail

STATUS="$HOME/res-labs/blkio-weight/status.txt"
if [ "$(docker inspect --format '{{.State.Running}}' res-blkio-weight 2>/dev/null || true)" = "true" ]; then
  W=$(docker inspect --format '{{.HostConfig.BlkioWeight}}' res-blkio-weight)
  if [ "$W" -ne 300 ]; then
    echo "FAIL: Expected BlkioWeight=300 on res-blkio-weight, got '$W'."
    exit 1
  fi
  echo "PASS: Container 'res-blkio-weight' configured with --blkio-weight=300."
  exit 0
fi

# Detect if host kernel lacks blkio/io cgroup controller
if ! grep -qw "io" /sys/fs/cgroup/cgroup.controllers 2>/dev/null && [ ! -d /sys/fs/cgroup/blkio ]; then
  if [ -f "$STATUS" ] && [ -s "$STATUS" ]; then
    echo "PASS: Kernel blkio/io cgroup controller unavailable in this environment; status recorded."
    exit 0
  fi
fi

echo "FAIL: Container 'res-blkio-weight' is not running with --blkio-weight=300."
exit 1

