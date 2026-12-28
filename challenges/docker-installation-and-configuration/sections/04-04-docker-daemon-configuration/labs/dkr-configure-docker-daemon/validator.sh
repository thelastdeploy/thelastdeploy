#!/bin/bash
# validator.sh — docker-installation-and-configuration / 04-docker-daemon-configuration / dkr-configure-docker-daemon
set -euo pipefail

CFG="/etc/docker/daemon.json"

if [ ! -f "$CFG" ]; then
  echo "FAIL: $CFG does not exist."
  exit 1
fi

if ! jq empty "$CFG" >/dev/null 2>&1; then
  echo "FAIL: $CFG is not valid JSON."
  exit 1
fi

DRIVER=$(jq -r '.["log-driver"] // empty' "$CFG")
MAX_SIZE=$(jq -r '.["log-opts"]["max-size"] // empty' "$CFG")
MAX_FILE=$(jq -r '.["log-opts"]["max-file"] // empty' "$CFG")

if [ "$DRIVER" != "json-file" ]; then
  echo "FAIL: Expected log-driver='json-file', got '${DRIVER:-<missing>}'."
  exit 1
fi

if [ "$MAX_SIZE" != "20m" ]; then
  echo "FAIL: Expected log-opts.max-size='20m', got '${MAX_SIZE:-<missing>}'."
  exit 1
fi

if [ "$MAX_FILE" != "5" ]; then
  echo "FAIL: Expected log-opts.max-file='5', got '${MAX_FILE:-<missing>}'."
  exit 1
fi

if [ "$(systemctl is-active docker.service || true)" != "active" ]; then
  echo "FAIL: docker.service is not active."
  exit 1
fi

LIVE_DRIVER=$(docker info --format '{{.LoggingDriver}}')
if [ "$LIVE_DRIVER" != "json-file" ]; then
  echo "FAIL: Live LoggingDriver is '$LIVE_DRIVER', expected 'json-file'."
  exit 1
fi

echo "PASS: Docker daemon log-driver and log-opts configured and active."
exit 0

