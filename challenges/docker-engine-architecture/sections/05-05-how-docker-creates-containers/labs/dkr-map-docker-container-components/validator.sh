#!/bin/bash
# validator.sh — docker-engine-architecture / 05-how-docker-creates-containers / dkr-map-docker-container-components
set -euo pipefail

FILE="$HOME/docker-arch/component_map.txt"

if [ ! -f "$FILE" ] || [ ! -s "$FILE" ]; then
  echo "FAIL: $FILE not found or is empty."
  exit 1
fi

EXPECTED_DOCKERD=$(pgrep -xo dockerd)
EXPECTED_CONTAINERD=$(pgrep -xo containerd)
EXPECTED_CPID=$(docker inspect arch-map-target --format '{{.State.Pid}}')
EXPECTED_SHIM=$(ps -o ppid= -p "$EXPECTED_CPID" | xargs)

ACTUAL_DOCKERD=$(grep -E '^dockerd_pid=' "$FILE" | head -n1 | cut -d'=' -f2- | tr -d '\r' | xargs || true)
ACTUAL_CONTAINERD=$(grep -E '^containerd_pid=' "$FILE" | head -n1 | cut -d'=' -f2- | tr -d '\r' | xargs || true)
ACTUAL_SHIM=$(grep -E '^shim_pid=' "$FILE" | head -n1 | cut -d'=' -f2- | tr -d '\r' | xargs || true)
ACTUAL_CPID=$(grep -E '^container_pid=' "$FILE" | head -n1 | cut -d'=' -f2- | tr -d '\r' | xargs || true)

if [ "$ACTUAL_DOCKERD" != "$EXPECTED_DOCKERD" ]; then
  echo "FAIL: Expected dockerd_pid='$EXPECTED_DOCKERD', got '${ACTUAL_DOCKERD:-<missing>}'."
  exit 1
fi

if [ "$ACTUAL_CONTAINERD" != "$EXPECTED_CONTAINERD" ]; then
  echo "FAIL: Expected containerd_pid='$EXPECTED_CONTAINERD', got '${ACTUAL_CONTAINERD:-<missing>}'."
  exit 1
fi

if [ "$ACTUAL_SHIM" != "$EXPECTED_SHIM" ]; then
  echo "FAIL: Expected shim_pid='$EXPECTED_SHIM', got '${ACTUAL_SHIM:-<missing>}'."
  exit 1
fi

if [ "$ACTUAL_CPID" != "$EXPECTED_CPID" ]; then
  echo "FAIL: Expected container_pid='$EXPECTED_CPID', got '${ACTUAL_CPID:-<missing>}'."
  exit 1
fi

echo "PASS: Full Docker component process chain mapped accurately."
exit 0

