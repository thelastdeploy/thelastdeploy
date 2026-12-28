#!/bin/bash
# validator.sh — docker-engine-architecture / 03-docker-daemon-and-engine / dkr-inspect-docker-daemon-process
set -euo pipefail

DOCKERD_FILE="$HOME/docker-arch/dockerd.pid"
CONTAINERD_FILE="$HOME/docker-arch/containerd.pid"

if [ ! -f "$DOCKERD_FILE" ] || [ ! -s "$DOCKERD_FILE" ]; then
  echo "FAIL: $DOCKERD_FILE not found or is empty."
  exit 1
fi

if [ ! -f "$CONTAINERD_FILE" ] || [ ! -s "$CONTAINERD_FILE" ]; then
  echo "FAIL: $CONTAINERD_FILE not found or is empty."
  exit 1
fi

EXPECTED_DOCKERD=$(pgrep -xo dockerd)
EXPECTED_CONTAINERD=$(pgrep -xo containerd)

ACTUAL_DOCKERD=$(tr -d '\r\n' < "$DOCKERD_FILE" | xargs)
ACTUAL_CONTAINERD=$(tr -d '\r\n' < "$CONTAINERD_FILE" | xargs)

if [ "$ACTUAL_DOCKERD" != "$EXPECTED_DOCKERD" ]; then
  echo "FAIL: Expected dockerd PID '$EXPECTED_DOCKERD', got '$ACTUAL_DOCKERD'."
  exit 1
fi

if [ "$ACTUAL_CONTAINERD" != "$EXPECTED_CONTAINERD" ]; then
  echo "FAIL: Expected containerd PID '$EXPECTED_CONTAINERD', got '$ACTUAL_CONTAINERD'."
  exit 1
fi

echo "PASS: dockerd and containerd PIDs verified."
exit 0

