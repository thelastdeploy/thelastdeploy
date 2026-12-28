#!/usr/bin/env bash
set -euo pipefail

if [ "$(docker inspect --format '{{.State.Running}}' res-cpu-pinned 2>/dev/null || true)" != "true" ]; then
  echo "FAIL: Container 'res-cpu-pinned' is not running."
  exit 1
fi

CPUSET=$(docker inspect --format '{{.HostConfig.CpusetCpus}}' res-cpu-pinned)
if [ "$CPUSET" != "0" ]; then
  echo "FAIL: Expected CpusetCpus=0, got '$CPUSET'."
  exit 1
fi

echo "PASS: Container 'res-cpu-pinned' pinned to CPU 0."

