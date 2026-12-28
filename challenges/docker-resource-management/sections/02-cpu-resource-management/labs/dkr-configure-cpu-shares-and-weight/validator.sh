#!/usr/bin/env bash
set -euo pipefail

HIGH=$(docker inspect --format '{{.HostConfig.CpuShares}}' res-cpu-high 2>/dev/null || echo 0)
LOW=$(docker inspect --format '{{.HostConfig.CpuShares}}' res-cpu-low 2>/dev/null || echo 0)

if [ "$HIGH" -ne 2048 ] || [ "$LOW" -ne 512 ]; then
  echo "FAIL: Expected CpuShares 2048 for res-cpu-high and 512 for res-cpu-low, got $HIGH / $LOW."
  exit 1
fi

echo "PASS: Relative CPU shares configured (2048 vs 512)."

