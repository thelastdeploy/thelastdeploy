#!/usr/bin/env bash
set -euo pipefail

DIR="$HOME/res-labs/capacity"
cd "$DIR"

API_CID=$(docker compose ps -q api 2>/dev/null || true)
WRK_CID=$(docker compose ps -q worker 2>/dev/null || true)
if [ -z "$API_CID" ] || [ -z "$WRK_CID" ]; then
  echo "FAIL: Both 'api' and 'worker' must be running."
  exit 1
fi

API_MEM=$(docker inspect --format '{{.HostConfig.Memory}}' "$API_CID")
API_CPU=$(docker inspect --format '{{.HostConfig.NanoCpus}}' "$API_CID")
API_PID=$(docker inspect --format '{{.HostConfig.PidsLimit}}' "$API_CID")

WRK_MEM=$(docker inspect --format '{{.HostConfig.Memory}}' "$WRK_CID")
WRK_CPU=$(docker inspect --format '{{.HostConfig.NanoCpus}}' "$WRK_CID")
WRK_PID=$(docker inspect --format '{{.HostConfig.PidsLimit}}' "$WRK_CID")

if [ "$API_MEM" -ne 67108864 ] || [ "$API_CPU" -ne 500000000 ] || [ "$API_PID" -ne 32 ]; then
  echo "FAIL: 'api' limits mismatch (mem=$API_MEM, cpu=$API_CPU, pid=$API_PID)."
  exit 1
fi

if [ "$WRK_MEM" -ne 33554432 ] || [ "$WRK_CPU" -ne 250000000 ] || [ "$WRK_PID" -ne 16 ]; then
  echo "FAIL: 'worker' limits mismatch (mem=$WRK_MEM, cpu=$WRK_CPU, pid=$WRK_PID)."
  exit 1
fi

echo "PASS: Compose resource allocation configured and verified for api and worker."

