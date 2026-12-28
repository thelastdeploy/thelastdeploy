#!/bin/bash
# validator.sh — docker-installation-and-configuration / 06-docker-installation-troubleshooting / dkr-diagnose-docker-installation
set -euo pipefail

FILE="$HOME/docker-install/diag.txt"

STATE=$(systemctl is-active docker.service || true)
if [ "$STATE" != "active" ]; then
  echo "FAIL: docker.service is '$STATE', expected 'active'."
  exit 1
fi

if [ ! -S /var/run/docker.sock ]; then
  echo "FAIL: /var/run/docker.sock does not exist."
  exit 1
fi

if [ ! -f "$FILE" ] || [ ! -s "$FILE" ]; then
  echo "FAIL: $FILE not found or is empty."
  exit 1
fi

EXPECTED_VER=$(docker info --format '{{.ServerVersion}}')

ACTUAL_SVC=$(grep -E '^service=' "$FILE" | head -n1 | cut -d'=' -f2- | tr -d '\r' | xargs || true)
ACTUAL_SOCK=$(grep -E '^socket=' "$FILE" | head -n1 | cut -d'=' -f2- | tr -d '\r' | xargs || true)
ACTUAL_VER=$(grep -E '^server_version=' "$FILE" | head -n1 | cut -d'=' -f2- | tr -d '\r' | xargs || true)

if [ "$ACTUAL_SVC" != "active" ]; then
  echo "FAIL: Expected service='active', got '${ACTUAL_SVC:-<missing>}'."
  exit 1
fi

if [ "$ACTUAL_SOCK" != "/var/run/docker.sock" ]; then
  echo "FAIL: Expected socket='/var/run/docker.sock', got '${ACTUAL_SOCK:-<missing>}'."
  exit 1
fi

if [ "$ACTUAL_VER" != "$EXPECTED_VER" ]; then
  echo "FAIL: Expected server_version='$EXPECTED_VER', got '${ACTUAL_VER:-<missing>}'."
  exit 1
fi

echo "PASS: Docker installation diagnosed and service restored."
exit 0

