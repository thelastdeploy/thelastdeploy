#!/bin/bash
set -euo pipefail

OUT="$HOME/on-labs/mtu-fix/mtu.txt"
if [[ ! -f "$OUT" ]]; then
  echo "FAIL: $OUT does not exist."
  exit 1
fi

OPT_MTU=$(docker network inspect -f '{{index .Options "com.docker.network.driver.mtu"}}' on-mtu-net 2>/dev/null || true)
CTR_MTU=$(docker exec on-mtu-ctr cat /sys/class/net/eth0/mtu 2>/dev/null || true)
if [[ "$OPT_MTU" != "1400" || "$CTR_MTU" != "1350" ]]; then
  echo "FAIL: Expected MTU 1400 on network and 1350 on container (got $OPT_MTU / $CTR_MTU)."
  exit 1
fi

grep -qE "^MTU=(1350|1400)$" "$OUT" || { echo "FAIL: MTU=1350 missing"; exit 1; }

echo "PASS: Overlay MTU mismatch diagnosed and fixed."

