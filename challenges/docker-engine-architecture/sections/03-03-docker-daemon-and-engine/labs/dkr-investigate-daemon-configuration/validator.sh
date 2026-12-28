#!/bin/bash
# validator.sh — docker-engine-architecture / 03-docker-daemon-and-engine / dkr-investigate-daemon-configuration
set -euo pipefail

FILE="$HOME/docker-arch/daemon_config.txt"
DAEMON_JSON="/etc/docker/daemon.json"

if [ ! -f "$FILE" ] || [ ! -s "$FILE" ]; then
  echo "FAIL: $FILE not found or is empty."
  exit 1
fi

if [ ! -f "$DAEMON_JSON" ]; then
  echo "FAIL: $DAEMON_JSON is missing."
  exit 1
fi

EXPECTED_DRIVER=$(jq -r '.["log-driver"]' "$DAEMON_JSON")
EXPECTED_MAX_SIZE=$(jq -r '.["log-opts"]["max-size"]' "$DAEMON_JSON")

ACTUAL_DRIVER=$(grep -E '^log_driver=' "$FILE" | head -n1 | cut -d'=' -f2- | tr -d '\r' | xargs || true)
ACTUAL_MAX_SIZE=$(grep -E '^max_size=' "$FILE" | head -n1 | cut -d'=' -f2- | tr -d '\r' | xargs || true)

if [ "$ACTUAL_DRIVER" != "$EXPECTED_DRIVER" ]; then
  echo "FAIL: Expected log_driver='$EXPECTED_DRIVER', got '${ACTUAL_DRIVER:-<missing>}'."
  exit 1
fi

if [ "$ACTUAL_MAX_SIZE" != "$EXPECTED_MAX_SIZE" ]; then
  echo "FAIL: Expected max_size='$EXPECTED_MAX_SIZE', got '${ACTUAL_MAX_SIZE:-<missing>}'."
  exit 1
fi

echo "PASS: Daemon configuration values verified."
exit 0

