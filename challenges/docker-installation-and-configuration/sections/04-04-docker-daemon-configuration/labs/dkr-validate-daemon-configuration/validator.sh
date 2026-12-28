#!/bin/bash
# validator.sh — docker-installation-and-configuration / 04-docker-daemon-configuration / dkr-validate-daemon-configuration
set -euo pipefail

CFG="/etc/docker/daemon.json"

if [ ! -f "$CFG" ]; then
  echo "FAIL: $CFG does not exist."
  exit 1
fi

if ! jq empty "$CFG" >/dev/null 2>&1; then
  echo "FAIL: $CFG still has invalid JSON syntax."
  exit 1
fi

if ! dockerd --validate --config-file "$CFG" >/dev/null 2>&1; then
  echo "FAIL: 'dockerd --validate --config-file $CFG' failed."
  exit 1
fi

LIVE_RESTORE=$(jq -r '.["live-restore"]' "$CFG")
if [ "$LIVE_RESTORE" != "true" ]; then
  echo "FAIL: Expected 'live-restore' to be true, got '$LIVE_RESTORE'."
  exit 1
fi

echo "PASS: daemon.json syntax fixed and validated with dockerd --validate."
exit 0

