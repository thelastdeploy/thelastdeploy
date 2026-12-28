#!/bin/bash
# validator.sh — docker-engine-architecture / 03-docker-daemon-and-engine / dkr-inspect-docker-daemon-service
set -euo pipefail

STATE_FILE="$HOME/docker-arch/service_state.txt"
UNIT_FILE="$HOME/docker-arch/service_unit.txt"

if [ ! -f "$STATE_FILE" ] || [ ! -s "$STATE_FILE" ]; then
  echo "FAIL: $STATE_FILE not found or is empty."
  exit 1
fi

if [ ! -f "$UNIT_FILE" ] || [ ! -s "$UNIT_FILE" ]; then
  echo "FAIL: $UNIT_FILE not found or is empty."
  exit 1
fi

EXPECTED_STATE=$(systemctl show docker.service -p ActiveState --value)
EXPECTED_UNIT=$(systemctl show docker.service -p FragmentPath --value)

ACTUAL_STATE=$(tr -d '\r\n' < "$STATE_FILE" | xargs)
ACTUAL_UNIT=$(tr -d '\r\n' < "$UNIT_FILE" | xargs)

if [ "$ACTUAL_STATE" != "$EXPECTED_STATE" ]; then
  echo "FAIL: Expected service state '$EXPECTED_STATE', got '$ACTUAL_STATE'."
  exit 1
fi

if [ "$ACTUAL_UNIT" != "$EXPECTED_UNIT" ]; then
  echo "FAIL: Expected unit path '$EXPECTED_UNIT', got '$ACTUAL_UNIT'."
  exit 1
fi

echo "PASS: docker.service systemd state and unit path verified."
exit 0

