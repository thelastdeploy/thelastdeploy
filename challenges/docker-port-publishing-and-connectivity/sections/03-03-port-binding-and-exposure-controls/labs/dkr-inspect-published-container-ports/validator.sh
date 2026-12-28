#!/bin/bash
# validator.sh — docker-port-publishing-and-connectivity / 03-port-binding-and-exposure-controls / dkr-inspect-published-container-ports
set -euo pipefail

FILE="$HOME/port-labs/port_map.txt"

if [ ! -f "$FILE" ] || [ ! -s "$FILE" ]; then
  echo "FAIL: $FILE not found or is empty."
  exit 1
fi

IP=$(grep -E '^host_ip=' "$FILE" | head -n1 | cut -d'=' -f2- | tr -d '\r' | xargs || true)
HP=$(grep -E '^host_port=' "$FILE" | head -n1 | cut -d'=' -f2- | tr -d '\r' | xargs || true)
CP=$(grep -E '^container_port=' "$FILE" | head -n1 | cut -d'=' -f2- | tr -d '\r' | xargs || true)

if [ "$IP" != "127.0.0.1" ] || [ "$HP" != "8088" ] || [ "$CP" != "80/tcp" ]; then
  echo "FAIL: Expected host_ip=127.0.0.1, host_port=8088, container_port=80/tcp in $FILE."
  exit 1
fi

echo "PASS: Published container port mapping inspected."
exit 0

