#!/bin/bash
# validator.sh — docker-installation-and-configuration / 05-docker-user-access-and-permissions / dkr-investigate-docker-socket-permissions
set -euo pipefail

FILE="$HOME/docker-install/socket_perms.txt"

if [ ! -f "$FILE" ] || [ ! -s "$FILE" ]; then
  echo "FAIL: $FILE not found or is empty."
  exit 1
fi

EXPECTED_PERMS=$(stat -c '%a' /var/run/docker.sock)
EXPECTED_OWNER=$(stat -c '%U:%G' /var/run/docker.sock)

ACTUAL_PERMS=$(grep -E '^perms=' "$FILE" | head -n1 | cut -d'=' -f2- | tr -d '\r' | xargs || true)
ACTUAL_OWNER=$(grep -E '^owner=' "$FILE" | head -n1 | cut -d'=' -f2- | tr -d '\r' | xargs || true)

if [ "$ACTUAL_PERMS" != "$EXPECTED_PERMS" ]; then
  echo "FAIL: Expected perms='$EXPECTED_PERMS', got '${ACTUAL_PERMS:-<missing>}'."
  exit 1
fi

if [ "$ACTUAL_OWNER" != "$EXPECTED_OWNER" ]; then
  echo "FAIL: Expected owner='$EXPECTED_OWNER', got '${ACTUAL_OWNER:-<missing>}'."
  exit 1
fi

echo "PASS: /var/run/docker.sock permissions and ownership verified."
exit 0

